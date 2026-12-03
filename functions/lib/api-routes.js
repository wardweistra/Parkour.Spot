/**
 * Routes of the REST API (/api/v1) and the grant each one needs.
 */

const {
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
    name: "listSpotEvents",
    pattern: /^\/api\/v1\/spots\/([^/]+)\/events$/,
    grant: API_GRANT_EVENTS,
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
    name: "findEvent",
    pattern: /^\/api\/v1\/events\/?$/,
    grant: API_GRANT_EVENTS,
  },
];

/**
 * @param {string} path Without query string
 * @return {{name: string, grant: string, id: string|null}|null}
 */
function matchApiRoute(path) {
  for (const {name, pattern, grant} of ROUTES) {
    const match = pattern.exec(path);
    if (match) return {name, grant, id: match[1] || null};
  }
  return null;
}

module.exports = {matchApiRoute};
