const {
  MINUTE_MS,
  WRAP_UP_MS,
  SYNC_KIND_RESUME,
  SYNC_KIND_FULL,
  SYNC_KIND_LIGHT,
  syncDeadlineMs,
  dueSyncKind,
  syncFirstAvailableSource,
} = require("../lib/spot-sync-schedule");
const {SpotSyncLockError} = require("../lib/spot-sync-lock");

const NOW = new Date("2026-12-01T12:00:00Z");
const hoursAgo = (hours) => ({
  toDate: () => new Date(NOW.getTime() - hours * 60 * MINUTE_MS),
});
const source = (data = {}) => ({
  autoSyncEnabled: true,
  lightSyncSchedule: "0 3 * * *",
  lastLightSyncAt: hoursAgo(1),
  fullSyncSchedule: "0 3 1 * *",
  lastFullSyncAt: hoursAgo(1),
  ...data,
});
const doc = (id, data) => ({
  id,
  data: () => ({name: `Source ${id}`, ...source(data)}),
});
const LIGHT = {lastLightSyncAt: hoursAgo(24)};

describe("syncDeadlineMs", () => {
  it("leaves time to wrap up before the function's limit", () => {
    expect(syncDeadlineMs(1800, 1000)).toBe(1000 + 30 * MINUTE_MS - WRAP_UP_MS);
    expect(syncDeadlineMs(undefined, 0)).toBe(60 * MINUTE_MS - WRAP_UP_MS);
  });
});

describe("dueSyncKind", () => {
  it.each([
    ["nothing due", {}, null],
    ["light due", LIGHT, SYNC_KIND_LIGHT],
    ["full due", {lastFullSyncAt: hoursAgo(24)}, SYNC_KIND_FULL],
    ["both due", {...LIGHT, lastFullSyncAt: hoursAgo(24)}, SYNC_KIND_FULL],
    ["never synced", {lastLightSyncAt: undefined, fullSyncSchedule: null},
      SYNC_KIND_LIGHT],
    ["unfinished", {...LIGHT, syncInProgress: true}, SYNC_KIND_RESUME],
    ["auto-sync off", {...LIGHT, syncInProgress: true, autoSyncEnabled: false},
      null],
    ["no schedules", {lightSyncSchedule: "", fullSyncSchedule: undefined},
      null],
  ])("%s", (_, data, kind) => {
    expect(dueSyncKind(source(data), NOW)).toBe(kind);
  });
});

describe("syncFirstAvailableSource", () => {
  const options = {now: NOW, deadlineMs: 100, clock: () => 0};
  let errorSpy;
  beforeEach(() => {
    errorSpy = jest.spyOn(console, "error").mockImplementation(() => {});
  });
  afterEach(() => errorSpy.mockRestore());

  it("syncs only the first due source", async () => {
    const sync = jest.fn(async (d, kind) => `${d.id} ${kind}`);
    const outcome = await syncFirstAvailableSource(
        [doc("idle"), doc("a", LIGHT), doc("b", LIGHT)], sync, options);
    expect(outcome).toEqual({result: "a light", failures: []});
    expect(sync).toHaveBeenCalledTimes(1);
  });

  it("continues after a locked and a failing source", async () => {
    const outcome = await syncFirstAvailableSource(
        [
          doc("locked", {syncInProgress: true}),
          doc("broken", LIGHT),
          doc("fine", LIGHT),
        ],
        async (d) => {
          if (d.id === "locked") throw new SpotSyncLockError("busy");
          if (d.id === "broken") throw new Error("HTTP 404");
          return d.id;
        },
        options,
    );
    expect(outcome.result).toBe("fine");
    expect(outcome.failures.map((f) => [f.sourceId, f.kind, f.error])).toEqual([
      ["locked", SYNC_KIND_RESUME, "busy"],
      ["broken", SYNC_KIND_LIGHT, "HTTP 404"],
    ]);
  });

  it("starts no new source after the deadline", async () => {
    let time = 0;
    const sync = jest.fn(async () => {
      time = 100;
      throw new Error("slow");
    });
    const outcome = await syncFirstAvailableSource(
        [doc("a", LIGHT), doc("b", LIGHT)],
        sync,
        {...options, clock: () => time},
    );
    expect(sync).toHaveBeenCalledTimes(1);
    expect(outcome.result).toBeNull();
  });

  it("reports when nothing is due", async () => {
    const outcome = await syncFirstAvailableSource(
        [doc("a")], async () => "x", options);
    expect(outcome).toEqual({result: null, failures: []});
  });
});
