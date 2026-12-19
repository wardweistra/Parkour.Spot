/**
 * Turns a failed event source sync into a callable error the admin can read.
 * Plain errors reach the client as just "INTERNAL".
 */

/**
 * @param {Object} source Event sync source data
 * @return {string}
 */
function feedHost(source) {
  try {
    return new URL(source.icsUrl).hostname || "The feed's server";
  } catch (error) {
    return "The feed's server";
  }
}

/**
 * @param {*} error
 * @param {Object=} source Event sync source data, when it was loaded
 * @return {{code: string, message: string}} HttpsError arguments
 */
function describeEventSyncError(error, source) {
  const data = source || {};
  if (error && error.statusCode === 429) {
    const retriesItself = data.autoSyncEnabled === true &&
      typeof data.syncSchedule === "string" &&
      data.syncSchedule.trim().length > 0;
    return {
      code: "resource-exhausted",
      message: `${feedHost(data)} is rate-limiting us (HTTP 429). ` +
        (retriesItself ?
          "Auto-sync will retry later." :
          "Try again later."),
    };
  }
  const reason = error && error.message ? error.message : String(error);
  return {
    code: "internal",
    message: `Failed to sync event source: ${reason}`,
  };
}

module.exports = {describeEventSyncError};
