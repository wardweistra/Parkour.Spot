/* eslint-disable max-len */
/**
 * Fan-out in-app notifications when a community event becomes visible near
 * users' enabled locations of interest (native create, or sync after review).
 */

const {
  findUserIdsNearPoint,
  filterUserIdsByFlag,
} = require("./nearby-audience");
const {
  isEventPast,
  loadEventMainCoordinates,
} = require("./event-map-pins");
const {deliverNotifications} = require("./deliver-notification");
const EXTERNAL_EVENT_SYNC_CREATED_BY = "external-event-sync";

/** @type {string} Stable id for client-side localization */
const NOTIFICATION_KIND_NEARBY_NEW_EVENT = "nearby_new_event";

/**
 * @param {object} eventData
 * @return {boolean}
 */
function isNativeEvent(eventData) {
  if (!eventData) {
    return false;
  }
  const sourceId = eventData.eventSourceId;
  return typeof sourceId !== "string" || sourceId.trim() === "";
}

/**
 * @param {object} eventData
 * @return {boolean}
 */
function hasDuplicateOf(eventData) {
  const duplicateOf = eventData && eventData.duplicateOf;
  return typeof duplicateOf === "string" && duplicateOf.trim().length > 0;
}

/**
 * Hidden, duplicate, or past events are not shown on the map.
 * @param {object} eventData
 * @param {Date=} now
 * @return {boolean}
 */
function isEventVisuallyEligible(eventData, now) {
  if (!eventData) {
    return false;
  }
  if (eventData.hidden === true) {
    return false;
  }
  if (hasDuplicateOf(eventData)) {
    return false;
  }
  if (isEventPast(eventData, now)) {
    return false;
  }
  return true;
}

/**
 * Native create (not Create Native), or needsModeratorReview true → false.
 * Never twice: an event with `announcedAt` has already been announced.
 * @param {object} options
 * @param {object|null|undefined} options.beforeData
 * @param {object} options.afterData
 * @param {Date=} options.now
 * @return {boolean}
 */
function shouldFanOutNearbyNewEventNotifications({
  beforeData,
  afterData,
  now,
} = {}) {
  if (!isEventVisuallyEligible(afterData, now)) {
    return false;
  }
  if (afterData.announcedAt != null) {
    return false;
  }
  if (afterData.createdFromCreateNative === true) {
    return false;
  }
  const isCreate = beforeData == null;
  if (isCreate && isNativeEvent(afterData)) {
    return true;
  }
  if (!isCreate &&
      beforeData.needsModeratorReview === true &&
      afterData.needsModeratorReview === false) {
    return true;
  }
  return false;
}

/**
 * @param {object} eventData
 * @return {{eventName: string}}
 */
function buildTemplateArgs(eventData) {
  const eventName = typeof eventData.title === "string" ?
    eventData.title.trim() :
    "";
  return {eventName};
}

/**
 * @param {object} eventData
 * @return {string}
 */
function excludeUserIdFromEvent(eventData) {
  const createdBy = typeof eventData.createdBy === "string" ?
    eventData.createdBy.trim() :
    "";
  if (!createdBy || createdBy === EXTERNAL_EVENT_SYNC_CREATED_BY) {
    return "";
  }
  return createdBy;
}

/**
 * Writes per-user notifications for a newly visible community event.
 * @param {object} options
 * @param {object} options.db Firestore instance
 * @param {object} options.FieldValue admin FieldValue
 * @param {string} options.eventId
 * @param {object|null|undefined} options.beforeData
 * @param {object} options.eventData after snapshot fields
 * @param {Date=} options.now
 * @return {Promise<Object>} result with skipped or notified count
 */
async function fanOutNearbyNewEventNotifications({
  db,
  FieldValue,
  eventId,
  beforeData,
  eventData,
  now,
}) {
  if (!shouldFanOutNearbyNewEventNotifications({
    beforeData,
    afterData: eventData,
    now,
  })) {
    console.log("Nearby new-event notifications skipped:", {
      eventId,
      reason: "event not eligible (not native create / create native / not newly reviewed / hidden / duplicate / past)",
    });
    return {skipped: true};
  }

  return announceToNearbyUsers({db, FieldValue, eventId, eventData});
}

/**
 * Sets `announcedAt` unless another run already did. Returns whether this
 * run owns the announcement.
 * @param {object} db
 * @param {object} FieldValue
 * @param {string} eventId
 * @return {Promise<boolean>}
 */
async function claimEventAnnouncement(db, FieldValue, eventId) {
  const ref = db.collection("events").doc(eventId);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) return false;
    const data = snap.data() || {};
    if (data.announcedAt != null) return false;
    tx.update(ref, {announcedAt: FieldValue.serverTimestamp()});
    return true;
  });
}

/**
 * Announces an event that a moderator just resolved, if it is visible,
 * upcoming and not announced yet. The resolve callable decides whether the
 * cluster was announced before; this only guards against repeats.
 * @param {object} options
 * @param {object} options.db
 * @param {object} options.FieldValue
 * @param {string} options.eventId
 * @param {Date=} options.now
 * @return {Promise<Object>}
 */
async function announceResolvedEvent({db, FieldValue, eventId, now}) {
  const snap = await db.collection("events").doc(eventId).get();
  if (!snap.exists) return {skipped: true};
  const eventData = snap.data() || {};
  if (eventData.announcedAt != null ||
      eventData.needsModeratorReview === true ||
      !isEventVisuallyEligible(eventData, now)) {
    console.log("Resolved event not announced:", {eventId});
    return {skipped: true};
  }
  return announceToNearbyUsers({db, FieldValue, eventId, eventData});
}

/**
 * Claims the announcement, then notifies users near the event.
 * @param {object} options
 * @return {Promise<Object>}
 */
async function announceToNearbyUsers({db, FieldValue, eventId, eventData}) {
  if (!await claimEventAnnouncement(db, FieldValue, eventId)) {
    console.log("Nearby new-event notifications skipped:", {
      eventId,
      reason: "already announced",
    });
    return {skipped: true};
  }

  const coords = await loadEventMainCoordinates(db, eventData);
  if (!coords) {
    console.log("Nearby new-event notifications skipped:", {
      eventId,
      reason: "no resolvable main coordinates",
    });
    return {skipped: true};
  }

  const {latitude: lat, longitude: lng} = coords;
  const excludeUserId = excludeUserIdFromEvent(eventData);
  console.log("Event visible, checking nearby locationsOfInterest:", {
    eventId,
    latitude: lat,
    longitude: lng,
  });

  const {userIds, matchedLocationCount} = await findUserIdsNearPoint({
    db,
    lat,
    lng,
    excludeUserId,
  });
  const usersToNotify = await filterUserIdsByFlag(
      db, userIds, "notifyEventsNearby",
  );
  console.log("Found locationsOfInterest and resolved notification audience:", {
    eventId,
    locationsOfInterestCount: matchedLocationCount,
    candidateUserCount: userIds.length,
    usersToNotifyCount: usersToNotify.length,
    usersToNotify,
  });
  if (usersToNotify.length === 0) {
    return {notified: 0};
  }

  const templateArgs = buildTemplateArgs(eventData);
  await deliverNotifications({
    db,
    FieldValue,
    userIds: usersToNotify,
    payload: {
      notificationKind: NOTIFICATION_KIND_NEARBY_NEW_EVENT,
      templateArgs,
      deeplinkKind: "event",
      deeplinkId: eventId,
    },
  });

  console.log("Nearby new-event notifications:", {
    eventId,
    candidateCount: userIds.length,
    notified: usersToNotify.length,
  });

  return {notified: usersToNotify.length};
}

/**
 * Whether a write changed nothing but `announcedAt`.
 * @param {object|null} beforeData
 * @param {object|null} afterData
 * @return {boolean}
 */
function onlyAnnouncedAtChanged(beforeData, afterData) {
  if (!beforeData || !afterData) return false;
  if (beforeData.announcedAt != null || afterData.announcedAt == null) {
    return false;
  }
  const keys = new Set([...Object.keys(beforeData), ...Object.keys(afterData)]);
  keys.delete("announcedAt");
  for (const key of keys) {
    if (JSON.stringify(beforeData[key]) !== JSON.stringify(afterData[key])) {
      return false;
    }
  }
  return true;
}

module.exports = {
  fanOutNearbyNewEventNotifications,
  announceResolvedEvent,
  claimEventAnnouncement,
  onlyAnnouncedAtChanged,
  shouldFanOutNearbyNewEventNotifications,
  isNativeEvent,
  isEventVisuallyEligible,
  buildTemplateArgs,
  excludeUserIdFromEvent,
  EXTERNAL_EVENT_SYNC_CREATED_BY,
  NOTIFICATION_KIND_NEARBY_NEW_EVENT,
};
