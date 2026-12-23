/**
 * Routes of the REST API (/api/v1) and the grant each one needs.
 */

const {
  API_GRANT_EVENT_DRAFTS,
  API_GRANT_EVENTS,
  API_GRANT_SPOTS,
  API_GRANT_SPOT_LISTS,
} = require("./api-grants");

const ROUTES = [
  {
    name: "listSpotListSpots",
    pattern: /^\/api\/v1\/spot-lists\/([^/]+)\/spots$/,
    grant: API_GRANT_SPOT_LISTS,
  },
  {
    name: "getSpot",
    pattern: /^\/api\/v1\/spots\/([^/]+)$/,
    grant: API_GRANT_SPOTS,
  },
  {
    name: "searchSpots",
    pattern: /^\/api\/v1\/spots\/?$/,
    grant: API_GRANT_SPOTS,
  },
  {
    name: "getEvent",
    pattern: /^\/api\/v1\/events\/([^/]+)$/,
    grant: API_GRANT_EVENTS,
  },
  {
    name: "searchEvents",
    pattern: /^\/api\/v1\/events\/?$/,
    grant: API_GRANT_EVENTS,
  },
  {
    name: "getEventDraft",
    pattern: /^\/api\/v1\/event-drafts\/([^/]+)$/,
    grant: API_GRANT_EVENT_DRAFTS,
  },
  {
    name: "updateEventDraft",
    method: "PATCH",
    pattern: /^\/api\/v1\/event-drafts\/([^/]+)$/,
    grant: API_GRANT_EVENT_DRAFTS,
  },
  {
    name: "listEventDrafts",
    pattern: /^\/api\/v1\/event-drafts\/?$/,
    grant: API_GRANT_EVENT_DRAFTS,
  },
  {
    name: "createEventDraft",
    method: "POST",
    pattern: /^\/api\/v1\/event-drafts\/?$/,
    grant: API_GRANT_EVENT_DRAFTS,
  },
  {
    name: "addEventDraftPhoto",
    method: "POST",
    pattern: /^\/api\/v1\/event-drafts\/([^/]+)\/photos$/,
    grant: API_GRANT_EVENT_DRAFTS,
  },
  {
    // The token in the path stands in for an API key.
    name: "receiveDraftPhotoUpload",
    method: "POST",
    pattern: /^\/api\/v1\/draft-photo-uploads\/([^/]+)$/,
    grant: null,
  },
];

/**
 * @param {string} path Without query string
 * @param {string=} method
 * @return {{name: string, grant: string|null, id: string|null}|null} Without a
 *   grant, the route takes no API key
 */
function matchApiRoute(path, method = "GET") {
  for (const {name, pattern, grant, method: routeMethod = "GET"} of ROUTES) {
    if (routeMethod !== method) continue;
    const match = pattern.exec(path);
    if (match) return {name, grant, id: match[1] || null};
  }
  return null;
}

/**
 * Methods a path answers to; empty for an unknown path.
 * @param {string} path Without query string
 * @return {string[]}
 */
function allowedApiMethods(path) {
  return ROUTES
      .filter(({pattern}) => pattern.test(path))
      .map(({method = "GET"}) => method);
}

module.exports = {allowedApiMethods, matchApiRoute};
