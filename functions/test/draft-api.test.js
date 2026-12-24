const sharp = require("sharp");
const {
  MAX_OPEN_DRAFTS,
  MAX_PHOTOS,
  createDraftApi,
} = require("../lib/draft-api");
const {parseEventDraft} = require("../lib/event-draft");
const {parseSpotDraft} = require("../lib/spot-draft");

const DELETE = Symbol("delete");
const NOW = new Date("2026-12-21T12:00:00Z");
const FieldValue = {
  serverTimestamp: () => ({toDate: () => NOW}),
  delete: () => DELETE,
};
const CLIENT = {
  clientId: "c1",
  name: "Agent",
  linkedUserId: "u1",
  grants: ["event-drafts", "spot-drafts"],
};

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
    set: async (data) => docs.set(path, {...data}),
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
    runTransaction: (fn) => fn({
      get: (ref) => ref.get(),
      set,
      update,
      delete: (ref) => docs.delete(ref.path),
    }),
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
  const files = new Map();
  const bucket = {
    file: (path) => ({
      save: async (bytes) => files.set(path, bytes),
      delete: async () => files.delete(path),
    }),
  };
  return {db, files, api: createDraftApi({db, FieldValue, bucket})};
}

describe("parseEventDraft", () => {
  it("stores an all-day event as whole days in its time zone", () => {
    expect(parseEventDraft({schedule: {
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
    expect(parseEventDraft({spotIds: ["s1", "s1"]})).toEqual({
      latitude: null,
      longitude: null,
      address: null,
      city: null,
      countryCode: null,
      addressQuery: null,
      spotIds: ["s1"],
      spotListIds: [],
    });
    expect(parseEventDraft({location: {latitude: 0, longitude: 0}}))
        .toMatchObject({latitude: 0, longitude: 0, spotIds: []});
  });

  it("leaves everything else alone when one kind is emptied", () => {
    expect(parseEventDraft({spotIds: []})).toEqual({spotIds: []});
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
    expect(() => parseEventDraft(input))
        .toThrow(expect.objectContaining({status: 400}));
  });
});

describe("createEventDraft", () => {
  it("saves an incomplete draft for the linked user", async () => {
    const {db, api} = setup();
    const {draft, created} =
      await api.createDraft("event", CLIENT, {title: " Jam "}, "k1");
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
    const first = await api.createDraft("event", CLIENT, {title: "Jam"}, "k1");
    const again = await api.createDraft("event", CLIENT, {title: "Jam 2"}, "k1");
    expect(again.created).toBe(false);
    expect(again.draft).toEqual(first.draft);
    expect((await api.listDrafts("event", CLIENT)).totalCount).toBe(1);
  });

  it("does not bring back a submitted draft on a late retry", async () => {
    const {db, api} = setup();
    const {draft} = await api.createDraft("event", CLIENT, {title: "Jam"}, "k1");
    db.docs.delete(`users/u1/drafts/${draft.id}`);
    await expect(api.createDraft("event", CLIENT, {title: "Jam"}, "k1"))
        .rejects.toMatchObject({status: 409});
  });

  it("needs a key, a linked user and existing public links", async () => {
    const {api} = setup();
    await expect(api.createDraft("event", CLIENT, {}, undefined))
        .rejects.toMatchObject({status: 400});
    await expect(
        api.createDraft("event", {...CLIENT, linkedUserId: null}, {}, "k"),
    ).rejects.toMatchObject({status: 403});
    await expect(
        api.createDraft("event", {...CLIENT, linkedUserId: "gone"}, {}, "k"),
    ).rejects.toMatchObject({status: 403});
    for (const input of [
      {spotIds: ["nope"]}, {spotIds: ["hidden"]}, {spotListIds: ["private"]},
    ]) {
      await expect(api.createDraft("event", CLIENT, input, "k"))
          .rejects.toMatchObject({status: 400});
    }
  });

  it("caps open drafts per key", async () => {
    const {api} = setup();
    for (let i = 0; i < MAX_OPEN_DRAFTS; i++) {
      await api.createDraft("event", CLIENT, {}, `k${i}`);
    }
    await expect(api.createDraft("event", CLIENT, {}, "one more"))
        .rejects.toMatchObject({status: 429});
  });
});

describe("reading and updating", () => {
  it("changes only given fields and clears nulls", async () => {
    const {db, api} = setup();
    const {draft} = await api.createDraft(
        "event", CLIENT, {title: "Jam", description: "Bring water"}, "k1");
    db.docs.get(`users/u1/drafts/${draft.id}`).photoPaths = ["p"];
    const updated = await api.updateDraft(
        "event", CLIENT, draft.id, {description: null, spotIds: ["s1"]});
    expect(updated).toMatchObject({
      title: "Jam",
      description: null,
      spotIds: ["s1"],
      photoCount: 1,
      missing: ["schedule"],
    });
    await expect(api.updateDraft("event", CLIENT, draft.id, {}))
        .rejects.toMatchObject({status: 400});
  });

  it("hides drafts of the user and of other keys", async () => {
    const {api} = setup({
      "users/u1/drafts/own": {kind: "event", title: "Mine"},
      "users/u1/drafts/other": {kind: "event", createdByApiClientId: "c2"},
      "users/u1/drafts/spot": {kind: "spot", createdByApiClientId: "c1"},
    });
    for (const id of ["own", "other", "spot", "nope"]) {
      await expect(api.getDraft("event", CLIENT, id))
          .rejects.toMatchObject({status: 404});
      await expect(api.updateDraft("event", CLIENT, id, {title: "x"}))
          .rejects.toMatchObject({status: 404});
    }
    expect(await api.listDrafts("event", CLIENT))
        .toEqual({drafts: [], totalCount: 0});
  });
});

describe("draft photos", () => {
  const DRAFT = "users/u1/drafts/d1";
  const seed = (photoPaths = []) => ({
    [DRAFT]: {kind: "event", createdByApiClientId: "c1", photoPaths},
    "users/u1/drafts/own": {kind: "event", photoPaths: []},
    "apiClients/c1": {
      active: true, grants: ["event-drafts"], linkedUserId: "u1",
    },
  });
  const photo = (background = "red") => sharp({
    create: {width: 40, height: 20, channels: 3, background},
  }).withExif({IFD0: {Copyright: "secret"}, IFD3: {GPSLatitudeRef: "N"}})
      .withMetadata({orientation: 6}).jpeg().toBuffer();
  const tokenOf = ({uploadUrl}) => uploadUrl.split("/").pop();

  it("stores an upright JPEG without metadata", async () => {
    const {api, db, files} = setup(seed(["userDrafts/u1/d1/mine"]));
    const draft = await api.addDraftPhoto("event", CLIENT, "d1", await photo());
    expect(draft.photoCount).toBe(2);
    const [first, path] = db.docs.get(DRAFT).photoPaths;
    expect(first).toBe("userDrafts/u1/d1/mine");
    expect(path).toMatch(/^userDrafts\/u1\/d1\/api_[0-9a-f]{32}$/);
    const meta = await sharp(files.get(path)).metadata();
    expect(meta).toMatchObject({format: "jpeg", width: 20, height: 40});
    expect(meta.exif).toBeUndefined();
  });

  it("adds the same photo once", async () => {
    const {api} = setup(seed());
    await api.addDraftPhoto("event", CLIENT, "d1", await photo());
    const draft = await api.addDraftPhoto("event", CLIENT, "d1", await photo());
    expect(draft.photoCount).toBe(1);
  });

  it("refuses what is not a supported photo", async () => {
    const {api, files} = setup(seed());
    const status = (bytes) => api.addDraftPhoto("event", CLIENT, "d1", bytes)
        .then(() => 201, (error) => error.status);
    const jpeg = await photo();
    expect(await status(undefined)).toBe(400);
    expect(await status(Buffer.alloc(0))).toBe(400);
    expect(await status(Buffer.from("<svg xmlns='x'></svg>"))).toBe(415);
    expect(await status(Buffer.from("....ftypheic...."))).toBe(415);
    expect(await status(jpeg.subarray(0, 20))).toBe(422);
    expect(await status(Buffer.alloc(20 * 1024 * 1024 + 1))).toBe(413);
    expect(files.size).toBe(0);
  });

  it("keeps to the key's own drafts and the photo limit", async () => {
    const full = Array.from({length: MAX_PHOTOS}, (_, i) => `p${i}`);
    const {api, files} = setup(seed(full));
    await expect(api.addDraftPhoto("event", CLIENT, "own", await photo()))
        .rejects.toMatchObject({status: 404});
    await expect(api.addDraftPhoto("event", CLIENT, "d1", await photo()))
        .rejects.toMatchObject({status: 409});
    await expect(api.createDraftPhotoUpload(CLIENT, "own"))
        .rejects.toMatchObject({status: 404});
    await expect(api.createDraftPhotoUpload(CLIENT, "d1"))
        .rejects.toMatchObject({status: 409});
    expect(files.size).toBe(0);
  });

  it("takes one photo per upload link", async () => {
    const {api, db} = setup(seed());
    const link = await api.createDraftPhotoUpload(CLIENT, "d1");
    const token = tokenOf(link);
    expect([...db.docs.keys()].join()).not.toContain(token);
    // A refused photo leaves the link usable.
    await expect(api.receiveDraftPhotoUpload(token, Buffer.from("no")))
        .rejects.toMatchObject({status: 415});
    expect(await api.receiveDraftPhotoUpload(token, await photo()))
        .toEqual({clientId: "c1", result: {draftId: "d1", photoCount: 1}});
    await expect(api.receiveDraftPhotoUpload(token, await photo("blue")))
        .rejects.toMatchObject({status: 410});
    expect(db.docs.get(DRAFT).photoPaths).toHaveLength(1);
  });

  it("adds one photo when a link is used twice at once", async () => {
    const {api, db} = setup(seed());
    const token = tokenOf(await api.createDraftPhotoUpload(CLIENT, "d1"));
    const results = await Promise.allSettled([
      api.receiveDraftPhotoUpload(token, await photo()),
      api.receiveDraftPhotoUpload(token, await photo("blue")),
    ]);
    expect(results.map(({status}) => status).sort())
        .toEqual(["fulfilled", "rejected"]);
    expect(db.docs.get(DRAFT).photoPaths).toHaveLength(1);
  });

  it("refuses unknown and expired links, and links of a revoked key",
      async () => {
        const {api, db} = setup(seed());
        await expect(api.receiveDraftPhotoUpload("nope", await photo()))
            .rejects.toMatchObject({status: 410});
        const token = tokenOf(await api.createDraftPhotoUpload(CLIENT, "d1"));
        const key = db.docs.get("apiClients/c1");
        db.docs.set("apiClients/c1", {...key, active: false});
        await expect(api.receiveDraftPhotoUpload(token, await photo()))
            .rejects.toMatchObject({status: 410});
        db.docs.set("apiClients/c1", {...key, grants: ["events"]});
        await expect(api.receiveDraftPhotoUpload(token, await photo()))
            .rejects.toMatchObject({status: 403});
        db.docs.set("apiClients/c1", key);
        const path = [...db.docs.keys()]
            .find((name) => name.startsWith("draftPhotoUploads/"));
        db.docs.set(path, {...db.docs.get(path), expiresAt: new Date(0)});
        await expect(api.receiveDraftPhotoUpload(token, await photo()))
            .rejects.toMatchObject({status: 410});
      });

  it("removes the file when the draft goes during the upload", async () => {
    const {api, db, files} = setup(seed());
    const run = db.runTransaction;
    db.runTransaction = (fn) => {
      db.docs.delete(DRAFT);
      return run(fn);
    };
    await expect(api.addDraftPhoto("event", CLIENT, "d1", await photo()))
        .rejects.toMatchObject({status: 404});
    expect(files.size).toBe(0);
  });
});

describe("spot drafts", () => {
  const input = {
    name: " Harbour wall ",
    location: {latitude: 52.37, longitude: 4.9},
    spotAccess: "public",
    spotFeatures: ["walls_low", "walls_low"],
    spotFacilities: {lighting: "yes"},
    goodFor: ["vaults"],
  };

  it("saves one and lists what a spot still needs", async () => {
    const {db, api} = setup();
    const {draft} = await api.createDraft("spot", CLIENT, input, "k1");
    expect(draft).toMatchObject({
      name: "Harbour wall",
      location: {latitude: 52.37, longitude: 4.9, address: null},
      spotFeatures: ["walls_low"],
      spotFacilities: {lighting: "yes"},
      goodFor: ["vaults"],
      missing: ["photo"],
      url: `https://parkour.spot/spots/add?draft=${draft.id}`,
    });
    expect(db.docs.get(`users/u1/drafts/${draft.id}`)).toMatchObject({
      kind: "spot", createdByApiClientId: "c1", photoPaths: [],
    });
    const updated = await api.updateDraft("spot", CLIENT, draft.id, {
      name: null, spotAccess: null, spotFacilities: null, location: null,
    });
    expect(updated).toMatchObject({
      spotAccess: null, spotFacilities: {}, goodFor: ["vaults"],
      missing: ["name", "location", "photo"],
    });
  });

  it("keeps the two kinds apart, also with the same idempotency key",
      async () => {
        const {api} = setup();
        const event =
          (await api.createDraft("event", CLIENT, {title: "Jam"}, "k1")).draft;
        const spot = (await api.createDraft("spot", CLIENT, {}, "k1")).draft;
        expect(spot.id).not.toBe(event.id);
        expect((await api.createDraft("spot", CLIENT, {}, "k1")).created)
            .toBe(false);
        await expect(api.getDraft("event", CLIENT, spot.id))
            .rejects.toMatchObject({status: 404});
        await expect(api.updateDraft("spot", CLIENT, event.id, {name: "x"}))
            .rejects.toMatchObject({status: 404});
        expect((await api.listDrafts("spot", CLIENT)).drafts.map((d) => d.id))
            .toEqual([spot.id]);
      });

  it("needs the grant of the draft's kind for an upload link", async () => {
    const {api} = setup();
    const {draft} = await api.createDraft("spot", CLIENT, {}, "k1");
    expect((await api.createDraftPhotoUpload(CLIENT, draft.id)).uploadUrl)
        .toContain("/draft-photo-uploads/");
    await expect(api.createDraftPhotoUpload(
        {...CLIENT, grants: ["event-drafts"]}, draft.id,
    )).rejects.toMatchObject({status: 403});
  });

  it.each([
    ["an event field", {title: "x"}],
    ["an unknown feature", {spotFeatures: ["lava"]}],
    ["an unknown access", {spotAccess: "secret"}],
    ["an unknown facility", {spotFacilities: {sauna: "yes"}}],
    ["an unknown facility value", {spotFacilities: {lighting: "maybe"}}],
    ["features that are no list", {goodFor: "vaults"}],
    ["impossible coordinates", {location: {latitude: 91, longitude: 0}}],
    ["a long name", {name: "x".repeat(201)}],
  ])("rejects %s", (_, value) => {
    expect(() => parseSpotDraft(value))
        .toThrow(expect.objectContaining({status: 400}));
  });
});
