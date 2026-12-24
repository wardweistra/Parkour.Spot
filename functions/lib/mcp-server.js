/**
 * Stateless Streamable HTTP MCP server for ParkourSpot spots, spot lists and
 * events (API-key auth).
 */

const {
  API_GRANT_EVENT_DRAFTS,
  API_GRANT_EVENTS,
  API_GRANT_SPOTS,
  API_GRANT_SPOT_DRAFTS,
  API_GRANT_SPOT_LISTS,
  DRAFT_GRANTS,
} = require("./api-grants");
const {
  VALID_GOOD_FOR_VALUES,
  VALID_SPOT_ACCESS_VALUES,
  VALID_SPOT_FACILITY_KEYS,
  VALID_SPOT_FACILITY_VALUES,
  VALID_SPOT_FEATURE_VALUES,
} = require("./spot-attributes");
const {SpotApiError} = require("./spot-api");

const PROTOCOL_VERSION = "2024-11-05";
const SERVER_INFO = {
  name: "parkourspot",
  version: "1.0.0",
};
const SERVER_INSTRUCTIONS =
  "Parkour spot and event discovery for ParkourSpot. " +
  "Use search_spots to find spots by name or map bounds, get_spot for " +
  "full details, and list_spot_list_spots to list every spot in a public " +
  "or unlisted spot list when you already have the list id. " +
  "Use search_events to find upcoming events by name, spot or map bounds " +
  "(past events only per spot), and get_event for one event. " +
  "With the event-drafts and spot-drafts grants, create_event_draft and " +
  "create_spot_draft save a private draft in the account the key belongs " +
  "to. That person checks it and submits it " +
  "in the app: nothing can be published from here. " +
  "To add photos to a draft, call create_draft_photo_upload and send each " +
  "file to its uploadUrl. " +
  "No other writes, ratings, or admin tools.";

const EVENT_DRAFT_PROPERTIES = {
  title: {type: ["string", "null"], maxLength: 200},
  description: {type: ["string", "null"], maxLength: 2000},
  websiteUrl: {type: ["string", "null"], description: "http(s) URL"},
  schedule: {
    type: ["object", "null"],
    description:
      "Replaced as a whole. For an all-day event set isDateOnly, give dates " +
      "like 2027-05-30 and a timeZone. Otherwise give date-times with " +
      "offset, like 2027-05-30T14:00:00+02:00.",
    properties: {
      startAt: {type: "string"},
      endAt: {type: ["string", "null"]},
      isDateOnly: {type: "boolean"},
      timeZone: {
        type: ["string", "null"],
        description: "IANA name, like Europe/Paris",
      },
    },
    required: ["startAt"],
    additionalProperties: false,
  },
  location: {
    type: ["object", "null"],
    description:
      "A place on the map. Give only one of location, spotIds and " +
      "spotListIds; setting one clears the others. Never guess coordinates.",
    properties: {
      latitude: {type: "number", minimum: -90, maximum: 90},
      longitude: {type: "number", minimum: -180, maximum: 180},
      address: {type: ["string", "null"], maxLength: 500},
    },
    required: ["latitude", "longitude"],
    additionalProperties: false,
  },
  spotIds: {
    type: "array",
    items: {type: "string"},
    maxItems: 50,
    description: "Ids of the ParkourSpot spots the event is at",
  },
  spotListIds: {
    type: "array",
    items: {type: "string"},
    maxItems: 10,
    description: "Ids of the public or unlisted spot lists the event is at",
  },
};

/**
 * @param {Set<string>} values
 * @param {string} description
 * @return {Object}
 */
function choicesSchema(values, description) {
  return {
    type: ["array", "null"],
    items: {type: "string", enum: [...values]},
    description,
  };
}

const SPOT_DRAFT_PROPERTIES = {
  name: {type: ["string", "null"], maxLength: 200},
  description: {type: ["string", "null"], maxLength: 2000},
  location: {
    ...EVENT_DRAFT_PROPERTIES.location,
    description: "Where the spot is. Never guess coordinates.",
  },
  spotAccess: {
    type: ["string", "null"],
    enum: [...VALID_SPOT_ACCESS_VALUES, null],
  },
  spotFeatures: choicesSchema(
      VALID_SPOT_FEATURE_VALUES, "What is there. Replaced as a whole."),
  spotFacilities: {
    type: ["object", "null"],
    description: "Replaced as a whole. Leave out what you don't know.",
    properties: Object.fromEntries([...VALID_SPOT_FACILITY_KEYS].map(
        (key) => [key, {
          type: "string", enum: [...VALID_SPOT_FACILITY_VALUES],
        }],
    )),
    additionalProperties: false,
  },
  goodFor: choicesSchema(
      VALID_GOOD_FOR_VALUES,
      "Kinds of movement it suits. Replaced as a whole."),
};

const TOOLS = [
  {
    name: "search_spots",
    description:
      "Search parkour spots by name query (q, min 2 characters) or by " +
      "geographic bounds (minLat, maxLat, minLng, maxLng). " +
      "Returns spots, totalCount, and shownCount.",
    inputSchema: {
      type: "object",
      properties: {
        query: {
          type: "string",
          description: "Name search query (at least 2 characters)",
        },
        limit: {
          type: "integer",
          description:
            "Max results (1–100). Default 20 for query, 100 for bounds.",
          minimum: 1,
          maximum: 100,
        },
        minLat: {type: "number", description: "Southern bound latitude"},
        maxLat: {type: "number", description: "Northern bound latitude"},
        minLng: {type: "number", description: "Western bound longitude"},
        maxLng: {type: "number", description: "Eastern bound longitude"},
      },
      additionalProperties: false,
    },
  },
  {
    name: "get_spot",
    description: "Get a single parkour spot by its document id.",
    inputSchema: {
      type: "object",
      properties: {
        spotId: {
          type: "string",
          description: "Firestore spot document id",
        },
      },
      required: ["spotId"],
      additionalProperties: false,
    },
  },
  {
    name: "list_spot_list_spots",
    description:
      "List every parkour spot in a public or unlisted spot list, in list " +
      "order. Requires the spot list id. Private lists are not available. " +
      "Returns list, spots, totalCount, and shownCount. A spot may include " +
      "listNote from the list entry.",
    inputSchema: {
      type: "object",
      properties: {
        listId: {
          type: "string",
          description: "Firestore spot list document id",
        },
      },
      required: ["listId"],
      additionalProperties: false,
    },
  },
  {
    name: "search_events",
    description:
      "Search parkour events (jams, workshops, competitions). Give at least " +
      "one of query, spotId, or all four bounds; every input given must " +
      "match. Name and area searches return upcoming and ongoing events " +
      "only; includePast adds past events and requires spotId. An event " +
      "without an end time counts as past once it starts. Sorted by start " +
      "time. Includes imported events still awaiting moderator review, " +
      "never hidden events or duplicates. Returns events, totalCount, and " +
      "shownCount.",
    inputSchema: {
      type: "object",
      properties: {
        query: {
          type: "string",
          description:
            "Search words (at least 2 characters); every word must match " +
            "the start of a word in the event title or city",
        },
        spotId: {
          type: "string",
          description: "Only events linked to this spot document id",
        },
        includePast: {
          type: "boolean",
          description: "Also return past events. Requires spotId.",
        },
        limit: {
          type: "integer",
          description: "Max results (1–100). Default 50.",
          minimum: 1,
          maximum: 100,
        },
        minLat: {type: "number", description: "Southern bound latitude"},
        maxLat: {type: "number", description: "Northern bound latitude"},
        minLng: {type: "number", description: "Western bound longitude"},
        maxLng: {type: "number", description: "Eastern bound longitude"},
      },
      additionalProperties: false,
    },
  },
  {
    name: "get_event",
    description:
      "Get a single parkour event by its document id. A duplicate event " +
      "is returned with duplicateOf set to the original event id.",
    inputSchema: {
      type: "object",
      properties: {
        eventId: {
          type: "string",
          description: "Firestore event document id",
        },
      },
      required: ["eventId"],
      additionalProperties: false,
    },
  },
  {
    name: "create_event_draft",
    description:
      "Save a private event draft for the person this key belongs to. Every " +
      "event field is optional, so leave out what you don't know. Search " +
      "existing events first to avoid duplicates. The draft is not public " +
      "and not submitted: give the person its url to finish it. The result " +
      "lists what is still missing.",
    annotations: {
      readOnlyHint: false,
      destructiveHint: false,
      idempotentHint: true,
      openWorldHint: false,
    },
    inputSchema: {
      type: "object",
      properties: {
        idempotencyKey: {
          type: "string",
          minLength: 1,
          maxLength: 200,
          description:
            "Your own unique id for this event. Repeating a call with the " +
            "same key returns the first draft instead of making another.",
        },
        ...EVENT_DRAFT_PROPERTIES,
      },
      required: ["idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "update_event_draft",
    description:
      "Change an event draft this key created. Only the fields given change; " +
      "null clears one. This can overwrite edits the person made in the " +
      "app, so read the draft first.",
    annotations: {
      readOnlyHint: false,
      destructiveHint: true,
      idempotentHint: true,
      openWorldHint: false,
    },
    inputSchema: {
      type: "object",
      properties: {
        draftId: {type: "string"},
        ...EVENT_DRAFT_PROPERTIES,
      },
      required: ["draftId"],
      additionalProperties: false,
    },
  },
  {
    name: "create_draft_photo_upload",
    description:
      "Get a link to add one photo to an event or spot draft this key " +
      "created. Then POST " +
      "the image file as the raw request body to uploadUrl, for example with " +
      "the curl command in the result. Never paste image data into a tool " +
      "call. The link needs no API key, works once and expires after 10 " +
      "minutes; ask for one per photo. If you cannot send HTTP requests, " +
      "the person can add photos in the app through the draft's url.",
    annotations: {
      readOnlyHint: false,
      destructiveHint: false,
      idempotentHint: false,
      openWorldHint: false,
    },
    inputSchema: {
      type: "object",
      properties: {draftId: {type: "string"}},
      required: ["draftId"],
      additionalProperties: false,
    },
  },
  {
    name: "get_event_draft",
    description:
      "Get one event draft this key created. A submitted or deleted draft is " +
      "not found.",
    annotations: {readOnlyHint: true},
    inputSchema: {
      type: "object",
      properties: {draftId: {type: "string"}},
      required: ["draftId"],
      additionalProperties: false,
    },
  },
  {
    name: "list_event_drafts",
    description:
      "List the open event drafts this key created, last changed first.",
    annotations: {readOnlyHint: true},
    inputSchema: {
      type: "object",
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: "create_spot_draft",
    description:
      "Save a private draft of a new parkour spot for the person this key " +
      "belongs to. Every spot field is optional, so leave out what you don't " +
      "know. Search existing spots first to avoid duplicates. The draft is " +
      "not public and not submitted: give the person its url to finish it. " +
      "The result lists what is still missing. A spot needs at least one " +
      "photo, see create_draft_photo_upload.",
    annotations: {
      readOnlyHint: false,
      destructiveHint: false,
      idempotentHint: true,
      openWorldHint: false,
    },
    inputSchema: {
      type: "object",
      properties: {
        idempotencyKey: {
          type: "string",
          minLength: 1,
          maxLength: 200,
          description:
            "Your own unique id for this spot. Repeating a call with the " +
            "same key returns the first draft instead of making another.",
        },
        ...SPOT_DRAFT_PROPERTIES,
      },
      required: ["idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "update_spot_draft",
    description:
      "Change a spot draft this key created. Only the fields given change; " +
      "null clears one. This can overwrite edits the person made in the " +
      "app, so read the draft first.",
    annotations: {
      readOnlyHint: false,
      destructiveHint: true,
      idempotentHint: true,
      openWorldHint: false,
    },
    inputSchema: {
      type: "object",
      properties: {
        draftId: {type: "string"},
        ...SPOT_DRAFT_PROPERTIES,
      },
      required: ["draftId"],
      additionalProperties: false,
    },
  },
  {
    name: "get_spot_draft",
    description:
      "Get one spot draft this key created. A submitted or deleted draft is " +
      "not found.",
    annotations: {readOnlyHint: true},
    inputSchema: {
      type: "object",
      properties: {draftId: {type: "string"}},
      required: ["draftId"],
      additionalProperties: false,
    },
  },
  {
    name: "list_spot_drafts",
    description:
      "List the open spot drafts this key created, last changed first.",
    annotations: {readOnlyHint: true},
    inputSchema: {
      type: "object",
      properties: {},
      additionalProperties: false,
    },
  },
];

/** Grant needed per tool; one of them when there are several. */
const TOOL_GRANTS = Object.freeze({
  search_spots: API_GRANT_SPOTS,
  get_spot: API_GRANT_SPOTS,
  list_spot_list_spots: API_GRANT_SPOT_LISTS,
  search_events: API_GRANT_EVENTS,
  get_event: API_GRANT_EVENTS,
  create_event_draft: API_GRANT_EVENT_DRAFTS,
  update_event_draft: API_GRANT_EVENT_DRAFTS,
  create_draft_photo_upload: DRAFT_GRANTS,
  get_event_draft: API_GRANT_EVENT_DRAFTS,
  list_event_drafts: API_GRANT_EVENT_DRAFTS,
  create_spot_draft: API_GRANT_SPOT_DRAFTS,
  update_spot_draft: API_GRANT_SPOT_DRAFTS,
  get_spot_draft: API_GRANT_SPOT_DRAFTS,
  list_spot_drafts: API_GRANT_SPOT_DRAFTS,
});

/**
 * @param {string[]} grants
 * @param {string} tool
 * @return {boolean}
 */
function mayUseTool(grants, tool) {
  return [TOOL_GRANTS[tool]].flat().some((grant) => grants.includes(grant));
}

/**
 * Allow missing Origin (non-browser clients). When present, require http(s)
 * or chrome-extension schemes to mitigate trivial DNS-rebinding abuse.
 * @param {string|undefined|null} origin
 * @return {boolean}
 */
function isAllowedOrigin(origin) {
  if (origin === undefined || origin === null || origin === "") {
    return true;
  }
  if (typeof origin !== "string") {
    return false;
  }
  if (origin === "null") {
    return true;
  }
  try {
    const url = new URL(origin);
    return url.protocol === "https:" ||
        url.protocol === "http:" ||
        url.protocol === "chrome-extension:";
  } catch (e) {
    return false;
  }
}

/**
 * @param {Object} body
 * @return {boolean}
 */
function isJsonRpcNotification(body) {
  return body &&
      typeof body === "object" &&
      body.jsonrpc === "2.0" &&
      typeof body.method === "string" &&
      !Object.prototype.hasOwnProperty.call(body, "id");
}

/**
 * @param {unknown} id
 * @param {Object} result
 * @return {Object}
 */
function jsonRpcResult(id, result) {
  return {jsonrpc: "2.0", id: id === undefined ? null : id, result};
}

/**
 * @param {unknown} id
 * @param {number} code
 * @param {string} message
 * @param {unknown} [data]
 * @return {Object}
 */
function jsonRpcError(id, code, message, data) {
  const error = {code, message};
  if (data !== undefined) {
    error.data = data;
  }
  return {jsonrpc: "2.0", id: id === undefined ? null : id, error};
}

/**
 * @param {Object} spotApi createSpotApi() instance
 * @param {Object} eventApi createEventApi() instance
 * @param {Object} draftApi createDraftApi() instance
 * @return {Function}
 */
function createMcpHandler(spotApi, eventApi, draftApi) {
  /**
   * @param {Object} args
   * @param {string} clientId
   * @return {Promise<Object>}
   */
  async function callSearchSpots(args, clientId) {
    const input = args || {};
    const result = await spotApi.searchSpotsForApi({
      query: input.query,
      limit: input.limit,
      minLat: input.minLat,
      maxLat: input.maxLat,
      minLng: input.minLng,
      maxLng: input.maxLng,
    });
    await spotApi.recordApiClientUsage(clientId);
    return result;
  }

  /**
   * @param {Object} args
   * @param {string} clientId
   * @return {Promise<Object>}
   */
  async function callGetSpot(args, clientId) {
    const spotId = args && args.spotId;
    const spot = await spotApi.getSpotForApi(spotId);
    await spotApi.recordApiClientUsage(clientId);
    return spot;
  }

  /**
   * @param {Object} args
   * @param {string} clientId
   * @return {Promise<Object>}
   */
  async function callListSpotListSpots(args, clientId) {
    const listId = args && args.listId;
    const result = await spotApi.listSpotsForSpotList(listId);
    await spotApi.recordApiClientUsage(clientId);
    return result;
  }

  /**
   * The event API parses REST query strings, so booleans go in as text.
   * @param {Object} args
   * @param {string} clientId
   * @return {Promise<Object>}
   */
  async function callSearchEvents(args, clientId) {
    const input = args || {};
    const includePast = typeof input.includePast === "boolean" ?
      String(input.includePast) :
      input.includePast;
    const result = await eventApi.searchEventsForApi({
      q: input.query,
      spotId: input.spotId,
      includePast,
      limit: input.limit,
      minLat: input.minLat,
      maxLat: input.maxLat,
      minLng: input.minLng,
      maxLng: input.maxLng,
    });
    await spotApi.recordApiClientUsage(clientId);
    return result;
  }

  /**
   * @param {Object} args
   * @param {string} clientId
   * @return {Promise<Object>}
   */
  async function callGetEvent(args, clientId) {
    const eventId = args && args.eventId;
    const event = await eventApi.getEventForApi(eventId);
    await spotApi.recordApiClientUsage(clientId);
    return event;
  }

  /**
   * @param {string} name
   * @param {Object} args
   * @param {Object} client Authenticated API client
   * @return {Promise<Object>}
   */
  async function callDraftTool(name, args, client) {
    const kind = name.includes("spot") ? "spot" : "event";
    let result;
    if (name === "create_draft_photo_upload") {
      result = await draftApi.createDraftPhotoUpload(client, args.draftId);
    } else if (name.startsWith("create_")) {
      const {idempotencyKey, ...fields} = args;
      result = await draftApi.createDraft(kind, client, fields, idempotencyKey);
    } else if (name.startsWith("update_")) {
      const {draftId, ...fields} = args;
      result = await draftApi.updateDraft(kind, client, draftId, fields);
    } else if (name.startsWith("get_")) {
      result = await draftApi.getDraft(kind, client, args.draftId);
    } else {
      result = await draftApi.listDrafts(kind, client);
    }
    await spotApi.recordApiClientUsage(client.clientId);
    return result;
  }

  /**
   * @param {Object} body
   * @param {Object} client Authenticated API client
   * @return {Promise<Object|null>}
   */
  async function handleJsonRpc(body, client) {
    const {clientId, grants} = client;
    if (!body || body.jsonrpc !== "2.0" || typeof body.method !== "string") {
      return jsonRpcError(
          body && body.id !== undefined ? body.id : null,
          -32600,
          "Invalid Request",
      );
    }

    const {method, id, params} = body;

    if (method === "notifications/initialized" ||
        method.startsWith("notifications/")) {
      return null;
    }

    if (method === "initialize") {
      return jsonRpcResult(id, {
        protocolVersion: PROTOCOL_VERSION,
        capabilities: {
          tools: {},
        },
        serverInfo: SERVER_INFO,
        instructions: SERVER_INSTRUCTIONS,
      });
    }

    if (method === "ping") {
      return jsonRpcResult(id, {});
    }

    if (method === "tools/list") {
      return jsonRpcResult(id, {
        tools: TOOLS.filter((tool) => mayUseTool(grants, tool.name)),
      });
    }

    if (method === "tools/call") {
      const name = params && params.name;
      const args = (params && params.arguments) || {};
      if (typeof name !== "string") {
        return jsonRpcError(id, -32602, "Invalid params: name is required");
      }
      try {
        const isTool = Object.prototype.hasOwnProperty.call(TOOL_GRANTS, name);
        if (isTool && !mayUseTool(grants, name)) {
          throw new SpotApiError(
              403,
              "This API key lacks the grant for this tool: " +
              [TOOL_GRANTS[name]].flat().join(" or "),
          );
        }
        let toolResult;
        if (name === "search_spots") {
          toolResult = await callSearchSpots(args, clientId);
        } else if (name === "get_spot") {
          toolResult = await callGetSpot(args, clientId);
        } else if (name === "list_spot_list_spots") {
          toolResult = await callListSpotListSpots(args, clientId);
        } else if (name === "search_events") {
          toolResult = await callSearchEvents(args, clientId);
        } else if (name === "get_event") {
          toolResult = await callGetEvent(args, clientId);
        } else if (isTool) {
          toolResult = await callDraftTool(name, args, client);
        } else {
          return jsonRpcResult(id, {
            content: [{type: "text", text: `Unknown tool: ${name}`}],
            isError: true,
          });
        }
        return jsonRpcResult(id, {
          content: [{
            type: "text",
            text: JSON.stringify(toolResult, null, 2),
          }],
        });
      } catch (error) {
        if (error instanceof SpotApiError) {
          return jsonRpcResult(id, {
            content: [{type: "text", text: error.message}],
            isError: true,
          });
        }
        console.error("mcp tools/call error:", error);
        return jsonRpcResult(id, {
          content: [{type: "text", text: "Internal server error"}],
          isError: true,
        });
      }
    }

    return jsonRpcError(id, -32601, `Method not found: ${method}`);
  }

  return async function mcpHandler(req, res) {
    try {
      const origin = req.headers.origin || req.headers.Origin;
      if (!isAllowedOrigin(origin)) {
        res.status(403).json(
            jsonRpcError(null, -32000, "Forbidden origin"),
        );
        return;
      }

      if (req.method === "OPTIONS") {
        res.status(204).send("");
        return;
      }

      if (req.method === "GET") {
        res.status(405)
            .set("Allow", "POST, OPTIONS")
            .json({error: "MCP endpoint accepts POST JSON-RPC only"});
        return;
      }

      if (req.method !== "POST") {
        res.status(405)
            .set("Allow", "POST, OPTIONS")
            .json({error: "Method not allowed"});
        return;
      }

      let client;
      try {
        client = await spotApi.authenticateApiClient(req);
      } catch (error) {
        if (error instanceof SpotApiError) {
          res.status(error.status).json({error: error.message});
          return;
        }
        throw error;
      }

      let message = req.body;
      if (Buffer.isBuffer(message)) {
        try {
          message = JSON.parse(message.toString("utf8"));
        } catch (e) {
          res.status(400).json(jsonRpcError(null, -32700, "Parse error"));
          return;
        }
      } else if (typeof message === "string") {
        try {
          message = JSON.parse(message);
        } catch (e) {
          res.status(400).json(jsonRpcError(null, -32700, "Parse error"));
          return;
        }
      } else if (
        (message === undefined || message === null ||
          (typeof message === "object" && !Array.isArray(message) &&
            Object.keys(message).length === 0)) &&
        req.rawBody
      ) {
        try {
          const raw = Buffer.isBuffer(req.rawBody) ?
            req.rawBody.toString("utf8") :
            String(req.rawBody);
          message = JSON.parse(raw);
        } catch (e) {
          res.status(400).json(jsonRpcError(null, -32700, "Parse error"));
          return;
        }
      }

      if (!message || typeof message !== "object") {
        res.status(400).json(jsonRpcError(null, -32700, "Parse error"));
        return;
      }

      if (isJsonRpcNotification(message)) {
        await handleJsonRpc(message, client);
        res.status(202).send("");
        return;
      }

      const response = await handleJsonRpc(message, client);
      if (response === null) {
        res.status(202).send("");
        return;
      }
      res.set("Content-Type", "application/json; charset=utf-8");
      res.status(200).json(response);
    } catch (error) {
      console.error("mcpServer error:", error);
      res.status(500).json(
          jsonRpcError(null, -32603, "Internal server error"),
      );
    }
  };
}

module.exports = {
  PROTOCOL_VERSION,
  SERVER_INFO,
  SERVER_INSTRUCTIONS,
  TOOLS,
  isAllowedOrigin,
  isJsonRpcNotification,
  jsonRpcResult,
  jsonRpcError,
  createMcpHandler,
};
