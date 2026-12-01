/**
 * Decides which event sources the hourly auto-sync works on.
 *
 * Sources are tried longest-waiting first. A failing source must not keep the
 * others from their turn, so a run continues after a failure and the failed
 * source waits longer before each retry.
 */

const {shouldRunSync} = require("./sync-helpers");

const HOUR_MS = 60 * 60 * 1000;
const MAX_RETRY_DELAY_MS = 24 * HOUR_MS;

/** Runs start at slightly different seconds, so don't miss one by a hair. */
const RETRY_TOLERANCE_MS = 5 * 60 * 1000;

/**
 * No new source is started after this long; the rest waits for the next run.
 * The function itself has 30 minutes, which leaves the last source at least
 * 15.
 */
const START_BUDGET_MS = 15 * 60 * 1000;

/**
 * @param {*} timestamp Firestore Timestamp or nothing
 * @return {number} Milliseconds since epoch, 0 when unset
 */
function timestampMs(timestamp) {
  return timestamp && typeof timestamp.toDate === "function" ?
    timestamp.toDate().getTime() :
    0;
}

/**
 * Wait before retrying a source: 1, 2, 4, 8, 16 and then 24 hours.
 * @param {*} failureCount Consecutive failures
 * @return {number}
 */
function retryDelayMs(failureCount) {
  if (!Number.isInteger(failureCount) || failureCount <= 0) return 0;
  // The exponent is capped to keep the multiplication in range.
  const delay = HOUR_MS * Math.pow(2, Math.min(failureCount - 1, 10));
  return Math.min(delay, MAX_RETRY_DELAY_MS);
}

/**
 * When a source last had its turn, successful or not.
 * @param {Object} source
 * @return {number}
 */
function lastTurnMs(source) {
  return Math.max(
      timestampMs(source.lastSyncAt),
      timestampMs(source.lastSyncAttemptAt),
  );
}

/**
 * @param {Object} source Event sync source data
 * @param {Date} now
 * @return {boolean}
 */
function isEventSourceDue(source, now) {
  if (source.autoSyncEnabled !== true) return false;
  if (typeof source.syncSchedule !== "string" ||
      source.syncSchedule.trim().length === 0) {
    return false;
  }
  const lastSync = new Date(timestampMs(source.lastSyncAt));
  if (!shouldRunSync(source.syncSchedule, lastSync, now)) return false;

  const delay = retryDelayMs(source.syncFailureCount);
  if (delay === 0) return true;
  const retryAt = timestampMs(source.lastSyncAttemptAt) + delay;
  return now.getTime() >= retryAt - RETRY_TOLERANCE_MS;
}

/**
 * @param {Array<FirebaseFirestore.DocumentSnapshot>} sourceDocs
 * @param {Date} now
 * @return {Array<FirebaseFirestore.DocumentSnapshot>} Longest-waiting first
 */
function selectDueEventSources(sourceDocs, now) {
  return sourceDocs
      .filter((doc) => isEventSourceDue(doc.data() || {}, now))
      .sort((a, b) => lastTurnMs(a.data()) - lastTurnMs(b.data()));
}

/**
 * Syncs sources in order until all had their turn or the time to start is up.
 * @param {Array<FirebaseFirestore.DocumentSnapshot>} dueDocs
 * @param {function(FirebaseFirestore.DocumentSnapshot): Promise<Object>} sync
 * @param {Object=} options
 * @param {number=} options.budgetMs
 * @param {function(): number=} options.clock Injectable for tests
 * @return {Promise<{
 *   synced: Array<Object>,
 *   failures: Array<Object>,
 *   remaining: number,
 * }>}
 */
async function syncDueSources(
    dueDocs,
    sync,
    {budgetMs = START_BUDGET_MS, clock = Date.now} = {},
) {
  const startedAt = clock();
  const synced = [];
  const failures = [];
  for (const doc of dueDocs) {
    if (clock() - startedAt >= budgetMs) break;
    try {
      synced.push(await sync(doc));
    } catch (error) {
      const sourceName = doc.data().name || doc.id;
      console.error(
          `Error running scheduled event sync for ${sourceName}:`,
          error,
      );
      failures.push({
        sourceId: doc.id,
        sourceName,
        error: error && error.message ? error.message : String(error),
      });
    }
  }
  return {
    synced,
    failures,
    remaining: dueDocs.length - synced.length - failures.length,
  };
}

module.exports = {
  HOUR_MS,
  MAX_RETRY_DELAY_MS,
  START_BUDGET_MS,
  isEventSourceDue,
  retryDelayMs,
  selectDueEventSources,
  syncDueSources,
};
