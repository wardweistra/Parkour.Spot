const {
  HOUR_MS,
  MAX_RETRY_DELAY_MS,
  START_BUDGET_MS,
  isEventSourceDue,
  retryDelayMs,
  selectDueEventSources,
  syncDueSources,
} = require("../lib/event-sync-schedule");

const NOW = new Date("2026-12-01T12:00:00Z");
const hoursAgo = (hours) => ({
  toDate: () => new Date(NOW.getTime() - hours * HOUR_MS),
});
const doc = (id, data = {}) => ({
  id,
  data: () => ({
    name: `Source ${id}`,
    autoSyncEnabled: true,
    syncSchedule: "0 6 * * *",
    ...data,
  }),
});
const due = (data) => isEventSourceDue(doc("x", data).data(), NOW);
const ids = (docs) => docs.map((d) => d.id);

describe("retryDelayMs", () => {
  it.each([
    [undefined, 0], [0, 0], [-1, 0], ["3", 0],
    [1, 1], [2, 2], [3, 4], [4, 8], [5, 16], [6, 24], [85, 24], [5000, 24],
  ])("waits after %p failures for %p hours", (count, hours) => {
    expect(retryDelayMs(count)).toBe(hours * HOUR_MS);
  });

  it("never waits longer than the maximum", () => {
    expect(retryDelayMs(Number.MAX_SAFE_INTEGER)).toBe(MAX_RETRY_DELAY_MS);
  });
});

describe("isEventSourceDue", () => {
  it("follows the schedule", () => {
    expect(due({})).toBe(true);
    expect(due({lastSyncAt: hoursAgo(24)})).toBe(true);
    expect(due({lastSyncAt: hoursAgo(5)})).toBe(false);
  });

  it("needs auto-sync and a schedule", () => {
    expect(due({autoSyncEnabled: false})).toBe(false);
    expect(due({syncSchedule: " "})).toBe(false);
    expect(due({syncSchedule: undefined})).toBe(false);
  });

  it("waits before retrying a failed source", () => {
    const failed = (count, hours) => due({
      lastSyncAt: hoursAgo(200),
      lastSyncAttemptAt: hoursAgo(hours),
      syncFailureCount: count,
    });
    expect(failed(3, 3)).toBe(false);
    expect(failed(3, 4)).toBe(true);
    expect(failed(85, 23)).toBe(false);
    expect(failed(85, 24)).toBe(true);
  });

  it("doesn't skip a run over a few seconds", () => {
    expect(due({
      lastSyncAttemptAt: hoursAgo(1 - 10 / 3600),
      syncFailureCount: 1,
    })).toBe(true);
  });
});

describe("selectDueEventSources", () => {
  it("puts the longest-waiting source first", () => {
    expect(ids(selectDueEventSources([
      doc("recent", {lastSyncAt: hoursAgo(30)}),
      doc("notDue", {lastSyncAt: hoursAgo(1)}),
      doc("waiting", {lastSyncAt: hoursAgo(170)}),
      doc("never"),
    ], NOW))).toEqual(["never", "waiting", "recent"]);
  });

  it("counts a failed or killed attempt as a turn", () => {
    expect(ids(selectDueEventSources([
      // Killed: the attempt was recorded but not the failure.
      doc("killed", {
        lastSyncAt: hoursAgo(170),
        lastSyncAttemptAt: hoursAgo(2),
      }),
      doc("failed", {
        lastSyncAt: hoursAgo(170),
        lastSyncAttemptAt: hoursAgo(3),
        syncFailureCount: 1,
      }),
      doc("waiting", {lastSyncAt: hoursAgo(30)}),
    ], NOW))).toEqual(["waiting", "failed", "killed"]);
  });
});

describe("syncDueSources", () => {
  let errorSpy;
  beforeEach(() => {
    errorSpy = jest.spyOn(console, "error").mockImplementation(() => {});
  });
  afterEach(() => errorSpy.mockRestore());

  it("syncs every source in order, also after failures", async () => {
    const order = [];
    const outcome = await syncDueSources(
        ["a", "b", "c"].map((id) => doc(id)),
        async (d) => {
          order.push(d.id);
          if (d.id === "b") throw new Error("b is down");
          return {sourceId: d.id};
        },
    );
    expect(order).toEqual(["a", "b", "c"]);
    expect(outcome).toEqual({
      synced: [{sourceId: "a"}, {sourceId: "c"}],
      failures: [{sourceId: "b", sourceName: "Source b", error: "b is down"}],
      remaining: 0,
    });
  });

  it("runs one source at a time", async () => {
    let running = 0;
    await syncDueSources(["a", "b", "c"].map((id) => doc(id)), async () => {
      running += 1;
      expect(running).toBe(1);
      await new Promise((resolve) => setImmediate(resolve));
      running -= 1;
      return {};
    });
    expect.assertions(3);
  });

  it.each([
    ["synced", async () => ({}), [2, 0]],
    ["failed", async () => {
      throw new Error("slow");
    }, [0, 2]],
  ])("starts no new source when time is up (%s)", async (_, run, counts) => {
    let time = 0;
    const outcome = await syncDueSources(
        ["a", "b", "c"].map((id) => doc(id)),
        (d) => {
          time += START_BUDGET_MS / 2;
          return run(d);
        },
        {clock: () => time},
    );
    expect([outcome.synced.length, outcome.failures.length]).toEqual(counts);
    expect(outcome.remaining).toBe(1);
  });
});

describe("over several days", () => {
  // Reproduces the outage: the first source by id fails from then on. Each
  // sync takes the given minutes, so the slow case only fits a few per run.
  it.each([
    ["quick", 0.1, 24],
    ["slow", 10, 48],
  ])("keeps %s sources synced", async (_, minutes, maxAgeHours) => {
    const sources = {};
    for (let i = 0; i < 30; i++) {
      sources[`s${String(i).padStart(2, "0")}`] = {};
    }
    const at = (ms) => ({toDate: () => new Date(ms)});
    const errorSpy = jest.spyOn(console, "error").mockImplementation(() => {});
    let badAttempts = 0;
    let clock = 0;
    for (let hour = 0; hour < 72; hour++) {
      const time = NOW.getTime() + hour * HOUR_MS;
      const docs = Object.keys(sources).map((id) => doc(id, sources[id]));
      await syncDueSources(
          selectDueEventSources(docs, new Date(time)),
          async (d) => {
            clock += minutes * 60 * 1000;
            const source = sources[d.id];
            source.lastSyncAttemptAt = at(time);
            if (d.id === "s00") {
              badAttempts += 1;
              source.syncFailureCount = (source.syncFailureCount || 0) + 1;
              throw new Error("down");
            }
            source.lastSyncAt = at(time);
            delete source.syncFailureCount;
            return {sourceId: d.id};
          },
          {clock: () => clock},
      );
    }
    errorSpy.mockRestore();
    const end = NOW.getTime() + 72 * HOUR_MS;
    for (const id of Object.keys(sources).slice(1)) {
      const age = end - sources[id].lastSyncAt.toDate().getTime();
      expect(age).toBeLessThanOrEqual(maxAgeHours * HOUR_MS);
    }
    expect(badAttempts).toBeLessThan(12);
  });
});
