const {createEventApi, serializeEventForApi} = require("../lib/event-api");

const NOW = new Date("2026-12-01T12:00:00Z");
const ts = (iso) => ({toDate: () => new Date(iso)});

function mockDb({spots = {}, events = {}} = {}) {
  const stores = {spots, events};
  const snap = (id, data) => ({
    id,
    exists: data !== undefined,
    data: () => data,
  });
  return {
    collection: (name) => ({
      doc: (id) => ({get: async () => snap(id, stores[name][id])}),
      where: (field, op, value) => {
        expect(op).toBe("array-contains");
        return {
          get: async () => ({
            docs: Object.entries(stores[name])
                .filter(([, data]) => (data[field] || []).includes(value))
                .map(([id, data]) => snap(id, data)),
          }),
        };
      },
    }),
  };
}

function api(data) {
  return createEventApi({db: mockDb(data), bucket: null, now: () => NOW});
}

function event(overrides = {}) {
  return {
    title: "Qualifier",
    startAt: ts("2027-04-11T16:00:00Z"),
    spotIds: ["s1"],
    ...overrides,
  };
}

describe("serializeEventForApi", () => {
  it("returns only listed fields, with nulls for absent values", () => {
    const out = serializeEventForApi("e1", event({
      createdBy: "uid",
      needsModeratorReview: true,
      suggestedSpotId: "s9",
      duplicateReviewBaseline: {},
      spotListIds: ["list1"],
      eventSourceId: "src",
      eventSourceName: "ParkourScore",
      parkourScoreEventIds: ["ps1"],
    }));
    expect(out).toEqual({
      id: "e1",
      url: "https://parkour.spot/event/e1",
      title: "Qualifier",
      description: null,
      websiteUrl: null,
      startAt: "2027-04-11T16:00:00.000Z",
      endAt: null,
      isDateOnly: false,
      timeZone: null,
      location: null,
      spotIds: ["s1"],
      spotListIds: ["list1"],
      imageUrls: [],
      source: {id: "src", name: "ParkourScore"},
      parkourScoreEventIds: ["ps1"],
      duplicateOf: null,
      updatedAt: null,
    });
  });

  it("uses the resolved location and the address of a venue only", () => {
    const base = {latitude: 1, longitude: 2, city: "Sudbury"};
    expect(serializeEventForApi("e1", event({
      address: "Old street",
      resolvedLocation: {...base, source: "spot", spotId: "s1"},
    })).location).toEqual({
      latitude: 1, longitude: 2, address: null, city: "Sudbury",
      countryCode: null, spotId: "s1",
    });
    expect(serializeEventForApi("e1", event({
      address: "Main street",
      resolvedLocation: {...base, source: "venue"},
    })).location.address).toBe("Main street");
  });
});

describe("listEventsForSpot", () => {
  const data = {
    spots: {s1: {name: "Gym"}},
    events: {
      later: event({startAt: ts("2027-06-01T10:00:00Z")}),
      sooner: event({needsModeratorReview: true, eventSourceId: "src"}),
      ongoing: event({
        startAt: ts("2026-11-30T10:00:00Z"),
        endAt: ts("2026-12-02T10:00:00Z"),
      }),
      past: event({startAt: ts("2026-01-01T10:00:00Z")}),
      hidden: event({hidden: true}),
      duplicate: event({duplicateOf: "later"}),
      elsewhere: event({spotIds: ["s2"]}),
    },
  };

  it("returns in-progress and upcoming events in order", async () => {
    const out = await api(data).listEventsForSpot("s1");
    expect(out.events.map((e) => e.id)).toEqual(["ongoing", "sooner", "later"]);
    expect(out.totalCount).toBe(3);
  });

  it("adds past events on request", async () => {
    const out = await api(data).listEventsForSpot("s1", {includePast: "true"});
    expect(out.events.map((e) => e.id))
        .toEqual(["past", "ongoing", "sooner", "later"]);
  });

  it("rejects bad input and unknown spots", async () => {
    await expect(api(data).listEventsForSpot("s1", {includePast: "1"}))
        .rejects.toMatchObject({status: 400});
    await expect(api(data).listEventsForSpot("nope"))
        .rejects.toMatchObject({status: 404});
  });
});

describe("getEventForApi", () => {
  it("returns duplicates with duplicateOf", async () => {
    const out = await api({events: {e1: event({duplicateOf: "e2"})}})
        .getEventForApi("e1");
    expect(out.duplicateOf).toBe("e2");
  });

  it("returns 404 for hidden and unknown events", async () => {
    const target = api({events: {e1: event({hidden: true})}});
    await expect(target.getEventForApi("e1"))
        .rejects.toMatchObject({status: 404});
    await expect(target.getEventForApi("e2"))
        .rejects.toMatchObject({status: 404});
  });
});

describe("findEventByParkourScoreId", () => {
  const imported = (overrides) => event({
    eventSourceId: "src",
    parkourScoreEventIds: ["ps1"],
    ...overrides,
  });

  it("returns the native event that carries the id", async () => {
    const out = await api({events: {
      imp: imported({duplicateOf: "native"}),
      native: event({parkourScoreEventIds: ["ps0", "ps1"]}),
    }}).findEventByParkourScoreId("ps1");
    expect(out.id).toBe("native");
  });

  it("returns an import that is not linked yet", async () => {
    const out = await api({events: {imp: imported()}})
        .findEventByParkourScoreId("ps1");
    expect(out.id).toBe("imp");
  });

  it("returns 404 when the linked event does not carry the id", async () => {
    await expect(api({events: {
      imp: imported({duplicateOf: "native"}),
      native: event(),
    }}).findEventByParkourScoreId("ps1")).rejects.toMatchObject({status: 404});
  });

  it("skips hidden carriers and prefers native ones", async () => {
    const out = await api({events: {
      a: imported(),
      b: event({parkourScoreEventIds: ["ps1"], hidden: true}),
      c: event({parkourScoreEventIds: ["ps1"]}),
    }}).findEventByParkourScoreId("ps1");
    expect(out.id).toBe("c");
  });

  it("rejects a missing, repeated or overlong id", async () => {
    for (const bad of [undefined, " ", ["ps1", "ps2"], "x".repeat(129)]) {
      await expect(api({events: {}}).findEventByParkourScoreId(bad))
          .rejects.toMatchObject({status: 400});
    }
  });
});
