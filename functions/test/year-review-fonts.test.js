const {hanLang, fallbackFontGroups} = require("../lib/year-review-fonts");

describe("hanLang", () => {
  it.each([
    ["東京", "JP", "ja-JP"],
    ["東京", undefined, "ja-JP"],
    ["東京", "NL", "ja-JP"],
    ["北京", "CN", "zh-CN"],
    ["台北", "tw", "zh-TW"],
    ["香港", "HK", "zh-HK"],
    ["渋谷カフェ", "TW", "ja-JP"],
    ["서울", "KR", undefined],
    ["Utrecht", "CN", undefined],
    ["", "CN", undefined],
  ])("%s in %s", (text, country, lang) => {
    expect(hanLang(text, country)).toBe(lang);
  });
});

describe("fallbackFontGroups", () => {
  const HAN = "zh-CN|zh-TW|zh-HK";

  it.each([
    ["ja-JP|zh-CN|zh-TW|zh-HK", "Noto Sans JP", "ja-JP"],
    [`zh-TW|ja-JP|zh-CN|zh-HK`, "Noto Sans TC", "zh-TW"],
    [HAN, "Noto Sans SC", "zh-CN"],
    ["unknown", "Noto Sans JP", "ja-JP"],
  ])("takes the first language of %s", (code, family, lang) => {
    expect(fallbackFontGroups(code, "東京"))
        .toEqual([{family, text: "東京", lang}]);
  });

  it("keeps kana and hangul free of a language", () => {
    expect(fallbackFontGroups("ja-JP", "タワ")).toEqual([
      {family: "Noto Sans JP", text: "タワ", lang: undefined},
    ]);
    expect(fallbackFontGroups("ko-KR", "서울")).toEqual([
      {family: "Noto Sans KR", text: "서울", lang: undefined},
    ]);
  });

  it("splits scripts that satori doesn't know", () => {
    const groups = fallbackFontGroups("unknown", "თბԵրМо");
    expect(groups.map(({family, text}) => [family, text])).toEqual([
      ["Noto Sans Georgian", "თბ"],
      ["Noto Sans Armenian", "Եր"],
      ["Noto Sans", "Мо"],
    ]);
  });
});
