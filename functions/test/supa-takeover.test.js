const {
  SUPA_TAKEOVER_API_URL,
  fetchSupaTakeoverTakeovers,
  normalizeSupaTakeoverFeedUrl,
  parseExternalEventsFromSupaTakeover,
  resolveSupaTakeoverTimeZones,
  supaTakeoverPublicUrl,
} = require("../lib/supa-takeover");
const {
  EVENT_SYNC_SOURCE_TYPE_SUPA_TAKEOVER,
  dropDirectLocationForLinkedSpots,
  hasExternalEventContentChanges,
  normalizeEventSyncSourceType,
} = require("../lib/event-sync");

// Taken from the live API (December 2026), challenges trimmed to one.
const IGNITE = {
  id: 16,
  name: "Ignite",
  location: "Project Z Academy",
  location_lat: "53.5144009",
  location_lng: "-2.3242307",
  go_live_at: "2026-06-13T14:00:00+01:00",
  end_date: "2026-06-13T22:00:00+01:00",
  url: "https://supatakeover.co.uk/takeovers/ignite",
  logo_url: "https://supatakeover.co.uk/uploads/branding/variants/" +
    "logo-ae524244-1c7b-4427-961e-3376ec0ff7d9-50.png",
  spot_id: "rEeZfNEWLh6RmLhjp0zk",
  spot: {name: "Project Z Academy", description: "", imageUrls: [], goodFor: []},
  challenges: [{
    id: 1059,
    url: "https://supatakeover.co.uk/takeovers/ignite/challenges/rapcizt3jasu",
    title: "Challenge 1",
    section: "general",
    difficulty: 1,
    points: 1,
    challenge_mode: "upload",
    lat: null,
    lng: null,
  }],
};
// The offset is UK summer time, though the event is in Hong Kong.
const TSUI_PING = {
  id: 17,
  name: "翠屏爭霸戰 Tsui Ping Take over (Hong Kong)",
  location: "Hong Kong",
  location_lat: "22.2793560",
  location_lng: "114.1625500",
  go_live_at: "2026-08-01T02:00:00+01:00",
  end_date: "2026-08-30T12:00:00+01:00",
  url: "https://supatakeover.co.uk/takeovers/tsui-ping-take-over-hong-kong",
  logo_url: null,
  spot_id: null,
  spot: null,
  challenges: [],
};
// Starts in UK summer time and ends in UK winter time.
const HAL_5 = {
  id: 35,
  name: "Hal 5 teambuilding",
  location: "Leuven, Flemish Brabant, Belgium",
  location_lat: "50.8792020",
  location_lng: "4.7011680",
  go_live_at: "2026-10-21T12:00:00+01:00",
  end_date: "2026-10-25T20:45:00+00:00",
  url: "https://supatakeover.co.uk/takeovers/hal-5-teambuilding",
  logo_url: "https://supatakeover.co.uk/uploads/branding/" +
    "global-logo-3cf16749-8b75-417c-87b1-454ce24e0be3.svg",
  spot_id: null,
  spot: null,
  challenges: [],
};

const META = {sourceId: "src-supa", sourceName: "SUPA Takeover"};

function parseOne(item) {
  const out = parseExternalEventsFromSupaTakeover([item], META);
  expect(out).toHaveLength(1);
  return out[0];
}

describe("supaTakeover source type", () => {
  it("is a known source type", () => {
    expect(normalizeEventSyncSourceType("supaTakeover"))
        .toBe(EVENT_SYNC_SOURCE_TYPE_SUPA_TAKEOVER);
  });
});

describe("normalizeSupaTakeoverFeedUrl", () => {
  it("accepts the homepage or API URL and returns the API URL", () => {
    expect(normalizeSupaTakeoverFeedUrl("https://supatakeover.co.uk"))
        .toBe(SUPA_TAKEOVER_API_URL);
    expect(normalizeSupaTakeoverFeedUrl(
        "https://www.supatakeover.co.uk/api/public/takeovers?x=1",
    )).toBe(SUPA_TAKEOVER_API_URL);
  });

  it("rejects other hosts and non-URLs", () => {
    expect(() => normalizeSupaTakeoverFeedUrl("https://example.com/"))
        .toThrow(/supatakeover\.co\.uk/);
    expect(() => normalizeSupaTakeoverFeedUrl("not a url"))
        .toThrow(/valid URL/);
    expect(() => normalizeSupaTakeoverFeedUrl(""))
        .toThrow(/required/);
  });

  it("has a public page", () => {
    expect(supaTakeoverPublicUrl()).toBe("https://supatakeover.co.uk/");
  });
});

describe("parseExternalEventsFromSupaTakeover", () => {
  it("maps a takeover with coordinates, link and spot", () => {
    const event = parseOne(IGNITE);
    expect(event).toEqual({
      title: "Ignite",
      description: null,
      websiteUrl: "https://supatakeover.co.uk/takeovers/ignite",
      address: "Project Z Academy",
      startAt: new Date("2026-06-13T13:00:00Z"),
      endAt: new Date("2026-06-13T21:00:00Z"),
      isDateOnly: false,
      eventSourceId: "src-supa",
      eventSourceName: "SUPA Takeover",
      externalEventUid: "16",
      externalEventRecurrenceId: null,
      externalEventKey: expect.any(String),
      feedSpotId: "rEeZfNEWLh6RmLhjp0zk",
      spotIds: [],
      supaTakeover: {
        id: "16",
        url: "https://supatakeover.co.uk/takeovers/ignite",
        challengeCount: 1,
      },
      latitude: 53.5144009,
      longitude: -2.3242307,
    });
    expect(event).not.toHaveProperty("externalImageUrl");
    expect(event).not.toHaveProperty("timeZone");
  });

  it("keeps the instant whatever offset the feed uses", () => {
    expect(parseOne(TSUI_PING).startAt)
        .toEqual(new Date("2026-08-01T01:00:00Z"));
    const hal5 = parseOne(HAL_5);
    expect(hal5.startAt).toEqual(new Date("2026-10-21T11:00:00Z"));
    expect(hal5.endAt).toEqual(new Date("2026-10-25T20:45:00Z"));
  });

  it("accepts numeric coordinates and rejects unusable ones", () => {
    expect(parseOne({...IGNITE, location_lat: 53.5, location_lng: -2.3}))
        .toMatchObject({latitude: 53.5, longitude: -2.3});
    for (const [lat, lng] of [[null, null], ["", ""], ["abc", "1"],
      [91, 0], [0, 0]]) {
      const event = parseOne({...IGNITE, location_lat: lat, location_lng: lng});
      expect(event).not.toHaveProperty("latitude");
    }
  });

  it("drops an end before the start but keeps the takeover", () => {
    const event = parseOne({...IGNITE, end_date: "2026-06-12T10:00:00+01:00"});
    expect(event.endAt).toBeNull();
    expect(parseOne({...IGNITE, end_date: null}).endAt).toBeNull();
  });

  it("falls back for missing names and ignores bad spot ids and URLs", () => {
    const event = parseOne({
      ...IGNITE,
      name: "  ",
      spot_id: "not/a/doc",
      url: "javascript:alert(1)",
      location: "",
    });
    expect(event.title).toBe("Untitled takeover");
    expect(event.feedSpotId).toBeNull();
    expect(event.websiteUrl).toBeNull();
    expect(event.address).toBeNull();
  });

  it("skips takeovers without an id or a readable start instant", () => {
    const out = parseExternalEventsFromSupaTakeover([
      {...IGNITE, id: null},
      {...IGNITE, id: -3},
      {...IGNITE, go_live_at: null},
      {...IGNITE, go_live_at: "2026-06-13"},
      {...IGNITE, go_live_at: "2026-06-13T14:00:00"},
      {...IGNITE, go_live_at: "2026-13-45T99:00:00Z"},
      null,
      {...IGNITE, id: "20"},
    ], META);
    expect(out.map((e) => e.externalEventUid)).toEqual(["20"]);
  });

  it("counts no challenges when the list is missing", () => {
    expect(parseOne({...IGNITE, challenges: undefined}).supaTakeover)
        .toEqual({
          id: "16",
          url: "https://supatakeover.co.uk/takeovers/ignite",
          challengeCount: 0,
        });
  });

  it("rejects a non-array", () => {
    expect(() => parseExternalEventsFromSupaTakeover({}, META))
        .toThrow(/array/);
  });
});

describe("resolveSupaTakeoverTimeZones", () => {
  const zones = {
    "53.5144,-2.3242": "Europe/London",
    "22.2794,114.1625": "Asia/Hong_Kong",
  };
  const makeLookup = (calls) => async (lat, lng) => {
    const key = `${lat.toFixed(4)},${lng.toFixed(4)}`;
    calls.push(key);
    if (key === "50.8792,4.7012") throw new Error("quota");
    return zones[key] || null;
  };

  it("uses the zone at the coordinates and looks each place up once", async () => {
    const calls = [];
    const events = [parseOne(IGNITE), parseOne(TSUI_PING), parseOne(IGNITE)];
    const out = await resolveSupaTakeoverTimeZones(events, {
      lookupTimeZone: makeLookup(calls),
    });
    expect(events.map((e) => e.timeZone))
        .toEqual(["Europe/London", "Asia/Hong_Kong", "Europe/London"]);
    expect(events.every((e) => e.timeZoneSource === "feed")).toBe(true);
    expect(calls).toEqual(["53.5144,-2.3242", "22.2794,114.1625"]);
    expect(out).toEqual({resolved: 3, fallback: 0});
  });

  it("falls back to the source default when the lookup fails", async () => {
    const warnings = [];
    const events = [
      parseOne(HAL_5),
      parseOne({...IGNITE, location_lat: null, location_lng: null}),
    ];
    const out = await resolveSupaTakeoverTimeZones(events, {
      lookupTimeZone: makeLookup([]),
      sourceDefaultTimeZone: "Europe/Amsterdam",
      warn: (code) => warnings.push(code),
    });
    expect(events.map((e) => [e.timeZone, e.timeZoneSource])).toEqual([
      ["Europe/Amsterdam", "sourceDefault"],
      ["Europe/Amsterdam", "sourceDefault"],
    ]);
    expect(warnings).toEqual(["supaTakeoverTimeZone.lookupFailed"]);
    expect(out).toEqual({resolved: 0, fallback: 2});
  });

  it("leaves the zone unset without a lookup or default", async () => {
    const events = [parseOne(IGNITE)];
    await resolveSupaTakeoverTimeZones(events, {});
    expect(events[0]).not.toHaveProperty("timeZone");
  });
});

describe("fetchSupaTakeoverTakeovers", () => {
  const respond = (body) => {
    const calls = [];
    const downloadText = async (url, options) => {
      calls.push({url, options});
      return typeof body === "string" ? body : JSON.stringify(body);
    };
    return {calls, downloadText};
  };

  it("sends the key as a Bearer token and dedupes takeovers", async () => {
    const {calls, downloadText} = respond({
      data: [IGNITE, TSUI_PING, {...IGNITE}, {id: null}, "junk"],
    });
    const out = await fetchSupaTakeoverTakeovers("https://supatakeover.co.uk/", {
      downloadText,
      apiKey: " supa_test ",
    });
    expect(out.items.map((t) => t.id)).toEqual([16, 17]);
    expect(calls).toEqual([{
      url: SUPA_TAKEOVER_API_URL,
      options: {headers: {
        "Accept": "application/json",
        "Authorization": "Bearer supa_test",
      }},
    }]);
  });

  it("refuses to run without a key", async () => {
    const {calls, downloadText} = respond({data: []});
    await expect(fetchSupaTakeoverTakeovers(SUPA_TAKEOVER_API_URL, {
      downloadText,
      apiKey: "",
    })).rejects.toThrow(/SUPA_TAKEOVER_API_KEY/);
    expect(calls).toHaveLength(0);
  });

  it("explains a rejected key", async () => {
    const downloadText = async () => {
      const error = new Error("Failed fetching ICS (HTTP 401)");
      error.statusCode = 401;
      throw error;
    };
    await expect(fetchSupaTakeoverTakeovers(SUPA_TAKEOVER_API_URL, {
      downloadText,
      apiKey: "supa_bad",
    })).rejects.toThrow("SUPA Takeover rejected the API key (HTTP 401)");
  });

  it("fails on malformed bodies instead of returning nothing", async () => {
    for (const body of ["<html>", {takeovers: []}, {data: null}, null]) {
      const {downloadText} = respond(body === null ? "null" : body);
      await expect(fetchSupaTakeoverTakeovers(SUPA_TAKEOVER_API_URL, {
        downloadText,
        apiKey: "supa_test",
      })).rejects.toThrow(/SUPA Takeover/);
    }
  });
});

describe("sync change detection", () => {
  it("sees a changed challenge count or a missing link", () => {
    const incoming = {...parseOne(IGNITE), spotIds: ["rEeZfNEWLh6RmLhjp0zk"]};
    const stored = {...incoming, supaTakeover: {...incoming.supaTakeover}};
    expect(hasExternalEventContentChanges(stored, incoming)).toBe(false);
    expect(hasExternalEventContentChanges(stored, {
      ...incoming,
      supaTakeover: {...incoming.supaTakeover, challengeCount: 2},
    })).toBe(true);
    const withoutLink = {...stored};
    delete withoutLink.supaTakeover;
    expect(hasExternalEventContentChanges(withoutLink, incoming)).toBe(true);
  });

  it("ignores the link for sources that do not set one", () => {
    expect(hasExternalEventContentChanges(
        {title: "a", supaTakeover: {id: "1", url: null, challengeCount: 3}},
        {title: "a"},
    )).toBe(false);
  });

  it("sees no change for the same takeover, and a moved start", () => {
    const incoming = {...parseOne(IGNITE), spotIds: ["rEeZfNEWLh6RmLhjp0zk"]};
    const stored = {...incoming};
    expect(hasExternalEventContentChanges(stored, incoming)).toBe(false);
    expect(hasExternalEventContentChanges(stored, {
      ...incoming,
      startAt: new Date("2026-06-13T14:00:00Z"),
    })).toBe(true);
  });
});

describe("dropDirectLocationForLinkedSpots", () => {
  it("drops the pin and address once a spot is linked", () => {
    const linked = {...parseOne(IGNITE), spotIds: ["rEeZfNEWLh6RmLhjp0zk"]};
    const unlinked = parseOne(TSUI_PING);
    const missingSpot = {...parseOne(IGNITE), spotIds: []};
    expect(dropDirectLocationForLinkedSpots(
        [linked, unlinked, missingSpot])).toBe(1);
    expect(linked).not.toHaveProperty("latitude");
    expect(linked).not.toHaveProperty("longitude");
    expect(linked.address).toBeNull();
    expect(unlinked).toMatchObject({address: "Hong Kong", latitude: 22.279356});
    expect(missingSpot).toMatchObject({
      address: "Project Z Academy",
      latitude: 53.5144009,
    });
  });

  it("leaves sources without spot linking alone", () => {
    const event = {title: "ICS", address: "Somewhere", latitude: 1, longitude: 2};
    expect(dropDirectLocationForLinkedSpots([event])).toBe(0);
    expect(event).toEqual(
        {title: "ICS", address: "Somewhere", latitude: 1, longitude: 2});
  });

  it("makes an earlier import with a pin count as changed", () => {
    const stored = {...parseOne(IGNITE), spotIds: ["rEeZfNEWLh6RmLhjp0zk"]};
    const incoming = {...stored};
    dropDirectLocationForLinkedSpots([incoming]);
    expect(hasExternalEventContentChanges(stored, incoming)).toBe(true);
    const updated = {...stored, address: null};
    delete updated.latitude;
    delete updated.longitude;
    expect(hasExternalEventContentChanges(updated, incoming)).toBe(false);
  });
});
