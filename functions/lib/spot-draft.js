/**
 * Fields of spot drafts written by API clients. Named as in the spot API.
 */

const {API_GRANT_SPOT_DRAFTS} = require("./api-grants");
const {
  invalid,
  isPlainObject,
  parseLocation,
  parseText,
  rejectUnknownFields,
  serializeBookkeeping,
  serializeLocation,
} = require("./draft-fields");
const {
  VALID_GOOD_FOR_VALUES,
  VALID_SPOT_ACCESS_VALUES,
  VALID_SPOT_FACILITY_KEYS,
  VALID_SPOT_FACILITY_VALUES,
  VALID_SPOT_FEATURE_VALUES,
} = require("./spot-attributes");

const DRAFT_URL = "https://parkour.spot/spots/add?draft=";
const MAX_NAME = 200;
const MAX_DESCRIPTION = 2000;

const SPOT_DRAFT_FIELDS = Object.freeze([
  "name",
  "description",
  "location",
  "spotAccess",
  "spotFeatures",
  "spotFacilities",
  "goodFor",
]);

/**
 * @param {*} value
 * @param {string} name
 * @param {Set<string>} allowed
 */
function assertOneOf(value, name, allowed) {
  if (!allowed.has(value)) {
    throw invalid(`${name} must be one of: ${[...allowed].join(", ")}`);
  }
}

/**
 * @param {*} value
 * @param {string} name
 * @param {Set<string>} allowed
 * @return {string[]}
 */
function parseChoices(value, name, allowed) {
  if (value === null) return [];
  if (!Array.isArray(value)) throw invalid(`${name} must be an array`);
  for (const item of value) assertOneOf(item, name, allowed);
  return [...new Set(value)];
}

/**
 * @param {*} value
 * @return {Object|null}
 */
function parseFacilities(value) {
  if (value === null) return null;
  if (!isPlainObject(value)) throw invalid("spotFacilities must be an object");
  rejectUnknownFields(value, [...VALID_SPOT_FACILITY_KEYS], "spotFacilities");
  for (const [key, answer] of Object.entries(value)) {
    assertOneOf(answer, `spotFacilities.${key}`, VALID_SPOT_FACILITY_VALUES);
  }
  return {...value};
}

/**
 * Turns API input into stored draft fields. Only given fields are returned;
 * null means the field is removed.
 * @param {*} input
 * @return {Object}
 */
function parseSpotDraft(input) {
  if (!isPlainObject(input)) throw invalid("A JSON object is required");
  rejectUnknownFields(input, SPOT_DRAFT_FIELDS, "draft");
  const given = (name) => input[name] !== undefined;
  const fields = {};
  if (given("name")) fields.name = parseText(input.name, "name", MAX_NAME);
  if (given("description")) {
    fields.description =
      parseText(input.description, "description", MAX_DESCRIPTION);
  }
  if (given("location")) Object.assign(fields, parseLocation(input.location));
  if (given("spotAccess")) {
    if (input.spotAccess !== null) {
      assertOneOf(input.spotAccess, "spotAccess", VALID_SPOT_ACCESS_VALUES);
    }
    fields.spotAccess = input.spotAccess;
  }
  if (given("spotFeatures")) {
    fields.spotFeatures = parseChoices(
        input.spotFeatures, "spotFeatures", VALID_SPOT_FEATURE_VALUES);
  }
  if (given("spotFacilities")) {
    fields.spotFacilities = parseFacilities(input.spotFacilities);
  }
  if (given("goodFor")) {
    fields.goodFor =
      parseChoices(input.goodFor, "goodFor", VALID_GOOD_FOR_VALUES);
  }
  return fields;
}

/**
 * @param {string} id
 * @param {Object} data
 * @return {Object}
 */
function serializeSpotDraft(id, data) {
  const location = serializeLocation(data);
  const missing = [];
  if (!data.name) missing.push("name");
  if (!location) missing.push("location");
  if (!Array.isArray(data.photoPaths) || data.photoPaths.length === 0) {
    missing.push("photo");
  }
  return {
    id,
    url: DRAFT_URL + encodeURIComponent(id),
    name: data.name || null,
    description: data.description || null,
    location,
    spotAccess: data.spotAccess || null,
    spotFeatures: data.spotFeatures || [],
    // The app also stores "unknown".
    spotFacilities: Object.fromEntries(
        Object.entries(data.spotFacilities || {}).filter(
            ([, answer]) => VALID_SPOT_FACILITY_VALUES.has(answer))),
    goodFor: data.goodFor || [],
    missing,
    ...serializeBookkeeping(data),
  };
}

module.exports = {
  SPOT_DRAFT: {
    grant: API_GRANT_SPOT_DRAFTS,
    emptyFields: {},
    parse: parseSpotDraft,
    check: async () => {},
    serialize: serializeSpotDraft,
  },
  parseSpotDraft,
};
