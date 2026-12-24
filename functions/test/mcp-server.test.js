const {
  isAllowedOrigin,
  isJsonRpcNotification,
  jsonRpcResult,
  createMcpHandler,
  TOOLS,
  PROTOCOL_VERSION,
} = require("../lib/mcp-server");
const {SpotApiError} = require("../lib/spot-api");

describe("isAllowedOrigin", () => {
  it("allows missing origin", () => {
    expect(isAllowedOrigin(undefined)).toBe(true);
    expect(isAllowedOrigin("")).toBe(true);
  });
  it("allows https origins", () => {
    expect(isAllowedOrigin("https://parkour.spot")).toBe(true);
  });
  it("rejects garbage", () => {
    expect(isAllowedOrigin("not a url")).toBe(false);
  });
});

describe("isJsonRpcNotification", () => {
  it("detects notifications without id", () => {
    expect(isJsonRpcNotification({
      jsonrpc: "2.0",
      method: "notifications/initialized",
    })).toBe(true);
    expect(isJsonRpcNotification({
      jsonrpc: "2.0",
      id: 1,
      method: "initialize",
    })).toBe(false);
  });
});

function mockRes() {
  const res = {
    statusCode: 200,
    body: null,
    headers: {},
    status(code) {
      this.statusCode = code;
      return this;
    },
    set(key, value) {
      this.headers[key] = value;
      return this;
    },
    json(payload) {
      this.body = payload;
      return this;
    },
    send(payload) {
      this.body = payload;
      return this;
    },
  };
  return res;
}

describe("createMcpHandler", () => {
  function createApi(overrides = {}) {
    return {
      authenticateApiClient: jest.fn().mockResolvedValue({
        clientId: "c1",
        grants: ["spots", "spot-lists", "events"],
      }),
      recordApiClientUsage: jest.fn().mockResolvedValue(undefined),
      searchSpotsForApi: jest.fn().mockResolvedValue({
        spots: [{id: "s1"}],
        totalCount: 1,
        shownCount: 1,
      }),
      getSpotForApi: jest.fn().mockResolvedValue({id: "s1", name: "Wall"}),
      listSpotsForSpotList: jest.fn().mockResolvedValue({
        list: {id: "list1", name: "Essentials", visibility: "public"},
        spots: [{id: "s1"}],
        totalCount: 1,
        shownCount: 1,
      }),
      searchEventsForApi: jest.fn().mockResolvedValue({
        events: [{id: "e1", title: "Sunday Jam"}],
        totalCount: 1,
        shownCount: 1,
      }),
      getEventForApi: jest.fn().mockResolvedValue({
        id: "e1",
        title: "Sunday Jam",
      }),
      ...overrides,
    };
  }

  function twoApis() {
    const api = createApi();
    return [api, api];
  }

  it("rejects unauthorized requests", async () => {
    const api = createApi({
      authenticateApiClient: jest.fn().mockRejectedValue(
          new SpotApiError(401, "API key required"),
      ),
    });
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {jsonrpc: "2.0", id: 1, method: "initialize"},
    }, res);
    expect(res.statusCode).toBe(401);
    expect(res.body.error).toMatch(/API key/);
  });

  it("handles initialize", async () => {
    const handler = createMcpHandler(...twoApis());
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {jsonrpc: "2.0", id: 1, method: "initialize", params: {}},
    }, res);
    expect(res.statusCode).toBe(200);
    expect(res.body).toEqual(jsonRpcResult(1, expect.objectContaining({
      protocolVersion: PROTOCOL_VERSION,
      serverInfo: expect.objectContaining({name: "parkourspot"}),
      capabilities: {tools: {}},
    })));
  });

  it("handles tools/list", async () => {
    const api = createApi({
      authenticateApiClient: jest.fn().mockResolvedValue({
        clientId: "c1",
        grants: [
          "spots", "spot-lists", "events", "event-drafts", "spot-drafts",
        ],
      }),
    });
    const handler = createMcpHandler(api, api, {});
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {jsonrpc: "2.0", id: 2, method: "tools/list"},
    }, res);
    expect(res.body.result.tools).toEqual(TOOLS);
  });

  it("lists and runs only granted tools", async () => {
    const api = createApi({
      authenticateApiClient: jest.fn().mockResolvedValue({
        clientId: "c1",
        grants: ["spots", "events"],
      }),
    });
    const handler = createMcpHandler(api, api);
    const listRes = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {jsonrpc: "2.0", id: 1, method: "tools/list"},
    }, listRes);
    expect(listRes.body.result.tools.map((tool) => tool.name))
        .toEqual(["search_spots", "get_spot", "search_events", "get_event"]);

    const callRes = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 2,
        method: "tools/call",
        params: {name: "list_spot_list_spots", arguments: {listId: "l1"}},
      },
    }, callRes);
    expect(callRes.body.result.isError).toBe(true);
    expect(callRes.body.result.content[0].text).toContain("spot-lists");
    expect(api.listSpotsForSpotList).not.toHaveBeenCalled();
    expect(api.recordApiClientUsage).not.toHaveBeenCalled();
  });

  it("handles notifications with 202", async () => {
    const handler = createMcpHandler(...twoApis());
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {jsonrpc: "2.0", method: "notifications/initialized"},
    }, res);
    expect(res.statusCode).toBe(202);
  });

  it("calls search_spots tool", async () => {
    const api = createApi();
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 3,
        method: "tools/call",
        params: {
          name: "search_spots",
          arguments: {query: "wall", limit: 5},
        },
      },
    }, res);
    expect(api.searchSpotsForApi).toHaveBeenCalledWith({
      query: "wall",
      limit: 5,
      minLat: undefined,
      maxLat: undefined,
      minLng: undefined,
      maxLng: undefined,
    });
    expect(api.recordApiClientUsage).toHaveBeenCalledWith("c1");
    expect(res.body.result.isError).toBeUndefined();
    expect(res.body.result.content[0].text).toContain("s1");
  });

  it("calls get_spot tool", async () => {
    const api = createApi();
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 4,
        method: "tools/call",
        params: {name: "get_spot", arguments: {spotId: "s1"}},
      },
    }, res);
    expect(api.getSpotForApi).toHaveBeenCalledWith("s1");
    expect(res.body.result.content[0].text).toContain("Wall");
  });

  it("calls list_spot_list_spots tool", async () => {
    const api = createApi();
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 6,
        method: "tools/call",
        params: {
          name: "list_spot_list_spots",
          arguments: {listId: "list1"},
        },
      },
    }, res);
    expect(api.listSpotsForSpotList).toHaveBeenCalledWith("list1");
    expect(api.recordApiClientUsage).toHaveBeenCalledWith("c1");
    expect(res.body.result.isError).toBeUndefined();
    expect(res.body.result.content[0].text).toContain("Essentials");
  });

  it("returns tool error for SpotApiError", async () => {
    const api = createApi({
      getSpotForApi: jest.fn().mockRejectedValue(
          new SpotApiError(404, "Spot not found"),
      ),
    });
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 5,
        method: "tools/call",
        params: {name: "get_spot", arguments: {spotId: "x"}},
      },
    }, res);
    expect(res.statusCode).toBe(200);
    expect(res.body.result.isError).toBe(true);
    expect(res.body.result.content[0].text).toBe("Spot not found");
  });

  it("hides and refuses event tools without the events grant", async () => {
    const api = createApi({
      authenticateApiClient: jest.fn().mockResolvedValue({
        clientId: "c1",
        grants: ["spots", "spot-lists"],
      }),
    });
    const handler = createMcpHandler(api, api);
    const listRes = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {jsonrpc: "2.0", id: 1, method: "tools/list"},
    }, listRes);
    expect(listRes.body.result.tools.map((tool) => tool.name))
        .toEqual(["search_spots", "get_spot", "list_spot_list_spots"]);

    const callRes = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 2,
        method: "tools/call",
        params: {name: "get_event", arguments: {eventId: "e1"}},
      },
    }, callRes);
    expect(callRes.body.result.isError).toBe(true);
    expect(callRes.body.result.content[0].text).toContain("events");
    expect(api.getEventForApi).not.toHaveBeenCalled();
    expect(api.recordApiClientUsage).not.toHaveBeenCalled();
  });

  it("calls search_events tool with REST parameter names", async () => {
    const spotApi = createApi();
    const eventApi = {
      searchEventsForApi: jest.fn().mockResolvedValue({
        events: [{id: "e1", title: "Sunday Jam"}],
        totalCount: 1,
        shownCount: 1,
      }),
    };
    const handler = createMcpHandler(spotApi, eventApi);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 7,
        method: "tools/call",
        params: {
          name: "search_events",
          arguments: {query: "jam", spotId: "s1", includePast: true, limit: 10},
        },
      },
    }, res);
    expect(eventApi.searchEventsForApi).toHaveBeenCalledWith({
      q: "jam",
      spotId: "s1",
      includePast: "true",
      limit: 10,
      minLat: undefined,
      maxLat: undefined,
      minLng: undefined,
      maxLng: undefined,
    });
    expect(spotApi.searchSpotsForApi).not.toHaveBeenCalled();
    expect(spotApi.recordApiClientUsage).toHaveBeenCalledWith("c1");
    expect(res.body.result.isError).toBeUndefined();
    expect(res.body.result.content[0].text).toContain("Sunday Jam");
  });

  it("passes bounds and leaves includePast unset when absent", async () => {
    const api = createApi();
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 8,
        method: "tools/call",
        params: {
          name: "search_events",
          arguments: {minLat: 52.3, maxLat: 52.4, minLng: 4.8, maxLng: 5.0},
        },
      },
    }, res);
    expect(api.searchEventsForApi).toHaveBeenCalledWith(
        expect.objectContaining({
          includePast: undefined,
          minLat: 52.3,
          maxLat: 52.4,
          minLng: 4.8,
          maxLng: 5.0,
        }),
    );
  });

  it("returns search_events validation errors as tool errors", async () => {
    const api = createApi({
      searchEventsForApi: jest.fn().mockRejectedValue(
          new SpotApiError(400, "includePast=true requires spotId"),
      ),
    });
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 9,
        method: "tools/call",
        params: {
          name: "search_events",
          arguments: {query: "jam", includePast: true},
        },
      },
    }, res);
    expect(res.statusCode).toBe(200);
    expect(res.body.result.isError).toBe(true);
    expect(res.body.result.content[0].text)
        .toBe("includePast=true requires spotId");
    expect(api.recordApiClientUsage).not.toHaveBeenCalled();
  });

  it("calls get_event tool", async () => {
    const api = createApi();
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 10,
        method: "tools/call",
        params: {name: "get_event", arguments: {eventId: "e1"}},
      },
    }, res);
    expect(api.getEventForApi).toHaveBeenCalledWith("e1");
    expect(api.recordApiClientUsage).toHaveBeenCalledWith("c1");
    expect(res.body.result.content[0].text).toContain("Sunday Jam");
  });

  it("returns not found for get_event as a tool error", async () => {
    const api = createApi({
      getEventForApi: jest.fn().mockRejectedValue(
          new SpotApiError(404, "Event not found"),
      ),
    });
    const handler = createMcpHandler(api, api);
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {},
      body: {
        jsonrpc: "2.0",
        id: 11,
        method: "tools/call",
        params: {name: "get_event", arguments: {eventId: "missing"}},
      },
    }, res);
    expect(res.body.result.isError).toBe(true);
    expect(res.body.result.content[0].text).toBe("Event not found");
  });

  it("runs draft tools only with the event-drafts grant", async () => {
    const client = {clientId: "c1", grants: ["events"], linkedUserId: "u1"};
    const api = createApi({
      authenticateApiClient: jest.fn().mockResolvedValue(client),
    });
    const drafts = {
      createDraft: jest.fn().mockResolvedValue({
        draft: {id: "d1"}, created: true,
      }),
    };
    const handler = createMcpHandler(api, api, drafts);
    const call = async () => {
      const res = mockRes();
      await handler({
        method: "POST",
        headers: {},
        body: {jsonrpc: "2.0", id: 1, method: "tools/call", params: {
          name: "create_event_draft",
          arguments: {idempotencyKey: "k1", title: "Jam"},
        }},
      }, res);
      return res.body.result;
    };
    expect((await call()).isError).toBe(true);
    expect(drafts.createDraft).not.toHaveBeenCalled();

    client.grants = ["event-drafts"];
    expect(JSON.parse((await call()).content[0].text))
        .toEqual({draft: {id: "d1"}, created: true});
    expect(drafts.createDraft)
        .toHaveBeenCalledWith("event", client, {title: "Jam"}, "k1");
    expect(api.recordApiClientUsage).toHaveBeenCalledWith("c1");
  });

  it("sends each draft tool to its kind and grant", async () => {
    const client = {clientId: "c1", grants: ["spot-drafts"]};
    const api = createApi({
      authenticateApiClient: jest.fn().mockResolvedValue(client),
    });
    const drafts = Object.fromEntries([
      "updateDraft", "getDraft", "listDrafts", "createDraftPhotoUpload",
    ].map((name) => [name, jest.fn().mockResolvedValue({})]));
    const handler = createMcpHandler(api, api, drafts);
    const rpc = async (method, params) => {
      const res = mockRes();
      await handler({
        method: "POST",
        headers: {},
        body: {jsonrpc: "2.0", id: 1, method, params},
      }, res);
      return res.body.result;
    };
    expect((await rpc("tools/list")).tools.map((tool) => tool.name)).toEqual([
      "create_draft_photo_upload", "create_spot_draft", "update_spot_draft",
      "get_spot_draft", "list_spot_drafts",
    ]);
    const call = (name, args = {}) => rpc("tools/call", {name, arguments: args});
    await call("update_spot_draft", {draftId: "d1", name: "Wall"});
    expect(drafts.updateDraft)
        .toHaveBeenCalledWith("spot", client, "d1", {name: "Wall"});
    await call("get_spot_draft", {draftId: "d1"});
    expect(drafts.getDraft).toHaveBeenCalledWith("spot", client, "d1");
    await call("list_spot_drafts");
    expect(drafts.listDrafts).toHaveBeenCalledWith("spot", client);
    await call("create_draft_photo_upload", {draftId: "d1"});
    expect(drafts.createDraftPhotoUpload).toHaveBeenCalledWith(client, "d1");
    expect((await call("get_event_draft", {draftId: "d1"})).isError).toBe(true);
    client.grants = ["spots"];
    expect((await call("create_draft_photo_upload")).isError).toBe(true);
  });

  it("rejects forbidden origin", async () => {
    const handler = createMcpHandler(...twoApis());
    const res = mockRes();
    await handler({
      method: "POST",
      headers: {origin: "totally-invalid"},
      body: {jsonrpc: "2.0", id: 1, method: "ping"},
    }, res);
    expect(res.statusCode).toBe(403);
  });
});
