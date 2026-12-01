const {
  placemarksFingerprint,
  comparableRunStartMs,
  findRemovedSpots,
} = require("../lib/spot-sync-removals");

const START = Date.parse("2026-12-01T09:48:00Z");
const at = (ms) => ({toDate: () => new Date(ms)});
const placemark = (name, data = {}) => ({
  name,
  coordinates: {latitude: 60.1, longitude: 24.9},
  ...data,
});
const spot = (id, data = {}) => ({id, data: () => data});
const ids = (docs) => docs.map((d) => d.id);

describe("placemarksFingerprint", () => {
  const list = [placemark("a"), placemark("b")];
  const print = placemarksFingerprint(list);

  it("stays the same for the same list", () => {
    expect(placemarksFingerprint([
      placemark("a", {description: "fresh image URLs"}),
      placemark("b"),
    ])).toBe(print);
  });

  it.each([
    ["order", [placemark("b"), placemark("a")]],
    ["a removed placemark", [placemark("a")]],
    ["an added placemark", [...list, placemark("c")]],
    ["coordinates", [placemark("a"), placemark("b", {
      coordinates: {latitude: 60.2, longitude: 24.9},
    })]],
    ["an external id", [placemark("a"), placemark("b", {externalId: "n1"})]],
  ])("changes with %s", (_, changed) => {
    expect(placemarksFingerprint(changed)).not.toBe(print);
  });

  it("accepts placemarks without coordinates", () => {
    expect(placemarksFingerprint([{name: "a", address: "Street 1"}]))
        .toHaveLength(64);
  });
});

describe("comparableRunStartMs", () => {
  const run = {placemarksFingerprint: "x", startedAt: at(START)};

  it("gives the start when the list is the same", () => {
    expect(comparableRunStartMs(run, "x")).toBe(START);
  });

  it.each([
    ["the list changed", run, "y"],
    ["the run predates fingerprints", {startedAt: at(START)}, "x"],
    ["the run has no start", {placemarksFingerprint: "x"}, "x"],
    ["there is no run", null, "x"],
  ])("gives nothing when %s", (_, data, fingerprint) => {
    expect(comparableRunStartMs(data, fingerprint)).toBeNull();
  });
});

describe("findRemovedSpots", () => {
  const spots = [
    spot("now", {externalSyncLastSeenAt: at(START - 1)}),
    spot("earlierPart", {externalSyncLastSeenAt: at(START + 1)}),
    spot("gone", {externalSyncLastSeenAt: at(START - 1)}),
    spot("neverSeen"),
    spot("labeled", {spotSourceRemoved: true}),
  ];

  it("uses the handled spots for a sync in one go", () => {
    expect(ids(findRemovedSpots(spots, new Set(["now", "earlierPart"]))))
        .toEqual(["gone", "neverSeen"]);
  });

  it("also knows spots seen earlier in a resumed run", () => {
    expect(ids(findRemovedSpots(spots, new Set(["now"]), START)))
        .toEqual(["gone", "neverSeen"]);
  });
});
