export const APP_ORIGIN = "https://parkour.spot";
export const ABOUT_ORIGIN = "https://about.parkour.spot";
export const APP_STORE_URL =
  "https://apps.apple.com/us/app/parkour-spot/id6846769050";
export const PLAY_STORE_URL =
  "https://play.google.com/store/apps/details?id=parkour.spot";
export const OPEN_SOURCE_URL = "https://github.com/wardweistra/Parkour.Spot";
export const JUMPFLIX_URL = "https://www.jumpflix.tv";
export const PARKOUR_SCORE_URL = "https://parkourscore.com";
export const PHAT_PERFORMANCE_URL = "https://phatperformance.app";
export const SUPA_TAKEOVER_URL = "https://supatakeover.co.uk";
export const CONTACT_EMAIL = "parkour.spot@wardweistra.nl";
/** Official Instagram handle (Account tab / About Contact). */
export const INSTAGRAM_HANDLE = "parkourdotspot";

export function instagramUrl(handle: string): string {
  const trimmed = handle.trim().replace(/^@/, "");
  return `https://www.instagram.com/${trimmed}/`;
}

/** Homepage Contact section deep link. */
export function aboutContactPath(): string {
  return "/#contact";
}

export function aboutPrivacyPath(): string {
  return "/privacy";
}

export function aboutTermsPath(): string {
  return "/terms";
}

export function aboutDeleteAccountPath(): string {
  return "/delete-account";
}

export function aboutCommunityPath(): string {
  return "/community";
}

export function aboutSpotSourcesPath(): string {
  return "/community/spot-sources";
}

export function aboutEventSourcesPath(): string {
  return "/community/event-sources";
}

export function appHomeUrl(): string {
  return APP_ORIGIN;
}

export function appPath(path: string): string {
  const normalized = path.startsWith("/") ? path : `/${path}`;
  return `${APP_ORIGIN}${normalized}`;
}

export function appCountryUrl(countryCode: string): string {
  return `${APP_ORIGIN}/${countryCode.toLowerCase()}`;
}

export function appCityUrl(countryCode: string, citySlug: string): string {
  return `${APP_ORIGIN}/${countryCode.toLowerCase()}/${citySlug}`;
}

export function appSpotUrl(
  countryCode: string,
  citySlug: string,
  spotId: string,
): string {
  return `${APP_ORIGIN}/${countryCode.toLowerCase()}/${citySlug}/${spotId}`;
}

export function appEventUrl(eventId: string): string {
  return `${APP_ORIGIN}/event/${eventId}`;
}

export function appListUrl(listId: string): string {
  return `${APP_ORIGIN}/list/${listId}`;
}

export function aboutListPath(slug: string): string {
  return `/lists/${slug}`;
}

export function aboutListsPath(): string {
  return "/lists";
}

export function aboutCountryPath(countryCode: string): string {
  return `/${countryCode.toLowerCase()}`;
}

export function aboutCityPath(countryCode: string, citySlug: string): string {
  return `/${countryCode.toLowerCase()}/${citySlug}`;
}

/**
 * Flagcdn PNG for an ISO 3166-1 alpha-2 code, matching the app's
 * `CountryFlagBadge`. Subdivision suffixes are ignored (`GB-ENG` → `gb`).
 */
export function flagUrl(countryCode: string, width: 40 | 80 = 40): string | null {
  const cc = countryCode.trim().toLowerCase().split("-")[0];
  if (!/^[a-z]{2}$/.test(cc)) return null;
  return `https://flagcdn.com/w${width}/${cc}.png`;
}

export function cityHubKey(countryCode: string, citySlug: string): string {
  return `${countryCode.toLowerCase()}/${citySlug}`;
}

/**
 * Link an event to a generated area page. City hubs win; a country hub is
 * used only when that country page exists and the city page does not.
 */
export function eventAreaHubLink(
  event: {countryCode: string | null; citySlug: string | null},
  cityHubKeys: ReadonlySet<string>,
  countryHubCodes: ReadonlySet<string>,
): {href: string; label: string} | null {
  const cc = event.countryCode?.trim().toLowerCase() ?? "";
  if (!cc) return null;
  const citySlug = event.citySlug?.trim() ?? "";
  if (citySlug && cityHubKeys.has(cityHubKey(cc, citySlug))) {
    return {href: aboutCityPath(cc, citySlug), label: "Area hub"};
  }
  if (countryHubCodes.has(cc)) {
    return {href: aboutCountryPath(cc), label: "Country hub"};
  }
  return null;
}

export function aboutEventPath(slug: string): string {
  return `/events/${slug}`;
}

/** Site events index, optionally filtered by country (`/events/xx`). */
export function aboutEventsPath(opts?: {country?: string}): string {
  const cc = opts?.country?.trim().toLowerCase() ?? "";
  if (/^[a-z]{2}$/.test(cc)) return `/events/${cc}`;
  return "/events";
}

export function aboutAbsolute(path: string): string {
  if (path === "/" || path === "") return `${ABOUT_ORIGIN}/`;
  const normalized = path.startsWith("/") ? path : `/${path}`;
  return `${ABOUT_ORIGIN}${normalized}`;
}
