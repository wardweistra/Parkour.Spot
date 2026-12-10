const {
  normalizeResolutionInput,
  normalizeResultFields,
  eventLooksAnnounced,
  planClusterResolution,
  buildBaseFields,
  resolveEventDuplicateCluster,
} = require("../lib/event-duplicate-cluster");

class TestError extends Error {
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}
const fail = (code, message) => new TestError(code, message);

const DELETE = {_delete: true};
const SERVER_TS = {_ts: true};
const FieldValue = {
  delete: () => DELETE,
  serverTimestamp: () => SERVER_TS,
};
const Timestamp = {fromDate: (date) => ({_date: date.toISOString()})};

function result(overrides = {}) {
  return {
    title: "Amsterdam Jam",
    description: "Bring water",
    websiteUrl: "https://example.com",
    imageUrls: ["a.jpg"],
    startAt: "2027-05-01T10:00:00.000Z",
    endAt: "2027-05-01T16:00:00.000Z",
    isDateOnly: false,
    timeZone: "Europe/Amsterdam",
    latitude: 52.37,
    longitude: 4.89,
    address: "Museumplein",
    city: "Amsterdam",
    countryCode: "nl",
    spotIds: [],
    spotListIds: [],
    ...overrides,
  };
}

function input(overrides = {}) {
  return normalizeResolutionInput({
    seedEventId: "imp-1",
    eventIds: ["imp-1", "imp-2"],
    baseEventId: null,
    result: result(),
    ...overrides,
  }, fail);
}

describe("normalizeResolutionInput", () => {
  it("requires the seed in the cluster", () => {
    expect(() => normalizeResolutionInput({
      seedEventId: "imp-1",
      eventIds: ["imp-2"],
      result: result(),
    }, fail)).toThrow("must include the seed");
  });

  it("requires the base in the cluster", () => {
    expect(() => input({baseEventId: "other"})).toThrow("base event");
  });

  it("rejects an end before the start", () => {
    expect(() => input({
      result: result({endAt: "2027-04-01T10:00:00.000Z"}),
    })).toThrow("end is before the start");
  });

  it("rejects a non-http website", () => {
    expect(() => input({result: result({websiteUrl: "ftp://x"})}))
        .toThrow("Website");
  });
});

describe("normalizeResultFields", () => {
  it("drops the pin when spots are linked", () => {
    const r = normalizeResultFields(result({spotIds: ["s1"]}), fail);
    expect(r.latitude).toBeNull();
    expect(r.address).toBe("");
    expect(r.spotIds).toEqual(["s1"]);
  });

  it("drops spots when a list is linked", () => {
    const r = normalizeResultFields(
        result({spotIds: ["s1"], spotListIds: ["l1"]}),
        fail,
    );
    expect(r.spotIds).toEqual([]);
    expect(r.spotListIds).toEqual(["l1"]);
  });

  it("fills an address for a bare pin", () => {
    const r = normalizeResultFields(result({address: ""}), fail);
    expect(r.address).toBe("52.37000, 4.89000");
  });

  it("uppercases the country code", () => {
    expect(normalizeResultFields(result(), fail).countryCode).toBe("NL");
  });
});

describe("eventLooksAnnounced", () => {
  it("trusts announcedAt", () => {
    expect(eventLooksAnnounced({eventSourceId: "x", needsModeratorReview: true, announcedAt: 1}))
        .toBe(true);
  });

  it("treats a hand-made native as announced", () => {
    expect(eventLooksAnnounced({title: "Jam"})).toBe(true);
  });

  it("treats a Create Native copy as not announced", () => {
    expect(eventLooksAnnounced({createdFromCreateNative: true})).toBe(false);
  });

  it("treats a reviewed import as announced", () => {
    expect(eventLooksAnnounced({eventSourceId: "x", needsModeratorReview: false}))
        .toBe(true);
  });

  it("treats an import waiting for review as not announced", () => {
    expect(eventLooksAnnounced({eventSourceId: "x", needsModeratorReview: true}))
        .toBe(false);
  });
});

function imp(overrides = {}) {
  return {eventSourceId: "src", needsModeratorReview: true, title: "Jam", ...overrides};
}

describe("planClusterResolution", () => {
  it("creates a native and announces when nothing was announced", () => {
    const plan = planClusterResolution({
      input: input(),
      events: new Map([["imp-1", imp()], ["imp-2", imp()]]),
      dependents: new Map(),
      fail,
    });
    expect(plan.baseEventId).toBeNull();
    expect(plan.duplicateIds).toEqual(["imp-1", "imp-2"]);
    expect(plan.alreadyAnnounced).toBe(false);
  });

  it("does not announce again when the native was announced", () => {
    const plan = planClusterResolution({
      input: input({eventIds: ["imp-1", "nat-1"], baseEventId: "nat-1"}),
      events: new Map([["imp-1", imp()], ["nat-1", {title: "Jam"}]]),
      dependents: new Map([["nat-1", []]]),
      fail,
    });
    expect(plan.duplicateIds).toEqual(["imp-1"]);
    expect(plan.alreadyAnnounced).toBe(true);
  });

  it("counts a reviewed duplicate of the base as announced", () => {
    const plan = planClusterResolution({
      input: input({eventIds: ["imp-1", "nat-1"], baseEventId: "nat-1"}),
      events: new Map([
        ["imp-1", imp()],
        ["nat-1", {title: "Jam", createdFromCreateNative: true}],
      ]),
      dependents: new Map([[
        "nat-1",
        [{id: "imp-0", data: imp({needsModeratorReview: false, duplicateOf: "nat-1"})}],
      ]]),
      fail,
    });
    expect(plan.alreadyAnnounced).toBe(true);
  });

  it("re-points duplicates of a native that is merged away", () => {
    const plan = planClusterResolution({
      input: input({eventIds: ["imp-1", "nat-1", "nat-2"], baseEventId: "nat-1"}),
      events: new Map([
        ["imp-1", imp()],
        ["nat-1", {title: "A"}],
        ["nat-2", {title: "B"}],
      ]),
      dependents: new Map([
        ["nat-1", []],
        ["nat-2", [{id: "imp-9", data: imp({duplicateOf: "nat-2"})}]],
      ]),
      fail,
    });
    expect(plan.duplicateIds).toEqual(["imp-1", "nat-2"]);
    expect(plan.repointIds).toEqual(["imp-9"]);
  });

  it("rejects an event duplicated elsewhere since the page loaded", () => {
    expect(() => planClusterResolution({
      input: input(),
      events: new Map([["imp-1", imp()], ["imp-2", imp({duplicateOf: "nat-x"})]]),
      dependents: new Map(),
      fail,
    })).toThrow("since you opened this page");
  });

  it("rejects an import as the base", () => {
    expect(() => planClusterResolution({
      input: input({baseEventId: "imp-2"}),
      events: new Map([["imp-1", imp()], ["imp-2", imp()]]),
      dependents: new Map(),
      fail,
    })).toThrow("Only a native event");
  });

  it("merges ParkourScore ids from every event", () => {
    const plan = planClusterResolution({
      input: input(),
      events: new Map([
        ["imp-1", imp({parkourScoreEventIds: ["p1"]})],
        ["imp-2", imp({parkourScoreEventIds: ["p1", "p2"]})],
      ]),
      dependents: new Map(),
      fail,
    });
    expect(plan.parkourScoreEventIds).toEqual(["p1", "p2"]);
  });
});

describe("buildBaseFields", () => {
  const basePlan = {
    baseEventId: "nat-1",
    result: normalizeResultFields(result({spotIds: ["s1"], description: ""}), fail),
    parkourScoreEventIds: [],
    alreadyAnnounced: true,
    baseHadAnnouncedAt: false,
  };

  it("deletes cleared fields on update", () => {
    const fields = buildBaseFields(basePlan, {FieldValue, Timestamp});
    expect(fields.description).toBe(DELETE);
    expect(fields.latitude).toBe(DELETE);
    expect(fields.spotIds).toEqual(["s1"]);
    expect(fields.needsModeratorReview).toBe(false);
  });

  it("carries the announcement forward", () => {
    const fields = buildBaseFields(basePlan, {FieldValue, Timestamp});
    expect(fields.announcedAt).toBe(SERVER_TS);
  });

  it("omits empty fields on create", () => {
    const fields = buildBaseFields(
        {...basePlan, baseEventId: null, alreadyAnnounced: false},
        {FieldValue, Timestamp},
    );
    expect("description" in fields).toBe(false);
    expect("announcedAt" in fields).toBe(false);
  });
});

describe("resolveEventDuplicateCluster", () => {
  function mockDb(docs) {
    const writes = [];
    let autoId = 0;
    const ref = (id) => ({id});
    const eventsCol = {
      doc: (id) => ref(id || `new-${++autoId}`),
      where: (field, op, value) => ({where: {field, op, value}}),
    };
    const db = {
      collection: () => eventsCol,
      runTransaction: async (fn) => fn({
        getAll: async (...refs) => refs.map((r) => ({
          id: r.id,
          exists: docs.has(r.id),
          data: () => docs.get(r.id),
        })),
        get: async (query) => ({
          docs: [...docs.entries()]
              .filter(([, d]) => d.duplicateOf === query.where.value)
              .map(([id, d]) => ({id, data: () => d})),
        }),
        set: (r, data) => writes.push({op: "set", id: r.id, data}),
        update: (r, data) => writes.push({op: "update", id: r.id, data}),
      }),
    };
    return {db, writes};
  }

  it("creates the native and marks imports as its duplicates", async () => {
    const {db, writes} = mockDb(new Map([["imp-1", imp()], ["imp-2", imp()]]));
    const outcome = await resolveEventDuplicateCluster({
      db,
      FieldValue,
      Timestamp,
      fail,
      actorUid: "mod-1",
      data: {seedEventId: "imp-1", eventIds: ["imp-1", "imp-2"], result: result()},
    });
    expect(outcome.created).toBe(true);
    expect(outcome.shouldAnnounce).toBe(true);
    const created = writes.find((w) => w.op === "set");
    expect(created.data.createdBy).toBe("mod-1");
    expect(created.data.createdFromCreateNative).toBe(true);
    const dups = writes.filter((w) => w.op === "update");
    expect(dups.map((w) => w.id)).toEqual(["imp-1", "imp-2"]);
    expect(dups[0].data.duplicateOf).toBe(created.id);
    expect(dups[0].data.needsModeratorReview).toBe(false);
    expect(dups[0].data.duplicateReviewBaseline.title).toBe("Jam");
  });

  it("creates a native from a single edited import", async () => {
    const {db, writes} = mockDb(new Map([["imp-1", imp()]]));
    const outcome = await resolveEventDuplicateCluster({
      db,
      FieldValue,
      Timestamp,
      fail,
      actorUid: "mod-1",
      data: {seedEventId: "imp-1", eventIds: ["imp-1"], result: result({spotIds: ["s1"]})},
    });
    expect(outcome.created).toBe(true);
    expect(outcome.duplicateEventIds).toEqual(["imp-1"]);
    expect(writes.find((w) => w.op === "set").data.spotIds).toEqual(["s1"]);
  });
});
