/**
 * SUPA Takeover helpers for event sync.
 *
 * Public takeovers API (Bearer API key, read-only):
 *   GET https://supatakeover.co.uk/api/public/takeovers
 *   → {data: Takeover[]}
 *
 * One request returns every published takeover, past ones included, each with
 * its live challenges. There is no pagination. Timestamps are instants with a
 * UTC offset, but the offset is UK time even for events abroad, so the event's
 * time zone comes from its coordinates (see resolveSupaTakeoverTimeZones).
 *
 * Takeovers can carry a Parkour.Spot `spot_id`, kept as `feedSpotId` for the
 * shared spot linking (linkParkourScoreSpots).
 */

const {
  EVENT_TIME_ZONE_SOURCE_FEED,
  EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT,
  buildExternalEventKey,
  normalizeEventSyncSourceDefaultTimeZone,
  normalizeImportedTimeZone,
} = require("./event-sync");

const SUPA_TAKEOVER_HOSTS = new Set([
  "supatakeover.co.uk",
  "www.supatakeover.co.uk",
]);
const SUPA_TAKEOVER_ORIGIN = "https://supatakeover.co.uk";
const SUPA_TAKEOVER_PUBLIC_URL = `${SUPA_TAKEOVER_ORIGIN}/`;
const SUPA_TAKEOVER_API_URL = `${SUPA_TAKEOVER_ORIGIN}/api/public/takeovers`;
const MAX_TAKEOVERS = 2000;
const FIRESTORE_ID_RE = /^[A-Za-z0-9_-]{1,128}$/;
// An instant: a date and time with Z or an explicit UTC offset.
const ISO_INSTANT_RE =
  /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?(?:Z|[+-]\d{2}:\d{2})$/;

/**
 * @param {*} value
 * @return {string|null}
 */
function toNonEmptyString(value) {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : null;
}

/**
 * Takeover ids are integers in the API; strings are accepted too.
 * @param {*} value
 * @return {string|null}
 */
function toTakeoverId(value) {
  if (typeof value === "number") {
    return Number.isSafeInteger(value) && value > 0 ? String(value) : null;
  }
  const trimmed = toNonEmptyString(value);
  return trimmed && /^\d{1,18}$/.test(trimmed) ? trimmed : null;
}

/**
 * @param {*} value
 * @return {string|null}
 */
function toDocumentIdOrNull(value) {
  const trimmed = toNonEmptyString(value);
  return trimmed && FIRESTORE_ID_RE.test(trimmed) ? trimmed : null;
}

/**
 * @param {*} value
 * @return {Date|null}
 */
function toInstant(value) {
  const raw = toNonEmptyString(value);
  if (!raw || !ISO_INSTANT_RE.test(raw)) return null;
  const date = new Date(raw);
  return Number.isNaN(date.getTime()) ? null : date;
}

/**
 * @param {*} latitude
 * @param {*} longitude
 * @return {{latitude: number, longitude: number}|null}
 */
function toCoordinates(latitude, longitude) {
  // The docs call these decimals; accept numeric strings too.
  const lat = typeof latitude === "string" ? Number(latitude) : latitude;
  const lng = typeof longitude === "string" ? Number(longitude) : longitude;
  if (typeof lat !== "number" || typeof lng !== "number") return null;
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
  if (lat === 0 && lng === 0) return null;
  return {latitude: lat, longitude: lng};
}

/**
 * @param {*} value
 * @return {string|null}
 */
function normalizeHttpUrl(value) {
  const raw = toNonEmptyString(value);
  if (!raw) return null;
  try {
    const url = new URL(raw);
    return url.protocol === "https:" || url.protocol === "http:" ?
      url.toString() :
      null;
  } catch (_) {
    return null;
  }
}

/**
 * @param {string} hostname
 * @return {boolean}
 */
function isSupaTakeoverHost(hostname) {
  return SUPA_TAKEOVER_HOSTS.has(String(hostname || "").toLowerCase());
}

/**
 * Normalizes a SUPA Takeover page or API URL to the takeovers API endpoint.
 * @param {*} value
 * @return {string}
 */
function normalizeSupaTakeoverFeedUrl(value) {
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new Error("icsUrl is required");
  }
  let parsed;
  try {
    parsed = new URL(value.trim());
  } catch (_) {
    throw new Error("icsUrl must be a valid URL");
  }
  if (parsed.protocol !== "https:" && parsed.protocol !== "http:") {
    throw new Error("icsUrl must use http or https");
  }
  if (!isSupaTakeoverHost(parsed.hostname)) {
    throw new Error(
        "supaTakeover icsUrl must point to supatakeover.co.uk " +
        "(homepage or /api/public/takeovers)",
    );
  }
  return SUPA_TAKEOVER_API_URL;
}

/**
 * @param {string=} _feedUrl
 * @return {string}
 */
function supaTakeoverPublicUrl(_feedUrl) {
  return SUPA_TAKEOVER_PUBLIC_URL;
}

/**
 * Fetches every published takeover. Throws rather than returning a partial
 * or malformed list, so a failed request never looks like takeovers were
 * removed from the source.
 * @param {string} feedUrl
 * @param {Object} options
 * @param {function(string, Object=): Promise<string>} options.downloadText
 * @param {string|undefined|null} options.apiKey
 * @return {Promise<{items: Array<Object>}>}
 */
async function fetchSupaTakeoverTakeovers(feedUrl, {downloadText, apiKey}) {
  if (typeof downloadText !== "function") {
    throw new Error("downloadText is required");
  }
  const key = toNonEmptyString(apiKey);
  if (!key) {
    throw new Error("SUPA_TAKEOVER_API_KEY is not configured");
  }
  const apiUrl = normalizeSupaTakeoverFeedUrl(feedUrl);

  let text;
  try {
    text = await downloadText(apiUrl, {
      headers: {
        "Accept": "application/json",
        "Authorization": `Bearer ${key}`,
      },
    });
  } catch (error) {
    if (error && error.statusCode === 401) {
      throw new Error("SUPA Takeover rejected the API key (HTTP 401)");
    }
    throw error;
  }

  let payload;
  try {
    payload = JSON.parse(text);
  } catch (error) {
    throw new Error(`Failed parsing SUPA Takeover JSON: ${error.message}`);
  }
  if (!payload || typeof payload !== "object" || !Array.isArray(payload.data)) {
    throw new Error("URL did not return a SUPA Takeover takeover list");
  }
  if (payload.data.length > MAX_TAKEOVERS) {
    throw new Error(
        `SUPA Takeover returned more than ${MAX_TAKEOVERS} takeovers`,
    );
  }

  const items = [];
  const seenIds = new Set();
  for (const item of payload.data) {
    if (!item || typeof item !== "object") continue;
    const id = toTakeoverId(item.id);
    if (!id || seenIds.has(id)) continue;
    seenIds.add(id);
    items.push(item);
  }
  return {items};
}

/**
 * Parses SUPA Takeover takeovers into normalized event payloads.
 *
 * - A takeover without a readable `go_live_at` instant is skipped.
 * - `end_date` before the start is dropped rather than the whole event.
 * - Coordinates come from the feed; the address is the location label.
 * - The time zone is left to resolveSupaTakeoverTimeZones.
 * - The logo is not imported: the API only offers small variants.
 * - `supaTakeover` links the event back to the takeover. Its challenge count
 *   only covers live challenges, so it grows as challenges go live.
 * @param {Array<*>} items
 * @param {Object} sourceMeta
 * @param {string} sourceMeta.sourceId
 * @param {string} sourceMeta.sourceName
 * @return {Array<Object>}
 */
function parseExternalEventsFromSupaTakeover(items, {sourceId, sourceName}) {
  if (!Array.isArray(items)) {
    throw new Error("SUPA Takeover takeovers must be an array");
  }

  const parsedEvents = [];
  for (const item of items) {
    if (!item || typeof item !== "object") continue;
    const uid = toTakeoverId(item.id);
    if (!uid) continue;
    const startAt = toInstant(item.go_live_at);
    if (!startAt) continue;
    const end = toInstant(item.end_date);
    const endAt = end && end.getTime() >= startAt.getTime() ? end : null;

    const websiteUrl = normalizeHttpUrl(item.url);
    const eventPayload = {
      title: toNonEmptyString(item.name) || "Untitled takeover",
      description: null,
      websiteUrl,
      address: toNonEmptyString(item.location),
      startAt,
      endAt,
      isDateOnly: false,
      eventSourceId: sourceId,
      eventSourceName: sourceName,
      externalEventUid: uid,
      externalEventRecurrenceId: null,
      externalEventKey: buildExternalEventKey(uid, null),
      feedSpotId: toDocumentIdOrNull(item.spot_id),
      spotIds: [],
      supaTakeover: {
        id: uid,
        url: websiteUrl,
        challengeCount: Array.isArray(item.challenges) ?
          item.challenges.length :
          0,
      },
    };
    const coordinates = toCoordinates(item.location_lat, item.location_lng);
    if (coordinates) {
      eventPayload.latitude = coordinates.latitude;
      eventPayload.longitude = coordinates.longitude;
    }
    parsedEvents.push(eventPayload);
  }
  return parsedEvents;
}

/**
 * Sets each event's time zone from its coordinates. Without coordinates, or
 * when the lookup fails, the source default applies; failing that the event
 * keeps no zone. Lookups are cached per coordinate pair.
 * @param {Array<Object>} parsedEvents Changed in place.
 * @param {Object} options
 * @param {function(number, number): Promise<string|null>=
 *   } options.lookupTimeZone
 * @param {string|null=} options.sourceDefaultTimeZone
 * @param {function(string, Object=): void=} options.warn
 * @return {Promise<{resolved: number, fallback: number}>}
 */
async function resolveSupaTakeoverTimeZones(parsedEvents, options = {}) {
  const lookupTimeZone = options.lookupTimeZone;
  const warn = typeof options.warn === "function" ? options.warn : () => {};
  const sourceTimeZone =
    normalizeEventSyncSourceDefaultTimeZone(options.sourceDefaultTimeZone);
  /** @type {Map<string, Promise<string|null>>} */
  const cache = new Map();

  const lookup = (latitude, longitude) => {
    const key = `${latitude.toFixed(4)},${longitude.toFixed(4)}`;
    if (!cache.has(key)) {
      cache.set(key, (async () => {
        try {
          const zone = normalizeImportedTimeZone(
              await lookupTimeZone(latitude, longitude),
          );
          if (!zone) warn("supaTakeoverTimeZone.unavailable", {key});
          return zone;
        } catch (error) {
          warn("supaTakeoverTimeZone.lookupFailed", {
            key,
            error: error && error.message ? error.message : String(error),
          });
          return null;
        }
      })());
    }
    return cache.get(key);
  };

  let resolved = 0;
  let fallback = 0;
  for (const event of parsedEvents) {
    const coordinates = toCoordinates(event.latitude, event.longitude);
    const zone = coordinates && typeof lookupTimeZone === "function" ?
      await lookup(coordinates.latitude, coordinates.longitude) :
      null;
    if (zone) {
      event.timeZone = zone;
      event.timeZoneSource = EVENT_TIME_ZONE_SOURCE_FEED;
      resolved += 1;
    } else if (sourceTimeZone) {
      event.timeZone = sourceTimeZone;
      event.timeZoneSource = EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT;
      fallback += 1;
    }
  }
  return {resolved, fallback};
}

module.exports = {
  SUPA_TAKEOVER_API_URL,
  SUPA_TAKEOVER_PUBLIC_URL,
  fetchSupaTakeoverTakeovers,
  isSupaTakeoverHost,
  normalizeSupaTakeoverFeedUrl,
  parseExternalEventsFromSupaTakeover,
  resolveSupaTakeoverTimeZones,
  supaTakeoverPublicUrl,
};
