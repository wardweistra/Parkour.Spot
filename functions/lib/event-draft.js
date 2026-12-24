/**
 * Fields of event drafts written by API clients.
 */

const {API_GRANT_EVENT_DRAFTS} = require("./api-grants");
const {
  invalid,
  isPlainObject,
  isoOrNull,
  parseLocation,
  parseText,
  rejectUnknownFields,
  serializeBookkeeping,
  serializeLocation,
} = require("./draft-fields");
const {isExpandableListVisibility} = require("./event-map-pins");
const {
  dateEndToUtc,
  dateStartToUtc,
  isValidIanaTimeZone,
} = require("./event-sync");

const DRAFT_URL = "https://parkour.spot/events/add?draft=";
const MAX_TITLE = 200;
const MAX_DESCRIPTION = 2000;
const MAX_URL = 2048;
const MAX_SPOTS = 50;
const MAX_LISTS = 10;

const EVENT_DRAFT_FIELDS = Object.freeze([
  "title",
  "description",
  "websiteUrl",
  "schedule",
  "location",
  "spotIds",
  "spotListIds",
]);
const WHERE_FIELDS = Object.freeze(["location", "spotIds", "spotListIds"]);

/** An ISO 8601 instant: a time zone is required, so none is guessed. */
const INSTANT =
  /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2}(\.\d+)?)?(Z|[+-]\d{2}:\d{2})$/;
const CALENDAR_DATE = /^(\d{4})-(\d{2})-(\d{2})$/;

/**
 * @param {*} value
 * @return {string|null}
 */
function parseWebsiteUrl(value) {
  const text = parseText(value, "websiteUrl", MAX_URL);
  if (text === null) return null;
  let url;
  try {
    url = new URL(text);
  } catch {
    url = null;
  }
  if (!url || !["http:", "https:"].includes(url.protocol)) {
    throw invalid("websiteUrl must be an http(s) URL");
  }
  return text;
}

/**
 * @param {*} value
 * @param {string} name
 * @param {number} max
 * @return {string[]}
 */
function parseIds(value, name, max) {
  if (value === null) return [];
  if (!Array.isArray(value)) throw invalid(`${name} must be an array`);
  const ids = value.map((id) => typeof id === "string" ? id.trim() : "");
  if (ids.some((id) => !id || id.includes("/"))) {
    throw invalid(`${name} must hold document ids`);
  }
  const unique = [...new Set(ids)];
  if (unique.length > max) throw invalid(`${name} takes at most ${max} ids`);
  return unique;
}

/**
 * @param {*} value
 * @param {string} name
 * @return {number[]} Year, month and day
 */
function parseCalendarDate(value, name) {
  const match = typeof value === "string" ? CALENDAR_DATE.exec(value) : null;
  const parts = match ? match.slice(1).map(Number) : null;
  if (parts) {
    const date = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2]));
    if (date.toISOString().slice(0, 10) === value) return parts;
  }
  throw invalid(`${name} must be a date like 2027-05-30 for an all-day event`);
}

/**
 * @param {*} value
 * @param {string} name
 * @return {Date}
 */
function parseInstant(value, name) {
  const date = typeof value === "string" && INSTANT.test(value) ?
    new Date(value) :
    null;
  if (!date || Number.isNaN(date.getTime())) {
    throw invalid(
        `${name} must be a date and time with offset, ` +
        "like 2027-05-30T14:00:00+02:00",
    );
  }
  return date;
}

/**
 * The schedule is replaced as a whole, so its parts always belong together.
 * All-day events are stored from local midnight to the end of the last day, as
 * the app does.
 * @param {*} value
 * @return {Object}
 */
function parseSchedule(value) {
  const cleared =
    {startAt: null, endAt: null, isDateOnly: false, timeZone: null};
  if (value === null) return cleared;
  if (!isPlainObject(value)) throw invalid("schedule must be an object");
  rejectUnknownFields(
      value, ["startAt", "endAt", "isDateOnly", "timeZone"], "schedule",
  );
  if (value.isDateOnly !== undefined && typeof value.isDateOnly !== "boolean") {
    throw invalid("schedule.isDateOnly must be true or false");
  }
  const isDateOnly = value.isDateOnly === true;
  const timeZone = value.timeZone === undefined || value.timeZone === null ?
    null :
    value.timeZone;
  if (timeZone !== null &&
      (typeof timeZone !== "string" || !isValidIanaTimeZone(timeZone))) {
    throw invalid("schedule.timeZone must be an IANA name like Europe/Paris");
  }
  const hasEnd = value.endAt !== undefined && value.endAt !== null;
  let startAt;
  let endAt = null;
  if (isDateOnly) {
    if (!timeZone) {
      throw invalid("schedule.timeZone is required for an all-day event");
    }
    const start = parseCalendarDate(value.startAt, "schedule.startAt");
    const end = hasEnd ?
      parseCalendarDate(value.endAt, "schedule.endAt") :
      start;
    startAt = new Date(dateStartToUtc(...start, timeZone));
    endAt = new Date(dateEndToUtc(...end, timeZone));
  } else {
    startAt = parseInstant(value.startAt, "schedule.startAt");
    if (hasEnd) endAt = parseInstant(value.endAt, "schedule.endAt");
  }
  if (endAt && endAt < startAt) {
    throw invalid("schedule.endAt must not be before schedule.startAt");
  }
  return {startAt, endAt, isDateOnly, timeZone};
}

/**
 * Turns API input into stored draft fields. Only given fields are returned;
 * null means the field is removed. An event has one kind of location, so
 * setting one clears the other two.
 * @param {*} input
 * @return {Object}
 */
function parseEventDraft(input) {
  if (!isPlainObject(input)) throw invalid("A JSON object is required");
  rejectUnknownFields(input, EVENT_DRAFT_FIELDS, "draft");
  const given = (name) => input[name] !== undefined;
  const isSet = (name) => given(name) && input[name] !== null &&
    !(Array.isArray(input[name]) && input[name].length === 0);
  const where = WHERE_FIELDS.filter(isSet);
  if (where.length > 1) {
    throw invalid("Give only one of location, spotIds or spotListIds");
  }

  const fields = {};
  if (given("title")) {
    fields.title = parseText(input.title, "title", MAX_TITLE);
  }
  if (given("description")) {
    fields.description =
      parseText(input.description, "description", MAX_DESCRIPTION);
  }
  if (given("websiteUrl")) {
    fields.websiteUrl = parseWebsiteUrl(input.websiteUrl);
  }
  if (given("schedule")) Object.assign(fields, parseSchedule(input.schedule));
  if (given("location") || where.length > 0) {
    Object.assign(fields, parseLocation(
      where[0] === "location" ? input.location : null,
    ));
  }
  if (given("spotIds") || where.length > 0) {
    fields.spotIds = parseIds(
      given("spotIds") ? input.spotIds : null,
      "spotIds",
      MAX_SPOTS,
    );
  }
  if (given("spotListIds") || where.length > 0) {
    fields.spotListIds = parseIds(
      given("spotListIds") ? input.spotListIds : null,
      "spotListIds",
      MAX_LISTS,
    );
  }
  return fields;
}

/**
 * @param {string} id
 * @param {Object} data
 * @return {Object}
 */
function serializeEventDraft(id, data) {
  const spotIds = Array.isArray(data.spotIds) ? data.spotIds : [];
  const spotListIds = Array.isArray(data.spotListIds) ? data.spotListIds : [];
  const location = serializeLocation(data);
  const missing = [];
  if (!data.title) missing.push("title");
  if (!data.startAt) missing.push("schedule");
  if (!location && spotIds.length === 0 && spotListIds.length === 0) {
    missing.push("location");
  }
  return {
    id,
    url: DRAFT_URL + encodeURIComponent(id),
    title: data.title || null,
    description: data.description || null,
    websiteUrl: data.websiteUrl || null,
    startAt: isoOrNull(data.startAt),
    endAt: isoOrNull(data.endAt),
    isDateOnly: data.isDateOnly === true,
    timeZone: data.timeZone || null,
    location,
    spotIds,
    spotListIds,
    missing,
    ...serializeBookkeeping(data),
  };
}

/**
 * Linked spots and lists must exist and be public.
 * @param {FirebaseFirestore.Firestore} db
 * @param {Object} fields
 * @return {Promise<void>}
 */
async function checkLinkedDocuments(db, fields) {
  const check = async (ids, collection, label, isUsable) => {
    if (!ids || ids.length === 0) return;
    const refs = ids.map((id) => db.collection(collection).doc(id));
    const snaps = await db.getAll(...refs);
    const missing = snaps
        .filter((snap) => !snap.exists || !isUsable(snap.data() || {}))
        .map((snap) => snap.id);
    if (missing.length > 0) {
      throw invalid(`Unknown ${label}: ${missing.join(", ")}`);
    }
  };
  await check(fields.spotIds, "spots", "spotIds",
      (spot) => spot.hidden !== true);
  await check(fields.spotListIds, "spotLists", "spotListIds",
      (list) => isExpandableListVisibility(list.visibility));
}

module.exports = {
  EVENT_DRAFT: {
    grant: API_GRANT_EVENT_DRAFTS,
    emptyFields: {spotIds: [], spotListIds: [], isDateOnly: false},
    parse: parseEventDraft,
    check: checkLinkedDocuments,
    serialize: serializeEventDraft,
  },
  parseEventDraft,
};
