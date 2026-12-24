/**
 * Private drafts written by API clients (/api/v1/event-drafts, spot-drafts and
 * MCP).
 *
 * A draft lands in `users/{uid}/drafts` of the user the key is linked to, who
 * finishes and submits it in the app. Nothing here can publish anything. A key
 * sees only the drafts it created itself.
 */

const crypto = require("crypto");
const {grantsOfApiClient, linkedUserIdOf} = require("./api-grants");
const {invalid, isoOrNull} = require("./draft-fields");
const {MAX_PHOTO_BYTES, PHOTO_TYPES, preparePhoto} = require("./draft-photo");
const {EVENT_DRAFT} = require("./event-draft");
const {SPOT_DRAFT} = require("./spot-draft");
const {SpotApiError, requireApiGrant} = require("./spot-api");

/** By the `kind` stored in a draft. */
const KINDS = Object.freeze({event: EVENT_DRAFT, spot: SPOT_DRAFT});
const MAX_OPEN_DRAFTS = 50;
const MAX_KEY = 200;
const UPLOAD_URL = "https://parkour.spot/api/v1/draft-photo-uploads/";
/** Pending upload links by token hash. A Firestore TTL policy clears them. */
const UPLOADS_COLLECTION = "draftPhotoUploads";
const UPLOAD_LINK_MS = 10 * 60 * 1000;
/** As in the app, see EventReportService.maxSuggestedPhotos. */
const MAX_PHOTOS = 20;

/**
 * @param {Object} deps
 * @param {FirebaseFirestore.Firestore} deps.db
 * @param {Object} deps.FieldValue
 * @param {Object} deps.bucket Storage bucket
 * @return {Object}
 */
function createDraftApi({db, FieldValue, bucket}) {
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
   * The kind of a draft this key made.
   * @param {Object} snap
   * @param {Object} client
   * @return {string|null}
   */
  function ownKind(snap, client) {
    const data = snap.exists ? snap.data() || {} : {};
    return data.createdByApiClientId === client.clientId &&
      Object.hasOwn(KINDS, data.kind) ? data.kind : null;
  }

  /**
   * @param {string} kind
   * @param {Object} snap
   * @return {Object}
   */
  function serialize(kind, snap) {
    return KINDS[kind].serialize(snap.id, snap.data() || {});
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
   * @param {string} kind
   * @param {Object} client
   * @param {*} input
   * @param {*} idempotencyKey
   * @return {Promise<{draft: Object, created: boolean}>}
   */
  async function createDraft(kind, client, input, idempotencyKey) {
    const drafts = draftsOf(client);
    const key = typeof idempotencyKey === "string" ? idempotencyKey.trim() : "";
    if (!key || key.length > MAX_KEY) {
      throw invalid(
          `An idempotency key of 1 to ${MAX_KEY} characters is required`,
      );
    }
    const fields = KINDS[kind].parse(input);
    await KINDS[kind].check(db, fields);

    // Event draft keys are stored as given, from before other kinds existed.
    const keyInput = kind === "event" ? key : `${kind}\n${key}`;
    const keyRef = db.collection("apiClients").doc(client.clientId)
        .collection("draftKeys")
        .doc(crypto.createHash("sha256").update(keyInput).digest("hex"));
    const userRef = db.collection("users").doc(client.linkedUserId);
    const newRef = drafts.doc();

    const result = await db.runTransaction(async (tx) => {
      const keySnap = await tx.get(keyRef);
      if (keySnap.exists) {
        const existing = await tx.get(drafts.doc(keySnap.data().draftId));
        if (ownKind(existing, client) !== kind) {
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
        kind,
        ...KINDS[kind].emptyFields,
        photoPaths: [],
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
    return {draft: serialize(kind, snap), created: result.created};
  }

  /**
   * Changes only the given fields; null clears one.
   * @param {string} kind
   * @param {Object} client
   * @param {*} draftId
   * @param {*} input
   * @return {Promise<Object>}
   */
  async function updateDraft(kind, client, draftId, input) {
    const ref = draftRef(client, draftId);
    const fields = KINDS[kind].parse(input);
    if (Object.keys(fields).length === 0) {
      throw invalid("Give at least one field to change");
    }
    await KINDS[kind].check(db, fields);
    const update = {updatedAt: FieldValue.serverTimestamp()};
    for (const [name, value] of Object.entries(fields)) {
      update[name] = value === null ? FieldValue.delete() : value;
    }
    await db.runTransaction(async (tx) => {
      if (ownKind(await tx.get(ref), client) !== kind) {
        throw new SpotApiError(404, "Draft not found");
      }
      tx.update(ref, update);
    });
    return getDraft(kind, client, draftId);
  }

  /**
   * @param {string} kind
   * @param {Object} client
   * @param {*} draftId
   * @return {Promise<Object>}
   */
  async function getDraft(kind, client, draftId) {
    const snap = await draftRef(client, draftId).get();
    if (ownKind(snap, client) !== kind) {
      throw new SpotApiError(404, "Draft not found");
    }
    return serialize(kind, snap);
  }

  /**
   * @param {string} kind
   * @param {Object} client
   * @return {Promise<{drafts: Object[], totalCount: number}>} Newest change
   *   first. The cap on open drafts keeps this to one page.
   */
  async function listDrafts(kind, client) {
    const snapshot = await draftsOf(client)
        .where("createdByApiClientId", "==", client.clientId)
        .limit(MAX_OPEN_DRAFTS)
        .get();
    const drafts = snapshot.docs
        .filter((snap) => ownKind(snap, client) === kind)
        .map((snap) => serialize(kind, snap))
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
   * Which kind a draft is, when the caller has only its id. The key needs the
   * grant for that kind.
   * @param {Object} client
   * @param {Object} snap
   * @return {string}
   */
  function grantedKind(client, snap) {
    const kind = ownKind(snap, client);
    if (!kind) throw new SpotApiError(404, "Draft not found");
    requireApiGrant(client.grants, KINDS[kind].grant);
    return kind;
  }

  /**
   * Stores a photo and adds it to the draft. The file is named after its
   * content, so sending the same photo again changes nothing.
   * @param {string} kind
   * @param {Object} client
   * @param {*} draftId
   * @param {*} bytes Raw request body
   * @param {Object=} uploadRef Upload link to use up together with adding the
   *   photo, so that a link adds one photo at most
   * @return {Promise<Object>} The draft
   */
  async function addPhoto(kind, client, draftId, bytes, uploadRef) {
    const ref = draftRef(client, draftId);
    const before = await ref.get();
    if (ownKind(before, client) !== kind) {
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
        if (ownKind(snap, client) !== kind) {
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
    return getDraft(kind, client, ref.id);
  }

  /**
   * @param {string} kind
   * @param {Object} client
   * @param {*} draftId
   * @param {*} bytes Raw request body
   * @return {Promise<Object>} The draft
   */
  async function addDraftPhoto(kind, client, draftId, bytes) {
    return addPhoto(kind, client, draftId, bytes);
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
    grantedKind(client, snap);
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
    const client = {
      clientId: upload.clientId,
      grants: grantsOfApiClient(stored),
      linkedUserId: linkedUserIdOf(stored),
    };
    const kind =
      grantedKind(client, await draftRef(client, upload.draftId).get());
    const draft =
      await addPhoto(kind, client, upload.draftId, bytes, uploadRef);
    return {
      clientId: upload.clientId,
      result: {draftId: draft.id, photoCount: draft.photoCount},
    };
  }

  return {
    addDraftPhoto,
    createDraft,
    createDraftPhotoUpload,
    getDraft,
    listDrafts,
    receiveDraftPhotoUpload,
    updateDraft,
  };
}

module.exports = {
  MAX_OPEN_DRAFTS,
  MAX_PHOTOS,
  createDraftApi,
};
