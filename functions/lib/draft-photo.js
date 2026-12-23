/**
 * Photos that API clients add to event drafts: raw bytes in, a clean JPEG out.
 */

const {SpotApiError} = require("./spot-api");

const MAX_PHOTO_BYTES = 20 * 1024 * 1024;
/** Keeps a small file that unpacks to a huge image from using up memory. */
const MAX_PIXELS = 64 * 1000 * 1000;
const MAX_EDGE = 1920;
const PHOTO_TYPES = Object.freeze([
  "image/jpeg", "image/png", "image/webp", "image/gif",
]);

/**
 * Type of an image by its first bytes. Checked before decoding, so that only
 * these formats reach the decoder.
 * @param {Buffer} bytes
 * @return {string|null}
 */
function photoTypeOf(bytes) {
  if (bytes.length < 12) return null;
  if (bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
    return "image/jpeg";
  }
  if (bytes.readUInt32BE(0) === 0x89504e47) return "image/png";
  const head = bytes.toString("latin1", 0, 12);
  if (head.startsWith("GIF8")) return "image/gif";
  if (head.startsWith("RIFF") && head.endsWith("WEBP")) return "image/webp";
  if (head.startsWith("ftyp", 4)) return "image/heic";
  return null;
}

/**
 * Turned upright, scaled down and stripped of metadata such as the GPS
 * position.
 * @param {*} bytes Raw request body
 * @return {Promise<Buffer>} JPEG
 */
async function preparePhoto(bytes) {
  if (!Buffer.isBuffer(bytes) || bytes.length === 0) {
    throw new SpotApiError(
        400,
        "Send the image file itself as the request body, with its " +
        "Content-Type, like image/jpeg",
    );
  }
  if (bytes.length > MAX_PHOTO_BYTES) {
    throw new SpotApiError(413, "A photo can be at most 20 MB");
  }
  const type = photoTypeOf(bytes);
  if (type === "image/heic") {
    throw new SpotApiError(
        415, "HEIC and AVIF are not supported. Convert the photo to JPEG first",
    );
  }
  if (!PHOTO_TYPES.includes(type)) {
    throw new SpotApiError(
        415, "The body is not a JPEG, PNG, WebP or GIF image",
    );
  }
  const sharp = require("sharp");
  try {
    return await sharp(bytes, {limitInputPixels: MAX_PIXELS})
        .rotate()
        .resize(MAX_EDGE, MAX_EDGE, {fit: "inside", withoutEnlargement: true})
        .flatten({background: "#ffffff"})
        .jpeg({quality: 88, mozjpeg: true})
        .toBuffer();
  } catch (error) {
    console.warn("Draft photo could not be read:", error.message);
    throw new SpotApiError(
        422, "The image is damaged or larger than 64 megapixels",
    );
  }
}

module.exports = {
  MAX_PHOTO_BYTES,
  PHOTO_TYPES,
  photoTypeOf,
  preparePhoto,
};
