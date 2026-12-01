/**
 * Fonts for text on the year review card in scripts its own fonts don't cover.
 *
 * satori asks for missing characters in groups: one group per language, all
 * Chinese characters under several languages at once ("ja-JP|zh-CN|..."), and
 * scripts it doesn't know together as "unknown". So the family is picked per
 * character.
 */

const DEFAULT_FAMILY = "Noto Sans";

const SCRIPT_FAMILIES = Object.freeze([
  [/\p{scx=Hangul}/u, "Noto Sans KR"],
  [/\p{scx=Hira}|\p{scx=Kana}|[\u3000\uFF00-\uFFEF]/u, "Noto Sans JP"],
  [/\p{scx=Thai}/u, "Noto Sans Thai"],
  [/\p{scx=Arabic}/u, "Noto Sans Arabic"],
  [/\p{scx=Hebrew}/u, "Noto Sans Hebrew"],
  [/\p{scx=Devanagari}/u, "Noto Sans Devanagari"],
  [/\p{scx=Bengali}/u, "Noto Sans Bengali"],
  [/\p{scx=Tamil}/u, "Noto Sans Tamil"],
  [/\p{scx=Telugu}/u, "Noto Sans Telugu"],
  [/\p{scx=Malayalam}/u, "Noto Sans Malayalam"],
  [/\p{scx=Kannada}/u, "Noto Sans Kannada"],
  [/\p{scx=Gujarati}/u, "Noto Sans Gujarati"],
  [/\p{scx=Gurmukhi}/u, "Noto Sans Gurmukhi"],
  [/\p{scx=Sinhala}/u, "Noto Sans Sinhala"],
  [/\p{scx=Georgian}/u, "Noto Sans Georgian"],
  [/\p{scx=Armenian}/u, "Noto Sans Armenian"],
  [/\p{scx=Ethiopic}/u, "Noto Sans Ethiopic"],
  [/\p{scx=Khmer}/u, "Noto Sans Khmer"],
  [/\p{scx=Lao}/u, "Noto Sans Lao"],
  [/\p{scx=Myanmar}/u, "Noto Sans Myanmar"],
]);

/** Chinese characters are drawn differently per language. */
const HAN_FAMILIES = Object.freeze({
  "ja-JP": "Noto Sans JP",
  "zh-CN": "Noto Sans SC",
  "zh-TW": "Noto Sans TC",
  "zh-HK": "Noto Sans HK",
});
const DEFAULT_HAN_LANG = "ja-JP";
const HAN_LANG_BY_COUNTRY = Object.freeze({
  CN: "zh-CN",
  SG: "zh-CN",
  TW: "zh-TW",
  HK: "zh-HK",
  MO: "zh-HK",
});

/**
 * Language whose Chinese characters suit a name.
 * @param {string} text
 * @param {string=} countryCode Of the spot or city
 * @return {string|undefined} Undefined without Chinese characters
 */
function hanLang(text, countryCode) {
  if (!/\p{Script=Han}/u.test(text)) return undefined;
  if (/\p{Script=Hira}|\p{Script=Kana}/u.test(text)) return "ja-JP";
  const country = String(countryCode || "").toUpperCase();
  return HAN_LANG_BY_COUNTRY[country] || DEFAULT_HAN_LANG;
}

/**
 * Splits the characters satori asks for into one group per font.
 * @param {string} code satori language code, or several joined by "|"
 * @param {string} segment
 * @return {Array<{family: string, text: string, lang: (string|undefined)}>}
 */
function fallbackFontGroups(code, segment) {
  const lang = code.split("|").find((part) => HAN_FAMILIES[part]) ||
    DEFAULT_HAN_LANG;
  const groups = new Map();
  for (const char of segment) {
    const isHan = /\p{Script=Han}/u.test(char);
    const script = SCRIPT_FAMILIES.find(([pattern]) => pattern.test(char));
    const family = isHan ?
      HAN_FAMILIES[lang] :
      (script ? script[1] : DEFAULT_FAMILY);
    // Only Chinese characters are tied to a language, so that a card can have
    // the same one in two styles.
    const key = `${family}|${isHan}`;
    if (!groups.has(key)) {
      groups.set(key, {family, text: "", lang: isHan ? lang : undefined});
    }
    groups.get(key).text += char;
  }
  return [...groups.values()];
}

module.exports = {hanLang, fallbackFontGroups};
