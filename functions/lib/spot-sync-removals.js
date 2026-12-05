/**
 * Finds spots that disappeared from their source, also when the sync took
 * several invocations.
 *
 * Every spot a sync handles gets a new externalSyncLastSeenAt, so the spots
 * seen in earlier invocations are those seen since the run started. A resumed
 * sync continues by position in the list, so that only holds when the list is
 * still the same: otherwise spots could have been passed over.
 */

const crypto = require("crypto");

/**
 * @param {*} timestamp
 * @return {number|null}
 */
function timestampMs(timestamp) {
  return timestamp && typeof timestamp.toDate === "function" ?
    timestamp.toDate().getTime() :
    null;
}

/**
 * Identifies the list of placemarks, including its order.
 * @param {Array<Object>} placemarks
 * @return {string}
 */
function placemarksFingerprint(placemarks) {
  const hash = crypto.createHash("sha256");
  for (const placemark of placemarks) {
    const coordinates = placemark.coordinates || {};
    hash.update(JSON.stringify([
      placemark.externalId || null,
      placemark.name || null,
      coordinates.latitude,
      coordinates.longitude,
      placemark.address || null,
    ]));
    hash.update("\n");
  }
  return hash.digest("hex");
}

/**
 * Start of a resumed run, if its earlier invocations went through the same
 * list.
 * @param {Object|null} runData Resumed syncRuns document
 * @param {string} fingerprint Of the current placemarks
 * @return {number|null} Milliseconds since epoch
 */
function comparableRunStartMs(runData, fingerprint) {
  if (!runData || runData.placemarksFingerprint !== fingerprint) return null;
  return timestampMs(runData.startedAt);
}

/**
 * Spots that the sync didn't come across and that aren't labeled as removed.
 * @param {Array<FirebaseFirestore.DocumentSnapshot>} spotDocs
 * @param {Set<string>} processedSpotIds Handled in this invocation
 * @param {number|null} runStartMs Start of the run when it was resumed
 * @return {Array<FirebaseFirestore.DocumentSnapshot>}
 */
function findRemovedSpots(spotDocs, processedSpotIds, runStartMs = null) {
  return spotDocs.filter((doc) => {
    if (processedSpotIds.has(doc.id)) return false;
    const spot = doc.data() || {};
    if (spot.spotSourceRemoved === true) return false;
    if (runStartMs === null) return true;
    const lastSeenMs = timestampMs(spot.externalSyncLastSeenAt);
    return lastSeenMs === null || lastSeenMs < runStartMs;
  });
}

module.exports = {
  placemarksFingerprint,
  comparableRunStartMs,
  findRemovedSpots,
};
