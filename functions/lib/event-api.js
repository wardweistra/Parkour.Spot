/**
 * Read-only event lookups for API clients (/api/v1).
 */

const {SpotApiError} = require("./spot-api");
const {isEventPast} = require("./event-map-pins");
const {resolveApiImageUrls} = require("./url-helpers");
const {listShowableEventPinsInBounds} = require("./events-in-bounds");
const {getSearchQueryTokens} = require("./text-processing");

const EVENTS_COLLECTION = "events";
const PUBLIC_ORIGIN = "https://parkour.spot";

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
 * The SUPA Takeover id an event's own sync link carries, or null.
 * @param {Object} data
 * @return {string|null}
 */
function ownSupaTakeoverId(data) {
  const link = data.supaTakeover;
  if (!link || typeof link !== "object" || link.id == null) return null;
  return trimmedOrNull(String(link.id));
}

/**
 * Public event payload. Fields are listed one by one so that internal and
 * moderation fields never reach API clients. Absent values are null.
 * @param {string} id
 * @param {Object} data
 * @param {Object=} options
 * @param {string|null=} options.duplicateSupaTakeoverId SUPA Takeover id of a
 *   duplicate merged into this event, used when it has none of its own.
 * @return {Object}
 */
function serializeEventForApi(id, data, {duplicateSupaTakeoverId = null} = {}) {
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
    supaTakeoverId: ownSupaTakeoverId(data) ||
      trimmedOrNull(duplicateSupaTakeoverId),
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

const MAX_TERM_MATCHES = 500;
const MAX_QUERY_TOKENS = 5;
const DEFAULT_LIMIT = 50;
const MAX_LIMIT = 100;
const GET_ALL_CHUNK = 100;
// Firestore's limit on values in an `in` filter.
const IN_QUERY_CHUNK = 30;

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
 * @param {*} raw
 * @return {number}
 */
function parseLimit(raw) {
  if (raw === undefined) return DEFAULT_LIMIT;
  const parsed = Number(raw);
  if (!Number.isInteger(parsed) || parsed < 1) {
    throw new SpotApiError(400, "limit must be a positive whole number");
  }
  return Math.min(parsed, MAX_LIMIT);
}

/**
 * All four bounds, or none.
 * @param {Object} input
 * @return {{minLat: number, maxLat: number, minLng: number,
 *   maxLng: number}|null}
 */
function parseBounds(input) {
  const keys = ["minLat", "maxLat", "minLng", "maxLng"];
  const given = keys.filter((key) => input[key] !== undefined);
  if (given.length === 0) return null;
  const values = keys.map((key) => Number(input[key]));
  if (given.length < keys.length || !values.every(Number.isFinite)) {
    throw new SpotApiError(
        400,
        "minLat, maxLat, minLng and maxLng must be given together as numbers",
    );
  }
  const [minLat, maxLat, minLng, maxLng] = values;
  if (minLat > maxLat || minLat < -90 || maxLat > 90) {
    throw new SpotApiError(400, "Latitude bounds must be within -90..90");
  }
  return {minLat, maxLat, minLng, maxLng};
}

/**
 * @param {{id: string, data: Object}} left
 * @param {{id: string, data: Object}} right
 * @return {number}
 */
function compareByStart(left, right) {
  return startMillis(left.data) - startMillis(right.data) ||
    left.id.localeCompare(right.id);
}

/**
 * @param {Object} deps
 * @param {FirebaseFirestore.Firestore} deps.db
 * @param {Object} deps.bucket
 * @param {function(): Date=} deps.now
 * @param {function(Object, Object): Promise<Object[]>=} deps.listPinsInBounds
 *   Upcoming event map pins in bounds (see events-in-bounds).
 * @return {Object}
 */
function createEventApi({
  db,
  bucket,
  now = () => new Date(),
  listPinsInBounds = (params, options) =>
    listShowableEventPinsInBounds(db, params, options),
}) {
  /**
   * @param {string} id
   * @param {Object} data
   * @param {Map<string, string>=} duplicateSupaTakeoverIds
   * @return {Promise<Object>}
   */
  async function toResponse(id, data, duplicateSupaTakeoverIds = new Map()) {
    const event = serializeEventForApi(id, data, {
      duplicateSupaTakeoverId: duplicateSupaTakeoverIds.get(id) || null,
    });
    event.imageUrls = await resolveApiImageUrls(event.imageUrls, bucket);
    return event;
  }

  /**
   * SUPA Takeover ids of duplicates merged into originals that have none of
   * their own, as the event page shows them: hidden duplicates don't count,
   * and with several, the lowest duplicate id wins.
   * @param {Array<{id: string, data: Object}>} entries
   * @return {Promise<Map<string, string>>} Original id → takeover id.
   */
  async function duplicateSupaTakeoverIds(entries) {
    const originalIds = entries
        .filter(({data}) => !ownSupaTakeoverId(data) &&
          trimmedOrNull(data.duplicateOf) === null)
        .map(({id}) => id);
    /** @type {Map<string, {duplicateId: string, takeoverId: string}>} */
    const best = new Map();
    for (let i = 0; i < originalIds.length; i += IN_QUERY_CHUNK) {
      const snapshot = await db.collection(EVENTS_COLLECTION)
          .where("duplicateOf", "in", originalIds.slice(i, i + IN_QUERY_CHUNK))
          .select("duplicateOf", "hidden", "supaTakeover")
          .get();
      for (const doc of snapshot.docs) {
        const data = doc.data() || {};
        const takeoverId = ownSupaTakeoverId(data);
        const originalId = trimmedOrNull(data.duplicateOf);
        if (data.hidden === true || !takeoverId || !originalId) continue;
        const known = best.get(originalId);
        if (!known || doc.id.localeCompare(known.duplicateId) < 0) {
          best.set(originalId, {duplicateId: doc.id, takeoverId});
        }
      }
    }
    return new Map(
        [...best].map(([originalId, {takeoverId}]) => [originalId, takeoverId]),
    );
  }

  /**
   * @param {string[]} ids
   * @return {Promise<Array<{id: string, data: Object}>>}
   */
  async function fetchEvents(ids) {
    const out = [];
    for (let i = 0; i < ids.length; i += GET_ALL_CHUNK) {
      const refs = ids.slice(i, i + GET_ALL_CHUNK)
          .map((id) => db.collection(EVENTS_COLLECTION).doc(id));
      const snaps = await db.getAll(...refs);
      for (const snap of snaps) {
        if (snap.exists) out.push({id: snap.id, data: snap.data() || {}});
      }
    }
    return out;
  }

  /**
   * Ids of indexed (upcoming, visible) events matching every query word, as a
   * prefix of a word in the title or city.
   * @param {string[]} tokens
   * @return {Promise<Set<string>>}
   */
  async function eventIdsMatchingWords(tokens) {
    let matching = null;
    for (const token of tokens) {
      const snapshot = await db.collection("eventSearchTerms")
          .where("term", ">=", token)
          .where("term", "<", token + "")
          .limit(MAX_TERM_MATCHES)
          .get();
      const ids = new Set();
      for (const doc of snapshot.docs) {
        const eventId = trimmedOrNull((doc.data() || {}).eventId);
        if (eventId) ids.add(eventId);
      }
      matching = matching === null ?
        ids :
        new Set([...matching].filter((id) => ids.has(id)));
      if (matching.size === 0) break;
    }
    return matching || new Set();
  }

  /**
   * Searches events by spot, words and/or map area; every given parameter
   * must match. Hidden events and duplicates are left out. Past events are
   * only available with spotId: word and area search cover upcoming events.
   * @param {Object} input Raw query parameters.
   * @return {Promise<{events: Object[], totalCount: number,
   *   shownCount: number}>}
   */
  async function searchEventsForApi(input = {}) {
    const query = typeof input.q === "string" ? input.q.trim() : "";
    if (input.q !== undefined && query.length < 2) {
      throw new SpotApiError(400, "q must be at least 2 characters");
    }
    const spotId = input.spotId === undefined ?
      null :
      trimmedOrNull(input.spotId);
    if (input.spotId !== undefined && !spotId) {
      throw new SpotApiError(400, "spotId must not be empty");
    }
    const bounds = parseBounds(input);
    const includePast = parseIncludePast(input.includePast);
    const limit = parseLimit(input.limit);
    if (!query && !spotId && !bounds) {
      throw new SpotApiError(
          400,
          "Give at least one of q, spotId, or minLat, maxLat, minLng, maxLng",
      );
    }
    if (includePast && !spotId) {
      throw new SpotApiError(400, "includePast=true requires spotId");
    }

    const at = now();
    // Narrowest sets first; each later one filters the ids found so far.
    /** @type {Set<string>|null} */
    let ids = null;
    /** @type {Map<string, Object>} */
    const loaded = new Map();
    if (spotId) {
      const spotSnap = await db.collection("spots").doc(spotId).get();
      if (!spotSnap.exists) throw new SpotApiError(404, "Spot not found");
      const snapshot = await db.collection(EVENTS_COLLECTION)
          .where("spotIds", "array-contains", spotId)
          .get();
      for (const doc of snapshot.docs) loaded.set(doc.id, doc.data() || {});
      ids = new Set(loaded.keys());
    }
    if (query) {
      const tokens = getSearchQueryTokens(query).slice(0, MAX_QUERY_TOKENS);
      const matching = tokens.length > 0 ?
        await eventIdsMatchingWords(tokens) :
        new Set();
      ids = ids === null ?
        matching :
        new Set([...ids].filter((id) => matching.has(id)));
    }
    /** @type {Map<string, number>} */
    const pinStart = new Map();
    if (bounds && (ids === null || ids.size > 0)) {
      const pins = await listPinsInBounds(bounds, {now: at});
      for (const pin of pins) {
        const start = Date.parse(pin.startAt);
        const known = pinStart.get(pin.eventId);
        if (known === undefined || start < known) {
          pinStart.set(pin.eventId, start);
        }
      }
      ids = ids === null ?
        new Set(pinStart.keys()) :
        new Set([...ids].filter((id) => pinStart.has(id)));
    }

    // Area only: pins exist just for visible, upcoming, non-duplicate events,
    // so they give the count; load only the page shown.
    const areaOnly = bounds && !spotId && !query;
    let candidates;
    let totalCount;
    if (areaOnly) {
      const ordered = [...ids].sort((a, b) =>
        pinStart.get(a) - pinStart.get(b) || a.localeCompare(b));
      candidates = await fetchEvents(ordered.slice(0, limit));
      totalCount = ordered.length;
    } else {
      const missing = [...ids].filter((id) => !loaded.has(id));
      const fetched = await fetchEvents(missing);
      candidates = [
        ...[...ids].filter((id) => loaded.has(id))
            .map((id) => ({id, data: loaded.get(id)})),
        ...fetched,
      ];
    }

    const matching = candidates
        .filter(({data}) => isCanonicalVisible(data))
        .filter(({data}) => includePast || !isEventPast(data, at))
        .sort(compareByStart);
    if (!areaOnly) totalCount = matching.length;
    const shown = matching.slice(0, limit);
    const fromDuplicates = await duplicateSupaTakeoverIds(shown);
    const events = await Promise.all(
        shown.map(({id, data}) => toResponse(id, data, fromDuplicates)),
    );
    return {events, totalCount, shownCount: events.length};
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
    const entry = {id: snap.id, data};
    return toResponse(snap.id, data, await duplicateSupaTakeoverIds([entry]));
  }

  return {searchEventsForApi, getEventForApi};
}

module.exports = {createEventApi, serializeEventForApi};
