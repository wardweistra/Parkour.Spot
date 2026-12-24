const {
  grantsOfApiClient,
  linkedUserIdOf,
  linkedUserSummary,
  parseGrantsInput,
  parseLinkedUserId,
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
    const kind = "event";
    expect(matchApiRoute("/api/v1/event-drafts"))
        .toEqual({name: "listDrafts", grant, id: null, kind});
    expect(matchApiRoute("/api/v1/event-drafts", "POST"))
        .toEqual({name: "createDraft", grant, id: null, kind});
    expect(matchApiRoute("/api/v1/event-drafts/d1", "PATCH"))
        .toEqual({name: "updateDraft", grant, id: "d1", kind});
    expect(matchApiRoute("/api/v1/event-drafts/d1/photos", "POST"))
        .toEqual({name: "addDraftPhoto", grant, id: "d1", kind});
    expect(matchApiRoute("/api/v1/draft-photo-uploads/t1", "POST"))
        .toEqual({name: "receiveDraftPhotoUpload", grant: null, id: "t1"});
    expect(matchApiRoute("/api/v1/spot-drafts/d1")).toEqual(
        {name: "getDraft", grant: "spot-drafts", id: "d1", kind: "spot"});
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

describe("the user linked to a key", () => {
  const users = {
    u1: {displayName: "Ana", username: "ana", email: "ana@example.com"},
    u2: {username: "bo"},
  };
  const db = {
    collection: () => ({
      doc: (id) => ({
        get: async () => ({exists: id in users, data: () => users[id]}),
      }),
    }),
  };

  it("falls back to the link's old name until it is changed", () => {
    expect(linkedUserIdOf({linkedUserId: "u1"})).toBe("u1");
    expect(linkedUserIdOf({draftsUserId: "u1"})).toBe("u1");
    expect(linkedUserIdOf({linkedUserId: null, draftsUserId: "u1"})).toBeNull();
    expect(linkedUserIdOf({})).toBeNull();
  });
  it("accepts an existing user, or null to unlink", async () => {
    expect(await parseLinkedUserId(db, "u1")).toBe("u1");
    expect(await parseLinkedUserId(db, null)).toBeNull();
  });
  it("rejects unknown and malformed ids", async () => {
    await expect(parseLinkedUserId(db, "gone")).rejects.toThrow("No user");
    for (const value of ["", " ", "a/b", 1, {}]) {
      await expect(parseLinkedUserId(db, value)).rejects.toThrow("user id");
    }
  });
  it("describes the user for the admin screen", async () => {
    expect(await linkedUserSummary(db, "u1")).toEqual({
      linkedUserId: "u1",
      linkedUserName: "Ana",
      linkedUserEmail: "ana@example.com",
    });
    expect((await linkedUserSummary(db, "u2")).linkedUserName).toBe("bo");
    expect((await linkedUserSummary(db, "gone")).linkedUserId).toBe("gone");
    expect((await linkedUserSummary(db, null)).linkedUserId).toBeNull();
  });
});
