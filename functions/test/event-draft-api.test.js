const {
  MAX_OPEN_DRAFTS,
  createEventDraftApi,
  parseDraftFields,
} = require("../lib/event-draft-api");

const DELETE = Symbol("delete");
const NOW = new Date("2026-12-21T12:00:00Z");
const FieldValue = {
  serverTimestamp: () => ({toDate: () => NOW}),
  delete: () => DELETE,
};
const CLIENT = {clientId: "c1", name: "Agent", linkedUserId: "u1"};

/** In-memory Firestore with the calls the draft API makes. */
function fakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed));
  let nextId = 0;
  const snapOf = (path) => ({
    id: path.split("/").pop(),
    ref: docRef(path),
    exists: docs.has(path),
    data: () => docs.get(path),
  });
  const docRef = (path) => ({
    id: path.split("/").pop(),
    path,
    get: async () => snapOf(path),
    collection: (name) => collection(`${path}/${name}`),
  });
  const collection = (path) => ({
    doc: (id) => docRef(`${path}/${id || `new${++nextId}`}`),
    where: (field, op, value) => ({
      limit: (max) => ({
        get: async () => {
          const found = [...docs.keys()]
              .filter((key) => key.startsWith(`${path}/`) &&
                !key.slice(path.length + 1).includes("/") &&
                docs.get(key)[field] === value)
              .slice(0, max)
              .map(snapOf);
          return {docs: found, size: found.length};
        },
      }),
    }),
  });
  const set = (ref, data) => docs.set(ref.path, {...data});
  const update = (ref, data) => {
    const next = {...docs.get(ref.path)};
    for (const [key, value] of Object.entries(data)) {
      if (value === DELETE) delete next[key];
      else next[key] = value;
    }
    docs.set(ref.path, next);
  };
  return {
    docs,
    collection,
    getAll: async (...refs) => refs.map((ref) => snapOf(ref.path)),
    runTransaction: (fn) => fn({get: (ref) => ref.get(), set, update}),
  };
}

function setup(seed = {}) {
  const db = fakeDb({
    "users/u1": {displayName: "Ann"},
    "spots/s1": {name: "Wall"},
    "spots/hidden": {name: "Gone", hidden: true},
    "spotLists/private": {visibility: "private"},
    ...seed,
  });
  return {db, api: createEventDraftApi({db, FieldValue})};
}

describe("parseDraftFields", () => {
  it("stores an all-day event as whole days in its time zone", () => {
    expect(parseDraftFields({schedule: {
      startAt: "2027-05-29",
      endAt: "2027-05-30",
      isDateOnly: true,
      timeZone: "Europe/Amsterdam",
    }})).toEqual({
      startAt: new Date("2027-05-28T22:00:00.000Z"),
      endAt: new Date("2027-05-30T21:59:59.999Z"),
      isDateOnly: true,
      timeZone: "Europe/Amsterdam",
    });
  });

  it("clears the other kinds of location when one is set", () => {
    expect(parseDraftFields({spotIds: ["s1", "s1"]})).toEqual({
      latitude: null,
      longitude: null,
      address: null,
      city: null,
      countryCode: null,
      addressQuery: null,
      spotIds: ["s1"],
      spotListIds: [],
    });
    expect(parseDraftFields({location: {latitude: 0, longitude: 0}}))
        .toMatchObject({latitude: 0, longitude: 0, spotIds: []});
  });

  it("leaves everything else alone when one kind is emptied", () => {
    expect(parseDraftFields({spotIds: []})).toEqual({spotIds: []});
  });

  it.each([
    ["no object", null],
    ["an unknown field", {publish: true}],
    ["an ownership field", {createdByApiClientId: "c2"}],
    ["a long title", {title: "x".repeat(201)}],
    ["a script URL", {websiteUrl: "javascript:alert(1)"}],
    ["a time without offset", {schedule: {startAt: "2027-05-30T14:00:00"}}],
    ["an impossible date", {schedule: {
      startAt: "2027-02-30", isDateOnly: true, timeZone: "Europe/Paris",
    }}],
    ["an all-day event without zone", {schedule: {
      startAt: "2027-05-30", isDateOnly: true,
    }}],
    ["an end before the start", {schedule: {
      startAt: "2027-05-30T14:00:00Z", endAt: "2027-05-30T13:00:00Z",
    }}],
    ["two kinds of location", {
      spotIds: ["s1"], location: {latitude: 1, longitude: 1},
    }],
    ["a latitude out of range", {location: {latitude: 91, longitude: 1}}],
    ["an id with a slash", {spotIds: ["s1/ratings"]}],
  ])("rejects %s", (_, input) => {
    expect(() => parseDraftFields(input))
        .toThrow(expect.objectContaining({status: 400}));
  });
});

describe("createEventDraft", () => {
  it("saves an incomplete draft for the linked user", async () => {
    const {db, api} = setup();
    const {draft, created} =
      await api.createEventDraft(CLIENT, {title: " Jam "}, "k1");
    expect(created).toBe(true);
    expect(draft).toMatchObject({
      title: "Jam",
      missing: ["schedule", "location"],
      url: `https://parkour.spot/events/add?draft=${draft.id}`,
    });
    expect(db.docs.get(`users/u1/drafts/${draft.id}`)).toMatchObject({
      kind: "event",
      title: "Jam",
      createdByApiClientId: "c1",
    });
    expect([...db.docs.keys()].some((key) => key.startsWith("events/")))
        .toBe(false);
  });

  it("returns the first draft for a repeated key", async () => {
    const {api} = setup();
    const first = await api.createEventDraft(CLIENT, {title: "Jam"}, "k1");
    const again = await api.createEventDraft(CLIENT, {title: "Jam 2"}, "k1");
    expect(again.created).toBe(false);
    expect(again.draft).toEqual(first.draft);
    expect((await api.listEventDrafts(CLIENT)).totalCount).toBe(1);
  });

  it("does not bring back a submitted draft on a late retry", async () => {
    const {db, api} = setup();
    const {draft} = await api.createEventDraft(CLIENT, {title: "Jam"}, "k1");
    db.docs.delete(`users/u1/drafts/${draft.id}`);
    await expect(api.createEventDraft(CLIENT, {title: "Jam"}, "k1"))
        .rejects.toMatchObject({status: 409});
  });

  it("needs a key, a linked user and existing public links", async () => {
    const {api} = setup();
    await expect(api.createEventDraft(CLIENT, {}, undefined))
        .rejects.toMatchObject({status: 400});
    await expect(
        api.createEventDraft({...CLIENT, linkedUserId: null}, {}, "k"),
    ).rejects.toMatchObject({status: 403});
    await expect(
        api.createEventDraft({...CLIENT, linkedUserId: "gone"}, {}, "k"),
    ).rejects.toMatchObject({status: 403});
    for (const input of [
      {spotIds: ["nope"]}, {spotIds: ["hidden"]}, {spotListIds: ["private"]},
    ]) {
      await expect(api.createEventDraft(CLIENT, input, "k"))
          .rejects.toMatchObject({status: 400});
    }
  });

  it("caps open drafts per key", async () => {
    const {api} = setup();
    for (let i = 0; i < MAX_OPEN_DRAFTS; i++) {
      await api.createEventDraft(CLIENT, {}, `k${i}`);
    }
    await expect(api.createEventDraft(CLIENT, {}, "one more"))
        .rejects.toMatchObject({status: 429});
  });
});

describe("reading and updating", () => {
  it("changes only given fields and clears nulls", async () => {
    const {db, api} = setup();
    const {draft} = await api.createEventDraft(
        CLIENT, {title: "Jam", description: "Bring water"}, "k1");
    db.docs.get(`users/u1/drafts/${draft.id}`).photoPaths = ["p"];
    const updated = await api.updateEventDraft(
        CLIENT, draft.id, {description: null, spotIds: ["s1"]});
    expect(updated).toMatchObject({
      title: "Jam",
      description: null,
      spotIds: ["s1"],
      photoCount: 1,
      missing: ["schedule"],
    });
    await expect(api.updateEventDraft(CLIENT, draft.id, {}))
        .rejects.toMatchObject({status: 400});
  });

  it("hides drafts of the user and of other keys", async () => {
    const {api} = setup({
      "users/u1/drafts/own": {kind: "event", title: "Mine"},
      "users/u1/drafts/other": {kind: "event", createdByApiClientId: "c2"},
      "users/u1/drafts/spot": {kind: "spot", createdByApiClientId: "c1"},
    });
    for (const id of ["own", "other", "spot", "nope"]) {
      await expect(api.getEventDraft(CLIENT, id))
          .rejects.toMatchObject({status: 404});
      await expect(api.updateEventDraft(CLIENT, id, {title: "x"}))
          .rejects.toMatchObject({status: 404});
    }
    expect(await api.listEventDrafts(CLIENT))
        .toEqual({drafts: [], totalCount: 0});
  });
});
