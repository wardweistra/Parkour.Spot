/**
 * Routes of the REST API (/api/v1) and the grant each one needs.
 */

const {
  API_GRANT_EVENT_DRAFTS,
  API_GRANT_EVENTS,
  API_GRANT_SPOTS,
  API_GRANT_SPOT_DRAFTS,
  API_GRANT_SPOT_LISTS,
} = require("./api-grants");

/**
 * @param {string} kind
 * @param {string} grant
 * @return {Object[]}
 */
function draftRoutes(kind, grant) {
  const all = new RegExp(`^/api/v1/${kind}-drafts/?$`);
  const one = new RegExp(`^/api/v1/${kind}-drafts/([^/]+)$`);
  const photos = new RegExp(`^/api/v1/${kind}-drafts/([^/]+)/photos$`);
  return [
    {name: "getDraft", kind, grant, pattern: one},
    {name: "updateDraft", kind, grant, pattern: one, method: "PATCH"},
    {name: "listDrafts", kind, grant, pattern: all},
    {name: "createDraft", kind, grant, pattern: all, method: "POST"},
    {name: "addDraftPhoto", kind, grant, pattern: photos, method: "POST"},
  ];
}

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
  ...draftRoutes("event", API_GRANT_EVENT_DRAFTS),
  ...draftRoutes("spot", API_GRANT_SPOT_DRAFTS),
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
 * @return {{name: string, grant: string|null, id: string|null,
 *   kind: (string|undefined)}|null} Without a grant, the route takes no API
 *   key. Draft routes have a kind
 */
function matchApiRoute(path, method = "GET") {
  for (const route of ROUTES) {
    if ((route.method || "GET") !== method) continue;
    const match = route.pattern.exec(path);
    if (!match) continue;
    const {name, grant, kind} = route;
    return {name, grant, id: match[1] || null, ...(kind && {kind})};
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
