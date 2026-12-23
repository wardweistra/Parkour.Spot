"use strict";

const {DELETED_ACCOUNTS_COLLECTION} = require("./user-stats");

/**
 * Self-service account deletion (`deleteMyAccount` callable).
 *
 * Mirrors what about.parkour.spot/delete-account and the privacy policy
 * promise:
 *
 * Deleted: the sign-in account, `users/{uid}` with its subcollections (saved
 * lists, event interest, places for alerts, push subscriptions, inbox), the
 * public profile, check-ins, planned sessions, lists that aren't public and
 * memberships of other people's lists, list invites, the calendar feed, user
 * stats, email campaign records and profile photos in Storage.
 *
 * Kept for the community, with the name and photo removed: spots (creator and
 * contributors), events, ratings, public lists, the edit log, reports and the
 * community activity feed. The random user ID stays on these; it points to an
 * account that no longer exists.
 *
 * Every step is idempotent, so a failed run can simply be retried. The Auth
 * account goes last: until then the user can still sign in and retry.
 *
 * Derived data (spot training stats, event interest rosters, community
 * activity for check-ins and plans) is cleaned by the existing triggers on the
 * deleted source documents. Triggers that rebuild activity read the actor's
 * name from `users/{uid}`, which is gone by then.
 */

/** Sign-in must be this recent, like Firebase Auth's own sensitive actions. */
const MAX_AUTH_AGE_SECONDS = 5 * 60;
const BATCH_SIZE = 400;
const SCAN_PAGE_SIZE = 500;

/**
 * @param {Object} params
 * @param {Object|undefined} params.auth `request.auth` of the callable.
 * @param {number=} params.nowSeconds
 * @param {Function} params.HttpsError
 * @return {string} uid
 */
function assertRecentSignIn({auth, nowSeconds, HttpsError}) {
  const uid = auth && auth.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "Log in to delete your account.");
  }
  const authTime = Number(auth.token && auth.token.auth_time);
  const now = nowSeconds ?? Math.floor(Date.now() / 1000);
  if (!Number.isFinite(authTime) || now - authTime > MAX_AUTH_AGE_SECONDS) {
    throw new HttpsError(
        "failed-precondition",
        "requires-recent-login",
    );
  }
  return uid;
}

/**
 * Commits deletes / updates in batches of [BATCH_SIZE].
 * @param {Object} db
 * @return {Object} `add(op)` queues `op(batch)`, `flush()` commits the rest,
 *     `count()` is the number of queued operations.
 */
function batcher(db) {
  let batch = db.batch();
  let pending = 0;
  let total = 0;
  return {
    async add(op) {
      op(batch);
      pending++;
      total++;
      if (pending >= BATCH_SIZE) {
        await batch.commit();
        batch = db.batch();
        pending = 0;
      }
    },
    async flush() {
      if (pending > 0) await batch.commit();
      batch = db.batch();
      pending = 0;
    },
    count: () => total,
  };
}

/**
 * Applies [update] (an object, or a function of the doc data returning an
 * object or null) to every doc of `collection` where `field == uid`.
 * @return {Promise<number>} Docs written.
 */
async function updateWhere(db, collection, field, uid, update) {
  const snap = await db.collection(collection).where(field, "==", uid).get();
  const b = batcher(db);
  for (const doc of snap.docs) {
    const fields = typeof update === "function" ?
      update(doc.data() || {}) :
      update;
    if (!fields) continue;
    await b.add((batch) => batch.update(doc.ref, fields));
  }
  await b.flush();
  return b.count();
}

/**
 * Deletes every doc of `collection` where `field == uid`.
 * @return {Promise<number>}
 */
async function deleteWhere(db, collection, field, uid) {
  const snap = await db.collection(collection).where(field, "==", uid).get();
  const b = batcher(db);
  for (const doc of snap.docs) {
    await b.add((batch) => batch.delete(doc.ref));
  }
  await b.flush();
  return b.count();
}

/**
 * Spots and events: clear `createdByName` where the user created the
 * document, and `userName` in `contributors[]` entries of the user (same
 * propagation as `onUserDisplayNameUpdated`, with no name). `contributors`
 * can't be queried by user, so the whole collection is scanned in pages.
 * @param {Object} db
 * @param {string} collection `spots` or `events`
 * @param {string} uid
 * @return {Promise<number>} Documents written.
 */
async function anonymizeContributions(db, collection, uid) {
  const b = batcher(db);
  let lastDoc = null;
  for (;;) {
    let query = db.collection(collection).limit(SCAN_PAGE_SIZE);
    if (lastDoc) query = query.startAfter(lastDoc);
    const snap = await query.get();
    if (snap.empty) break;
    for (const doc of snap.docs) {
      lastDoc = doc;
      const data = doc.data() || {};
      const fields = {};
      if (data.createdBy === uid && data.createdByName != null) {
        fields.createdByName = null;
      }
      const contributors = data.contributors;
      if (Array.isArray(contributors) &&
          contributors.some(
              (c) => c && c.userId === uid && c.userName != null)) {
        fields.contributors = contributors.map((c) =>
          (c && c.userId === uid ? {...c, userName: null} : c));
      }
      if (Object.keys(fields).length > 0) {
        await b.add((batch) => batch.update(doc.ref, fields));
      }
    }
    if (snap.docs.length < SCAN_PAGE_SIZE) break;
  }
  await b.flush();
  return b.count();
}

/**
 * Lists the user owns: public ones stay (community content, may be linked from
 * events), others are deleted. Memberships in other people's lists are
 * removed.
 * @return {Promise<Object>} `{deleted, kept, membershipsRemoved}`
 */
async function cleanUpSpotLists(db, FieldValue, uid) {
  const owned = await db.collection("spotLists")
      .where("createdBy", "==", uid).get();
  const b = batcher(db);
  let kept = 0;
  let deleted = 0;
  for (const doc of owned.docs) {
    if ((doc.data() || {}).visibility === "public") {
      kept++;
      continue;
    }
    deleted++;
    await b.add((batch) => batch.delete(doc.ref));
  }
  await b.flush();

  let membershipsRemoved = 0;
  for (const field of ["editorIds", "viewerIds"]) {
    const snap = await db.collection("spotLists")
        .where(field, "array-contains", uid).get();
    for (const doc of snap.docs) {
      membershipsRemoved++;
      await b.add((batch) =>
        batch.update(doc.ref, {[field]: FieldValue.arrayRemove(uid)}));
    }
  }
  await b.flush();
  return {deleted, kept, membershipsRemoved};
}

/**
 * Calendar feed: `calendarFeeds/{uid}` and its `calendarFeedByToken` entries.
 * @return {Promise<number>}
 */
async function deleteCalendarFeed(db, uid) {
  let n = await deleteWhere(db, "calendarFeedByToken", "userId", uid);
  const feedRef = db.collection("calendarFeeds").doc(uid);
  if ((await feedRef.get()).exists) {
    await feedRef.delete();
    n++;
  }
  return n;
}

/**
 * `emailCampaigns/{id}/recipients/{uid}` for every campaign.
 * @return {Promise<number>}
 */
async function deleteEmailRecipientRecords(db, uid) {
  const campaigns = await db.collection("emailCampaigns").get();
  let n = 0;
  for (const campaign of campaigns.docs) {
    const ref = campaign.ref.collection("recipients").doc(uid);
    if ((await ref.get()).exists) {
      await ref.delete();
      n++;
    }
  }
  return n;
}

/**
 * Deletes the account of [uid] and everything personal to it.
 *
 * @param {Object} deps
 * @param {Object} deps.db Firestore
 * @param {Object} deps.FieldValue
 * @param {Object} deps.auth firebase-admin Auth
 * @param {Object} deps.bucket Storage bucket
 * @param {Function} deps.HttpsError
 * @param {string} uid
 * @return {Promise<Object>} Counts per step, for the logs.
 */
async function deleteUserAccount(deps, uid) {
  const {db, FieldValue, auth, bucket, HttpsError} = deps;
  const userRef = db.collection("users").doc(uid);
  const userSnap = await userRef.get();
  if (userSnap.exists && (userSnap.data() || {}).isAdmin === true) {
    throw new HttpsError(
        "failed-precondition",
        "admin-account",
    );
  }

  const summary = {};

  // 1. Tombstone and profile first: triggers that run during the steps below
  // look up the user's name in `users/{uid}` and must find nothing, and must
  // not rebuild `userStats/{uid}` (see recomputeUserStats). The tombstone
  // holds no personal data besides the random user ID.
  await db.collection(DELETED_ACCOUNTS_COLLECTION).doc(uid).set({
    deletedAt: FieldValue.serverTimestamp(),
  });
  await db.recursiveDelete(userRef);
  await db.collection("publicProfiles").doc(uid).delete();

  // 2. Kept community content: remove the name and photo.
  summary.spots = await anonymizeContributions(db, "spots", uid);
  summary.events = await anonymizeContributions(db, "events", uid);
  summary.ratings = await updateWhere(db, "ratings", "userId", uid,
      (d) => (d.displayName != null || d.photoURL != null ?
        {displayName: null, photoURL: null} : null));
  summary.auditLog = await updateWhere(db, "auditLog", "userId", uid,
      (d) => (d.userName != null ? {userName: null} : null));
  // Suggestions a moderator applied: the moderator is `userId`, the user who
  // suggested the change is `metadata.contributor`.
  summary.auditLogContributor = await updateWhere(db, "auditLog",
      "metadata.contributor.userId", uid,
      (d) => (d.metadata && d.metadata.contributor &&
        d.metadata.contributor.userName != null ?
        {"metadata.contributor.userName": null} : null));
  // Ratings an admin deleted: the rater is `metadata.rater`.
  summary.auditLogRater = await updateWhere(db, "auditLog",
      "metadata.rater.userId", uid,
      (d) => (d.metadata && d.metadata.rater &&
        d.metadata.rater.userName != null ?
        {"metadata.rater.userName": null} : null));
  // Check-ins, training plans and RSVPs an admin deleted: the person is
  // `metadata.owner`, and check-in and plan entries keep their comment.
  summary.auditLogOwner = await updateWhere(db, "auditLog",
      "metadata.owner.userId", uid,
      (d) => {
        const m = d.metadata || {};
        const update = {};
        if (m.owner && m.owner.userName != null) {
          update["metadata.owner.userName"] = null;
        }
        if (m.comment != null) update["metadata.comment"] = null;
        return Object.keys(update).length ? update : null;
      });
  for (const reports of ["spotReports", "eventReports"]) {
    summary[reports] = await updateWhere(db, reports, "reporterUserId", uid,
        {reporterName: null, reporterEmail: null});
    summary[`${reports}Reviewed`] = await updateWhere(db, reports,
        "reviewedBy", uid, {reviewedByName: null});
  }
  summary.communityActivity = await updateWhere(db, "communityActivity",
      "actorUserId", uid, {actorDisplayName: null, actorPhotoURL: null});

  // 3. Personal data. Deleting check-ins and plans also clears the training
  // stats rosters and their activity entries through the existing triggers.
  summary.checkIns = await deleteWhere(db, "spotCheckIns", "userId", uid);
  summary.trainingPlans =
    await deleteWhere(db, "spotTrainingPlans", "userId", uid);
  summary.spotLists = await cleanUpSpotLists(db, FieldValue, uid);
  summary.invitesReceived =
    await deleteWhere(db, "spotListInvites", "inviteeUid", uid);
  summary.invitesSent =
    await deleteWhere(db, "spotListInvites", "inviterUid", uid);
  summary.calendarFeed = await deleteCalendarFeed(db, uid);
  // API keys stay, but are no longer linked to this user. draftsUserId is the
  // link's old name.
  summary.apiClients = 0;
  for (const field of ["linkedUserId", "draftsUserId"]) {
    summary.apiClients += await updateWhere(db, "apiClients", field, uid,
        {[field]: null});
  }
  summary.emailRecords = await deleteEmailRecipientRecords(db, uid);
  await db.collection("userStats").doc(uid).delete();

  // 4. Storage: draft photos, profile photos and the rest of users/{uid}/.
  await bucket.deleteFiles({prefix: `users/${uid}/`});
  await bucket.deleteFiles({prefix: `userDrafts/${uid}/`});

  // 5. The sign-in account, last.
  try {
    await auth.deleteUser(uid);
  } catch (error) {
    if (!error || error.code !== "auth/user-not-found") throw error;
  }
  return summary;
}

module.exports = {
  MAX_AUTH_AGE_SECONDS,
  assertRecentSignIn,
  deleteUserAccount,
};
