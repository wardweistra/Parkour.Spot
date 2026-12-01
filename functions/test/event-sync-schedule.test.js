const {
  HOUR_MS,
  MAX_RETRY_DELAY_MS,
  START_BUDGET_MS,
  isEventSourceDue,
  retryDelayMs,
  selectDueEventSources,
  syncFirstWorkingSource,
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

describe("syncFirstWorkingSource", () => {
  let errorSpy;
  beforeEach(() => {
    errorSpy = jest.spyOn(console, "error").mockImplementation(() => {});
  });
  afterEach(() => errorSpy.mockRestore());

  it("continues after failures and stops at the first success", async () => {
    const sync = jest.fn(async (d) => {
      if (d.id !== "c") throw new Error(`${d.id} is down`);
      return {sourceId: d.id};
    });
    const outcome = await syncFirstWorkingSource(
        ["a", "b", "c", "d"].map((id) => doc(id)),
        sync,
    );
    expect(outcome.result).toEqual({sourceId: "c"});
    expect(outcome.failures).toEqual([
      {sourceId: "a", sourceName: "Source a", error: "a is down"},
      {sourceId: "b", sourceName: "Source b", error: "b is down"},
    ]);
    expect(sync).toHaveBeenCalledTimes(3);
  });

  it("reports when every source fails", async () => {
    const outcome = await syncFirstWorkingSource([doc("a")], async () => {
      throw new Error("down");
    });
    expect(outcome.result).toBeNull();
    expect(outcome.failures).toHaveLength(1);
  });

  it("starts no new source when time is up", async () => {
    let time = 0;
    const sync = jest.fn(async () => {
      time += START_BUDGET_MS / 2;
      throw new Error("slow");
    });
    const outcome = await syncFirstWorkingSource(
        ["a", "b", "c"].map((id) => doc(id)),
        sync,
        {clock: () => time},
    );
    expect(sync).toHaveBeenCalledTimes(2);
    expect(outcome.result).toBeNull();
  });
});

describe("over several days", () => {
  // Reproduces the outage: the first source by id fails from then on.
  it("keeps syncing the other sources", async () => {
    const sources = {};
    for (let i = 0; i < 20; i++) {
      sources[`s${String(i).padStart(2, "0")}`] = {};
    }
    const at = (ms) => ({toDate: () => new Date(ms)});
    const errorSpy = jest.spyOn(console, "error").mockImplementation(() => {});
    let badAttempts = 0;
    for (let hour = 0; hour < 72; hour++) {
      const time = NOW.getTime() + hour * HOUR_MS;
      const docs = Object.keys(sources).map((id) => doc(id, sources[id]));
      await syncFirstWorkingSource(
          selectDueEventSources(docs, new Date(time)),
          async (d) => {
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
      );
    }
    errorSpy.mockRestore();
    const end = NOW.getTime() + 72 * HOUR_MS;
    for (const id of Object.keys(sources).slice(1)) {
      const age = end - sources[id].lastSyncAt.toDate().getTime();
      expect(age).toBeLessThanOrEqual(48 * HOUR_MS);
    }
    expect(badAttempts).toBeLessThan(12);
  });
});
