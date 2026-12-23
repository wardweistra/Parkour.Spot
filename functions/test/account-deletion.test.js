const {
  MAX_AUTH_AGE_SECONDS,
  assertRecentSignIn,
  deleteUserAccount,
} = require("../lib/account-deletion");

class HttpsError extends Error {
  /**
   * @param {string} code
   * @param {string} message
   */
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}

const ARRAY_REMOVE = Symbol("arrayRemove");
const FieldValue = {
  serverTimestamp: () => "SERVER_TIMESTAMP",
  arrayRemove: (value) => ({[ARRAY_REMOVE]: value}),
};

/**
 * In-memory Firestore keyed by full document path ("users/u1",
 * "emailCampaigns/c1/recipients/u1"). Supports what account-deletion uses.
 * @param {Object<string, Object>} seed path → data
 * @return {Object}
 */
function createFakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed).map(([p, d]) => [p, {...d}]));

  // Dotted field paths ("metadata.contributor.userId"), as in Firestore.
  const getField = (data, field) => field.split(".")
      .reduce((o, k) => (o == null ? undefined : o[k]), data);

  const applyUpdate = (path, fields) => {
    if (!docs.has(path)) throw new Error(`update of missing doc ${path}`);
    const next = structuredClone(docs.get(path));
    for (const [field, v] of Object.entries(fields)) {
      const keys = field.split(".");
      const last = keys.pop();
      const parent = keys.reduce((o, k) => (o[k] ??= {}), next);
      if (v && typeof v === "object" && ARRAY_REMOVE in v) {
        parent[last] = (parent[last] || []).filter((x) => x !== v[ARRAY_REMOVE]);
      } else {
        parent[last] = v;
      }
    }
    docs.set(path, next);
  };

  const docRef = (path) => ({
    path,
    id: path.split("/").pop(),
    get: async () => ({exists: docs.has(path), data: () => docs.get(path)}),
    set: async (data) => {
      docs.set(path, {...data});
    },
    delete: async () => {
      docs.delete(path);
    },
    collection: (name) => collectionRef(`${path}/${name}`),
  });

  const childrenOf = (collPath) => [...docs.keys()]
      .filter((p) => p.startsWith(`${collPath}/`) &&
        p.split("/").length === collPath.split("/").length + 1)
      .sort();

  const query = (collPath, filters = [], limit = null, after = null) => ({
    where: (f, op, v) => query(collPath, [...filters, [f, op, v]], limit, after),
    limit: (n) => query(collPath, filters, n, after),
    startAfter: (doc) => query(collPath, filters, limit, doc.ref.path),
    async get() {
      let paths = childrenOf(collPath).filter((p) => filters.every(([f, op, v]) => {
        const actual = getField(docs.get(p), f);
        if (op === "==") return actual === v;
        if (op === "array-contains") return Array.isArray(actual) && actual.includes(v);
        throw new Error(`unsupported op ${op}`);
      }));
      if (after) paths = paths.filter((p) => p > after);
      if (limit) paths = paths.slice(0, limit);
      const out = paths.map((p) => ({id: p.split("/").pop(), ref: docRef(p), data: () => docs.get(p)}));
      return {empty: out.length === 0, docs: out};
    },
  });

  const collectionRef = (collPath) => ({
    ...query(collPath),
    doc: (id) => docRef(`${collPath}/${id}`),
  });

  return {
    collection: (name) => collectionRef(name),
    batch: () => {
      const ops = [];
      return {
        update: (ref, fields) => ops.push(() => applyUpdate(ref.path, fields)),
        delete: (ref) => ops.push(() => docs.delete(ref.path)),
        commit: async () => ops.forEach((op) => op()),
      };
    },
    recursiveDelete: async (ref) => {
      for (const p of [...docs.keys()]) {
        if (p === ref.path || p.startsWith(`${ref.path}/`)) docs.delete(p);
      }
    },
    _get: (path) => docs.get(path),
    _has: (path) => docs.has(path),
  };
}

const fakeDeps = (db) => {
  const calls = {deletedUsers: [], deletedPrefixes: []};
  return {
    calls,
    deps: {
      db,
      FieldValue,
      HttpsError,
      auth: {deleteUser: async (uid) => calls.deletedUsers.push(uid)},
      bucket: {deleteFiles: async ({prefix}) => calls.deletedPrefixes.push(prefix)},
    },
  };
};

const seed = () => ({
  "users/u1": {displayName: "Ann", email: "ann@example.com"},
  "users/u1/pushSubscriptions/p1": {fid: "f"},
  "users/u1/eventInterests/e1": {status: "going"},
  "publicProfiles/u1": {displayName: "Ann"},
  "users/u2": {displayName: "Bob"},
  "spots/s1": {createdBy: "u1", createdByName: "Ann", contributors: [
    {userId: "u1", userName: "Ann"}, {userId: "u2", userName: "Bob"},
  ]},
  "spots/s2": {createdBy: "u2", createdByName: "Bob", contributors: [{userId: "u1", userName: "Ann"}]},
  "spots/s3": {createdBy: "u2", createdByName: "Bob"},
  "events/ev1": {createdBy: "u1", name: "Jam"},
  "events/ev2": {createdBy: "u2", name: "Meetup", contributors: [{userId: "u1", userName: "Ann"}]},
  "ratings/r1": {userId: "u1", spotId: "s2", rating: 4, displayName: "Ann", photoURL: "x"},
  "ratings/r2": {userId: "u2", spotId: "s1", rating: 5, displayName: "Bob"},
  "auditLog/a1": {userId: "u1", userName: "Ann", action: "edit"},
  "auditLog/a2": {userId: "u2", userName: "Bob", action: "photoAdded", metadata: {
    photoUrls: ["p"], contributor: {userId: "u1", userName: "Ann"},
  }},
  "auditLog/a3": {userId: "u2", userName: "Bob", action: "ratingDelete", metadata: {
    rater: {userId: "u1", userName: "Ann"}, score: 2, ratingSpotIds: ["s1"],
  }},
  "auditLog/a4": {userId: "u2", userName: "Bob", action: "checkInDelete", metadata: {
    checkInId: "ci1", owner: {userId: "u1", userName: "Ann"}, comment: "hi",
  }},
  "spotReports/sr1": {reporterUserId: "u1", reporterName: "Ann", reporterEmail: "ann@example.com"},
  "eventReports/er1": {reporterUserId: "u2", reporterName: "Bob", reviewedBy: "u1", reviewedByName: "Ann"},
  "communityActivity/c1": {actorUserId: "u1", actorDisplayName: "Ann", actorPhotoURL: "x"},
  "spotCheckIns/ci1": {userId: "u1", spotId: "s1"},
  "spotCheckIns/ci2": {userId: "u2", spotId: "s1"},
  "spotTrainingPlans/tp1": {userId: "u1", spotId: "s1"},
  "spotLists/l1": {createdBy: "u1", visibility: "private"},
  "spotLists/l2": {createdBy: "u1", visibility: "public"},
  "spotLists/l3": {createdBy: "u2", visibility: "public", editorIds: ["u1", "u3"], viewerIds: []},
  "spotListInvites/i1": {inviteeUid: "u1", inviterUid: "u2"},
  "spotListInvites/i2": {inviteeUid: "u3", inviterUid: "u1"},
  "calendarFeeds/u1": {tokenHash: "h1"},
  "calendarFeedByToken/h1": {userId: "u1"},
  "emailCampaigns/2026": {status: "done"},
  "emailCampaigns/2026/recipients/u1": {status: "sent"},
  "emailCampaigns/2026/recipients/u2": {status: "sent"},
  "userStats/u1": {allTime: {spotsAdded: 1}},
  "apiClients/k1": {name: "Agent", linkedUserId: "u1"},
  "apiClients/k2": {name: "Old agent", draftsUserId: "u1"},
});

describe("assertRecentSignIn", () => {
  const now = 1_800_000_000;

  it("accepts a sign-in within the last five minutes", () => {
    const auth = {uid: "u1", token: {auth_time: now - MAX_AUTH_AGE_SECONDS}};
    expect(assertRecentSignIn({auth, nowSeconds: now, HttpsError})).toBe("u1");
  });

  it("asks for a fresh sign-in when the last one is older", () => {
    const auth = {uid: "u1", token: {auth_time: now - MAX_AUTH_AGE_SECONDS - 1}};
    expect(() => assertRecentSignIn({auth, nowSeconds: now, HttpsError}))
        .toThrow(expect.objectContaining({code: "failed-precondition", message: "requires-recent-login"}));
  });

  it("rejects calls without a user", () => {
    expect(() => assertRecentSignIn({auth: undefined, nowSeconds: now, HttpsError}))
        .toThrow(expect.objectContaining({code: "unauthenticated"}));
  });
});

describe("deleteUserAccount", () => {
  it("deletes personal data", async () => {
    const db = createFakeDb(seed());
    const {deps, calls} = fakeDeps(db);
    await deleteUserAccount(deps, "u1");

    for (const path of [
      "users/u1", "users/u1/pushSubscriptions/p1", "users/u1/eventInterests/e1",
      "publicProfiles/u1", "spotCheckIns/ci1", "spotTrainingPlans/tp1",
      "spotLists/l1", "spotListInvites/i1", "spotListInvites/i2",
      "calendarFeeds/u1", "calendarFeedByToken/h1",
      "emailCampaigns/2026/recipients/u1", "userStats/u1",
    ]) {
      expect([path, db._has(path)]).toEqual([path, false]);
    }
    expect(db._get("apiClients/k1").linkedUserId).toBeNull();
    expect(db._get("apiClients/k2").draftsUserId).toBeNull();
    expect(calls.deletedUsers).toEqual(["u1"]);
    expect(calls.deletedPrefixes).toEqual(["users/u1/", "userDrafts/u1/"]);
    expect(db._get("deletedAccounts/u1")).toEqual({deletedAt: "SERVER_TIMESTAMP"});
  });

  it("keeps community content without the name or photo", async () => {
    const db = createFakeDb(seed());
    await deleteUserAccount(fakeDeps(db).deps, "u1");

    expect(db._get("spots/s1")).toEqual({createdBy: "u1", createdByName: null, contributors: [
      {userId: "u1", userName: null}, {userId: "u2", userName: "Bob"},
    ]});
    expect(db._get("spots/s2").createdByName).toBe("Bob");
    expect(db._get("spots/s2").contributors).toEqual([{userId: "u1", userName: null}]);
    expect(db._get("events/ev1")).toEqual({createdBy: "u1", name: "Jam"});
    expect(db._get("events/ev2").contributors).toEqual([{userId: "u1", userName: null}]);
    expect(db._get("ratings/r1")).toMatchObject({userId: "u1", rating: 4, displayName: null, photoURL: null});
    expect(db._get("auditLog/a1")).toEqual({userId: "u1", userName: null, action: "edit"});
    expect(db._get("auditLog/a2")).toEqual({userId: "u2", userName: "Bob", action: "photoAdded", metadata: {
      photoUrls: ["p"], contributor: {userId: "u1", userName: null},
    }});
    expect(db._get("auditLog/a3")).toEqual({userId: "u2", userName: "Bob", action: "ratingDelete", metadata: {
      rater: {userId: "u1", userName: null}, score: 2, ratingSpotIds: ["s1"],
    }});
    expect(db._get("auditLog/a4")).toEqual({userId: "u2", userName: "Bob", action: "checkInDelete", metadata: {
      checkInId: "ci1", owner: {userId: "u1", userName: null}, comment: null,
    }});
    expect(db._get("spotReports/sr1")).toEqual({reporterUserId: "u1", reporterName: null, reporterEmail: null});
    expect(db._get("eventReports/er1")).toMatchObject({reporterName: "Bob", reviewedByName: null});
    expect(db._get("communityActivity/c1")).toEqual({
      actorUserId: "u1", actorDisplayName: null, actorPhotoURL: null,
    });
    expect(db._has("spotLists/l2")).toBe(true);
  });

  it("leaves other people's data alone", async () => {
    const db = createFakeDb(seed());
    await deleteUserAccount(fakeDeps(db).deps, "u1");

    expect(db._get("users/u2")).toEqual({displayName: "Bob"});
    expect(db._get("ratings/r2").displayName).toBe("Bob");
    expect(db._has("spotCheckIns/ci2")).toBe(true);
    expect(db._has("emailCampaigns/2026/recipients/u2")).toBe(true);
    expect(db._get("spotLists/l3")).toMatchObject({editorIds: ["u3"]});
  });

  it("can be run again after a partial run", async () => {
    const db = createFakeDb(seed());
    const {deps, calls} = fakeDeps(db);
    deps.auth.deleteUser = async () => {
      const error = new Error("gone");
      error.code = "auth/user-not-found";
      throw error;
    };
    await deleteUserAccount(deps, "u1");
    await expect(deleteUserAccount(deps, "u1")).resolves.toBeDefined();
    expect(calls.deletedPrefixes).toEqual([
      "users/u1/", "userDrafts/u1/", "users/u1/", "userDrafts/u1/",
    ]);
  });

  it("refuses to delete an admin account", async () => {
    const db = createFakeDb({...seed(), "users/u1": {isAdmin: true}});
    const {deps, calls} = fakeDeps(db);
    await expect(deleteUserAccount(deps, "u1"))
        .rejects.toMatchObject({code: "failed-precondition", message: "admin-account"});
    expect(db._has("users/u1")).toBe(true);
    expect(calls.deletedUsers).toEqual([]);
  });
});
