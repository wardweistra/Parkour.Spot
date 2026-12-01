/**
 * Picks the spot sources for the hourly auto-sync and limits how long a sync
 * may take in the function it runs in.
 */

const {shouldRunSync} = require("./sync-helpers");

const MINUTE_MS = 60 * 1000;

/**
 * Time kept free at the end of a function: enough to finish the current spot,
 * which can have many slow images, and save the progress.
 */
const WRAP_UP_MS = 10 * MINUTE_MS;

/** Time limit for callers that don't pass a deadline (1-hour functions). */
const DEFAULT_TIMEOUT_SECONDS = 3600;

const SYNC_KIND_RESUME = "resume";
const SYNC_KIND_FULL = "full";
const SYNC_KIND_LIGHT = "light";

/**
 * Moment at which a sync has to stop and save its progress.
 * @param {number} timeoutSeconds Time limit of the function
 * @param {number=} startedAtMs Start of the function
 * @return {number}
 */
function syncDeadlineMs(
    timeoutSeconds = DEFAULT_TIMEOUT_SECONDS,
    startedAtMs = Date.now(),
) {
  return startedAtMs + timeoutSeconds * 1000 - WRAP_UP_MS;
}

/**
 * @param {*} timestamp
 * @return {Date}
 */
function toDateOrEpoch(timestamp) {
  return timestamp && typeof timestamp.toDate === "function" ?
    timestamp.toDate() :
    new Date(0);
}

/**
 * Which sync a source needs now, if any.
 * @param {Object} source
 * @param {Date} now
 * @return {string|null} SYNC_KIND_*
 */
function dueSyncKind(source, now) {
  if (source.autoSyncEnabled !== true) return null;
  // An unfinished sync goes before a new one.
  if (source.syncInProgress === true) return SYNC_KIND_RESUME;
  if (
    source.fullSyncSchedule &&
    shouldRunSync(
        source.fullSyncSchedule,
        toDateOrEpoch(source.lastFullSyncAt),
        now,
    )
  ) {
    return SYNC_KIND_FULL;
  }
  if (
    source.lightSyncSchedule &&
    shouldRunSync(
        source.lightSyncSchedule,
        toDateOrEpoch(source.lastLightSyncAt),
        now,
    )
  ) {
    return SYNC_KIND_LIGHT;
  }
  return null;
}

/**
 * Tries the due sources in order until one sync succeeds (or saves partial
 * progress). A source that is locked or fails doesn't hold up the others.
 * @param {Array<FirebaseFirestore.DocumentSnapshot>} sourceDocs
 * @param {function(
 *   FirebaseFirestore.DocumentSnapshot, string
 * ): Promise<Object>} sync Gets the source and the SYNC_KIND_*
 * @param {Object} options
 * @param {number} options.deadlineMs No new source is started after this
 * @param {Date=} options.now
 * @param {function(): number=} options.clock Injectable for tests
 * @return {Promise<{result: Object|null, failures: Array<Object>}>}
 */
async function syncFirstAvailableSource(
    sourceDocs,
    sync,
    {deadlineMs, now = new Date(), clock = Date.now},
) {
  const failures = [];
  for (const doc of sourceDocs) {
    const kind = dueSyncKind(doc.data() || {}, now);
    if (!kind) continue;
    if (clock() >= deadlineMs) break;
    try {
      return {result: await sync(doc, kind), failures};
    } catch (error) {
      const sourceName = doc.data().name || doc.id;
      console.error(`Error running ${kind} sync for ${sourceName}:`, error);
      failures.push({
        sourceId: doc.id,
        sourceName,
        kind,
        error: error && error.message ? error.message : String(error),
      });
    }
  }
  return {result: null, failures};
}

module.exports = {
  MINUTE_MS,
  WRAP_UP_MS,
  SYNC_KIND_RESUME,
  SYNC_KIND_FULL,
  SYNC_KIND_LIGHT,
  syncDeadlineMs,
  dueSyncKind,
  syncFirstAvailableSource,
};
