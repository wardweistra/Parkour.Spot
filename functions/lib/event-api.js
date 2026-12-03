/**
 * Read-only event lookups for API clients (/api/v1).
 */

const {SpotApiError} = require("./spot-api");
const {isEventPast} = require("./event-map-pins");
const {resolveApiImageUrls} = require("./url-helpers");

const EVENTS_COLLECTION = "events";
const PUBLIC_ORIGIN = "https://parkour.spot";
const MAX_EXTERNAL_ID_LENGTH = 128;

/**
 * @param {*} value
 * @return {string|null}
 */
function trimmedOrNull(value) {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : null;
}

/**
 * @param {*} value
 * @return {string|null}
 */
function isoOrNull(value) {
  return value && typeof value.toDate === "function" ?
    value.toDate().toISOString() :
    null;
}

/**
 * @param {*} value
 * @return {string[]}
 */
function stringList(value) {
  return Array.isArray(value) ?
    value.map(trimmedOrNull).filter((item) => item !== null) :
    [];
}

/**
 * @param {Object} data
 * @return {Object|null}
 */
function serializeLocation(data) {
  const resolved = data.resolvedLocation;
  if (!resolved || typeof resolved !== "object") return null;
  if (!Number.isFinite(resolved.latitude) ||
      !Number.isFinite(resolved.longitude)) {
    return null;
  }
  return {
    latitude: resolved.latitude,
    longitude: resolved.longitude,
    address: resolved.source === "venue" ? trimmedOrNull(data.address) : null,
    city: trimmedOrNull(resolved.city),
    countryCode: trimmedOrNull(resolved.countryCode),
    spotId: trimmedOrNull(resolved.spotId),
  };
}

/**
 * Public event payload. Fields are listed one by one so that internal and
 * moderation fields never reach API clients. Absent values are null.
 * @param {string} id
 * @param {Object} data
 * @return {Object}
 */
function serializeEventForApi(id, data) {
  const sourceId = trimmedOrNull(data.eventSourceId);
  return {
    id,
    url: `${PUBLIC_ORIGIN}/event/${encodeURIComponent(id)}`,
    title: trimmedOrNull(data.title) || "",
    description: trimmedOrNull(data.description),
    websiteUrl: trimmedOrNull(data.websiteUrl),
    startAt: isoOrNull(data.startAt),
    endAt: isoOrNull(data.endAt),
    isDateOnly: data.isDateOnly === true,
    timeZone: trimmedOrNull(data.timeZone),
    location: serializeLocation(data),
    spotIds: stringList(data.spotIds),
    spotListIds: stringList(data.spotListIds),
    imageUrls: stringList(data.imageUrls),
    source: sourceId ?
      {id: sourceId, name: trimmedOrNull(data.eventSourceName)} :
      null,
    parkourScoreEventIds: stringList(data.parkourScoreEventIds),
    duplicateOf: trimmedOrNull(data.duplicateOf),
    updatedAt: isoOrNull(data.updatedAt),
  };
}

/**
 * Neither hidden nor a duplicate of another event.
 * @param {Object} data
 * @return {boolean}
 */
function isCanonicalVisible(data) {
  return data.hidden !== true && trimmedOrNull(data.duplicateOf) === null;
}

/**
 * @param {Object} data
 * @return {number}
 */
function startMillis(data) {
  return data.startAt && typeof data.startAt.toDate === "function" ?
    data.startAt.toDate().getTime() :
    0;
}

/**
 * Native events first, then the oldest, so the answer is stable when more than
 * one event carries the same external id.
 * @param {Object} left
 * @param {Object} right
 * @return {number}
 */
function compareCarriers(left, right) {
  const leftImported = trimmedOrNull(left.data.eventSourceId) ? 1 : 0;
  const rightImported = trimmedOrNull(right.data.eventSourceId) ? 1 : 0;
  if (leftImported !== rightImported) return leftImported - rightImported;
  const byCreated = (isoOrNull(left.data.createdAt) || "")
      .localeCompare(isoOrNull(right.data.createdAt) || "");
  return byCreated !== 0 ? byCreated : left.id.localeCompare(right.id);
}

/**
 * @param {*} raw
 * @return {boolean}
 */
function parseIncludePast(raw) {
  if (raw === undefined || raw === "false") return false;
  if (raw === "true") return true;
  throw new SpotApiError(400, "includePast must be true or false");
}

/**
 * @param {Object} deps
 * @param {FirebaseFirestore.Firestore} deps.db
 * @param {Object} deps.bucket
 * @param {function(): Date=} deps.now
 * @return {Object}
 */
function createEventApi({db, bucket, now = () => new Date()}) {
  /**
   * @param {string} id
   * @param {Object} data
   * @return {Promise<Object>}
   */
  async function toResponse(id, data) {
    const event = serializeEventForApi(id, data);
    event.imageUrls = await resolveApiImageUrls(event.imageUrls, bucket);
    return event;
  }

  /**
   * Events linked directly to a spot, by start time. Includes imports that
   * still await review; leaves out hidden events and duplicates.
   * @param {string} spotId
   * @param {Object=} options
   * @param {string=} options.includePast
   * @return {Promise<Object>}
   */
  async function listEventsForSpot(spotId, {includePast} = {}) {
    const withPast = parseIncludePast(includePast);
    const trimmed = trimmedOrNull(spotId);
    if (!trimmed) throw new SpotApiError(400, "spotId is required");
    const spotSnap = await db.collection("spots").doc(trimmed).get();
    if (!spotSnap.exists) throw new SpotApiError(404, "Spot not found");

    const snapshot = await db.collection(EVENTS_COLLECTION)
        .where("spotIds", "array-contains", trimmed)
        .get();
    const at = now();
    const matching = snapshot.docs
        .map((doc) => ({id: doc.id, data: doc.data() || {}}))
        .filter(({data}) => isCanonicalVisible(data))
        .filter(({data}) => withPast || !isEventPast(data, at))
        .sort((a, b) => startMillis(a.data) - startMillis(b.data) ||
          a.id.localeCompare(b.id));
    const events = await Promise.all(
        matching.map(({id, data}) => toResponse(id, data)),
    );
    return {events, totalCount: events.length};
  }

  /**
   * A duplicate is returned with `duplicateOf` set, so clients can follow it.
   * @param {string} eventId
   * @return {Promise<Object>}
   */
  async function getEventForApi(eventId) {
    const trimmed = trimmedOrNull(eventId);
    if (!trimmed) throw new SpotApiError(400, "eventId is required");
    const snap = await db.collection(EVENTS_COLLECTION).doc(trimmed).get();
    const data = snap.exists ? snap.data() || {} : null;
    if (!data || data.hidden === true) {
      throw new SpotApiError(404, "Event not found");
    }
    return toResponse(snap.id, data);
  }

  /**
   * The visible, non-duplicate event that carries this ParkourScore id. Links
   * between duplicates are not followed: no carrier means not found.
   * @param {*} parkourScoreEventId
   * @return {Promise<Object>}
   */
  async function findEventByParkourScoreId(parkourScoreEventId) {
    const trimmed = trimmedOrNull(parkourScoreEventId);
    if (!trimmed || trimmed.length > MAX_EXTERNAL_ID_LENGTH) {
      throw new SpotApiError(
          400,
          "Query param parkourScoreEventId is required " +
          `(at most ${MAX_EXTERNAL_ID_LENGTH} characters)`,
      );
    }
    const snapshot = await db.collection(EVENTS_COLLECTION)
        .where("parkourScoreEventIds", "array-contains", trimmed)
        .get();
    const [carrier] = snapshot.docs
        .map((doc) => ({id: doc.id, data: doc.data() || {}}))
        .filter(({data}) => isCanonicalVisible(data))
        .sort(compareCarriers);
    if (!carrier) throw new SpotApiError(404, "Event not found");
    return toResponse(carrier.id, carrier.data);
  }

  return {listEventsForSpot, getEventForApi, findEventByParkourScoreId};
}

module.exports = {createEventApi, serializeEventForApi};
