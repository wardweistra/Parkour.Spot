const {createEventApi, serializeEventForApi} = require("../lib/event-api");

const NOW = new Date("2026-12-01T12:00:00Z");
const ts = (iso) => ({toDate: () => new Date(iso)});

function mockDb({spots = {}, events = {}, eventSearchTerms = {}} = {}) {
  const stores = {spots, events, eventSearchTerms};
  const snap = (id, data) => ({
    id,
    exists: data !== undefined,
    data: () => data,
  });
  const queries = [];
  const query = (name, filters) => ({
    where: (field, op, value) => query(name, [...filters, {field, op, value}]),
    limit: () => query(name, filters),
    select: () => query(name, filters),
    get: async () => ({
      ...(queries.push({name, filters}) && {}),
      docs: Object.entries(stores[name])
          .filter(([, data]) => filters.every(({field, op, value}) => {
            const v = data[field];
            if (op === "array-contains") return (v || []).includes(value);
            if (op === ">=") return v >= value;
            if (op === "<") return v < value;
            if (op === "in") {
              if (value.length > 30) throw new Error("in takes at most 30");
              return value.includes(v);
            }
            throw new Error(`unexpected op ${op}`);
          }))
          .map(([id, data]) => snap(id, data)),
    }),
  });
  return {
    queries,
    getAll: async (...refs) => Promise.all(refs.map((ref) => ref.get())),
    collection: (name) => ({
      doc: (id) => ({get: async () => snap(id, stores[name][id])}),
      where: (field, op, value) => query(name, [{field, op, value}]),
    }),
  };
}

/** Search terms for an event's title words, as the index stores them. */
function termsFor(events) {
  const out = {};
  for (const [id, data] of Object.entries(events)) {
    for (const word of String(data.title || "").toLowerCase().split(/\s+/)) {
      if (word) out[`${id}_${word}`] = {term: word, eventId: id};
    }
  }
  return out;
}

function api(data, pins = []) {
  return createEventApi({
    db: mockDb({...data, eventSearchTerms: termsFor(data.events || {})}),
    bucket: null,
    now: () => NOW,
    listPinsInBounds: async () => pins,
  });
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
      suggestedEventId: "e9",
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
      supaTakeoverId: null,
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

describe("searchEventsForApi", () => {
  const data = {
    spots: {s1: {name: "Gym"}},
    events: {
      later: event({title: "Spring Jam", startAt: ts("2027-06-01T10:00:00Z")}),
      sooner: event({needsModeratorReview: true, eventSourceId: "src"}),
      ongoing: event({
        title: "Winter Jam",
        startAt: ts("2026-11-30T10:00:00Z"),
        endAt: ts("2026-12-02T10:00:00Z"),
      }),
      past: event({title: "Old Jam", startAt: ts("2026-01-01T10:00:00Z")}),
      hidden: event({title: "Hidden Jam", hidden: true}),
      duplicate: event({title: "Spring Jam", duplicateOf: "later"}),
      elsewhere: event({title: "Spring Jam Berlin", spotIds: ["s2"]}),
    },
  };
  const ids = (out) => out.events.map((e) => e.id);
  const pin = (eventId, startAt) => ({eventId, startAt});

  it("lists upcoming and in-progress events at a spot in order", async () => {
    const out = await api(data).searchEventsForApi({spotId: "s1"});
    expect(ids(out)).toEqual(["ongoing", "sooner", "later"]);
    expect(out).toMatchObject({totalCount: 3, shownCount: 3});
  });

  it("adds past events at a spot on request", async () => {
    const out = await api(data)
        .searchEventsForApi({spotId: "s1", includePast: "true"});
    expect(ids(out)).toEqual(["past", "ongoing", "sooner", "later"]);
  });

  it("finds events by every word, without hidden or duplicates", async () => {
    expect(ids(await api(data).searchEventsForApi({q: "spring jam"})))
        .toEqual(["elsewhere", "later"]);
    expect(ids(await api(data).searchEventsForApi({q: "jam"})))
        .toEqual(["ongoing", "elsewhere", "later"]);
  });

  it("combines parameters: all of them must match", async () => {
    expect(ids(await api(data).searchEventsForApi({q: "spring", spotId: "s1"})))
        .toEqual(["later"]);
    const area = {minLat: "0", maxLat: "1", minLng: "0", maxLng: "1"};
    const pins = [pin("elsewhere", "2027-06-01T10:00:00Z")];
    expect(ids(await api(data, pins)
        .searchEventsForApi({...area, q: "spring"}))).toEqual(["elsewhere"]);
  });

  it("searches an area through map pins and loads only the page", async () => {
    const pins = [
      pin("later", "2027-06-01T10:00:00Z"),
      pin("ongoing", "2026-11-30T10:00:00Z"),
      pin("later", "2027-06-01T10:00:00Z"),
      pin("sooner", "2027-04-11T16:00:00Z"),
    ];
    const out = await api(data, pins).searchEventsForApi({
      minLat: "-1", maxLat: "1", minLng: "-1", maxLng: "1", limit: "2",
    });
    expect(ids(out)).toEqual(["ongoing", "sooner"]);
    expect(out).toMatchObject({totalCount: 3, shownCount: 2});
  });

  it("caps the limit", async () => {
    const out = await api(data).searchEventsForApi({spotId: "s1", limit: "500"});
    expect(out.shownCount).toBe(3);
  });

  it.each([
    [{}, /at least one/],
    [{q: "a"}, /q must be/],
    [{q: ["ab", "cd"]}, /q must be/],
    [{spotId: " "}, /spotId/],
    [{minLat: "0", maxLat: "1"}, /given together/],
    [{minLat: "x", maxLat: "1", minLng: "0", maxLng: "1"}, /given together/],
    [{minLat: "2", maxLat: "1", minLng: "0", maxLng: "1"}, /Latitude/],
    [{q: "jam", includePast: "true"}, /requires spotId/],
    [{spotId: "s1", includePast: "1"}, /includePast/],
    [{spotId: "s1", limit: "0"}, /limit/],
  ])("rejects %j", async (input, message) => {
    await expect(api(data).searchEventsForApi(input))
        .rejects.toMatchObject({status: 400, message: expect.stringMatching(message)});
  });

  it("returns 404 for an unknown spot", async () => {
    await expect(api(data).searchEventsForApi({spotId: "nope"}))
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

describe("supaTakeoverId", () => {
  const link = (id) => ({
    id,
    url: `https://supatakeover.co.uk/takeovers/t${id}`,
    challengeCount: 10,
  });

  it("is the event's own takeover id, else its duplicate's", () => {
    expect(serializeEventForApi("e1", event({supaTakeover: link("16")}))
        .supaTakeoverId).toBe("16");
    expect(serializeEventForApi("e1", event({supaTakeover: link("16")}), {
      duplicateSupaTakeoverId: "30",
    }).supaTakeoverId).toBe("16");
    expect(serializeEventForApi("e1", event(), {
      duplicateSupaTakeoverId: "30",
    }).supaTakeoverId).toBe("30");
  });

  it("comes from a takeover merged into the event read by id", async () => {
    const target = api({events: {
      native: event({title: "READIJAM 2026"}),
      importB: event({duplicateOf: "native", supaTakeover: link("31")}),
      importA: event({duplicateOf: "native", supaTakeover: link("30")}),
      hiddenImport: event({
        duplicateOf: "native",
        supaTakeover: link("1"),
        hidden: true,
      }),
    }});
    expect((await target.getEventForApi("native")).supaTakeoverId).toBe("30");
    // A duplicate keeps only its own id and is not looked up further.
    expect((await target.getEventForApi("importB")).supaTakeoverId)
        .toBe("31");
  });

  it("is null without a takeover anywhere", async () => {
    const target = api({events: {
      native: event(),
      ics: event({duplicateOf: "native"}),
    }});
    expect((await target.getEventForApi("native")).supaTakeoverId).toBeNull();
  });

  it("covers a page of search results in batches of 30", async () => {
    const events = {};
    for (let i = 0; i < 40; i += 1) {
      const id = `n${String(i).padStart(2, "0")}`;
      events[id] = event({title: `Jam ${id}`});
    }
    events.supa = event({duplicateOf: "n35", supaTakeover: link("35")});
    const db = mockDb({spots: {s1: {name: "Gym"}}, events});
    const target = createEventApi({db, bucket: null, now: () => NOW});
    const out = await target.searchEventsForApi({spotId: "s1", limit: 100});
    const byId = new Map(out.events.map((e) => [e.id, e.supaTakeoverId]));
    expect(byId.get("n35")).toBe("35");
    expect(byId.get("n00")).toBeNull();
    expect(db.queries.filter(({filters}) =>
      filters.some(({op}) => op === "in"))).toHaveLength(2);
  });
});
