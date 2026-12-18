/**
 * Fills in the time zone of imported timed events that arrive without one,
 * e.g. ICS events whose DTSTART is in UTC. The zone comes from the event's
 * location, the same way the app picks one when an event's location is set;
 * only events without any location fall back to the source's default zone.
 *
 * All-day events are left alone: their stored start and end depend on the
 * zone, so their parsers already settle it.
 */

const {
  EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT,
  hasExternalEventAddressChanged,
  normalizeEventSyncSourceDefaultTimeZone,
  normalizeImportedTimeZone,
} = require("./event-sync");

/** @type {"location"} */
const EVENT_TIME_ZONE_SOURCE_LOCATION = "location";

/**
 * @param {*} latitude
 * @param {*} longitude
 * @return {{latitude: number, longitude: number}|null}
 */
function toCoordinates(latitude, longitude) {
  if (latitude == null || longitude == null) return null;
  const lat = Number(latitude);
  const lng = Number(longitude);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
  if (lat === 0 && lng === 0) return null;
  return {latitude: lat, longitude: lng};
}

/**
 * @param {Object} event
 * @return {boolean}
 */
function needsLocationTimeZone(event) {
  if (!event || event.isDateOnly === true) return false;
  return !normalizeImportedTimeZone(event.timeZone);
}

/**
 * Finds where a parsed event takes place: its own coordinates, else those
 * already stored for it (while its address is unchanged), else its geocoded
 * address.
 * @param {Object} event
 * @param {Object|null} existingData
 * @param {function(string): Promise<Object|null>} geocodeAddress
 * @return {Promise<{latitude: number, longitude: number}|null>}
 */
async function resolveEventCoordinates(event, existingData, geocodeAddress) {
  const own = toCoordinates(event.latitude, event.longitude);
  if (own) return own;
  if (existingData && !hasExternalEventAddressChanged(existingData, event)) {
    const stored = toCoordinates(existingData.latitude, existingData.longitude);
    if (stored) return stored;
  }
  const address = typeof event.address === "string" ?
    event.address.trim() :
    "";
  if (!address || typeof geocodeAddress !== "function") return null;
  const geocoded = await geocodeAddress(address);
  return geocoded ? toCoordinates(geocoded.latitude, geocoded.longitude) : null;
}

/**
 * Sets timeZone and timeZoneSource on parsed timed events that have none.
 * Mutates the events in place.
 *
 * @param {Array<Object>} parsedEvents
 * @param {{
 *   getExistingData?: function(Object): (Object|null|undefined),
 *   geocodeAddress?: function(string): Promise<Object|null>,
 *   lookupTimeZone?: function(number, number): Promise<string|null>,
 *   sourceDefaultTimeZone?: string|null,
 *   warn?: function(string, Object=): void,
 * }} options
 * @return {Promise<{fromLocation: number, reused: number,
 *   fromSourceDefault: number, unresolved: number}>}
 */
async function resolveTimedEventTimeZonesFromLocation(
    parsedEvents,
    options = {},
) {
  const getExistingData = typeof options.getExistingData === "function" ?
    options.getExistingData :
    () => null;
  const lookupTimeZone = options.lookupTimeZone;
  const warn = typeof options.warn === "function" ? options.warn : () => {};
  const sourceTimeZone =
    normalizeEventSyncSourceDefaultTimeZone(options.sourceDefaultTimeZone);
  /** @type {Map<string, Promise<string|null>>} */
  const cache = new Map();

  const lookup = (coordinates) => {
    const key = `${coordinates.latitude.toFixed(4)},` +
      `${coordinates.longitude.toFixed(4)}`;
    if (!cache.has(key)) {
      cache.set(key, (async () => {
        try {
          const zone = normalizeImportedTimeZone(
              await lookupTimeZone(coordinates.latitude, coordinates.longitude),
          );
          if (!zone) warn("locationTimeZone.unavailable", {key});
          return zone;
        } catch (error) {
          warn("locationTimeZone.lookupFailed", {
            key,
            error: error && error.message ? error.message : String(error),
          });
          return null;
        }
      })());
    }
    return cache.get(key);
  };

  const stats = {fromLocation: 0, reused: 0, fromSourceDefault: 0,
    unresolved: 0};
  for (const event of parsedEvents) {
    if (!needsLocationTimeZone(event)) continue;
    const existingData = getExistingData(event) || null;

    // An earlier sync already looked this place up: keep its answer rather
    // than paying for the same lookup on every run.
    const storedZone = existingData &&
      existingData.timeZoneSource === EVENT_TIME_ZONE_SOURCE_LOCATION &&
      !hasExternalEventAddressChanged(existingData, event) &&
      !toCoordinates(event.latitude, event.longitude) ?
      normalizeImportedTimeZone(existingData.timeZone) :
      null;
    if (storedZone) {
      event.timeZone = storedZone;
      event.timeZoneSource = EVENT_TIME_ZONE_SOURCE_LOCATION;
      stats.reused += 1;
      continue;
    }

    let zone = null;
    if (typeof lookupTimeZone === "function") {
      let coordinates = null;
      try {
        coordinates = await resolveEventCoordinates(
            event,
            existingData,
            options.geocodeAddress,
        );
      } catch (error) {
        warn("locationTimeZone.geocodeFailed", {
          externalEventKey: event.externalEventKey,
          error: error && error.message ? error.message : String(error),
        });
      }
      if (coordinates) zone = await lookup(coordinates);
    }

    if (zone) {
      event.timeZone = zone;
      event.timeZoneSource = EVENT_TIME_ZONE_SOURCE_LOCATION;
      stats.fromLocation += 1;
    } else if (sourceTimeZone) {
      event.timeZone = sourceTimeZone;
      event.timeZoneSource = EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT;
      stats.fromSourceDefault += 1;
    } else {
      stats.unresolved += 1;
    }
  }
  return stats;
}

module.exports = {
  EVENT_TIME_ZONE_SOURCE_LOCATION,
  resolveTimedEventTimeZonesFromLocation,
};
