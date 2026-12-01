const {shouldRunSync} = require("../lib/sync-helpers");

describe("shouldRunSync", () => {
  it("returns true when next run has passed", () => {
    // Every minute: "* * * * *"
    const lastRun = new Date("2024-01-15T12:00:00Z");
    const now = new Date("2024-01-15T12:05:00Z");
    expect(shouldRunSync("* * * * *", lastRun, now)).toBe(true);
  });
  it("returns false when next run has not passed", () => {
    const lastRun = new Date("2024-01-15T12:00:00Z");
    const now = new Date("2024-01-15T12:00:30Z");
    // Every hour at minute 0
    expect(shouldRunSync("0 * * * *", lastRun, now)).toBe(false);
  });
  // An exception in the parser counts as "not due", so a broken upgrade would
  // silently stop every scheduled sync: check both sides of the exact due time.
  it.each([
    ["*/15 * * * *", "2026-12-01T12:00:00Z", "2026-12-01T12:15:00Z"],
    ["0 3 * * *", "2026-12-01T03:00:00Z", "2026-12-02T03:00:00Z"],
    ["0 2 */3 * *", "2026-12-01T02:00:00Z", "2026-12-04T02:00:00Z"],
    ["0 0 * * 0", "2026-12-01T12:00:00Z", "2026-12-06T00:00:00Z"],
    ["0 0 1 * *", "2026-12-01T00:00:00Z", "2027-01-01T00:00:00Z"],
    // UTC, not local time: Europe changes its clocks on this night.
    ["30 2 * * *", "2026-03-28T02:30:00Z", "2026-03-29T02:30:00Z"],
  ])("runs %s after %s from exactly %s", (cron, lastRun, due) => {
    const consoleSpy = jest.spyOn(console, "error").mockImplementation(() => {});
    const dueTime = new Date(due);
    const justBefore = new Date(dueTime.getTime() - 1);
    expect(shouldRunSync(cron, new Date(lastRun), justBefore)).toBe(false);
    expect(shouldRunSync(cron, new Date(lastRun), dueTime)).toBe(true);
    expect(consoleSpy).not.toHaveBeenCalled();
    consoleSpy.mockRestore();
  });
  it("returns false for invalid cron expression", () => {
    const consoleSpy = jest.spyOn(console, "error").mockImplementation(() => {});
    const lastRun = new Date();
    const now = new Date();
    expect(shouldRunSync("invalid", lastRun, now)).toBe(false);
    consoleSpy.mockRestore();
  });
});
