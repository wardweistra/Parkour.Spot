const {
  grantsOfApiClient,
  parseGrantsInput,
} = require("../lib/api-grants");
const {allowedApiMethods, matchApiRoute} = require("../lib/api-routes");
const {requireApiGrant} = require("../lib/spot-api");

describe("grantsOfApiClient", () => {
  it("keeps spots and spot lists for keys from before grants", () => {
    expect(grantsOfApiClient({})).toEqual(["spots", "spot-lists"]);
    expect(grantsOfApiClient({grants: null})).toEqual(["spots", "spot-lists"]);
  });
  it("treats an empty or malformed value as no access", () => {
    expect(grantsOfApiClient({grants: []})).toEqual([]);
    expect(grantsOfApiClient({grants: "events"})).toEqual([]);
  });
  it("ignores unknown grants", () => {
    expect(grantsOfApiClient({grants: ["events", "admin"]}))
        .toEqual(["events"]);
  });
});

describe("parseGrantsInput", () => {
  it("orders and deduplicates", () => {
    expect(parseGrantsInput(["events", "spots", "events"]))
        .toEqual(["spots", "events"]);
  });
  it("rejects unknown grants and non-arrays", () => {
    expect(() => parseGrantsInput(["admin"])).toThrow("admin");
    expect(() => parseGrantsInput("spots")).toThrow("array");
  });
});

describe("requireApiGrant", () => {
  it("throws 403 without the grant", () => {
    expect(() => requireApiGrant(["spots"], "spots")).not.toThrow();
    expect(() => requireApiGrant(["spots"], "events"))
        .toThrow(expect.objectContaining({status: 403}));
    expect(() => requireApiGrant(undefined, "events"))
        .toThrow(expect.objectContaining({status: 403}));
  });
});

describe("matchApiRoute", () => {
  it.each([
    ["/api/v1/spots", "searchSpots", "spots", null],
    ["/api/v1/spots/", "searchSpots", "spots", null],
    ["/api/v1/spots/s1", "getSpot", "spots", "s1"],
    ["/api/v1/spot-lists/l1/spots", "listSpotListSpots", "spot-lists", "l1"],
    ["/api/v1/events", "searchEvents", "events", null],
    ["/api/v1/events/e1", "getEvent", "events", "e1"],
  ])("%s", (path, name, grant, id) => {
    expect(matchApiRoute(path)).toEqual({name, grant, id});
  });
  it("separates draft reads and writes by method", () => {
    const grant = "event-drafts";
    expect(matchApiRoute("/api/v1/event-drafts"))
        .toEqual({name: "listEventDrafts", grant, id: null});
    expect(matchApiRoute("/api/v1/event-drafts", "POST"))
        .toEqual({name: "createEventDraft", grant, id: null});
    expect(matchApiRoute("/api/v1/event-drafts/d1", "PATCH"))
        .toEqual({name: "updateEventDraft", grant, id: "d1"});
    expect(allowedApiMethods("/api/v1/event-drafts/d1"))
        .toEqual(["GET", "PATCH"]);
  });
  it("keeps everything else read-only", () => {
    expect(matchApiRoute("/api/v1/events", "POST")).toBeNull();
    expect(matchApiRoute("/api/v1/spots/s1", "PATCH")).toBeNull();
    expect(allowedApiMethods("/api/v1/events")).toEqual(["GET"]);
    expect(allowedApiMethods("/api/v2/events")).toEqual([]);
  });
  it("returns null for anything else", () => {
    expect(matchApiRoute("/api/v1/spots/s1/ratings")).toBeNull();
    expect(matchApiRoute("/api/v1/spots/s1/events")).toBeNull();
    expect(matchApiRoute("/api/v1/spot-lists/l1")).toBeNull();
    expect(matchApiRoute("/api/v2/events")).toBeNull();
  });
});
