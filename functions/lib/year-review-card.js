/* eslint-disable max-len */
/**
 * Yearly review share card: a contact sheet of the spots someone shaped that
 * year, one sentence naming the count and cities, and their counts.
 *
 * Direction (see .impeccable/surfaces/year-in-review.md): dark Community Atlas
 * ground, real spot photos in numbered frames, Fredoka 600 lead sentence with
 * the key figure in light teal. One spot becomes a single full-bleed hero
 * frame; many become a grid, with a "+N" tile past the last frame.
 *
 * Rendering: satori lays out the tree into SVG with text as outlines (no
 * system fonts needed), sharp rasterizes it to PNG.
 */

const fs = require("fs");
const path = require("path");
const sharp = require("sharp");
const {
  countLabel,
  formatCount,
  leadSentence,
  yearLabel,
  heroCaption,
  moreLabel,
  moreSpots,
} = require("./year-review-copy");
const {hanLang, fallbackFontGroups} = require("./year-review-fonts");

let satoriRenderer = null;

/**
 * satori, loaded on first use. Its CommonJS build inlines layout and HarfBuzz
 * as WASM, so there is no binary to fetch on cold start.
 * @return {Function} satori
 */
function getSatori() {
  if (!satoriRenderer) {
    const satori = require("satori");
    satoriRenderer = satori.default || satori;
  }
  return satoriRenderer;
}

const FORMATS = Object.freeze({
  story: {width: 1080, height: 1920, padding: 64, maxCells: 9},
  square: {width: 1080, height: 1080, padding: 56, maxCells: 6},
});

const COLORS = Object.freeze({
  ground: "#13191C",
  ink: "#FFFFFF",
  muted: "rgba(255,255,255,0.72)",
  faint: "rgba(255,255,255,0.56)",
  hairline: "rgba(255,255,255,0.18)",
  accent: "#8ECFF2",
  moreTile: "#186584",
  frameFallback: "#24313A",
  tab: "rgba(19,25,28,0.72)",
});

const FRAME_GAP = 12;
const IMAGE_FETCH_TIMEOUT_MS = 8000;

/**
 * Rows of frame cells, top to bottom, for [count] cells (1..9). Uneven rows
 * keep a small sheet from reading as a sparse grid.
 * @param {number} count
 * @return {number[]}
 */
function frameRows(count) {
  const layouts = {
    1: [1],
    2: [2],
    3: [1, 2],
    4: [2, 2],
    5: [2, 3],
    6: [3, 3],
    7: [2, 2, 3],
    8: [3, 2, 3],
    9: [3, 3, 3],
  };
  return layouts[Math.max(1, Math.min(9, count))];
}

/**
 * Cells for one format: up to `maxCells`, the last becoming a "+N" tile when
 * more spots have photos than fit.
 * @param {Array<Object>} frames Frames with images, priority order.
 * @param {number} moreCount Spots with images beyond [frames].
 * @param {number} maxCells
 * @return {{photos: Array<Object>, more: number}}
 */
function planCells(frames, moreCount, maxCells) {
  const total = frames.length + moreCount;
  if (total <= maxCells) return {photos: frames.slice(0, maxCells), more: 0};
  const photos = frames.slice(0, maxCells - 1);
  return {photos, more: total - photos.length};
}

/**
 * Pixel boxes for each cell inside a field of [width] x [height].
 * @param {number} cellCount
 * @param {number} width
 * @param {number} height
 * @return {Array<{width: number, height: number, row: number}>}
 */
function cellBoxes(cellCount, width, height) {
  const rows = frameRows(cellCount);
  const rowHeight = Math.floor((height - FRAME_GAP * (rows.length - 1)) / rows.length);
  const boxes = [];
  rows.forEach((columns, row) => {
    const cellWidth = Math.floor((width - FRAME_GAP * (columns - 1)) / columns);
    for (let i = 0; i < columns; i++) boxes.push({width: cellWidth, height: rowHeight, row});
  });
  return boxes;
}

let fontCache = null;

/**
 * Each font file is its own family: satori keeps one face per name and
 * weight, so subsets sharing a name would drop all but one of them.
 */
const FONT_SUBSETS = Object.freeze([
  ["Fredoka", "fredoka", "latin"],
  ["Fredoka Ext", "fredoka", "latin-ext"],
  ["Nunito Ext", "nunito", "latin-ext"],
  ["Nunito Vietnamese", "nunito", "vietnamese"],
]);
const FONT_STACK = FONT_SUBSETS.map(([name]) => name).join(", ");

/**
 * Fredoka at the weights the card uses, then Nunito as a per-glyph fallback.
 *
 * Fredoka's Latin coverage is partial (no ě, ő, ș, ơ…), and satori only
 * calls loadAdditionalAsset for non-Latin scripts, so a missing Latin letter
 * would render as an empty box ("Hlavní m□sto Praha"). Nunito is a rounded
 * face of similar proportions with full Latin Extended and Vietnamese.
 * @return {Array<Object>} satori font entries
 */
function loadFonts() {
  if (fontCache) return fontCache;
  const fontFile = (pkg, file) => fs.readFileSync(
      path.join(path.dirname(require.resolve(`@fontsource/${pkg}/package.json`)), "files", file),
  );
  fontCache = [];
  for (const weight of [400, 500, 600]) {
    for (const [name, , subset] of FONT_SUBSETS.filter(([, pkg]) => pkg === "fredoka")) {
      fontCache.push({
        name,
        weight,
        style: "normal",
        data: fontFile("fredoka", `fredoka-${subset}-${weight}-normal.woff`),
      });
    }
  }
  // Nunito is lighter than Fredoka at the same weight: one heavier step
  // (800 under Fredoka 600, 700 under 500) gives the same stroke.
  for (const [weight, nunitoWeight] of [[500, 700], [600, 800]]) {
    for (const [name, , subset] of FONT_SUBSETS.filter(([, pkg]) => pkg === "nunito")) {
      fontCache.push({
        name,
        weight,
        style: "normal",
        data: fontFile("nunito", `nunito-${subset}-${nunitoWeight}-normal.woff`),
      });
    }
  }
  return fontCache;
}

let wordmarkCache = null;

/**
 * @return {string} Data URI of the light-on-dark Parkour·Spot wordmark.
 */
function wordmarkDataUri() {
  if (!wordmarkCache) {
    const svg = fs.readFileSync(path.join(__dirname, "..", "assets", "brand", "logo-with-text-dark.svg"));
    wordmarkCache = `data:image/svg+xml;base64,${svg.toString("base64")}`;
  }
  return wordmarkCache;
}

/**
 * Fetches a Google Fonts subset containing exactly [text] (TrueType or WOFF,
 * which satori reads; not WOFF2). Spot and city names in other scripts still render.
 * @param {string} family
 * @param {string} text
 * @return {Promise<Buffer|null>}
 */
async function fetchFontSubset(family, text) {
  const cssUrl = `https://fonts.googleapis.com/css2?family=${encodeURIComponent(family)}:wght@600&text=${encodeURIComponent(text)}`;
  // An old user agent makes Google Fonts serve TrueType or WOFF, not WOFF2.
  const css = await (await fetch(cssUrl, {
    headers: {"User-Agent": "Mozilla/5.0 (Windows NT 6.1) AppleWebKit/534.30 (KHTML, like Gecko) Safari/534.30"},
    signal: AbortSignal.timeout(IMAGE_FETCH_TIMEOUT_MS),
  })).text();
  const match = css.match(/src: url\((.+?)\) format\('(opentype|truetype|woff)'\)/);
  if (!match) return null;
  const font = await fetch(match[1], {signal: AbortSignal.timeout(IMAGE_FETCH_TIMEOUT_MS)});
  return font.ok ? Buffer.from(await font.arrayBuffer()) : null;
}

let fontNameCounter = 0;

/**
 * satori keeps one face per name and weight, so every subset needs its own.
 * @param {string} prefix
 * @return {string}
 */
function uniqueFontName(prefix) {
  fontNameCounter += 1;
  return `${prefix} ${fontNameCounter}`;
}

/**
 * Fonts for one render. satori reuses its font engine, including fallback
 * fonts added for earlier cards, for the same names and data: the extra name
 * gives every card its own, so that they don't pile up or mix styles.
 * @return {Array<Object>} satori font entries
 */
function fontsForRender() {
  const fonts = loadFonts();
  return [...fonts, {...fonts[0], name: uniqueFontName("card")}];
}

/**
 * satori `loadAdditionalAsset`: fonts for other scripts; emoji dropped.
 * @param {string} code
 * @param {string} segment
 * @param {function(string, string): Promise<Buffer|null>=} fetchSubset
 * @return {Promise<Array<Object>|string>}
 */
async function loadAdditionalAsset(code, segment, fetchSubset = fetchFontSubset) {
  if (code === "emoji") return "";
  const fonts = await Promise.all(fallbackFontGroups(code, segment).map(async ({family, text, lang}) => {
    try {
      const data = await fetchSubset(family, text);
      return data ? {name: uniqueFontName(family), data, weight: 600, style: "normal", lang} : null;
    } catch (error) {
      console.warn("year review fallback font failed", {code, family, error: error && error.message});
      return null;
    }
  }));
  return fonts.filter(Boolean);
}

/**
 * Downloads an image and crops it to the exact frame size.
 * @param {string} url
 * @param {number} width
 * @param {number} height
 * @param {function(string): Promise<Buffer>=} fetchImage Test hook.
 * @return {Promise<string|null>} JPEG data URI, or null on failure.
 */
async function frameImageDataUri(url, width, height, fetchImage) {
  try {
    let buffer;
    if (fetchImage) {
      buffer = await fetchImage(url);
    } else {
      const response = await fetch(url, {signal: AbortSignal.timeout(IMAGE_FETCH_TIMEOUT_MS)});
      if (!response.ok) return null;
      buffer = Buffer.from(await response.arrayBuffer());
    }
    const jpeg = await sharp(buffer)
        .rotate()
        .resize(width, height, {fit: "cover", position: "attention"})
        .jpeg({quality: 82, mozjpeg: true})
        .toBuffer();
    return `data:image/jpeg;base64,${jpeg.toString("base64")}`;
  } catch (error) {
    console.warn("year review frame image failed", {url, error: error && error.message});
    return null;
  }
}

/**
 * Minimal element factory for satori's React-like tree. Sizes include padding
 * (border-box); newer satori follows the CSS default, content-box.
 * @param {string} type
 * @param {Object} style
 * @param {*} children
 * @param {Object=} props
 * @return {Object}
 */
function h(type, style, children, props = {}) {
  return {type, props: {...props, style: {boxSizing: "border-box", ...style}, children}};
}

/**
 * @param {Object} options
 * @return {Object} satori element
 */
function topBar({yearText, scale}) {
  return h("div", {
    display: "flex",
    alignItems: "center",
    justifyContent: "space-between",
    height: 72 * scale,
  }, [
    h("img", {height: 52 * scale, width: Math.round(52 * scale * 2773 / 646)}, null, {src: wordmarkDataUri()}),
    h("div", {
      display: "flex",
      fontSize: 34 * scale,
      fontWeight: 500,
      color: COLORS.muted,
    }, yearText),
  ]);
}

/**
 * @param {Object} options
 * @return {Object} satori element
 */
function frameCell({box, imageUri, number, showTab}) {
  const radius = 16;
  const children = [];
  if (imageUri) {
    children.push(h("img", {position: "absolute", left: 0, top: 0, width: box.width, height: box.height}, null, {src: imageUri}));
  }
  if (showTab) {
    children.push(h("div", {
      position: "absolute",
      left: 14,
      bottom: 14,
      display: "flex",
      padding: "4px 12px",
      borderRadius: 8,
      backgroundColor: COLORS.tab,
      color: COLORS.ink,
      fontSize: 24,
      fontWeight: 600,
    }, String(number).padStart(2, "0")));
  }
  return h("div", {
    display: "flex",
    position: "relative",
    width: box.width,
    height: box.height,
    borderRadius: radius,
    overflow: "hidden",
    backgroundColor: COLORS.frameFallback,
  }, children);
}

/**
 * @param {Object} options
 * @return {Object} satori element
 */
function moreCell({box, label}) {
  return h("div", {
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    width: box.width,
    height: box.height,
    borderRadius: 16,
    backgroundColor: COLORS.moreTile,
    color: COLORS.ink,
    fontSize: Math.min(96, Math.round(box.height * 0.32)),
    fontWeight: 600,
  }, label);
}

/**
 * A single spot as the whole field, with its name and when it was touched.
 * @param {Object} options
 * @return {Object} satori element
 */
function heroFrame({width, height, imageUri, frame, caption}) {
  return h("div", {
    display: "flex",
    position: "relative",
    width,
    height,
    borderRadius: 24,
    overflow: "hidden",
    backgroundColor: COLORS.frameFallback,
  }, [
    imageUri ?
      h("img", {position: "absolute", left: 0, top: 0, width, height}, null, {src: imageUri}) :
      null,
    h("div", {
      position: "absolute",
      left: 0,
      right: 0,
      bottom: 0,
      display: "flex",
      flexDirection: "column",
      padding: "120px 40px 36px",
      backgroundImage: "linear-gradient(to bottom, rgba(19,25,28,0), rgba(19,25,28,0.82))",
    }, [
      h("div", {display: "flex", fontSize: 60, fontWeight: 600, color: COLORS.ink, lineHeight: 1.1}, frame.name, {lang: hanLang(frame.name, frame.countryCode)}),
      h("div", {display: "flex", marginTop: 10, fontSize: 32, fontWeight: 500, color: COLORS.muted}, [frame.city, caption].filter(Boolean).join(" · "), {lang: hanLang(frame.city || "", frame.countryCode)}),
    ]),
  ].filter(Boolean));
}

/**
 * Words that can wrap separately. Right-to-left words in a row stay together:
 * as separate boxes they would be laid out from left to right.
 * @param {string} text
 * @return {string[]}
 */
function leadWords(text) {
  const rightToLeft = /[\p{Script=Hebrew}\p{Script=Arabic}]/u;
  const words = [];
  for (const word of text.split(/\s+/).filter(Boolean)) {
    const last = words.length - 1;
    const joins = last >= 0 && rightToLeft.test(word) &&
      rightToLeft.test(words[last]) && !/[,،]$/.test(words[last]);
    if (joins) {
      words[last] += ` ${word}`;
    } else {
      words.push(word);
    }
  }
  return words;
}

/**
 * The lead sentence; the count phrase carries the accent colour.
 * @param {Object} options
 * @return {Object} satori element
 */
function leadBlock({sentence, fontSize, placeCountries}) {
  const countryOf = (word) => {
    const place = Object.keys(placeCountries).find((name) => word.includes(name) || name.split(/\s+/).includes(word.replace(/,$/, "")));
    return place && placeCountries[place];
  };
  const words = (text, color) => leadWords(text)
      .map((word) => h("span", {color, marginRight: "0.26em"}, word, {lang: hanLang(word, countryOf(word))}));
  // The count phrase ("1 spot") never breaks across lines.
  const emphasis = sentence.emphasis ?
    [h("span", {color: COLORS.accent, marginRight: "0.26em", whiteSpace: "nowrap"}, sentence.emphasis)] :
    [];
  return h("div", {
    display: "flex",
    flexWrap: "wrap",
    // Fonts of other scripts have other ascents.
    alignItems: "baseline",
    fontSize,
    fontWeight: 600,
    lineHeight: 1.15,
    color: COLORS.ink,
  }, [
    ...words(sentence.before, COLORS.ink),
    ...emphasis,
    ...words(sentence.after, COLORS.ink),
  ]);
}

/**
 * @param {Object} options
 * @param {boolean=} options.compact Smaller type for the square card.
 * @return {Object} satori element
 */
function countsRow({counts, locale, compact = false}) {
  // Equal columns on one line; long labels (de, pt) wrap inside their column
  // instead of pushing the last count onto a second row.
  return h("div", {
    display: "flex",
    borderTop: `2px solid ${COLORS.hairline}`,
    paddingTop: compact ? 18 : 28,
  }, counts.map(({key, count}) => h("div", {
    display: "flex",
    flexDirection: "column",
    flexGrow: 1,
    flexBasis: 0,
    paddingRight: 20,
  }, [
    h("div", {display: "flex", fontSize: compact ? 44 : 64, fontWeight: 600, color: COLORS.ink, lineHeight: 1.05}, formatCount(locale, count)),
    h("div", {display: "flex", fontSize: compact ? 22 : 28, fontWeight: 500, color: COLORS.muted, marginTop: 4, lineHeight: 1.2}, countLabel(locale, key, count)),
  ])));
}

/**
 * True when the only count says what the lead sentence already says
 * ("put 1 spot on the map" over "1 spot added").
 * @param {Array<{key: string, count: number}>} counts
 * @param {{kind: string, count: number}} lead
 * @return {boolean}
 */
function countsRepeatLead(counts, lead) {
  return counts.length === 1 &&
    counts[0].key === lead.kind &&
    counts[0].count === lead.count;
}

/**
 * Public link printed on the card: the review page for people with a
 * username, the site otherwise.
 * @param {Object} data
 * @return {string}
 */
function cardUrl(data) {
  // A raw user id is noise on a story, where the link is not tappable anyway.
  if (!data.username) return "parkour.spot";
  return `parkour.spot/year/${data.year}/@${data.username}`;
}

/**
 * Builds the satori tree and fetches frame images.
 * @param {Object} data From buildYearReviewData.
 * @param {Object} options
 * @param {"story"|"square"} options.format
 * @param {string} options.locale
 * @param {Date=} options.now
 * @param {function(string): Promise<Buffer>=} options.fetchImage Test hook.
 * @return {Promise<Object>} satori element
 */
async function buildCardTree(data, {format, locale, now = new Date(), fetchImage}) {
  const spec = FORMATS[format] || FORMATS.story;
  const {width, height, padding} = spec;
  const innerWidth = width - padding * 2;
  const soFar = now.getTime() < Date.UTC(data.year + 1, 0, 1);
  const sentence = leadSentence({
    locale,
    year: data.year,
    name: data.name,
    kind: data.lead.kind,
    count: data.lead.count,
    places: data.places,
  });

  // +N counts every spot the sentence names, so photos plus N add up to it.
  const {photos, more} = planCells(data.frames, moreSpots(data, data.frames.length), spec.maxCells);
  const isStory = format !== "square";
  const fieldHeight = photos.length === 0 ? 0 : (isStory ? (photos.length === 1 ? 1120 : 1040) : 560);

  let field = null;
  if (photos.length === 1 && more === 0) {
    const frame = photos[0];
    const imageUri = await frameImageDataUri(frame.imageUrl, innerWidth, fieldHeight, fetchImage);
    field = heroFrame({
      width: innerWidth,
      height: fieldHeight,
      imageUri,
      frame,
      caption: isStory ? heroCaption(locale, frame.kind, frame.date) : "",
    });
  } else if (photos.length > 0) {
    const cellCount = photos.length + (more > 0 ? 1 : 0);
    const boxes = cellBoxes(cellCount, innerWidth, fieldHeight);
    const imageUris = await Promise.all(photos.map((frame, i) =>
      frameImageDataUri(frame.imageUrl, boxes[i].width, boxes[i].height, fetchImage)));
    const cells = boxes.map((box, i) => (i < photos.length ?
      frameCell({box, imageUri: imageUris[i], number: i + 1, showTab: isStory}) :
      moreCell({box, label: moreLabel(locale, more)})));
    const rows = [];
    for (const [i, box] of boxes.entries()) {
      if (!rows[box.row]) rows[box.row] = [];
      rows[box.row].push(cells[i]);
    }
    field = h("div", {display: "flex", flexDirection: "column", width: innerWidth, height: fieldHeight},
        rows.map((row, i) => h("div", {
          display: "flex",
          justifyContent: "space-between",
          marginTop: i === 0 ? 0 : FRAME_GAP,
        }, row)));
  }

  const leadSize = photos.length === 0 ? (isStory ? 104 : 80) : (isStory ? 68 : 52);
  const showCounts = !countsRepeatLead(data.counts, data.lead);
  const scale = isStory ? 1 : 0.9;
  return h("div", {
    display: "flex",
    flexDirection: "column",
    width,
    height,
    padding,
    backgroundColor: COLORS.ground,
    fontFamily: FONT_STACK,
    color: COLORS.ink,
  }, [
    topBar({yearText: yearLabel(locale, data.year, soFar), scale}),
    field ? h("div", {display: "flex", marginTop: isStory ? 40 : 32}, field) : null,
    h("div", {
      display: "flex",
      flexDirection: "column",
      flexGrow: 1,
      marginTop: field ? (isStory ? 48 : 32) : 0,
    }, [
      // Without photos the sentence is the card: centre it in the space.
      field ? null : h("div", {display: "flex", flexGrow: 1}, null),
      leadBlock({sentence, fontSize: leadSize, placeCountries: data.placeCountries || {}}),
      h("div", {display: "flex", flexGrow: 1}, null),
      showCounts ? countsRow({counts: data.counts, locale, compact: !isStory}) : null,
      h("div", {
        display: "flex",
        marginTop: isStory ? 28 : (showCounts ? 20 : 0),
        fontSize: isStory ? 30 : 28,
        fontWeight: 500,
        color: COLORS.faint,
      }, cardUrl(data)),
    ].filter(Boolean)),
  ].filter(Boolean));
}

/**
 * Renders the card to JPEG (or PNG with `options.type: "png"`).
 * @param {Object} data From buildYearReviewData.
 * @param {Object} options See buildCardTree, plus `type` and, as a test hook,
 *     `fetchSubset`.
 * @return {Promise<Buffer>}
 */
async function renderYearReviewCard(data, options) {
  const spec = FORMATS[options.format] || FORMATS.story;
  const tree = await buildCardTree(data, options);
  const svg = await getSatori()(tree, {
    width: spec.width,
    height: spec.height,
    fonts: fontsForRender(),
    loadAdditionalAsset: (code, segment) => loadAdditionalAsset(code, segment, options.fetchSubset),
  });
  const image = sharp(Buffer.from(svg));
  // JPEG by default: the card is mostly photos, so PNG is several times the
  // size for no visible gain on a phone screen or a social feed.
  return options.type === "png" ?
    image.png({compressionLevel: 9}).toBuffer() :
    image.jpeg({quality: 88, mozjpeg: true, chromaSubsampling: "4:4:4"}).toBuffer();
}

module.exports = {
  FORMATS,
  frameRows,
  planCells,
  cellBoxes,
  cardUrl,
  countsRepeatLead,
  leadWords,
  buildCardTree,
  loadAdditionalAsset,
  renderYearReviewCard,
};
