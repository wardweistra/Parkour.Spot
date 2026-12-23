/**
 * Grants on API clients: which parts of the API a key may call.
 */

const API_GRANT_SPOTS = "spots";
const API_GRANT_SPOT_LISTS = "spot-lists";
const API_GRANT_EVENTS = "events";
/** Writes drafts for the linked user; never publishes. */
const API_GRANT_EVENT_DRAFTS = "event-drafts";

const API_GRANTS = Object.freeze([
  API_GRANT_SPOTS,
  API_GRANT_SPOT_LISTS,
  API_GRANT_EVENTS,
  API_GRANT_EVENT_DRAFTS,
]);

/** Keys created before grants existed could call both of these. */
const LEGACY_API_GRANTS = Object.freeze([
  API_GRANT_SPOTS,
  API_GRANT_SPOT_LISTS,
]);

/** Grants for a new client when none are chosen. */
const DEFAULT_API_GRANTS = Object.freeze([API_GRANT_SPOTS]);

/**
 * Grants of a stored API client. Unknown values are ignored; an empty list
 * means no access.
 * @param {Object|null|undefined} clientData
 * @return {string[]}
 */
function grantsOfApiClient(clientData) {
  const stored = clientData ? clientData.grants : undefined;
  if (stored === undefined || stored === null) return [...LEGACY_API_GRANTS];
  if (!Array.isArray(stored)) return [];
  return API_GRANTS.filter((grant) => stored.includes(grant));
}

/**
 * Validates grants sent by an admin.
 * @param {*} value
 * @return {string[]} In canonical order, without repeats
 */
function parseGrantsInput(value) {
  if (!Array.isArray(value)) {
    throw new Error("grants must be an array");
  }
  const unknown = value.filter((grant) => !API_GRANTS.includes(grant));
  if (unknown.length > 0) {
    throw new Error(`Unknown grants: ${unknown.join(", ")}`);
  }
  return API_GRANTS.filter((grant) => value.includes(grant));
}

module.exports = {
  API_GRANT_SPOTS,
  API_GRANT_SPOT_LISTS,
  API_GRANT_EVENTS,
  API_GRANT_EVENT_DRAFTS,
  API_GRANTS,
  DEFAULT_API_GRANTS,
  LEGACY_API_GRANTS,
  grantsOfApiClient,
  parseGrantsInput,
};
