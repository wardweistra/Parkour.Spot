"use strict";

/**
 * What blocks an admin from deleting a spot (`getSpotDeleteBlockers`).
 *
 * Counts only, so the admin's "Delete spot" dialog can include check-ins,
 * planned sessions, spot lists and people's "Been here" / "Want to visit"
 * that are private to their owners without giving admins read access to
 * them. Spot reports are listed by the app
 * itself: staff can read them.
 */

/**
 * Each blocker: the collection, the field that links it to the spot, and
 * the query operator.
 */
const SPOT_DELETE_BLOCKERS = Object.freeze({
  ratings: {collection: "ratings", field: "spotId", op: "=="},
  duplicateSpots: {collection: "spots", field: "duplicateOf", op: "=="},
  checkIns: {collection: "spotCheckIns", field: "spotId", op: "=="},
  trainingPlans: {collection: "spotTrainingPlans", field: "spotId", op: "=="},
  // `spotIds` is kept in sync with sections by the app.
  spotLists: {collection: "spotLists", field: "spotIds", op: "array-contains"},
  // Every event that links the spot, hidden, duplicate and past ones too.
  events: {collection: "events", field: "spotIds", op: "array-contains"},
  // "Been here" and "Want to visit", on each user's profile.
  visited: {collection: "users", field: "visited", op: "array-contains"},
  wantToVisit: {
    collection: "users", field: "wantToVisit", op: "array-contains",
  },
});

/**
 * @param {FirebaseFirestore.Firestore} db
 * @param {string} spotId
 * @return {Promise<Object<string, number>>} A count per blocker key.
 */
async function countSpotDeleteBlockers(db, spotId) {
  const id = typeof spotId === "string" ? spotId.trim() : "";
  if (!id) throw new Error("spotId is required");
  const entries = Object.entries(SPOT_DELETE_BLOCKERS);
  const counts = await Promise.all(entries.map(async ([, b]) => {
    const snap = await db.collection(b.collection)
        .where(b.field, b.op, id)
        .count()
        .get();
    const count = snap.data().count;
    if (typeof count !== "number" || !Number.isFinite(count)) {
      throw new Error(`No count for ${b.collection}`);
    }
    return count;
  }));
  const result = {};
  entries.forEach(([key], i) => {
    result[key] = counts[i];
  });
  return result;
}

module.exports = {SPOT_DELETE_BLOCKERS, countSpotDeleteBlockers};
