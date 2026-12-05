/**
 * ParkourScore helpers for event sync.
 *
 * Public events API (no key):
 *   GET https://parkourscore.com/api/v1/events?includePast=true&limit=100
 *   → {events: PublicEvent[], nextCursor: string|null}
 *
 * Events carry a Parkour.Spot `spotId` for their venue, which becomes the
 * import's linked spot once checked (see linkParkourScoreSpots). They may
 * later carry `parkourSpotEventId` when ParkourScore links an existing
 * Parkour.Spot event; that stays a suggestion for moderators.
 */

const {
  EVENT_TIME_ZONE_SOURCE_FEED,
  EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT,
  buildExternalEventKey,
  buildJumpEventsLocalDateTime,
  normalizeEventSyncSourceDefaultTimeZone,
  normalizeImportedEventDescription,
  normalizeImportedTimeZone,
  resolveBoomTechEventSchedule,
} = require("./event-sync");

const PARKOUR_SCORE_HOSTS = new Set([
  "parkourscore.com",
  "www.parkourscore.com",
]);
const PARKOUR_SCORE_ORIGIN = "https://parkourscore.com";
const PARKOUR_SCORE_PUBLIC_URL = `${PARKOUR_SCORE_ORIGIN}/`;
const PARKOUR_SCORE_API_URL = `${PARKOUR_SCORE_ORIGIN}/api/v1/events`;
const PAGE_LIMIT = 100;
const MAX_PAGES = 50;
const MAX_EVENTS = 2000;
const FIRESTORE_ID_RE = /^[A-Za-z0-9_-]{1,128}$/;
const MAX_SPOT_DUPLICATE_HOPS = 5;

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
 * A Parkour.Spot document id from the feed, or null when absent or unusable.
 * @param {*} value
 * @return {string|null}
 */
function toDocumentIdOrNull(value) {
  const trimmed = toNonEmptyString(value);
  return trimmed && FIRESTORE_ID_RE.test(trimmed) ? trimmed : null;
}

/**
 * @param {string} hostname
 * @return {boolean}
 */
function isParkourScoreHost(hostname) {
  return PARKOUR_SCORE_HOSTS.has(String(hostname || "").toLowerCase());
}

/**
 * Normalizes a ParkourScore page or API URL to the events API endpoint.
 * @param {*} value
 * @return {string}
 */
function normalizeParkourScoreFeedUrl(value) {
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
  if (!isParkourScoreHost(parsed.hostname)) {
    throw new Error(
        "parkourScore icsUrl must point to parkourscore.com " +
        "(homepage or /api/v1/events)",
    );
  }
  return PARKOUR_SCORE_API_URL;
}

/**
 * @param {string=} _feedUrl
 * @return {string}
 */
function parkourScorePublicUrl(_feedUrl) {
  return PARKOUR_SCORE_PUBLIC_URL;
}

/**
 * @param {string} feedUrl
 * @param {string|null} cursor
 * @return {string}
 */
function buildPageUrl(feedUrl, cursor) {
  const url = new URL(feedUrl);
  url.searchParams.set("includePast", "true");
  url.searchParams.set("limit", String(PAGE_LIMIT));
  if (cursor) url.searchParams.set("cursor", cursor);
  return url.toString();
}

/**
 * Fetches every ParkourScore event, past included, following `nextCursor`.
 * Throws rather than returning a partial list, so a failed page never looks
 * like events were removed from the source.
 * @param {string} feedUrl
 * @param {Object} options
 * @param {function(string, Object=): Promise<string>} options.downloadText
 * @return {Promise<{items: Array<Object>, pages: number}>}
 */
async function fetchParkourScoreEvents(feedUrl, {downloadText}) {
  if (typeof downloadText !== "function") {
    throw new Error("downloadText is required");
  }
  const apiUrl = normalizeParkourScoreFeedUrl(feedUrl);

  const items = [];
  const seenIds = new Set();
  const seenCursors = new Set();
  let cursor = null;
  let pages = 0;
  for (;;) {
    if (pages >= MAX_PAGES) {
      throw new Error(`ParkourScore returned more than ${MAX_PAGES} pages`);
    }
    const text = await downloadText(buildPageUrl(apiUrl, cursor), {
      headers: {"Accept": "application/json"},
    });
    pages += 1;

    let payload;
    try {
      payload = JSON.parse(text);
    } catch (error) {
      throw new Error(`Failed parsing ParkourScore JSON: ${error.message}`);
    }
    if (!payload || typeof payload !== "object" ||
        !Array.isArray(payload.events)) {
      throw new Error("URL did not return a ParkourScore event page");
    }

    for (const item of payload.events) {
      if (!item || typeof item !== "object") continue;
      const id = toNonEmptyString(item.id);
      if (!id || seenIds.has(id)) continue;
      seenIds.add(id);
      items.push(item);
      if (items.length > MAX_EVENTS) {
        throw new Error(`ParkourScore returned more than ${MAX_EVENTS} events`);
      }
    }

    const next = toNonEmptyString(payload.nextCursor);
    if (!next) break;
    if (seenCursors.has(next)) {
      throw new Error("ParkourScore repeated a page cursor");
    }
    seenCursors.add(next);
    cursor = next;
  }

  return {items, pages};
}

/**
 * `HH:MM:SS(.fff)` → `HH:MM:SS`; null when absent or malformed.
 * @param {*} value
 * @return {string|null}
 */
function normalizeClockTime(value) {
  const raw = toNonEmptyString(value);
  if (!raw) return null;
  const match = /^(\d{2}:\d{2}(?::\d{2})?)(?:\.\d+)?$/.exec(raw);
  return match ? match[1] : null;
}

/**
 * Venue and disciplines, which have no field of their own on an event.
 * @param {Object} item
 * @return {string}
 */
function buildDescription(item) {
  const parts = [];
  const venue = toNonEmptyString(item.venueName);
  if (venue) parts.push(`Venue: ${venue}`);
  const disciplines = Array.isArray(item.disciplines) ?
    item.disciplines.map(toNonEmptyString).filter(Boolean) :
    [];
  if (disciplines.length > 0) {
    parts.push(`Disciplines: ${disciplines.join(", ")}`);
  }
  return parts.join("\n\n");
}

/**
 * @param {*} value
 * @return {string|null}
 */
function normalizeEventUrl(value) {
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
 * Parses ParkourScore events into normalized event payloads.
 *
 * - Missing endDate means the start date; missing endTime leaves the end open.
 * - Missing startTime makes the event date-only; an unreadable one skips it.
 * - The event's own timezone wins; the source default is the fallback.
 * - The venue is not geocoded. Its spot id is kept as `feedSpotId` and only
 *   becomes `spotIds` through linkParkourScoreSpots.
 * @param {Array<*>} items
 * @param {Object} sourceMeta
 * @param {string} sourceMeta.sourceId
 * @param {string} sourceMeta.sourceName
 * @param {string|null=} sourceMeta.sourceDefaultTimeZone
 * @return {Array<Object>}
 */
function parseExternalEventsFromParkourScore(
    items,
    {sourceId, sourceName, sourceDefaultTimeZone = null},
) {
  if (!Array.isArray(items)) {
    throw new Error("ParkourScore events must be an array");
  }
  const sourceTimeZone =
    normalizeEventSyncSourceDefaultTimeZone(sourceDefaultTimeZone);

  const parsedEvents = [];
  for (const item of items) {
    if (!item || typeof item !== "object") continue;
    const uid = toNonEmptyString(item.id);
    if (!uid) continue;
    const startDate = toNonEmptyString(item.startDate);
    if (!startDate) continue;
    const endDate = toNonEmptyString(item.endDate) || startDate;
    const startTime = normalizeClockTime(item.startTime);
    const endTime = normalizeClockTime(item.endTime);
    // A time that is present but unreadable is bad data, not a date-only event.
    if (!startTime && toNonEmptyString(item.startTime)) continue;

    const feedTimeZone = normalizeImportedTimeZone(item.timezone);
    let timeZone = null;
    let timeZoneSource = null;
    if (feedTimeZone) {
      timeZone = feedTimeZone;
      timeZoneSource = EVENT_TIME_ZONE_SOURCE_FEED;
    } else if (sourceTimeZone) {
      timeZone = sourceTimeZone;
      timeZoneSource = EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT;
    }

    const isDateOnly = !startTime;
    let startRaw = startDate;
    let endRaw = endDate;
    if (!isDateOnly) {
      startRaw = buildJumpEventsLocalDateTime(startDate, startTime);
      if (!startRaw) continue;
      endRaw = endTime ?
        buildJumpEventsLocalDateTime(endDate, endTime) :
        null;
    }

    const schedule = resolveBoomTechEventSchedule(
        startRaw,
        endRaw,
        isDateOnly,
        timeZone,
        timeZoneSource,
    );
    if (!schedule || !schedule.startAt) continue;
    // A bad end (before the start) is dropped rather than the whole event.
    const endAt = schedule.endAt &&
      schedule.endAt.getTime() >= schedule.startAt.getTime() ?
      schedule.endAt :
      null;

    const eventPayload = {
      title: toNonEmptyString(item.name) || "Untitled event",
      description: normalizeImportedEventDescription(buildDescription(item)),
      websiteUrl: normalizeEventUrl(item.url),
      address: null,
      startAt: schedule.startAt,
      endAt,
      isDateOnly: schedule.isDateOnly,
      eventSourceId: sourceId,
      eventSourceName: sourceName,
      externalEventUid: uid,
      externalEventRecurrenceId: null,
      externalEventKey: buildExternalEventKey(uid, null),
      parkourScoreEventId: uid,
      feedSpotId: toDocumentIdOrNull(item.spotId),
      spotIds: [],
      suggestedEventId: toDocumentIdOrNull(item.parkourSpotEventId),
    };
    if (schedule.timeZone) eventPayload.timeZone = schedule.timeZone;
    if (schedule.timeZoneSource) {
      eventPayload.timeZoneSource = schedule.timeZoneSource;
    }
    parsedEvents.push(eventPayload);
  }
  return parsedEvents;
}

/**
 * Links each event to the spot ParkourScore names, when that spot can be
 * shown: a missing or hidden spot links nothing, and a duplicate spot links
 * its original. Sets `spotIds` on every parsed event.
 * @param {Array<Object>} parsedEvents
 * @param {Object} options
 * @param {function(string): Promise<Object|null>} options.getSpot Spot data,
 *   or null when it does not exist.
 * @return {Promise<{linked: number,
 *   skipped: Array<{spotId: string, reason: string}>}>}
 */
async function linkParkourScoreSpots(parsedEvents, {getSpot}) {
  /**
   * @type {Map<string,
   *   Promise<{spotId: string|null, reason: string|null}>>}
   */
  const resolved = new Map();
  const resolve = async (startId) => {
    let spotId = startId;
    const seen = new Set();
    for (let hop = 0; hop <= MAX_SPOT_DUPLICATE_HOPS; hop += 1) {
      if (seen.has(spotId)) return {spotId: null, reason: "duplicateLoop"};
      seen.add(spotId);
      const spot = await getSpot(spotId);
      if (!spot) return {spotId: null, reason: "missing"};
      if (spot.hidden === true) return {spotId: null, reason: "hidden"};
      const original = toDocumentIdOrNull(spot.duplicateOf);
      if (!original) return {spotId, reason: null};
      spotId = original;
    }
    return {spotId: null, reason: "duplicateChainTooLong"};
  };

  let linked = 0;
  const skipped = [];
  for (const event of parsedEvents) {
    const feedSpotId = toDocumentIdOrNull(event.feedSpotId);
    event.spotIds = [];
    if (!feedSpotId) continue;
    if (!resolved.has(feedSpotId)) {
      const pending = resolve(feedSpotId);
      resolved.set(feedSpotId, pending);
      const result = await pending;
      if (!result.spotId) {
        skipped.push({spotId: feedSpotId, reason: result.reason});
      }
    }
    const {spotId} = await resolved.get(feedSpotId);
    if (spotId) {
      event.spotIds = [spotId];
      linked += 1;
    }
  }
  return {linked, skipped};
}

module.exports = {
  PARKOUR_SCORE_API_URL,
  PARKOUR_SCORE_PUBLIC_URL,
  fetchParkourScoreEvents,
  isParkourScoreHost,
  linkParkourScoreSpots,
  normalizeParkourScoreFeedUrl,
  parkourScorePublicUrl,
  parseExternalEventsFromParkourScore,
};
