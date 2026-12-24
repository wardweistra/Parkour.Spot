/**
 * Grants on API clients: which parts of the API a key may call.
 */

const API_GRANT_SPOTS = "spots";
const API_GRANT_SPOT_LISTS = "spot-lists";
const API_GRANT_EVENTS = "events";
/** These two write drafts for the linked user; they never publish. */
const API_GRANT_EVENT_DRAFTS = "event-drafts";
const API_GRANT_SPOT_DRAFTS = "spot-drafts";

const API_GRANTS = Object.freeze([
  API_GRANT_SPOTS,
  API_GRANT_SPOT_LISTS,
  API_GRANT_EVENTS,
  API_GRANT_EVENT_DRAFTS,
  API_GRANT_SPOT_DRAFTS,
]);

/** Need a linked user. */
const DRAFT_GRANTS = Object.freeze([
  API_GRANT_EVENT_DRAFTS,
  API_GRANT_SPOT_DRAFTS,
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

/**
 * The user a stored API client is linked to. Keys linked before any key could
 * be have the user in draftsUserId.
 * @param {Object|null|undefined} clientData
 * @return {string|null}
 */
function linkedUserIdOf(clientData) {
  const {linkedUserId, draftsUserId} = clientData || {};
  return (linkedUserId === undefined ? draftsUserId : linkedUserId) || null;
}

/**
 * Validates the user an admin links to a key.
 * @param {FirebaseFirestore.Firestore} db
 * @param {*} value User id; null unlinks the key
 * @return {Promise<string|null>}
 */
async function parseLinkedUserId(db, value) {
  if (value === null) return null;
  if (typeof value !== "string" || !value.trim() || value.includes("/")) {
    throw new Error("linkedUserId must be a user id");
  }
  const uid = value.trim();
  if (!(await db.collection("users").doc(uid).get()).exists) {
    throw new Error(`No user has the id ${uid}`);
  }
  return uid;
}

/**
 * The linked user as the admin screen shows it.
 * @param {FirebaseFirestore.Firestore} db
 * @param {string|null|undefined} uid
 * @return {Promise<Object>}
 */
async function linkedUserSummary(db, uid) {
  const user = uid ?
    (await db.collection("users").doc(uid).get()).data() || {} :
    {};
  return {
    linkedUserId: uid || null,
    linkedUserName: user.displayName || user.username || null,
    linkedUserEmail: user.email || null,
  };
}

module.exports = {
  API_GRANT_SPOTS,
  API_GRANT_SPOT_LISTS,
  API_GRANT_EVENTS,
  API_GRANT_EVENT_DRAFTS,
  API_GRANT_SPOT_DRAFTS,
  API_GRANTS,
  DRAFT_GRANTS,
  DEFAULT_API_GRANTS,
  LEGACY_API_GRANTS,
  grantsOfApiClient,
  linkedUserIdOf,
  linkedUserSummary,
  parseGrantsInput,
  parseLinkedUserId,
};
