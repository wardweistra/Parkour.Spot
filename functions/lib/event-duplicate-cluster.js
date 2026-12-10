/* eslint-disable max-len */
/**
 * Resolve a cluster of duplicate events in one transaction: create or update
 * the native event, mark every other event in the cluster as its duplicate,
 * clear moderator review flags, and decide whether nearby users still need to
 * hear about the event.
 */

const {buildDuplicateReviewSnapshot} = require("./event-duplicate-review");

const MAX_CLUSTER_EVENTS = 25;
const MAX_TITLE = 200;
const MAX_DESCRIPTION = 2000;
const MAX_IMAGES = 20;
const MAX_SPOTS = 50;
const MAX_LISTS = 10;
const MAX_PARKOUR_SCORE_IDS = 50;
const MAX_WEBSITE = 2048;
const MAX_ADDRESS = 500;

/**
 * @param {*} value
 * @return {string}
 */
function trimmed(value) {
  return typeof value === "string" ? value.trim() : "";
}

/**
 * @param {*} value
 * @param {number} max
 * @return {string[]}
 */
function uniqueStrings(value, max) {
  if (!Array.isArray(value)) return [];
  const out = [];
  for (const item of value) {
    const s = trimmed(item);
    if (s && !out.includes(s)) out.push(s);
    if (out.length >= max) break;
  }
  return out;
}

/**
 * @param {Object} data
 * @return {boolean}
 */
function isNativeEventData(data) {
  return !trimmed(data && data.eventSourceId);
}

/**
 * @param {Object} data
 * @return {string}
 */
function duplicateOfOf(data) {
  return trimmed(data && data.duplicateOf);
}

/**
 * @param {*} value ISO string or epoch millis
 * @return {Date|null}
 */
function parseInstant(value) {
  if (value == null || value === "") return null;
  const date = typeof value === "number" ? new Date(value) : new Date(String(value));
  return Number.isNaN(date.getTime()) ? null : date;
}

/**
 * @param {*} value
 * @return {number|null}
 */
function finiteNumber(value) {
  return typeof value === "number" && Number.isFinite(value) ? value : null;
}

/**
 * Validates the callable payload. Throws via [fail] with a readable message.
 * @param {Object} data request.data
 * @param {function(string, string): Error} fail
 * @return {Object} normalized input
 */
function normalizeResolutionInput(data, fail) {
  const input = data && typeof data === "object" ? data : {};
  const seedEventId = trimmed(input.seedEventId);
  if (!seedEventId) throw fail("invalid-argument", "seedEventId is required");

  const eventIds = uniqueStrings(input.eventIds, MAX_CLUSTER_EVENTS + 1);
  if (eventIds.length === 0) {
    throw fail("invalid-argument", "eventIds must list at least one event");
  }
  if (eventIds.length > MAX_CLUSTER_EVENTS) {
    throw fail("invalid-argument", `A cluster can hold at most ${MAX_CLUSTER_EVENTS} events`);
  }
  if (!eventIds.includes(seedEventId)) {
    throw fail("invalid-argument", "eventIds must include the seed event");
  }

  const baseEventId = trimmed(input.baseEventId) || null;
  if (baseEventId && !eventIds.includes(baseEventId)) {
    throw fail("invalid-argument", "The base event must be part of the cluster");
  }

  const result = normalizeResultFields(input.result, fail);
  return {seedEventId, eventIds, baseEventId, result};
}

/**
 * Normalizes the edited event the moderator wants to keep.
 *
 * Where follows the event rule: linked lists, else linked spots, else a pin.
 * @param {Object} raw
 * @param {function(string, string): Error} fail
 * @return {Object}
 */
function normalizeResultFields(raw, fail) {
  const r = raw && typeof raw === "object" ? raw : {};
  const title = trimmed(r.title);
  if (!title) throw fail("invalid-argument", "The event needs a title");
  if (title.length > MAX_TITLE) {
    throw fail("invalid-argument", `Title is longer than ${MAX_TITLE} characters`);
  }
  const description = trimmed(r.description);
  if (description.length > MAX_DESCRIPTION) {
    throw fail("invalid-argument", `Description is longer than ${MAX_DESCRIPTION} characters`);
  }
  const websiteUrl = trimmed(r.websiteUrl);
  if (websiteUrl &&
      (websiteUrl.length > MAX_WEBSITE || !/^https?:\/\/.+$/i.test(websiteUrl))) {
    throw fail("invalid-argument", "Website must be an http(s) link");
  }

  const startAt = parseInstant(r.startAt);
  if (!startAt) throw fail("invalid-argument", "The event needs a start time");
  const endAt = parseInstant(r.endAt);
  if (endAt && endAt.getTime() < startAt.getTime()) {
    throw fail("invalid-argument", "The end is before the start");
  }

  const spotListIds = uniqueStrings(r.spotListIds, MAX_LISTS + 1);
  if (spotListIds.length > MAX_LISTS) {
    throw fail("invalid-argument", `At most ${MAX_LISTS} spot lists`);
  }
  let spotIds = uniqueStrings(r.spotIds, MAX_SPOTS + 1);
  if (spotIds.length > MAX_SPOTS) {
    throw fail("invalid-argument", `At most ${MAX_SPOTS} spots`);
  }
  if (spotListIds.length > 0) spotIds = [];

  let latitude = finiteNumber(r.latitude);
  let longitude = finiteNumber(r.longitude);
  let address = trimmed(r.address);
  const hasLinks = spotIds.length > 0 || spotListIds.length > 0;
  const hasPin = latitude != null && longitude != null &&
    latitude >= -90 && latitude <= 90 &&
    longitude >= -180 && longitude <= 180 &&
    !(latitude === 0 && longitude === 0);
  if (hasLinks || !hasPin) {
    latitude = null;
    longitude = null;
    address = "";
  } else if (!address) {
    address = `${latitude.toFixed(5)}, ${longitude.toFixed(5)}`;
  }
  if (address.length > MAX_ADDRESS) address = address.slice(0, MAX_ADDRESS);

  const countryCode = trimmed(r.countryCode).toUpperCase();

  return {
    title,
    description,
    websiteUrl,
    imageUrls: uniqueStrings(r.imageUrls, MAX_IMAGES),
    startAt,
    endAt,
    isDateOnly: r.isDateOnly === true,
    timeZone: trimmed(r.timeZone),
    timeZoneSource: trimmed(r.timeZoneSource),
    latitude,
    longitude,
    address,
    city: trimmed(r.city),
    countryCode,
    spotIds,
    spotListIds,
  };
}

/**
 * Whether nearby users have (probably) already been told about this event.
 *
 * `announcedAt` is authoritative. Events from before it existed count as
 * announced when the old rules would have announced them: a native created
 * by hand, or an import a moderator marked reviewed.
 * @param {Object} data
 * @return {boolean}
 */
function eventLooksAnnounced(data) {
  if (!data) return false;
  if (data.announcedAt != null) return true;
  if (isNativeEventData(data)) {
    return data.createdFromCreateNative !== true &&
      data.needsModeratorReview !== true;
  }
  return data.needsModeratorReview === false;
}

/**
 * Pure plan of every write. [events] maps id → data for the cluster;
 * [dependents] maps native id → [{id, data}] of events already marked as its
 * duplicates.
 * @param {Object} options
 * @return {Object}
 */
function planClusterResolution({
  input,
  events,
  dependents,
  fail,
}) {
  const {eventIds, baseEventId, result} = input;

  for (const id of eventIds) {
    const data = events.get(id);
    if (!data) throw fail("not-found", `Event ${id} no longer exists`);
    const dup = duplicateOfOf(data);
    if (dup && dup !== baseEventId) {
      throw fail(
          "failed-precondition",
          `"${trimmed(data.title) || id}" was marked as a duplicate of another event since you opened this page`,
      );
    }
  }

  if (baseEventId) {
    const base = events.get(baseEventId);
    if (!isNativeEventData(base)) {
      throw fail("failed-precondition", "Only a native event can be the base");
    }
    if (duplicateOfOf(base)) {
      throw fail("failed-precondition", "The base event is itself a duplicate");
    }
  }

  const others = eventIds.filter((id) => id !== baseEventId);
  const repointIds = [];
  for (const id of others) {
    for (const dep of dependents.get(id) || []) {
      if (dep.id === baseEventId || eventIds.includes(dep.id)) continue;
      if (!repointIds.includes(dep.id)) repointIds.push(dep.id);
    }
  }

  const parkourScoreEventIds = [];
  const addScoreIds = (data) => {
    for (const id of uniqueStrings(data && data.parkourScoreEventIds, MAX_PARKOUR_SCORE_IDS)) {
      if (!parkourScoreEventIds.includes(id) &&
          parkourScoreEventIds.length < MAX_PARKOUR_SCORE_IDS) {
        parkourScoreEventIds.push(id);
      }
    }
  };
  for (const id of eventIds) addScoreIds(events.get(id));

  let alreadyAnnounced = eventIds.some((id) => eventLooksAnnounced(events.get(id)));
  if (!alreadyAnnounced) {
    for (const list of dependents.values()) {
      if (list.some((dep) => eventLooksAnnounced(dep.data))) {
        alreadyAnnounced = true;
        break;
      }
    }
  }

  return {
    baseEventId,
    result,
    parkourScoreEventIds,
    duplicateIds: others,
    repointIds,
    alreadyAnnounced,
    baseHadAnnouncedAt: Boolean(baseEventId && events.get(baseEventId).announcedAt != null),
  };
}

/**
 * Firestore fields for the base event from a plan.
 * @param {Object} plan
 * @param {Object} deps
 * @return {Object}
 */
function buildBaseFields(plan, {FieldValue, Timestamp}) {
  const r = plan.result;
  const del = FieldValue.delete();
  const isCreate = !plan.baseEventId;
  const orDelete = (value) => (value ? value : (isCreate ? undefined : del));
  const fields = {
    title: r.title,
    description: orDelete(r.description),
    websiteUrl: orDelete(r.websiteUrl),
    imageUrls: r.imageUrls,
    startAt: Timestamp.fromDate(r.startAt),
    endAt: r.endAt ? Timestamp.fromDate(r.endAt) : (isCreate ? undefined : del),
    isDateOnly: r.isDateOnly,
    timeZone: orDelete(r.timeZone),
    timeZoneSource: orDelete(r.timeZoneSource),
    latitude: r.latitude != null ? r.latitude : (isCreate ? undefined : del),
    longitude: r.longitude != null ? r.longitude : (isCreate ? undefined : del),
    address: orDelete(r.address),
    city: orDelete(r.city),
    countryCode: orDelete(r.countryCode),
    spotIds: r.spotIds,
    spotListIds: r.spotListIds,
    parkourScoreEventIds: plan.parkourScoreEventIds,
    needsModeratorReview: false,
    updatedAt: FieldValue.serverTimestamp(),
  };
  if (plan.alreadyAnnounced && !plan.baseHadAnnouncedAt) {
    fields.announcedAt = FieldValue.serverTimestamp();
  }
  for (const key of Object.keys(fields)) {
    if (fields[key] === undefined) delete fields[key];
  }
  return fields;
}

/**
 * Runs the resolution. Returns ids and what happened.
 * @param {Object} options
 * @return {Promise<Object>}
 */
async function resolveEventDuplicateCluster({
  db,
  FieldValue,
  Timestamp,
  fail,
  actorUid,
  data,
}) {
  const input = normalizeResolutionInput(data, fail);
  const eventsRef = db.collection("events");

  return db.runTransaction(async (tx) => {
    const snaps = await tx.getAll(...input.eventIds.map((id) => eventsRef.doc(id)));
    const events = new Map();
    for (const snap of snaps) {
      if (snap.exists) events.set(snap.id, snap.data() || {});
    }

    const dependents = new Map();
    for (const id of input.eventIds) {
      const data = events.get(id);
      if (!data || !isNativeEventData(data)) continue;
      const depSnap = await tx.get(eventsRef.where("duplicateOf", "==", id));
      dependents.set(id, depSnap.docs.map((doc) => ({id: doc.id, data: doc.data() || {}})));
    }

    const plan = planClusterResolution({input, events, dependents, fail});
    const baseFields = buildBaseFields(plan, {FieldValue, Timestamp});

    let baseRef;
    const created = !plan.baseEventId;
    if (created) {
      baseRef = eventsRef.doc();
      tx.set(baseRef, {
        ...baseFields,
        hidden: false,
        createdBy: actorUid,
        createdAt: FieldValue.serverTimestamp(),
        createdFromCreateNative: true,
      });
    } else {
      baseRef = eventsRef.doc(plan.baseEventId);
      tx.update(baseRef, baseFields);
    }

    for (const id of plan.duplicateIds) {
      tx.update(eventsRef.doc(id), {
        duplicateOf: baseRef.id,
        needsModeratorReview: false,
        duplicateReviewBaseline: buildDuplicateReviewSnapshot(events.get(id)),
        duplicateHasPendingChanges: false,
        duplicateChangedFields: FieldValue.delete(),
        updatedAt: FieldValue.serverTimestamp(),
      });
    }
    for (const id of plan.repointIds) {
      tx.update(eventsRef.doc(id), {
        duplicateOf: baseRef.id,
        updatedAt: FieldValue.serverTimestamp(),
      });
    }

    return {
      eventId: baseRef.id,
      created,
      duplicateEventIds: plan.duplicateIds,
      repointedEventIds: plan.repointIds,
      shouldAnnounce: !plan.alreadyAnnounced,
    };
  });
}

module.exports = {
  MAX_CLUSTER_EVENTS,
  normalizeResolutionInput,
  normalizeResultFields,
  eventLooksAnnounced,
  planClusterResolution,
  buildBaseFields,
  resolveEventDuplicateCluster,
};
