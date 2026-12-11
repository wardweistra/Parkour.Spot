/** App wordmark separator (U+00B7 MIDDLE DOT), matching parkour.spot. */
export const BRAND_SEP = "\u00b7";

/** App wordmark. U+00B7 MIDDLE DOT, matching parkour.spot. */
export const SITE_NAME = `Parkour${BRAND_SEP}Spot`;

/** Document title for the About home page and suffix for other About pages. */
export const ABOUT_SITE_TITLE = `About ${SITE_NAME}`;

/** `<title>` for an About page: "Events · About Parkour·Spot". */
export function aboutPageTitle(title: string): string {
  return title === ABOUT_SITE_TITLE || title.endsWith(` · ${ABOUT_SITE_TITLE}`)
    ? title
    : `${title} · ${ABOUT_SITE_TITLE}`;
}

/** Same GA4 property and web stream as the app; filter by hostname. */
export const GA_MEASUREMENT_ID = "G-861J61HFR8";

export const DEFAULT_OG_IMAGE = {
  path: "/og-default.png",
  width: 1200,
  height: 630,
  alt: `${SITE_NAME}: open map of parkour spots and events worldwide`,
};
