/**
 * Input and output shared by event and spot drafts of API clients.
 */

const {SpotApiError} = require("./spot-api");

const MAX_ADDRESS = 500;

/**
 * @param {string} message
 * @return {SpotApiError}
 */
function invalid(message) {
  return new SpotApiError(400, message);
}

/**
 * @param {*} value
 * @return {boolean}
 */
function isPlainObject(value) {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

/**
 * @param {Object} value
 * @param {string[]} known
 * @param {string} where
 */
function rejectUnknownFields(value, known, where) {
  const unknown = Object.keys(value).filter((key) => !known.includes(key));
  if (unknown.length > 0) {
    throw invalid(`Unknown ${where} fields: ${unknown.join(", ")}`);
  }
}

/**
 * @param {*} value
 * @param {string} name
 * @param {number} max
 * @return {string|null} Null clears the field.
 */
function parseText(value, name, max) {
  if (value === null) return null;
  if (typeof value !== "string") throw invalid(`${name} must be a string`);
  const trimmed = value.trim();
  if (trimmed.length > max) {
    throw invalid(`${name} must be at most ${max} characters`);
  }
  return trimmed || null;
}

/**
 * City and country are cleared: the app looks them up for the new pin.
 * @param {*} value
 * @return {Object}
 */
function parseLocation(value) {
  const fields = {
    latitude: null,
    longitude: null,
    address: null,
    city: null,
    countryCode: null,
    // An address typed in the app that was not looked up yet.
    addressQuery: null,
  };
  if (value === null) return fields;
  if (!isPlainObject(value)) throw invalid("location must be an object");
  rejectUnknownFields(
      value, ["latitude", "longitude", "address"], "location",
  );
  const {latitude, longitude} = value;
  if (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
      !Number.isFinite(longitude) || Math.abs(longitude) > 180) {
    throw invalid("location needs a valid latitude and longitude");
  }
  const address = value.address === undefined ?
    null :
    parseText(value.address, "location.address", MAX_ADDRESS);
  return {...fields, latitude, longitude, address};
}

/**
 * @param {*} value
 * @return {string|null}
 */
function isoOrNull(value) {
  if (value instanceof Date) return value.toISOString();
  return value && typeof value.toDate === "function" ?
    value.toDate().toISOString() :
    null;
}

/**
 * @param {Object} data Stored draft
 * @return {Object|null}
 */
function serializeLocation(data) {
  return Number.isFinite(data.latitude) && Number.isFinite(data.longitude) ? {
    latitude: data.latitude,
    longitude: data.longitude,
    address: data.address || null,
  } : null;
}

/**
 * What every kind of draft returns besides its own fields.
 * @param {Object} data Stored draft
 * @return {Object}
 */
function serializeBookkeeping(data) {
  return {
    photoCount: Array.isArray(data.photoPaths) ? data.photoPaths.length : 0,
    createdAt: isoOrNull(data.createdAt),
    updatedAt: isoOrNull(data.updatedAt),
  };
}

module.exports = {
  invalid,
  isPlainObject,
  isoOrNull,
  parseLocation,
  parseText,
  rejectUnknownFields,
  serializeBookkeeping,
  serializeLocation,
};
