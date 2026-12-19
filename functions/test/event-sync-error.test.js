const {describeEventSyncError} = require("../lib/event-sync-error");

const rateLimited = Object.assign(
    new Error("Failed fetching ICS (HTTP 429)"), {statusCode: 429});
const icsUrl = "https://calendar.google.com/calendar/ical/x/public/basic.ics";

describe("describeEventSyncError", () => {
  test("names the rate-limiting host and the automatic retry", () => {
    expect(describeEventSyncError(rateLimited, {
      icsUrl, autoSyncEnabled: true, syncSchedule: "0 1 * * *",
    })).toEqual({
      code: "resource-exhausted",
      message: "calendar.google.com is rate-limiting us (HTTP 429). " +
        "Auto-sync will retry later.",
    });
  });

  test("does not promise a retry without auto-sync", () => {
    const {message} = describeEventSyncError(rateLimited, {
      icsUrl, autoSyncEnabled: false, syncSchedule: "0 1 * * *",
    });
    expect(message).toMatch(/Try again later\.$/);
  });

  test("copes with a missing feed URL", () => {
    expect(describeEventSyncError(rateLimited).message)
        .toMatch(/^The feed's server is rate-limiting us/);
  });

  test("passes on the reason of other failures", () => {
    expect(describeEventSyncError(new Error("Failed fetching ICS (HTTP 403)")))
        .toEqual({
          code: "internal",
          message: "Failed to sync event source: " +
            "Failed fetching ICS (HTTP 403)",
        });
  });
});
