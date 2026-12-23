/**
 * Event drafts written by API clients (/api/v1/event-drafts and MCP).
 *
 * A draft lands in `users/{uid}/drafts` of the user the key is linked to, who
 * finishes and submits it in the app. Nothing here can publish an event. A key
 * sees only the drafts it created itself.
 */

const crypto = require("crypto");
const {
  API_GRANT_EVENT_DRAFTS,
  grantsOfApiClient,
  linkedUserIdOf,
} = require("./api-grants");
const {MAX_PHOTO_BYTES, PHOTO_TYPES, preparePhoto} = require("./draft-photo");
const {SpotApiError, requireApiGrant} = require("./spot-api");
const {isExpandableListVisibility} = require("./event-map-pins");
const {
  dateEndToUtc,
  dateStartToUtc,
  isValidIanaTimeZone,
} = require("./event-sync");

const DRAFT_URL = "https://parkour.spot/events/add?draft=";
const UPLOAD_URL = "https://parkour.spot/api/v1/draft-photo-uploads/";
const EVENT_DRAFT_KIND = "event";
/** Pending upload links by token hash. A Firestore TTL policy clears them. */
const UPLOADS_COLLECTION = "draftPhotoUploads";
const UPLOAD_LINK_MS = 10 * 60 * 1000;
/** As in the app, see EventReportService.maxSuggestedPhotos. */
const MAX_PHOTOS = 20;
const MAX_OPEN_DRAFTS = 50;
const MAX_TITLE = 200;
const MAX_DESCRIPTION = 2000;
const MAX_URL = 2048;
const MAX_ADDRESS = 500;
const MAX_SPOTS = 50;
const MAX_LISTS = 10;
const MAX_KEY = 200;

const DRAFT_FIELDS = Object.freeze([
  "title",
  "description",
  "websiteUrl",
  "schedule",
  "location",
  "spotIds",
  "spotListIds",
]);
const WHERE_FIELDS = Object.freeze(["location", "spotIds", "spotListIds"]);

/** An ISO 8601 instant: a time zone is required, so none is guessed. */
const INSTANT =
  /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2}(\.\d+)?)?(Z|[+-]\d{2}:\d{2})$/;
const CALENDAR_DATE = /^(\d{4})-(\d{2})-(\d{2})$/;

/**
 * @param {string} message
 * @return {SpotApiError}
 */
function invalid(message) {
  return new SpotApiError(400, message);
}

/**
 * @param {*} value
 * @return {boolean}
 */
function isPlainObject(value) {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

/**
 * @param {Object} value
 * @param {string[]} known
 * @param {string} where
 */
function rejectUnknownFields(value, known, where) {
  const unknown = Object.keys(value).filter((key) => !known.includes(key));
  if (unknown.length > 0) {
    throw invalid(`Unknown ${where} fields: ${unknown.join(", ")}`);
  }
}

/**
 * @param {*} value
 * @param {string} name
 * @param {number} max
 * @return {string|null} Null clears the field.
 */
function parseText(value, name, max) {
  if (value === null) return null;
  if (typeof value !== "string") throw invalid(`${name} must be a string`);
  const trimmed = value.trim();
  if (trimmed.length > max) {
    throw invalid(`${name} must be at most ${max} characters`);
  }
  return trimmed || null;
}

/**
 * @param {*} value
 * @return {string|null}
 */
function parseWebsiteUrl(value) {
  const text = parseText(value, "websiteUrl", MAX_URL);
  if (text === null) return null;
  let url;
  try {
    url = new URL(text);
  } catch {
    url = null;
  }
  if (!url || !["http:", "https:"].includes(url.protocol)) {
    throw invalid("websiteUrl must be an http(s) URL");
  }
  return text;
}

/**
 * @param {*} value
 * @param {string} name
 * @param {number} max
 * @return {string[]}
 */
function parseIds(value, name, max) {
  if (value === null) return [];
  if (!Array.isArray(value)) throw invalid(`${name} must be an array`);
  const ids = value.map((id) => typeof id === "string" ? id.trim() : "");
  if (ids.some((id) => !id || id.includes("/"))) {
    throw invalid(`${name} must hold document ids`);
  }
  const unique = [...new Set(ids)];
  if (unique.length > max) throw invalid(`${name} takes at most ${max} ids`);
  return unique;
}

/**
 * @param {*} value
 * @param {string} name
 * @return {number[]} Year, month and day
 */
function parseCalendarDate(value, name) {
  const match = typeof value === "string" ? CALENDAR_DATE.exec(value) : null;
  const parts = match ? match.slice(1).map(Number) : null;
  if (parts) {
    const date = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2]));
    if (date.toISOString().slice(0, 10) === value) return parts;
  }
  throw invalid(`${name} must be a date like 2027-05-30 for an all-day event`);
}

/**
 * @param {*} value
 * @param {string} name
 * @return {Date}
 */
function parseInstant(value, name) {
  const date = typeof value === "string" && INSTANT.test(value) ?
    new Date(value) :
    null;
  if (!date || Number.isNaN(date.getTime())) {
    throw invalid(
        `${name} must be a date and time with offset, ` +
        "like 2027-05-30T14:00:00+02:00",
    );
  }
  return date;
}

/**
 * The schedule is replaced as a whole, so its parts always belong together.
 * All-day events are stored from local midnight to the end of the last day, as
 * the app does.
 * @param {*} value
 * @return {Object}
 */
function parseSchedule(value) {
  const cleared =
    {startAt: null, endAt: null, isDateOnly: false, timeZone: null};
  if (value === null) return cleared;
  if (!isPlainObject(value)) throw invalid("schedule must be an object");
  rejectUnknownFields(
      value, ["startAt", "endAt", "isDateOnly", "timeZone"], "schedule",
  );
  if (value.isDateOnly !== undefined && typeof value.isDateOnly !== "boolean") {
    throw invalid("schedule.isDateOnly must be true or false");
  }
  const isDateOnly = value.isDateOnly === true;
  const timeZone = value.timeZone === undefined || value.timeZone === null ?
    null :
    value.timeZone;
  if (timeZone !== null &&
      (typeof timeZone !== "string" || !isValidIanaTimeZone(timeZone))) {
    throw invalid("schedule.timeZone must be an IANA name like Europe/Paris");
  }
  const hasEnd = value.endAt !== undefined && value.endAt !== null;
  let startAt;
  let endAt = null;
  if (isDateOnly) {
    if (!timeZone) {
      throw invalid("schedule.timeZone is required for an all-day event");
    }
    const start = parseCalendarDate(value.startAt, "schedule.startAt");
    const end = hasEnd ?
      parseCalendarDate(value.endAt, "schedule.endAt") :
      start;
    startAt = new Date(dateStartToUtc(...start, timeZone));
    endAt = new Date(dateEndToUtc(...end, timeZone));
  } else {
    startAt = parseInstant(value.startAt, "schedule.startAt");
    if (hasEnd) endAt = parseInstant(value.endAt, "schedule.endAt");
  }
  if (endAt && endAt < startAt) {
    throw invalid("schedule.endAt must not be before schedule.startAt");
  }
  return {startAt, endAt, isDateOnly, timeZone};
}

/**
 * City and country are cleared: the app looks them up for the new pin.
 * @param {*} value
 * @return {Object}
 */
function parseLocation(value) {
  const fields = {
    latitude: null,
    longitude: null,
    address: null,
    city: null,
    countryCode: null,
    // An address typed in the app that was not looked up yet.
    addressQuery: null,
  };
  if (value === null) return fields;
  if (!isPlainObject(value)) throw invalid("location must be an object");
  rejectUnknownFields(
      value, ["latitude", "longitude", "address"], "location",
  );
  const {latitude, longitude} = value;
  if (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
      !Number.isFinite(longitude) || Math.abs(longitude) > 180) {
    throw invalid("location needs a valid latitude and longitude");
  }
  const address = value.address === undefined ?
    null :
    parseText(value.address, "location.address", MAX_ADDRESS);
  return {...fields, latitude, longitude, address};
}

/**
 * Turns API input into stored draft fields. Only given fields are returned;
 * null means the field is removed. An event has one kind of location, so
 * setting one clears the other two.
 * @param {*} input
 * @return {Object}
 */
function parseDraftFields(input) {
  if (!isPlainObject(input)) throw invalid("A JSON object is required");
  rejectUnknownFields(input, DRAFT_FIELDS, "draft");
  const given = (name) => input[name] !== undefined;
  const isSet = (name) => given(name) && input[name] !== null &&
    !(Array.isArray(input[name]) && input[name].length === 0);
  const where = WHERE_FIELDS.filter(isSet);
  if (where.length > 1) {
    throw invalid("Give only one of location, spotIds or spotListIds");
  }

  const fields = {};
  if (given("title")) {
    fields.title = parseText(input.title, "title", MAX_TITLE);
  }
  if (given("description")) {
    fields.description =
      parseText(input.description, "description", MAX_DESCRIPTION);
  }
  if (given("websiteUrl")) {
    fields.websiteUrl = parseWebsiteUrl(input.websiteUrl);
  }
  if (given("schedule")) Object.assign(fields, parseSchedule(input.schedule));
  if (given("location") || where.length > 0) {
    Object.assign(fields, parseLocation(
      where[0] === "location" ? input.location : null,
    ));
  }
  if (given("spotIds") || where.length > 0) {
    fields.spotIds = parseIds(
      given("spotIds") ? input.spotIds : null,
      "spotIds",
      MAX_SPOTS,
    );
  }
  if (given("spotListIds") || where.length > 0) {
    fields.spotListIds = parseIds(
      given("spotListIds") ? input.spotListIds : null,
      "spotListIds",
      MAX_LISTS,
    );
  }
  return fields;
}

/**
 * @param {*} value
 * @return {string|null}
 */
function isoOrNull(value) {
  if (value instanceof Date) return value.toISOString();
  return value && typeof value.toDate === "function" ?
    value.toDate().toISOString() :
    null;
}

/**
 * @param {string} id
 * @param {Object} data
 * @return {Object}
 */
function serializeEventDraft(id, data) {
  const spotIds = Array.isArray(data.spotIds) ? data.spotIds : [];
  const spotListIds = Array.isArray(data.spotListIds) ? data.spotListIds : [];
  const hasPin = Number.isFinite(data.latitude) &&
    Number.isFinite(data.longitude);
  const missing = [];
  if (!data.title) missing.push("title");
  if (!data.startAt) missing.push("schedule");
  if (!hasPin && spotIds.length === 0 && spotListIds.length === 0) {
    missing.push("location");
  }
  return {
    id,
    url: DRAFT_URL + encodeURIComponent(id),
    title: data.title || null,
    description: data.description || null,
    websiteUrl: data.websiteUrl || null,
    startAt: isoOrNull(data.startAt),
    endAt: isoOrNull(data.endAt),
    isDateOnly: data.isDateOnly === true,
    timeZone: data.timeZone || null,
    location: hasPin ? {
      latitude: data.latitude,
      longitude: data.longitude,
      address: data.address || null,
    } : null,
    spotIds,
    spotListIds,
    photoCount: Array.isArray(data.photoPaths) ? data.photoPaths.length : 0,
    missing,
    createdAt: isoOrNull(data.createdAt),
    updatedAt: isoOrNull(data.updatedAt),
  };
}

/**
 * @param {Object} deps
 * @param {FirebaseFirestore.Firestore} deps.db
 * @param {Object} deps.FieldValue
 * @param {Object} deps.bucket Storage bucket
 * @return {Object}
 */
function createEventDraftApi({db, FieldValue, bucket}) {
  /**
   * @param {Object} client Authenticated API client
   * @return {Object} The linked user's drafts collection
   */
  function draftsOf(client) {
    if (!client || !client.linkedUserId) {
      throw new SpotApiError(403, "This API key is not linked to a user");
    }
    return db.collection("users").doc(client.linkedUserId).collection("drafts");
  }

  /**
   * @param {Object} fields
   * @return {Promise<void>}
   */
  async function checkLinkedDocuments(fields) {
    const check = async (ids, collection, label, isUsable) => {
      if (!ids || ids.length === 0) return;
      const refs = ids.map((id) => db.collection(collection).doc(id));
      const snaps = await db.getAll(...refs);
      const missing = snaps
          .filter((snap) => !snap.exists || !isUsable(snap.data() || {}))
          .map((snap) => snap.id);
      if (missing.length > 0) {
        throw invalid(`Unknown ${label}: ${missing.join(", ")}`);
      }
    };
    await check(fields.spotIds, "spots", "spotIds",
        (spot) => spot.hidden !== true);
    await check(fields.spotListIds, "spotLists", "spotListIds",
        (list) => isExpandableListVisibility(list.visibility));
  }

  /**
   * @param {Object} snap
   * @param {Object} client
   * @return {boolean}
   */
  function isOwnEventDraft(snap, client) {
    const data = snap.exists ? snap.data() || {} : {};
    return data.kind === EVENT_DRAFT_KIND &&
      data.createdByApiClientId === client.clientId;
  }

  /**
   * @param {Object} client
   * @param {*} draftId
   * @return {Object}
   */
  function draftRef(client, draftId) {
    const drafts = draftsOf(client);
    const id = typeof draftId === "string" ? draftId.trim() : "";
    if (!id || id.includes("/")) throw invalid("draftId is required");
    return drafts.doc(id);
  }

  /**
   * Repeating a call with the same key returns the first draft instead of
   * making another. Once that draft was submitted or deleted, the key stays
   * used, so a late retry cannot bring it back.
   * @param {Object} client
   * @param {*} input
   * @param {*} idempotencyKey
   * @return {Promise<{draft: Object, created: boolean}>}
   */
  async function createEventDraft(client, input, idempotencyKey) {
    const drafts = draftsOf(client);
    const key = typeof idempotencyKey === "string" ? idempotencyKey.trim() : "";
    if (!key || key.length > MAX_KEY) {
      throw invalid(
          `An idempotency key of 1 to ${MAX_KEY} characters is required`,
      );
    }
    const fields = parseDraftFields(input);
    await checkLinkedDocuments(fields);

    const keyRef = db.collection("apiClients").doc(client.clientId)
        .collection("draftKeys")
        .doc(crypto.createHash("sha256").update(key).digest("hex"));
    const userRef = db.collection("users").doc(client.linkedUserId);
    const newRef = drafts.doc();

    const result = await db.runTransaction(async (tx) => {
      const keySnap = await tx.get(keyRef);
      if (keySnap.exists) {
        const existing = await tx.get(drafts.doc(keySnap.data().draftId));
        if (!isOwnEventDraft(existing, client)) {
          throw new SpotApiError(
              409, "The draft made with this idempotency key no longer exists",
          );
        }
        return {ref: existing.ref, created: false};
      }
      const userSnap = await tx.get(userRef);
      if (!userSnap.exists) {
        throw new SpotApiError(403, "This API key is not linked to a user");
      }
      const open = await tx.get(drafts
          .where("createdByApiClientId", "==", client.clientId)
          .limit(MAX_OPEN_DRAFTS));
      if (open.size >= MAX_OPEN_DRAFTS) {
        throw new SpotApiError(
            429,
            `At most ${MAX_OPEN_DRAFTS} open drafts per API key. ` +
            "Submit or delete some in the app first",
        );
      }
      const data = {
        kind: EVENT_DRAFT_KIND,
        spotIds: [],
        spotListIds: [],
        photoPaths: [],
        isDateOnly: false,
        createdByApiClientId: client.clientId,
        createdByApiClientName: client.name || null,
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      };
      for (const [name, value] of Object.entries(fields)) {
        if (value !== null) data[name] = value;
      }
      tx.set(newRef, data);
      tx.set(keyRef, {
        draftId: newRef.id,
        createdAt: FieldValue.serverTimestamp(),
      });
      return {ref: newRef, created: true};
    });
    const snap = await result.ref.get();
    return {
      draft: serializeEventDraft(snap.id, snap.data() || {}),
      created: result.created,
    };
  }

  /**
   * Changes only the given fields; null clears one.
   * @param {Object} client
   * @param {*} draftId
   * @param {*} input
   * @return {Promise<Object>}
   */
  async function updateEventDraft(client, draftId, input) {
    const ref = draftRef(client, draftId);
    const fields = parseDraftFields(input);
    if (Object.keys(fields).length === 0) {
      throw invalid("Give at least one field to change");
    }
    await checkLinkedDocuments(fields);
    const update = {updatedAt: FieldValue.serverTimestamp()};
    for (const [name, value] of Object.entries(fields)) {
      update[name] = value === null ? FieldValue.delete() : value;
    }
    await db.runTransaction(async (tx) => {
      if (!isOwnEventDraft(await tx.get(ref), client)) {
        throw new SpotApiError(404, "Draft not found");
      }
      tx.update(ref, update);
    });
    return getEventDraft(client, draftId);
  }

  /**
   * @param {Object} client
   * @param {*} draftId
   * @return {Promise<Object>}
   */
  async function getEventDraft(client, draftId) {
    const snap = await draftRef(client, draftId).get();
    if (!isOwnEventDraft(snap, client)) {
      throw new SpotApiError(404, "Draft not found");
    }
    return serializeEventDraft(snap.id, snap.data() || {});
  }

  /**
   * @param {Object} client
   * @return {Promise<{drafts: Object[], totalCount: number}>} Newest change
   *   first. The cap on open drafts keeps this to one page.
   */
  async function listEventDrafts(client) {
    const snapshot = await draftsOf(client)
        .where("createdByApiClientId", "==", client.clientId)
        .limit(MAX_OPEN_DRAFTS)
        .get();
    const drafts = snapshot.docs
        .filter((snap) => isOwnEventDraft(snap, client))
        .map((snap) => serializeEventDraft(snap.id, snap.data() || {}))
        .sort((a, b) => (b.updatedAt || "").localeCompare(a.updatedAt || ""));
    return {drafts, totalCount: drafts.length};
  }

  /**
   * @param {Object} data Draft
   * @return {string[]}
   */
  function photoPathsWithRoom(data) {
    const paths = Array.isArray(data.photoPaths) ? data.photoPaths : [];
    if (paths.length >= MAX_PHOTOS) {
      throw new SpotApiError(
          409, `A draft can have at most ${MAX_PHOTOS} photos`,
      );
    }
    return paths;
  }

  /**
   * Stores a photo and adds it to the draft. The file is named after its
   * content, so sending the same photo again changes nothing.
   * @param {Object} client
   * @param {*} draftId
   * @param {*} bytes Raw request body
   * @param {Object=} uploadRef Upload link to use up together with adding the
   *   photo, so that a link adds one photo at most
   * @return {Promise<Object>} The draft
   */
  async function addPhoto(client, draftId, bytes, uploadRef) {
    const ref = draftRef(client, draftId);
    const before = await ref.get();
    if (!isOwnEventDraft(before, client)) {
      throw new SpotApiError(404, "Draft not found");
    }
    const hash = Buffer.isBuffer(bytes) ?
      crypto.createHash("sha256").update(bytes).digest("hex").slice(0, 32) :
      "";
    const path = `userDrafts/${client.linkedUserId}/${ref.id}/api_${hash}`;
    const isStored = (data) => (data.photoPaths || []).includes(path);
    if (!isStored(before.data())) {
      photoPathsWithRoom(before.data());
      const jpeg = await preparePhoto(bytes);
      await bucket.file(path).save(jpeg, {
        resumable: false,
        metadata: {
          contentType: "image/jpeg",
          cacheControl: "private, max-age=0",
        },
      });
    }

    let isDraftGone = false;
    try {
      await db.runTransaction(async (tx) => {
        isDraftGone = false;
        const snap = await tx.get(ref);
        const upload = uploadRef ? await tx.get(uploadRef) : null;
        if (!isOwnEventDraft(snap, client)) {
          isDraftGone = true;
          throw new SpotApiError(404, "Draft not found");
        }
        if (upload && !upload.exists) throw uploadLinkGone();
        if (!isStored(snap.data())) {
          tx.update(ref, {
            photoPaths: [...photoPathsWithRoom(snap.data()), path],
            updatedAt: FieldValue.serverTimestamp(),
          });
        }
        if (uploadRef) tx.delete(uploadRef);
      });
    } catch (error) {
      // The files of a draft go when it is deleted, but this one came after.
      // Any other leftover goes with the draft.
      if (isDraftGone) {
        await bucket.file(path).delete({ignoreNotFound: true});
      }
      throw error;
    }
    return getEventDraft(client, ref.id);
  }

  /**
   * @param {Object} client
   * @param {*} draftId
   * @param {*} bytes Raw request body
   * @return {Promise<Object>} The draft
   */
  async function addEventDraftPhoto(client, draftId, bytes) {
    return addPhoto(client, draftId, bytes);
  }

  /** @return {SpotApiError} */
  function uploadLinkGone() {
    return new SpotApiError(
        410, "This upload link was used or has expired. Ask for a new one",
    );
  }

  /**
   * A link that takes one photo for one draft without an API key, so that an
   * AI client can send the file outside the conversation.
   * @param {Object} client
   * @param {*} draftId
   * @return {Promise<Object>}
   */
  async function createDraftPhotoUpload(client, draftId) {
    const ref = draftRef(client, draftId);
    const snap = await ref.get();
    if (!isOwnEventDraft(snap, client)) {
      throw new SpotApiError(404, "Draft not found");
    }
    photoPathsWithRoom(snap.data());
    const token = crypto.randomBytes(32).toString("base64url");
    const expiresAt = new Date(Date.now() + UPLOAD_LINK_MS);
    await uploadDocOf(token).set({
      clientId: client.clientId,
      draftId: ref.id,
      expiresAt,
    });
    const uploadUrl = UPLOAD_URL + token;
    return {
      uploadUrl,
      method: "POST",
      expiresAt: expiresAt.toISOString(),
      maxBytes: MAX_PHOTO_BYTES,
      contentTypes: PHOTO_TYPES,
      example:
        "curl --fail-with-body --data-binary @photo.jpg " +
        // Without "Expect:", curl waits for a go-ahead before sending a large
        // file, which not every proxy passes on.
        `-H "Content-Type: image/jpeg" -H "Expect:" "${uploadUrl}"`,
    };
  }

  /**
   * @param {string} token
   * @return {Object} Document of an upload link; the token is stored hashed
   */
  function uploadDocOf(token) {
    return db.collection(UPLOADS_COLLECTION)
        .doc(crypto.createHash("sha256").update(token).digest("hex"));
  }

  /**
   * Takes the photo sent to an upload link. A refused photo leaves the link
   * usable. The key must still be active, granted and linked.
   * @param {string} token
   * @param {*} bytes Raw request body
   * @return {Promise<{clientId: string, result: Object}>}
   */
  async function receiveDraftPhotoUpload(token, bytes) {
    const uploadRef = uploadDocOf(token);
    const upload = (await uploadRef.get()).data();
    const expiresAt = upload && upload.expiresAt;
    if (!expiresAt ||
        new Date(isoOrNull(expiresAt)).getTime() <= Date.now()) {
      throw uploadLinkGone();
    }
    const clientSnap = await db.collection("apiClients")
        .doc(upload.clientId).get();
    const stored = clientSnap.data();
    if (!stored || stored.active !== true) throw uploadLinkGone();
    requireApiGrant(grantsOfApiClient(stored), API_GRANT_EVENT_DRAFTS);
    const client = {
      clientId: upload.clientId,
      linkedUserId: linkedUserIdOf(stored),
    };
    const draft = await addPhoto(client, upload.draftId, bytes, uploadRef);
    return {
      clientId: upload.clientId,
      result: {draftId: draft.id, photoCount: draft.photoCount},
    };
  }

  return {
    addEventDraftPhoto,
    createDraftPhotoUpload,
    createEventDraft,
    getEventDraft,
    listEventDrafts,
    receiveDraftPhotoUpload,
    updateEventDraft,
  };
}

module.exports = {
  MAX_OPEN_DRAFTS,
  MAX_PHOTOS,
  createEventDraftApi,
  parseDraftFields,
  serializeEventDraft,
};
