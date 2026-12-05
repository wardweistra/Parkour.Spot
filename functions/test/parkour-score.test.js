const {
  PARKOUR_SCORE_API_URL,
  fetchParkourScoreEvents,
  linkParkourScoreSpots,
  normalizeParkourScoreFeedUrl,
  parkourScorePublicUrl,
  parseExternalEventsFromParkourScore,
} = require("../lib/parkour-score");
const {
  hasExternalEventContentChanges,
  hasExternalEventSuggestionChanges,
} = require("../lib/event-sync");

// Taken from the live feed (December 2026).
const SPL5 = {
  id: "6aa4948c-20a5-448a-bf53-842c418d830a",
  name: "SPL5",
  url: "https://parkourscore.com/events/spl5-2026",
  startDate: "2026-08-21",
  startTime: "18:00:00",
  endDate: "2026-08-23",
  endTime: "20:00:00",
  timezone: "America/Vancouver",
  disciplines: ["Skill", "Speed", "Style"],
  venueName: "Origins Parkour - SPL",
  spotId: "umoCdE76MY4htTsqVhy2",
};
const NEYPL_SKILL = {
  id: "76ede529-3e11-4f26-a41d-bcb9aa3d9791",
  name: "NEYPL SKILL ",
  url: "https://parkourscore.com/events/neypl-skill-2026",
  startDate: "2026-11-14",
  startTime: "10:00:00",
  endDate: "2026-11-14",
  endTime: null,
  timezone: "America/New_York",
  disciplines: ["Skill"],
  venueName: "HUB Parkour Norfolk",
  spotId: "Z6aVbXkPpP2nt3cVBvVU",
};
const NYX = {
  id: "9d86832e-bccd-4bd1-9d9a-736b99df52dd",
  name: "USPK SE Regionals @ NYX",
  url: "https://parkourscore.com/events/uspk-se-regionals-nyx-2026",
  startDate: "2026-05-30",
  startTime: "12:00:00",
  endDate: null,
  endTime: null,
  timezone: "America/New_York",
  disciplines: ["Skill", "Speed", "Style"],
  venueName: "NYX Training Center",
  spotId: null,
};

const META = {sourceId: "src-ps", sourceName: "ParkourScore"};

function parseOne(item, meta = META) {
  const out = parseExternalEventsFromParkourScore([item], meta);
  expect(out).toHaveLength(1);
  return out[0];
}

describe("normalizeParkourScoreFeedUrl", () => {
  it("accepts the homepage or API URL and returns the API URL", () => {
    expect(normalizeParkourScoreFeedUrl("https://parkourscore.com"))
        .toBe(PARKOUR_SCORE_API_URL);
    expect(normalizeParkourScoreFeedUrl(
        "https://www.parkourscore.com/api/v1/events?limit=5",
    )).toBe(PARKOUR_SCORE_API_URL);
  });

  it("rejects other hosts", () => {
    expect(() => normalizeParkourScoreFeedUrl("https://example.com/"))
        .toThrow(/parkourscore\.com/);
  });

  it("has a public page", () => {
    expect(parkourScorePublicUrl()).toBe("https://parkourscore.com/");
  });
});

describe("parseExternalEventsFromParkourScore", () => {
  it("maps a multi-day event with times in its own time zone", () => {
    const event = parseOne(SPL5);
    expect(event).toMatchObject({
      title: "SPL5",
      description: "Venue: Origins Parkour - SPL\n\n" +
        "Disciplines: Skill, Speed, Style",
      websiteUrl: "https://parkourscore.com/events/spl5-2026",
      address: null,
      isDateOnly: false,
      timeZone: "America/Vancouver",
      timeZoneSource: "feed",
      eventSourceId: "src-ps",
      eventSourceName: "ParkourScore",
      externalEventUid: SPL5.id,
      parkourScoreEventId: SPL5.id,
      feedSpotId: "umoCdE76MY4htTsqVhy2",
      spotIds: [],
      suggestedEventId: null,
    });
    // PDT is UTC-7.
    expect(event.startAt.toISOString()).toBe("2026-08-22T01:00:00.000Z");
    expect(event.endAt.toISOString()).toBe("2026-08-24T03:00:00.000Z");
  });

  it("trims titles and leaves the end open without an end time", () => {
    const event = parseOne(NEYPL_SKILL);
    expect(event.title).toBe("NEYPL SKILL");
    expect(event.startAt.toISOString()).toBe("2026-11-14T15:00:00.000Z");
    expect(event.endAt).toBeNull();
  });

  it("has no spot and no coordinates without a spotId", () => {
    const event = parseOne(NYX);
    expect(event.feedSpotId).toBeNull();
    expect(event.latitude).toBeUndefined();
    expect(event.endAt).toBeNull();
  });

  it("uses the start date when only an end time is given", () => {
    const event = parseOne({...NYX, endTime: "19:00:00"});
    expect(event.endAt.toISOString()).toBe("2026-05-30T23:00:00.000Z");
  });

  it("makes events without a start time date-only", () => {
    const event = parseOne({...SPL5, startTime: null, endTime: null});
    expect(event.isDateOnly).toBe(true);
    expect(event.startAt.toISOString()).toBe("2026-08-21T07:00:00.000Z");
    expect(event.endAt.getTime())
        .toBeGreaterThan(new Date("2026-08-24T06:00:00Z").getTime());
  });

  it("accepts fractional seconds", () => {
    const event = parseOne({...NYX, startTime: "12:00:00.250"});
    expect(event.startAt.toISOString()).toBe("2026-05-30T16:00:00.000Z");
  });

  it("drops an end before the start but keeps the event", () => {
    const event = parseOne({...NYX, endTime: "09:00:00"});
    expect(event.endAt).toBeNull();
  });

  it("falls back to the source time zone", () => {
    const event = parseOne(
        {...NYX, timezone: "Not/AZone"},
        {...META, sourceDefaultTimeZone: "America/Chicago"},
    );
    expect(event.timeZone).toBe("America/Chicago");
    expect(event.timeZoneSource).toBe("sourceDefault");
    expect(event.startAt.toISOString()).toBe("2026-05-30T17:00:00.000Z");
  });

  it("reads a suggested Parkour.Spot event when ParkourScore sends one", () => {
    expect(parseOne({...NYX, parkourSpotEventId: " ev123 "}).suggestedEventId)
        .toBe("ev123");
    expect(parseOne({...NYX, parkourSpotEventId: "a/b"}).suggestedEventId)
        .toBeNull();
  });

  it("skips items without an id or a valid start date", () => {
    expect(parseExternalEventsFromParkourScore([
      {...NYX, id: ""},
      {...NYX, startDate: null},
      {...NYX, startTime: "noon"},
      null,
    ], META)).toEqual([]);
  });
});

describe("fetchParkourScoreEvents", () => {
  it("follows nextCursor with past events included", async () => {
    const urls = [];
    const pages = {
      "": {events: [SPL5, NYX], nextCursor: "c2"},
      "c2": {events: [NYX, NEYPL_SKILL], nextCursor: null},
    };
    const downloadText = async (url) => {
      urls.push(url);
      const cursor = new URL(url).searchParams.get("cursor") || "";
      return JSON.stringify(pages[cursor]);
    };
    const out = await fetchParkourScoreEvents(
        "https://parkourscore.com/",
        {downloadText},
    );
    expect(out.pages).toBe(2);
    expect(out.items.map((e) => e.id)).toEqual([SPL5.id, NYX.id, NEYPL_SKILL.id]);
    const first = new URL(urls[0]);
    expect(first.origin + first.pathname).toBe(PARKOUR_SCORE_API_URL);
    expect(first.searchParams.get("includePast")).toBe("true");
    expect(first.searchParams.get("limit")).toBe("100");
    expect(new URL(urls[1]).searchParams.get("cursor")).toBe("c2");
  });

  it("fails instead of returning a partial list", async () => {
    let call = 0;
    const downloadText = async () => {
      call += 1;
      if (call === 1) return JSON.stringify({events: [NYX], nextCursor: "c2"});
      throw new Error("HTTP 503");
    };
    await expect(fetchParkourScoreEvents(PARKOUR_SCORE_API_URL, {downloadText}))
        .rejects.toThrow("HTTP 503");
  });

  it("rejects a repeated cursor and a malformed page", async () => {
    const loop = async () => JSON.stringify({events: [], nextCursor: "same"});
    await expect(fetchParkourScoreEvents(PARKOUR_SCORE_API_URL, {
      downloadText: loop,
    })).rejects.toThrow(/repeated/);
    await expect(fetchParkourScoreEvents(PARKOUR_SCORE_API_URL, {
      downloadText: async () => "[]",
    })).rejects.toThrow(/event page/);
  });
});

describe("linkParkourScoreSpots", () => {
  const spots = {
    live: {name: "HUB"},
    hidden: {name: "Gone", hidden: true},
    dup: {name: "Copy", duplicateOf: "live"},
    loopA: {duplicateOf: "loopB"},
    loopB: {duplicateOf: "loopA"},
  };
  const lookups = [];
  const getSpot = async (id) => {
    lookups.push(id);
    return spots[id] || null;
  };
  const withSpot = (feedSpotId) => ({...parseOne(NYX), feedSpotId});

  it("links visible spots and the original of a duplicate", async () => {
    lookups.length = 0;
    const events = [
      withSpot("live"),
      withSpot("dup"),
      withSpot("live"),
      withSpot(null),
    ];
    const out = await linkParkourScoreSpots(events, {getSpot});
    expect(events.map((e) => e.spotIds))
        .toEqual([["live"], ["live"], ["live"], []]);
    expect(out).toEqual({linked: 3, skipped: []});
    // Each feed spot is looked up once.
    expect(lookups.filter((id) => id === "live")).toHaveLength(2);
  });

  it("links nothing for missing, hidden or looping spots", async () => {
    const events = [withSpot("nope"), withSpot("hidden"), withSpot("loopA")];
    const out = await linkParkourScoreSpots(events, {getSpot});
    expect(events.map((e) => e.spotIds)).toEqual([[], [], []]);
    expect(out.skipped).toEqual([
      {spotId: "nope", reason: "missing"},
      {spotId: "hidden", reason: "hidden"},
      {spotId: "loopA", reason: "duplicateLoop"},
    ]);
  });
});

describe("sync-owned change detection", () => {
  const incoming = {...parseOne(SPL5), spotIds: ["umoCdE76MY4htTsqVhy2"]};
  const stored = {
    ...incoming,
    parkourScoreEventIds: [SPL5.id],
  };

  it("sees no change when spots, suggestion and the id match", () => {
    expect(hasExternalEventSuggestionChanges(stored, incoming)).toBe(false);
    expect(hasExternalEventContentChanges(stored, incoming)).toBe(false);
  });

  it("sees a new, changed or removed linked spot", () => {
    expect(hasExternalEventContentChanges(
        {...stored, spotIds: []}, incoming)).toBe(true);
    expect(hasExternalEventContentChanges(
        {...stored, spotIds: ["other"]}, incoming)).toBe(true);
    expect(hasExternalEventContentChanges(
        stored, {...incoming, spotIds: []})).toBe(true);
  });

  it("sees a new event suggestion", () => {
    expect(hasExternalEventContentChanges(
        stored, {...incoming, suggestedEventId: "ev1"})).toBe(true);
  });

  it("sees a missing ParkourScore id, but not extra ids", () => {
    expect(hasExternalEventContentChanges(
        {...stored, parkourScoreEventIds: []}, incoming)).toBe(true);
    expect(hasExternalEventContentChanges(
        {...stored, parkourScoreEventIds: ["older", SPL5.id]}, incoming))
        .toBe(false);
  });

  it("never compares spots for sources that do not set them", () => {
    expect(hasExternalEventSuggestionChanges(
        {title: "a", spotIds: ["s1"]}, {title: "a"})).toBe(false);
  });
});
