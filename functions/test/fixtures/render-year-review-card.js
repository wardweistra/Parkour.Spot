// Renders a year review card with synthetic data and prints its metadata,
// plus the bounds of everything drawn on the ground colour with `bounds: true`.
// Used by test/year-review.test.js in a child process (see the note there).
const sharp = require("sharp");
const {renderYearReviewCard} = require("../../lib/year-review-card");

const options = JSON.parse(process.argv[2] || "{}");
const photo = () => sharp({
  create: {
    width: 64,
    height: 48,
    channels: 3,
    background: {r: 120, g: 140, b: 160},
  },
}).png().toBuffer();
const data = {
  userId: "u1",
  year: 2026,
  name: "Noor",
  username: "noor",
  counts: [{key: "spotsAdded", count: 3}, {key: "ratings", count: 5}],
  lead: {kind: "mixed", count: 6},
  places: options.places || ["Utrecht"],
  placeCountries: options.placeCountries,
  frames: [1, 2, 3].slice(0, options.frames ?? 3).map((i) => ({
    spotId: `s${i}`,
    kind: "spotsAdded",
    name: `Spot ${i}`,
    city: "Utrecht",
    imageUrl: `img${i}`,
  })),
  moreCount: options.frames === 1 ? 0 : 3,
};

/**
 * @param {Buffer} image
 * @return {Promise<Object>} First and one-past-last content pixel per axis.
 */
async function contentBounds(image) {
  const {data: pixels, info} = await sharp(image).removeAlpha().raw()
      .toBuffer({resolveWithObject: true});
  const ground = [0x13, 0x19, 0x1C];
  const bounds = {left: info.width, top: info.height, right: 0, bottom: 0};
  for (let y = 0; y < info.height; y++) {
    for (let x = 0; x < info.width; x++) {
      const at = (y * info.width + x) * 3;
      const isGround = ground.every((value, i) =>
        Math.abs(pixels[at + i] - value) <= 12);
      if (isGround) continue;
      bounds.left = Math.min(bounds.left, x);
      bounds.top = Math.min(bounds.top, y);
      bounds.right = Math.max(bounds.right, x + 1);
      bounds.bottom = Math.max(bounds.bottom, y + 1);
    }
  }
  return bounds;
}

(async () => {
  console.warn = () => {};
  const fontRequests = [];
  const png = await renderYearReviewCard(data, {
    format: options.format,
    locale: options.locale,
    type: options.bounds ? "png" : undefined,
    now: new Date("2026-12-02"),
    fetchSubset: async (family, text) => {
      fontRequests.push(`${family}: ${text}`);
      return null;
    },
    fetchImage: options.failImages ?
      async () => {
        throw new Error("offline");
      } :
      photo,
  });
  const {format, width, height} = await sharp(png).metadata();
  const result = {format, width, height};
  if (options.places) result.fontRequests = fontRequests.sort();
  if (options.bounds) result.bounds = await contentBounds(png);
  process.stdout.write(JSON.stringify(result));
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
