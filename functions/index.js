/* eslint-disable max-len */
/**
 * Firebase Cloud Functions for ParkourSpot App
 *
 * Import function triggers from their respective submodules:
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentCreated, onDocumentUpdated} = require(
 *     "firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at
 * https://firebase.google.com/docs/
 * functions
 */

const {onCall, onRequest, HttpsError} = require("firebase-functions/v2/https");
const {onSchedule} = require("firebase-functions/v2/scheduler");
const logger = require("firebase-functions/logger");
const {
  onDocumentCreated,
  onDocumentUpdated,
  onDocumentDeleted,
  onDocumentWritten,
} = require("firebase-functions/v2/firestore");
const {initializeApp} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {
  getFirestore,
  FieldValue,
  FieldPath,
  Timestamp,
} = require("firebase-admin/firestore");
const {getMessaging} = require("firebase-admin/messaging");
const {getStorage} = require("firebase-admin/storage");
const yauzl = require("yauzl");
const https = require("https");
const path = require("path");
const {downloadTextFromUrl, looksLikeIcs} = require("./lib/download-text");
const {countSpotDeleteBlockers} = require("./lib/spot-delete-check");
const {
  assertRecentSignIn,
  deleteUserAccount,
} = require("./lib/account-deletion");
const countries = require("i18n-iso-countries");

// Initialize Firebase Admin. v14 removed the namespaced root API.
initializeApp();
const db = getFirestore();
const bucket = getStorage().bucket();
const firebaseAuth = getAuth();

// Register English locale for country names
countries.registerLocale(require("i18n-iso-countries/langs/en.json"));

// Import shared utilities
const {slugify, spotPath, formatDateToISO, clipForMeta} = require("./utils");
const {
  extractSpotIdFromPath,
  extractFilename,
  resolveApiImageUrl,
  getImageContentTypeForPath,
  isGoogleUserContentUrl,
} = require("./lib/url-helpers");
const {
  buildResizedBasenameSets,
  buildClassificationReport,
  needsResizeTrigger,
  needs1200ResizeTrigger,
  classifyImageUrl,
} = require("./lib/resized-image-classification");
const {
  hashApiKey,
  generateApiKey,
} = require("./lib/api-helpers");
const {
  API_CLIENTS_COLLECTION,
  SpotApiError,
  createSpotApi,
  requireApiGrant,
} = require("./lib/spot-api");
const {createEventApi} = require("./lib/event-api");
const {createEventDraftApi} = require("./lib/event-draft-api");
const {allowedApiMethods, matchApiRoute} = require("./lib/api-routes");
const {
  API_GRANT_EVENT_DRAFTS,
  DEFAULT_API_GRANTS,
  grantsOfApiClient,
  parseGrantsInput,
} = require("./lib/api-grants");
const {createMcpHandler} = require("./lib/mcp-server");
const {
  applyHasImagesFilter,
  deriveHasImages,
  buildHasImagesBackfillUpdate,
} = require("./lib/spot-image-filter");
const {
  getCountryNameWithArticle,
  calculateDistance,
  calculateBounds,
} = require("./lib/geo");
const {
  fanOutNearbyNewSpotNotifications,
} = require("./lib/nearby-new-spot-notifications");
const {
  fanOutNearbyCheckInNotifications,
} = require("./lib/nearby-check-in-notifications");
const {
  fanOutNearbyTrainingPlanNotifications,
} = require("./lib/nearby-training-plan-notifications");
const {
  fanOutNearbyNewEventNotifications,
  announceResolvedEvent,
  onlyAnnouncedAtChanged,
} = require("./lib/nearby-new-event-notifications");
const {
  resolveEventDuplicateCluster,
} = require("./lib/event-duplicate-cluster");
const {
  runTrainingPlanCheckInReminders,
} = require("./lib/training-plan-check-in-reminders");
const {
  sendWebPushToTargets,
  pushTargetFromSubscription,
  DEFAULT_NOTIFICATION_ICON_URL,
  DEFAULT_NOTIFICATION_BADGE_URL,
} = require("./lib/send-web-push");
// Nearby notification fan-out will use collectionGroup("locationsOfInterest")
// and must dedupe matches by userId because a user can match via multiple
// anchors (e.g. lastKnown + home/work).
const {
  cleanUndefinedValues,
  buildSpotSearchWords,
  normalizeSpotAttributeDefaults,
  normalizeFolderSpotAttributeDefaults,
  buildFolderDefaultsLookup,
  mergeSpotAttributeDefaults,
  getEffectiveSpotAttributeDefaults,
  applySpotAttributeDefaultsToSpotData,
  fillUnsetSpotAttributes,
  buildSpotAttributeUpdateData,
} = require("./lib/spot-attributes");
const {
  buildDescription,
  getSearchQueryTokens,
  spotSearchTermDocId,
  eventSearchTermDocId,
  cleanDescription,
  extractYoutubeVideoIdsFromDescription,
  extractImageUrls,
} = require("./lib/text-processing");
const {
  isPlausibleYoutubeVideoId,
  extractYoutubeVideoIdFromThumbnailUrl,
  resolveYoutubeThumbnailUrl,
  youtubeCdnImageUrlIndices,
  applyYoutubeCdnRehosts,
} = require("./lib/youtube-thumbnails");
const {
  sleep: httpLinkCheckSleep,
  normalizeHttpUrl,
  checkHttpUrlReachable,
  cacheStatusFromCheckResult,
  eventIsCurrentOrUpcoming,
  collectEventOutgoingLinks,
  collectSpotListOutgoingLinks,
} = require("./lib/http-link-check");
const {
  sleep: youtubeAvailabilitySleep,
  normalizeYoutubeVideoId,
  checkYoutubeVideoOembedAvailability,
  fetchYoutubeVideoOembedMetaBatch,
} = require("./lib/youtube-availability");
const {
  pickSpotIdsForTitleSearch,
  buildSpotIdMatchCounts,
  spotHasSearchTerm,
  querySpotIdsForSearchToken,
  collectSpotMatchResults,
  fetchCanonicalSpotsFromDuplicates,
  isSpotSearchIndexEligible,
  isEventSearchIndexEligible,
  purgeSearchTermsCollection,
} = require("./lib/spot-search");
const {
  detectImportFormat,
  detectImportFormatFromBuffer,
} = require("./lib/import-helpers");
const {
  parseKmlPlacemarks,
  parseKmlTopLevelFolders,
} = require("./lib/kml-parser");
const {
  SOURCE_TYPE_FILE,
  SOURCE_TYPE_OPENSTREETMAP,
  SOURCE_TYPE_NAVERMAP,
  SOURCE_TYPE_GOOGLE_EARTH,
  hasImportedSpotContentChanges,
  normalizeSpotSyncSourceType,
  spotSyncSourceRequiresUrl,
} = require("./lib/spot-sync");
const {
  fetchOsmParkourPlacemarks,
  placemarkOsmAttributeDefaults,
} = require("./lib/osm-overpass");
const {
  extractNaverShareId,
  naverSharePageUrl,
  fetchNaverBookmarkPlacemarks,
} = require("./lib/naver-bookmarks");
const {
  SYNC_KIND_RESUME,
  SYNC_KIND_FULL,
  syncDeadlineMs,
  syncFirstAvailableSource,
} = require("./lib/spot-sync-schedule");
const {
  placemarksFingerprint,
  comparableRunStartMs,
  findRemovedSpots,
} = require("./lib/spot-sync-removals");
const {
  selectDueEventSources,
  syncDueSources,
} = require("./lib/event-sync-schedule");
const {describeEventSyncError} = require("./lib/event-sync-error");
const {
  SOURCE_KIND_SPOT,
  SOURCE_KIND_EVENT,
  SYNC_TYPE_EVENT,
  TRIGGER_MANUAL,
  TRIGGER_SCHEDULED,
  TRIGGER_RESUME,
  resolveRunIdFromSource,
  createSyncRun,
  bumpInvocation,
  persistRunningProgress,
  finalizeSyncRunSucceeded,
  failSyncRun,
  restoreSpotProgressFromRun,
  emptySpotStats,
  pruneOldSyncRuns,
} = require("./lib/sync-runs");
const {
  MODE_START,
  MODE_RESUME,
  isSpotSyncLockError,
  acquireSpotSyncLock,
} = require("./lib/spot-sync-lock");
const {createImagePipeline} = require("./lib/image-pipeline");
const {
  getPublicUrl,
  downloadAndUploadImage,
  downloadAndUploadYoutubeThumbnail,
  ensureSpotImages,
} = createImagePipeline({db, bucket, FieldValue});
const {
  normalizeFolderList,
  applyFolderFilter,
  sortFoldersByIncludeOrder,
} = require("./lib/folder-filter");
const {
  EVENT_SYNC_SOURCE_TYPE_SQUARESPACE_CALENDAR,
  EVENT_SYNC_SOURCE_TYPE_BOOMTECH_PUBLISHED_CALENDAR,
  EVENT_SYNC_SOURCE_TYPE_WIX_EVENTS_CALENDAR,
  EVENT_SYNC_SOURCE_TYPE_JUMP_EVENTS_NL,
  EVENT_SYNC_SOURCE_TYPE_MOMENCE_HOST_SCHEDULE,
  EVENT_SYNC_SOURCE_TYPE_EVENTBRITE_COLLECTION,
  EVENT_SYNC_SOURCE_TYPE_STREEM_PARKOUR,
  EVENT_SYNC_SOURCE_TYPE_PARKOUR_SCORE,
  EVENT_SYNC_SOURCE_TYPE_SUPA_TAKEOVER,
  hasExternalEventAddressChanged,
  hasExternalEventContentChanges,
  hasExternalEventPlaceFields,
  hasStoredEventCoordinates,
  parseExternalEventsFromIcs,
  parseExternalEventsFromSquarespace,
  parseExternalEventsFromBoomTechPublishedCalendar,
  parseExternalEventsFromWixEvents,
  parseExternalEventsFromJumpEvents,
  parseExternalEventsFromMomence,
  buildExternalEventKey,
  partitionExternalEventsByKey,
  shouldGeocodeExternalEventAddress,
  normalizeEventSyncSourceDefaultTimeZone,
  normalizeEventSyncSourceType,
  dropDirectLocationForLinkedSpots,
} = require("./lib/event-sync");
const {
  fetchSquarespaceCalendarEvents,
  normalizeSquarespaceEventsPageUrl,
  squarespaceEventsPublicUrl,
} = require("./lib/squarespace-events");
const {
  fetchWixEventsCalendarEvents,
  normalizeWixEventsPageUrl,
  wixEventsPublicUrl,
} = require("./lib/wix-events");
const {
  buildSourceLogoStoragePath,
  savePublicSourceLogo,
  deleteSourceLogoAtPath,
  decodeSourceLogoUpload,
} = require("./lib/source-logo");
const {
  fetchJumpEventsCalendarEvents,
  normalizeJumpEventsFeedUrl,
  jumpEventsPublicUrl,
} = require("./lib/jump-events");
const {
  fetchMomenceHostSchedule,
  normalizeMomenceFeedUrl,
  resolveMomenceFeedUrl,
} = require("./lib/momence");
const {
  normalizeEventbriteCollectionUrl,
  parseEventbriteCollectionHtml,
  resolveEventbriteLocations,
} = require("./lib/eventbrite");
const {
  normalizeStreemParkourFeedUrl,
  parseStreemParkourHtml,
  streemParkourPublicUrl,
} = require("./lib/streem-parkour");
const {
  fetchParkourScoreEvents,
  normalizeParkourScoreFeedUrl,
  linkParkourScoreSpots,
  parkourScorePublicUrl,
  parseExternalEventsFromParkourScore,
} = require("./lib/parkour-score");
const {
  fetchSupaTakeoverTakeovers,
  normalizeSupaTakeoverFeedUrl,
  parseExternalEventsFromSupaTakeover,
  resolveSupaTakeoverTimeZones,
  supaTakeoverPublicUrl,
} = require("./lib/supa-takeover");
const {
  deleteEventMapPins,
  materializeEventLocationAndPins,
  rematerializeEventsForSpotList,
  rematerializeEventsForSpot,
  spotLocationFieldsChanged,
  onlyResolvedLocationChanged,
  isEventPast,
} = require("./lib/event-map-pins");
const {buildDuplicateReviewUpdate} = require("./lib/event-duplicate-review");
const {
  buildDuplicateReviewUpdate: buildSpotDuplicateReviewUpdate,
} = require("./lib/spot-duplicate-review");
const {executeEventsInBoundsQuery} = require("./lib/events-in-bounds");
const {
  syncSpotAddedActivity,
  syncSpotPhotoAddedActivity,
  syncSpotCheckInActivity,
  syncSpotRatedActivity,
  syncRatingActorPreview,
  syncSpotTrainingPlanActivity,
  syncEventEndedActivity,
  syncCommunityActivityForSpotChange,
  sweepPastEventMapPinsForCommunityActivity,
  executeCommunityActivityInBoundsQuery,
  backfillCommunityActivity,
} = require("./lib/community-activity");
const {
  lookupTimeZoneFromCoordinates,
} = require("./lib/timezone-lookup");
const {
  resolveTimedEventTimeZonesFromLocation,
} = require("./lib/event-location-time-zone");
const {
  LOCATION_QUERY_CACHE_COLLECTION,
  buildGeocodeQueryUrl,
  isCachedLocationUsable,
  locationQueryCacheId,
  normalizeLanguage,
  normalizeLocationQuery,
  parseGeocodeQueryResponse,
} = require("./lib/location-query-cache");

/**
 * Set to true once the app sends App Check tokens (see README), to reject
 * Places/geocoding callables from clients without a valid token. While false,
 * requests without a token are only logged as "placesAppCheck.missing", so
 * you can watch that log drop to zero before switching enforcement on.
 */
const ENFORCE_PLACES_APP_CHECK = false;

/**
 * Checks the App Check token on callables that spend Google Maps quota
 * (Places, Geocoding and Time Zone).
 * @param {Object} request - Callable request.
 * @param {string} fn - Function name for logging.
 */
function assertPlacesAppCheck(request, fn) {
  if (request.app) return;
  // The emulator suite never enforces, so local runs keep working.
  const isEmulator = process.env.FUNCTIONS_EMULATOR === "true";
  if (ENFORCE_PLACES_APP_CHECK && !isEmulator) {
    logger.warn("placesAppCheck.rejected", {fn});
    throw new HttpsError("failed-precondition", "App Check token required");
  }
  logger.info("placesAppCheck.missing", {fn});
}
const {
  buildUserContributionStats,
  getUserContributionStats,
} = require("./lib/user-contribution-stats");
const {
  handleEventInterestWritten,
  handleEventDuplicateOfChanged,
  recomputeAllEventInterestAggregates,
} = require("./lib/event-interest-stats");
const {
  handleSpotCheckInWrittenForTrainingStats,
  refreshExistingSpotTrainingStats,
  recomputeAllSpotTrainingStats,
} = require("./lib/spot-training-stats");
const {
  getOrCreateCalendarFeed,
  regenerateCalendarFeed,
  resolveUserIdFromCalendarToken,
  extractCalendarTokenFromPath,
  buildIcsForUser,
} = require("./lib/user-calendar-feed");
const {
  computeSpotRatingAggregates,
} = require("./lib/spot-rating-stats");

const {writeAuditLog, resolveAuditActor} = require("./lib/audit-log");

// Import shared HTML template
const {generateHtmlPage} = require("./html-template");
const {
  buildSpotSeoContent,
  parseJumpflixIds,
} = require("./lib/spot-seo-content");
const {
  buildEventSeoContent,
  MAX_LINKED_SPOTS,
} = require("./lib/event-seo-content");

// Import sitemap generation functions
const {
  generateAllSitemaps,
  getSitemapFromStorage,
} = require("./generate-sitemaps");

const {
  generateAboutSnapshotsAndDispatch,
} = require("./generate-about-snapshots");
const {spotListAboutSlug} = require("./lib/about-snapshots");
const {
  inviteToSpotList,
  respondToSpotListInvite,
  updateSpotListMemberRole,
  removeSpotListMember,
} = require("./lib/spot-list-sharing");
const {deliverNotifications} = require("./lib/deliver-notification");
const {
  buildPublicProfile,
  publicProfilesEqual,
} = require("./lib/public-profile");
const {
  backfillUserStats,
  handleUserStatsSourceWrite,
} = require("./lib/user-stats");
const {buildYearReviewData} = require("./lib/year-review-data");
const {renderYearReviewCard} = require("./lib/year-review-card");
const {sendBrevoEmail} = require("./lib/brevo");
const {
  createYearReviewCampaign,
  cancelCampaign: cancelEmailCampaignById,
  prepareYearReviewMessage,
  processDueCampaigns,
} = require("./lib/email-campaigns");
const {
  verifyUnsubscribeParams,
  setEmailCategory,
} = require("./lib/email-preferences");
const {unsubscribePageHtml} = require("./lib/year-review-email");
const {resolveCardLocale, leadSentence} = require("./lib/year-review-copy");
const {
  parseReviewYear,
  normalizeHandle: normalizeYearReviewHandle,
  parseYearReviewCardRequest,
  parseYearReviewPagePath,
  yearReviewPath,
  serializeYearReview,
} = require("./lib/year-review-request");

/** App description appended to spot, list, and user page meta descriptions */
const APP_DESCRIPTION = "Discover, map, and share the best parkour spots worldwide with community photos, ratings, and local tips for your next training session.";

/**
 * Browser tab title for spot detail pages (matches Flutter web SpotDetailScreen).
 * @param {Object} spot
 * @return {string}
 */
function spotTitleWithLocation(spot) {
  const siteSuffix = "Parkour·Spot";
  const name = spot.name;
  const parts = [];
  const city = spot.city != null ? String(spot.city).trim() : "";
  if (city.length > 0) parts.push(city);
  const cc = spot.countryCode != null ? String(spot.countryCode).trim() : "";
  if (cc.length > 0) parts.push(cc.toUpperCase());
  const loc = parts.join(", ");
  if (loc.length === 0) return `${name} - ${siteSuffix}`;
  return `${name} · ${loc} - ${siteSuffix}`;
}

/**
 * Event share/browser description (matches Flutter web event detail metadata).
 * @param {Object} event
 * @param {string} siteName
 * @return {string}
 */
function buildEventMetaDescription(event, siteName = "Parkour·Spot") {
  const eventTitle = event && event.title ? String(event.title).trim() : "";
  const rawDescription = event && typeof event.description === "string" ?
    event.description.trim() :
    "";
  const fallbackDescription = eventTitle.length > 0 ?
    `View details, location, and linked spots for ${eventTitle} on ${siteName}` :
    `View details, location, and linked spots for this parkour event on ${siteName}`;
  const baseDescription = rawDescription.length > 0 ?
    clipForMeta(rawDescription) :
    fallbackDescription;
  return `${baseDescription} — ${APP_DESCRIPTION}`;
}

/**
 * Helper: perform geocoding for given lat/lng
 * @param {number} latitude - The latitude coordinate
 * @param {number} longitude - The longitude coordinate
 * @param {string} apiKey - The Google Maps API key
 * @return {Promise<Object>} Geocoding result
 */
async function geocodeLatLng(latitude, longitude, apiKey) {
  const geocodingUrl = `https://maps.googleapis.com/maps/api/geocode/json?latlng=${latitude},${longitude}&key=${apiKey}`;
  const response = await new Promise((resolve, reject) => {
    https
        .get(geocodingUrl, (res) => {
          let data = "";
          res.on("data", (chunk) => (data += chunk));
          res.on("end", () => {
            try {
              resolve(JSON.parse(data));
            } catch (e) {
              reject(e);
            }
          });
        })
        .on("error", reject);
  });

  if (
    response.status === "OK" &&
    response.results &&
    response.results.length > 0
  ) {
    const result = response.results[0];
    const address = result.formatted_address;

    let city = null;
    let countryCode = null;
    if (Array.isArray(result.address_components)) {
      const components = result.address_components;
      const countryComp = components.find(
          (c) => c.types && c.types.includes("country"),
      );
      if (countryComp && countryComp.short_name) {
        countryCode = countryComp.short_name;
      }
      const cityTypesPriority = [
        "locality",
        "postal_town",
        "administrative_area_level_2",
        "administrative_area_level_1",
      ];
      for (const t of cityTypesPriority) {
        const comp = components.find(
            (c) => c.types && c.types.includes(t),
        );
        if (comp && comp.long_name) {
          city = comp.long_name;
          break;
        }
      }
    }

    return {success: true, address, city, countryCode};
  }

  return {
    success: false,
    error: response.error_message || "No address found for coordinates",
  };
}

// ========== Social sharing: Dynamic per-spot Open Graph/Twitter meta ==========
/**
 * HTTP function that serves an HTML page with dynamic Open Graph and Twitter
 * meta tags for spot detail URLs. It also boots the Flutter web app so that
 * normal users see the app, while crawlers read the meta tags.
 */
exports.spotPage = onRequest({region: "europe-west1"}, async (req, res) => {
  try {
    const originalUrl = req.originalUrl || req.url || "/";
    // Use parkour.spot domain for canonical URLs and meta tags, even if called from .run.app
    const host = req.headers.host || "parkour.spot";
    const canonicalHost = host.includes("parkour.spot") ? host : "parkour.spot";
    const fullUrl = `https://${canonicalHost}${originalUrl}`;

    const pathname = (() => {
      try {
        const u = new URL(fullUrl);
        return u.pathname;
      } catch (_) {
        return req.path || "/";
      }
    })();

    // Check if this is a location URL (1 or 2 segments) vs spot URL (3 segments)
    const pathSegments = pathname.split("/").filter((segment) => segment.length > 0);
    const isLocationUrl = pathSegments.length === 1 || pathSegments.length === 2;
    const isSpotUrl = pathSegments.length === 3;

    let spot = null;
    let locationInfo = null;
    let jumpflixVideoDocs = [];

    if (isSpotUrl) {
      // Handle spot detail URLs
      const spotId = extractSpotIdFromPath(pathname);
      if (spotId) {
        const [snap, jumpflixMapSnap] = await Promise.all([
          db.collection("spots").doc(spotId).get(),
          db.collection("spotJumpflixVideos").doc(spotId).get(),
        ]);
        if (snap.exists) {
          spot = {id: snap.id, ...snap.data()};
        }
        const jumpflixIds = parseJumpflixIds(
            jumpflixMapSnap.exists ? jumpflixMapSnap.data() : null,
        );
        if (jumpflixIds.length > 0) {
          const refs = jumpflixIds.map((id) =>
            db.collection("jumpflixVideos").doc(String(id)),
          );
          const videoSnaps = await db.getAll(...refs);
          jumpflixVideoDocs = videoSnaps
              .filter((doc) => doc.exists)
              .map((doc) => {
                const data = doc.data() || {};
                return {
                  id: doc.id,
                  title: data.title,
                  url: data.url,
                };
              });
        }
      }
    } else if (isLocationUrl) {
      // Handle location URLs: /gb or /gb/london
      const countryCode = pathSegments[0] ? pathSegments[0].toUpperCase() : null;
      const citySlug = pathSegments[1];

      // Validate country code (2 letters)
      if (countryCode && countryCode.length === 2 && /^[A-Z]{2}$/.test(countryCode)) {
        // Check if country code actually exists
        const countryNameRaw = countries.getName(countryCode, "en");
        if (!countryNameRaw) {
          // Country code doesn't exist, redirect to /explore
          res.redirect(302, "/explore");
          return;
        }

        if (citySlug) {
          // City + country URL: /gb/london
          // Decode and capitalize city name
          const decodedCity = decodeURIComponent(citySlug);
          const cityName = decodedCity.split(" ").map((word) => {
            if (word.length === 0) return word;
            return word[0].toUpperCase() + word.substring(1).toLowerCase();
          }).join(" ");

          // When city is present, don't use "the" article before country name
          const countryName = getCountryNameWithArticle(countryCode, false);

          locationInfo = {
            city: cityName,
            countryCode: countryCode,
            countryName: countryName,
          };
        } else {
          // Country only URL: /gb - use "the" article when appropriate
          const countryName = getCountryNameWithArticle(countryCode, true);

          locationInfo = {
            countryCode: countryCode,
            countryName: countryName,
          };
        }
      }
    }

    // Generate canonical URL
    let canonicalUrl = fullUrl;
    if (spot && spot.id && isSpotUrl) {
      const canonicalPath = spotPath(spot.id, spot.countryCode, spot.city);
      canonicalUrl = `https://${canonicalHost}${canonicalPath}`;
    } else if (locationInfo) {
      // Use the current URL as canonical for location pages
      canonicalUrl = fullUrl;
    }

    // Generate breadcrumb data
    const breadcrumbs = [];
    breadcrumbs.push({name: "Home", url: "/"});

    if (locationInfo || spot) {
      const countryCodeValue = locationInfo?.countryCode || spot?.countryCode;
      const countryCode = countryCodeValue ? countryCodeValue.toUpperCase() : null;
      // Always use country name without article for breadcrumbs
      const countryName = countryCode ? getCountryNameWithArticle(countryCode, false) : null;

      if (countryCode && countryName) {
        breadcrumbs.push({
          name: countryName,
          url: `/${countryCode.toLowerCase()}`,
        });
      }
    }

    if ((locationInfo?.city || spot?.city) && (locationInfo?.countryCode || spot?.countryCode)) {
      const countryCodeValue = locationInfo?.countryCode || spot?.countryCode;
      const countryCode = countryCodeValue ? countryCodeValue.toLowerCase() : null;
      const cityName = locationInfo?.city || spot?.city;
      const citySlug = cityName ? slugify(cityName) : "";

      if (countryCode && citySlug) {
        breadcrumbs.push({
          name: cityName,
          url: `/${countryCode}/${citySlug}`,
        });
      }
    }

    if (spot && spot.name && spot.id) {
      breadcrumbs.push({
        name: spot.name,
        url: spotPath(spot.id, spot.countryCode, spot.city),
      });
    }

    const siteName = "Parkour·Spot";
    const defaultTitle = `${siteName}`;
    const defaultImage = `https://${canonicalHost}/ParkourSpot-Featured.png`;

    // Generate title and description based on URL type
    let title = defaultTitle;
    let description = "Discover, map, and share the best parkour spots worldwide with community photos, ratings, and local tips for your next training session.";

    if (spot && spot.name) {
      // Spot detail page
      title = spotTitleWithLocation(spot);
      description = buildDescription(spot) + " — " + APP_DESCRIPTION;
    } else if (locationInfo) {
      // Location page
      if (locationInfo.city) {
        title = `Best parkour spots in ${locationInfo.city}, ${locationInfo.countryName}`;
        description = `Discover the best parkour spots in ${locationInfo.city}, ${locationInfo.countryName}. Find training locations, share your favorite spots, and connect with the parkour community.`;
      } else {
        title = `Best parkour spots in ${locationInfo.countryName}`;
        description = `Discover the best parkour spots in ${locationInfo.countryName}. Find training locations, share your favorite spots, and connect with the parkour community.`;
      }
    }

    // Determine current page type and metadata for structured data
    let pageType = null;
    let pageName = null;
    let pageDescription = null;
    let pageAddress = null;

    if (spot && spot.name) {
      // Spot detail page
      pageType = "SportsActivityLocation";
      pageName = spot.name;
      pageDescription = description;
      // Extract address if available
      if (spot.address) {
        const addr = String(spot.address).trim();
        if (addr.length > 0) {
          pageAddress = addr;
        }
      }
    } else if (locationInfo) {
      // Location page (country or city)
      pageType = "CollectionPage";
      pageName = locationInfo.city ?
        `Best parkour spots in ${locationInfo.city}, ${locationInfo.countryName}` :
        `Best parkour spots in ${locationInfo.countryName}`;
      pageDescription = description;
    }

    let imageUrl = (spot && Array.isArray(spot.imageUrls) && spot.imageUrls.length > 0) ?
      spot.imageUrls[0] :
      defaultImage;

    // For social media previews (og:image), prefer a resized URL that actually exists
    imageUrl = await resolveApiImageUrl(imageUrl, bucket);

    const seoContent = spot ? buildSpotSeoContent({
      spot: spot,
      breadcrumbs: breadcrumbs,
      jumpflixVideos: jumpflixVideoDocs,
      canonicalHost: canonicalHost,
    }) : null;

    let pageGeo = null;
    let pageAggregateRating = null;
    let pageSubjectOf = null;
    if (seoContent) {
      if (seoContent.latitude != null && seoContent.longitude != null) {
        pageGeo = {
          latitude: seoContent.latitude,
          longitude: seoContent.longitude,
        };
      }
      if (seoContent.rating) {
        pageAggregateRating = {
          ratingValue: seoContent.rating.value,
          ratingCount: seoContent.rating.count,
        };
      }
      const subjectOf = [];
      for (const film of seoContent.jumpflixVideos) {
        subjectOf.push({
          name: film.title,
          url: film.url,
          type: "Movie",
        });
      }
      for (const video of seoContent.youtubeVideos) {
        subjectOf.push({
          name: video.title,
          url: video.url,
          type: "VideoObject",
        });
      }
      if (subjectOf.length > 0) {
        pageSubjectOf = subjectOf;
      }
    }

    // Basic caching for crawlers and share scrapers
    res.set("Cache-Control", "public, max-age=300, s-maxage=600");
    res.set("Content-Type", "text/html; charset=utf-8");

    const html = generateHtmlPage({
      title: title,
      description: description,
      image: imageUrl,
      url: canonicalUrl,
      siteName: siteName,
      isDynamic: true,
      canonicalHost: canonicalHost,
      breadcrumbs: breadcrumbs,
      pageType: pageType,
      pageName: pageName,
      pageDescription: pageDescription,
      pageAddress: pageAddress,
      pageGeo: pageGeo,
      pageAggregateRating: pageAggregateRating,
      pageImage: imageUrl,
      pageSubjectOf: pageSubjectOf,
      seoContent: seoContent,
    });

    res.status(200).send(html);
  } catch (err) {
    console.error("spotPage error", err);
    res.status(500).send("Internal Server Error");
  }
});

// ========== Social sharing: Dynamic User, Spot List, and Event OG/Twitter meta ==========
/**
 * HTTP function that serves HTML with dynamic Open Graph/Twitter meta tags for
 * /user/:id, /list/:id, and /event/:id URLs. Boots the Flutter web app for
 * normal users; crawlers read the meta tags for share previews.
 */
exports.userAndListPage = onRequest({region: "europe-west1"}, async (req, res) => {
  try {
    const originalUrl = req.originalUrl || req.url || "/";
    const host = req.headers.host || "parkour.spot";
    const canonicalHost = host.includes("parkour.spot") ? host : "parkour.spot";
    const fullUrl = `https://${canonicalHost}${originalUrl}`;

    const pathname = (() => {
      try {
        const u = new URL(fullUrl);
        return u.pathname;
      } catch (_) {
        return req.path || "/";
      }
    })();

    const pathSegments = pathname.split("/").filter((s) => s.length > 0);

    const siteName = "Parkour·Spot";
    const defaultTitle = siteName;
    const defaultDescription = APP_DESCRIPTION;
    const defaultImage = `https://${canonicalHost}/ParkourSpot-Featured.png`;

    let title = defaultTitle;
    let description = defaultDescription;
    let imageUrl = defaultImage;
    const breadcrumbs = [{name: "Home", url: "/"}];
    let seoContent = null;
    let pageType = null;
    let pageName = null;
    let pageDescription = null;
    let pageAddress = null;
    let pageGeo = null;
    let pageStartDate = null;
    let pageEndDate = null;
    let pageEventWebsiteUrl = null;
    let pageLocationName = null;

    // /user/:userIdOrUsername
    if (pathSegments[0] === "user" && pathSegments.length >= 2) {
      const userIdOrUsername = pathSegments[1];
      let userDoc = null;

      if (userIdOrUsername.length === 28) {
        const snap = await db.collection("users").doc(userIdOrUsername).get();
        if (snap.exists) userDoc = {id: snap.id, ...snap.data()};
      }
      if (!userDoc) {
        const q = await db.collection("users")
            .where("username", "==", userIdOrUsername.toLowerCase())
            .limit(1)
            .get();
        if (!q.empty) {
          const d = q.docs[0];
          userDoc = {id: d.id, ...d.data()};
        }
      }

      if (userDoc && (userDoc.isPublicProfile !== false)) {
        const displayName = userDoc.displayName || userDoc.username || "User";
        title = `${displayName} - ${siteName}`;
        description = `View ${displayName}'s parkour spots and lists on ${siteName} — ${APP_DESCRIPTION}`;
        if (userDoc.photoURL && typeof userDoc.photoURL === "string" &&
            userDoc.photoURL.trim().length > 0) {
          imageUrl = userDoc.photoURL.trim();
        }
        breadcrumbs.push({name: displayName, url: `/user/${userIdOrUsername}`});
        if (pathSegments[2] === "added" &&
            userDoc.isAddedSpotsListPublic === true) {
          title = `Added by ${displayName} - ${siteName}`;
          description = `Parkour spots added by ${displayName} on ${siteName} — ${APP_DESCRIPTION}`;
          breadcrumbs.push({
            name: `Added by ${displayName}`,
            url: `/user/${userIdOrUsername}/added`,
          });
        }
        if (pathSegments[2] === "rated" &&
            userDoc.isRatedSpotsListPublic === true) {
          title = `Rated by ${displayName} - ${siteName}`;
          description = `Parkour spots rated by ${displayName} on ${siteName} — ${APP_DESCRIPTION}`;
          breadcrumbs.push({
            name: `Rated by ${displayName}`,
            url: `/user/${userIdOrUsername}/rated`,
          });
        }
      }
    }

    // /year/:year/:user — the share preview shows the square card.
    const yearReviewPage = parseYearReviewPagePath(pathSegments);
    if (yearReviewPage) {
      try {
        const review = await buildYearReviewData(db, {
          userIdOrUsername: yearReviewPage.handle,
          year: yearReviewPage.year,
        });
        if (review) {
          const locale = resolveCardLocale(review.preferredLocale);
          const sentence = leadSentence({
            locale,
            year: review.year,
            name: review.name,
            kind: review.lead.kind,
            count: review.lead.count,
            places: review.places,
          });
          const name = review.name || siteName;
          title = `${name} · ${review.year} - ${siteName}`;
          description = `${sentence.before}${sentence.emphasis}${sentence.after}.`;
          imageUrl = `https://${canonicalHost}${yearReviewPath(review, "square.jpg")}`;
          breadcrumbs.push({name: `${name} · ${review.year}`, url: yearReviewPath(review)});
        }
      } catch (error) {
        console.error("userAndListPage year review meta failed", error);
      }
    }

    // /list/:listId
    if (pathSegments[0] === "list" && pathSegments.length >= 2) {
      const listId = pathSegments[1];
      const listSnap = await db.collection("spotLists").doc(listId).get();

      if (listSnap.exists) {
        const list = {id: listSnap.id, ...listSnap.data()};
        const visibility = list.visibility || "unlisted";

        if (visibility !== "private") {
          const listName = list.name || "Spot list";
          const spotIds = Array.isArray(list.spotIds) ? list.spotIds : [];
          const spotCount = spotIds.length;

          title = `${listName} - ${siteName}`;
          const rawListDesc = list.description && list.description.trim().length > 0 ?
            list.description.trim() :
            `A curated list of ${spotCount} parkour spot${spotCount === 1 ? "" : "s"} on ${siteName}`;
          description = clipForMeta(rawListDesc) + " — " + APP_DESCRIPTION;

          // Use first spot's image if available
          if (spotIds.length > 0) {
            const firstSpotSnap = await db.collection("spots").doc(spotIds[0]).get();
            if (firstSpotSnap.exists) {
              const spotData = firstSpotSnap.data();
              const urls = spotData?.imageUrls;
              if (Array.isArray(urls) && urls.length > 0) {
                imageUrl = await resolveApiImageUrl(urls[0], bucket);
              }
            }
          }

          breadcrumbs.push({name: listName, url: `/list/${listId}`});
        }
      }
    }

    // /event/:eventId
    if (pathSegments[0] === "event" && pathSegments.length >= 2) {
      const eventId = pathSegments[1];
      const eventSnap = await db.collection("events").doc(eventId).get();
      if (eventSnap.exists) {
        const event = {id: eventSnap.id, ...eventSnap.data()};
        const eventTitle =
          typeof event.title === "string" && event.title.trim().length > 0 ?
          event.title.trim() :
          "Parkour event";
        title = `${eventTitle} - ${siteName}`;
        description = buildEventMetaDescription(event, siteName);

        const eventImageUrls = Array.isArray(event.imageUrls) ?
          event.imageUrls :
          [];
        if (eventImageUrls.length > 0 &&
            typeof eventImageUrls[0] === "string" &&
            eventImageUrls[0].trim().length > 0) {
          imageUrl = await resolveApiImageUrl(eventImageUrls[0].trim(), bucket);
        }

        breadcrumbs.push({name: eventTitle, url: `/event/${eventId}`});

        const spotIds = Array.isArray(event.spotIds) ?
          event.spotIds
              .filter((id) => typeof id === "string" && id.trim())
              .map((id) => id.trim())
              .slice(0, MAX_LINKED_SPOTS) :
          [];
        let linkedSpotDocs = [];
        if (spotIds.length > 0) {
          const refs = spotIds.map((id) => db.collection("spots").doc(id));
          const spotSnaps = await db.getAll(...refs);
          linkedSpotDocs = spotSnaps
              .filter((doc) => doc.exists)
              .map((doc) => ({id: doc.id, ...doc.data()}));
        }

        seoContent = buildEventSeoContent({
          event: event,
          breadcrumbs: breadcrumbs,
          linkedSpots: linkedSpotDocs,
          canonicalHost: canonicalHost,
        });

        if (seoContent) {
          pageType = "Event";
          pageName = seoContent.title;
          pageDescription = seoContent.description || description;
          pageAddress = seoContent.address;
          pageStartDate = seoContent.startDateIso;
          pageEndDate = seoContent.endDateIso;
          pageEventWebsiteUrl = seoContent.websiteUrl;
          pageLocationName = seoContent.locationLine || seoContent.title;
          if (seoContent.latitude != null && seoContent.longitude != null) {
            pageGeo = {
              latitude: seoContent.latitude,
              longitude: seoContent.longitude,
            };
          }
        }
      }
    }

    res.set("Cache-Control", "public, max-age=300, s-maxage=600");
    res.set("Content-Type", "text/html; charset=utf-8");

    const html = generateHtmlPage({
      title,
      description,
      image: imageUrl,
      url: fullUrl,
      siteName,
      isDynamic: true,
      canonicalHost,
      breadcrumbs,
      pageType,
      pageName,
      pageDescription,
      pageAddress,
      pageGeo,
      pageImage: imageUrl,
      pageStartDate,
      pageEndDate,
      pageEventWebsiteUrl,
      pageLocationName,
      seoContent,
    });

    res.status(200).send(html);
  } catch (err) {
    console.error("userAndListPage error", err);
    res.status(500).send("Internal Server Error");
  }
});

/**
 * Queues a batched update and flushes when needed.
 * @param {Object} batchState
 * @param {FirebaseFirestore.DocumentReference} docRef
 * @param {Object} updateData
 * @return {Promise<void>}
 */
async function queueBatchUpdate(batchState, docRef, updateData) {
  batchState.batch.update(docRef, updateData);
  batchState.operationCount += 1;
  if (batchState.operationCount >= 450) {
    await batchState.batch.commit();
    batchState.batch = db.batch();
    batchState.operationCount = 0;
  }
}

/**
 * Flushes pending batched writes if any remain.
 * @param {Object} batchState
 * @return {Promise<void>}
 */
async function commitPendingBatch(batchState) {
  if (batchState.operationCount > 0) {
    await batchState.batch.commit();
    batchState.batch = db.batch();
    batchState.operationCount = 0;
  }
}

// ========== Ranked Spots within Bounds ==========
/**
 * Shared query logic for top spots in bounds. Used by getTopSpotsInBounds callable
 * and the spots-in-bounds API endpoint.
 * @param {Object} params - minLat, maxLat, minLng, maxLng, limit, hasImages,
 *   filterArea, spotSource, folders, folder, spotAccess, spotFacilities*,
 *   goodFor, spotFeatures
 * @return {Promise<{success: boolean, totalCount: number, averageWilson: number,
 *   shownCount: number, spots: Array}|{success: boolean, error: string}>}
 */
async function executeTopSpotsInBoundsQuery(params) {
  const {
    minLat,
    maxLat,
    minLng,
    maxLng,
    limit = 100,
    hasImages = false,
    spotSource = null,
    folder = null,
    folders = null,
    filterArea = null,
    spotAccess = null,
    spotFacilitiesCovered = null,
    spotFacilitiesLighting = null,
    spotFacilitiesWaterTap = null,
    spotFacilitiesToilet = null,
    spotFacilitiesParking = null,
    goodFor = null,
    spotFeatures = null,
  } = params || {};

  if (
    typeof minLat !== "number" ||
    typeof maxLat !== "number" ||
    typeof minLng !== "number" ||
    typeof maxLng !== "number"
  ) {
    throw new Error("minLat, maxLat, minLng, maxLng are required numbers");
  }

  const normalizeLongitude = (lng) => {
    return ((lng + 180) % 360 + 360) % 360 - 180;
  };

  const normalizedMinLng = normalizeLongitude(minLng);
  const normalizedMaxLng = normalizeLongitude(maxLng);
  const isFullWrap = normalizedMinLng === normalizedMaxLng;

  let spansEntireGlobe = false;
  let crossesDateline = false;
  let lngSpan = null;

  if (isFullWrap) {
    spansEntireGlobe = true;
  } else {
    if (normalizedMinLng > normalizedMaxLng) {
      lngSpan = (180 - normalizedMinLng) + (normalizedMaxLng - (-180));
    } else {
      const rawSpan = maxLng - minLng;
      lngSpan = rawSpan >= 360 ? rawSpan : normalizedMaxLng - normalizedMinLng;
    }
    spansEntireGlobe = lngSpan >= 360;
    crossesDateline = !spansEntireGlobe && normalizedMinLng > normalizedMaxLng;
  }

  let averageWilson = 0;
  try {
    const settingsSnap = await db
        .collection("settings")
        .where("name", "==", "wilsonLowerBoundAvg")
        .limit(1)
        .get();
    if (!settingsSnap.empty) {
      const v = settingsSnap.docs[0].data().value;
      if (typeof v === "number") averageWilson = v;
      else if (v && typeof v === "object" && typeof v.toNumber === "function") {
        averageWilson = v.toNumber();
      }
    }
  } catch (avgErr) {
    console.warn("Failed to load wilsonLowerBoundAvg, defaulting to 0", avgErr);
  }

  const projection = [
    "name",
    "description",
    "latitude",
    "longitude",
    "address",
    "city",
    "countryCode",
    "imageUrls",
    "tags",
    "spotSource",
    "spotSourceName",
    "spotSourceRemoved",
    "spotSourceRemovedAt",
    "folderName",
    "averageRating",
    "ratingCount",
    "wilsonLowerBound",
    "createdAt",
    "updatedAt",
    "ranking",
    "spotAccess",
    "spotFacilities",
    "goodFor",
    "spotFeatures",
  ];

  const maxItems = Math.max(0, Math.min(200, Number(limit) || 100));

  let normalizedFolders = null;
  if (folders && Array.isArray(folders) && folders.length > 0 &&
      spotSource !== null && spotSource !== undefined) {
    normalizedFolders = folders
        .filter((f) => f && typeof f === "string" && f.trim().length > 0)
        .map((f) => String(f).trim());
    if (normalizedFolders.length === 0) normalizedFolders = null;
  } else if (folder && typeof folder === "string" && folder.trim().length > 0 &&
      spotSource !== null && spotSource !== undefined) {
    normalizedFolders = [String(folder).trim()];
  }

  const useAmenitiesFilter = filterArea === "amenities" && (
    hasImages === true ||
    (spotAccess && (typeof spotAccess === "string" ||
        (Array.isArray(spotAccess) && spotAccess.length > 0))) ||
    (spotFacilitiesCovered === "yes") ||
    (spotFacilitiesLighting === "yes") ||
    (spotFacilitiesWaterTap === "yes") ||
    (spotFacilitiesToilet === "yes") ||
    (spotFacilitiesParking === "yes") ||
    (goodFor && Array.isArray(goodFor) && goodFor.length > 0) ||
    (spotFeatures && Array.isArray(spotFeatures) && spotFeatures.length > 0)
  );

  const goodForArr = Array.isArray(goodFor) ?
    goodFor.filter((v) => v && typeof v === "string") : [];
  const spotFeaturesArr = Array.isArray(spotFeatures) ?
    spotFeatures.filter((v) => v && typeof v === "string") : [];

  const buildQuery = (lngMin, lngMax) => {
    let query = db
        .collection("spots")
        .where("latitude", ">=", minLat)
        .where("latitude", "<=", maxLat)
        .where("longitude", ">=", lngMin)
        .where("longitude", "<=", lngMax);

    if (useAmenitiesFilter) {
      query = query.where("duplicateOf", "==", null);
      query = query.where("hidden", "==", false);

      const accessValues = Array.isArray(spotAccess) ?
        spotAccess.filter((v) => v && typeof v === "string") :
        (spotAccess && typeof spotAccess === "string" ? [spotAccess] : []);
      if (accessValues.length === 1) {
        query = query.where("spotAccess", "==", accessValues[0]);
      } else if (accessValues.length > 1) {
        query = query.where("spotAccess", "in", accessValues.slice(0, 10));
      }
      if (spotFacilitiesCovered === "yes") {
        query = query.where("spotFacilities.covered", "==", "yes");
      }
      if (spotFacilitiesLighting === "yes") {
        query = query.where("spotFacilities.lighting", "==", "yes");
      }
      if (spotFacilitiesWaterTap === "yes") {
        query = query.where("spotFacilities.water_tap", "==", "yes");
      }
      if (spotFacilitiesToilet === "yes") {
        query = query.where("spotFacilities.toilet", "==", "yes");
      }
      if (spotFacilitiesParking === "yes") {
        query = query.where("spotFacilities.parking", "==", "yes");
      }
      if (goodForArr.length > 0) {
        query = query.where("goodFor", "array-contains-any", goodForArr.slice(0, 10));
      } else if (spotFeaturesArr.length > 0) {
        query = query.where("spotFeatures", "array-contains-any",
            spotFeaturesArr.slice(0, 10));
      }
    } else {
      if (spotSource !== null && spotSource !== undefined) {
        if (spotSource === "") {
          query = query.where("spotSource", "==", null);
        } else {
          query = query.where("spotSource", "==", spotSource);
        }
        if (normalizedFolders && normalizedFolders.length > 0) {
          if (normalizedFolders.length === 1) {
            query = query.where("folderName", "==", normalizedFolders[0]);
          } else {
            query = query.where("folderName", "in", normalizedFolders);
          }
        }
      } else {
        query = query.where("duplicateOf", "==", null);
      }
      query = query.where("hidden", "==", false);
    }

    query = applyHasImagesFilter(
        query,
        filterArea === "amenities" && hasImages,
    );

    return query.orderBy("ranking", "desc");
  };

  let totalCount = 0;
  let spots = [];

  if (spansEntireGlobe) {
    const [snap, count] = await Promise.all([
      buildQuery(-180, 180).select(...projection).limit(maxItems).get(),
      buildQuery(-180, 180).count().get(),
    ]);
    spots = snap.docs.map((d) => ({id: d.id, ...d.data()}));
    totalCount = count.data().count || 0;
  } else if (crossesDateline) {
    const [snap1, snap2, count1, count2] = await Promise.all([
      buildQuery(normalizedMinLng, 180).select(...projection).limit(maxItems).get(),
      buildQuery(-180, normalizedMaxLng).select(...projection).limit(maxItems).get(),
      buildQuery(normalizedMinLng, 180).count().get(),
      buildQuery(-180, normalizedMaxLng).count().get(),
    ]);
    spots = [
      ...snap1.docs.map((d) => ({id: d.id, ...d.data()})),
      ...snap2.docs.map((d) => ({id: d.id, ...d.data()})),
    ];
    totalCount = (count1.data().count || 0) + (count2.data().count || 0);
  } else {
    const [snap, count] = await Promise.all([
      buildQuery(normalizedMinLng, normalizedMaxLng)
          .select(...projection).limit(maxItems).get(),
      buildQuery(normalizedMinLng, normalizedMaxLng).count().get(),
    ]);
    spots = snap.docs.map((d) => ({id: d.id, ...d.data()}));
    totalCount = count.data().count || 0;
  }

  const normalize = (s) => {
    const createdAt = formatDateToISO(s.createdAt) || s.createdAt || null;
    const updatedAt = formatDateToISO(s.updatedAt) || s.updatedAt || null;
    return {...s, createdAt, updatedAt};
  };

  return {
    success: true,
    totalCount,
    averageWilson,
    shownCount: spots.length,
    spots: spots.map(normalize),
  };
}

/**
 * Returns the top N spots within given map bounds ranked by ranking field,
 * along with total count.
 */
exports.getTopSpotsInBounds = onCall(
    {region: "europe-west1", timeoutSeconds: 60, memory: "512MiB"},
    async (request) => {
      try {
        return await executeTopSpotsInBoundsQuery(request.data || {});
      } catch (error) {
        console.error("getTopSpotsInBounds error", error);
        return {success: false, error: error.message};
      }
    },
);

/**
 * Returns event map pins within given map bounds (upcoming / in-progress only).
 */
exports.getEventsInBounds = onCall(
    {region: "europe-west1", timeoutSeconds: 60, memory: "512MiB"},
    async (request) => {
      try {
        return await executeEventsInBoundsQuery(db, request.data || {});
      } catch (error) {
        console.error("getEventsInBounds error", error);
        return {success: false, error: error.message};
      }
    },
);

/**
 * Explore "Community" stream: recent spot/photo/check-in activity and upcoming
 * training plans + events within map bounds (see lib/community-activity.js).
 */
exports.getCommunityActivityInBounds = onCall(
    {region: "europe-west1", timeoutSeconds: 60, memory: "512MiB"},
    async (request) => {
      try {
        return await executeCommunityActivityInBoundsQuery(db, request.data || {});
      } catch (error) {
        console.error("getCommunityActivityInBounds error", error);
        return {success: false, error: error.message};
      }
    },
);

// Admin callable to rebuild communityActivity from source collections.
exports.backfillCommunityActivity = onCall(
    {region: "europe-west1", timeoutSeconds: 540, memory: "512MiB"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {purge = false} = request.data || {};
        const result = await backfillCommunityActivity(db, {purge: purge === true});
        console.log("backfillCommunityActivity:", result);
        return {success: true, ...result};
      } catch (error) {
        console.error("backfillCommunityActivity error:", error);
        throw new HttpsError("internal", error.message);
      }
    },
);

// ========== Ratings Aggregation Helpers ==========
/**
 * Helper function to fetch wilsonLowerBoundAvg from settings
 * @return {Promise<number>} The average Wilson lower bound
 */
async function getWilsonLowerBoundAvg() {
  try {
    const settingsSnap = await db
        .collection("settings")
        .where("name", "==", "wilsonLowerBoundAvg")
        .limit(1)
        .get();
    if (!settingsSnap.empty) {
      const v = settingsSnap.docs[0].data().value;
      if (typeof v === "number") return v;
      if (v && typeof v === "object" && typeof v.toNumber === "function") {
        return v.toNumber();
      }
    }
    return 0;
  } catch (err) {
    console.warn("Failed to load wilsonLowerBoundAvg from settings, defaulting to 0", err);
    return 0;
  }
}

/**
 * Recomputes rating aggregates for a spot and updates the spot document.
 * Includes ratings from the spot itself and from any spots marked as duplicates
 * of it (duplicateOf == spotId). The same user is counted once; latest
 * updatedAt wins.
 * averageRating: mean of ratings (0..5)
 * ratingCount: number of unique users who rated
 * wilsonLowerBound: Wilson score lower bound over normalized stars (0..5)
 * ranking: computed ranking value based on wilsonLowerBound and wilsonLowerBoundAvg
 * @param {string} spotId
 */
async function recomputeSpotRatingAggregates(spotId) {
  try {
    if (!spotId) return;

    // Fetch wilsonLowerBoundAvg from settings
    const wilsonLowerBoundAvg = await getWilsonLowerBoundAvg();

    // Include ratings from this spot and from any spots that are duplicates of it
    const duplicatesSnap = await db
        .collection("spots")
        .where("duplicateOf", "==", spotId)
        .get();
    const duplicateIds = duplicatesSnap.docs.map((d) => d.id);
    const spotIdsToInclude = [spotId, ...duplicateIds];

    // Firestore "in" supports max 30 values; batch if needed
    const IN_QUERY_LIMIT = 30;
    const allRatings = [];
    for (let i = 0; i < spotIdsToInclude.length; i += IN_QUERY_LIMIT) {
      const chunk = spotIdsToInclude.slice(i, i + IN_QUERY_LIMIT);
      const ratingsSnap = await db
          .collection("ratings")
          .where("spotId", "in", chunk)
          .get();
      ratingsSnap.forEach((doc) => allRatings.push(doc.data()));
    }

    const aggregates = computeSpotRatingAggregates(
        allRatings,
        wilsonLowerBoundAvg,
    );

    if (aggregates.empty) {
      // No ratings: set ranking to random value
      await db.collection("spots").doc(spotId).set(
          {
            averageRating: 0,
            ratingCount: 0,
            wilsonLowerBound: 0,
            ranking: Math.random(),
            updatedAt: FieldValue.serverTimestamp(),
          },
          {merge: true},
      );
      return;
    }

    await db
        .collection("spots")
        .doc(spotId)
        .set(
            {
              averageRating: aggregates.averageRating,
              ratingCount: aggregates.ratingCount,
              wilsonLowerBound: aggregates.wilsonLowerBound,
              ranking: aggregates.ranking,
              updatedAt: FieldValue.serverTimestamp(),
            },
            {merge: true},
        );
  } catch (err) {
    console.error(
        "Failed to recompute rating aggregates for spot",
        spotId,
        err,
    );
  }
}

// ========== Admin Callable: Recompute aggregates for all rated spots ==========
exports.recomputeAllRatedSpots = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 540},
    async (_request) => {
      try {
        // Collect unique spotIds from ratings
        const ratingsSnap = await db.collection("ratings").get();
        const uniqueSpotIds = new Set();
        ratingsSnap.forEach((doc) => {
          const data = doc.data();
          const spotId = data && data.spotId;
          if (typeof spotId === "string" && spotId.length > 0) {
            uniqueSpotIds.add(spotId);
          }
        });

        // Include originals of duplicate spots (they aggregate duplicate ratings)
        const duplicatesSnap = await db
            .collection("spots")
            .where("duplicateOf", "!=", null)
            .get();
        duplicatesSnap.forEach((doc) => {
          const dupOf = doc.data()?.duplicateOf;
          if (typeof dupOf === "string" && dupOf.length > 0) {
            uniqueSpotIds.add(dupOf);
          }
        });

        const spotIds = Array.from(uniqueSpotIds);
        let successCount = 0;
        let failCount = 0;

        // Process sequentially to be gentle on Firestore
        for (const spotId of spotIds) {
          try {
            await recomputeSpotRatingAggregates(spotId);
            successCount++;
          } catch (e) {
            console.error("Failed recomputing for", spotId, e);
            failCount++;
          }
        }

        return {
          success: true,
          processed: spotIds.length,
          updated: successCount,
          failed: failCount,
        };
      } catch (error) {
        console.error("recomputeAllRatedSpots error", error);
        return {success: false, error: error.message};
      }
    },
);

// ========== Admin Callable: Recompute Going / Interested totals ==========
exports.recomputeAllEventInterestStats = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);
        const result = await recomputeAllEventInterestAggregates(db);
        return {success: true, ...result};
      } catch (error) {
        console.error("recomputeAllEventInterestStats error", error);
        return {success: false, error: error.message};
      }
    },
);

// ========== Admin Callable: Recompute 90-day spot training stats ==========
exports.recomputeAllSpotTrainingStats = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);
        const result = await recomputeAllSpotTrainingStats(db);
        return {success: true, ...result};
      } catch (error) {
        console.error("recomputeAllSpotTrainingStats error", error);
        return {success: false, error: error.message};
      }
    },
);

// ========== Admin Callable: Recompute spot rankings ==========
exports.recomputeSpotRankings = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 540},
    async (_request) => {
      try {
        // Fetch wilsonLowerBoundAvg from settings once
        const wilsonLowerBoundAvg = await getWilsonLowerBoundAvg();

        // Query all spots
        const spotsSnap = await db.collection("spots").get();

        let processed = 0;
        let updated = 0;
        let failed = 0;

        // Process each spot
        for (const spotDoc of spotsSnap.docs) {
          try {
            processed++;
            const spotData = spotDoc.data();
            const wilsonLowerBound = spotData.wilsonLowerBound || 0;

            let ranking;
            if (wilsonLowerBound === 0) {
              // No ratings: set ranking to random value
              ranking = Math.random();
            } else if (wilsonLowerBound > wilsonLowerBoundAvg) {
              ranking = wilsonLowerBound + 10;
            } else if (wilsonLowerBound < wilsonLowerBoundAvg) {
              ranking = wilsonLowerBound - 10;
            } else {
              // Equal: treat as above average
              ranking = wilsonLowerBound + 10;
            }

            // Update the spot document with ranking field
            await spotDoc.ref.update({
              ranking: Number(ranking.toFixed(4)),
              updatedAt: FieldValue.serverTimestamp(),
            });

            updated++;
          } catch (e) {
            console.error("Failed to recompute ranking for", spotDoc.id, e);
            failed++;
          }
        }

        return {
          success: true,
          processed: processed,
          updated: updated,
          failed: failed,
        };
      } catch (error) {
        console.error("recomputeSpotRankings error", error);
        return {success: false, error: error.message};
      }
    },
);

// ========== Rating Triggers ==========
exports.onRatingCreated = onDocumentCreated(
    {document: "ratings/{ratingId}", region: "europe-west1"},
    async (event) => {
      try {
        const data = event.data.data();
        const spotId = data && data.spotId;
        await recomputeSpotRatingAggregates(spotId);
        const spotDoc = await db.collection("spots").doc(spotId).get();
        const duplicateOf = spotDoc.data()?.duplicateOf;
        if (duplicateOf) {
          await recomputeSpotRatingAggregates(duplicateOf);
        }
      } catch (e) {
        console.error("onRatingCreated error", e);
      }
    },
);

exports.onRatingUpdated = onDocumentUpdated(
    {document: "ratings/{ratingId}", region: "europe-west1"},
    async (event) => {
      try {
        const before = event.data.before.data();
        const after = event.data.after.data();
        const beforeSpotId = before && before.spotId;
        const afterSpotId = after && after.spotId;

        const spotsToRecompute = new Set();
        if (beforeSpotId && beforeSpotId !== afterSpotId) {
          spotsToRecompute.add(beforeSpotId);
        }
        spotsToRecompute.add(afterSpotId);

        for (const spotId of spotsToRecompute) {
          await recomputeSpotRatingAggregates(spotId);
        }

        const originalsToRecompute = new Set();
        for (const spotId of spotsToRecompute) {
          const spotDoc = await db.collection("spots").doc(spotId).get();
          const duplicateOf = spotDoc.data()?.duplicateOf;
          if (duplicateOf) {
            originalsToRecompute.add(duplicateOf);
          }
        }
        for (const originalId of originalsToRecompute) {
          await recomputeSpotRatingAggregates(originalId);
        }
      } catch (e) {
        console.error("onRatingUpdated error", e);
      }
    },
);

exports.onRatingDeleted = onDocumentDeleted(
    {document: "ratings/{ratingId}", region: "europe-west1"},
    async (event) => {
      try {
        const before = event.data && event.data.data();
        const spotId = before && before.spotId;
        await recomputeSpotRatingAggregates(spotId);
        const spotDoc = await db.collection("spots").doc(spotId).get();
        const duplicateOf = spotDoc.data()?.duplicateOf;
        if (duplicateOf) {
          await recomputeSpotRatingAggregates(duplicateOf);
        }
      } catch (e) {
        console.error("onRatingDeleted error", e);
      }
    },
);

// Keep public Going / Interested totals in sync with per-user RSVPs.
exports.onEventInterestWritten = onDocumentWritten(
    {document: "users/{userId}/eventInterests/{eventId}", region: "europe-west1"},
    async (event) => {
      try {
        await handleEventInterestWritten(db, event);
      } catch (e) {
        console.error("onEventInterestWritten error", e);
      }
    },
);

/**
 * @param {string} spotId
 * @return {Promise<void>}
 */
async function deleteSpotSearchTermsForSpot(spotId) {
  const termsSnapshot = await db.collection("spotSearchTerms")
      .where("spotId", "==", spotId)
      .get();
  if (termsSnapshot.empty) return;
  const batch = db.batch();
  termsSnapshot.docs.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();
}

/**
 * @param {string} spotId
 * @param {Object} spotData
 * @return {Promise<number>} Number of terms written.
 */
async function writeSpotSearchTermsForSpot(spotId, spotData) {
  if (!isSpotSearchIndexEligible(spotData)) return 0;
  const name = typeof spotData?.name === "string" ? spotData.name : "";
  const city = typeof spotData?.city === "string" ? spotData.city : "";
  const words = buildSpotSearchWords(name, city);
  if (words.length === 0) return 0;
  const batch = db.batch();
  for (const term of words) {
    const ref = db.collection("spotSearchTerms").doc(spotSearchTermDocId(spotId, term));
    batch.set(ref, {term, spotId});
  }
  await batch.commit();
  return words.length;
}

// Trigger when a new spot is created - index words in spotSearchTerms
exports.onSpotCreated = onDocumentCreated(
    {document: "spots/{spotId}", region: "europe-west1"},
    async (event) => {
      const spotId = event.params.spotId;
      const spotData = event.data.data();
      const wordCount = await writeSpotSearchTermsForSpot(spotId, spotData);
      if (wordCount > 0) {
        const spotName = typeof spotData?.name === "string" ? spotData.name : "";
        console.log("Indexed spot search terms:", {
          spotId,
          name: spotName.slice(0, 40),
          wordCount,
        });
      }
      try {
        await fanOutNearbyNewSpotNotifications({db, FieldValue, spotId, spotData});
      } catch (e) {
        console.error("onSpotCreated nearby notifications error", e);
      }
      try {
        await syncSpotAddedActivity(db, spotId, spotData);
      } catch (e) {
        console.error("onSpotCreated community activity error", e);
      }
    },
);

// Explore Community stream: mirror public check-ins into communityActivity.
exports.onSpotCheckInWrittenForCommunityActivity = onDocumentWritten(
    {document: "spotCheckIns/{checkInId}", region: "europe-west1"},
    async (event) => {
      const checkInId = event.params.checkInId;
      const afterData = event.data && event.data.after.exists ?
        (event.data.after.data() || {}) :
        null;
      try {
        await syncSpotCheckInActivity(db, checkInId, afterData);
      } catch (e) {
        console.error("onSpotCheckInWrittenForCommunityActivity error", {checkInId, e});
      }
    },
);

// Spot detail Community: rolling 90-day check-in volume + public recent trainers.
exports.onSpotCheckInWrittenForTrainingStats = onDocumentWritten(
    {document: "spotCheckIns/{checkInId}", region: "europe-west1"},
    async (event) => {
      const checkInId = event.params.checkInId;
      const beforeData = event.data && event.data.before.exists ?
        (event.data.before.data() || {}) :
        null;
      const afterData = event.data && event.data.after.exists ?
        (event.data.after.data() || {}) :
        null;
      try {
        await handleSpotCheckInWrittenForTrainingStats(
            db,
            beforeData,
            afterData,
        );
      } catch (e) {
        console.error("onSpotCheckInWrittenForTrainingStats error", {checkInId, e});
      }
    },
);

// Explore Community stream: mirror ratings (create + score change) into communityActivity.
// Also denormalize rater displayName/photoURL onto the rating doc for spot UI.
exports.onRatingWrittenForCommunityActivity = onDocumentWritten(
    {document: "ratings/{ratingId}", region: "europe-west1"},
    async (event) => {
      const ratingId = event.params.ratingId;
      const afterData = event.data && event.data.after.exists ?
        (event.data.after.data() || {}) :
        null;
      const beforeData = event.data && event.data.before.exists ?
        (event.data.before.data() || {}) :
        null;
      try {
        await syncSpotRatedActivity(db, ratingId, afterData, {beforeData});
      } catch (e) {
        console.error("onRatingWrittenForCommunityActivity error", {ratingId, e});
      }
      try {
        await syncRatingActorPreview(db, ratingId, afterData);
      } catch (e) {
        console.error("syncRatingActorPreview error", {ratingId, e});
      }
    },
);

// Explore Community stream: mirror public training plans into communityActivity.
exports.onSpotTrainingPlanWrittenForCommunityActivity = onDocumentWritten(
    {document: "spotTrainingPlans/{planId}", region: "europe-west1"},
    async (event) => {
      const planId = event.params.planId;
      const afterData = event.data && event.data.after.exists ?
        (event.data.after.data() || {}) :
        null;
      try {
        await syncSpotTrainingPlanActivity(db, planId, afterData);
      } catch (e) {
        console.error("onSpotTrainingPlanWrittenForCommunityActivity error", {planId, e});
      }
    },
);

// Explore Community stream: photo additions are recorded in auditLog
// (approved suggestions and staff edits), not on the spot document itself.
exports.onAuditLogCreatedForCommunityActivity = onDocumentCreated(
    {document: "auditLog/{logId}", region: "europe-west1"},
    async (event) => {
      const logId = event.params.logId;
      const logData = event.data ? (event.data.data() || {}) : {};
      try {
        await syncSpotPhotoAddedActivity(db, logId, logData);
      } catch (e) {
        console.error("onAuditLogCreatedForCommunityActivity error", {logId, e});
      }
    },
);

// ========== User contribution stats (userStats/{uid}) ==========
// Profile contributions and the yearly review. Each trigger recomputes the
// affected user(s) only when a counted field changed; see lib/user-stats.js.

/**
 * @param {string} collection Source collection name.
 * @return {function(Object): Promise<void>} Firestore trigger handler.
 */
function userStatsWriteHandler(collection) {
  return async (event) => {
    const before = event.data && event.data.before && event.data.before.exists ?
      (event.data.before.data() || {}) :
      null;
    const after = event.data && event.data.after && event.data.after.exists ?
      (event.data.after.data() || {}) :
      null;
    await handleUserStatsSourceWrite(db, FieldValue, collection, before, after);
  };
}

/**
 * Handler for create/delete-only triggers (spots, events): those collections
 * see frequent sync updates that never change who created the document.
 * @param {string} collection Source collection name.
 * @param {"created"|"deleted"} change
 * @return {function(Object): Promise<void>} Firestore trigger handler.
 */
function userStatsCreateDeleteHandler(collection, change) {
  return async (event) => {
    const data = event.data ? (event.data.data() || {}) : null;
    await handleUserStatsSourceWrite(
        db,
        FieldValue,
        collection,
        change === "deleted" ? data : null,
        change === "created" ? data : null,
    );
  };
}

exports.onSpotCreatedForUserStats = onDocumentCreated(
    {document: "spots/{spotId}", region: "europe-west1"},
    userStatsCreateDeleteHandler("spots", "created"),
);

exports.onSpotDeletedForUserStats = onDocumentDeleted(
    {document: "spots/{spotId}", region: "europe-west1"},
    userStatsCreateDeleteHandler("spots", "deleted"),
);

exports.onEventCreatedForUserStats = onDocumentCreated(
    {document: "events/{eventId}", region: "europe-west1"},
    userStatsCreateDeleteHandler("events", "created"),
);

exports.onEventDeletedForUserStats = onDocumentDeleted(
    {document: "events/{eventId}", region: "europe-west1"},
    userStatsCreateDeleteHandler("events", "deleted"),
);

exports.onRatingWrittenForUserStats = onDocumentWritten(
    {document: "ratings/{ratingId}", region: "europe-west1"},
    userStatsWriteHandler("ratings"),
);

exports.onSpotListWrittenForUserStats = onDocumentWritten(
    {document: "spotLists/{listId}", region: "europe-west1"},
    userStatsWriteHandler("spotLists"),
);

exports.onSpotCheckInWrittenForUserStats = onDocumentWritten(
    {document: "spotCheckIns/{checkInId}", region: "europe-west1"},
    userStatsWriteHandler("spotCheckIns"),
);

exports.onSpotReportWrittenForUserStats = onDocumentWritten(
    {document: "spotReports/{reportId}", region: "europe-west1"},
    userStatsWriteHandler("spotReports"),
);

exports.onEventReportWrittenForUserStats = onDocumentWritten(
    {document: "eventReports/{reportId}", region: "europe-west1"},
    userStatsWriteHandler("eventReports"),
);

// Admin: recompute userStats for every user and every year. Resumable — call
// again with the returned nextCursor as startAfter until it is null.
exports.backfillUserStats = onCall(
    {region: "europe-west1", timeoutSeconds: 540, memory: "512MiB"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {startAfter = null} = request.data || {};
        const result = await backfillUserStats(db, FieldValue, {
          startAfter: typeof startAfter === "string" && startAfter ? startAfter : null,
        });
        console.log("backfillUserStats:", result);
        return {success: true, ...result};
      } catch (error) {
        console.error("backfillUserStats error:", error);
        throw new HttpsError("internal", error.message);
      }
    },
);

// Yearly review share card (JPEG). Public profiles only; 404 when the person
// has no contributions that year. Served by Hosting at
// /year/<year>/<@username|uid>/story.jpg and square.jpg; also callable
// directly with ?user=&year=&format=story|square. Optional &locale=.
exports.yearReviewCard = onRequest(
    {region: "europe-west1", memory: "1GiB", timeoutSeconds: 60},
    async (req, res) => {
      // A public image: the review page fetches it to share as a file.
      res.set("Access-Control-Allow-Origin", "*");
      if (req.method !== "GET" && req.method !== "HEAD") {
        res.set("Allow", "GET, HEAD").status(405).send("Method not allowed");
        return;
      }
      const request = parseYearReviewCardRequest(req.path, req.query || {});
      if (!request) {
        res.status(400).send("Expected /year/<year>/<user>/story.jpg or square.jpg");
        return;
      }
      const {handle, year, format} = request;
      try {
        const data = await buildYearReviewData(db, {userIdOrUsername: handle, year});
        if (!data) {
          res.set("Cache-Control", "public, max-age=300").status(404).send("No year review");
          return;
        }
        const locale = resolveCardLocale(request.locale || data.preferredLocale);
        const image = await renderYearReviewCard(data, {format, locale});
        // Numbers change while the year is running; a finished year is final.
        const finished = year < new Date().getUTCFullYear();
        res.set("Content-Type", "image/jpeg");
        res.set("Cache-Control", finished ?
          "public, max-age=86400, s-maxage=604800" :
          "public, max-age=900, s-maxage=3600");
        res.status(200).send(image);
      } catch (error) {
        logger.error("yearReviewCard failed", {handle, year, format, error: error && error.message});
        res.status(500).send("Could not render the card");
      }
    },
);

// Data for the yearly review page (/year/<year>/<user>). Public: anyone can
// open a public profile's review. Returns {found: false} for private profiles
// and empty years so the page can show its empty state.
exports.getYearReview = onCall({region: "europe-west1"}, async (request) => {
  const {user, year: rawYear} = request.data || {};
  const handle = normalizeYearReviewHandle(user);
  const year = parseReviewYear(rawYear);
  if (!handle || !year) {
    throw new HttpsError("invalid-argument", "Expected user and a valid year");
  }
  try {
    const data = await buildYearReviewData(db, {userIdOrUsername: handle, year});
    if (!data) return {found: false};
    // Same language as the card image, which the sentence describes.
    const parts = leadSentence({
      locale: resolveCardLocale(data.preferredLocale),
      year: data.year,
      name: data.name,
      kind: data.lead.kind,
      count: data.lead.count,
      places: data.places,
    });
    return {
      found: true,
      review: serializeYearReview(data, {sentence: `${parts.before}${parts.emphasis}${parts.after}`}),
    };
  } catch (error) {
    logger.error("getYearReview failed", {handle, year, error: error && error.message});
    throw new HttpsError("internal", "Could not load the year review");
  }
});

// ---------------------------------------------------------------------------
// Email campaigns (Brevo). See lib/email-campaigns.js.
//
// Secrets: BREVO_API_KEY (Brevo → SMTP & API → API keys) and
// EMAIL_UNSUBSCRIBE_SECRET (any long random string; changing it breaks the
// unsubscribe links in emails already sent).
// ---------------------------------------------------------------------------

const EMAIL_SECRETS = ["BREVO_API_KEY", "EMAIL_UNSUBSCRIBE_SECRET"];

/**
 * @param {string} uid
 * @return {Promise<Object>} Auth record fields the email queue needs.
 */
async function getAuthUserForEmail(uid) {
  const record = await getAuth().getUser(uid);
  return {
    email: record.email || "",
    emailVerified: record.emailVerified === true,
    disabled: record.disabled === true,
    displayName: record.displayName || "",
  };
}

/**
 * @param {Object} message `{to, subject, html, text, headers, tags}`
 * @return {Promise<{messageId: string}>}
 */
function sendEmailViaBrevo(message) {
  return sendBrevoEmail({apiKey: process.env.BREVO_API_KEY, ...message});
}

/** @return {string} */
function emailUnsubscribeSecret() {
  const secret = process.env.EMAIL_UNSUBSCRIBE_SECRET;
  if (secret) return secret;
  if (process.env.FUNCTIONS_EMULATOR === "true") return "emulator-unsubscribe-secret";
  throw new Error("EMAIL_UNSUBSCRIBE_SECRET is not set");
}

// Admin: queue the yearly review email for everyone with contributions in
// [year]. {year, sendAt?: ISO string, dailyLimit?: number}
exports.createYearReviewEmailCampaign = onCall(
    {region: "europe-west1", timeoutSeconds: 300, memory: "512MiB"},
    async (request) => {
      try {
        await ensureAdmin(request);
      } catch (error) {
        throw new HttpsError("permission-denied", error.message);
      }
      const {year, sendAt, dailyLimit} = request.data || {};
      try {
        const result = await createYearReviewCampaign({
          db,
          FieldValue,
          Timestamp,
          year: Number(year),
          sendAt,
          dailyLimit,
          createdBy: (request.auth && request.auth.uid) || null,
        });
        logger.info("createYearReviewEmailCampaign", result);
        return {success: true, ...result};
      } catch (error) {
        throw new HttpsError("failed-precondition", error.message);
      }
    },
);

// Admin: stop a queued or sending campaign. {campaignId}
exports.cancelEmailCampaign = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
  } catch (error) {
    throw new HttpsError("permission-denied", error.message);
  }
  const campaignId = String((request.data || {}).campaignId || "");
  if (!campaignId) throw new HttpsError("invalid-argument", "campaignId is required");
  try {
    await cancelEmailCampaignById(db, FieldValue, campaignId);
    return {success: true};
  } catch (error) {
    throw new HttpsError("failed-precondition", error.message);
  }
});

// Admin: send one person's yearly review to the calling admin's own address,
// subject prefixed with [Test]. Unsubscribe links in it act on the admin.
// {year, previewUserId?} (defaults to the admin).
exports.sendYearReviewTestEmail = onCall(
    {region: "europe-west1", secrets: EMAIL_SECRETS, timeoutSeconds: 60},
    async (request) => {
      try {
        await ensureAdmin(request);
      } catch (error) {
        throw new HttpsError("permission-denied", error.message);
      }
      const adminUid = request.auth && request.auth.uid;
      if (!adminUid) throw new HttpsError("unauthenticated", "Sign in as an admin");
      const {year: rawYear, previewUserId} = request.data || {};
      const year = Number(rawYear);
      const uid = typeof previewUserId === "string" && previewUserId.trim() ?
        previewUserId.trim() :
        adminUid;
      const admin = await getAuthUserForEmail(adminUid);
      if (!admin.email) throw new HttpsError("failed-precondition", "Your account has no email address");
      try {
        // The preview person's own auth record decides nothing here: only
        // their data is used, and the mail goes to the admin.
        const prepared = await prepareYearReviewMessage({
          db,
          uid,
          year,
          getAuthUser: async (id) => ({...(await getAuthUserForEmail(id)), emailVerified: true, disabled: false, email: admin.email}),
          unsubscribeSecret: emailUnsubscribeSecret(),
          unsubscribeUid: adminUid,
          checkPreference: false,
        });
        if (prepared.skip) {
          return {success: false, reason: prepared.skip};
        }
        const {messageId} = await sendEmailViaBrevo({
          ...prepared.message,
          to: {email: admin.email, name: admin.displayName},
          subject: `[Test] ${prepared.message.subject}`,
          tags: [...prepared.message.tags, "test"],
        });
        return {success: true, sentTo: admin.email, locale: prepared.locale, messageId};
      } catch (error) {
        logger.error("sendYearReviewTestEmail failed", {uid, year, error: error && error.message});
        throw new HttpsError("internal", error.message);
      }
    },
);

// Sends due campaign emails in small batches within each campaign's daily cap.
exports.processEmailCampaignsScheduled = onSchedule(
    {
      schedule: "every 10 minutes",
      region: "europe-west1",
      timeZone: "Etc/UTC",
      secrets: EMAIL_SECRETS,
      timeoutSeconds: 540,
      memory: "512MiB",
    },
    async () => {
      const summary = await processDueCampaigns({
        db,
        FieldValue,
        Timestamp,
        send: sendEmailViaBrevo,
        getAuthUser: getAuthUserForEmail,
        unsubscribeSecret: emailUnsubscribeSecret(),
      });
      if (Object.keys(summary).length) {
        logger.info("processEmailCampaignsScheduled", summary);
      }
    },
);

// Unsubscribe links (Hosting: /email/unsubscribe). GET shows a confirm
// button; POST unsubscribes, either from that button or as an RFC 8058
// one-click request from the mail client.
exports.emailUnsubscribe = onRequest(
    {region: "europe-west1", secrets: ["EMAIL_UNSUBSCRIBE_SECRET"]},
    async (req, res) => {
      res.set("Cache-Control", "no-store");
      res.set("X-Robots-Tag", "noindex");
      if (req.method !== "GET" && req.method !== "POST") {
        res.set("Allow", "GET, POST").status(405).send("Method not allowed");
        return;
      }
      const params = {...(req.query || {})};
      let verified = null;
      try {
        verified = verifyUnsubscribeParams(params, emailUnsubscribeSecret());
      } catch (error) {
        logger.error("emailUnsubscribe: secret missing", {error: error.message});
      }
      let locale = null;
      if (verified) {
        const userSnap = await db.collection("users").doc(verified.uid).get();
        locale = userSnap.exists ? (userSnap.data() || {}).preferredLanguageCode : null;
      }
      const send = (status, state) => {
        res.status(status).type("html").send(unsubscribePageHtml({
          locale,
          state,
          actionUrl: req.originalUrl || req.url,
        }));
      };
      if (!verified) {
        send(400, "invalid");
        return;
      }
      if (req.method === "GET") {
        send(200, "confirm");
        return;
      }
      try {
        await setEmailCategory(db, FieldValue, verified.uid, verified.category, false);
        logger.info("emailUnsubscribe", verified);
        send(200, "done");
      } catch (error) {
        logger.error("emailUnsubscribe failed", {...verified, error: error.message});
        res.status(500).send("Could not unsubscribe. Please try again.");
      }
    },
);

exports.onSpotCheckInCreated = onDocumentCreated(
    {document: "spotCheckIns/{checkInId}", region: "europe-west1"},
    async (event) => {
      const checkInId = event.params.checkInId;
      const checkInData = event.data.data();
      try {
        await fanOutNearbyCheckInNotifications({
          db,
          FieldValue,
          checkInId,
          checkInData,
        });
      } catch (e) {
        console.error("onSpotCheckInCreated nearby notifications error", e);
      }
    },
);

exports.onSpotTrainingPlanCreated = onDocumentCreated(
    {document: "spotTrainingPlans/{planId}", region: "europe-west1"},
    async (event) => {
      const planId = event.params.planId;
      const planData = event.data.data();
      try {
        await fanOutNearbyTrainingPlanNotifications({
          db,
          FieldValue,
          planId,
          planData,
        });
      } catch (e) {
        console.error("onSpotTrainingPlanCreated nearby notifications error", e);
      }
    },
);

exports.onSpotTrainingPlanUpdated = onDocumentUpdated(
    {document: "spotTrainingPlans/{planId}", region: "europe-west1"},
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();
      const bs = before?.plannedStartAt;
      const as = after?.plannedStartAt;
      const be = before?.plannedEndAt;
      const ae = after?.plannedEndAt;
      if (!bs || !as || !be || !ae) {
        return;
      }
      if (bs.toMillis() === as.toMillis() && be.toMillis() === ae.toMillis()) {
        return;
      }
      try {
        await event.data.after.ref.update({
          planReminderSentAt: FieldValue.delete(),
        });
      } catch (e) {
        console.error(
            "onSpotTrainingPlanUpdated clear planReminderSentAt error",
            e,
        );
      }
    },
);

exports.runTrainingPlanCheckInRemindersScheduled = onSchedule(
    {
      schedule: "every 5 minutes",
      region: "europe-west1",
      timeoutSeconds: 300,
    },
    async () => {
      try {
        const result = await runTrainingPlanCheckInReminders({db, FieldValue});
        console.log("Training plan check-in reminders:", result);
      } catch (e) {
        console.error("runTrainingPlanCheckInReminders error", e);
      }
    },
);

/**
 * Daily prune of finished syncRuns older than 30 days.
 * Keeps runs still referenced by source last/current pointers.
 */
// Explore Community stream: promote aged-out eventMapPins into past activity.
exports.sweepPastEventMapPinsForCommunityActivityScheduled = onSchedule(
    {
      schedule: "every 1 hours",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 300,
    },
    async () => {
      try {
        const result = await sweepPastEventMapPinsForCommunityActivity(db);
        console.log("sweepPastEventMapPinsForCommunityActivity:", result);
      } catch (e) {
        console.error("sweepPastEventMapPinsForCommunityActivity error", e);
      }
    },
);

exports.pruneOldSyncRunsScheduled = onSchedule(
    {
      schedule: "every 24 hours",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 300,
    },
    async () => {
      try {
        const result = await pruneOldSyncRuns(db, {
          olderThanDays: 30,
          batchLimit: 400,
        });
        console.log("pruneOldSyncRuns:", result);
      } catch (e) {
        console.error("pruneOldSyncRunsScheduled error", e);
        throw e;
      }
    },
);

// Age check-ins out of the 90-day spot training stats window.
exports.refreshSpotTrainingStatsScheduled = onSchedule(
    {
      schedule: "every 24 hours",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 540,
    },
    async () => {
      try {
        const result = await refreshExistingSpotTrainingStats(db);
        console.log("refreshSpotTrainingStatsScheduled:", result);
      } catch (e) {
        console.error("refreshSpotTrainingStatsScheduled error", e);
        throw e;
      }
    },
);

// Trigger when a spot is updated - reindex spotSearchTerms if name changed,
// recompute rating aggregates if duplicateOf changed
exports.onSpotUpdated = onDocumentUpdated(
    {document: "spots/{spotId}", region: "europe-west1"},
    async (event) => {
      const spotId = event.params.spotId;
      const beforeData = event.data.before.data();
      const afterData = event.data.after.data();

      // Hiding or unhiding a spot changes its creator's contribution totals.
      // Checked here (not in a separate trigger) so the many sync updates
      // that never touch `hidden` cost nothing extra.
      if ((beforeData && beforeData.hidden === true) !== (afterData && afterData.hidden === true)) {
        await handleUserStatsSourceWrite(db, FieldValue, "spots", beforeData, afterData);
      }

      const reviewUpdate = buildSpotDuplicateReviewUpdate(
          beforeData,
          afterData,
          FieldValue.delete(),
      );
      if (reviewUpdate) {
        await db.collection("spots").doc(spotId).update(reviewUpdate);
      }

      const beforeDup = beforeData?.duplicateOf;
      const afterDup = afterData?.duplicateOf;
      if (beforeDup !== afterDup) {
        const toRecompute = new Set();
        toRecompute.add(spotId);
        if (beforeDup) toRecompute.add(beforeDup);
        if (afterDup) toRecompute.add(afterDup);
        await Promise.all(
            [...toRecompute].map((id) => recomputeSpotRatingAggregates(id)),
        );
      }

      const nameBefore = typeof beforeData?.name === "string" ? beforeData.name : "";
      const nameAfter = typeof afterData?.name === "string" ? afterData.name : "";
      const cityBefore = typeof beforeData?.city === "string" ? beforeData.city : "";
      const cityAfter = typeof afterData?.city === "string" ? afterData.city : "";

      const beforeHidden = beforeData?.hidden === true;
      const afterHidden = afterData?.hidden === true;

      if (beforeDup !== afterDup) {
        await deleteSpotSearchTermsForSpot(spotId);
        if (!afterDup) {
          const wordCount = await writeSpotSearchTermsForSpot(spotId, afterData);
          if (wordCount > 0) {
            console.log("Indexed spot search terms after duplicate cleared:", {
              spotId,
              name: nameAfter.slice(0, 40),
              wordCount,
            });
          }
        } else {
          console.log("Removed spot search terms for duplicate:", {spotId, duplicateOf: afterDup});
        }
      }

      if (beforeHidden !== afterHidden) {
        await deleteSpotSearchTermsForSpot(spotId);
        if (!afterHidden) {
          const wordCount = await writeSpotSearchTermsForSpot(spotId, afterData);
          if (wordCount > 0) {
            console.log("Indexed spot search terms after unhide:", {
              spotId,
              name: nameAfter.slice(0, 40),
              wordCount,
            });
          }
        } else {
          console.log("Removed spot search terms for hidden spot:", {spotId});
        }
      }

      if (spotLocationFieldsChanged(beforeData, afterData)) {
        try {
          const {eventsProcessed} = await rematerializeEventsForSpot(db, spotId);
          if (eventsProcessed > 0) {
            console.log("Rematerialized events for spot:", {spotId, eventsProcessed});
          }
        } catch (err) {
          console.error("onSpotUpdated event rematerialize error", {spotId, err});
        }
        try {
          const activity = await syncCommunityActivityForSpotChange(
              db, spotId, beforeData, afterData,
          );
          if (activity.deleted > 0 || activity.updated > 0) {
            console.log("Synced community activity for spot:", {spotId, ...activity});
          }
        } catch (err) {
          console.error("onSpotUpdated community activity error", {spotId, err});
        }
      }

      if (nameBefore === nameAfter && cityBefore === cityAfter) return;

      await deleteSpotSearchTermsForSpot(spotId);
      const wordCount = await writeSpotSearchTermsForSpot(spotId, afterData);
      if (wordCount > 0) {
        console.log("Reindexed spot search terms:", {spotId, name: nameAfter.slice(0, 40), wordCount});
      }
    },
);

// Trigger when a spot is deleted - remove from spotSearchTerms
exports.onSpotDeleted = onDocumentDeleted(
    {document: "spots/{spotId}", region: "europe-west1"},
    async (event) => {
      const spotId = event.params.spotId;
      try {
        const beforeData = event.data ? (event.data.data() || {}) : {};
        await syncCommunityActivityForSpotChange(db, spotId, beforeData, null);
      } catch (err) {
        console.error("onSpotDeleted community activity error", {spotId, err});
      }
      const termsSnapshot = await db.collection("spotSearchTerms")
          .where("spotId", "==", spotId)
          .get();
      if (termsSnapshot.empty) return;
      const batch = db.batch();
      termsSnapshot.docs.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();
      console.log("Removed spot search terms:", {spotId, count: termsSnapshot.size});
    },
);

/**
 * Build event autocomplete index terms from title + city.
 * @param {Object} eventData
 * @return {string[]}
 */
function buildEventSearchWords(eventData) {
  const title = typeof eventData?.title === "string" ? eventData.title : "";
  const city = typeof eventData?.city === "string" ? eventData.city : "";
  return buildSpotSearchWords(title, city);
}

/**
 * Replace event search terms for a single event.
 * @param {string} eventId
 * @param {Object} eventData
 * @return {Promise<number>} Number of terms written
 */
async function replaceEventSearchTerms(eventId, eventData) {
  const termsSnapshot = await db.collection("eventSearchTerms")
      .where("eventId", "==", eventId)
      .get();
  if (!termsSnapshot.empty) {
    const deleteBatch = db.batch();
    termsSnapshot.docs.forEach((doc) => deleteBatch.delete(doc.ref));
    await deleteBatch.commit();
  }

  if (!isEventSearchIndexEligible(eventData)) return 0;

  const terms = buildEventSearchWords(eventData);
  if (terms.length === 0) return 0;
  const writeBatch = db.batch();
  for (const term of terms) {
    const ref = db.collection("eventSearchTerms").doc(eventSearchTermDocId(eventId, term));
    writeBatch.set(ref, {term, eventId});
  }
  await writeBatch.commit();
  return terms.length;
}

/**
 * Remove all event search terms for a single event.
 * @param {string} eventId
 * @return {Promise<number>} Number of terms deleted
 */
async function removeEventSearchTerms(eventId) {
  const termsSnapshot = await db.collection("eventSearchTerms")
      .where("eventId", "==", eventId)
      .get();
  if (termsSnapshot.empty) return 0;
  const batch = db.batch();
  termsSnapshot.docs.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();
  return termsSnapshot.size;
}


/**
 * Downloads a file from the given URL
 * @param {string} url - The URL to download from
 * @return {Promise<Buffer>} A promise that resolves to the file buffer
 */
function downloadFile(url) {
  return new Promise((resolve, reject) => {
    https
        .get(url, (response) => {
          if (response.statusCode !== 200) {
            reject(
                new Error(
                    `HTTP ${response.statusCode}: ${response.statusMessage}`,
                ),
            );
            return;
          }

          const chunks = [];
          response.on("data", (chunk) => chunks.push(chunk));
          response.on("end", () => resolve(Buffer.concat(chunks)));
          response.on("error", reject);
        })
        .on("error", reject);
  });
}

/**
 * Loads the uploaded Google Earth KML/KMZ file for a sync source.
 * @param {Object} source Sync source document data
 * @param {string} sourceId Sync source document id
 * @return {Promise<Buffer>}
 */
async function loadGoogleEarthImportBuffer(source, sourceId) {
  const storagePath = typeof source.kmlStoragePath === "string" ?
    source.kmlStoragePath.trim() :
    "";
  if (!storagePath) {
    throw new Error(
        `Google Earth sync source "${source.name || sourceId}" has no uploaded KML file`,
    );
  }
  const file = bucket.file(storagePath);
  const [exists] = await file.exists();
  if (!exists) {
    throw new Error(
        `Uploaded KML file not found at ${storagePath} for source ${sourceId}`,
    );
  }
  const [contents] = await file.download();
  return contents;
}

/**
 * Builds the Storage path for a Google Earth sync source import file.
 * @param {string} sourceId
 * @param {string} originalFileName
 * @return {string}
 */
function buildGoogleEarthStoragePath(sourceId, originalFileName) {
  const lowerName = (originalFileName || "project.kml").toLowerCase();
  const extension = lowerName.endsWith(".kmz") ? ".kmz" : ".kml";
  return `syncSources/${sourceId}/import${extension}`;
}

/**
 * Deletes uploaded Google Earth import files for a sync source.
 * @param {Object} sourceData
 * @return {Promise<void>}
 */
async function deleteGoogleEarthImportFiles(sourceData) {
  const storagePath = typeof sourceData?.kmlStoragePath === "string" ?
    sourceData.kmlStoragePath.trim() :
    "";
  if (!storagePath) return;
  try {
    await bucket.file(storagePath).delete({ignoreNotFound: true});
  } catch (error) {
    console.warn(`Failed to delete Google Earth import file ${storagePath}:`, error);
  }
}

/**
 * Uploads or replaces the public logo for a spot or event sync source document.
 * @param {Object} input
 * @param {string} input.collectionName
 * @param {"spot"|"event"} input.kind
 * @param {string} input.sourceId
 * @param {string} input.imageData
 * @param {string} [input.contentType]
 * @return {Promise<{logoUrl: string, logoStoragePath: string}>}
 */
async function persistSourceLogoUpload({
  collectionName,
  kind,
  sourceId,
  imageData,
  contentType,
}) {
  const trimmedSourceId = String(sourceId).trim();
  const sourceRef = db.collection(collectionName).doc(trimmedSourceId);
  const sourceDoc = await sourceRef.get();
  if (!sourceDoc.exists) {
    throw new Error("Source not found");
  }
  const sourceData = sourceDoc.data() || {};
  const {imageBuffer, contentType: resolvedType, ext} =
    decodeSourceLogoUpload(imageData, contentType);
  const storagePath = buildSourceLogoStoragePath(kind, trimmedSourceId, ext);
  const previousPath = typeof sourceData.logoStoragePath === "string" ?
    sourceData.logoStoragePath.trim() :
    "";
  const logoUrl = await savePublicSourceLogo({
    bucket,
    storagePath,
    imageBuffer,
    contentType: resolvedType,
  });
  if (previousPath && previousPath !== storagePath) {
    await deleteSourceLogoAtPath(bucket, previousPath);
  }
  await sourceRef.update({
    logoStoragePath: storagePath,
    logoUrl,
    updatedAt: FieldValue.serverTimestamp(),
  });
  return {logoUrl, logoStoragePath: storagePath};
}

/**
 * Removes logo fields and deletes the Storage object when present.
 * @param {string} collectionName
 * @param {string} sourceId
 * @return {Promise<void>}
 */
async function removeSourceLogoFromDoc(collectionName, sourceId) {
  const trimmedSourceId = String(sourceId).trim();
  const sourceRef = db.collection(collectionName).doc(trimmedSourceId);
  const sourceDoc = await sourceRef.get();
  if (!sourceDoc.exists) {
    throw new Error("Source not found");
  }
  const sourceData = sourceDoc.data() || {};
  await deleteSourceLogoAtPath(bucket, sourceData.logoStoragePath);
  await sourceRef.update({
    logoStoragePath: FieldValue.delete(),
    logoUrl: FieldValue.delete(),
    updatedAt: FieldValue.serverTimestamp(),
  });
}

/**
 * Extracts KML from KMZ
 * @param {Buffer} kmzBuffer - The KMZ buffer
 * @return {Promise<string>} A promise that resolves to the KML content
 */
function extractKmlFromKmz(kmzBuffer) {
  return new Promise((resolve, reject) => {
    yauzl.fromBuffer(kmzBuffer, {lazyEntries: true}, (err, zipfile) => {
      if (err) return reject(err);

      const kmlFiles = [];

      zipfile.readEntry();
      zipfile.on("entry", (entry) => {
        // Look for KML files in the root or in any subfolder
        if (
          entry.fileName.endsWith(".kml") &&
          !entry.fileName.startsWith("__MACOSX/")
        ) {
          kmlFiles.push(entry.fileName);
        }
        zipfile.readEntry();
      });

      zipfile.on("end", () => {
        if (kmlFiles.length === 0) {
          reject(new Error("No KML file found in KMZ"));
          return;
        }

        // If multiple KML files found, prefer the one in the root,
        // otherwise use the first one
        const kmlFileToUse =
          kmlFiles.find((file) => !file.includes("/")) || kmlFiles[0];

        // Find the entry for the KML file we want to use
        yauzl.fromBuffer(kmzBuffer, {lazyEntries: true}, (err, zipfile2) => {
          if (err) return reject(err);

          zipfile2.readEntry();
          zipfile2.on("entry", (entry) => {
            if (entry.fileName === kmlFileToUse) {
              zipfile2.openReadStream(entry, (err, readStream) => {
                if (err) return reject(err);

                const chunks = [];
                readStream.on("data", (chunk) => chunks.push(chunk));
                readStream.on("end", () => {
                  resolve(Buffer.concat(chunks).toString("utf8"));
                });
                readStream.on("error", reject);
              });
            } else {
              zipfile2.readEntry();
            }
          });
          zipfile2.on("end", () => {
            reject(new Error(`KML file ${kmlFileToUse} not found in KMZ`));
          });
          zipfile2.on("error", reject);
        });
      });
      zipfile.on("error", reject);
    });
  });
}

/**
 * Checks if GeoJSON contains uMap metadata with datalayers
 * @param {Object} json - Parsed JSON object
 * @return {boolean} True if this is uMap metadata
 */
function isUMapMetadata(json) {
  return json &&
         json.type === "Feature" &&
         json.properties &&
         json.properties.datalayers &&
         Array.isArray(json.properties.datalayers) &&
         json.properties.datalayers.length > 0;
}

/**
 * Extracts datalayer URLs from uMap metadata
 * @param {Object} json - Parsed uMap metadata JSON
 * @param {string} baseUrl - Original URL to extract map ID from
 * @return {string[]} Array of datalayer URLs
 */
function extractDatalayerUrls(json, baseUrl) {
  const urls = [];

  // Extract map ID from URL (e.g., 640485 from /en/map/640485/geojson/)
  const mapIdMatch = baseUrl.match(/\/map\/(\d+)\//);
  if (!mapIdMatch) {
    console.error("Could not extract map ID from URL:", baseUrl);
    return urls;
  }

  const mapId = mapIdMatch[1];
  const baseDomain = baseUrl.split("/").slice(0, 3).join("/");

  for (const datalayer of json.properties.datalayers) {
    if (datalayer.id) {
      const datalayerUrl = `${baseDomain}/en/datalayer/${mapId}/` +
        `${datalayer.id}/`;
      urls.push(datalayerUrl);
      console.log(`Found datalayer: ${datalayer.name || "Unnamed"} -> ` +
        `${datalayerUrl}`);
    }
  }

  return urls;
}

/**
 * Downloads and processes a single datalayer GeoJSON
 * @param {string} datalayerUrl - URL to the datalayer GeoJSON
 * @param {string} datalayerName - Name of the datalayer for folder organization
 * @return {Promise<Object[]>} Array of placemarks
 */
async function processDatalayer(datalayerUrl, datalayerName) {
  try {
    console.log(`Processing datalayer: ${datalayerName} from ` +
      `${datalayerUrl}`);
    const fileBuffer = await downloadFile(datalayerUrl);
    const geojsonText = fileBuffer.toString("utf8");
    const placemarks = parseGeoJsonFeatures(geojsonText);

    // Add datalayer name as folder for all placemarks
    return placemarks.map((placemark) => ({
      ...placemark,
      folderPath: [datalayerName],
      folderName: datalayerName,
    }));
  } catch (error) {
    console.error(`Failed to process datalayer ${datalayerName}:`, error);
    return [];
  }
}

/**
 * Parses GeoJSON text and extracts point features as placemarks
 * Supports uMap layers and plain FeatureCollections
 * @param {string} geojsonText
 * @return {Object[]} placemarks compatible with KML flow
 */
function parseGeoJsonFeatures(geojsonText) {
  try {
    const json = JSON.parse(geojsonText);

    // uMap may return a single FeatureCollection or an object with 'type'/'features'
    // Normalize into an array of features
    let features = [];
    if (Array.isArray(json)) {
      // Rare case: array of features
      features = json;
    } else if (json && json.type === "FeatureCollection" &&
               Array.isArray(json.features)) {
      features = json.features;
    } else if (json && json.type === "Feature") {
      features = [json];
    } else if (json && json._umap_options && Array.isArray(json.features)) {
      // Some uMap exports include extra metadata
      features = json.features;
    }

    const placemarks = [];
    for (const feature of features) {
      if (!feature || feature.type !== "Feature" || !feature.geometry) continue;
      const geom = feature.geometry;

      // Only import Point features for spots
      if (geom.type !== "Point" || !Array.isArray(geom.coordinates) ||
          geom.coordinates.length < 2) {
        continue;
      }

      const [longitude, latitude, altitudeRaw] = geom.coordinates;
      const altitude = Number.isFinite(altitudeRaw) ? Number(altitudeRaw) : 0;

      const props = feature.properties || {};
      const name = String(props.name || props.title || props.label ||
        "Unnamed Spot");
      const description = String(props.description || props.desc ||
          props.popupContent || "")
          // uMap often stores HTML in descriptions; keep KML cleaning consistent later
          .trim();

      // uMap folder/layer name often in properties._umap_options.name or
      // properties._umap_options.label, but each feature may also carry a
      // 'layer' or 'category'
      let folderName = null;
      if (props._umap_options && (props._umap_options.name ||
          props._umap_options.label)) {
        folderName = String(props._umap_options.name ||
          props._umap_options.label).trim();
      } else if (props.layer) {
        folderName = String(props.layer).trim();
      } else if (props.category) {
        folderName = String(props.category).trim();
      }

      const folderPath = folderName ? [folderName] : [];

      // Try to extract images from common uMap props: 'pictures', 'icon',
      // 'image'. We'll pass through 'description' and rely on existing image
      // extraction for HTML images.

      placemarks.push({
        name,
        description,
        coordinates: {latitude: Number(latitude),
          longitude: Number(longitude), altitude},
        extendedData: {},
        folderPath,
        folderName,
      });
    }

    return placemarks;
  } catch (e) {
    console.error("Failed to parse GeoJSON:", e);
    return [];
  }
}

/**
 * Helper function to reverse geocode an address to coordinates
 * @param {string} address - The address to geocode
 * @param {string} apiKey - The Google Maps API key
 * @return {Promise<Object>} Reverse geocoding result with coordinates
 */
async function reverseGeocodeAddress(address, apiKey) {
  try {
    const encodedAddress = encodeURIComponent(address);
    const geocodingUrl = `https://maps.googleapis.com/maps/api/geocode/json?address=${encodedAddress}&key=${apiKey}`;

    const response = await new Promise((resolve, reject) => {
      https
          .get(geocodingUrl, (res) => {
            let data = "";
            res.on("data", (chunk) => (data += chunk));
            res.on("end", () => {
              try {
                resolve(JSON.parse(data));
              } catch (e) {
                reject(e);
              }
            });
          })
          .on("error", reject);
    });

    if (
      response.status === "OK" &&
      response.results &&
      response.results.length > 0
    ) {
      const topResult = response.results[0];
      const location = topResult.geometry.location;
      let city = null;
      let countryCode = null;
      if (Array.isArray(topResult.address_components)) {
        const components = topResult.address_components;
        const countryComp = components.find(
            (c) => c.types && c.types.includes("country"),
        );
        if (countryComp && countryComp.short_name) {
          countryCode = countryComp.short_name;
        }
        const cityTypesPriority = [
          "locality",
          "postal_town",
          "administrative_area_level_2",
          "administrative_area_level_1",
        ];
        for (const t of cityTypesPriority) {
          const comp = components.find((c) => c.types && c.types.includes(t));
          if (comp && comp.long_name) {
            city = comp.long_name;
            break;
          }
        }
      }
      return {
        success: true,
        latitude: location.lat,
        longitude: location.lng,
        city,
        countryCode,
        formattedAddress: topResult.formatted_address || null,
      };
    } else {
      logger.warn("mapsGeocode.addressToCoordsNonOk", {
        fn: "reverseGeocodeAddress",
        mapsStatus: response.status,
        errorMessage: response.error_message || null,
        addressSnippet: address.slice(0, 120),
      });
      return {
        success: false,
        error:
          response.error_message ||
          `Geocoding API status was ${response.status}`,
      };
    }
  } catch (error) {
    logger.warn("mapsGeocode.addressToCoordsException", {
      fn: "reverseGeocodeAddress",
      message: error.message,
      addressSnippet: address.slice(0, 120),
    });
    return {
      success: false,
      error: error.message || "Reverse geocoding request failed",
    };
  }
}

/**
 * Helper function to geocode coordinates and return address details
 * @param {number} latitude - The latitude coordinate
 * @param {number} longitude - The longitude coordinate
 * @param {string} apiKey - The Google Maps API key
 * @return {Promise<Object>} Geocoding result with address details
 */
async function geocodeCoordinates(latitude, longitude, apiKey) {
  try {
    const geocodingUrl = `https://maps.googleapis.com/maps/api/geocode/json?latlng=${latitude},${longitude}&key=${apiKey}`;
    const response = await new Promise((resolve, reject) => {
      https
          .get(geocodingUrl, (res) => {
            let data = "";
            res.on("data", (chunk) => (data += chunk));
            res.on("end", () => {
              try {
                resolve(JSON.parse(data));
              } catch (e) {
                reject(e);
              }
            });
          })
          .on("error", reject);
    });

    if (
      response.status === "OK" &&
      response.results &&
      response.results.length > 0
    ) {
      const result = response.results[0];
      const address = result.formatted_address;

      let city = null;
      let countryCode = null;
      if (Array.isArray(result.address_components)) {
        const components = result.address_components;
        const countryComp = components.find(
            (c) => c.types && c.types.includes("country"),
        );
        if (countryComp && countryComp.short_name) {
          countryCode = countryComp.short_name;
        }
        const cityTypesPriority = [
          "locality",
          "postal_town",
          "administrative_area_level_2",
          "administrative_area_level_1",
        ];
        for (const t of cityTypesPriority) {
          const comp = components.find((c) => c.types && c.types.includes(t));
          if (comp && comp.long_name) {
            city = comp.long_name;
            break;
          }
        }
      }

      return {success: true, address, city, countryCode};
    }

    return {
      success: false,
      error: response.error_message || "No address found for coordinates",
    };
  } catch (error) {
    console.warn(`Geocoding error for ${latitude}, ${longitude}:`, error);
    return {
      success: false,
      error: error.message || "Geocoding request failed",
    };
  }
}

/**
 * Helper function to process a single sync source with geocoding
 * @param {Object} source - The sync source object
 * @param {string} sourceId - The ID of the sync source
 * @param {string} apiKey - The Google Maps API key
 * @param {boolean} [updateImagesForExistingSpots=false] - Whether to update images for existing spots
 * @param {number} [startIndex=0] - The index to start processing from (for resuming)
 * @param {Object} [options={}] - Extra options
 * @param {string} [options.trigger] - manual | scheduled | resume
 * @param {number} [options.deadlineMs] - When to stop and save progress
 * @return {Promise<Object>} Processing result with statistics
 */
async function processSyncSource(
    source,
    sourceId,
    apiKey,
    updateImagesForExistingSpots = false,
    startIndex = 0,
    options = {},
) {
  const syncType = updateImagesForExistingSpots ? "full" : "light";
  const isResuming = startIndex > 0;
  const trigger = options.trigger ||
    (isResuming ? TRIGGER_RESUME : TRIGGER_MANUAL);
  console.log(`Processing source: ${source.name} (${sourceId}) with updateImagesForExistingSpots=${updateImagesForExistingSpots}${isResuming ? ` (resuming from index ${startIndex})` : ""}`);

  const BATCH_SIZE = 25; // Process 25 spots per batch
  const deadlineMs = typeof options.deadlineMs === "number" ?
    options.deadlineMs :
    syncDeadlineMs();
  const isOpenStreetMapSource = source.sourceType === SOURCE_TYPE_OPENSTREETMAP;
  const isNaverMapSource = source.sourceType === SOURCE_TYPE_NAVERMAP;
  const appliesPlacemarkAttributes =
    isOpenStreetMapSource || isNaverMapSource;

  let syncRunId = null;
  const sourceDocRef = db.collection("syncSources").doc(sourceId);

  let placemarks = [];
  if (isOpenStreetMapSource) {
    console.log("Fetching OpenStreetMap parkour features via Overpass");
    placemarks = await fetchOsmParkourPlacemarks();
    console.log(`Overpass returned ${placemarks.length} parkour placemarks`);
  } else if (source.sourceType === SOURCE_TYPE_GOOGLE_EARTH) {
    const fileBuffer = await loadGoogleEarthImportBuffer(source, sourceId);
    const format = detectImportFormatFromBuffer(
        fileBuffer,
        source.kmlFileName || source.kmlStoragePath || "",
    );
    console.log(`Detected Google Earth import format: ${format}`);
    if (format === "kmz") {
      const kmlContent = await extractKmlFromKmz(fileBuffer);
      placemarks = await parseKmlPlacemarks(kmlContent);
    } else if (format === "kml") {
      placemarks = await parseKmlPlacemarks(fileBuffer.toString("utf8"));
    } else {
      throw new Error(
          "Google Earth sync sources require an uploaded KML or KMZ file",
      );
    }
  } else if (isNaverMapSource) {
    console.log("Fetching Naver Map shared bookmarks");
    placemarks = await fetchNaverBookmarkPlacemarks(source.kmzUrl);
    console.log(
        `Naver Map returned ${placemarks.length} bookmark placemarks`,
    );
  } else {
    // Download and process based on detected format (KMZ/KML/GeoJSON)
    const fileBuffer = await downloadFile(source.kmzUrl);
    const format = detectImportFormat(fileBuffer, source.kmzUrl);
    console.log(`Detected import format: ${format}`);

    if (format === "kmz") {
      const kmlContent = await extractKmlFromKmz(fileBuffer);
      placemarks = await parseKmlPlacemarks(kmlContent);
    } else if (format === "kml") {
      const kmlContent = fileBuffer.toString("utf8");
      placemarks = await parseKmlPlacemarks(kmlContent);
    } else {
      // GeoJSON (uMap) support
      const geojsonText = fileBuffer.toString("utf8");
      const json = JSON.parse(geojsonText);

      console.log("Parsed GeoJSON structure:", {
        type: json.type,
        hasProperties: !!json.properties,
        hasDatalayers: !!(json.properties && json.properties.datalayers),
        datalayersCount: json.properties && json.properties.datalayers ? json.properties.datalayers.length : 0,
        propertiesName: json.properties ? json.properties.name : null,
      });

      if (isUMapMetadata(json)) {
        console.log("Detected uMap metadata with datalayers, " +
          "processing each datalayer separately");

        // Extract datalayer URLs
        const datalayerUrls = extractDatalayerUrls(json, source.kmzUrl);

        if (datalayerUrls.length === 0) {
          console.warn("No datalayer URLs found in uMap metadata");
          placemarks = [];
        } else {
          // Process each datalayer
          const allPlacemarks = [];
          for (let i = 0; i < datalayerUrls.length; i++) {
            const datalayerUrl = datalayerUrls[i];
            const datalayerName = json.properties.datalayers[i].name || `Datalayer ${i + 1}`;

            const datalayerPlacemarks = await processDatalayer(
                datalayerUrl, datalayerName);
            allPlacemarks.push(...datalayerPlacemarks);
          }
          placemarks = allPlacemarks;
          console.log(`Processed ${datalayerUrls.length} datalayers, ` +
            `found ${placemarks.length} total placemarks`);
        }
      } else {
        // Regular GeoJSON processing
        placemarks = parseGeoJsonFeatures(geojsonText);
      }
    }
  }

  // Normalize and apply include/exclude folder filter (mutually exclusive)
  const beforeFolderFilterCount = placemarks.length;
  const folderFilterResult = applyFolderFilter(
      placemarks,
      source.includeFolders,
      source.excludeFolders,
  );
  placemarks = folderFilterResult.placemarks;
  const includeFolders = folderFilterResult.includeFolders;
  const excludeFolders = folderFilterResult.excludeFolders;

  if (folderFilterResult.mode !== "none") {
    console.log(
        `[FOLDER FILTER] Applying ${folderFilterResult.mode} folder filter ` +
        `for source: ${source.name}`,
    );
    console.log(
        `[FOLDER FILTER] Total placemarks before filter: ${beforeFolderFilterCount}`,
    );
    if (folderFilterResult.mode === "include") {
      console.log(
          `[FOLDER FILTER] Include folders: [${includeFolders.join(", ")}]`,
      );
    } else {
      console.log(
          `[FOLDER FILTER] Exclude folders: [${excludeFolders.join(", ")}]`,
      );
    }
    console.log(
        `[FOLDER FILTER] Placemarks after filter: ` +
        `${placemarks.length}/${beforeFolderFilterCount}`,
    );
  }

  const sourceDefaultSpotAttributes = normalizeSpotAttributeDefaults(
      source.defaultSpotAttributes,
  );
  const folderSpotAttributeDefaults = normalizeFolderSpotAttributeDefaults(
      source.folderSpotAttributes,
  );
  const folderSpotAttributeDefaultsLookup = buildFolderDefaultsLookup(
      folderSpotAttributeDefaults,
  );
  const hasAnySpotAttributeDefaults = Boolean(sourceDefaultSpotAttributes) ||
    Object.keys(folderSpotAttributeDefaultsLookup).length > 0;

  if (hasAnySpotAttributeDefaults) {
    console.log(
        `[ATTRIBUTE DEFAULTS] Source ${source.name} has defaults configured ` +
        `(source=${Boolean(sourceDefaultSpotAttributes)}, ` +
        `folders=${Object.keys(folderSpotAttributeDefaultsLookup).length})`,
    );
  }

  const fingerprint = placemarksFingerprint(placemarks);
  // Start of the resumed run, when spots seen earlier in it can be trusted.
  let resumedRunStartMs = null;

  // Mark sync as in progress and open/resume a durable sync run
  let created = 0;
  let updated = 0;
  let unchanged = 0;
  let geocoded = 0;
  let geocodingFailed = 0;
  let removed = 0;
  let skipped = 0;
  const processedSpotIds = new Set();
  let addedSpotSummaries = [];
  let updatedSpotSummaries = [];
  let removedSpotSummaries = [];
  let syncIssues = [];

  // Exclusive worker lock (transactional). Outside the failSyncRun catch so a
  // refused acquire cannot clear another worker's in-progress state.
  const lockMode =
    isResuming || trigger === TRIGGER_RESUME ? MODE_RESUME : MODE_START;
  await acquireSpotSyncLock(db, FieldValue, sourceDocRef, {mode: lockMode});

  try {
    if (!isResuming) {
      syncRunId = await createSyncRun(db, FieldValue, {
        sourceKind: SOURCE_KIND_SPOT,
        sourceId,
        sourceName: source.name,
        syncType,
        trigger,
        stats: {
          ...emptySpotStats(),
          total: placemarks.length,
        },
        extraFields: {placemarksFingerprint: fingerprint},
      });
      const initialSyncProgress = {
        processedCount: 0,
        totalCount: placemarks.length,
        lastProcessedIndex: 0,
        runId: syncRunId,
      };
      if (source.recordFolderName === true) {
        initialSyncProgress.collectedFolders = [];
      }

      await sourceDocRef.update({
        syncInProgress: true,
        syncType: syncType,
        syncProgress: initialSyncProgress,
        currentSyncRunId: syncRunId,
        lastError: FieldValue.delete(),
      });
    } else {
      syncRunId = resolveRunIdFromSource(source);
      if (syncRunId) {
        const bumped = await bumpInvocation(db, FieldValue, syncRunId);
        if (bumped) {
          resumedRunStartMs = comparableRunStartMs(bumped.data, fingerprint);
          const restored = restoreSpotProgressFromRun(bumped.data);
          created = restored.created;
          updated = restored.updated;
          unchanged = restored.unchanged;
          removed = restored.removed;
          skipped = restored.skipped;
          geocoded = restored.geocoded;
          geocodingFailed = restored.geocodingFailed;
          addedSpotSummaries = restored.added;
          updatedSpotSummaries = restored.updatedSummaries;
          removedSpotSummaries = restored.removedSummaries;
          syncIssues = restored.issues;
        }
      } else {
        // Legacy in-progress sync without a run id: open a run mid-flight
        syncRunId = await createSyncRun(db, FieldValue, {
          sourceKind: SOURCE_KIND_SPOT,
          sourceId,
          sourceName: source.name,
          syncType,
          trigger: TRIGGER_RESUME,
          stats: {
            ...emptySpotStats(),
            total: placemarks.length,
          },
        });
        await sourceDocRef.update({
          "currentSyncRunId": syncRunId,
          "syncProgress.runId": syncRunId,
        });
      }
    }

    // Collect all unique folder names from successfully processed spots if recordFolderName is enabled.
    // On resumed syncs, restore folders collected in earlier partial runs.
    const previouslyCollectedFolders = (
    isResuming &&
    source.recordFolderName === true &&
    Array.isArray(source.syncProgress?.collectedFolders)
  ) ? source.syncProgress.collectedFolders : [];
    const allFolders = new Set(
        previouslyCollectedFolders
            .filter((folder) => typeof folder === "string")
            .map((folder) => folder.trim())
            .filter((folder) => folder.length > 0),
    );

    if (source.recordFolderName === true) {
      console.log(
          `[FOLDER COLLECTION] Starting folder collection for source: ${source.name}`,
      );
      console.log(
          `[FOLDER COLLECTION] Total placemarks to process: ${placemarks.length}`,
      );
      if (isResuming) {
        console.log(
            `[FOLDER COLLECTION] Restored ${allFolders.size} folder(s) from previous partial runs`,
        );
      }

      // Log all folder names found in placemarks before processing
      const foldersInPlacemarks = new Set();
      placemarks.forEach((placemark) => {
        if (placemark.folderName) {
          foldersInPlacemarks.add(placemark.folderName);
        }
      });
      console.log(
          `[FOLDER COLLECTION] Folders found in placemarks: [${Array.from(foldersInPlacemarks).join(", ")}]`,
      );
    }

    const buildCumulativeStats = () => ({
      total: placemarks.length,
      created,
      updated,
      unchanged,
      removed,
      skipped,
      geocoded,
      geocodingFailed,
      geocodingSuccessRate: placemarks.length > 0 ?
      ((geocoded / placemarks.length) * 100).toFixed(1) + "%" :
      "0%",
    });

    // Process each placemark in batches
    for (let i = startIndex; i < placemarks.length; i++) {
    // Check if we're running out of time before processing the next spot
      if (Date.now() >= deadlineMs) {
        console.log(`Approaching timeout. Processed ${i - startIndex} spots (${i}/${placemarks.length} total). Saving progress...`);

        // Save progress
        const syncProgressUpdate = {
          processedCount: i,
          totalCount: placemarks.length,
          lastProcessedIndex: i,
          runId: syncRunId,
        };
        if (source.recordFolderName === true) {
          syncProgressUpdate.collectedFolders = Array.from(allFolders);
        }
        await sourceDocRef.update({
          syncProgress: syncProgressUpdate,
          currentSyncRunId: syncRunId,
          // Release worker lease so resume/auto-sync can claim immediately;
          // keep syncInProgress so a fresh start cannot overwrite progress.
          syncStartedAt: FieldValue.delete(),
        });

        const partialStats = buildCumulativeStats();
        if (syncRunId) {
          await persistRunningProgress(db, syncRunId, {
            stats: partialStats,
            added: addedSpotSummaries,
            updated: updatedSpotSummaries,
            removed: removedSpotSummaries,
            issues: syncIssues,
          });
        }

        // Return partial result
        return {
          sourceId: sourceId,
          sourceName: source.name,
          stats: partialStats,
          partial: true,
          runId: syncRunId,
          processed: i - startIndex,
          remaining: placemarks.length - i,
          message: `Partial sync: ${i - startIndex}/${placemarks.length - startIndex} spots processed. Will resume on next run.`,
        };
      }
      const placemark = placemarks[i];
      const {name, description, coordinates, address: placemarkAddress} = placemark;

      if (source.recordFolderName === true) {
        console.log(
            `[FOLDER COLLECTION] Processing spot "${name}" with folder: ${placemark.folderName || "null"}`,
        );
      }

      let finalCoordinates = coordinates;
      let address = placemarkAddress;
      let city = null;
      let countryCode = null;
      let existingSpotData = null;
      const placemarkExternalId =
      typeof placemark.externalId === "string" ?
        placemark.externalId.trim() :
        "";

      // If placemark has no coordinates but has an address, geocode the address
      if (!coordinates && placemarkAddress) {
        console.log(`Reverse geocoding address for spot: ${name} - ${placemarkAddress}`);

        // Add small delay to respect API rate limits
        if (i > 0) {
          await new Promise((resolve) => setTimeout(resolve, 100));
        }

        const reverseGeocodeResult = await reverseGeocodeAddress(placemarkAddress, apiKey);

        if (reverseGeocodeResult.success) {
          finalCoordinates = {
            latitude: reverseGeocodeResult.latitude,
            longitude: reverseGeocodeResult.longitude,
            altitude: 0,
          };
          address = placemarkAddress; // Use the original address
          geocoded++;
          console.log(`✓ Reverse geocoded spot: ${name} - ${placemarkAddress} -> ${finalCoordinates.latitude}, ${finalCoordinates.longitude}`);
        } else {
          geocodingFailed++;
          console.warn(`✗ Reverse geocoding failed for spot: ${name} - ${reverseGeocodeResult.error}`);
          continue; // Skip this placemark if we can't get coordinates
        }
      }

      if (!finalCoordinates ||
        typeof finalCoordinates.latitude !== "number" ||
        typeof finalCoordinates.longitude !== "number") {
        skipped++;
        console.warn(`Skipping placemark without coordinates: ${name}`);
        continue;
      }

      // Prefer stable external id match (OSM); fall back to exact lat/lng.
      let existingSpots;
      if (placemarkExternalId) {
        existingSpots = await db
            .collection("spots")
            .where("spotSource", "==", sourceId)
            .where("spotSourceExternalId", "==", placemarkExternalId)
            .limit(1)
            .get();
      } else {
        existingSpots = await db
            .collection("spots")
            .where("spotSource", "==", sourceId)
            .where("latitude", "==", finalCoordinates.latitude)
            .where("longitude", "==", finalCoordinates.longitude)
            .get();
      }

      const coordsChangedForExisting = !existingSpots.empty && (() => {
        const existingData = existingSpots.docs[0].data() || {};
        return existingData.latitude !== finalCoordinates.latitude ||
        existingData.longitude !== finalCoordinates.longitude;
      })();

      if (existingSpots.empty) {
      // Only geocode for NEW spots (if we don't already have address from reverse geocoding)
        if (!address) {
          console.log(
              `Geocoding new spot: ${name} at ${finalCoordinates.latitude}, ${finalCoordinates.longitude}`,
          );

          // Add small delay to respect API rate limits
          if (i > 0) {
            await new Promise((resolve) => setTimeout(resolve, 100));
          }

          const geocodeResult = await geocodeCoordinates(
              finalCoordinates.latitude,
              finalCoordinates.longitude,
              apiKey,
          );

          if (geocodeResult.success) {
            address = geocodeResult.address;
            city = geocodeResult.city;
            countryCode = geocodeResult.countryCode;
            geocoded++;
            console.log(`✓ Geocoded new spot: ${name} - ${address}`);
          } else {
            geocodingFailed++;
            console.warn(
                `✗ Geocoding failed for new spot: ${name} - ${geocodeResult.error}`,
            );
          }
        } else {
        // We have address from reverse geocoding, now get city and country
          console.log(`Getting city/country for spot: ${name} at ${finalCoordinates.latitude}, ${finalCoordinates.longitude}`);

          const geocodeResult = await geocodeCoordinates(
              finalCoordinates.latitude,
              finalCoordinates.longitude,
              apiKey,
          );

          if (geocodeResult.success) {
            city = geocodeResult.city;
            countryCode = geocodeResult.countryCode;
            geocoded++;
            console.log(`✓ Got city/country for spot: ${name} - ${city}, ${countryCode}`);
          } else {
            geocodingFailed++;
            console.warn(`✗ Failed to get city/country for spot: ${name} - ${geocodeResult.error}`);
          }
        }
      } else {
      // For existing spots, keep their current address data unless coords moved.
        const existingSpot = existingSpots.docs[0];
        existingSpotData = existingSpot.data();
        if (coordsChangedForExisting) {
          console.log(
              `Coordinates changed for spot: ${name}; re-geocoding address`,
          );
          if (i > 0) {
            await new Promise((resolve) => setTimeout(resolve, 100));
          }
          const geocodeResult = await geocodeCoordinates(
              finalCoordinates.latitude,
              finalCoordinates.longitude,
              apiKey,
          );
          if (geocodeResult.success) {
            address = geocodeResult.address;
            city = geocodeResult.city;
            countryCode = geocodeResult.countryCode;
            geocoded++;
            console.log(`✓ Re-geocoded moved spot: ${name} - ${address}`);
          } else {
            address = existingSpotData.address;
            city = existingSpotData.city;
            countryCode = existingSpotData.countryCode;
            geocodingFailed++;
            console.warn(
                `✗ Re-geocoding failed for moved spot: ${name} - ${geocodeResult.error}`,
            );
          }
        } else {
          address = existingSpotData.address;
          city = existingSpotData.city;
          countryCode = existingSpotData.countryCode;
          console.log(`Keeping existing address data for spot: ${name}`);
        }
      }

      // Process images + YouTube validation (cache-first pipeline)
      console.log(
          `Processing images for spot: ${name} from source: ${source.name}`,
      );
      const youtubeVideoIds = extractYoutubeVideoIdsFromDescription(
          description || "",
      );
      const imageResult = await ensureSpotImages({
        sourceUrls: extractImageUrls(placemark),
        youtubeVideoIds,
        existing: existingSpotData,
        mode: updateImagesForExistingSpots ? "full" : "light",
        spotName: name,
        folderName: placemark.folderName || "unknown",
      });
      if (Array.isArray(imageResult.issues) && imageResult.issues.length > 0) {
        syncIssues.push(...imageResult.issues);
      }
      const filteredYoutubeVideoIds = imageResult.youtubeVideoIds || [];

      // Clean the description to remove HTML
      const cleanedDescription = cleanDescription(description);
      const effectiveSpotAttributeDefaults = getEffectiveSpotAttributeDefaults(
          sourceDefaultSpotAttributes,
          folderSpotAttributeDefaultsLookup,
          placemark.folderName,
          placemark.folderPath,
      );

      const spotData = {
        name: name.trim(),
        description: cleanedDescription.trim(),
        latitude: finalCoordinates.latitude,
        longitude: finalCoordinates.longitude,
        address: address,
        city: city,
        countryCode: countryCode,
        spotSource: sourceId,
        spotSourceName: source.name,
        spotSourceRemoved: false,
        updatedAt: FieldValue.serverTimestamp(),
        externalSyncLastSeenAt: FieldValue.serverTimestamp(),
        externalSyncLastChangedAt: FieldValue.serverTimestamp(),
      };

      if (placemarkExternalId) {
        spotData.spotSourceExternalId = placemarkExternalId;
      }

      // Optionally record folder name on spot if configured and available
      if (source.recordFolderName === true) {
        if (placemark.folderName) {
          spotData.folderName = placemark.folderName;
        } else {
          spotData.folderName = null;
        }
      }

      const placemarkAttributeDefaults = appliesPlacemarkAttributes ?
      placemarkOsmAttributeDefaults(placemark) :
      null;
      const mergedAttributeDefaults = mergeSpotAttributeDefaults(
          effectiveSpotAttributeDefaults,
          placemarkAttributeDefaults,
      );

      let attributesFilledOnUpdate = false;
      if (existingSpots.empty) {
        if (mergedAttributeDefaults) {
          applySpotAttributeDefaultsToSpotData(
              spotData,
              mergedAttributeDefaults,
          );
        }
      } else if (appliesPlacemarkAttributes) {
      // Preserve existing attributes on the write payload, then fill unset only.
        if (existingSpotData) {
          if (existingSpotData.spotAccess !== undefined) {
            spotData.spotAccess = existingSpotData.spotAccess;
          }
          if (existingSpotData.spotFeatures !== undefined) {
            spotData.spotFeatures = existingSpotData.spotFeatures;
          }
          if (existingSpotData.goodFor !== undefined) {
            spotData.goodFor = existingSpotData.goodFor;
          }
          if (existingSpotData.spotFacilities !== undefined) {
            spotData.spotFacilities = existingSpotData.spotFacilities;
          }
        }
        if (mergedAttributeDefaults) {
          attributesFilledOnUpdate = fillUnsetSpotAttributes(
              spotData,
              mergedAttributeDefaults,
          );
        }
      }

      // Add YouTube video IDs
      // For existing spots with updateImagesForExistingSpots=false, preserve existing array
      // For new spots or when updateImagesForExistingSpots=true, use processed/validated IDs
      if (existingSpots.empty) {
      // New spot - use processed YouTube IDs
        if (filteredYoutubeVideoIds.length > 0) {
          spotData.youtubeVideoIds = filteredYoutubeVideoIds;
        } else if (youtubeVideoIds && youtubeVideoIds.length > 0) {
        // No valid thumbnails found, clear the array
          spotData.youtubeVideoIds = [];
        }
      } else {
      // Existing spot
        if (updateImagesForExistingSpots) {
        // Full sync - use processed YouTube IDs
          if (filteredYoutubeVideoIds.length > 0) {
            spotData.youtubeVideoIds = filteredYoutubeVideoIds;
          } else if (
            (existingSpotData && Array.isArray(existingSpotData.youtubeVideoIds) && existingSpotData.youtubeVideoIds.length > 0) ||
          (youtubeVideoIds && youtubeVideoIds.length > 0)
          ) {
          // Explicitly clear previously stored IDs if thumbnails failed or links now broken
            spotData.youtubeVideoIds = [];
          }
        } else {
        // Default sync - preserve existing YouTube IDs (already set in filteredYoutubeVideoIds)
          if (filteredYoutubeVideoIds.length > 0) {
            spotData.youtubeVideoIds = filteredYoutubeVideoIds;
          }
        // If no existing YouTube IDs, don't set the field to preserve existing state
        }
      }

      // Add image URLs and hashes
      // For existing spots with updateImagesForExistingSpots=false, preserve existing arrays
      // For new spots or when updateImagesForExistingSpots=true, use processed images
      if (existingSpots.empty) {
      // New spot - always use processed images
        if (imageResult.imageUrls.length > 0) {
          spotData.imageUrls = imageResult.imageUrls;
          spotData.imageHashes = imageResult.imageHashes;
        }
      } else {
      // Existing spot
        if (updateImagesForExistingSpots) {
        // Full sync - use processed images
          if (imageResult.imageUrls.length > 0) {
            spotData.imageUrls = imageResult.imageUrls;
            spotData.imageHashes = imageResult.imageHashes;
          } else if (existingSpotData && existingSpotData.imageUrls && existingSpotData.imageUrls.length > 0) {
          // If placemark has no images but existing spot has images, clear them
            spotData.imageUrls = [];
            spotData.imageHashes = [];
          }
        } else {
        // Default sync - preserve existing images (already handled in ensureSpotImages)
          if (imageResult.imageUrls.length > 0) {
            spotData.imageUrls = imageResult.imageUrls;
            spotData.imageHashes = imageResult.imageHashes;
          }
        // If no images returned, don't set imageUrls/imageHashes to preserve existing arrays
        }
      }

      const effectiveImageUrls = Array.isArray(spotData.imageUrls) ?
      spotData.imageUrls :
      (Array.isArray(existingSpotData && existingSpotData.imageUrls) ?
        existingSpotData.imageUrls :
        []);
      spotData.hasImages = deriveHasImages(
          effectiveImageUrls,
          existingSpotData && existingSpotData.imageUrl,
      );

      if (existingSpots.empty) {
      // Create new spot - initialize rating fields to 0 and ranking field
        spotData.averageRating = 0;
        spotData.ratingCount = 0;
        spotData.wilsonLowerBound = 0;
        spotData.ranking = Math.random(); // Random ranking for new spots
        spotData.duplicateOf = null; // Initialize duplicateOf field
        spotData.hidden = false; // Initialize hidden field
        spotData.createdAt = FieldValue.serverTimestamp();
        const newSpotRef = await db.collection("spots").add(cleanUndefinedValues(spotData));
        created++;
        processedSpotIds.add(newSpotRef.id);
        addedSpotSummaries.push({
          id: newSpotRef.id,
          name: spotData.name,
        });
        console.log(
            `Created new spot: ${name} from source: ${source.name} with ${imageResult.imageUrls.length} images and geocoded address`,
        );
      } else {
      // Update existing spot - preserve existing rating and ranking fields
        const existingSpot = existingSpots.docs[0];
        const existingData = existingSpot.data();

        // Preserve existing rating fields if they exist
        if (existingData.averageRating !== undefined) {
          spotData.averageRating = existingData.averageRating;
        }
        if (existingData.ratingCount !== undefined) {
          spotData.ratingCount = existingData.ratingCount;
        }
        if (existingData.wilsonLowerBound !== undefined) {
          spotData.wilsonLowerBound = existingData.wilsonLowerBound;
        }
        // Preserve existing ranking field if it exists
        if (existingData.ranking !== undefined) {
          spotData.ranking = existingData.ranking;
        }
        // Preserve existing duplicateOf field if it exists
        if (existingData.duplicateOf !== undefined) {
          spotData.duplicateOf = existingData.duplicateOf;
        }
        // Preserve existing hidden field if it exists
        if (existingData.hidden !== undefined) {
          spotData.hidden = existingData.hidden;
        }

        // Remove spotSourceRemovedAt field if it exists (only valid in update operations)
        spotData.spotSourceRemovedAt = FieldValue.delete();

        processedSpotIds.add(existingSpot.id);
        if (
          hasImportedSpotContentChanges(existingData, spotData) ||
        attributesFilledOnUpdate
        ) {
          await existingSpot.ref.update(cleanUndefinedValues(spotData));
          updatedSpotSummaries.push({
            id: existingSpot.id,
            name: spotData.name,
          });
          updated++;
          console.log(
              `Updated existing spot: ${name} from source: ${source.name} with ${imageResult.imageUrls.length} images (preserved rating: ${existingData.averageRating || 0}, count: ${existingData.ratingCount || 0})`,
          );
        } else {
          await existingSpot.ref.update({
            externalSyncLastSeenAt: FieldValue.serverTimestamp(),
          });
          unchanged++;
          console.log(
              `Unchanged existing spot: ${name} from source: ${source.name}`,
          );
        }
      }

      // Collect folder name from successfully processed spot if recordFolderName is enabled
      if (source.recordFolderName === true && placemark.folderName) {
        const wasNew = !allFolders.has(placemark.folderName);
        allFolders.add(placemark.folderName);
        console.log(
            `[FOLDER COLLECTION] Added folder "${placemark.folderName}" from spot "${name}" ${wasNew ? "(NEW)" : "(EXISTING)"}`,
        );
      } else if (source.recordFolderName === true) {
        console.log(`[FOLDER COLLECTION] Spot "${name}" has no folder name`);
      }

      // Force garbage collection after every 10 spots to free memory
      if (i % 10 === 0 && global.gc) {
        global.gc();
        console.log(`Processed ${i + 1}/${placemarks.length} spots, forced GC`);
      }

      // Update progress after every spot so full (image) syncs do not sit at 0%
      // for many minutes, and so the worker lease heartbeats continuously.
      const syncProgressUpdate = {
        processedCount: i + 1,
        totalCount: placemarks.length,
        lastProcessedIndex: i + 1,
        runId: syncRunId,
      };
      if (source.recordFolderName === true) {
        syncProgressUpdate.collectedFolders = Array.from(allFolders);
      }
      await sourceDocRef.update({
        syncProgress: syncProgressUpdate,
        syncStartedAt: FieldValue.serverTimestamp(),
      });
      if ((i + 1) % BATCH_SIZE === 0 || (i + 1) === placemarks.length) {
        console.log(`Progress update: ${i + 1}/${placemarks.length} spots processed`);
      }
    }

    // Label spots that were not present in this sync. A resumed sync only
    // knows that when its earlier invocations went through the same list.
    if (startIndex === 0 || resumedRunStartMs !== null) {
      const sourceSpotsSnapshot = await db
          .collection("spots")
          .where("spotSource", "==", sourceId)
          .get();

      const removedDocs = findRemovedSpots(
          sourceSpotsSnapshot.docs,
          processedSpotIds,
          resumedRunStartMs,
      );
      for (const doc of removedDocs) {
        const spotRecord = doc.data() || {};
        await doc.ref.update({
          spotSourceRemoved: true,
          spotSourceRemovedAt: FieldValue.serverTimestamp(),
        });

        removed++;
        removedSpotSummaries.push({
          id: doc.id,
          name: spotRecord.name || doc.id,
        });
      }
    } else {
      console.log(
          `Skipping removal check: sync resumed from index ${startIndex} ` +
          "and the list changed since it started, or isn't known",
      );
    }

    const stats = buildCumulativeStats();

    // Sync completed - finalize durable run and clear progress tracking
    const sourceExtraUpdate = {
      syncInProgress: false,
      syncProgress: FieldValue.delete(),
      syncType: FieldValue.delete(),
      syncStartedAt: FieldValue.delete(),
    };

    // Update allFolders if recordFolderName is enabled
    if (source.recordFolderName === true) {
      console.log(
          `[FOLDER COLLECTION] Final allFolders before sorting: [${Array.from(allFolders).join(", ")}]`,
      );

      // Sort folders by includeFolders order (when set), then alphabetically
      const sortedFolders = sortFoldersByIncludeOrder(allFolders, includeFolders);

      console.log(
          `[FOLDER COLLECTION] Final sorted allFolders: [${sortedFolders.join(", ")}]`,
      );
      sourceExtraUpdate.allFolders = sortedFolders;
    }

    if (syncRunId) {
      await finalizeSyncRunSucceeded(db, FieldValue, {
        runId: syncRunId,
        sourceRef: sourceDocRef,
        stats,
        added: addedSpotSummaries,
        updated: updatedSpotSummaries,
        removed: removedSpotSummaries,
        issues: syncIssues,
        sourceExtraUpdate,
      });
    } else {
      await sourceDocRef.update({
        ...sourceExtraUpdate,
        lastSyncAt: FieldValue.serverTimestamp(),
        lastSyncStats: stats,
      });
    }

    try {
      await db.collection("auditLog").add({
        action: "spotSourceSync",
        spotId: `syncSource:${sourceId}`,
        userId: null,
        userName: "Spot Sync Service",
        timestamp: FieldValue.serverTimestamp(),
        metadata: {
          sourceId: sourceId,
          sourceName: source.name,
          syncType,
          runId: syncRunId,
          status: "succeeded",
          stats: stats,
          addedSpots: addedSpotSummaries,
          updatedSpots: updatedSpotSummaries,
          removedSpots: removedSpotSummaries,
          issueCount: syncIssues.length,
        },
      });
    } catch (error) {
      console.error(
          `Failed to write audit log entry for source ${sourceId}:`,
          error,
      );
    }

    return {
      sourceId: sourceId,
      sourceName: source.name,
      stats,
      runId: syncRunId,
    };
  } catch (error) {
    console.error(`Sync failed for source ${sourceId}:`, error);
    const errorMessage = error && error.message ? error.message : String(error);
    await failSyncRun(db, FieldValue, {
      runId: syncRunId,
      sourceRef: sourceDocRef,
      errorMessage,
      clearInProgress: true,
      stats: {
        total: placemarks.length,
        created,
        updated,
        unchanged,
        removed,
        skipped,
        geocoded,
        geocodingFailed,
      },
      added: addedSpotSummaries,
      updated: updatedSpotSummaries,
      removed: removedSpotSummaries,
      issues: syncIssues,
    });
    await writeAuditLog(db, FieldValue, {
      action: "spotSourceSync",
      spotId: `syncSource:${sourceId}`,
      userId: null,
      userName: "Spot Sync Service",
      metadata: {
        sourceId,
        sourceName: source && source.name ? source.name : null,
        syncType,
        runId: syncRunId,
        status: "failed",
        errorMessage,
        stats: {
          total: placemarks.length,
          created,
          updated,
          unchanged,
          removed,
          skipped,
          geocoded,
          geocodingFailed,
        },
        issueCount: syncIssues.length,
      },
    });
    throw error;
  }
}

/**
 * Maps spot-sync lock conflicts to a client-visible callable error.
 * Plain Error becomes Firebase "internal"; lock races must not.
 * @param {*} error
 * @param {string} fallbackMessage
 */
function throwSpotSyncCallableError(error, fallbackMessage) {
  if (error instanceof HttpsError) {
    throw error;
  }
  if (isSpotSyncLockError(error)) {
    throw new HttpsError("failed-precondition", error.message);
  }
  const message = error && error.message ?
    `${fallbackMessage}: ${error.message}` :
    fallbackMessage;
  throw new HttpsError("internal", message);
}

/**
 * Helper to ensure caller is admin (via custom claim or Firestore users/{uid}.isAdmin)
 * @param {Object} request - The request object
 * @return {Promise<void>} Resolves if admin, throws if not
 */
async function ensureAdmin(request) {
  const auth = request.auth;

  // Only signed-in Firebase users. Callables verify the ID token before this
  // runs; Admin SDK scripts write to Firestore directly instead.
  if (!auth || !auth.uid) {
    throw new Error("Authentication required");
  }

  // Prefer custom claims if set
  if (auth.token && auth.token.admin === true) {
    return;
  }
  // Fallback to Firestore user doc flag
  const userDoc = await db.collection("users").doc(auth.uid).get();
  if (!userDoc.exists || userDoc.data().isAdmin !== true) {
    throw new Error("Admin privileges required");
  }
}

/**
 * Helper to ensure caller is moderator or admin (via custom claims or Firestore users/{uid}.isModerator/isAdmin)
 * @param {Object} request - The request object
 * @return {Promise<void>} Resolves if moderator or admin, throws if not
 */
async function ensureModerator(request) {
  const auth = request.auth;

  // Only signed-in Firebase users. Callables verify the ID token before this
  // runs; Admin SDK scripts write to Firestore directly instead.
  if (!auth || !auth.uid) {
    throw new Error("Authentication required");
  }

  // Prefer custom claims if set (check for admin or moderator)
  if (auth.token) {
    if (auth.token.admin === true || auth.token.moderator === true) {
      return;
    }
  }
  // Fallback to Firestore user doc flag (check for admin or moderator)
  const userDoc = await db.collection("users").doc(auth.uid).get();
  if (!userDoc.exists) {
    throw new Error("Moderator privileges required");
  }
  const userData = userDoc.data();
  if (userData.isAdmin !== true && userData.isModerator !== true) {
    throw new Error("Moderator privileges required");
  }
}

// Function to sync a single source by ID (admin only) — light sync only.
// Full sync must use syncSingleSourceFull so it runs on a separate Cloud Run instance.
exports.syncSingleSource = onCall(
    {
      region: "europe-west1",
      memory: "2GiB", // Increased from 1GiB to handle large image processing
      timeoutSeconds: 3600,
      secrets: ["GOOGLE_MAPS_API_KEY"],
    },
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data || {};

        if (!sourceId) {
          throw new Error("sourceId is required");
        }

        if (request.data && request.data.updateImagesForExistingSpots === true) {
          throw new Error(
              "Full sync must use syncSingleSourceFull " +
              "(separate instance from light sync)",
          );
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        console.log(`Starting light sync for single source: ${sourceId}`);

        // Get the specific sync source
        const sourceDoc = await db.collection("syncSources").doc(sourceId).get();

        if (!sourceDoc.exists) {
          throw new Error(`Sync source with ID ${sourceId} not found`);
        }

        const source = sourceDoc.data();

        if (!source.isActive) {
          throw new Error(`Sync source ${source.name} is not active`);
        }

        try {
          const result = await processSyncSource(
              source,
              sourceId,
              apiKey,
              false,
              0,
              {trigger: TRIGGER_MANUAL},
          );

          const response = {
            success: true,
            message: `Sync completed for source: ${source.name} with geocoding`,
            sourceId: result.sourceId,
            sourceName: result.sourceName,
            stats: result.stats,
          };

          console.log(`Completed sync for source: ${source.name}`, result.stats);
          return response;
        } catch (sourceError) {
          console.error(`Error processing source ${source.name}:`, sourceError);
          throwSpotSyncCallableError(
              sourceError,
              `Failed to sync source ${source.name}`,
          );
        }
      } catch (error) {
        console.error("Error syncing single source:", error);
        throwSpotSyncCallableError(error, "Failed to sync single source");
      }
    },
);

// Manual full sync for a single source (separate Cloud Run service from light).
exports.syncSingleSourceFull = onCall(
    {
      region: "europe-west1",
      memory: "2GiB",
      timeoutSeconds: 3600,
      secrets: ["GOOGLE_MAPS_API_KEY"],
    },
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data || {};

        if (!sourceId) {
          throw new Error("sourceId is required");
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        console.log(`Starting full sync for single source: ${sourceId}`);

        const sourceDoc = await db.collection("syncSources").doc(sourceId).get();

        if (!sourceDoc.exists) {
          throw new Error(`Sync source with ID ${sourceId} not found`);
        }

        const source = sourceDoc.data();

        if (!source.isActive) {
          throw new Error(`Sync source ${source.name} is not active`);
        }

        try {
          const result = await processSyncSource(
              source,
              sourceId,
              apiKey,
              true,
              0,
              {trigger: TRIGGER_MANUAL},
          );

          const response = {
            success: true,
            message: `Full sync completed for source: ${source.name} with geocoding`,
            sourceId: result.sourceId,
            sourceName: result.sourceName,
            stats: result.stats,
          };

          console.log(
              `Completed full sync for source: ${source.name}`,
              result.stats,
          );
          return response;
        } catch (sourceError) {
          console.error(
              `Error processing full sync for source ${source.name}:`,
              sourceError,
          );
          throwSpotSyncCallableError(
              sourceError,
              `Failed to full-sync source ${source.name}`,
          );
        }
      } catch (error) {
        console.error("Error full-syncing single source:", error);
        throwSpotSyncCallableError(error, "Failed to full-sync single source");
      }
    },
);

// Function to resume a sync that is in progress (admin only)
exports.resumeSync = onCall(
    {
      region: "europe-west1",
      memory: "2GiB",
      timeoutSeconds: 3600,
      secrets: ["GOOGLE_MAPS_API_KEY"],
    },
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data || {};

        if (!sourceId) {
          throw new Error("sourceId is required");
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        console.log(`Resuming sync for source: ${sourceId}`);

        // Get the specific sync source
        const sourceDoc = await db.collection("syncSources").doc(sourceId).get();

        if (!sourceDoc.exists) {
          throw new Error(`Sync source with ID ${sourceId} not found`);
        }

        const source = sourceDoc.data();

        if (!source.isActive) {
          throw new Error(`Sync source ${source.name} is not active`);
        }

        // Check if there's a sync in progress
        if (source.syncInProgress !== true) {
          throw new Error(`No sync in progress for source ${source.name}`);
        }

        const syncType = source.syncType || "light";
        const startIndex = source.syncProgress?.lastProcessedIndex || 0;
        const isFullSync = syncType === "full";

        console.log(`Resuming in-progress ${syncType} sync for source: ${source.name} (${sourceId}) from index ${startIndex}`);

        // Refresh source data to get latest state
        const refreshedSourceDoc = await db.collection("syncSources").doc(sourceId).get();
        const refreshedSource = refreshedSourceDoc.data();

        try {
          const result = await processSyncSource(
              refreshedSource,
              sourceId,
              apiKey,
              isFullSync,
              startIndex,
              {trigger: TRIGGER_RESUME},
          );

          const response = {
            success: true,
            message: result.partial ? result.message : `Resumed and completed ${syncType} sync for source: ${source.name}`,
            sourceId: result.sourceId,
            sourceName: result.sourceName,
            stats: result.stats,
            resumed: true,
            partial: result.partial,
          };

          console.log(`Resumed sync for source: ${source.name}`, result.stats);
          return response;
        } catch (sourceError) {
          console.error(`Error resuming sync for source ${source.name}:`, sourceError);
          throwSpotSyncCallableError(
              sourceError,
              `Failed to resume sync for source ${source.name}`,
          );
        }
      } catch (error) {
        console.error("Error resuming sync:", error);
        throwSpotSyncCallableError(error, "Failed to resume sync");
      }
    },
);

// Function to sync all sources from Firestore collection (admin only)
exports.syncAllSources = onCall(
    {
      region: "europe-west1",
      memory: "1GiB",
      timeoutSeconds: 3600,
      secrets: ["GOOGLE_MAPS_API_KEY"],
    },
    async (request) => {
      // Shared by all sources: they run in the same invocation.
      const deadlineMs = syncDeadlineMs(3600);
      try {
        await ensureAdmin(request);

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        const {updateImagesForExistingSpots = false} = request.data || {};

        console.log(`Starting sync for all sources from Firestore (updateImagesForExistingSpots=${updateImagesForExistingSpots})`);

        // Get all active sync sources
        const sourcesSnapshot = await db
            .collection("syncSources")
            .where("isActive", "==", true)
            .get();

        if (sourcesSnapshot.empty) {
          return {
            success: true,
            message: "No active sync sources found",
            results: [],
          };
        }

        const results = [];
        let totalCreated = 0;
        let totalUpdated = 0;
        let totalUnchanged = 0;
        let totalSkipped = 0;
        let totalGeocoded = 0;
        let totalGeocodingFailed = 0;

        // Process each source
        for (const sourceDoc of sourcesSnapshot.docs) {
          const source = sourceDoc.data();
          const sourceId = sourceDoc.id;

          try {
            if (Date.now() >= deadlineMs) {
              throw new Error("Not started: no time left in this run");
            }
            // Use the shared helper function
            const result = await processSyncSource(
                source,
                sourceId,
                apiKey,
                updateImagesForExistingSpots,
                0,
                {trigger: TRIGGER_MANUAL, deadlineMs},
            );

            const sourceResult = {
              sourceId: result.sourceId,
              sourceName: result.sourceName,
              success: true,
              partial: result.partial === true,
              stats: result.stats,
            };

            results.push(sourceResult);
            totalCreated += result.stats.created;
            totalUpdated += result.stats.updated;
            totalUnchanged += result.stats.unchanged || 0;
            totalSkipped += result.stats.skipped;
            totalGeocoded += result.stats.geocoded;
            totalGeocodingFailed += result.stats.geocodingFailed;

            console.log(
                `Completed sync for source: ${source.name}`,
                result.stats,
            );
          } catch (sourceError) {
            console.error(`Error processing source ${source.name}:`, sourceError);
            results.push({
              sourceId: sourceId,
              sourceName: source.name,
              success: false,
              error: sourceError.message,
              stats: {
                total: 0,
                created: 0,
                updated: 0,
                unchanged: 0,
                skipped: 0,
                geocoded: 0,
                geocodingFailed: 0,
                geocodingSuccessRate: "0%",
              },
            });
          }
        }

        const overallResult = {
          success: true,
          message: `Sync completed for ${results.length} sources with geocoding`,
          totalStats: {
            total: totalCreated + totalUpdated + totalUnchanged + totalSkipped,
            created: totalCreated,
            updated: totalUpdated,
            unchanged: totalUnchanged,
            skipped: totalSkipped,
            geocoded: totalGeocoded,
            geocodingFailed: totalGeocodingFailed,
            geocodingSuccessRate:
            totalGeocoded + totalGeocodingFailed > 0 ?
              (
                (totalGeocoded / (totalGeocoded + totalGeocodingFailed)) *
                  100
              ).toFixed(1) + "%" :
              "0%",
          },
          results: results,
        };

        console.log("Overall sync result:", overallResult);
        return overallResult;
      } catch (error) {
        console.error("Error syncing all sources:", error);
        throw new Error(`Failed to sync all sources: ${error.message}`);
      }
    },
);

// Function to create a new sync source (admin only)
exports.createSyncSource = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {
          name,
          kmzUrl,
          description,
          publicUrl,
          instagramHandle,
          isActive = true,
          includeFolders,
          excludeFolders,
          recordFolderName,
          defaultSpotAttributes,
          folderSpotAttributes,
          lightSyncSchedule,
          fullSyncSchedule,
          autoSyncEnabled = false,
          sourceType,
        } = request.data;

        const normalizedSourceType = normalizeSpotSyncSourceType(sourceType);
        const naverShareId = normalizedSourceType === SOURCE_TYPE_NAVERMAP ?
          extractNaverShareId(kmzUrl) :
          null;

        if (!name) {
          throw new Error("name is required");
        }
        if (spotSyncSourceRequiresUrl(normalizedSourceType) && !kmzUrl) {
          throw new Error("name and kmzUrl are required");
        }
        if (normalizedSourceType === SOURCE_TYPE_NAVERMAP && !naverShareId) {
          throw new Error(
              "kmzUrl must be a Naver Map shared bookmark list URL",
          );
        }

        const normalizedInclude = normalizeFolderList(includeFolders);
        const normalizedExclude = normalizeFolderList(excludeFolders);
        if (normalizedInclude.length > 0 && normalizedExclude.length > 0) {
          throw new Error(
              "includeFolders and excludeFolders are mutually exclusive; " +
              "provide only one",
          );
        }

        let defaultPublicUrl = "";
        if (normalizedSourceType === SOURCE_TYPE_OPENSTREETMAP) {
          defaultPublicUrl = "https://www.openstreetmap.org/copyright";
        } else if (normalizedSourceType === SOURCE_TYPE_NAVERMAP) {
          defaultPublicUrl = naverSharePageUrl(naverShareId);
        }

        const sourceData = {
          name: name,
          kmzUrl: normalizedSourceType === SOURCE_TYPE_OPENSTREETMAP ?
            (kmzUrl || "") :
            (kmzUrl || ""),
          sourceType: normalizedSourceType,
          description: description || "",
          publicUrl: publicUrl || defaultPublicUrl,
          instagramHandle: instagramHandle || "",
          isActive: isActive,
          createdAt: FieldValue.serverTimestamp(),
          updatedAt: FieldValue.serverTimestamp(),
        };

        // Add optional folder config only if they have values (mutually exclusive)
        if (normalizedInclude.length > 0) {
          sourceData.includeFolders = normalizedInclude;
        } else if (normalizedExclude.length > 0) {
          sourceData.excludeFolders = normalizedExclude;
        }

        if (typeof recordFolderName === "boolean") {
          sourceData.recordFolderName = recordFolderName;
        }

        const normalizedDefaultSpotAttributes = normalizeSpotAttributeDefaults(
            defaultSpotAttributes,
        );
        if (normalizedDefaultSpotAttributes) {
          sourceData.defaultSpotAttributes = normalizedDefaultSpotAttributes;
        }

        const normalizedFolderSpotAttributes = normalizeFolderSpotAttributeDefaults(
            folderSpotAttributes,
        );
        if (Object.keys(normalizedFolderSpotAttributes).length > 0) {
          sourceData.folderSpotAttributes = normalizedFolderSpotAttributes;
        }

        if (lightSyncSchedule) {
          sourceData.lightSyncSchedule = lightSyncSchedule;
        }
        if (fullSyncSchedule) {
          sourceData.fullSyncSchedule = fullSyncSchedule;
        }
        sourceData.autoSyncEnabled = autoSyncEnabled;

        const docRef = await db.collection("syncSources").add(sourceData);

        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "syncSourceCreate",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {
            sourceId: docRef.id,
            name: name,
          },
        });

        return {
          success: true,
          message: "Sync source created successfully",
          sourceId: docRef.id,
        };
      } catch (error) {
        console.error("Error creating sync source:", error);
        throw new Error(`Failed to create sync source: ${error.message}`);
      }
    },
);

// Function to update a sync source (admin only)
exports.updateSyncSource = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {
          sourceId,
          name,
          kmzUrl,
          description,
          publicUrl,
          instagramHandle,
          isActive,
          includeFolders,
          excludeFolders,
          recordFolderName,
          defaultSpotAttributes,
          folderSpotAttributes,
          lightSyncSchedule,
          fullSyncSchedule,
          autoSyncEnabled,
          sourceType,
        } = request.data;

        if (!sourceId) {
          throw new Error("sourceId is required");
        }

        const updateData = {
          updatedAt: FieldValue.serverTimestamp(),
        };

        if (name !== undefined) updateData.name = name;
        if (kmzUrl !== undefined) updateData.kmzUrl = kmzUrl;
        if (sourceType !== undefined) {
          updateData.sourceType = normalizeSpotSyncSourceType(sourceType);
          if (spotSyncSourceRequiresUrl(updateData.sourceType) &&
              (kmzUrl === undefined || !kmzUrl)) {
            const existingDoc = await db.collection("syncSources").doc(sourceId).get();
            const existingKmz = existingDoc.exists ? existingDoc.data().kmzUrl : null;
            const nextKmz = kmzUrl !== undefined ? kmzUrl : existingKmz;
            if (!nextKmz) {
              throw new Error("kmzUrl is required for this sync source type");
            }
            if (updateData.sourceType === SOURCE_TYPE_NAVERMAP &&
                !extractNaverShareId(nextKmz)) {
              throw new Error(
                  "kmzUrl must be a Naver Map shared bookmark list URL",
              );
            }
          } else if (updateData.sourceType === SOURCE_TYPE_NAVERMAP &&
              !extractNaverShareId(kmzUrl)) {
            throw new Error(
                "kmzUrl must be a Naver Map shared bookmark list URL",
            );
          }
        } else if (kmzUrl !== undefined && kmzUrl) {
          const existingDoc = await db.collection("syncSources").doc(sourceId).get();
          const existingType = existingDoc.exists ?
            existingDoc.data().sourceType :
            SOURCE_TYPE_FILE;
          if (normalizeSpotSyncSourceType(existingType) ===
              SOURCE_TYPE_NAVERMAP &&
              !extractNaverShareId(kmzUrl)) {
            throw new Error(
                "kmzUrl must be a Naver Map shared bookmark list URL",
            );
          }
        }
        if (description !== undefined) updateData.description = description;
        if (publicUrl !== undefined) updateData.publicUrl = publicUrl;
        if (instagramHandle !== undefined) {
          updateData.instagramHandle = instagramHandle;
        }
        if (isActive !== undefined) updateData.isActive = isActive;

        // Folder filters are mutually exclusive: setting one clears the other.
        if (includeFolders !== undefined || excludeFolders !== undefined) {
          const normalizedInclude = includeFolders !== undefined ?
            normalizeFolderList(includeFolders) :
            null;
          const normalizedExclude = excludeFolders !== undefined ?
            normalizeFolderList(excludeFolders) :
            null;

          if (
            normalizedInclude &&
            normalizedInclude.length > 0 &&
            normalizedExclude &&
            normalizedExclude.length > 0
          ) {
            throw new Error(
                "includeFolders and excludeFolders are mutually exclusive; " +
                "provide only one",
            );
          }

          if (normalizedInclude && normalizedInclude.length > 0) {
            updateData.includeFolders = normalizedInclude;
            updateData.excludeFolders = FieldValue.delete();
          } else if (normalizedExclude && normalizedExclude.length > 0) {
            updateData.excludeFolders = normalizedExclude;
            updateData.includeFolders = FieldValue.delete();
          } else {
            // Cleared filter(s): remove whichever side(s) the client sent
            if (includeFolders !== undefined) {
              updateData.includeFolders = FieldValue.delete();
            }
            if (excludeFolders !== undefined) {
              updateData.excludeFolders = FieldValue.delete();
            }
          }
        }
        if (recordFolderName !== undefined) {
          if (typeof recordFolderName === "boolean") {
            updateData.recordFolderName = recordFolderName;
          } else if (recordFolderName === null) {
            updateData.recordFolderName = FieldValue.delete();
          }
        }
        if (defaultSpotAttributes !== undefined) {
          if (defaultSpotAttributes === null) {
            updateData.defaultSpotAttributes = FieldValue.delete();
          } else {
            const normalizedDefaultSpotAttributes = normalizeSpotAttributeDefaults(
                defaultSpotAttributes,
            );
            if (normalizedDefaultSpotAttributes) {
              updateData.defaultSpotAttributes = normalizedDefaultSpotAttributes;
            } else {
              updateData.defaultSpotAttributes = FieldValue.delete();
            }
          }
        }
        if (folderSpotAttributes !== undefined) {
          if (folderSpotAttributes === null) {
            updateData.folderSpotAttributes = FieldValue.delete();
          } else {
            const normalizedFolderSpotAttributes = normalizeFolderSpotAttributeDefaults(
                folderSpotAttributes,
            );
            if (Object.keys(normalizedFolderSpotAttributes).length > 0) {
              updateData.folderSpotAttributes = normalizedFolderSpotAttributes;
            } else {
              updateData.folderSpotAttributes = FieldValue.delete();
            }
          }
        }
        if (lightSyncSchedule !== undefined) {
          if (lightSyncSchedule && lightSyncSchedule.trim().length > 0) {
            updateData.lightSyncSchedule = lightSyncSchedule.trim();
          } else {
            updateData.lightSyncSchedule = FieldValue.delete();
          }
        }
        if (fullSyncSchedule !== undefined) {
          if (fullSyncSchedule && fullSyncSchedule.trim().length > 0) {
            updateData.fullSyncSchedule = fullSyncSchedule.trim();
          } else {
            updateData.fullSyncSchedule = FieldValue.delete();
          }
        }
        if (autoSyncEnabled !== undefined) {
          updateData.autoSyncEnabled = autoSyncEnabled;
        }

        await db.collection("syncSources").doc(sourceId).update(updateData);

        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "syncSourceUpdate",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {
            sourceId,
            name: name !== undefined ? name : null,
          },
        });

        return {
          success: true,
          message: "Sync source updated successfully",
          sourceId: sourceId,
        };
      } catch (error) {
        console.error("Error updating sync source:", error);
        throw new Error(`Failed to update sync source: ${error.message}`);
      }
    },
);

// Upload or replace the KML/KMZ file for a Google Earth sync source (admin only)
exports.uploadSyncSourceKml = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 120},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {
          sourceId,
          fileData,
          fileName,
          contentType,
        } = request.data || {};

        if (!sourceId || !fileData || !fileName) {
          throw new Error("sourceId, fileData, and fileName are required");
        }

        const sourceRef = db.collection("syncSources").doc(sourceId);
        const sourceDoc = await sourceRef.get();
        if (!sourceDoc.exists) {
          throw new Error("Sync source not found");
        }

        const sourceData = sourceDoc.data() || {};
        if (sourceData.sourceType !== SOURCE_TYPE_GOOGLE_EARTH) {
          throw new Error("KML upload is only supported for Google Earth sync sources");
        }

        const fileBuffer = Buffer.from(fileData, "base64");
        if (!fileBuffer.length) {
          throw new Error("Uploaded file is empty");
        }
        if (fileBuffer.length > 20 * 1024 * 1024) {
          throw new Error("Uploaded file exceeds 20 MB limit");
        }

        const format = detectImportFormatFromBuffer(fileBuffer, fileName);
        if (format !== "kml" && format !== "kmz") {
          throw new Error("Uploaded file must be a KML or KMZ export");
        }

        const storagePath = buildGoogleEarthStoragePath(sourceId, fileName);
        const resolvedContentType = typeof contentType === "string" && contentType ?
          contentType :
          (format === "kmz" ?
            "application/vnd.google-earth.kmz" :
            "application/vnd.google-earth.kml+xml");

        await bucket.file(storagePath).save(fileBuffer, {
          metadata: {
            contentType: resolvedContentType,
            cacheControl: "private, max-age=0",
          },
        });

        const kmlContent = format === "kmz" ?
          await extractKmlFromKmz(fileBuffer) :
          fileBuffer.toString("utf8");
        const topLevelFolders = await parseKmlTopLevelFolders(kmlContent);
        const placemarkCount = (await parseKmlPlacemarks(kmlContent)).length;

        const previousPath = typeof sourceData.kmlStoragePath === "string" ?
          sourceData.kmlStoragePath.trim() :
          "";
        if (previousPath && previousPath !== storagePath) {
          try {
            await bucket.file(previousPath).delete({ignoreNotFound: true});
          } catch (cleanupError) {
            console.warn(
                `Failed to delete previous Google Earth import at ${previousPath}:`,
                cleanupError,
            );
          }
        }

        await sourceRef.update({
          kmlStoragePath: storagePath,
          kmlFileName: String(fileName).trim(),
          kmlUploadedAt: FieldValue.serverTimestamp(),
          updatedAt: FieldValue.serverTimestamp(),
        });

        return {
          success: true,
          sourceId,
          kmlStoragePath: storagePath,
          kmlFileName: String(fileName).trim(),
          topLevelFolders,
          placemarkCount,
          message: `Uploaded ${fileName} (${placemarkCount} placemarks)`,
        };
      } catch (error) {
        console.error("Error uploading sync source KML:", error);
        throw new Error(`Failed to upload sync source KML: ${error.message}`);
      }
    },
);

// Upload or replace logo for a spot sync source (admin only).
exports.uploadSyncSourceLogo = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 60},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId, imageData, contentType} = request.data || {};
        if (!sourceId) {
          throw new Error("sourceId is required");
        }
        const result = await persistSourceLogoUpload({
          collectionName: "syncSources",
          kind: "spot",
          sourceId,
          imageData,
          contentType,
        });
        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "syncSourceLogoUpload",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {sourceId: String(sourceId).trim()},
        });
        return {success: true, ...result};
      } catch (error) {
        console.error("Error uploading sync source logo:", error);
        throw new Error(`Failed to upload sync source logo: ${error.message}`);
      }
    },
);

// Remove logo for a spot sync source (admin only).
exports.removeSyncSourceLogo = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data || {};
        if (!sourceId) {
          throw new Error("sourceId is required");
        }
        await removeSourceLogoFromDoc("syncSources", sourceId);
        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "syncSourceLogoRemove",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {sourceId: String(sourceId).trim()},
        });
        return {success: true, sourceId: String(sourceId).trim()};
      } catch (error) {
        console.error("Error removing sync source logo:", error);
        throw new Error(`Failed to remove sync source logo: ${error.message}`);
      }
    },
);

// Function to delete a sync source (admin only)
exports.deleteSyncSource = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data;

        if (!sourceId) {
          throw new Error("sourceId is required");
        }

        const sourceDoc = await db.collection("syncSources").doc(sourceId).get();
        if (!sourceDoc.exists) {
          throw new Error("Sync source not found");
        }
        const sourceName = sourceDoc.data().name || null;
        await deleteGoogleEarthImportFiles(sourceDoc.data());
        await deleteSourceLogoAtPath(
            bucket,
            sourceDoc.data().logoStoragePath,
        );
        await db.collection("syncSources").doc(sourceId).delete();

        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "syncSourceDelete",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {
            sourceId,
            name: sourceName,
          },
        });

        return {
          success: true,
          message: "Sync source deleted successfully",
          sourceId: sourceId,
        };
      } catch (error) {
        console.error("Error deleting sync source:", error);
        throw new Error(`Failed to delete sync source: ${error.message}`);
      }
    },
);

// Function to get all sync sources. includeInactive allowed only for admins
exports.getSyncSources = onCall({region: "europe-west1"}, async (request) => {
  try {
    let {includeInactive = false, summaryOnly = false} = request.data;

    // Only admins may include inactive sources
    try {
      await ensureAdmin(request);
    } catch (e) {
      includeInactive = false;
    }

    let query = db.collection("syncSources");

    if (!includeInactive) {
      query = query.where("isActive", "==", true);
    }

    // Try to get sources with orderBy, but fallback to basic query if it fails
    let snapshot;
    try {
      snapshot = await query.orderBy("createdAt", "desc").get();
    } catch (orderByError) {
      console.log(
          "OrderBy failed, trying without orderBy:",
          orderByError.message,
      );
      snapshot = await query.get();
    }

    let sources;
    if (summaryOnly) {
      sources = snapshot.docs.map((doc) => {
        const data = doc.data();
        return {
          id: doc.id,
          name: data.name || "",
          recordFolderName: data.recordFolderName ?? null,
          allFolders: data.allFolders ?? null,
        };
      });
    } else {
      sources = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));
    }

    return {
      success: true,
      sources: sources,
      count: sources.length,
    };
  } catch (error) {
    console.error("Error getting sync sources:", error);
    throw new Error(`Failed to get sync sources: ${error.message}`);
  }
});

// Function to get a single sync source by ID (full details, for details dialog)
exports.getSyncSource = onCall({region: "europe-west1"}, async (request) => {
  try {
    const {sourceId} = request.data;
    if (!sourceId || typeof sourceId !== "string") {
      throw new Error("sourceId is required");
    }

    const doc = await db.collection("syncSources").doc(sourceId).get();
    if (!doc.exists) {
      return {success: false, error: "Source not found", source: null};
    }

    const data = doc.data();
    const source = {id: doc.id, ...data};

    return {
      success: true,
      source: source,
    };
  } catch (error) {
    console.error("Error getting sync source:", error);
    throw new Error(`Failed to get sync source: ${error.message}`);
  }
});

/**
 * Normalizes and validates an external ICS URL.
 * @param {*} value
 * @return {string}
 */
function normalizeIcsUrl(value) {
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new Error("icsUrl is required");
  }
  const trimmed = value.trim();
  let parsed;
  try {
    parsed = new URL(trimmed);
  } catch (_) {
    throw new Error("icsUrl must be a valid URL");
  }
  if (parsed.protocol !== "https:" && parsed.protocol !== "http:") {
    throw new Error("icsUrl must use http or https");
  }
  return parsed.toString();
}

/**
 * Normalizes and validates a feed URL for an event sync source type.
 * @param {*} value
 * @param {"ics"|"boomTechPublishedCalendar"|"wixEventsCalendar"|
 *   "squarespaceCalendar"|"jumpEventsNl"|"momenceHostSchedule"|
 *   "eventbriteCollection"|"streemParkour"|"parkourScore"|
 *   "supaTakeover"} sourceType
 * @return {string}
 */
function normalizeEventSyncFeedUrl(value, sourceType) {
  const normalizedType = normalizeEventSyncSourceType(sourceType);
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_SQUARESPACE_CALENDAR) {
    return normalizeSquarespaceEventsPageUrl(value);
  }
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_WIX_EVENTS_CALENDAR) {
    return normalizeWixEventsPageUrl(value);
  }
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_JUMP_EVENTS_NL) {
    return normalizeJumpEventsFeedUrl(value);
  }
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_MOMENCE_HOST_SCHEDULE) {
    return normalizeMomenceFeedUrl(value);
  }
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_EVENTBRITE_COLLECTION) {
    return normalizeEventbriteCollectionUrl(value);
  }
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_STREEM_PARKOUR) {
    return normalizeStreemParkourFeedUrl(value);
  }
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_PARKOUR_SCORE) {
    return normalizeParkourScoreFeedUrl(value);
  }
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_SUPA_TAKEOVER) {
    return normalizeSupaTakeoverFeedUrl(value);
  }
  if (normalizedType !== EVENT_SYNC_SOURCE_TYPE_BOOMTECH_PUBLISHED_CALENDAR) {
    return normalizeIcsUrl(value);
  }

  if (typeof value !== "string" || value.trim().length === 0) {
    throw new Error("icsUrl is required");
  }
  const trimmed = value.trim();
  let parsed;
  try {
    parsed = new URL(trimmed);
  } catch (_) {
    throw new Error("icsUrl must be a valid URL");
  }
  if (parsed.protocol !== "https:" && parsed.protocol !== "http:") {
    throw new Error("icsUrl must use http or https");
  }
  if (!parsed.pathname.includes("/api/published_calendar")) {
    throw new Error(
        "boomTechPublishedCalendar icsUrl must point to /api/published_calendar",
    );
  }
  return parsed.toString();
}

/**
 * Resolves a feed URL for storage and sync.
 * Momence page URLs are fetched so the stored value is the host-schedule API.
 * @param {*} value
 * @param {string} sourceType
 * @return {Promise<Object>} canonicalUrl and publicUrl.
 */
async function resolveEventSyncFeedUrl(value, sourceType) {
  const normalizedType = normalizeEventSyncSourceType(sourceType);
  if (normalizedType === EVENT_SYNC_SOURCE_TYPE_MOMENCE_HOST_SCHEDULE) {
    return resolveMomenceFeedUrl(value, downloadTextFromUrl);
  }
  return {
    canonicalUrl: normalizeEventSyncFeedUrl(value, normalizedType),
    publicUrl: null,
  };
}

/**
 * Copies feed-provided coordinates onto a create/update payload when present.
 * @param {Object} target
 * @param {Object} parsedEvent
 * @return {boolean}
 */
function applyParsedEventCoordinates(target, parsedEvent) {
  if (!hasStoredEventCoordinates(parsedEvent)) return false;
  target.latitude = Number(parsedEvent.latitude);
  target.longitude = Number(parsedEvent.longitude);
  return true;
}

/**
 * Looks up city/country for coordinates via Google Maps reverse geocoding.
 * @param {number} latitude
 * @param {number} longitude
 * @param {Object=} options
 * @param {string=} options.googleMapsApiKey
 * @param {Map<string, Object|null>=} options.geocodeCache
 * @return {Promise<{city: (string|null), countryCode: (string|null)}|null>}
 */
async function lookupExternalEventPlaceFromCoordinates(
    latitude,
    longitude,
    options = {},
) {
  const lat = Number(latitude);
  const lng = Number(longitude);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;

  const apiKey = options.googleMapsApiKey;
  if (typeof apiKey !== "string" || apiKey.trim().length === 0) {
    logger.warn("externalEventPlaceLookup.skippedMissingApiKey", {
      fn: "lookupExternalEventPlaceFromCoordinates",
      latitude: lat,
      longitude: lng,
    });
    return null;
  }

  const cacheKey = `ll:${lat.toFixed(5)},${lng.toFixed(5)}`;
  const geocodeCache = options.geocodeCache;
  if (geocodeCache instanceof Map && geocodeCache.has(cacheKey)) {
    return geocodeCache.get(cacheKey);
  }

  const geocodeResult = await geocodeCoordinates(lat, lng, apiKey);
  const place = geocodeResult && geocodeResult.success ? {
    city: typeof geocodeResult.city === "string" &&
      geocodeResult.city.trim().length > 0 ?
      geocodeResult.city.trim() :
      null,
    countryCode: typeof geocodeResult.countryCode === "string" &&
      geocodeResult.countryCode.trim().length > 0 ?
      geocodeResult.countryCode.trim().toUpperCase() :
      null,
  } : null;

  if (geocodeCache instanceof Map) geocodeCache.set(cacheKey, place);
  return place;
}

/**
 * Fills city/country from coordinates when missing.
 * @param {Object} target
 * @param {number} latitude
 * @param {number} longitude
 * @param {Object=} options
 * @return {Promise<boolean>} true when at least one place field was written
 */
async function applyExternalEventPlaceFromCoordinates(
    target,
    latitude,
    longitude,
    options = {},
) {
  const place = await lookupExternalEventPlaceFromCoordinates(
      latitude,
      longitude,
      options,
  );
  if (!place) return false;
  let wrote = false;
  if (place.city) {
    target.city = place.city;
    wrote = true;
  }
  if (place.countryCode) {
    target.countryCode = place.countryCode;
    wrote = true;
  }
  return wrote;
}

/**
 * @param {string|null|undefined} title
 * @return {string}
 */
function sanitizeExternalEventImageName(title) {
  const cleaned = typeof title === "string" ?
    title.replace(/[^a-zA-Z0-9]+/g, "_").replace(/^_+|_+$/g, "") :
    "";
  return cleaned.length > 0 ? cleaned.slice(0, 80) : "event";
}

/**
 * Resolves feed image URL into hosted imageUrls for an external event.
 * @param {Object} parsedEvent
 * @param {Object|null|undefined} existingData
 * @return {Promise<{externalImageUrl: (string|null), imageUrls: (Array<string>|null), uploaded: boolean}>}
 */
async function resolveExternalEventImages(parsedEvent, existingData = null) {
  const incomingUrl = typeof parsedEvent.externalImageUrl === "string" ?
    parsedEvent.externalImageUrl.trim() :
    "";
  const existingExternalUrl = existingData &&
      typeof existingData.externalImageUrl === "string" ?
    existingData.externalImageUrl.trim() :
    "";
  const existingImageUrls = existingData && Array.isArray(existingData.imageUrls) ?
    existingData.imageUrls.filter((url) => typeof url === "string" && url.trim()) :
    [];

  if (!incomingUrl) {
    return {
      externalImageUrl: null,
      imageUrls: existingExternalUrl ? [] : null,
      uploaded: false,
    };
  }

  if (incomingUrl === existingExternalUrl && existingImageUrls.length > 0) {
    return {
      externalImageUrl: incomingUrl,
      imageUrls: existingImageUrls,
      uploaded: false,
    };
  }

  const uploaded = await downloadAndUploadImage(
      incomingUrl,
      sanitizeExternalEventImageName(parsedEvent.title),
      0,
      null,
      "events",
  );
  if (uploaded && uploaded.url) {
    return {
      externalImageUrl: incomingUrl,
      imageUrls: [uploaded.url],
      uploaded: true,
    };
  }

  // Keep previous hosted image if re-download fails and source URL is unchanged.
  if (incomingUrl === existingExternalUrl && existingImageUrls.length > 0) {
    return {
      externalImageUrl: incomingUrl,
      imageUrls: existingImageUrls,
      uploaded: false,
    };
  }

  return {
    externalImageUrl: incomingUrl,
    imageUrls: [],
    uploaded: false,
  };
}

/**
 * Attempts to geocode one imported event address using a per-sync cache.
 * @param {string|null|undefined} address
 * @param {Object} options
 * @param {string=} options.googleMapsApiKey
 * @param {Map<string, Object|null>=} options.geocodeCache
 * @return {Promise<Object|null>}
 */
async function geocodeExternalEventAddress(address, options = {}) {
  const normalizedAddress = typeof address === "string" ? address.trim() : "";
  if (normalizedAddress.length === 0) return null;
  const cacheKey = normalizedAddress.toLowerCase();
  const geocodeCache = options.geocodeCache;
  if (geocodeCache instanceof Map && geocodeCache.has(cacheKey)) {
    return geocodeCache.get(cacheKey);
  }

  const apiKey = options.googleMapsApiKey;
  if (typeof apiKey !== "string" || apiKey.trim().length === 0) {
    logger.warn("externalEventGeocode.skippedMissingApiKey", {
      fn: "geocodeExternalEventAddress",
      addressSnippet: normalizedAddress.slice(0, 120),
    });
    if (geocodeCache instanceof Map) geocodeCache.set(cacheKey, null);
    return null;
  }

  const geocodeResult = await reverseGeocodeAddress(normalizedAddress, apiKey);
  const hasValidCoordinates = geocodeResult &&
      geocodeResult.success &&
      Number.isFinite(geocodeResult.latitude) &&
      Number.isFinite(geocodeResult.longitude);

  const geocodedLocation = hasValidCoordinates ? {
    latitude: geocodeResult.latitude,
    longitude: geocodeResult.longitude,
    city: typeof geocodeResult.city === "string" &&
      geocodeResult.city.trim().length > 0 ?
      geocodeResult.city.trim() :
      null,
    countryCode: typeof geocodeResult.countryCode === "string" &&
      geocodeResult.countryCode.trim().length > 0 ?
      geocodeResult.countryCode.trim().toUpperCase() :
      null,
    address: typeof geocodeResult.formattedAddress === "string" &&
      geocodeResult.formattedAddress.trim().length > 0 ?
      geocodeResult.formattedAddress.trim() :
      null,
  } : null;
  if (!hasValidCoordinates) {
    logger.warn("externalEventGeocode.noCoordinatesFromMaps", {
      fn: "geocodeExternalEventAddress",
      addressSnippet: normalizedAddress.slice(0, 120),
      geocodeReportedSuccess: geocodeResult?.success === true,
      geocodeError: geocodeResult?.error || null,
    });
  }
  if (geocodeCache instanceof Map) geocodeCache.set(cacheKey, geocodedLocation);
  return geocodedLocation;
}

/**
 * Writes sync-owned linked spots (when the source sets `spotIds`), the
 * suggested event, the SUPA Takeover link and the import's own ParkourScore
 * id. The SUPA Takeover link is replaced whole on every sync. A suggested event is
 * never applied: `duplicateOf` stays with moderators. The id is added to
 * `parkourScoreEventIds`, never removed.
 * @param {Object} target Create or update payload.
 * @param {Object} parsedEvent
 * @param {Object|null} existingData Null on create.
 */
function applyExternalEventSuggestions(target, parsedEvent, existingData) {
  if (Array.isArray(parsedEvent.spotIds)) {
    target.spotIds = [...parsedEvent.spotIds];
  }
  for (const field of ["suggestedEventId"]) {
    const value = typeof parsedEvent[field] === "string" ?
      parsedEvent[field].trim() :
      "";
    if (value) {
      target[field] = value;
    } else if (existingData && existingData[field] != null) {
      target[field] = FieldValue.delete();
    }
  }
  const supaTakeover = parsedEvent.supaTakeover;
  if (supaTakeover && typeof supaTakeover === "object") {
    target.supaTakeover = {
      id: String(supaTakeover.id),
      url: supaTakeover.url || null,
      challengeCount: Number.isInteger(supaTakeover.challengeCount) ?
        supaTakeover.challengeCount :
        0,
    };
  }
  const parkourScoreEventId =
    typeof parsedEvent.parkourScoreEventId === "string" ?
      parsedEvent.parkourScoreEventId.trim() :
      "";
  if (!parkourScoreEventId) return;
  if (!existingData) {
    target.parkourScoreEventIds = [parkourScoreEventId];
    return;
  }
  const existingIds = Array.isArray(existingData.parkourScoreEventIds) ?
    existingData.parkourScoreEventIds :
    [];
  if (!existingIds.includes(parkourScoreEventId)) {
    target.parkourScoreEventIds = FieldValue.arrayUnion(parkourScoreEventId);
  }
}

/**
 * Builds Firestore payload for newly imported external events.
 * @param {Object} parsedEvent
 * @param {Object=} options
 * @param {string=} options.googleMapsApiKey
 * @param {Map<string, Object|null>=} options.geocodeCache
 * @return {Promise<Object>}
 */
async function buildExternalEventCreateData(parsedEvent, options = {}) {
  const createData = {
    title: parsedEvent.title,
    startAt: parsedEvent.startAt,
    spotIds: [],
    spotListIds: [],
    imageUrls: [],
    hidden: false,
    needsModeratorReview: true,
    createdBy: "external-event-sync",
    eventSourceId: parsedEvent.eventSourceId,
    eventSourceName: parsedEvent.eventSourceName,
    externalEventUid: parsedEvent.externalEventUid,
    externalEventKey: parsedEvent.externalEventKey,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
    externalSyncLastSeenAt: FieldValue.serverTimestamp(),
    externalSyncLastChangedAt: FieldValue.serverTimestamp(),
  };

  if (parsedEvent.description) createData.description = parsedEvent.description;
  if (parsedEvent.websiteUrl) createData.websiteUrl = parsedEvent.websiteUrl;
  if (parsedEvent.address) createData.address = parsedEvent.address;
  if (parsedEvent.endAt) createData.endAt = parsedEvent.endAt;
  if (parsedEvent.isDateOnly === true) createData.isDateOnly = true;
  if (parsedEvent.timeZone) createData.timeZone = parsedEvent.timeZone;
  if (parsedEvent.timeZoneSource) {
    createData.timeZoneSource = parsedEvent.timeZoneSource;
  }
  if (parsedEvent.externalEventRecurrenceId) {
    createData.externalEventRecurrenceId = parsedEvent.externalEventRecurrenceId;
  }
  applyExternalEventSuggestions(createData, parsedEvent, null);

  const resolvedImages = await resolveExternalEventImages(parsedEvent, null);
  if (resolvedImages.externalImageUrl) {
    createData.externalImageUrl = resolvedImages.externalImageUrl;
  }
  if (Array.isArray(resolvedImages.imageUrls) &&
      resolvedImages.imageUrls.length > 0) {
    createData.imageUrls = resolvedImages.imageUrls;
  }

  if (applyParsedEventCoordinates(createData, parsedEvent)) {
    // Feed already provided coordinates; still look up city/country.
    await applyExternalEventPlaceFromCoordinates(
        createData,
        createData.latitude,
        createData.longitude,
        options,
    );
  } else if (shouldGeocodeExternalEventAddress(null, parsedEvent)) {
    const geocodedLocation = await geocodeExternalEventAddress(
        parsedEvent.address,
        options,
    );
    if (geocodedLocation) {
      createData.latitude = geocodedLocation.latitude;
      createData.longitude = geocodedLocation.longitude;
      if (geocodedLocation.city) createData.city = geocodedLocation.city;
      if (geocodedLocation.countryCode) {
        createData.countryCode = geocodedLocation.countryCode;
      }
      if (!createData.address && geocodedLocation.address) {
        createData.address = geocodedLocation.address;
      }
    }
  }

  return createData;
}

/**
 * Builds Firestore update payload for changed external events.
 * @param {Object} parsedEvent
 * @param {Object} existingData
 * @param {Object=} options
 * @param {string=} options.googleMapsApiKey
 * @param {Map<string, Object|null>=} options.geocodeCache
 * @return {Promise<Object>}
 */
async function buildExternalEventChangedUpdate(
    parsedEvent,
    existingData,
    options = {},
) {
  const updateData = {
    title: parsedEvent.title,
    startAt: parsedEvent.startAt,
    eventSourceId: parsedEvent.eventSourceId,
    eventSourceName: parsedEvent.eventSourceName,
    externalEventUid: parsedEvent.externalEventUid,
    externalEventKey: parsedEvent.externalEventKey,
    updatedAt: FieldValue.serverTimestamp(),
    externalSyncLastSeenAt: FieldValue.serverTimestamp(),
    externalSyncLastChangedAt: FieldValue.serverTimestamp(),
  };

  updateData.description = parsedEvent.description || FieldValue.delete();
  updateData.websiteUrl = parsedEvent.websiteUrl || FieldValue.delete();
  updateData.address = parsedEvent.address || FieldValue.delete();
  updateData.endAt = parsedEvent.endAt || FieldValue.delete();
  updateData.externalEventRecurrenceId =
    parsedEvent.externalEventRecurrenceId || FieldValue.delete();
  if (parsedEvent.isDateOnly === true) {
    updateData.isDateOnly = true;
  } else {
    updateData.isDateOnly = FieldValue.delete();
  }
  if (parsedEvent.timeZone) {
    updateData.timeZone = parsedEvent.timeZone;
  } else {
    updateData.timeZone = FieldValue.delete();
  }
  if (parsedEvent.timeZoneSource) {
    updateData.timeZoneSource = parsedEvent.timeZoneSource;
  } else {
    updateData.timeZoneSource = FieldValue.delete();
  }
  applyExternalEventSuggestions(updateData, parsedEvent, existingData);

  const resolvedImages = await resolveExternalEventImages(
      parsedEvent,
      existingData,
  );
  if (resolvedImages.externalImageUrl) {
    updateData.externalImageUrl = resolvedImages.externalImageUrl;
  } else {
    updateData.externalImageUrl = FieldValue.delete();
  }
  if (Array.isArray(resolvedImages.imageUrls)) {
    if (resolvedImages.imageUrls.length > 0) {
      updateData.imageUrls = resolvedImages.imageUrls;
    } else {
      updateData.imageUrls = FieldValue.delete();
    }
  }

  const addressChanged = hasExternalEventAddressChanged(
      existingData,
      parsedEvent,
  );

  if (applyParsedEventCoordinates(updateData, parsedEvent)) {
    // Keep feed coordinates; refresh city/country when address changed or missing.
    if (addressChanged || !hasExternalEventPlaceFields(existingData)) {
      const wrotePlace = await applyExternalEventPlaceFromCoordinates(
          updateData,
          updateData.latitude,
          updateData.longitude,
          options,
      );
      if (!wrotePlace && addressChanged) {
        updateData.city = FieldValue.delete();
        updateData.countryCode = FieldValue.delete();
      }
    }
  } else if (addressChanged) {
    if (shouldGeocodeExternalEventAddress(existingData, parsedEvent)) {
      const geocodedLocation = await geocodeExternalEventAddress(
          parsedEvent.address,
          options,
      );
      updateData.latitude = geocodedLocation ?
        geocodedLocation.latitude :
        FieldValue.delete();
      updateData.longitude = geocodedLocation ?
        geocodedLocation.longitude :
        FieldValue.delete();
      updateData.city = geocodedLocation && geocodedLocation.city ?
        geocodedLocation.city :
        FieldValue.delete();
      updateData.countryCode = geocodedLocation && geocodedLocation.countryCode ?
        geocodedLocation.countryCode :
        FieldValue.delete();
      if (geocodedLocation && geocodedLocation.address) {
        updateData.address = geocodedLocation.address;
      }
    } else {
      updateData.latitude = FieldValue.delete();
      updateData.longitude = FieldValue.delete();
      updateData.city = FieldValue.delete();
      updateData.countryCode = FieldValue.delete();
    }
  } else if (shouldGeocodeExternalEventAddress(existingData, parsedEvent)) {
    const geocodedLocation = await geocodeExternalEventAddress(
        parsedEvent.address,
        options,
    );
    if (geocodedLocation) {
      updateData.latitude = geocodedLocation.latitude;
      updateData.longitude = geocodedLocation.longitude;
      if (geocodedLocation.city) updateData.city = geocodedLocation.city;
      if (geocodedLocation.countryCode) {
        updateData.countryCode = geocodedLocation.countryCode;
      }
      if (!parsedEvent.address && geocodedLocation.address) {
        updateData.address = geocodedLocation.address;
      }
    }
  } else if (
    hasStoredEventCoordinates(existingData) &&
    !hasExternalEventPlaceFields(existingData)
  ) {
    await applyExternalEventPlaceFromCoordinates(
        updateData,
        existingData.latitude,
        existingData.longitude,
        options,
    );
  }

  return updateData;
}

/** Stale event-sync lock recovery window (callable timeout is 1 hour). */
const EVENT_SYNC_LOCK_STALE_MS = 2 * 60 * 60 * 1000;

/**
 * Acquires an exclusive sync lock on an event sync source document.
 * @param {FirebaseFirestore.DocumentReference} sourceRef
 * @return {Promise<void>}
 */
async function acquireEventSyncLock(sourceRef) {
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(sourceRef);
    if (!snap.exists) {
      throw new Error("Event sync source not found");
    }
    const data = snap.data() || {};
    if (data.syncInProgress === true) {
      const startedAt = data.syncStartedAt &&
          typeof data.syncStartedAt.toDate === "function" ?
        data.syncStartedAt.toDate() :
        null;
      const ageMs = startedAt ? Date.now() - startedAt.getTime() : 0;
      if (!startedAt || ageMs < EVENT_SYNC_LOCK_STALE_MS) {
        throw new Error(
            "Sync already in progress for this event source. " +
            "Wait for it to finish, then try again.",
        );
      }
      logger.warn("externalEventSync.staleLockRecovered", {
        sourceId: sourceRef.id,
        syncStartedAt: startedAt ? startedAt.toISOString() : null,
        ageMs,
      });
    }
    tx.update(sourceRef, {
      syncInProgress: true,
      syncStartedAt: FieldValue.serverTimestamp(),
    });
  });
}

/**
 * Clears the exclusive sync lock on an event sync source document.
 * @param {FirebaseFirestore.DocumentReference} sourceRef
 * @return {Promise<void>}
 */
async function releaseEventSyncLock(sourceRef) {
  try {
    await sourceRef.update({
      syncInProgress: false,
      syncStartedAt: FieldValue.delete(),
    });
  } catch (error) {
    logger.error("externalEventSync.lockReleaseFailed", {
      sourceId: sourceRef.id,
      error: error && error.message ? error.message : String(error),
    });
  }
}

/**
 * Syncs one external event source into events collection.
 * @param {DocumentSnapshot} sourceDoc
 * @param {Object} [options={}]
 * @param {string} [options.trigger] - manual | scheduled
 * @return {Promise<Object>}
 */
async function syncExternalEventSource(sourceDoc, options = {}) {
  const sourceData = sourceDoc.data() || {};
  const sourceId = sourceDoc.id;
  const sourceName = typeof sourceData.name === "string" &&
      sourceData.name.trim().length > 0 ?
    sourceData.name.trim() :
    sourceId;
  const sourceType = normalizeEventSyncSourceType(sourceData.sourceType);
  const trigger = options.trigger || TRIGGER_MANUAL;
  let syncRunId = null;

  await acquireEventSyncLock(sourceDoc.ref);
  try {
    syncRunId = await createSyncRun(db, FieldValue, {
      sourceKind: SOURCE_KIND_EVENT,
      sourceId,
      sourceName,
      syncType: SYNC_TYPE_EVENT,
      trigger,
    });
    await sourceDoc.ref.update({
      currentSyncRunId: syncRunId,
      lastSyncAttemptAt: FieldValue.serverTimestamp(),
      lastError: FieldValue.delete(),
    });

    logger.info("externalEventSync.start", {
      sourceId,
      sourceType,
      runId: syncRunId,
      mapsApiKeyConfigured: Boolean(
          typeof process.env.GOOGLE_MAPS_API_KEY === "string" &&
          process.env.GOOGLE_MAPS_API_KEY.trim().length > 0,
      ),
    });
    const resolvedFeed = await resolveEventSyncFeedUrl(
        sourceData.icsUrl,
        sourceType,
    );
    const feedUrl = resolvedFeed.canonicalUrl;
    const sourceDefaultTimeZone =
      normalizeEventSyncSourceDefaultTimeZone(sourceData.defaultTimeZone);
    let parsedEvents;
    let feedBytes = 0;
    if (sourceType === EVENT_SYNC_SOURCE_TYPE_SQUARESPACE_CALENDAR) {
      const fetched = await fetchSquarespaceCalendarEvents(feedUrl, {
        downloadText: downloadTextFromUrl,
      });
      feedBytes = fetched.items.length;
      parsedEvents = parseExternalEventsFromSquarespace(fetched.items, {
        sourceId,
        sourceName,
        websiteTimeZone: fetched.websiteTimeZone,
        siteOrigin: fetched.siteOrigin,
        sourceDefaultTimeZone,
      });
    } else if (sourceType === EVENT_SYNC_SOURCE_TYPE_WIX_EVENTS_CALENDAR) {
      const fetched = await fetchWixEventsCalendarEvents(feedUrl, {
        downloadText: downloadTextFromUrl,
      });
      feedBytes = fetched.items.length;
      parsedEvents = parseExternalEventsFromWixEvents(fetched.items, {
        sourceId,
        sourceName,
        siteOrigin: fetched.siteOrigin,
        eventDetailsPath: fetched.eventDetailsPath,
        sourceDefaultTimeZone,
      });
    } else if (sourceType === EVENT_SYNC_SOURCE_TYPE_JUMP_EVENTS_NL) {
      const fetched = await fetchJumpEventsCalendarEvents(feedUrl, {
        downloadText: downloadTextFromUrl,
      });
      feedBytes = fetched.items.length;
      parsedEvents = parseExternalEventsFromJumpEvents(fetched.items, {
        sourceId,
        sourceName,
        siteOrigin: fetched.siteOrigin,
        feedDefaultTimeZone: fetched.defaultTimeZone,
        sourceDefaultTimeZone,
      });
    } else if (sourceType === EVENT_SYNC_SOURCE_TYPE_MOMENCE_HOST_SCHEDULE) {
      const fetched = await fetchMomenceHostSchedule(feedUrl, {
        downloadText: downloadTextFromUrl,
      });
      feedBytes = fetched.items.length;
      parsedEvents = parseExternalEventsFromMomence(fetched.items, {
        sourceId,
        sourceName,
        hostTimeZone: fetched.hostTimeZone,
        sourceDefaultTimeZone,
      });
    } else if (sourceType === EVENT_SYNC_SOURCE_TYPE_EVENTBRITE_COLLECTION) {
      const html = await downloadTextFromUrl(feedUrl);
      feedBytes = html.length;
      const parsed = parseEventbriteCollectionHtml(html, {
        sourceId,
        sourceName,
      });
      parsedEvents = await resolveEventbriteLocations(parsed, {
        geocodeAddress: (address) => geocodeExternalEventAddress(address, {
          googleMapsApiKey: process.env.GOOGLE_MAPS_API_KEY,
          geocodeCache: new Map(),
        }),
        lookupTimeZone: (latitude, longitude) => {
          const apiKey = process.env.GOOGLE_MAPS_API_KEY;
          if (typeof apiKey !== "string" || apiKey.trim().length === 0) {
            return Promise.resolve(null);
          }
          return lookupTimeZoneFromCoordinates(
              latitude,
              longitude,
              apiKey.trim(),
          );
        },
        warn: (code, details) => {
          logger.warn(code, Object.assign({sourceId}, details || {}));
        },
      });
    } else if (sourceType === EVENT_SYNC_SOURCE_TYPE_STREEM_PARKOUR) {
      const html = await downloadTextFromUrl(feedUrl);
      feedBytes = html.length;
      parsedEvents = parseStreemParkourHtml(html, {
        sourceId,
        sourceName,
        sourceDefaultTimeZone,
      });
    } else if (sourceType === EVENT_SYNC_SOURCE_TYPE_PARKOUR_SCORE) {
      const fetched = await fetchParkourScoreEvents(feedUrl, {
        downloadText: downloadTextFromUrl,
      });
      feedBytes = fetched.items.length;
      parsedEvents = parseExternalEventsFromParkourScore(fetched.items, {
        sourceId,
        sourceName,
        sourceDefaultTimeZone,
      });
      const spotLinks = await linkParkourScoreSpots(parsedEvents, {
        getSpot: async (spotId) => {
          const snap = await db.collection("spots").doc(spotId).get();
          return snap.exists ? (snap.data() || {}) : null;
        },
      });
      if (spotLinks.skipped.length > 0) {
        logger.warn("externalEventSync.parkourScoreSpotsSkipped", {
          sourceId,
          skipped: spotLinks.skipped,
        });
      }
    } else if (sourceType === EVENT_SYNC_SOURCE_TYPE_SUPA_TAKEOVER) {
      const fetched = await fetchSupaTakeoverTakeovers(feedUrl, {
        downloadText: downloadTextFromUrl,
        apiKey: process.env.SUPA_TAKEOVER_API_KEY,
      });
      feedBytes = fetched.items.length;
      parsedEvents = parseExternalEventsFromSupaTakeover(fetched.items, {
        sourceId,
        sourceName,
      });
      await resolveSupaTakeoverTimeZones(parsedEvents, {
        sourceDefaultTimeZone,
        lookupTimeZone: (latitude, longitude) => {
          const apiKey = process.env.GOOGLE_MAPS_API_KEY;
          if (typeof apiKey !== "string" || apiKey.trim().length === 0) {
            return Promise.resolve(null);
          }
          return lookupTimeZoneFromCoordinates(
              latitude,
              longitude,
              apiKey.trim(),
          );
        },
        warn: (code, details) => {
          logger.warn(code, Object.assign({sourceId}, details || {}));
        },
      });
      // Same spot linking as ParkourScore: SUPA Takeover sends spot ids too.
      const spotLinks = await linkParkourScoreSpots(parsedEvents, {
        getSpot: async (spotId) => {
          const snap = await db.collection("spots").doc(spotId).get();
          return snap.exists ? (snap.data() || {}) : null;
        },
      });
      if (spotLinks.skipped.length > 0) {
        logger.warn("externalEventSync.supaTakeoverSpotsSkipped", {
          sourceId,
          skipped: spotLinks.skipped,
        });
      }
    } else {
      const isBoomTech =
        sourceType === EVENT_SYNC_SOURCE_TYPE_BOOMTECH_PUBLISHED_CALENDAR;
      const feedText = await downloadTextFromUrl(
          feedUrl,
          isBoomTech ?
            {} :
            {validateBody: looksLikeIcs, allowEmptyBody: true},
      );
      feedBytes = feedText.length;
      if (!isBoomTech && feedBytes === 0) {
        // Usually a calendar without upcoming events, but a firewall could
        // answer like this too.
        logger.warn("externalEventSync.emptyFeed", {sourceId, sourceName});
      }
      if (isBoomTech) {
        let payload;
        try {
          payload = JSON.parse(feedText);
        } catch (error) {
          throw new Error(
              `Failed parsing published_calendar JSON: ${error.message}`,
          );
        }
        parsedEvents = parseExternalEventsFromBoomTechPublishedCalendar(
            payload,
            {
              sourceId,
              sourceName,
              sourceDefaultTimeZone,
            },
        );
      } else {
        parsedEvents = parseExternalEventsFromIcs(feedText, {
          sourceId,
          sourceName,
          sourceDefaultTimeZone,
        });
      }
    }
    const directLocationsDropped =
      dropDirectLocationForLinkedSpots(parsedEvents);
    logger.info("externalEventSync.parsed", {
      sourceId,
      sourceType,
      totalParsed: parsedEvents.length,
      feedBytes,
      directLocationsDropped,
    });

    const uniqueEventsByKey = new Map();
    for (const parsedEvent of parsedEvents) {
      uniqueEventsByKey.set(parsedEvent.externalEventKey, parsedEvent);
    }
    const uniqueEvents = Array.from(uniqueEventsByKey.values());
    const externalEventGeocodeOptions = {
      googleMapsApiKey: process.env.GOOGLE_MAPS_API_KEY,
      geocodeCache: new Map(),
    };

    const existingEventsSnapshot = await db
        .collection("events")
        .where("eventSourceId", "==", sourceId)
        .get();
    const partitionEntries = [];
    for (const existingDoc of existingEventsSnapshot.docs) {
      const existingData = existingDoc.data() || {};
      let existingKey = null;
      if (
        typeof existingData.externalEventKey === "string" &&
        existingData.externalEventKey.trim().length > 0
      ) {
        existingKey = existingData.externalEventKey.trim();
      } else if (
        typeof existingData.externalEventUid === "string" &&
        existingData.externalEventUid.trim().length > 0
      ) {
        try {
          existingKey = buildExternalEventKey(
              existingData.externalEventUid,
              existingData.externalEventRecurrenceId || null,
          );
        } catch (_) {
          existingKey = null;
        }
      }
      partitionEntries.push({
        id: existingDoc.id,
        data: existingData,
        key: existingKey,
      });
    }
    const {byKey: canonicalByKey, duplicatesToDelete} =
      partitionExternalEventsByKey(partitionEntries);
    const existingByKey = new Map();
    for (const [key, canonical] of canonicalByKey.entries()) {
      existingByKey.set(key, {
        ref: db.collection("events").doc(canonical.id),
        data: canonical.data,
      });
    }

    const locationTimeZoneStats = await resolveTimedEventTimeZonesFromLocation(
        uniqueEvents,
        {
          getExistingData: (event) => {
            const existing = existingByKey.get(event.externalEventKey);
            return existing ? existing.data : null;
          },
          // Shares the geocode cache with the create/update builders below,
          // so an address is geocoded at most once per run.
          geocodeAddress: (address) => geocodeExternalEventAddress(
              address,
              externalEventGeocodeOptions,
          ),
          lookupTimeZone: (latitude, longitude) => {
            const apiKey = process.env.GOOGLE_MAPS_API_KEY;
            if (typeof apiKey !== "string" || apiKey.trim().length === 0) {
              return Promise.resolve(null);
            }
            return lookupTimeZoneFromCoordinates(
                latitude,
                longitude,
                apiKey.trim(),
            );
          },
          sourceDefaultTimeZone,
          warn: (code, details) => {
            logger.warn(code, Object.assign({sourceId}, details || {}));
          },
        },
    );

    let batch = db.batch();
    let operationCount = 0;
    const stats = {
      totalParsed: parsedEvents.length,
      totalUnique: uniqueEvents.length,
      duplicatesInFeed: parsedEvents.length - uniqueEvents.length,
      duplicatesRemoved: 0,
      created: 0,
      changed: 0,
      unchanged: 0,
      coordinatesBackfilled: 0,
      imagesBackfilled: 0,
      placeBackfilled: 0,
      timeZonesFromLocation: locationTimeZoneStats.fromLocation,
      timeZonesFromSourceDefault: locationTimeZoneStats.fromSourceDefault,
    };

    const commitBatch = async () => {
      if (operationCount === 0) return;
      await batch.commit();
      batch = db.batch();
      operationCount = 0;
    };

    for (const duplicate of duplicatesToDelete) {
      batch.delete(db.collection("events").doc(duplicate.id));
      stats.duplicatesRemoved += 1;
      operationCount += 1;
      if (operationCount >= 400) {
        await commitBatch();
      }
    }
    if (duplicatesToDelete.length > 0) {
      logger.warn("externalEventSync.duplicatesRemoved", {
        sourceId,
        count: duplicatesToDelete.length,
      });
      await commitBatch();
    }

    for (const parsedEvent of uniqueEvents) {
      const existing = existingByKey.get(parsedEvent.externalEventKey);
      if (!existing) {
        const newEventRef = db.collection("events").doc();
        const createData = await buildExternalEventCreateData(
            parsedEvent,
            externalEventGeocodeOptions,
        );
        batch.set(newEventRef, createData);
        stats.created += 1;
        operationCount += 1;
      } else if (hasExternalEventContentChanges(existing.data, parsedEvent)) {
        const updateData = await buildExternalEventChangedUpdate(
            parsedEvent,
            existing.data,
            externalEventGeocodeOptions,
        );
        batch.update(existing.ref, updateData);
        stats.changed += 1;
        operationCount += 1;
      } else {
        const backfillUpdate = {};
        if (
          hasStoredEventCoordinates(parsedEvent) &&
          !hasStoredEventCoordinates(existing.data)
        ) {
          backfillUpdate.latitude = Number(parsedEvent.latitude);
          backfillUpdate.longitude = Number(parsedEvent.longitude);
          stats.coordinatesBackfilled += 1;
        } else if (
          shouldGeocodeExternalEventAddress(existing.data, parsedEvent)
        ) {
          const geocodedLocation = await geocodeExternalEventAddress(
              parsedEvent.address,
              externalEventGeocodeOptions,
          );
          if (geocodedLocation) {
            backfillUpdate.latitude = geocodedLocation.latitude;
            backfillUpdate.longitude = geocodedLocation.longitude;
            if (geocodedLocation.city) {
              backfillUpdate.city = geocodedLocation.city;
            }
            if (geocodedLocation.countryCode) {
              backfillUpdate.countryCode = geocodedLocation.countryCode;
            }
            stats.coordinatesBackfilled += 1;
          }
        }

        const coordsForPlace = hasStoredEventCoordinates(backfillUpdate) ?
          backfillUpdate :
          (hasStoredEventCoordinates(parsedEvent) ?
            parsedEvent :
            existing.data);
        if (
          hasStoredEventCoordinates(coordsForPlace) &&
          !hasExternalEventPlaceFields(existing.data) &&
          !hasExternalEventPlaceFields(backfillUpdate)
        ) {
          const wrotePlace = await applyExternalEventPlaceFromCoordinates(
              backfillUpdate,
              coordsForPlace.latitude,
              coordsForPlace.longitude,
              externalEventGeocodeOptions,
          );
          if (wrotePlace) {
            stats.placeBackfilled += 1;
          }
        }

        const existingImageUrls = Array.isArray(existing.data.imageUrls) ?
          existing.data.imageUrls :
          [];
        const needsImageBackfill =
          typeof parsedEvent.externalImageUrl === "string" &&
          parsedEvent.externalImageUrl.trim().length > 0 &&
          existingImageUrls.length === 0;
        if (needsImageBackfill) {
          const resolvedImages = await resolveExternalEventImages(
              parsedEvent,
              existing.data,
          );
          if (Array.isArray(resolvedImages.imageUrls) &&
              resolvedImages.imageUrls.length > 0) {
            backfillUpdate.imageUrls = resolvedImages.imageUrls;
            backfillUpdate.externalImageUrl = resolvedImages.externalImageUrl;
            stats.imagesBackfilled += 1;
          }
        }

        if (Object.keys(backfillUpdate).length > 0) {
          backfillUpdate.updatedAt = FieldValue.serverTimestamp();
          backfillUpdate.externalSyncLastSeenAt = FieldValue.serverTimestamp();
          batch.update(existing.ref, backfillUpdate);
        } else {
          batch.update(existing.ref, {
            externalSyncLastSeenAt: FieldValue.serverTimestamp(),
          });
        }
        stats.unchanged += 1;
        operationCount += 1;
      }

      if (operationCount >= 400) {
        await commitBatch();
      }
    }

    await commitBatch();
    if (syncRunId) {
      await finalizeSyncRunSucceeded(db, FieldValue, {
        runId: syncRunId,
        sourceRef: sourceDoc.ref,
        stats,
        sourceExtraUpdate: {syncFailureCount: FieldValue.delete()},
      });
    } else {
      await sourceDoc.ref.update({
        syncFailureCount: FieldValue.delete(),
        lastSyncAt: FieldValue.serverTimestamp(),
        lastSyncStats: stats,
      });
    }

    try {
      await db.collection("auditLog").add({
        action: "eventSourceSync",
        eventId: `eventSyncSource:${sourceId}`,
        userId: null,
        userName: "Event Sync Service",
        timestamp: FieldValue.serverTimestamp(),
        metadata: {
          sourceId,
          sourceName,
          runId: syncRunId,
          status: "succeeded",
          stats,
        },
      });
    } catch (auditError) {
      console.error(
          `Failed to write event sync audit log for source ${sourceId}:`,
          auditError,
      );
    }

    return {
      sourceId,
      sourceName,
      stats,
      runId: syncRunId,
    };
  } catch (error) {
    const errorMessage = error && error.message ? error.message : String(error);
    logger.error("externalEventSync.failed", {
      sourceId,
      runId: syncRunId,
      error: errorMessage,
    });
    await failSyncRun(db, FieldValue, {
      runId: syncRunId,
      sourceRef: sourceDoc.ref,
      errorMessage,
      clearInProgress: true,
      sourceExtraUpdate: {
        syncFailureCount: FieldValue.increment(1),
        lastSyncAttemptAt: FieldValue.serverTimestamp(),
      },
    });
    await writeAuditLog(db, FieldValue, {
      action: "eventSourceSync",
      eventId: `eventSyncSource:${sourceId}`,
      userId: null,
      userName: "Event Sync Service",
      metadata: {
        sourceId,
        sourceName: sourceName || null,
        runId: syncRunId,
        status: "failed",
        errorMessage,
      },
    });
    throw error;
  } finally {
    await releaseEventSyncLock(sourceDoc.ref);
  }
}


// Function to create an event sync source (admin only).
exports.createEventSyncSource = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {
          name,
          icsUrl,
          description,
          publicUrl,
          isActive = true,
          syncSchedule,
          autoSyncEnabled = false,
          defaultTimeZone,
          sourceType,
        } = request.data || {};

        if (typeof name !== "string" || name.trim().length === 0) {
          throw new Error("name is required");
        }

        const normalizedSourceType = normalizeEventSyncSourceType(sourceType);
        const resolvedFeed = await resolveEventSyncFeedUrl(
            icsUrl,
            normalizedSourceType,
        );
        const normalizedFeedUrl = resolvedFeed.canonicalUrl;
        const sourceData = {
          name: name.trim(),
          sourceType: normalizedSourceType,
          icsUrl: normalizedFeedUrl,
          isActive: Boolean(isActive),
          autoSyncEnabled: Boolean(autoSyncEnabled),
          createdAt: FieldValue.serverTimestamp(),
          updatedAt: FieldValue.serverTimestamp(),
        };

        if (typeof description === "string" && description.trim().length > 0) {
          sourceData.description = description.trim();
        }
        if (typeof publicUrl === "string" && publicUrl.trim().length > 0) {
          sourceData.publicUrl = publicUrl.trim();
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_SQUARESPACE_CALENDAR
        ) {
          sourceData.publicUrl = squarespaceEventsPublicUrl(normalizedFeedUrl);
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_WIX_EVENTS_CALENDAR
        ) {
          sourceData.publicUrl = wixEventsPublicUrl(normalizedFeedUrl);
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_JUMP_EVENTS_NL
        ) {
          sourceData.publicUrl = jumpEventsPublicUrl(normalizedFeedUrl);
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_MOMENCE_HOST_SCHEDULE
        ) {
          sourceData.publicUrl = resolvedFeed.publicUrl;
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_EVENTBRITE_COLLECTION
        ) {
          sourceData.publicUrl = normalizedFeedUrl;
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_STREEM_PARKOUR
        ) {
          sourceData.publicUrl = streemParkourPublicUrl(normalizedFeedUrl);
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_PARKOUR_SCORE
        ) {
          sourceData.publicUrl = parkourScorePublicUrl(normalizedFeedUrl);
        } else if (
          normalizedSourceType === EVENT_SYNC_SOURCE_TYPE_SUPA_TAKEOVER
        ) {
          sourceData.publicUrl = supaTakeoverPublicUrl(normalizedFeedUrl);
        }
        if (typeof syncSchedule === "string" && syncSchedule.trim().length > 0) {
          sourceData.syncSchedule = syncSchedule.trim();
        }
        if (
          defaultTimeZone !== undefined &&
          defaultTimeZone !== null &&
          typeof defaultTimeZone === "string" &&
          defaultTimeZone.trim().length > 0
        ) {
          const normalizedDefaultTimeZone =
            normalizeEventSyncSourceDefaultTimeZone(defaultTimeZone);
          if (!normalizedDefaultTimeZone) {
            throw new Error("defaultTimeZone must be a valid IANA timezone");
          }
          sourceData.defaultTimeZone = normalizedDefaultTimeZone;
        }

        const docRef = await db.collection("eventSyncSources").add(sourceData);
        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "eventSyncSourceCreate",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {
            sourceId: docRef.id,
            name: name.trim(),
          },
        });
        return {
          success: true,
          sourceId: docRef.id,
          message: "Event sync source created successfully",
        };
      } catch (error) {
        console.error("Error creating event sync source:", error);
        throw new Error(`Failed to create event sync source: ${error.message}`);
      }
    },
);

// Function to update an event sync source (admin only).
exports.updateEventSyncSource = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {
          sourceId,
          name,
          icsUrl,
          description,
          publicUrl,
          isActive,
          syncSchedule,
          autoSyncEnabled,
          defaultTimeZone,
          sourceType,
        } = request.data || {};

        if (typeof sourceId !== "string" || sourceId.trim().length === 0) {
          throw new Error("sourceId is required");
        }

        const updateData = {
          updatedAt: FieldValue.serverTimestamp(),
        };

        if (name !== undefined) {
          if (typeof name !== "string" || name.trim().length === 0) {
            throw new Error("name must be a non-empty string");
          }
          updateData.name = name.trim();
        }
        if (icsUrl !== undefined || sourceType !== undefined) {
          const existingDoc = await db
              .collection("eventSyncSources")
              .doc(sourceId.trim())
              .get();
          if (!existingDoc.exists) {
            throw new Error("Event sync source not found");
          }
          const existingData = existingDoc.data() || {};
          const effectiveSourceType = normalizeEventSyncSourceType(
            sourceType !== undefined ? sourceType : existingData.sourceType,
          );
          if (sourceType !== undefined) {
            updateData.sourceType = effectiveSourceType;
          }
          const effectiveFeedUrl = icsUrl !== undefined ?
            icsUrl :
            existingData.icsUrl;
          const resolvedFeed = await resolveEventSyncFeedUrl(
              effectiveFeedUrl,
              effectiveSourceType,
          );
          updateData.icsUrl = resolvedFeed.canonicalUrl;
          // A corrected feed shouldn't wait out the old one's retry delay.
          updateData.syncFailureCount = FieldValue.delete();
        }
        if (description !== undefined) {
          if (typeof description === "string" && description.trim().length > 0) {
            updateData.description = description.trim();
          } else {
            updateData.description = FieldValue.delete();
          }
        }
        if (publicUrl !== undefined) {
          if (typeof publicUrl === "string" && publicUrl.trim().length > 0) {
            updateData.publicUrl = publicUrl.trim();
          } else {
            updateData.publicUrl = FieldValue.delete();
          }
        }
        if (isActive !== undefined) {
          updateData.isActive = Boolean(isActive);
        }
        if (syncSchedule !== undefined) {
          if (typeof syncSchedule === "string" && syncSchedule.trim().length > 0) {
            updateData.syncSchedule = syncSchedule.trim();
          } else {
            updateData.syncSchedule = FieldValue.delete();
          }
        }
        if (autoSyncEnabled !== undefined) {
          updateData.autoSyncEnabled = Boolean(autoSyncEnabled);
        }
        if (defaultTimeZone !== undefined) {
          if (
            defaultTimeZone === null ||
            (typeof defaultTimeZone === "string" &&
              defaultTimeZone.trim().length === 0)
          ) {
            updateData.defaultTimeZone = FieldValue.delete();
          } else if (typeof defaultTimeZone === "string") {
            const normalizedDefaultTimeZone =
              normalizeEventSyncSourceDefaultTimeZone(defaultTimeZone);
            if (!normalizedDefaultTimeZone) {
              throw new Error("defaultTimeZone must be a valid IANA timezone");
            }
            updateData.defaultTimeZone = normalizedDefaultTimeZone;
          } else {
            throw new Error("defaultTimeZone must be a string");
          }
        }

        await db.collection("eventSyncSources").doc(sourceId.trim())
            .update(updateData);

        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "eventSyncSourceUpdate",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {
            sourceId: sourceId.trim(),
            name: name !== undefined ? name.trim() : null,
          },
        });

        return {
          success: true,
          sourceId: sourceId.trim(),
          message: "Event sync source updated successfully",
        };
      } catch (error) {
        console.error("Error updating event sync source:", error);
        throw new Error(`Failed to update event sync source: ${error.message}`);
      }
    },
);

// Function to delete an event sync source (admin only).
exports.deleteEventSyncSource = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data || {};
        if (typeof sourceId !== "string" || sourceId.trim().length === 0) {
          throw new Error("sourceId is required");
        }

        const trimmedSourceId = sourceId.trim();
        const existing = await db.collection("eventSyncSources")
            .doc(trimmedSourceId).get();
        const sourceName = existing.exists && existing.data() ?
          (existing.data().name || null) :
          null;
        if (existing.exists && existing.data()) {
          await deleteSourceLogoAtPath(
              bucket,
              existing.data().logoStoragePath,
          );
        }
        await db.collection("eventSyncSources").doc(trimmedSourceId).delete();
        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "eventSyncSourceDelete",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {
            sourceId: trimmedSourceId,
            name: sourceName,
          },
        });
        return {
          success: true,
          sourceId: trimmedSourceId,
          message: "Event sync source deleted successfully",
        };
      } catch (error) {
        console.error("Error deleting event sync source:", error);
        throw new Error(`Failed to delete event sync source: ${error.message}`);
      }
    },
);

// Upload or replace logo for an event sync source (admin only).
exports.uploadEventSyncSourceLogo = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 60},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId, imageData, contentType} = request.data || {};
        if (!sourceId) {
          throw new Error("sourceId is required");
        }
        const result = await persistSourceLogoUpload({
          collectionName: "eventSyncSources",
          kind: "event",
          sourceId,
          imageData,
          contentType,
        });
        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "eventSyncSourceLogoUpload",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {sourceId: String(sourceId).trim()},
        });
        return {success: true, ...result};
      } catch (error) {
        console.error("Error uploading event sync source logo:", error);
        throw new Error(
            `Failed to upload event sync source logo: ${error.message}`,
        );
      }
    },
);

// Remove logo for an event sync source (admin only).
exports.removeEventSyncSourceLogo = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data || {};
        if (!sourceId) {
          throw new Error("sourceId is required");
        }
        await removeSourceLogoFromDoc("eventSyncSources", sourceId);
        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "eventSyncSourceLogoRemove",
          userId: actor.userId,
          userName: actor.userName,
          metadata: {sourceId: String(sourceId).trim()},
        });
        return {success: true, sourceId: String(sourceId).trim()};
      } catch (error) {
        console.error("Error removing event sync source logo:", error);
        throw new Error(
            `Failed to remove event sync source logo: ${error.message}`,
        );
      }
    },
);

// Public callable: event sync source details for detail-page attribution.
exports.getEventSyncSource = onCall({region: "europe-west1"}, async (request) => {
  try {
    const {sourceId} = request.data;
    if (!sourceId || typeof sourceId !== "string") {
      throw new Error("sourceId is required");
    }

    const doc = await db.collection("eventSyncSources").doc(sourceId.trim()).get();
    if (!doc.exists) {
      return {success: false, error: "Source not found", source: null};
    }

    const data = doc.data() || {};
    const source = {
      id: doc.id,
      name: data.name,
      sourceType: normalizeEventSyncSourceType(data.sourceType),
      description: data.description,
      publicUrl: data.publicUrl,
      logoUrl: typeof data.logoUrl === "string" && data.logoUrl.trim() ?
        data.logoUrl.trim() :
        null,
      isActive: data.isActive,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      lastSyncAt: data.lastSyncAt,
      lastSyncStats: data.lastSyncStats,
    };

    return {
      success: true,
      source,
    };
  } catch (error) {
    console.error("Error getting event sync source:", error);
    throw new Error(`Failed to get event sync source: ${error.message}`);
  }
});

// Function to get event sync sources (admin only).
exports.getEventSyncSources = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {includeInactive = true} = request.data || {};
        let query = db.collection("eventSyncSources");

        if (!includeInactive) {
          query = query.where("isActive", "==", true);
        }

        const snapshot = await query.orderBy("createdAt", "desc").get();
        const sources = snapshot.docs.map((doc) => ({
          id: doc.id,
          ...doc.data(),
        }));

        return {
          success: true,
          sources,
          count: sources.length,
        };
      } catch (error) {
        console.error("Error getting event sync sources:", error);
        throw new Error(`Failed to get event sync sources: ${error.message}`);
      }
    },
);

// Function to sync one configured event source (admin only).
exports.syncEventSource = onCall(
    {
      region: "europe-west1",
      timeoutSeconds: 3600,
      memory: "2GiB",
      secrets: ["GOOGLE_MAPS_API_KEY", "SUPA_TAKEOVER_API_KEY"],
    },
    async (request) => {
      let sourceData = null;
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data || {};
        if (typeof sourceId !== "string" || sourceId.trim().length === 0) {
          throw new Error("sourceId is required");
        }

        const sourceDoc = await db.collection("eventSyncSources")
            .doc(sourceId.trim()).get();
        if (!sourceDoc.exists) {
          throw new Error(`Event sync source with ID ${sourceId} not found`);
        }
        sourceData = sourceDoc.data() || {};
        if (sourceData.isActive === false) {
          throw new Error("Cannot sync an inactive event source");
        }

        const result = await syncExternalEventSource(sourceDoc, {
          trigger: TRIGGER_MANUAL,
        });
        return {
          success: true,
          sourceId: result.sourceId,
          sourceName: result.sourceName,
          stats: result.stats,
          message: "Event source sync completed successfully",
        };
      } catch (error) {
        console.error("Error syncing event source:", error);
        const {code, message} = describeEventSyncError(error, sourceData);
        throw new HttpsError(code, message);
      }
    },
);

// Function to sync all active event sources (admin only).
exports.syncAllEventSources = onCall(
    {
      region: "europe-west1",
      timeoutSeconds: 3600,
      memory: "2GiB",
      secrets: ["GOOGLE_MAPS_API_KEY", "SUPA_TAKEOVER_API_KEY"],
    },
    async (request) => {
      try {
        await ensureAdmin(request);
        const snapshot = await db.collection("eventSyncSources")
            .where("isActive", "==", true).get();

        if (snapshot.empty) {
          return {
            success: true,
            results: [],
            totalStats: {
              totalParsed: 0,
              totalUnique: 0,
              duplicatesInFeed: 0,
              created: 0,
              changed: 0,
              unchanged: 0,
            },
            message: "No active event sources found",
          };
        }

        const results = [];
        const totalStats = {
          totalParsed: 0,
          totalUnique: 0,
          duplicatesInFeed: 0,
          created: 0,
          changed: 0,
          unchanged: 0,
        };

        for (const sourceDoc of snapshot.docs) {
          try {
            const result = await syncExternalEventSource(sourceDoc, {
              trigger: TRIGGER_MANUAL,
            });
            totalStats.totalParsed += result.stats.totalParsed;
            totalStats.totalUnique += result.stats.totalUnique;
            totalStats.duplicatesInFeed += result.stats.duplicatesInFeed;
            totalStats.created += result.stats.created;
            totalStats.changed += result.stats.changed;
            totalStats.unchanged += result.stats.unchanged;
            results.push({
              sourceId: result.sourceId,
              sourceName: result.sourceName,
              success: true,
              stats: result.stats,
            });
          } catch (sourceError) {
            console.error(
                `Failed syncing event source ${sourceDoc.id}:`,
                sourceError,
            );
            results.push({
              sourceId: sourceDoc.id,
              sourceName: sourceDoc.data()?.name || sourceDoc.id,
              success: false,
              error: sourceError.message,
            });
          }
        }

        return {
          success: true,
          results,
          totalStats,
          message: `Processed ${results.length} event source(s)`,
        };
      } catch (error) {
        console.error("Error syncing all event sources:", error);
        throw new Error(`Failed to sync all event sources: ${error.message}`);
      }
    },
);

/**
 * Scheduled function to check and run automated syncs for event sources.
 * Runs every hour to check which sources need syncing based on cron schedule.
 * Syncs all due sources, but starts no new one late in the run to avoid
 * timeout issues (see lib/event-sync-schedule.js).
 */
exports.checkAndRunEventAutoSyncs = onSchedule(
    {
      schedule: "every 1 hours",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "2GiB",
      timeoutSeconds: 1800,
      secrets: ["GOOGLE_MAPS_API_KEY", "SUPA_TAKEOVER_API_KEY"],
    },
    async () => {
      console.log("Event auto-sync check started");
      const apiKey = process.env.GOOGLE_MAPS_API_KEY;
      if (!apiKey) {
        throw new Error("Google Maps API key not configured");
      }

      try {
        const sourcesSnapshot = await db
            .collection("eventSyncSources")
            .where("isActive", "==", true)
            .get();

        const dueDocs = selectDueEventSources(sourcesSnapshot.docs, new Date());
        if (dueDocs.length === 0) {
          console.log("Event auto-sync check completed. No sources needed syncing at this time.");
          return {
            success: true,
            message: "No event sources needed syncing",
            processed: 0,
          };
        }

        const {synced, failures, remaining} = await syncDueSources(
            dueDocs,
            (sourceDoc) => {
              console.log(
                  "Running scheduled event sync for source: " +
                  `${sourceDoc.data().name} (${sourceDoc.id})`,
              );
              return syncExternalEventSource(sourceDoc, {
                trigger: TRIGGER_SCHEDULED,
              });
            },
        );
        console.log(
            `Event auto-sync check completed. Due: ${dueDocs.length}, ` +
            `synced: ${synced.length}, failed: ${failures.length}, ` +
            `left for the next run: ${remaining}`,
        );
        return {
          success: failures.length === 0,
          processed: synced.length + failures.length,
          synced,
          failures,
          remaining,
        };
      } catch (error) {
        console.error("Error in event auto-sync check:", error);
        throw error;
      }
    },
);

// Materialize eventMapPins when an event is created, updated, or deleted.
exports.onEventWritten = onDocumentWritten(
    {document: "events/{eventId}", region: "europe-west1"},
    async (event) => {
      const eventId = event.params.eventId;
      try {
        if (!event.data || !event.data.after.exists) {
          const beforeData = event.data.before && event.data.before.exists ?
            (event.data.before.data() || {}) :
            null;
          try {
            await handleEventDuplicateOfChanged(db, eventId, beforeData, null);
          } catch (interestErr) {
            console.error("onEventWritten interest stats delete error", {
              eventId,
              err: interestErr,
            });
          }
          const removedCount = await removeEventSearchTerms(eventId);
          await deleteEventMapPins(db, eventId);
          try {
            await syncEventEndedActivity(db, eventId, null);
          } catch (activityErr) {
            console.error("onEventWritten ended activity delete error", {
              eventId,
              err: activityErr,
            });
          }
          console.log("Removed event search terms:", {eventId, count: removedCount});
          return;
        }
        const eventData = event.data.after.data() || {};
        const beforeData = event.data.before.exists ?
          (event.data.before.data() || {}) :
          null;
        // Hiding or unhiding an event changes its creator's contribution totals.
        if (beforeData && (beforeData.hidden === true) !== (eventData.hidden === true)) {
          await handleUserStatsSourceWrite(db, FieldValue, "events", beforeData, eventData);
        }
        if (onlyResolvedLocationChanged(beforeData, eventData)) return;
        if (onlyAnnouncedAtChanged(beforeData, eventData)) return;
        try {
          await handleEventDuplicateOfChanged(db, eventId, beforeData, eventData);
        } catch (interestErr) {
          console.error("onEventWritten interest stats error", {
            eventId,
            err: interestErr,
          });
        }
        const reviewUpdate = buildDuplicateReviewUpdate(
            beforeData,
            eventData,
            FieldValue.delete(),
        );
        if (reviewUpdate) {
          await db.collection("events").doc(eventId).update(reviewUpdate);
        }
        const termsWritten = await replaceEventSearchTerms(eventId, eventData);
        await materializeEventLocationAndPins(db, eventId, eventData);
        try {
          await syncEventEndedActivity(db, eventId, eventData);
        } catch (activityErr) {
          console.error("onEventWritten ended activity error", {
            eventId,
            err: activityErr,
          });
        }
        try {
          await fanOutNearbyNewEventNotifications({
            db,
            FieldValue,
            eventId,
            beforeData,
            eventData,
          });
        } catch (notifyErr) {
          console.error("onEventWritten nearby notifications error", {
            eventId,
            err: notifyErr,
          });
        }
        console.log("Indexed event search terms:", {
          eventId,
          title: typeof eventData.title === "string" ? eventData.title.slice(0, 40) : "",
          termsWritten,
        });
      } catch (err) {
        console.error("onEventWritten error", {eventId, err});
        throw err;
      }
    },
);

// Moderator: resolve a cluster of duplicate events into one native event.
exports.resolveEventDuplicateCluster = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureModerator(request);
      } catch (error) {
        throw new HttpsError("permission-denied", error.message);
      }
      const fail = (code, message) => new HttpsError(code, message);
      let outcome;
      try {
        outcome = await resolveEventDuplicateCluster({
          db,
          FieldValue,
          Timestamp,
          fail,
          actorUid: request.auth.uid,
          data: request.data,
        });
      } catch (error) {
        if (error instanceof HttpsError) throw error;
        console.error("resolveEventDuplicateCluster error", error);
        throw new HttpsError("internal", "Could not resolve these events");
      }

      const actor = await resolveAuditActor(db, request);
      await writeAuditLog(db, FieldValue, {
        action: "eventDuplicateClusterResolved",
        userId: actor.userId,
        userName: actor.userName,
        eventId: outcome.eventId,
        metadata: {
          created: outcome.created,
          seedEventId: request.data && request.data.seedEventId,
          duplicateEventIds: outcome.duplicateEventIds,
          repointedEventIds: outcome.repointedEventIds,
        },
      });

      let announced = false;
      if (outcome.shouldAnnounce) {
        try {
          const result = await announceResolvedEvent({
            db,
            FieldValue,
            eventId: outcome.eventId,
          });
          announced = !result.skipped;
        } catch (notifyErr) {
          console.error("resolveEventDuplicateCluster announce error", {
            eventId: outcome.eventId,
            err: notifyErr,
          });
        }
      }

      return {
        eventId: outcome.eventId,
        created: outcome.created,
        duplicateCount: outcome.duplicateEventIds.length,
        repointedCount: outcome.repointedEventIds.length,
        announced,
      };
    },
);

// Re-materialize events when a linked spot list changes.
exports.onSpotListUpdatedForEventPins = onDocumentUpdated(
    {document: "spotLists/{listId}", region: "europe-west1"},
    async (event) => {
      const listId = event.params.listId;
      try {
        await rematerializeEventsForSpotList(db, listId);
      } catch (err) {
        console.error("onSpotListUpdatedForEventPins error", {listId, err});
        throw err;
      }
    },
);

/**
 * Clear featured status when a list is no longer public.
 * Owners cannot write featured fields (rules); Admin SDK clears them here.
 */
exports.onSpotListUpdatedClearFeatured = onDocumentUpdated(
    {document: "spotLists/{listId}", region: "europe-west1"},
    async (event) => {
      const before = event.data && event.data.before ?
        event.data.before.data() :
        null;
      const after = event.data && event.data.after ?
        event.data.after.data() :
        null;
      if (!after || after.featured !== true) {
        return;
      }
      if (after.visibility === "public") {
        return;
      }
      // Avoid loops if featured was already cleared in the same write.
      if (before && before.featured !== true) {
        return;
      }
      const listId = event.params.listId;
      try {
        await db.collection("spotLists").doc(listId).update({
          featured: false,
          featuredAt: null,
          featuredBy: null,
          updatedAt: FieldValue.serverTimestamp(),
        });
        console.log("Cleared featured on non-public spot list", {listId});
      } catch (err) {
        console.error("onSpotListUpdatedClearFeatured error", {listId, err});
        throw err;
      }
    },
);

// Spot list sharing: owner invites another user (edit or view).
/**
 * Callable: the signed-in user deletes their own account (Settings → Delete
 * account). Requires a sign-in from the last few minutes; the app signs the
 * user in again first. See lib/account-deletion.js for what is deleted and
 * what stays.
 */
exports.deleteMyAccount = onCall(
    {region: "europe-west1", timeoutSeconds: 540, memory: "512MiB"},
    async (request) => {
      const uid = assertRecentSignIn({auth: request.auth, HttpsError});
      try {
        const summary = await deleteUserAccount({
          db,
          FieldValue,
          auth: firebaseAuth,
          bucket,
          HttpsError,
        }, uid);
        logger.info("Account deleted", {uid, summary});
        return {deleted: true};
      } catch (error) {
        if (error instanceof HttpsError) throw error;
        logger.error("Account deletion failed", {uid, error: error.message});
        throw new HttpsError("internal", "Account deletion failed");
      }
    },
);

exports.inviteToSpotList = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        const authUid = request.auth && request.auth.uid;
        return await inviteToSpotList({
          db,
          FieldValue,
          HttpsError,
          deliverNotifications,
          authUid,
          listId: request.data && request.data.listId,
          inviteeRaw: request.data &&
            (request.data.invitee || request.data.inviteeRaw),
          role: request.data && request.data.role,
        });
      } catch (error) {
        if (error instanceof HttpsError) {
          throw error;
        }
        console.error("Error inviting to spot list:", error);
        throw new HttpsError(
            "internal",
            error.message || "Failed to invite to spot list",
        );
      }
    },
);

// Spot list sharing: invitee accepts or declines.
exports.respondToSpotListInvite = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        const authUid = request.auth && request.auth.uid;
        return await respondToSpotListInvite({
          db,
          FieldValue,
          HttpsError,
          deliverNotifications,
          authUid,
          inviteId: request.data && request.data.inviteId,
          accept: request.data && request.data.accept,
        });
      } catch (error) {
        if (error instanceof HttpsError) {
          throw error;
        }
        console.error("Error responding to spot list invite:", error);
        throw new HttpsError(
            "internal",
            error.message || "Failed to respond to spot list invite",
        );
      }
    },
);

// Spot list sharing: owner changes an accepted member's role.
exports.updateSpotListMemberRole = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        const authUid = request.auth && request.auth.uid;
        return await updateSpotListMemberRole({
          db,
          FieldValue,
          HttpsError,
          authUid,
          inviteId: request.data && request.data.inviteId,
          role: request.data && request.data.role,
        });
      } catch (error) {
        if (error instanceof HttpsError) {
          throw error;
        }
        console.error("Error updating spot list member role:", error);
        throw new HttpsError(
            "internal",
            error.message || "Failed to update spot list member role",
        );
      }
    },
);

// Spot list sharing: owner revokes, or member leaves / declines.
exports.removeSpotListMember = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        const authUid = request.auth && request.auth.uid;
        return await removeSpotListMember({
          db,
          FieldValue,
          HttpsError,
          authUid,
          inviteId: request.data && request.data.inviteId,
        });
      } catch (error) {
        if (error instanceof HttpsError) {
          throw error;
        }
        console.error("Error removing spot list member:", error);
        throw new HttpsError(
            "internal",
            error.message || "Failed to remove spot list member",
        );
      }
    },
);

// Admin callable: promote or remove a public spot list from featured.
exports.setSpotListFeatured = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const listId = request.data && request.data.listId;
        const featured = request.data && request.data.featured;
        if (typeof listId !== "string" || !listId.trim()) {
          throw new HttpsError("invalid-argument", "listId is required");
        }
        if (typeof featured !== "boolean") {
          throw new HttpsError("invalid-argument", "featured boolean is required");
        }

        const ref = db.collection("spotLists").doc(listId.trim());
        const snap = await ref.get();
        if (!snap.exists) {
          throw new HttpsError("not-found", "Spot list not found");
        }
        const data = snap.data() || {};
        const wasFeatured = data.featured === true;

        if (featured) {
          if (data.visibility !== "public") {
            throw new HttpsError(
                "failed-precondition",
                "Only public lists can be featured",
            );
          }
          const updates = {
            featured: true,
            featuredAt: FieldValue.serverTimestamp(),
            featuredBy: request.auth.uid,
            updatedAt: FieldValue.serverTimestamp(),
          };
          if (typeof data.aboutSlug !== "string" || !data.aboutSlug.trim()) {
            updates.aboutSlug = spotListAboutSlug(data.name, listId.trim());
          }
          await ref.update(updates);
        } else if (wasFeatured) {
          await ref.update({
            featured: false,
            featuredAt: null,
            featuredBy: null,
            updatedAt: FieldValue.serverTimestamp(),
          });
        }

        const actor = await resolveAuditActor(db, request);
        await writeAuditLog(db, FieldValue, {
          action: "spotListFeatured",
          listId: listId.trim(),
          userId: actor.userId,
          userName: actor.userName,
          changes: {
            featured: {from: wasFeatured, to: featured},
          },
          metadata: {
            name: typeof data.name === "string" ? data.name : null,
            aboutSlug: featured ?
              (typeof data.aboutSlug === "string" && data.aboutSlug.trim() ?
                data.aboutSlug.trim() :
                spotListAboutSlug(data.name, listId.trim())) :
              (typeof data.aboutSlug === "string" ? data.aboutSlug : null),
          },
        });

        return {
          success: true,
          listId: listId.trim(),
          featured,
        };
      } catch (error) {
        if (error instanceof HttpsError) {
          throw error;
        }
        console.error("Error setting spot list featured:", error);
        throw new HttpsError(
            "internal",
            error.message || "Failed to set spot list featured",
        );
      }
    },
);

// Admin callable to backfill eventMapPins for all or one event.
exports.backfillEventMapPins = onCall(
    {region: "europe-west1", timeoutSeconds: 540, memory: "512MiB"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {eventId = null} = request.data || {};
        if (eventId != null && typeof eventId !== "string") {
          throw new Error("eventId must be a string when provided");
        }

        let processed = 0;
        let pinsWritten = 0;
        let truncatedCount = 0;
        let locationsWritten = 0;

        const docs = [];
        if (eventId && eventId.trim().length > 0) {
          const doc = await db.collection("events").doc(eventId.trim()).get();
          if (!doc.exists) {
            throw new Error(`Event ${eventId} not found`);
          }
          docs.push(doc);
        } else {
          const snapshot = await db.collection("events").get();
          docs.push(...snapshot.docs);
        }

        for (const doc of docs) {
          const eventData = doc.data() || {};
          const result = await materializeEventLocationAndPins(
              db,
              doc.id,
              eventData,
          );
          try {
            await syncEventEndedActivity(db, doc.id, eventData);
          } catch (activityErr) {
            console.error("backfillEventMapPins ended activity error", {
              eventId: doc.id,
              err: activityErr,
            });
          }
          processed += 1;
          pinsWritten += result.pinsWritten;
          if (result.truncated) truncatedCount += 1;
          if (result.locationWritten) locationsWritten += 1;
        }

        return {
          success: true,
          processed,
          pinsWritten,
          truncatedCount,
          locationsWritten,
          message: `Materialized map pins for ${processed} event(s), ` +
            `updated ${locationsWritten} resolved location(s)`,
        };
      } catch (error) {
        console.error("backfillEventMapPins error:", error);
        throw new HttpsError("internal", error.message);
      }
    },
);

// Admin callable to backfill source/folder default spot attributes.
exports.backfillSourceSpotAttributes = onCall(
    {
      region: "europe-west1",
      timeoutSeconds: 540,
      memory: "1GiB",
    },
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId = null} = request.data || {};
        if (sourceId !== null && sourceId !== undefined && typeof sourceId !== "string") {
          throw new Error("sourceId must be a string when provided");
        }

        let sourceDocs = [];
        if (sourceId && sourceId.trim().length > 0) {
          const sourceDoc = await db.collection("syncSources").doc(sourceId).get();
          if (!sourceDoc.exists) {
            throw new Error(`Sync source with ID ${sourceId} not found`);
          }
          sourceDocs = [sourceDoc];
        } else {
          const sourcesSnapshot = await db.collection("syncSources").get();
          sourceDocs = sourcesSnapshot.docs;
        }

        const batchState = {
          batch: db.batch(),
          operationCount: 0,
        };

        const results = [];
        let totalSpotsScanned = 0;
        let totalSpotsUpdated = 0;
        let totalOriginalSpotsUpdated = 0;
        let sourcesWithDefaults = 0;
        let sourcesSkippedNoDefaults = 0;
        let sourcesFailed = 0;

        for (const sourceDoc of sourceDocs) {
          const sourceData = sourceDoc.data() || {};
          const sourceName = sourceData.name || sourceDoc.id;

          try {
            const sourceDefaults = normalizeSpotAttributeDefaults(
                sourceData.defaultSpotAttributes,
            );
            const folderDefaults = normalizeFolderSpotAttributeDefaults(
                sourceData.folderSpotAttributes,
            );
            const folderDefaultsLookup = buildFolderDefaultsLookup(folderDefaults);
            const hasDefaults = Boolean(sourceDefaults) ||
              Object.keys(folderDefaultsLookup).length > 0;

            if (!hasDefaults) {
              sourcesSkippedNoDefaults += 1;
              results.push({
                sourceId: sourceDoc.id,
                sourceName: sourceName,
                skipped: true,
                reason: "No default attributes configured",
                spotsScanned: 0,
                spotsUpdated: 0,
                originalSpotsUpdated: 0,
              });
              continue;
            }

            sourcesWithDefaults += 1;

            const sourceResult = {
              sourceId: sourceDoc.id,
              sourceName: sourceName,
              skipped: false,
              spotsScanned: 0,
              spotsUpdated: 0,
              originalSpotsUpdated: 0,
            };

            const sourceSpotsSnapshot = await db
                .collection("spots")
                .where("spotSource", "==", sourceDoc.id)
                .get();

            sourceResult.spotsScanned = sourceSpotsSnapshot.size;
            totalSpotsScanned += sourceSpotsSnapshot.size;

            // For duplicate spots, accumulate defaults to also apply to originals.
            const originalDefaultsBySpotId = new Map();

            for (const spotDoc of sourceSpotsSnapshot.docs) {
              const currentSpotData = spotDoc.data() || {};
              const effectiveDefaults = getEffectiveSpotAttributeDefaults(
                  sourceDefaults,
                  folderDefaultsLookup,
                  currentSpotData.folderName,
              );
              if (!effectiveDefaults) {
                continue;
              }

              const mutableSpotData = {...currentSpotData};
              const changedSpot = applySpotAttributeDefaultsToSpotData(
                  mutableSpotData,
                  effectiveDefaults,
              );
              if (changedSpot) {
                await queueBatchUpdate(
                    batchState,
                    spotDoc.ref,
                    buildSpotAttributeUpdateData(
                        mutableSpotData,
                        FieldValue.serverTimestamp(),
                    ),
                );
                sourceResult.spotsUpdated += 1;
                totalSpotsUpdated += 1;
              }

              const duplicateOfId = typeof currentSpotData.duplicateOf === "string" ?
                currentSpotData.duplicateOf.trim() :
                "";
              if (duplicateOfId) {
                const previousDefaults = originalDefaultsBySpotId.get(duplicateOfId) || null;
                const mergedDefaults = mergeSpotAttributeDefaults(
                    previousDefaults,
                    effectiveDefaults,
                );
                if (mergedDefaults) {
                  originalDefaultsBySpotId.set(duplicateOfId, mergedDefaults);
                }
              }
            }

            const originalIds = Array.from(originalDefaultsBySpotId.keys());
            for (let i = 0; i < originalIds.length; i += 200) {
              const chunk = originalIds.slice(i, i + 200);
              const refs = chunk.map((id) => db.collection("spots").doc(id));
              const originalDocs = await db.getAll(...refs);

              for (const originalDoc of originalDocs) {
                if (!originalDoc.exists) continue;

                const defaultsForOriginal = originalDefaultsBySpotId.get(originalDoc.id);
                if (!defaultsForOriginal) continue;

                const mutableOriginalData = {...(originalDoc.data() || {})};
                const changedOriginal = applySpotAttributeDefaultsToSpotData(
                    mutableOriginalData,
                    defaultsForOriginal,
                );
                if (changedOriginal) {
                  await queueBatchUpdate(
                      batchState,
                      originalDoc.ref,
                      buildSpotAttributeUpdateData(
                          mutableOriginalData,
                          FieldValue.serverTimestamp(),
                      ),
                  );
                  sourceResult.originalSpotsUpdated += 1;
                  totalOriginalSpotsUpdated += 1;
                }
              }
            }

            results.push(sourceResult);
          } catch (sourceError) {
            sourcesFailed += 1;
            console.error(
                `Failed backfilling spot attributes for source ${sourceDoc.id}:`,
                sourceError,
            );
            results.push({
              sourceId: sourceDoc.id,
              sourceName: sourceName,
              skipped: false,
              spotsScanned: 0,
              spotsUpdated: 0,
              originalSpotsUpdated: 0,
              error: sourceError.message,
            });
          }
        }

        await commitPendingBatch(batchState);

        return {
          success: true,
          message: sourceId && sourceId.trim().length > 0 ?
            `Backfill completed for source ${sourceId}` :
            `Backfill completed for ${sourceDocs.length} source(s)`,
          summary: {
            sourcesRequested: sourceDocs.length,
            sourcesWithDefaults: sourcesWithDefaults,
            sourcesSkippedNoDefaults: sourcesSkippedNoDefaults,
            sourcesFailed: sourcesFailed,
            spotsScanned: totalSpotsScanned,
            spotsUpdated: totalSpotsUpdated,
            originalSpotsUpdated: totalOriginalSpotsUpdated,
          },
          results: results,
        };
      } catch (error) {
        console.error("Error backfilling source spot attributes:", error);
        throw new Error(`Failed to backfill source spot attributes: ${error.message}`);
      }
    },
);

// Admin tool: set or unset a user's admin status
exports.setUserAdmin = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const {targetUid, targetEmail, isAdmin} = request.data;
    if (typeof isAdmin !== "boolean") {
      throw new Error("isAdmin boolean is required");
    }
    let uid = targetUid;
    if (!uid && targetEmail) {
      const userRecord = await firebaseAuth.getUserByEmail(targetEmail);
      uid = userRecord.uid;
    }
    if (!uid) {
      throw new Error("targetUid or targetEmail is required");
    }

    // Update Firestore profile
    await db
        .collection("users")
        .doc(uid)
        .set({isAdmin: isAdmin}, {merge: true});
    // Update custom claims for faster checks (best-effort)
    try {
      const userRecord = await firebaseAuth.getUser(uid);
      const existingClaims = userRecord.customClaims || {};
      await firebaseAuth.setCustomUserClaims(uid, {
        ...existingClaims,
        admin: isAdmin,
      });
    } catch (claimErr) {
      console.warn("Failed to set custom claims:", claimErr.message);
    }

    const actor = await resolveAuditActor(db, request);
    await writeAuditLog(db, FieldValue, {
      action: "userAdminChanged",
      userId: actor.userId,
      userName: actor.userName,
      metadata: {
        targetUserId: uid,
        isAdmin,
      },
    });

    return {success: true, uid: uid, isAdmin: isAdmin};
  } catch (error) {
    console.error("Error setting user admin:", error);
    throw new Error(`Failed to set user admin: ${error.message}`);
  }
});

// Admin function to overwrite user.createdAt based on Firebase Auth creation time
exports.syncUserCreatedAtFromAuth = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {dryRun = false, limit = null} = request.data || {};

        console.log(`Starting sync of user.createdAt from Firebase Auth${dryRun ? " (DRY RUN)" : ""}`);

        let totalProcessed = 0;
        let totalUpdated = 0;
        let totalSkipped = 0;
        let totalErrors = 0;
        const errors = [];
        const changes = []; // Track changes for dry run preview

        // List all users from Firebase Auth (paginated)
        let nextPageToken;
        do {
          const listUsersResult = await firebaseAuth.listUsers(1000, nextPageToken);
          nextPageToken = listUsersResult.pageToken;

          for (const userRecord of listUsersResult.users) {
            totalProcessed++;

            try {
              // Get creation time from Firebase Auth metadata
              const authCreatedAt = userRecord.metadata.creationTime;
              if (!authCreatedAt) {
                console.log(`Skipping user ${userRecord.uid}: no creation time in Auth`);
                totalSkipped++;
                continue;
              }

              // Convert to Firestore Timestamp
              const createdAtTimestamp = Timestamp.fromDate(
                  new Date(authCreatedAt),
              );

              // Get current Firestore document
              const userDocRef = db.collection("users").doc(userRecord.uid);
              const userDocSnapshot = await userDocRef.get();

              if (!userDocSnapshot.exists) {
                console.log(`Skipping user ${userRecord.uid}: no Firestore document`);
                totalSkipped++;
                continue;
              }

              const userDocData = userDocSnapshot.data();
              const currentCreatedAt = userDocData?.createdAt;

              // Check if update is needed
              if (currentCreatedAt) {
                let currentTimestamp;
                if (currentCreatedAt instanceof Timestamp) {
                  currentTimestamp = currentCreatedAt;
                } else {
                  currentTimestamp = Timestamp.fromDate(
                      currentCreatedAt.toDate(),
                  );
                }
                if (currentTimestamp.isEqual(createdAtTimestamp)) {
                  console.log(`Skipping user ${userRecord.uid}: createdAt already matches`);
                  totalSkipped++;
                  continue;
                }
              }

              // Format timestamps for display
              const formatTimestamp = (ts) => {
                if (!ts) return null;
                let date;
                if (ts instanceof Timestamp) {
                  date = ts.toDate();
                } else {
                  date = ts.toDate();
                }
                return date.toISOString();
              };

              if (!dryRun) {
                // Update Firestore document
                await userDocRef.update({
                  createdAt: createdAtTimestamp,
                });
                console.log(
                    `Updated user ${userRecord.uid}: createdAt = ${authCreatedAt}`,
                );
              } else {
                // In dry run, collect change details
                changes.push({
                  uid: userRecord.uid,
                  email: userRecord.email || "N/A",
                  displayName: userDocData?.displayName || null,
                  from: formatTimestamp(currentCreatedAt),
                  to: formatTimestamp(createdAtTimestamp),
                });
                console.log(
                    `[DRY RUN] Would update user ${userRecord.uid}: createdAt = ${authCreatedAt}`,
                );
              }

              totalUpdated++;
            } catch (error) {
              console.error(`Error processing user ${userRecord.uid}:`, error);
              totalErrors++;
              errors.push({
                uid: userRecord.uid,
                email: userRecord.email,
                error: error.message,
              });
            }

            // Apply limit if specified (for testing)
            if (limit && totalProcessed >= limit) {
              nextPageToken = undefined;
              break;
            }
          }
        } while (nextPageToken);

        const result = {
          success: true,
          dryRun: dryRun,
          totalProcessed: totalProcessed,
          totalUpdated: totalUpdated,
          totalSkipped: totalSkipped,
          totalErrors: totalErrors,
        };

        if (errors.length > 0) {
          result.errors = errors;
        }

        // Include changes in dry run mode
        if (dryRun && changes.length > 0) {
          result.changes = changes;
        }

        console.log(`Sync completed:`, result);
        return result;
      } catch (error) {
        console.error("Error syncing user createdAt:", error);
        throw new Error(`Failed to sync user createdAt: ${error.message}`);
      }
    },
);

/**
 * Check if URL is a Google profile picture URL.
 * Only googleusercontent.com; googleapis.com is excluded because Firebase
 * Storage URLs contain it and would be falsely matched.
 * @param {string} url - The URL to check
 * @return {boolean} True if URL is a Google profile picture
 */
function isGoogleProfilePictureUrl(url) {
  return isGoogleUserContentUrl(url);
}

/**
 * Optimize profile image: center crop to square, resize to max 800x800, JPEG 85%.
 * Matches Flutter ProfilePictureService processing for consistency.
 * @param {Buffer} imageBuffer - Original image bytes
 * @return {Promise<Buffer>} Processed JPEG buffer
 */
async function optimizeProfileImage(imageBuffer) {
  const sharp = require("sharp");
  const metadata = await sharp(imageBuffer).metadata();
  const {width, height} = metadata;
  const cropSize = Math.min(width, height);
  const left = Math.floor((width - cropSize) / 2);
  const top = Math.floor((height - cropSize) / 2);
  const size = Math.min(cropSize, 800);

  return sharp(imageBuffer)
      .extract({left, top, width: cropSize, height: cropSize})
      .resize(size, size)
      .jpeg({quality: 85})
      .toBuffer();
}

/**
 * Delay helper for rate limiting.
 * @param {number} ms - Milliseconds to wait
 * @return {Promise<void>}
 */
function delay(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/** Delay between Google image downloads to avoid rate limits (ms) */
const GOOGLE_AVATAR_DELAY_MS = 2500;

// Admin function to copy Google profile pictures to Firebase Storage for users
// who still have Google URLs. Includes rate limiting to avoid hitting Google limits.
exports.copyGoogleAvatarsToStorage = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {dryRun = false, limit = null} = request.data || {};

        console.log(
            `Starting copy of Google avatars to Storage${
              dryRun ? " (DRY RUN)" : ""
            }`,
        );

        let totalProcessed = 0;
        let totalCopied = 0;
        let totalUpdated = 0;
        let totalSkipped = 0;
        let totalErrors = 0;
        const errors = [];
        const changes = [];

        const usersSnapshot = await db
            .collection("users")
            .orderBy("createdAt", "desc")
            .limit(limit ?? 5000)
            .get();

        for (const doc of usersSnapshot.docs) {
          totalProcessed++;
          const uid = doc.id;
          const data = doc.data();
          const photoURL = data?.photoURL;
          const email = data?.email || "N/A";
          const displayName = data?.displayName;

          try {
            // Skip if no photoURL or empty
            if (!photoURL || typeof photoURL !== "string" || !photoURL.trim()) {
              totalSkipped++;
              continue;
            }

            // Skip if not a Google profile picture URL
            if (!isGoogleProfilePictureUrl(photoURL)) {
              totalSkipped++;
              continue;
            }

            // Check if user already has a file in Storage
            const storagePath = `users/${uid}/profile.jpg`;
            const file = bucket.file(storagePath);

            if (!dryRun) {
              const [exists] = await file.exists();
              if (exists) {
                const storageUrl =
                  `https://storage.googleapis.com/${bucket.name}/${storagePath}`;
                // Ensure file is publicly accessible (may not have been before)
                await file.makePublic();
                if (photoURL !== storageUrl) {
                  await db.collection("users").doc(uid).update({
                    photoURL: storageUrl,
                  });
                  console.log(
                      `Updated ${uid}: profile now points at existing Storage file`,
                  );
                  totalUpdated++;
                } else {
                  console.log(`Skipping ${uid}: profile.jpg already in Storage`);
                  totalSkipped++;
                }
                continue;
              }
            }

            if (dryRun) {
              changes.push({
                uid,
                email,
                displayName: displayName || null,
                photoURL: photoURL.substring(0, 80) + "...",
              });
              totalCopied++;
              continue;
            }

            // Rate limit: wait before downloading from Google
            await delay(GOOGLE_AVATAR_DELAY_MS);

            // Download image from Google
            const imageBuffer = await downloadFile(photoURL);
            if (!imageBuffer || imageBuffer.length === 0) {
              throw new Error("Downloaded image is empty");
            }

            // Process (crop, resize)
            const processedBuffer = await optimizeProfileImage(imageBuffer);

            // Upload to Storage (public GCS URL format - simpler, both formats work)
            await file.save(processedBuffer, {
              metadata: {
                contentType: "image/jpeg",
                cacheControl: "public, max-age=31536000",
              },
            });

            await file.makePublic();
            const storageUrl = `https://storage.googleapis.com/${bucket.name}/${storagePath}`;

            // Update Firestore user document
            await db.collection("users").doc(uid).update({
              photoURL: storageUrl,
            });

            console.log(`Copied avatar for ${uid} (${email}) to Storage`);
            totalCopied++;
          } catch (error) {
            console.error(`Error processing user ${uid}:`, error);
            totalErrors++;
            errors.push({
              uid,
              email,
              displayName: displayName || null,
              error: error.message,
            });
          }
        }

        const result = {
          success: true,
          dryRun: dryRun,
          totalProcessed,
          totalCopied,
          totalUpdated,
          totalSkipped,
          totalErrors,
        };
        if (errors.length > 0) result.errors = errors;
        if (dryRun && changes.length > 0) result.changes = changes;

        console.log("Copy Google avatars completed:", result);
        return result;
      } catch (error) {
        console.error("Error copying Google avatars:", error);
        throw new Error(
            `Failed to copy Google avatars: ${error.message}`,
        );
      }
    },
);

/**
 * Admin function to make existing user profile pictures in Storage publicly
 * accessible. For each user, if users/{uid}/profile.jpg exists, calls makePublic().
 * Useful when profile images were uploaded but not made public.
 * @return {Promise<Object>} { success, totalProcessed, totalMadePublic, totalSkipped, totalErrors, errors? }
 */
exports.makeProfilePicturesPublic = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);

        console.log("Starting make profile pictures public");

        let totalProcessed = 0;
        let totalMadePublic = 0;
        let totalSkipped = 0;
        let totalErrors = 0;
        const errors = [];

        const usersSnapshot = await db
            .collection("users")
            .orderBy("createdAt", "desc")
            .limit(5000)
            .get();

        for (const doc of usersSnapshot.docs) {
          totalProcessed++;
          const uid = doc.id;

          try {
            const storagePath = `users/${uid}/profile.jpg`;
            const file = bucket.file(storagePath);
            const [exists] = await file.exists();

            if (!exists) {
              totalSkipped++;
              continue;
            }

            await file.makePublic();
            console.log(`Made public: ${uid}`);
            totalMadePublic++;
          } catch (error) {
            console.error(`Error processing user ${uid}:`, error);
            totalErrors++;
            errors.push({
              uid,
              email: doc.data()?.email ?? "N/A",
              error: error.message,
            });
          }
        }

        const result = {
          success: true,
          totalProcessed,
          totalMadePublic,
          totalSkipped,
          totalErrors,
        };
        if (errors.length > 0) result.errors = errors;

        console.log("Make profile pictures public completed:", result);
        return result;
      } catch (error) {
        console.error("Error making profile pictures public:", error);
        throw new Error(
            `Failed to make profile pictures public: ${error.message}`,
        );
      }
    },
);

/**
 * Firestore trigger: mirror the public fields of `users/{uid}` into
 * `publicProfiles/{uid}` (see lib/public-profile.js). The users collection is
 * private to its owner and admins, so profile pages, username checks and rating
 * names read the mirror instead.
 */
exports.onUserWrittenSyncPublicProfile = onDocumentWritten(
    {document: "users/{userId}", region: "europe-west1"},
    async (event) => {
      const ref = db.collection("publicProfiles").doc(event.params.userId);
      const next = buildPublicProfile(event.data?.after?.data());
      if (next === null) {
        await ref.delete();
        return;
      }
      const before = buildPublicProfile(event.data?.before?.data());
      if (publicProfilesEqual(before, next)) return;
      await ref.set(next);
    },
);

/**
 * Firestore trigger: when a user's displayName changes, propagate to spots
 * (createdByName and contributors[].userName).
 */
exports.onUserDisplayNameUpdated = onDocumentUpdated(
    {document: "users/{userId}", region: "europe-west1"},
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();
      const newName = (typeof after?.displayName === "string" &&
        after.displayName.trim().length > 0) ?
        after.displayName.trim() :
        null;
      const oldName = (typeof before?.displayName === "string" &&
        before.displayName.trim().length > 0) ?
        before.displayName.trim() :
        null;
      if (newName === oldName) return;

      const userId = event.params.userId;
      const BATCH_SIZE = 400;
      let batch = db.batch();
      let batchCount = 0;

      // 1. Update spots where createdBy == userId
      const createdByQuery = db.collection("spots")
          .where("createdBy", "==", userId);
      const createdBySnapshot = await createdByQuery.get();
      for (const spotDoc of createdBySnapshot.docs) {
        batch.update(spotDoc.ref, {createdByName: newName});
        batchCount++;
        if (batchCount >= BATCH_SIZE) {
          await batch.commit();
          batch = db.batch();
          batchCount = 0;
        }
      }

      // 2. Paginate through all spots to find contributors
      let lastDoc = null;
      const pageSize = 500;
      let hasMore = true;
      while (hasMore) {
        let spotsQuery = db.collection("spots").limit(pageSize);
        if (lastDoc) spotsQuery = spotsQuery.startAfter(lastDoc);
        const spotsSnapshot = await spotsQuery.get();
        if (spotsSnapshot.empty) break;

        for (const spotDoc of spotsSnapshot.docs) {
          lastDoc = spotDoc;
          const spotData = spotDoc.data();
          const contributors = spotData.contributors;
          if (!Array.isArray(contributors) || contributors.length === 0) {
            continue;
          }

          const needsContributorUpdate = contributors.some(
              (c) => c.userId === userId && (c.userName ?? null) !== newName);
          if (!needsContributorUpdate) continue;

          const updatedContributors = contributors.map((c) => {
            if (c.userId !== userId) return c;
            return {...c, userName: newName};
          });
          batch.update(spotDoc.ref, {contributors: updatedContributors});
          batchCount++;
          if (batchCount >= BATCH_SIZE) {
            await batch.commit();
            batch = db.batch();
            batchCount = 0;
          }
        }
        hasMore = spotsSnapshot.docs.length >= pageSize;
      }

      if (batchCount > 0) {
        await batch.commit();
      }
      console.log(`Propagated display name for user ${userId} to spots`);
    },
);

/**
 * Admin function to sync display names from users table into the spots table.
 * Updates createdByName and contributors[].userName for all spots where the
 * stored name does not match the user's current displayName.
 * @param {Object} request.data - { dryRun?: boolean }
 * @return {Promise<Object>} { success, totalUsersProcessed, spotsUpdated, spotsSkipped, totalErrors, errors?, changes? }
 */
exports.syncSpotDisplayNames = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {dryRun = false} = request.data || {};

        console.log(
            `Starting sync of spot display names${dryRun ? " (DRY RUN)" : ""}`,
        );

        // Build userId -> displayName map from users collection
        const usersSnapshot = await db
            .collection("users")
            .limit(10000)
            .get();

        const userDisplayNames = new Map();
        for (const doc of usersSnapshot.docs) {
          const d = doc.data();
          const dn = d.displayName;
          const str =
              (typeof dn === "string" && dn.trim().length > 0) ?
                dn.trim() :
                null;
          userDisplayNames.set(doc.id, str);
        }

        const totalUsersProcessed = userDisplayNames.size;
        let spotsUpdated = 0;
        let spotsSkipped = 0;
        const totalErrors = 0;
        const errors = [];
        const changes = dryRun ? [] : null;

        const BATCH_SIZE = 400;
        let batch = db.batch();
        let batchCount = 0;

        // Process all spots in batches
        let lastDoc = null;
        const pageSize = 500;
        let hasMore = true;

        while (hasMore) {
          let spotsQuery = db.collection("spots").limit(pageSize);
          if (lastDoc) spotsQuery = spotsQuery.startAfter(lastDoc);

          const spotsSnapshot = await spotsQuery.get();
          if (spotsSnapshot.empty) break;

          for (const spotDoc of spotsSnapshot.docs) {
            lastDoc = spotDoc;
            const spotData = spotDoc.data();
            const updates = {};
            let hasChanges = false;

            // 1. createdBy / createdByName
            const createdBy = spotData.createdBy ?? null;
            if (createdBy) {
              const expectedName = userDisplayNames.get(createdBy);
              const currentName = spotData.createdByName ?? null;
              const needsUpdate =
                expectedName !== undefined &&
                ((expectedName !== null && currentName !== expectedName) ||
                 (expectedName === null &&
                  currentName != null &&
                  currentName !== ""));

              if (needsUpdate) {
                hasChanges = true;
                if (dryRun) {
                  changes.push({
                    spotId: spotDoc.id,
                    spotName: spotData.name,
                    field: "createdByName",
                    userId: createdBy,
                    from: currentName ?? "(empty)",
                    to: expectedName ?? "(empty)",
                  });
                } else {
                  updates.createdByName = expectedName;
                }
              }
            }

            // 2. contributors
            const contributors = spotData.contributors;
            if (Array.isArray(contributors) && contributors.length > 0) {
              const updatedContributors = contributors.map((c) => {
                const cUserId = c.userId;
                if (!cUserId) return c;
                const expectedName = userDisplayNames.get(cUserId);
                if (expectedName === undefined) return c;

                const currentName = c.userName ?? null;
                const needsUpdate =
                  (expectedName !== null && currentName !== expectedName) ||
                  (expectedName === null &&
                   currentName != null &&
                   currentName !== "");

                if (needsUpdate) {
                  return {...c, userName: expectedName};
                }
                return c;
              });

              const contributorsModified = contributors.some(
                  (c, i) => c.userName !== updatedContributors[i]?.userName);
              if (contributorsModified) {
                hasChanges = true;
                if (dryRun) {
                  const firstChanged = contributors.find((c) => {
                    const exp = userDisplayNames.get(c.userId);
                    if (exp === undefined) return false;
                    const cur = c.userName ?? null;
                    return (exp !== null && cur !== exp) ||
                           (exp === null && cur != null && cur !== "");
                  });
                  changes.push({
                    spotId: spotDoc.id,
                    spotName: spotData.name,
                    field: "contributors",
                    userId: firstChanged?.userId ?? "?",
                    from: firstChanged?.userName ?? "(empty)",
                    to: userDisplayNames.get(firstChanged?.userId) ?? "(empty)",
                  });
                } else {
                  updates.contributors = updatedContributors;
                }
              }
            }

            if (hasChanges) {
              if (!dryRun && Object.keys(updates).length > 0) {
                batch.update(spotDoc.ref, updates);
                batchCount++;
                if (batchCount >= BATCH_SIZE) {
                  await batch.commit();
                  spotsUpdated += batchCount;
                  batch = db.batch();
                  batchCount = 0;
                }
              } else if (dryRun) {
                spotsUpdated++;
              }
            } else {
              spotsSkipped++;
            }
          }

          hasMore = spotsSnapshot.docs.length >= pageSize;
        }

        if (batchCount > 0 && !dryRun) {
          await batch.commit();
          spotsUpdated += batchCount;
        }

        const result = {
          success: true,
          totalUsersProcessed,
          spotsUpdated,
          spotsSkipped,
          totalErrors,
        };
        if (errors.length > 0) result.errors = errors;
        if (dryRun && changes && changes.length > 0) result.changes = changes;

        console.log("Sync spot display names completed:", result);
        return result;
      } catch (error) {
        console.error("Error syncing spot display names:", error);
        throw new Error(
            `Failed to sync spot display names: ${error.message}`,
        );
      }
    },
);

// Admin function to update spot source names for existing spots
exports.updateSpotSourceNames = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {sourceId} = request.data;

        console.log(`Starting spot source name update${sourceId ? ` for source: ${sourceId}` : " for all sources"}`);

        // Get all sync sources to build a mapping
        const sourcesSnapshot = await db.collection("syncSources").get();
        const sourceMap = new Map();

        sourcesSnapshot.docs.forEach((doc) => {
          const data = doc.data();
          sourceMap.set(doc.id, data.name);
        });

        console.log(`Found ${sourceMap.size} sync sources`);

        // Build query for spots
        let spotsQuery = db.collection("spots");

        // If specific sourceId provided, filter by that source
        if (sourceId) {
          spotsQuery = spotsQuery.where("spotSource", "==", sourceId);
        }

        const spotsSnapshot = await spotsQuery.get();
        console.log(`Found ${spotsSnapshot.size} spots to process`);

        let updatedCount = 0;
        let skippedCount = 0;
        const batch = db.batch();

        spotsSnapshot.docs.forEach((doc) => {
          const spotData = doc.data();
          const spotSourceId = spotData.spotSource;

          if (!spotSourceId) {
            console.log(`Skipping spot ${doc.id}: no spotSource`);
            skippedCount++;
            return;
          }

          const sourceName = sourceMap.get(spotSourceId);
          if (!sourceName) {
            console.log(`Skipping spot ${doc.id}: source ${spotSourceId} not found`);
            skippedCount++;
            return;
          }

          // Only update if spotSourceName is missing or different
          if (!spotData.spotSourceName || spotData.spotSourceName !== sourceName) {
            batch.update(doc.ref, {
              spotSourceName: sourceName,
              updatedAt: FieldValue.serverTimestamp(),
            });
            updatedCount++;
            console.log(`Queued update for spot ${doc.id}: ${spotData.name} -> source: ${sourceName}`);
          } else {
            skippedCount++;
            console.log(`Skipping spot ${doc.id}: spotSourceName already correct`);
          }
        });

        // Commit the batch update
        if (updatedCount > 0) {
          await batch.commit();
          console.log(`Successfully updated ${updatedCount} spots`);
        }

        return {
          success: true,
          message: `Spot source names update completed`,
          stats: {
            totalSpots: spotsSnapshot.size,
            updated: updatedCount,
            skipped: skippedCount,
            sourcesProcessed: sourceMap.size,
          },
        };
      } catch (error) {
        console.error("Error updating spot source names:", error);
        throw new Error(`Failed to update spot source names: ${error.message}`);
      }
    },
);

// One-time backfill: materialize hasImages for all existing spots.
// Safe to rerun; only missing or stale values are updated. Admin only.
exports.backfillSpotHasImages = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);

        const BATCH_SIZE = 400;
        const batchState = {
          batch: db.batch(),
          operationCount: 0,
        };
        let lastDoc = null;
        let totalProcessed = 0;
        let totalUpdated = 0;
        let spotsWithImages = 0;
        let spotsWithoutImages = 0;
        let hasMore = true;

        while (hasMore) {
          let query = db.collection("spots").limit(BATCH_SIZE);
          if (lastDoc) {
            query = query.startAfter(lastDoc);
          }
          const snapshot = await query.get();
          if (snapshot.empty) break;

          for (const doc of snapshot.docs) {
            const spotData = doc.data() || {};
            const update = buildHasImagesBackfillUpdate(spotData);
            const hasImages = update ?
              update.hasImages :
              spotData.hasImages === true;

            if (hasImages) {
              spotsWithImages += 1;
            } else {
              spotsWithoutImages += 1;
            }

            if (update) {
              await queueBatchUpdate(batchState, doc.ref, update);
              totalUpdated += 1;
            }
          }

          totalProcessed += snapshot.size;
          lastDoc = snapshot.docs[snapshot.docs.length - 1];
          hasMore = snapshot.size === BATCH_SIZE;
          console.log(
              `hasImages backfill: ${totalProcessed} processed, ` +
              `${totalUpdated} updated`,
          );
        }

        await commitPendingBatch(batchState);

        return {
          success: true,
          message: "Spot hasImages backfill completed",
          stats: {
            totalProcessed,
            totalUpdated,
            spotsWithImages,
            spotsWithoutImages,
          },
        };
      } catch (error) {
        console.error("Error in backfillSpotHasImages:", error);
        throw new Error(`Failed to backfill spot hasImages: ${error.message}`);
      }
    },
);

/**
 * Rehosts YouTube CDN URLs in spot imageUrls into Firebase Storage.
 * Resumable: pass lastDocId from a previous response until hasMore is false.
 * lastDocId is the last fully processed spot id (next call uses startAfter).
 * Admin only.
 */
exports.rehostYoutubeCdnSpotImages = onCall(
    {
      region: "europe-west1",
      memory: "1GiB",
      timeoutSeconds: 540,
    },
    async (request) => {
      try {
        await ensureAdmin(request);

        const SCAN_PAGE_SIZE = 50;
        const MAX_IMAGES_PER_INVOCATION = 12;
        const rawLastDocId = request.data && request.data.lastDocId;
        let lastCompletedDocId =
          typeof rawLastDocId === "string" && rawLastDocId.trim() ?
            rawLastDocId.trim() :
            null;

        let spotsScanned = 0;
        let spotsWithCdn = 0;
        let spotsUpdated = 0;
        let imagesRehosted = 0;
        let imagesFailed = 0;
        let imagesAttempted = 0;
        let hasMore = true;
        let stopForBudget = false;

        while (hasMore && !stopForBudget) {
          let query = db.collection("spots")
              .orderBy(FieldPath.documentId())
              .limit(SCAN_PAGE_SIZE);
          if (lastCompletedDocId) {
            const startDoc = await db.collection("spots")
                .doc(lastCompletedDocId)
                .get();
            if (!startDoc.exists) {
              throw new Error(`lastDocId not found: ${lastCompletedDocId}`);
            }
            query = query.startAfter(startDoc);
          }

          const snapshot = await query.get();
          if (snapshot.empty) {
            hasMore = false;
            break;
          }

          for (const doc of snapshot.docs) {
            spotsScanned += 1;
            const spotData = doc.data() || {};
            const imageUrls = Array.isArray(spotData.imageUrls) ?
              [...spotData.imageUrls] :
              [];
            const cdnIndices = youtubeCdnImageUrlIndices(imageUrls);

            if (cdnIndices.length === 0) {
              lastCompletedDocId = doc.id;
              continue;
            }

            spotsWithCdn += 1;

            // Defer this spot when it would exceed the image budget after work
            // already done this invocation. Always process at least one CDN spot.
            if (
              imagesAttempted > 0 &&
              imagesAttempted + cdnIndices.length > MAX_IMAGES_PER_INVOCATION
            ) {
              stopForBudget = true;
              hasMore = true;
              break;
            }

            const rehosts = {};
            const spotName =
              typeof spotData.name === "string" && spotData.name.trim() ?
                spotData.name.trim() :
                "spot";

            for (const index of cdnIndices) {
              imagesAttempted += 1;
              const sourceUrl = imageUrls[index];
              // Same quality order as import: maxresdefault → sddefault → hqdefault
              const videoId = extractYoutubeVideoIdFromThumbnailUrl(sourceUrl);
              const resolvedUrl = videoId ?
                await resolveYoutubeThumbnailUrl(videoId) :
                null;
              if (!resolvedUrl) {
                console.warn(
                    `Skipping unavailable YouTube thumbnail for ` +
                    `${videoId || sourceUrl} (spot: ${spotName})`,
                );
                imagesFailed += 1;
                continue;
              }
              const uploaded = await downloadAndUploadImage(
                  resolvedUrl,
                  spotName,
                  index,
              );
              if (uploaded && uploaded.url) {
                rehosts[String(index)] = {
                  url: uploaded.url,
                  hash: uploaded.hash,
                };
                imagesRehosted += 1;
              } else {
                imagesFailed += 1;
              }
            }

            if (Object.keys(rehosts).length > 0) {
              const applied = applyYoutubeCdnRehosts({
                imageUrls,
                imageHashes: spotData.imageHashes,
                rehosts,
              });
              if (applied.changed) {
                const update = {
                  imageUrls: applied.imageUrls,
                  hasImages: deriveHasImages(
                      applied.imageUrls,
                      spotData.imageUrl,
                  ),
                  updatedAt: FieldValue.serverTimestamp(),
                };
                if (applied.imageHashes) {
                  update.imageHashes = applied.imageHashes;
                }
                await doc.ref.update(update);
                spotsUpdated += 1;
              }
            }

            lastCompletedDocId = doc.id;

            if (imagesAttempted >= MAX_IMAGES_PER_INVOCATION) {
              stopForBudget = true;
              hasMore = true;
              break;
            }
          }

          if (!stopForBudget) {
            hasMore = snapshot.size === SCAN_PAGE_SIZE;
          }
        }

        return {
          success: true,
          message: stopForBudget ?
            "YouTube CDN rehost batch complete; more remain" :
            "YouTube CDN rehost complete",
          hasMore: Boolean(stopForBudget || hasMore),
          lastDocId: lastCompletedDocId,
          stats: {
            spotsScanned,
            spotsWithCdn,
            spotsUpdated,
            imagesRehosted,
            imagesFailed,
            imagesAttempted,
          },
        };
      } catch (error) {
        console.error("Error in rehostYoutubeCdnSpotImages:", error);
        throw new Error(
            `Failed to rehost YouTube CDN spot images: ${error.message}`,
        );
      }
    },
);

/**
 * Scans spot youtubeVideoIds and reports videos that no longer embed (oEmbed).
 * Resumable: pass lastDocId and videoStatusCache from prior responses.
 * Rate-limited: at most CHECKS_PER_INVOCATION oEmbed calls with delay between.
 * Admin only.
 */
exports.findUnavailableYoutubeVideos = onCall(
    {
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 540,
    },
    async (request) => {
      try {
        await ensureAdmin(request);

        const SCAN_PAGE_SIZE = 60;
        const CHECKS_PER_INVOCATION = 18;
        const DELAY_BETWEEN_CHECKS_MS = 400;

        const rawLastDocId = request.data && request.data.lastDocId;
        let lastCompletedDocId =
          typeof rawLastDocId === "string" && rawLastDocId.trim() ?
            rawLastDocId.trim() :
            null;

        const rawCache =
          request.data && request.data.videoStatusCache;
        const videoStatusCache =
          rawCache && typeof rawCache === "object" && !Array.isArray(rawCache) ?
            {...rawCache} :
            {};

        const batchFindings = [];
        let spotsScanned = 0;
        let spotsWithYoutube = 0;
        let oembedChecks = 0;
        let videosSkippedCached = 0;
        let hasMore = true;
        let stopForBudget = false;
        let rateLimited = false;

        const cacheStatus = (videoId, status) => {
          videoStatusCache[videoId] = status;
        };

        const getCachedStatus = (videoId) => {
          const entry = videoStatusCache[videoId];
          return typeof entry === "string" ? entry : null;
        };

        const recordFindingIfUnavailable = (spotId, spotName, videoId, detail) => {
          const status = getCachedStatus(videoId);
          if (status === "unavailable" || status === "invalid") {
            batchFindings.push({
              spotId,
              spotName,
              videoId,
              reason: detail && detail.reason ? detail.reason : status,
              statusCode: detail && detail.statusCode ? detail.statusCode : null,
            });
          }
        };

        while (hasMore && !stopForBudget && !rateLimited) {
          let query = db.collection("spots")
              .orderBy(FieldPath.documentId())
              .limit(SCAN_PAGE_SIZE);
          if (lastCompletedDocId) {
            const startDoc = await db.collection("spots")
                .doc(lastCompletedDocId)
                .get();
            if (!startDoc.exists) {
              throw new Error(`lastDocId not found: ${lastCompletedDocId}`);
            }
            query = query.startAfter(startDoc);
          }

          const snapshot = await query.get();
          if (snapshot.empty) {
            hasMore = false;
            break;
          }

          for (const doc of snapshot.docs) {
            spotsScanned += 1;
            const spotData = doc.data() || {};
            const spotId = doc.id;
            const spotName =
              typeof spotData.name === "string" && spotData.name.trim() ?
                spotData.name.trim() :
                "Unnamed spot";
            const rawIds = Array.isArray(spotData.youtubeVideoIds) ?
              spotData.youtubeVideoIds :
              [];
            const videoIds = [];
            const seen = new Set();
            for (const raw of rawIds) {
              const normalized = normalizeYoutubeVideoId(
                  typeof raw === "string" ? raw : String(raw),
              );
              if (!normalized || seen.has(normalized)) continue;
              seen.add(normalized);
              videoIds.push(normalized);
            }

            if (videoIds.length === 0) {
              lastCompletedDocId = spotId;
              continue;
            }

            spotsWithYoutube += 1;

            for (const videoId of videoIds) {
              const cached = getCachedStatus(videoId);
              if (cached) {
                videosSkippedCached += 1;
                recordFindingIfUnavailable(spotId, spotName, videoId, null);
                continue;
              }

              if (oembedChecks >= CHECKS_PER_INVOCATION) {
                stopForBudget = true;
                hasMore = true;
                break;
              }

              if (!isPlausibleYoutubeVideoId(videoId)) {
                cacheStatus(videoId, "invalid");
                batchFindings.push({
                  spotId,
                  spotName,
                  videoId,
                  reason: "invalid_video_id",
                  statusCode: null,
                });
                continue;
              }

              const result = await checkYoutubeVideoOembedAvailability(videoId);
              oembedChecks += 1;

              if (result.rateLimited) {
                rateLimited = true;
                hasMore = true;
                stopForBudget = true;
                break;
              }

              if (result.available === true) {
                cacheStatus(videoId, "available");
              } else if (result.available === false) {
                cacheStatus(videoId, "unavailable");
                batchFindings.push({
                  spotId,
                  spotName,
                  videoId,
                  reason: result.reason || "unavailable",
                  statusCode: result.statusCode || null,
                });
              } else {
                cacheStatus(videoId, "unknown");
              }

              if (oembedChecks < CHECKS_PER_INVOCATION &&
                  !stopForBudget && !rateLimited) {
                await youtubeAvailabilitySleep(DELAY_BETWEEN_CHECKS_MS);
              }
            }

            if (!stopForBudget && !rateLimited) {
              lastCompletedDocId = spotId;
            }

            if (stopForBudget || rateLimited) {
              break;
            }
          }

          if (!stopForBudget && !rateLimited) {
            hasMore = snapshot.size === SCAN_PAGE_SIZE;
          }
        }

        const scanComplete = !hasMore && !stopForBudget && !rateLimited;

        return {
          success: true,
          scanComplete,
          hasMore: Boolean(hasMore && (!scanComplete)),
          lastDocId: lastCompletedDocId,
          rateLimited,
          videoStatusCache,
          findings: batchFindings,
          stats: {
            spotsScanned,
            spotsWithYoutube,
            oembedChecks,
            videosSkippedCached,
            findingsInBatch: batchFindings.length,
          },
          message: rateLimited ?
            "YouTube rate limited this batch; wait and run again" :
            stopForBudget ?
              "Batch complete; more spots or videos remain" :
              "Unavailable YouTube video scan complete",
        };
      } catch (error) {
        console.error("Error in findUnavailableYoutubeVideos:", error);
        throw new Error(
            `Failed to find unavailable YouTube videos: ${error.message}`,
        );
      }
    },
);

// One-time backfill: populate spotSearchTerms for all existing spots.
// Run once after deploying. Admin only.
exports.backfillSpotNameLower = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);
        const purge = request.data?.purge === true;
        let searchTermsDeleted = 0;
        if (purge) {
          searchTermsDeleted = await purgeSearchTermsCollection(db, "spotSearchTerms");
        }

        const BATCH_SIZE = 250;
        let lastDoc = null;
        let totalProcessed = 0;
        let searchTermsWritten = 0;
        let hasMore = true;
        while (hasMore) {
          let query = db.collection("spots").limit(BATCH_SIZE);
          if (lastDoc) {
            query = query.startAfter(lastDoc);
          }
          const snapshot = await query.get();
          if (snapshot.empty) {
            hasMore = false;
            break;
          }
          let termsBatch = db.batch();
          let termsCount = 0;
          const BATCH_LIMIT = 450;
          for (const doc of snapshot.docs) {
            const data = doc.data();
            if (!isSpotSearchIndexEligible(data)) continue;
            const name = typeof data.name === "string" ? data.name.trim() : "";
            const city = typeof data.city === "string" ? data.city.trim() : "";
            const words = buildSpotSearchWords(name, city);
            for (const term of words) {
              if (termsCount >= BATCH_LIMIT) {
                await termsBatch.commit();
                termsBatch = db.batch();
                termsCount = 0;
              }
              const ref = db.collection("spotSearchTerms").doc(spotSearchTermDocId(doc.id, term));
              termsBatch.set(ref, {term, spotId: doc.id});
              termsCount++;
              searchTermsWritten++;
            }
          }
          if (termsCount > 0) await termsBatch.commit();
          totalProcessed += snapshot.size;
          lastDoc = snapshot.docs[snapshot.docs.length - 1];
          hasMore = snapshot.size === BATCH_SIZE;
          console.log(`Backfill: ${totalProcessed} spots, ${searchTermsWritten} terms`);
        }
        return {
          success: true,
          message: "Backfill completed",
          stats: {
            totalProcessed,
            searchTermsWritten,
            searchTermsDeleted,
            purged: purge,
          },
        };
      } catch (error) {
        console.error("Error in backfillSpotNameLower:", error);
        throw new Error(`Failed to backfill: ${error.message}`);
      }
    },
);

// One-time backfill: populate eventSearchTerms for all existing events.
// Admin only.
exports.backfillEventSearchTerms = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);
        const purge = request.data?.purge === true;
        let searchTermsDeleted = 0;
        if (purge) {
          searchTermsDeleted = await purgeSearchTermsCollection(db, "eventSearchTerms");
        }

        const BATCH_SIZE = 250;
        let lastDoc = null;
        let totalProcessed = 0;
        let searchTermsWritten = 0;
        let hasMore = true;
        while (hasMore) {
          let query = db.collection("events").limit(BATCH_SIZE);
          if (lastDoc) {
            query = query.startAfter(lastDoc);
          }
          const snapshot = await query.get();
          if (snapshot.empty) {
            hasMore = false;
            break;
          }
          let termsBatch = db.batch();
          let termsCount = 0;
          const BATCH_LIMIT = 450;
          for (const doc of snapshot.docs) {
            const data = doc.data();
            if (!isEventSearchIndexEligible(data)) continue;
            const words = buildEventSearchWords(data);
            for (const term of words) {
              if (termsCount >= BATCH_LIMIT) {
                await termsBatch.commit();
                termsBatch = db.batch();
                termsCount = 0;
              }
              const ref = db.collection("eventSearchTerms")
                  .doc(eventSearchTermDocId(doc.id, term));
              termsBatch.set(ref, {term, eventId: doc.id});
              termsCount++;
              searchTermsWritten++;
            }
          }
          if (termsCount > 0) await termsBatch.commit();
          totalProcessed += snapshot.size;
          lastDoc = snapshot.docs[snapshot.docs.length - 1];
          hasMore = snapshot.size === BATCH_SIZE;
          console.log(`Event terms backfill: ${totalProcessed} events, ${searchTermsWritten} terms`);
        }
        return {
          success: true,
          message: "Event search terms backfill completed",
          stats: {
            totalProcessed,
            searchTermsWritten,
            searchTermsDeleted,
            purged: purge,
          },
        };
      } catch (error) {
        console.error("Error in backfillEventSearchTerms:", error);
        throw new Error(`Failed to backfill event search terms: ${error.message}`);
      }
    },
);

// Timezone lookup from coordinates via Google Time Zone API
exports.lookupTimeZone = onCall(
    {region: "europe-west1", secrets: ["GOOGLE_MAPS_API_KEY"]},
    async (request) => {
      assertPlacesAppCheck(request, "lookupTimeZone");
      try {
        const {latitude, longitude} = request.data || {};

        if (latitude === undefined || longitude === undefined) {
          throw new Error("latitude and longitude are required");
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        const timeZone = await lookupTimeZoneFromCoordinates(
            Number(latitude),
            Number(longitude),
            apiKey,
        );

        if (!timeZone) {
          return {
            success: false,
            error: "No timezone found for coordinates",
          };
        }

        return {
          success: true,
          timeZone,
        };
      } catch (error) {
        console.error("Error looking up timezone:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

// Geocoding function to convert coordinates to address and components
exports.geocodeCoordinates = onCall(
    {region: "europe-west1", secrets: ["GOOGLE_MAPS_API_KEY"]},
    async (request) => {
      assertPlacesAppCheck(request, "geocodeCoordinates");
      try {
        const {latitude, longitude} = request.data;

        if (latitude === undefined || longitude === undefined) {
          throw new Error("latitude and longitude are required");
        }

        // Use Google Maps Geocoding API
        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        const geocodingUrl = `https://maps.googleapis.com/maps/api/geocode/json?latlng=${latitude},${longitude}&key=${apiKey}`;

        const response = await new Promise((resolve, reject) => {
          https
              .get(geocodingUrl, (res) => {
                let data = "";
                res.on("data", (chunk) => (data += chunk));
                res.on("end", () => {
                  try {
                    resolve(JSON.parse(data));
                  } catch (e) {
                    reject(e);
                  }
                });
              })
              .on("error", reject);
        });

        if (
          response.status === "OK" &&
        response.results &&
        response.results.length > 0
        ) {
          const result = response.results[0];
          const address = result.formatted_address;

          // Extract city and country code from address_components
          let city = null;
          let countryCode = null;
          if (Array.isArray(result.address_components)) {
            const components = result.address_components;
            // Country code from component with type 'country' (short_name is 2-letter code)
            const countryComp = components.find(
                (c) => c.types && c.types.includes("country"),
            );
            if (countryComp && countryComp.short_name) {
              countryCode = countryComp.short_name; // e.g., 'NL'
            }

            // City can be 'locality' or 'postal_town'; fallback to 'administrative_area_level_2' then level_1
            const cityTypesPriority = [
              "locality",
              "postal_town",
              "administrative_area_level_2",
              "administrative_area_level_1",
            ];
            for (const t of cityTypesPriority) {
              const comp = components.find((c) => c.types && c.types.includes(t));
              if (comp && comp.long_name) {
                city = comp.long_name;
                break;
              }
            }
          }

          return {
            success: true,
            address: address,
            city: city,
            countryCode: countryCode,
          };
        } else {
          return {
            success: false,
            error: response.error_message || "No address found for coordinates",
          };
        }
      } catch (error) {
        console.error("Error geocoding coordinates:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

/**
 * Shared search-by-title logic. Returns full spot objects for API/callable use.
 * @param {Object} params - Params object.
 * @param {string} params.query - Search query.
 * @param {number=} params.limit - Max results (default 20).
 * @return {Promise<Object>}
 */
async function executeSearchSpotsByTitle(params) {
  const {query, limit = 20} = params || {};
  if (!query || typeof query !== "string") {
    return {success: false, error: "query is required"};
  }

  const tokens = getSearchQueryTokens(query);
  if (tokens.length === 0) {
    return {success: true, spots: []};
  }

  const parsedLimit = Number(limit);
  const maxResults = Number.isFinite(parsedLimit) ?
    Math.max(1, Math.min(Math.floor(parsedLimit), 100)) :
    20;

  const tokenResults = [];
  for (const token of tokens) {
    tokenResults.push(await querySpotIdsForSearchToken(db, token));
  }

  const hasTerm = (spotId, token) => spotHasSearchTerm(db, spotId, token);
  const {spotIdToMatchCount} = await buildSpotIdMatchCounts(
      tokens,
      tokenResults,
      hasTerm,
  );

  let {spotIds, useFullTokenMatchOnly} = pickSpotIdsForTitleSearch(
      spotIdToMatchCount,
      tokens.length,
  );

  if (spotIds.length === 0) {
    return {success: true, spots: []};
  }

  const fetchVisibleMatches = async (idsToFetch) => {
    const spotRefs = idsToFetch.map((id) => db.collection("spots").doc(id));
    const spotDocs = await db.getAll(...spotRefs);
    const {matches, canonicalFromDuplicate} = collectSpotMatchResults(
        spotDocs,
        spotIdToMatchCount,
    );
    const seenIds = new Set(matches.map((s) => s.id));
    const resolved = await fetchCanonicalSpotsFromDuplicates(
        db,
        canonicalFromDuplicate,
        seenIds,
    );
    return [...matches, ...resolved];
  };

  let spotsToFetch = spotIds.slice(0, 60);
  let matches = await fetchVisibleMatches(spotsToFetch);

  if (matches.length === 0 && useFullTokenMatchOnly) {
    spotIds = [...spotIdToMatchCount.entries()]
        .sort((a, b) => b[1] - a[1])
        .map(([id]) => id);
    spotsToFetch = spotIds.slice(0, 60);
    matches = await fetchVisibleMatches(spotsToFetch);
  }

  // Sort by match count (most tokens first), then ranking, then name
  matches.sort((a, b) => {
    if (a.matchCount !== b.matchCount) return b.matchCount - a.matchCount;
    if (a.ranking !== b.ranking) return b.ranking - a.ranking;
    return String(a.name).localeCompare(String(b.name));
  });

  const normalize = (s) => {
    const createdAt = formatDateToISO(s.createdAt) || s.createdAt || null;
    const updatedAt = formatDateToISO(s.updatedAt) || s.updatedAt || null;
    const rest = {...s};
    delete rest.matchCount;
    return {...rest, createdAt, updatedAt};
  };

  const spots = matches.slice(0, maxResults).map(normalize);
  return {success: true, spots};
}

/**
 * Shared search-by-title logic for events autocomplete.
 * @param {Object} params - Params object.
 * @param {string} params.query - Search query.
 * @param {number=} params.limit - Max results (default 20).
 * @return {Promise<Object>}
 */
async function executeSearchEventsByTitle(params) {
  const {query, limit = 20} = params || {};
  if (!query || typeof query !== "string") {
    return {success: false, error: "query is required"};
  }

  const tokens = getSearchQueryTokens(query);
  if (tokens.length === 0) {
    return {success: true, events: []};
  }

  const parsedLimit = Number(limit);
  const maxResults = Number.isFinite(parsedLimit) ?
    Math.max(1, Math.min(Math.floor(parsedLimit), 100)) :
    20;

  const eventIdToMatchCount = new Map();
  for (const token of tokens) {
    const queryEnd = token + "\uf8ff";
    const termsSnapshot = await db.collection("eventSearchTerms")
        .where("term", ">=", token)
        .where("term", "<", queryEnd)
        .limit(200)
        .get();
    termsSnapshot.docs.forEach((doc) => {
      const eventId = doc.data().eventId;
      if (!eventId) return;
      const prev = eventIdToMatchCount.get(eventId) || 0;
      eventIdToMatchCount.set(eventId, prev + 1);
    });
  }

  let eventIds;
  const eventsWithAll = [...eventIdToMatchCount.entries()]
      .filter(([, count]) => count === tokens.length)
      .map(([id]) => id);
  if (eventsWithAll.length > 0) {
    eventIds = eventsWithAll;
  } else {
    eventIds = [...eventIdToMatchCount.entries()]
        .sort((a, b) => b[1] - a[1])
        .map(([id]) => id);
  }

  if (eventIds.length === 0) {
    return {success: true, events: []};
  }

  const eventsToFetch = eventIds.slice(0, 80);
  const eventRefs = eventsToFetch.map((id) => db.collection("events").doc(id));
  const eventDocs = await db.getAll(...eventRefs);
  const matches = [];
  eventDocs.forEach((doc) => {
    if (!doc.exists) return;
    const data = doc.data();
    if (data.duplicateOf) return;
    if (isEventPast(data)) return;
    const title = typeof data.title === "string" ? data.title.trim() : "";
    if (!title) return;
    const city = typeof data.city === "string" ? data.city.trim() : null;
    const countryCode = typeof data.countryCode === "string" ?
      data.countryCode.trim().toUpperCase() :
      null;
    const startAtDate = data.startAt &&
      typeof data.startAt.toDate === "function" ?
      data.startAt.toDate() :
      null;
    const startAt = formatDateToISO(data.startAt) || null;
    const endAt = formatDateToISO(data.endAt) || null;
    const timeZone = typeof data.timeZone === "string" && data.timeZone.trim() ?
      data.timeZone.trim() :
      null;
    matches.push({
      id: doc.id,
      title,
      city,
      countryCode,
      startAt,
      endAt,
      isDateOnly: data.isDateOnly === true,
      timeZone,
      startAtMillis: startAtDate ? startAtDate.getTime() : Number.MAX_SAFE_INTEGER,
      matchCount: eventIdToMatchCount.get(doc.id) || 0,
    });
  });

  matches.sort((a, b) => {
    if (a.matchCount !== b.matchCount) return b.matchCount - a.matchCount;
    if (a.startAtMillis !== b.startAtMillis) return a.startAtMillis - b.startAtMillis;
    return String(a.title).localeCompare(String(b.title));
  });

  const events = matches.slice(0, maxResults).map((event) => ({
    id: event.id,
    title: event.title,
    city: event.city,
    countryCode: event.countryCode,
    startAt: event.startAt,
    endAt: event.endAt,
    isDateOnly: event.isDateOnly,
    timeZone: event.timeZone,
  }));
  return {success: true, events};
}

// Spot title search for Explore autocomplete.
// Multi-word: query each token, intersect results. Rank by match count, then spot ranking.
exports.searchSpotsByTitle = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 10},
    async (request) => {
      try {
        if (request.data?.warmup === true) {
          return {success: true, spots: []};
        }
        const result = await executeSearchSpotsByTitle(request.data || {});
        if (!result.success) return {success: false, error: result.error};
        // Flutter autocomplete needs reduced shape
        const spots = (result.spots || []).map((s) => ({
          id: s.id,
          name: s.name,
          address: s.address,
          city: s.city,
          countryCode: s.countryCode,
          latitude: s.latitude,
          longitude: s.longitude,
        }));
        return {success: true, spots};
      } catch (error) {
        console.error("Error in searchSpotsByTitle:", error);
        return {success: false, error: error.message};
      }
    },
);

// Event title + city search for Explore autocomplete.
exports.searchEventsByTitle = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 10},
    async (request) => {
      try {
        if (request.data?.warmup === true) {
          return {success: true, events: []};
        }
        const result = await executeSearchEventsByTitle(request.data || {});
        if (!result.success) return {success: false, error: result.error};
        return {success: true, events: result.events || []};
      } catch (error) {
        console.error("Error in searchEventsByTitle:", error);
        return {success: false, error: error.message};
      }
    },
);

// Places Autocomplete (addresses, cities, countries)
exports.placesAutocomplete = onCall(
    {region: "europe-west1", secrets: ["GOOGLE_MAPS_API_KEY"]},
    async (request) => {
      assertPlacesAppCheck(request, "placesAutocomplete");
      try {
        const {
          input,
          sessionToken,
          location,
          radiusMeters,
          types = "geocode",
          language,
          warmup,
        } = request.data || {};

        if (warmup === true) {
          return {success: true, suggestions: []};
        }

        if (!input || typeof input !== "string") {
          throw new Error("input is required");
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        // Build Places Autocomplete URL
        const params = new URLSearchParams();
        params.append("input", input);
        params.append("key", apiKey);
        if (sessionToken) params.append("sessiontoken", sessionToken);
        if (types) params.append("types", types); // geocode to bias addresses
        if (language) params.append("language", language);
        if (
          location &&
        typeof location.lat === "number" &&
        typeof location.lng === "number"
        ) {
          params.append("location", `${location.lat},${location.lng}`);
          if (typeof radiusMeters === "number") {
            params.append("radius", String(radiusMeters));
          }
        }

        const url = `https://maps.googleapis.com/maps/api/place/autocomplete/json?${params.toString()}`;

        const response = await new Promise((resolve, reject) => {
          https
              .get(url, (res) => {
                let data = "";
                res.on("data", (chunk) => (data += chunk));
                res.on("end", () => {
                  try {
                    resolve(JSON.parse(data));
                  } catch (e) {
                    reject(e);
                  }
                });
              })
              .on("error", reject);
        });

        if (response.status === "OK" && Array.isArray(response.predictions)) {
          const suggestions = response.predictions.map((p) => ({
            description: p.description,
            placeId: p.place_id,
            types: p.types || [],
            matchedSubstrings: p.matched_substrings || [],
            structuredFormatting: p.structured_formatting || null,
          }));
          return {success: true, suggestions};
        }

        return {
          success: false,
          error: response.error_message || response.status || "No suggestions",
        };
      } catch (error) {
        console.error("Error in placesAutocomplete:", error);
        return {success: false, error: error.message};
      }
    },
);

// Place Details to get coordinates and formatted address
exports.placeDetails = onCall(
    {region: "europe-west1", secrets: ["GOOGLE_MAPS_API_KEY"]},
    async (request) => {
      assertPlacesAppCheck(request, "placeDetails");
      try {
        const {placeId, sessionToken, language} = request.data || {};
        if (!placeId) {
          throw new Error("placeId is required");
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        const params = new URLSearchParams();
        params.append("place_id", placeId);
        params.append(
            "fields",
            "geometry,formatted_address,address_component,types",
        );
        params.append("key", apiKey);
        if (sessionToken) params.append("sessiontoken", sessionToken);
        if (language) params.append("language", language);

        const url = `https://maps.googleapis.com/maps/api/place/details/json?${params.toString()}`;

        const response = await new Promise((resolve, reject) => {
          https
              .get(url, (res) => {
                let data = "";
                res.on("data", (chunk) => (data += chunk));
                res.on("end", () => {
                  try {
                    resolve(JSON.parse(data));
                  } catch (e) {
                    reject(e);
                  }
                });
              })
              .on("error", reject);
        });

        if (response.status === "OK" && response.result) {
          const r = response.result;
          const loc = r.geometry && r.geometry.location;
          const viewport = r.geometry && r.geometry.viewport;
          let city = null;
          let countryCode = null;
          if (Array.isArray(r.address_components)) {
            const components = r.address_components;
            const countryComp = components.find(
                (c) => c.types && c.types.includes("country"),
            );
            if (countryComp && countryComp.short_name) {
              countryCode = countryComp.short_name;
            }
            const cityTypesPriority = [
              "locality",
              "postal_town",
              "administrative_area_level_2",
              "administrative_area_level_1",
            ];
            for (const t of cityTypesPriority) {
              const comp = components.find((c) => c.types && c.types.includes(t));
              if (comp && comp.long_name) {
                city = comp.long_name;
                break;
              }
            }
          }
          return {
            success: true,
            latitude: loc && loc.lat,
            longitude: loc && loc.lng,
            formattedAddress: r.formatted_address || null,
            city,
            countryCode,
            viewport,
            types: r.types || [],
          };
        }

        return {
          success: false,
          error: response.error_message || response.status || "No details found",
        };
      } catch (error) {
        console.error("Error in placeDetails:", error);
        return {success: false, error: error.message};
      }
    },
);

// Resolve a country/city page query (e.g. "Amsterdam, Netherlands") to map
// coordinates. Each query is geocoded once and then served from Firestore, so
// crawlers rendering every country/city page cost nothing after the first
// visit. Returns the same fields as placeDetails.
exports.resolveLocationQuery = onCall(
    {region: "europe-west1", secrets: ["GOOGLE_MAPS_API_KEY"]},
    async (request) => {
      assertPlacesAppCheck(request, "resolveLocationQuery");
      try {
        const {query, language: rawLanguage} = request.data || {};
        const normalizedQuery = normalizeLocationQuery(query);
        if (!normalizedQuery) {
          return {success: false, error: "query is required"};
        }
        const language = normalizeLanguage(rawLanguage);
        const cacheRef = db
            .collection(LOCATION_QUERY_CACHE_COLLECTION)
            .doc(locationQueryCacheId(normalizedQuery, language));

        const cached = await cacheRef.get();
        const nowMs = Date.now();
        if (cached.exists && isCachedLocationUsable(cached.data(), nowMs)) {
          const entry = cached.data();
          if (entry.status === "ok") {
            return {success: true, cached: true, ...entry.details};
          }
          return {success: false, cached: true, error: "Location not found"};
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        const url = buildGeocodeQueryUrl(normalizedQuery, apiKey, language);
        const response = await new Promise((resolve, reject) => {
          https
              .get(url, (res) => {
                let data = "";
                res.on("data", (chunk) => (data += chunk));
                res.on("end", () => {
                  try {
                    resolve(JSON.parse(data));
                  } catch (e) {
                    reject(e);
                  }
                });
              })
              .on("error", reject);
        });

        const parsed = parseGeocodeQueryResponse(response);
        if (parsed.status === "error") {
          logger.warn("resolveLocationQuery.geocodeError", {
            query: normalizedQuery,
            error: parsed.error,
          });
          return {success: false, error: parsed.error};
        }

        await cacheRef.set({
          query: normalizedQuery,
          language,
          status: parsed.status,
          details: parsed.details,
          checkedAtMs: nowMs,
          updatedAt: FieldValue.serverTimestamp(),
        });

        if (parsed.status === "ok") {
          return {success: true, cached: false, ...parsed.details};
        }
        return {success: false, cached: false, error: "Location not found"};
      } catch (error) {
        console.error("Error in resolveLocationQuery:", error);
        return {success: false, error: error.message};
      }
    },
);

// Forward-geocode an address string to coordinates and address metadata.
exports.reverseGeocodeAddress = onCall(
    {region: "europe-west1", secrets: ["GOOGLE_MAPS_API_KEY"]},
    async (request) => {
      assertPlacesAppCheck(request, "reverseGeocodeAddress");
      try {
        const {address} = request.data;

        if (!address) {
          throw new Error("address is required");
        }

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }

        const result = await reverseGeocodeAddress(address, apiKey);
        if (result.success) {
          return {
            success: true,
            latitude: result.latitude,
            longitude: result.longitude,
            address: result.formattedAddress,
            city: result.city,
            countryCode: result.countryCode,
          };
        }
        return {
          success: false,
          error: result.error || "No coordinates found for address",
        };
      } catch (error) {
        console.error("Error reverse geocoding address:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

// Function to cleanup unused images by moving them to trash (admin only)
exports.cleanupUnusedImages = onCall(
    {region: "europe-west1", memory: "2GiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);

        console.log("Starting unused images cleanup");

        // Get all spots to find which images are currently in use
        const spotsSnapshot = await db.collection("spots").get();
        const usedImageUrls = new Set();
        const usedImageBaseNames = new Set(); // Track base names for resized image matching

        spotsSnapshot.forEach((doc) => {
          const spotData = doc.data();
          if (spotData.imageUrls && Array.isArray(spotData.imageUrls)) {
            spotData.imageUrls.forEach((url) => {
              try {
                const filename = extractFilename(url);
                if (filename) {
                  usedImageUrls.add(filename);
                  // Extract base name for resized image matching
                  // Remove extension to get base name (e.g., "image_123_hash_0" from "image_123_hash_0.jpg")
                  const baseName = filename.replace(/\.[^/.]+$/, "");
                  usedImageBaseNames.add(baseName);
                }
              } catch (urlError) {
                console.warn(`Failed to parse URL: ${url}`, urlError);
              }
            });
          }
        });

        console.log(`Found ${usedImageUrls.size} images currently in use`);

        // Helper function to check if a file is a resized version of a used image
        const isResizedVersionOfUsedImage = (fileName) => {
          // Check if file is in resized folder
          if (!fileName.startsWith("spots/resized/")) {
            return false;
          }

          // Extract the resized filename (remove "spots/resized/" prefix)
          const resizedFileName = fileName.replace("spots/resized/", "");

          // Remove extension and size suffix to get base name
          // Firebase Storage Resize extension creates files like: "baseName_1200x630.webp"
          const baseName = resizedFileName.replace(/_\d+x\d+\.webp$/, "");

          return usedImageBaseNames.has(baseName);
        };

        // Ensure trash folder exists by creating a placeholder if needed
        const trashFolderExists = await bucket
            .file("spots/trash/.gitkeep")
            .exists();
        if (!trashFolderExists[0]) {
          console.log("Creating trash folder...");
          await bucket.file("spots/trash/.gitkeep").save("", {
            metadata: {
              contentType: "text/plain",
            },
          });
          console.log("Trash folder created");
        }

        let movedCount = 0;
        let skippedCount = 0;
        let totalFiles = 0;
        const movedFiles = [];
        const BATCH_SIZE = 100; // Process files in batches
        const LOG_INTERVAL = 1000; // Log progress every N files

        // Helper function to process a batch of files
        const processBatch = async (
            files,
            usedImageUrls,
            isResizedVersionOfUsedImage,
        ) => {
          let batchMovedCount = 0;
          let batchSkippedCount = 0;
          const batchMovedFiles = [];

          for (const file of files) {
            const fileName = file.name;
            const fileNameOnly = fileName.split("/").pop();

            // Skip if file is currently in use (original image)
            if (usedImageUrls.has(fileNameOnly)) {
              batchSkippedCount++;
              continue;
            }

            // Skip if file is a resized version of a used image
            if (isResizedVersionOfUsedImage(fileName)) {
              batchSkippedCount++;
              continue;
            }

            // Skip if already in trash folder
            if (fileName.startsWith("spots/trash/")) {
              batchSkippedCount++;
              continue;
            }

            try {
              // Determine trash path based on file location
              let trashFileName;
              if (fileName.startsWith("spots/resized/")) {
                // Keep resized folder structure in trash
                trashFileName = `spots/trash/resized/${fileNameOnly}`;
              } else {
                // Original images go directly to trash root
                trashFileName = `spots/trash/${fileNameOnly}`;
              }

              // Copy to trash location
              await file.copy(trashFileName);

              // Delete original file
              await file.delete();

              batchMovedCount++;
              batchMovedFiles.push(fileName);
            } catch (moveError) {
              console.error(`Failed to move file ${fileName} to trash:`, moveError);
            }
          }

          return {batchMovedCount, batchSkippedCount, batchMovedFiles};
        };

        // Process files using streaming to avoid loading all into memory
        return new Promise((resolve, reject) => {
          const fileStream = bucket.getFilesStream({
            prefix: "spots/",
          });

          let batch = [];
          let processedInBatch = 0;
          let isProcessing = false;

          fileStream
              .on("data", (file) => {
                totalFiles++;
                batch.push(file);

                // Process batch when it reaches BATCH_SIZE (only if not already processing)
                if (batch.length >= BATCH_SIZE && !isProcessing) {
                  fileStream.pause(); // Pause the stream while processing
                  isProcessing = true;

                  const currentBatch = batch;
                  batch = [];

                  processBatch(
                      currentBatch,
                      usedImageUrls,
                      isResizedVersionOfUsedImage,
                  )
                      .then((result) => {
                        movedCount += result.batchMovedCount;
                        skippedCount += result.batchSkippedCount;
                        movedFiles.push(...result.batchMovedFiles);
                        processedInBatch += currentBatch.length;

                        // Log progress periodically
                        if (processedInBatch % LOG_INTERVAL === 0) {
                          console.log(
                              `Processed ${processedInBatch} files. ` +
                              `Moved: ${movedCount}, Skipped: ${skippedCount}`,
                          );
                        }

                        isProcessing = false;
                        fileStream.resume(); // Resume the stream
                      })
                      .catch((error) => {
                        fileStream.destroy();
                        reject(error);
                      });
                }
              })
              .on("end", async () => {
                // Wait for any ongoing batch processing to complete
                while (isProcessing) {
                  await new Promise((r) => setTimeout(r, 100));
                }

                // Process remaining files in the batch
                if (batch.length > 0) {
                  try {
                    const result = await processBatch(
                        batch,
                        usedImageUrls,
                        isResizedVersionOfUsedImage,
                    );
                    movedCount += result.batchMovedCount;
                    skippedCount += result.batchSkippedCount;
                    movedFiles.push(...result.batchMovedFiles);
                  } catch (error) {
                    reject(error);
                    return;
                  }
                }

                const result = {
                  success: true,
                  movedCount,
                  skippedCount,
                  totalFiles,
                  movedFiles: movedFiles.slice(0, 10), // Limit to first 10 for response size
                  message:
                  `Cleanup completed. Moved ${movedCount} unused images ` +
                  `(including resized versions) to trash, skipped ${skippedCount} files.`,
                };

                console.log("Unused images cleanup completed:", result);
                resolve(result);
              })
              .on("error", (error) => {
                console.error("Error streaming files:", error);
                reject(error);
              });
        });
      } catch (error) {
        console.error("Error during unused images cleanup:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

/**
 * Scans outgoing links on current/upcoming events and spot lists.
 * Resumable: phase (events|spotLists), lastDocId, urlStatusCache from client.
 * Rate-limited HTTP HEAD/GET checks with delay between requests. Admin only.
 */
exports.findBrokenOutgoingLinks = onCall(
    {
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 540,
    },
    async (request) => {
      try {
        await ensureAdmin(request);

        const SCAN_PAGE_SIZE = 50;
        const CHECKS_PER_INVOCATION = 16;
        const DELAY_BETWEEN_CHECKS_MS = 350;

        const rawPhase = request.data && request.data.phase;
        const phase = rawPhase === "spotLists" ? "spotLists" : "events";

        const rawLastDocId = request.data && request.data.lastDocId;
        let lastCompletedDocId =
          typeof rawLastDocId === "string" && rawLastDocId.trim() ?
            rawLastDocId.trim() :
            null;

        const rawCache =
          request.data && request.data.urlStatusCache;
        const urlStatusCache =
          rawCache && typeof rawCache === "object" && !Array.isArray(rawCache) ?
            {...rawCache} :
            {};

        const batchFindings = [];
        let docsScanned = 0;
        let docsWithLinks = 0;
        let httpChecks = 0;
        let urlsSkippedCached = 0;
        let hasMore = true;
        let stopForBudget = false;
        let rateLimited = false;
        const now = new Date();

        const collectionName =
          phase === "spotLists" ? "spotLists" : "events";

        const getCachedStatus = (urlKey) => {
          const entry = urlStatusCache[urlKey];
          return typeof entry === "string" ? entry : null;
        };

        const setCachedStatus = (urlKey, status) => {
          urlStatusCache[urlKey] = status;
        };

        const appendFinding = (link, checkResult, status) => {
          if (status !== "broken" && status !== "invalid" &&
              status !== "unknown") {
            return;
          }
          batchFindings.push({
            entityType: link.entityType,
            entityId: link.entityId,
            entityName: link.entityName,
            field: link.field,
            rawUrl: link.rawUrl,
            normalizedUrl: checkResult && checkResult.normalizedUrl ?
              checkResult.normalizedUrl :
              null,
            status,
            reason: checkResult && checkResult.reason ? checkResult.reason : status,
            statusCode: checkResult && checkResult.statusCode ?
              checkResult.statusCode :
              null,
          });
        };

        const recordCachedLink = (link, urlKey) => {
          const status = getCachedStatus(urlKey);
          if (!status) return;
          urlsSkippedCached += 1;
          if (status === "broken" || status === "invalid" ||
              status === "unknown") {
            appendFinding(link, {normalizedUrl: urlKey}, status);
          }
        };

        while (hasMore && !stopForBudget && !rateLimited) {
          let query = db.collection(collectionName)
              .orderBy(FieldPath.documentId())
              .limit(SCAN_PAGE_SIZE);
          if (lastCompletedDocId) {
            const startDoc = await db.collection(collectionName)
                .doc(lastCompletedDocId)
                .get();
            if (!startDoc.exists) {
              throw new Error(`lastDocId not found: ${lastCompletedDocId}`);
            }
            query = query.startAfter(startDoc);
          }

          const snapshot = await query.get();
          if (snapshot.empty) {
            hasMore = false;
            break;
          }

          for (const doc of snapshot.docs) {
            docsScanned += 1;
            const data = doc.data() || {};

            if (phase === "events") {
              if (typeof data.duplicateOf === "string" &&
                  data.duplicateOf.trim()) {
                lastCompletedDocId = doc.id;
                continue;
              }
              if (!eventIsCurrentOrUpcoming(data, now)) {
                lastCompletedDocId = doc.id;
                continue;
              }
            }

            const links = phase === "events" ?
              collectEventOutgoingLinks(doc.id, data) :
              collectSpotListOutgoingLinks(doc.id, data);

            if (links.length === 0) {
              lastCompletedDocId = doc.id;
              continue;
            }

            docsWithLinks += 1;

            for (const link of links) {
              const urlKey = normalizeHttpUrl(link.rawUrl) || link.rawUrl;
              const cached = getCachedStatus(urlKey);
              if (cached) {
                recordCachedLink(link, urlKey);
                continue;
              }

              if (httpChecks >= CHECKS_PER_INVOCATION) {
                stopForBudget = true;
                hasMore = true;
                break;
              }

              if (!normalizeHttpUrl(link.rawUrl)) {
                setCachedStatus(urlKey, "invalid");
                appendFinding(link, {
                  normalizedUrl: null,
                  reason: "invalid_url",
                  statusCode: 0,
                }, "invalid");
                continue;
              }

              const checkResult = await checkHttpUrlReachable(link.rawUrl);
              httpChecks += 1;
              const status = cacheStatusFromCheckResult(checkResult);
              setCachedStatus(urlKey, status);

              if (checkResult.rateLimited) {
                rateLimited = true;
                hasMore = true;
                stopForBudget = true;
                break;
              }

              appendFinding(link, checkResult, status);

              if (httpChecks < CHECKS_PER_INVOCATION &&
                  !stopForBudget && !rateLimited) {
                await httpLinkCheckSleep(DELAY_BETWEEN_CHECKS_MS);
              }
            }

            if (!stopForBudget && !rateLimited) {
              lastCompletedDocId = doc.id;
            }

            if (stopForBudget || rateLimited) {
              break;
            }
          }

          if (!stopForBudget && !rateLimited) {
            hasMore = snapshot.size === SCAN_PAGE_SIZE;
          }
        }

        const phaseComplete = !hasMore && !stopForBudget && !rateLimited;

        return {
          success: true,
          phase,
          phaseComplete,
          hasMore: Boolean(hasMore && !phaseComplete),
          lastDocId: lastCompletedDocId,
          rateLimited,
          urlStatusCache,
          findings: batchFindings,
          stats: {
            docsScanned,
            docsWithLinks,
            httpChecks,
            urlsSkippedCached,
            findingsInBatch: batchFindings.length,
          },
          message: rateLimited ?
            "Remote host rate-limited this batch; wait and run again" :
            stopForBudget ?
              "Batch complete; more documents or URLs remain" :
              `Outgoing link scan complete for ${phase}`,
        };
      } catch (error) {
        console.error("Error in findBrokenOutgoingLinks:", error);
        throw new Error(
            `Failed to find broken outgoing links: ${error.message}`,
        );
      }
    },
);


// Function to find missing images and provide upload URLs (admin only)
exports.findMissingImages = onCall(
    {region: "europe-west1", memory: "2GiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);

        console.log("Starting missing images check");

        // Get all spots to find which images are referenced
        // Build a map of filename -> array of spots that reference it
        // This avoids the nested loop later
        const spotsSnapshot = await db.collection("spots").get();
        const filenameToSpots = new Map(); // filename -> [{spotId, spotName, imageUrl}]

        spotsSnapshot.forEach((doc) => {
          const spotData = doc.data();
          if (spotData.imageUrls && Array.isArray(spotData.imageUrls)) {
            spotData.imageUrls.forEach((url) => {
              const filename = extractFilename(url);
              if (filename) {
                if (!filenameToSpots.has(filename)) {
                  filenameToSpots.set(filename, []);
                }
                filenameToSpots.get(filename).push({
                  spotId: doc.id,
                  spotName: spotData.name || "Unnamed Spot",
                  imageUrl: url,
                });
              }
            });
          }
        });

        console.log(`Found ${filenameToSpots.size} referenced images`);

        // List all files in the spots folder
        const [files] = await bucket.getFiles({
          prefix: "spots/",
        });

        console.log(`Found ${files.length} total files in storage`);

        // Create a set of existing filenames
        const existingFiles = new Set();
        files.forEach((file) => {
          const fileName = file.name;
          const fileNameOnly = fileName.split("/").pop();
          existingFiles.add(fileNameOnly);
        });

        // Find missing images and build result in one pass
        const missingImagesWithSpots = [];
        filenameToSpots.forEach((spots, filename) => {
          if (!existingFiles.has(filename)) {
            missingImagesWithSpots.push({
              filename: filename,
              spots: spots,
            });
          }
        });

        const result = {
          success: true,
          totalReferencedImages: filenameToSpots.size,
          totalExistingFiles: existingFiles.size,
          missingImagesCount: missingImagesWithSpots.length,
          missingImages: missingImagesWithSpots,
          message: `Found ${missingImagesWithSpots.length} missing images referenced by ${spotsSnapshot.size} spots`,
        };

        console.log("Missing images check completed:", result);
        return result;
      } catch (error) {
        console.error("Error during missing images check:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

// Function to upload replacement image (admin only)
exports.uploadReplacementImage = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 60},
    async (request) => {
      try {
        await ensureAdmin(request);

        const {filename, imageData, contentType = "image/jpeg"} = request.data;

        if (!filename || !imageData) {
          throw new Error("filename and imageData are required");
        }

        console.log(`Uploading replacement image: ${filename}`);

        // Convert base64 to buffer
        const imageBuffer = Buffer.from(imageData, "base64");

        // Upload to Firebase Storage
        const fileName = `spots/${filename}`;
        const file = bucket.file(fileName);

        await file.save(imageBuffer, {
          metadata: {
            contentType: contentType,
            cacheControl: "public, max-age=31536000",
          },
        });

        // Make file publicly accessible
        await file.makePublic();

        // Get public URL
        const publicUrl = `https://storage.googleapis.com/${bucket.name}/${fileName}`;

        console.log(`Successfully uploaded replacement image: ${filename}`);

        return {
          success: true,
          filename: filename,
          publicUrl: publicUrl,
          message: `Successfully uploaded replacement image: ${filename}`,
        };
      } catch (error) {
        console.error("Error uploading replacement image:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

/**
 * Downloads YouTube thumbnails for newly added video IDs and stores them as
 * spot photos (same Storage path as import). Moderator or admin only.
 */
exports.fetchYoutubeThumbnails = onCall(
    // Sharp + Admin SDK cold start exceeds 512MiB on single thumbnail uploads.
    {region: "europe-west1", memory: "1GiB", timeoutSeconds: 120},
    async (request) => {
      try {
        await ensureModerator(request);
        const {videoIds, spotName} = request.data || {};
        if (!Array.isArray(videoIds) || videoIds.length === 0) {
          return {success: true, thumbnails: []};
        }

        const name = typeof spotName === "string" && spotName.trim() ?
          spotName.trim() :
          "spot";
        const uniqueIds = [];
        const seen = new Set();
        for (const raw of videoIds) {
          const id = typeof raw === "string" ? raw.trim() : "";
          if (!isPlausibleYoutubeVideoId(id) || seen.has(id)) continue;
          seen.add(id);
          uniqueIds.push(id);
          if (uniqueIds.length >= 20) break;
        }

        const thumbnails = [];
        for (let i = 0; i < uniqueIds.length; i++) {
          const videoId = uniqueIds[i];
          const result = await downloadAndUploadYoutubeThumbnail(
              videoId,
              name,
              i,
          );
          if (result && result.url) {
            thumbnails.push({videoId, url: result.url});
          }
        }
        return {success: true, thumbnails};
      } catch (error) {
        console.error("Error fetching YouTube thumbnails:", error);
        return {
          success: false,
          error: error.message,
          thumbnails: [],
        };
      }
    },
);

/**
 * Resolves YouTube oEmbed title + channel for video IDs.
 * Moderator or admin only. Used when links are added/approved.
 */
exports.fetchYoutubeVideoMeta = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 120},
    async (request) => {
      try {
        await ensureModerator(request);
        const {videoIds} = request.data || {};
        if (!Array.isArray(videoIds) || videoIds.length === 0) {
          return {success: true, videos: []};
        }
        const videos = await fetchYoutubeVideoOembedMetaBatch(videoIds, {
          delayMs: 150,
          limit: 20,
        });
        return {success: true, videos};
      } catch (error) {
        console.error("Error fetching YouTube video meta:", error);
        return {
          success: false,
          error: error.message,
          videos: [],
        };
      }
    },
);

/**
 * Backfills youtubeVideoMeta on spots that have youtubeVideoIds missing titles.
 * Resumable via lastDocId (last *fully* processed spot; next call uses
 * startAfter). Admin only.
 */
exports.backfillYoutubeVideoMeta = onCall(
    {
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 540,
    },
    async (request) => {
      try {
        await ensureAdmin(request);

        const SCAN_PAGE_SIZE = 40;
        const CHECKS_PER_INVOCATION = 18;
        const DELAY_BETWEEN_CHECKS_MS = 250;

        const rawLastDocId = request.data && request.data.lastDocId;
        let lastCompletedDocId =
          typeof rawLastDocId === "string" && rawLastDocId.trim() ?
            rawLastDocId.trim() :
            null;

        let spotsScanned = 0;
        let spotsUpdated = 0;
        let videosResolved = 0;
        let oembedChecks = 0;
        let hasMore = true;
        let stopForBudget = false;
        const rateLimited = false;

        while (hasMore && !stopForBudget && !rateLimited) {
          let query = db.collection("spots")
              .orderBy(FieldPath.documentId())
              .limit(SCAN_PAGE_SIZE);
          if (lastCompletedDocId) {
            const startDoc = await db.collection("spots")
                .doc(lastCompletedDocId)
                .get();
            if (!startDoc.exists) {
              throw new Error(`lastDocId not found: ${lastCompletedDocId}`);
            }
            query = query.startAfter(startDoc);
          }
          const snap = await query.get();
          if (snap.empty) {
            hasMore = false;
            break;
          }

          for (const doc of snap.docs) {
            spotsScanned += 1;
            const data = doc.data() || {};
            const rawIds = Array.isArray(data.youtubeVideoIds) ?
              data.youtubeVideoIds :
              [];
            const ids = [];
            const seen = new Set();
            for (const raw of rawIds) {
              const id = normalizeYoutubeVideoId(
                  typeof raw === "string" ? raw : String(raw || ""),
              );
              if (!id || seen.has(id)) continue;
              seen.add(id);
              ids.push(id);
            }
            if (ids.length === 0) {
              lastCompletedDocId = doc.id;
              continue;
            }

            const existingMeta =
              data.youtubeVideoMeta &&
              typeof data.youtubeVideoMeta === "object" &&
              !Array.isArray(data.youtubeVideoMeta) ?
                {...data.youtubeVideoMeta} :
                {};

            const needing = ids.filter((id) => {
              const entry = existingMeta[id];
              const title = entry && typeof entry.title === "string" ?
                entry.title.trim() :
                "";
              return !title;
            });

            // Defer this spot when the remaining oEmbed budget cannot cover
            // every missing title (always process at least one check).
            if (
              needing.length > 0 &&
              oembedChecks > 0 &&
              oembedChecks + needing.length > CHECKS_PER_INVOCATION
            ) {
              stopForBudget = true;
              hasMore = true;
              break;
            }

            // Always prune stale keys even when nothing to fetch.
            let changed = false;
            const nextMeta = {};
            for (const id of ids) {
              if (existingMeta[id]) {
                nextMeta[id] = existingMeta[id];
              }
            }
            if (Object.keys(existingMeta).length !==
                Object.keys(nextMeta).length) {
              changed = true;
            }

            let spotFullyResolved = true;
            for (const videoId of needing) {
              if (oembedChecks >= CHECKS_PER_INVOCATION) {
                stopForBudget = true;
                spotFullyResolved = false;
                hasMore = true;
                break;
              }
              if (oembedChecks > 0) {
                await youtubeAvailabilitySleep(DELAY_BETWEEN_CHECKS_MS);
              }
              oembedChecks += 1;
              const batch = await fetchYoutubeVideoOembedMetaBatch(
                  [videoId],
                  {delayMs: 0, limit: 1},
              );
              if (batch.length === 1 && batch[0].title) {
                nextMeta[videoId] = {
                  title: batch[0].title,
                  channelTitle: batch[0].channelTitle || "",
                };
                videosResolved += 1;
                changed = true;
              }
            }

            if (changed) {
              await doc.ref.update({
                youtubeVideoMeta: nextMeta,
              });
              spotsUpdated += 1;
            }

            // Only advance the resume cursor past spots that finished every
            // missing title; otherwise the next batch re-includes this spot.
            if (spotFullyResolved) {
              lastCompletedDocId = doc.id;
            }

            if (stopForBudget) break;
          }

          if (!stopForBudget) {
            hasMore = snap.size === SCAN_PAGE_SIZE;
          }
        }

        return {
          success: true,
          spotsScanned,
          spotsUpdated,
          videosResolved,
          oembedChecks,
          hasMore: hasMore || stopForBudget,
          lastDocId: lastCompletedDocId,
          rateLimited,
        };
      } catch (error) {
        console.error("Error backfilling YouTube video meta:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

// Upload one event image (admin only; uses Admin SDK to avoid client Storage rules)
exports.uploadEventImage = onCall(
    {region: "europe-west1", memory: "256MiB", timeoutSeconds: 60},
    async (request) => {
      try {
        await ensureAdmin(request);

        const {imageData, contentType = "image/jpeg", index = 0} = request.data;
        if (!imageData) {
          throw new Error("imageData is required");
        }

        const extByType = {
          "image/jpeg": ".jpg",
          "image/png": ".png",
          "image/gif": ".gif",
          "image/webp": ".webp",
        };
        const ext = extByType[contentType] || ".jpg";
        const imageBuffer = Buffer.from(imageData, "base64");
        const fileName = `events/${Date.now()}_event_image_${index}${ext}`;
        const file = bucket.file(fileName);

        await file.save(imageBuffer, {
          metadata: {
            contentType,
            cacheControl: "public, max-age=31536000",
          },
        });
        await file.makePublic();

        const imageUrl =
          `https://storage.googleapis.com/${bucket.name}/${fileName}`;
        return {success: true, imageUrl};
      } catch (error) {
        console.error("Error uploading event image:", error);
        return {success: false, error: error.message};
      }
    },
);

// Inventory-based classification of spot/event images (admin only).
// Lists resized/ prefixes once; returns none / only630 / has1200 summary.
exports.classifyResizedImages = onCall(
    {region: "europe-west1", memory: "1GiB", timeoutSeconds: 180},
    async (request) => {
      try {
        await ensureAdmin(request);

        const sets = await buildResizedBasenameSets(bucket);

        const [spotsSnapshot, eventsSnapshot] = await Promise.all([
          db.collection("spots").select("imageUrls", "name", "city", "countryCode").get(),
          db.collection("events").select("imageUrls", "title", "name", "city", "countryCode").get(),
        ]);

        const spotDocs = spotsSnapshot.docs.map((doc) => {
          const data = doc.data() || {};
          return {
            id: doc.id,
            name: data.name || "",
            city: data.city || "",
            countryCode: data.countryCode || "",
            imageUrls: data.imageUrls || [],
          };
        });
        const eventDocs = eventsSnapshot.docs.map((doc) => {
          const data = doc.data() || {};
          return {
            id: doc.id,
            name: data.title || data.name || "",
            city: data.city || "",
            countryCode: data.countryCode || "",
            imageUrls: data.imageUrls || [],
          };
        });

        const report = buildClassificationReport({sets, spotDocs, eventDocs});
        return {
          success: true,
          ...report,
        };
      } catch (error) {
        console.error("Error classifying resized images:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

// Trigger storage-resize-images extension for one spot's images missing resized versions (admin only)
exports.triggerResizeForSpot = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 120},
    async (request) => {
      try {
        await ensureAdmin(request);

        const {spotId} = request.data || {};
        if (!spotId || typeof spotId !== "string") {
          throw new Error("spotId is required");
        }

        const doc = await db.collection("spots").doc(spotId).get();
        if (!doc.exists) {
          throw new Error("Spot not found");
        }

        const data = doc.data();
        const imageUrls = data.imageUrls || [];
        const spotName = data.name || "Unnamed";

        // Per-spot: also re-trigger when only 1200x630 exists (missing 1200x1200).
        const sets = await buildResizedBasenameSets(bucket);
        const toProcess = [];
        const seenPaths = new Set();
        for (const url of imageUrls) {
          if (!needs1200ResizeTrigger(url, sets)) continue;
          const classified = classifyImageUrl(url, sets);
          if (!classified) continue;
          if (seenPaths.has(classified.originalPath)) continue;
          seenPaths.add(classified.originalPath);
          toProcess.push({
            originalPath: classified.originalPath,
            resizedPath: classified.resizedPath,
          });
        }

        console.log(`Spot ${spotId}: ${toProcess.length} images missing 1200x1200`);

        const results = [];
        const VERIFY_DELAY_MS = 3000;

        for (let i = 0; i < toProcess.length; i++) {
          const item = toProcess[i];
          const file = bucket.file(item.originalPath);
          const result = {
            originalPath: item.originalPath,
            resizedPath: item.resizedPath,
            triggered: false,
            verified: false,
            error: null,
          };

          try {
            const [exists] = await file.exists();
            if (!exists) {
              result.error = "Original file not found";
              results.push(result);
              continue;
            }

            const [metadata] = await file.getMetadata();
            const contentType = getImageContentTypeForPath(
                item.originalPath,
                metadata?.contentType,
            );
            if (metadata?.contentType === "application/octet-stream") {
              console.log(`Fixing contentType for ${item.originalPath}: octet-stream -> ${contentType}`);
            }

            const [buffer] = await file.download();
            await file.save(buffer, {
              metadata: {contentType, cacheControl: "public, max-age=31536000"},
            });
            result.triggered = true;

            if (i < toProcess.length - 1) {
              await new Promise((r) => setTimeout(r, 500));
            }
          } catch (err) {
            result.error = err.message;
            console.error(`Trigger failed for ${item.originalPath}:`, err);
          }
          results.push(result);
        }

        if (toProcess.length > 0) {
          await new Promise((r) => setTimeout(r, VERIFY_DELAY_MS));
        }

        for (const r of results) {
          if (!r.triggered || r.error) continue;
          const item = toProcess.find((p) => p.originalPath === r.originalPath);
          if (item) {
            const [exists] = await bucket.file(item.resizedPath).exists();
            r.verified = exists;
          }
        }

        const triggered = results.filter((r) => r.triggered).length;
        const verified = results.filter((r) => r.verified).length;
        const failed = results.filter((r) => r.error).length;

        return {
          success: true,
          spotId,
          spotName,
          total: toProcess.length,
          triggered,
          verified,
          failed,
          results,
          message: `Triggered resize for ${triggered} images. Verified: ${verified} succeeded, ${failed} had errors.`,
        };
      } catch (error) {
        console.error("Error triggering resize for spot:", error);
        return {success: false, error: error.message};
      }
    },
);

// Trigger storage-resize-images extension for images missing resized versions (admin only)
// Re-uploads each image to the same path, which fires object.finalize and triggers the extension.
// Only status "none" (no 1200 and no 630) — does not bulk-trigger only630 inventory.
exports.triggerResizeForMissingImages = onCall(
    {region: "europe-west1", memory: "1GiB", timeoutSeconds: 540},
    async (request) => {
      try {
        await ensureAdmin(request);

        const sets = await buildResizedBasenameSets(bucket);

        const spotsSnapshot = await db.collection("spots")
            .select("imageUrls", "name")
            .get();

        const toProcess = []; // {originalPath, resizedPath, spotId, spotName}
        const seenPaths = new Set();

        for (const doc of spotsSnapshot.docs) {
          const data = doc.data() || {};
          const imageUrls = data.imageUrls || [];
          const spotName = data.name || "Unnamed";

          for (const url of imageUrls) {
            // Bulk: only status "none" (not the ~53k only630 backlog).
            if (!needsResizeTrigger(url, sets)) continue;
            const classified = classifyImageUrl(url, sets);
            if (!classified) continue;
            if (seenPaths.has(classified.originalPath)) continue;
            seenPaths.add(classified.originalPath);

            toProcess.push({
              originalPath: classified.originalPath,
              resizedPath: classified.resizedPath,
              spotId: doc.id,
              spotName,
            });
          }
        }

        console.log(`Found ${toProcess.length} images missing resized versions`);

        const results = [];
        const VERIFY_DELAY_MS = 3000; // Wait for extension to process

        for (let i = 0; i < toProcess.length; i++) {
          const item = toProcess[i];
          const file = bucket.file(item.originalPath);
          const result = {
            originalPath: item.originalPath,
            resizedPath: item.resizedPath,
            spotId: item.spotId,
            spotName: item.spotName,
            triggered: false,
            verified: false,
            error: null,
          };

          try {
            const [exists] = await file.exists();
            if (!exists) {
              result.error = "Original file not found";
              results.push(result);
              continue;
            }

            const [metadata] = await file.getMetadata();
            const contentType = getImageContentTypeForPath(
                item.originalPath,
                metadata?.contentType,
            );
            if (metadata?.contentType === "application/octet-stream") {
              console.log(`Fixing contentType for ${item.originalPath}: octet-stream -> ${contentType}`);
            }

            const [buffer] = await file.download();
            await file.save(buffer, {
              metadata: {
                contentType,
                cacheControl: "public, max-age=31536000",
              },
            });
            result.triggered = true;

            // Small delay between triggers to avoid overwhelming the extension
            if (i < toProcess.length - 1) {
              await new Promise((r) => setTimeout(r, 500));
            }
          } catch (err) {
            result.error = err.message;
            console.error(`Trigger failed for ${item.originalPath}:`, err);
          }
          results.push(result);
        }

        // Wait for extension to process, then verify
        if (toProcess.length > 0) {
          await new Promise((r) => setTimeout(r, VERIFY_DELAY_MS));
        }

        for (const r of results) {
          if (!r.triggered || r.error) continue;
          const item = toProcess.find((p) => p.originalPath === r.originalPath);
          if (item) {
            const [exists] = await bucket.file(item.resizedPath).exists();
            r.verified = exists;
          }
        }

        const triggered = results.filter((r) => r.triggered).length;
        const verified = results.filter((r) => r.verified).length;
        const failed = results.filter((r) => r.error).length;

        return {
          success: true,
          total: toProcess.length,
          triggered,
          verified,
          failed,
          results,
          message: `Triggered resize for ${triggered} images. Verified: ${verified} succeeded, ${failed} had errors.`,
        };
      } catch (error) {
        console.error("Error triggering resize for missing images:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

// Test function to check spots in database
exports.testSpotsCount = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const spotsSnapshot = await db.collection("spots").get();
    console.log(`Total spots in database: ${spotsSnapshot.size}`);

    // Count spots missing latitude/longitude (field doesn't exist or is null/undefined)
    const spotsMissingLatLng = spotsSnapshot.docs.filter((doc) => {
      const data = doc.data();
      return (
        !Object.prototype.hasOwnProperty.call(data, "latitude") ||
        data.latitude === null ||
        data.latitude === undefined ||
        !Object.prototype.hasOwnProperty.call(data, "longitude") ||
        data.longitude === null ||
        data.longitude === undefined
      );
    });
    console.log(
        `Spots missing latitude/longitude: ${spotsMissingLatLng.length}`,
    );

    // Check a few sample spots
    let sampleCount = 0;
    spotsSnapshot.forEach((doc) => {
      if (sampleCount < 3) {
        const data = doc.data();
        console.log(
            `Spot ${doc.id}: address="${data.address}", city="${data.city}", countryCode="${data.countryCode}", lat="${data.latitude}", lng="${data.longitude}"`,
        );
        sampleCount++;
      }
    });

    return {
      success: true,
      totalSpots: spotsSnapshot.size,
      missingLatLng: spotsMissingLatLng.length,
      message: `Found ${spotsSnapshot.size} total spots, ${spotsMissingLatLng.length} missing lat/lng`,
    };
  } catch (error) {
    console.error("Error testing spots count:", error);
    return {
      success: false,
      error: error.message,
    };
  }
});

// Function to find and log spots linked to non-existent spot sources (admin only)
exports.findOrphanedSpots = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 300},
    async (request) => {
      try {
        await ensureAdmin(request);

        console.log("Starting orphaned spots check...");

        // Get all spots that have a spotSource field
        const spotsSnapshot = await db
            .collection("spots")
            .where("spotSource", "!=", null)
            .get();

        console.log(`Found ${spotsSnapshot.size} spots with spotSource field`);

        // Get all sync source IDs
        const syncSourcesSnapshot = await db.collection("syncSources").get();
        const validSourceIds = new Set();

        syncSourcesSnapshot.forEach((doc) => {
          validSourceIds.add(doc.id);
        });

        console.log(`Found ${validSourceIds.size} valid sync sources`);

        // Find orphaned spots
        const orphanedSpots = [];
        let validSpotsCount = 0;

        spotsSnapshot.forEach((doc) => {
          const spotData = doc.data();
          const spotSource = spotData.spotSource;

          if (spotSource && !validSourceIds.has(spotSource)) {
            orphanedSpots.push({
              spotId: doc.id,
              spotName: spotData.name || "Unnamed Spot",
              spotSource: spotSource,
              latitude: spotData.latitude,
              longitude: spotData.longitude,
              address: spotData.address,
              city: spotData.city,
              countryCode: spotData.countryCode,
              createdAt: spotData.createdAt,
              updatedAt: spotData.updatedAt,
            });

            console.log(
                `ORPHANED SPOT: ${doc.id} - "${spotData.name || "Unnamed Spot"}" references non-existent source: ${spotSource}`,
            );
          } else {
            validSpotsCount++;
          }
        });

        const result = {
          success: true,
          totalSpotsWithSource: spotsSnapshot.size,
          validSpotsCount: validSpotsCount,
          orphanedSpotsCount: orphanedSpots.length,
          orphanedSpots: orphanedSpots,
          validSourceIds: Array.from(validSourceIds),
          message: `Found ${orphanedSpots.length} orphaned spots out of ${spotsSnapshot.size} spots with spotSource field`,
        };

        console.log("Orphaned spots check completed:", result);
        return result;
      } catch (error) {
        console.error("Error during orphaned spots check:", error);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

// What blocks deleting a spot, for the admin "Delete spot" dialog (counts
// only; see lib/spot-delete-check.js).
exports.getSpotDeleteBlockers = onCall(
    {region: "europe-west1"},
    async (request) => {
      await ensureAdmin(request);
      const spotId = request.data && request.data.spotId;
      if (typeof spotId !== "string" || !spotId.trim()) {
        throw new HttpsError("invalid-argument", "spotId is required");
      }
      const counts = await countSpotDeleteBlockers(db, spotId);
      return {success: true, counts};
    },
);

// Function to delete a spot (admin only)
exports.deleteSpot = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const {spotId} = request.data;

    if (!spotId) {
      throw new Error("spotId is required");
    }

    // Get spot data first to log what we're deleting
    const spotDoc = await db.collection("spots").doc(spotId).get();
    if (!spotDoc.exists) {
      throw new Error(`Spot with ID ${spotId} not found`);
    }

    const spotData = spotDoc.data();
    const spotName = spotData.name || "Unnamed Spot";

    // Delete the spot
    await db.collection("spots").doc(spotId).delete();

    console.log(`Admin deleted spot: ${spotName} (${spotId})`);

    const actor = await resolveAuditActor(db, request);
    await writeAuditLog(db, FieldValue, {
      action: "spotDelete",
      spotId,
      userId: actor.userId,
      userName: actor.userName,
      metadata: {
        spotName,
        via: "deleteSpot",
      },
    });

    return {
      success: true,
      message: `Spot "${spotName}" deleted successfully`,
      spotId: spotId,
    };
  } catch (error) {
    console.error("Error deleting spot:", error);
    throw new Error(`Failed to delete spot: ${error.message}`);
  }
});

// Function to delete multiple spots (admin only)
exports.deleteSpots = onCall(
    {region: "europe-west1", memory: "512MiB", timeoutSeconds: 300},
    async (request) => {
      try {
        await ensureAdmin(request);
        const {spotIds} = request.data;

        if (!Array.isArray(spotIds) || spotIds.length === 0) {
          throw new Error("spotIds array is required");
        }

        console.log(`Admin deleting ${spotIds.length} spots`);

        // Delete spots in batch
        const batch = db.batch();
        const deletedSpots = [];

        for (const spotId of spotIds) {
          const spotRef = db.collection("spots").doc(spotId);
          batch.delete(spotRef);
          deletedSpots.push(spotId);
        }

        await batch.commit();

        console.log(`Admin successfully deleted ${deletedSpots.length} spots`);

        const actor = await resolveAuditActor(db, request);
        for (const deletedSpotId of deletedSpots) {
          await writeAuditLog(db, FieldValue, {
            action: "spotDelete",
            spotId: deletedSpotId,
            userId: actor.userId,
            userName: actor.userName,
            metadata: {
              via: "deleteSpots",
              batchSize: deletedSpots.length,
            },
          });
        }

        return {
          success: true,
          message: `Successfully deleted ${deletedSpots.length} spots`,
          deletedCount: deletedSpots.length,
          deletedSpotIds: deletedSpots,
        };
      } catch (error) {
        console.error("Error deleting spots:", error);
        throw new Error(`Failed to delete spots: ${error.message}`);
      }
    },
);

/**
 * Admin tool: Geocode all spots missing address fields
 * (address, city, or countryCode)
 */
exports.geocodeMissingSpotAddresses = onCall(
    {
      region: "europe-west1",
      memory: "1GiB",
      timeoutSeconds: 900,
      secrets: ["GOOGLE_MAPS_API_KEY"],
    },
    async (request) => {
      try {
        console.log("geocodeMissingSpotAddresses function called");
        await ensureAdmin(request);
        console.log("Admin check passed");

        const apiKey = process.env.GOOGLE_MAPS_API_KEY;
        if (!apiKey) {
          throw new Error("Google Maps API key not configured");
        }


        // Process spots in batches to avoid timeout
        const BATCH_SIZE = 50; // Process 50 spots at a time
        const API_DELAY = 100; // 100ms delay between API calls to respect rate limits

        let totalCandidates = 0;
        let processed = 0;
        let updated = 0;
        let failed = 0;
        let skipped = 0;
        let lastDoc = null;

        // First, get total count of all spots and candidates
        console.log("Scanning all spots to count candidates...");
        const allSpotsSnapshot = await db.collection("spots").get();
        const totalSpots = allSpotsSnapshot.size;
        let totalCandidatesCount = 0;

        allSpotsSnapshot.forEach((doc) => {
          const data = doc.data();
          const address = data.address;
          const city = data.city;
          const countryCode = data.countryCode;

          const isMissingAddress = !address || address.trim() === "";
          const isMissingCity = !city || city.trim() === "";
          const isMissingCountryCode = !countryCode || countryCode.trim() === "";

          if (isMissingAddress || isMissingCity || isMissingCountryCode) {
            totalCandidatesCount++;
          }
        });

        console.log(
            `Database scan complete: ${totalSpots} total spots, ${totalCandidatesCount} candidates for geocoding`,
        );

        // Now process in batches
        console.log("Starting batch processing of candidates...");
        let batchNumber = 0;

        let processing = true;
        while (processing) {
          batchNumber++;
          console.log(`Processing batch ${batchNumber}...`);

          // Build query for next batch
          let query = db.collection("spots").limit(BATCH_SIZE);
          if (lastDoc) {
            query = query.startAfter(lastDoc);
          }

          const batchSnapshot = await query.get();
          if (batchSnapshot.empty) {
            console.log(
                `No more spots to process. Completed ${batchNumber - 1} batches.`,
            );
            processing = false;
          }

          console.log(
              `Batch ${batchNumber}: Processing ${batchSnapshot.size} spots...`,
          );

          // Filter spots in this batch that need geocoding
          const batchCandidates = [];
          batchSnapshot.forEach((doc) => {
            const data = doc.data();
            const address = data.address;
            const city = data.city;
            const countryCode = data.countryCode;

            // Check if any of the address fields are missing or empty
            const isMissingAddress = !address || address.trim() === "";
            const isMissingCity = !city || city.trim() === "";
            const isMissingCountryCode =
            !countryCode || countryCode.trim() === "";

            if (isMissingAddress || isMissingCity || isMissingCountryCode) {
              batchCandidates.push(doc);
            }
          });

          totalCandidates += batchCandidates.length;
          console.log(
              `Batch ${batchNumber}: Found ${batchCandidates.length} candidates (${totalCandidates}/${totalCandidatesCount} total)`,
          );

          // Process each candidate in this batch
          for (const doc of batchCandidates) {
            try {
              const data = doc.data();
              const location = data && data.location;
              if (
                !location ||
              typeof location.latitude !== "number" ||
              typeof location.longitude !== "number"
              ) {
                skipped++;
                console.warn(
                    `Skipping spot ${doc.id}: invalid or missing location`,
                );
                continue;
              }

              const latitude = location.latitude;
              const longitude = location.longitude;

              // Add delay to respect API rate limits
              if (processed > 0) {
                await new Promise((resolve) => setTimeout(resolve, API_DELAY));
              }

              const result = await geocodeLatLng(latitude, longitude, apiKey);

              if (result.success) {
                await doc.ref.update({
                  address: result.address || null,
                  city: result.city || null,
                  countryCode: result.countryCode || null,
                  updatedAt: FieldValue.serverTimestamp(),
                });
                updated++;
                console.log(`✓ Updated spot ${doc.id}: ${result.address}`);
              } else {
                console.warn(
                    `✗ Geocoding failed for spot ${doc.id}: ${result.error}`,
                );
                failed++;
              }
            } catch (err) {
              console.error(`✗ Error processing spot ${doc.id}:`, err);
              failed++;
            } finally {
              processed++;

              // Log progress every 5 spots
              if (processed % 5 === 0) {
                const progress = (
                  (processed / totalCandidatesCount) *
                100
                ).toFixed(1);
                console.log(
                    `Progress: ${processed}/${totalCandidatesCount} (${progress}%) - Updated: ${updated}, Failed: ${failed}, Skipped: ${skipped}`,
                );
              }
            }
          }

          // Update lastDoc for pagination
          lastDoc = batchSnapshot.docs[batchSnapshot.docs.length - 1];

          // Force garbage collection after each batch
          if (global.gc) {
            global.gc();
            console.log(
                `Batch ${batchNumber} completed. Processed: ${processed}, Updated: ${updated}, Failed: ${failed}, Skipped: ${skipped}`,
            );
          }
        }

        console.log(`Batch processing completed!`);
        console.log(
            `Final results: ${totalSpots} total spots, ${totalCandidatesCount} candidates, ${processed} processed, ${updated} updated, ${failed} failed, ${skipped} skipped`,
        );

        const response = {
          success: true,
          message: `Geocoding completed successfully! Processed ${processed} spots out of ${totalCandidatesCount} candidates from ${totalSpots} total spots.`,
          stats: {
            totalSpots,
            totalCandidates: totalCandidatesCount,
            processed,
            updated,
            failed,
            skipped,
            successRate:
            totalCandidatesCount > 0 ?
              ((updated / totalCandidatesCount) * 100).toFixed(1) + "%" :
              "0%",
          },
        };
        console.log("Geocode missing addresses result:", response);
        console.log("Returning response from geocodeMissingSpotAddresses");
        return response;
      } catch (error) {
        console.error("Error geocoding missing spot addresses:", error);
        console.log("Error details:", error.stack);
        return {
          success: false,
          error: error.message,
        };
      }
    },
);

/**
 * Scheduled function to check and run automated syncs for spot sources
 * Runs every hour to check which sources need syncing based on their cron schedules
 * Processes only one source per run to avoid timeout issues, but skips sources
 * that are locked or fail (see lib/spot-sync-schedule.js)
 */
exports.checkAndRunAutoSyncs = onSchedule(
    {
      schedule: "every 1 hours",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "2GiB",
      timeoutSeconds: 1800,
      secrets: ["GOOGLE_MAPS_API_KEY"],
    },
    async () => {
      const startedAtMs = Date.now();
      const deadlineMs = syncDeadlineMs(1800, startedAtMs);
      console.log("Auto-sync check started");
      const apiKey = process.env.GOOGLE_MAPS_API_KEY;
      if (!apiKey) {
        throw new Error("Google Maps API key not configured");
      }

      try {
        // Get all active sync sources with auto-sync enabled
        const sourcesSnapshot = await db
            .collection("syncSources")
            .where("isActive", "==", true)
            .get();

        const {result, failures} = await syncFirstAvailableSource(
            sourcesSnapshot.docs,
            async (sourceDoc, kind) => {
              const sourceId = sourceDoc.id;
              // Earlier sources may have taken a while: get the latest state.
              const source = (await sourceDoc.ref.get()).data();
              if (!source) throw new Error("Sync source not found");
              const isResume = kind === SYNC_KIND_RESUME;
              const isFullSync = isResume ?
                source.syncType === "full" :
                kind === SYNC_KIND_FULL;
              const syncType = isFullSync ? "full" : "light";
              const startIndex = isResume ?
                source.syncProgress?.lastProcessedIndex || 0 :
                0;

              console.log(
                  `Running ${kind} auto-sync (${syncType}) for source: ` +
                  `${source.name} (${sourceId}) from index ${startIndex}`,
              );
              const syncResult = await processSyncSource(
                  source,
                  sourceId,
                  apiKey,
                  isFullSync,
                  startIndex,
                  {
                    trigger: isResume ? TRIGGER_RESUME : TRIGGER_SCHEDULED,
                    deadlineMs,
                  },
              );

              if (syncResult.partial) {
                console.log(`Auto-sync partial: ${syncType} sync for ${source.name} - ${syncResult.message}`);
              } else {
                await sourceDoc.ref.update({
                  [isFullSync ? "lastFullSyncAt" : "lastLightSyncAt"]:
                    FieldValue.serverTimestamp(),
                });
                console.log(`Auto-sync completed: ${syncType} sync for ${source.name}`, syncResult.stats);
              }
              return {
                sourceId,
                sourceName: source.name,
                syncType,
                stats: syncResult.stats,
                resumed: isResume,
                partial: syncResult.partial === true,
              };
            },
            {deadlineMs: startedAtMs + 10 * 60 * 1000},
        );

        if (!result && failures.length === 0) {
          console.log("Auto-sync check completed. No sources needed syncing at this time.");
        } else {
          console.log(
              "Auto-sync check completed. Synced: " +
              `${result ? result.sourceName : "none"}, ` +
              `failed or locked: ${failures.length}`,
          );
        }
        return {success: failures.length === 0, result, failures};
      } catch (error) {
        console.error("Error in auto-sync check:", error);
        throw error;
      }
    },
);

/**
 * Scheduled function to regenerate sitemaps nightly
 * Runs at midnight UTC every day
 */
exports.generateSitemapsScheduled = onSchedule(
    {
      schedule: "every day 00:00",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "1GiB", // Increase memory limit to handle large sitemap generation
      timeoutSeconds: 540, // 9 minutes (max for scheduled functions)
    },
    async () => {
      console.log("Scheduled sitemap generation started");
      try {
        // Generate and upload sitemaps to Storage
        await generateAllSitemaps();

        console.log("Scheduled sitemap generation completed successfully");
      } catch (error) {
        console.error("Error in scheduled sitemap generation:", error);
        throw error;
      }
    },
);

/**
 * Admin callable: Manually trigger sitemap generation
 * Useful for testing or refreshing sitemaps after bulk data changes
 */
exports.generateSitemaps = onCall(
    {
      region: "europe-west1",
      memory: "1GiB",
      timeoutSeconds: 540,
    },
    async (request) => {
      try {
        await ensureAdmin(request);
        console.log("Manual sitemap generation started");
        await generateAllSitemaps();
        console.log("Manual sitemap generation completed successfully");
        return {success: true};
      } catch (error) {
        console.error("Error in manual sitemap generation:", error);
        throw new Error(`Sitemap generation failed: ${error.message}`);
      }
    },
);

/**
 * Daily about.parkour.spot snapshots (places + events), then GitHub rebuild.
 * Runs shortly after sitemap generation.
 */
exports.generateAboutSnapshotsScheduled = onSchedule(
    {
      schedule: "every day 00:30",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "1GiB",
      timeoutSeconds: 540,
      secrets: ["GITHUB_ABOUT_DEPLOY_TOKEN"],
    },
    async () => {
      console.log("Scheduled about snapshots started");
      try {
        const result = await generateAboutSnapshotsAndDispatch();
        console.log("Scheduled about snapshots completed:", result);
      } catch (error) {
        console.error("Error in scheduled about snapshots:", error);
        throw error;
      }
    },
);

/**
 * Admin callable: regenerate about snapshots and trigger rebuild.
 */
exports.generateAboutSnapshots = onCall(
    {
      region: "europe-west1",
      memory: "1GiB",
      timeoutSeconds: 540,
      secrets: ["GITHUB_ABOUT_DEPLOY_TOKEN"],
    },
    async (request) => {
      try {
        await ensureAdmin(request);
        console.log("Manual about snapshots started");
        const result = await generateAboutSnapshotsAndDispatch();
        console.log("Manual about snapshots completed:", result);
        return {success: true, ...result};
      } catch (error) {
        console.error("Error in manual about snapshots:", error);
        throw new Error(`About snapshot generation failed: ${error.message}`);
      }
    },
);

// ========== Jumpflix integration: video-spot link import ==========
const SPOT_JUMPFLIX_VIDEOS_COLLECTION = "spotJumpflixVideos";
const JUMPFLIX_VIDEOS_COLLECTION = "jumpflixVideos";
const JUMPFLIX_THUMBNAILS_PREFIX = "jumpflix/thumbnails/";
const JUMPFLIX_API_BASE = "https://www.jumpflix.tv/api/v1";
const JUMPFLIX_API_URL = `${JUMPFLIX_API_BASE}/videos?type=movie`;
const JUMPFLIX_API_DELAY_MS = 150;

/**
 * Fetch Jumpflix videos from API and return parsed JSON
 * @param {string} token - Bearer token for Jumpflix API
 * @return {Promise<Object>} Parsed API response
 */
function fetchJumpflixVideos(token) {
  return new Promise((resolve, reject) => {
    const url = new URL(JUMPFLIX_API_URL);
    const options = {
      hostname: url.hostname,
      path: url.pathname + url.search,
      method: "GET",
      headers: {
        "Authorization": `Bearer ${token}`,
      },
    };
    const req = https.request(options, (res) => {
      let data = "";
      res.on("data", (chunk) => (data += chunk));
      res.on("end", () => {
        try {
          resolve(JSON.parse(data));
        } catch (e) {
          reject(new Error(`Jumpflix API response parse error: ${e.message}`));
        }
      });
    });
    req.on("error", reject);
    req.end();
  });
}

/**
 * Fetch single Jumpflix video details from API
 * @param {string} token - Bearer token for Jumpflix API
 * @param {number} jumpflixId - Jumpflix video ID
 * @return {Promise<Object>} Parsed API response (id, title, description, url, thumbnail, ...)
 */
function fetchJumpflixVideoDetails(token, jumpflixId) {
  return new Promise((resolve, reject) => {
    const pathSeg = `/videos/${jumpflixId}`;
    const options = {
      hostname: "www.jumpflix.tv",
      path: `/api/v1${pathSeg}`,
      method: "GET",
      headers: {
        "Authorization": `Bearer ${token}`,
      },
    };
    const req = https.request(options, (res) => {
      let data = "";
      res.on("data", (chunk) => (data += chunk));
      res.on("end", () => {
        try {
          resolve(JSON.parse(data));
        } catch (e) {
          reject(new Error(`Jumpflix video ${jumpflixId} parse error: ${e.message}`));
        }
      });
    });
    req.on("error", reject);
    req.end();
  });
}

/**
 * Download thumbnail from URL and upload to Firebase Storage (overwrites if exists)
 * @param {string} thumbnailUrl - URL of thumbnail (e.g. from Jumpflix API)
 * @param {number} jumpflixId - Jumpflix video ID for filename
 * @return {Promise<string>} Public URL of stored thumbnail
 */
async function downloadAndStoreJumpflixThumbnail(thumbnailUrl, jumpflixId) {
  const ext = path.extname(new URL(thumbnailUrl).pathname) || ".webp";
  const storagePath = `${JUMPFLIX_THUMBNAILS_PREFIX}${jumpflixId}${ext}`;
  const imageBuffer = await downloadFile(thumbnailUrl);
  const contentType = ext === ".webp" ? "image/webp" :
    ext === ".jpg" || ext === ".jpeg" ? "image/jpeg" : "image/png";
  const file = bucket.file(storagePath);
  await file.save(imageBuffer, {
    metadata: {
      contentType,
      cacheControl: "public, max-age=31536000",
    },
  });
  await file.makePublic();
  return getPublicUrl(storagePath);
}

/**
 * Perform Jumpflix spot-video link import: fetch from API, store video details + thumbnails,
 * invert to spot-centric, and write to Firestore
 * @param {string} token - Bearer token for Jumpflix API
 * @return {Promise<Object>} Stats: spotsUpdated, spotsRemoved, jumpflixVideoCount, videosStored
 */
async function performJumpflixImport(token) {
  if (!token || typeof token !== "string") {
    throw new Error("Jumpflix API token is required");
  }

  const apiResponse = await fetchJumpflixVideos(token);
  const videos = apiResponse?.videos;
  if (!Array.isArray(videos)) {
    throw new Error("Jumpflix API did not return a videos array");
  }

  const newJumpflixIds = new Set();
  const now = FieldValue.serverTimestamp();

  // Fetch details for each video, download thumbnails, store in jumpflixVideos
  for (const v of videos) {
    const jumpflixId = v.jumpflixId;
    if (typeof jumpflixId !== "number") continue;
    newJumpflixIds.add(jumpflixId);

    try {
      const details = await fetchJumpflixVideoDetails(token, jumpflixId);
      await delay(JUMPFLIX_API_DELAY_MS);

      const title = details?.title ?? "";
      const description = details?.description ?? "";
      const url = details?.url ?? `https://www.jumpflix.tv/movie/${details?.slug || jumpflixId}`;
      const thumbnailSource = details?.thumbnail;

      let thumbnailUrl = null;
      if (thumbnailSource && typeof thumbnailSource === "string") {
        try {
          thumbnailUrl = await downloadAndStoreJumpflixThumbnail(
              thumbnailSource,
              jumpflixId,
          );
        } catch (thumbErr) {
          console.warn(`Failed to store thumbnail for Jumpflix ${jumpflixId}:`, thumbErr.message);
        }
      }

      await db.collection(JUMPFLIX_VIDEOS_COLLECTION).doc(String(jumpflixId)).set({
        title,
        description,
        url,
        thumbnailUrl,
        updatedAt: now,
      });
    } catch (err) {
      console.error(`Failed to fetch/store Jumpflix video ${jumpflixId}:`, err.message);
      throw err;
    }
  }

  // Remove jumpflixVideos docs and thumbnails for videos no longer in the list
  const existingVideosSnapshot = await db.collection(JUMPFLIX_VIDEOS_COLLECTION).get();
  const thumbExts = [".webp", ".jpg", ".jpeg", ".png"];
  for (const doc of existingVideosSnapshot.docs) {
    const id = parseInt(doc.id, 10);
    if (!isNaN(id) && !newJumpflixIds.has(id)) {
      await doc.ref.delete();
      const basePath = `${JUMPFLIX_THUMBNAILS_PREFIX}${doc.id}`;
      for (const ext of thumbExts) {
        try {
          await bucket.file(basePath + ext).delete();
        } catch (_) {
          // Ignore - thumbnail may not exist for this extension
        }
      }
    }
  }

  // Invert: build Map<spotId, number[]> from API format { jumpflixId, spotIds[] }
  const spotToJumpflixIds = new Map();
  for (const v of videos) {
    const jumpflixId = v.jumpflixId;
    const spotIds = v.spotIds;
    if (typeof jumpflixId !== "number" || !Array.isArray(spotIds)) continue;
    for (const spotId of spotIds) {
      if (typeof spotId === "string" && spotId.trim()) {
        if (!spotToJumpflixIds.has(spotId)) {
          spotToJumpflixIds.set(spotId, []);
        }
        spotToJumpflixIds.get(spotId).push(jumpflixId);
      }
    }
  }

  // Deduplicate and sort jumpflixIds per spot
  for (const [spotId, ids] of spotToJumpflixIds) {
    spotToJumpflixIds.set(spotId, [...new Set(ids)].sort((a, b) => a - b));
  }

  const newSpotIds = new Set(spotToJumpflixIds.keys());
  const existingSnapshot = await db.collection(SPOT_JUMPFLIX_VIDEOS_COLLECTION)
      .get();
  const existingSpotIds = new Set(existingSnapshot.docs.map((d) => d.id));

  const toDelete = [...existingSpotIds].filter((id) => !newSpotIds.has(id));
  const toWrite = [...newSpotIds];
  const batchSize = 500;
  let spotsUpdated = 0;
  let spotsRemoved = 0;

  // Batch deletes
  for (let i = 0; i < toDelete.length; i += batchSize) {
    const batch = db.batch();
    const chunk = toDelete.slice(i, i + batchSize);
    for (const spotId of chunk) {
      batch.delete(db.collection(SPOT_JUMPFLIX_VIDEOS_COLLECTION).doc(spotId));
      spotsRemoved++;
    }
    await batch.commit();
  }

  // Batch writes
  for (let i = 0; i < toWrite.length; i += batchSize) {
    const batch = db.batch();
    const chunk = toWrite.slice(i, i + batchSize);
    for (const spotId of chunk) {
      const jumpflixIds = spotToJumpflixIds.get(spotId);
      batch.set(db.collection(SPOT_JUMPFLIX_VIDEOS_COLLECTION).doc(spotId), {
        jumpflixIds,
        updatedAt: now,
      });
      spotsUpdated++;
    }
    await batch.commit();
  }

  const jumpflixVideoCount = videos.length;
  console.log(
      `Jumpflix import: spotsUpdated=${spotsUpdated}, spotsRemoved=${spotsRemoved}, jumpflixVideoCount=${jumpflixVideoCount}`,
  );
  return {
    spotsUpdated,
    spotsRemoved,
    jumpflixVideoCount,
    videosStored: jumpflixVideoCount,
  };
}

/**
 * Scheduled function to import Jumpflix video-spot links nightly
 * Runs at 02:00 UTC every day
 */
exports.importJumpflixSpotLinks = onSchedule(
    {
      schedule: "every day 02:00",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 540,
      secrets: ["JUMPFLIX_API_TOKEN"],
    },
    async () => {
      console.log("Jumpflix spot links import started");
      const token = process.env.JUMPFLIX_API_TOKEN;
      if (!token) {
        throw new Error("JUMPFLIX_API_TOKEN secret not configured");
      }
      try {
        const result = await performJumpflixImport(token);
        console.log("Jumpflix spot links import completed:", result);
      } catch (error) {
        console.error("Error in Jumpflix import:", error);
        throw error;
      }
    },
);

/**
 * Admin callable: Manually trigger Jumpflix spot links import
 */
exports.runJumpflixImport = onCall(
    {
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 540,
      secrets: ["JUMPFLIX_API_TOKEN"],
    },
    async (request) => {
      await ensureAdmin(request);
      const token = process.env.JUMPFLIX_API_TOKEN;
      if (!token) {
        throw new Error("Jumpflix API token not configured. Set JUMPFLIX_API_TOKEN secret.");
      }
      const result = await performJumpflixImport(token);
      return {success: true, ...result};
    },
);

// ========== User activity metrics ==========
/**
 * Helper function to calculate and store user activity metrics (DAU/WAU/MAU)
 * Can be called by both scheduled and manual test functions
 * @param {boolean} useYesterdayDate - If true, store metrics with yesterday's date (for scheduled runs)
 * @return {Promise<Object>} Result object with metrics and status
 */
/**
 * Helper function to make rate-limited Google Sheets API calls with retry logic
 * Implements exponential backoff for quota errors and adds delays between calls
 * @param {Function} apiCall - Function that returns a Promise for the API call
 * @param {number} delayMs - Delay in milliseconds before making the call (default: 1000ms)
 * @param {number} maxRetries - Maximum number of retries (default: 5)
 * @return {Promise} The result of the API call
 */
async function rateLimitedSheetsCall(apiCall, delayMs = 1000, maxRetries = 5) {
  // Add delay before making the call to respect rate limits
  // Google Sheets API allows 60 write requests per minute per user
  // With 1 second delay, we stay well under the limit (max 60/min)
  await new Promise((resolve) => setTimeout(resolve, delayMs));

  let lastError;
  for (let attempt = 0; attempt <= maxRetries; attempt++) {
    try {
      return await apiCall();
    } catch (error) {
      lastError = error;

      // Check if it's a quota error
      const isQuotaError = error.code === 429 ||
                          (error.response && error.response.status === 429) ||
                          (error.message && error.message.includes("Quota exceeded")) ||
                          (error.message && error.message.includes("quota metric"));

      if (isQuotaError && attempt < maxRetries) {
        // Exponential backoff: 2^attempt seconds, with a max of 60 seconds
        const backoffMs = Math.min(1000 * Math.pow(2, attempt), 60000);
        console.warn(
            `Quota error on attempt ${attempt + 1}/${maxRetries + 1}. ` +
            `Retrying in ${backoffMs}ms...`,
        );
        await new Promise((resolve) => setTimeout(resolve, backoffMs));
        continue;
      }

      // For non-quota errors or if we've exhausted retries, throw immediately
      throw error;
    }
  }

  // Should never reach here, but just in case
  throw lastError;
}

/**
 * Calculates DAU/WAU/MAU from user lastActiveAt and stores in Firestore.
 * @param {boolean=} useYesterdayDate - If true, use yesterday as target date (for scheduled runs).
 * @return {Promise<void>}
 */
async function calculateUserActivityMetrics(useYesterdayDate = false) {
  console.log("User activity metrics calculation started");
  const now = new Date();

  // Determine which date to use for storing metrics
  let targetDate;
  if (useYesterdayDate) {
    // For scheduled runs, use yesterday's date (since we're calculating metrics for the last 24 hours)
    const yesterday = new Date(now);
    yesterday.setUTCDate(yesterday.getUTCDate() - 1);
    targetDate = new Date(Date.UTC(
        yesterday.getUTCFullYear(),
        yesterday.getUTCMonth(),
        yesterday.getUTCDate(),
        0, 0, 0, 0,
    ));
  } else {
    // For manual runs, use today's date
    targetDate = new Date(Date.UTC(
        now.getUTCFullYear(),
        now.getUTCMonth(),
        now.getUTCDate(),
        0, 0, 0, 0,
    ));
  }

  const dateString = targetDate.toISOString().split("T")[0]; // YYYY-MM-DD

  try {
    // Calculate time thresholds
    const oneDayAgo = new Date(now.getTime() - 24 * 60 * 60 * 1000);
    const sevenDaysAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
    const thirtyDaysAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000);

    console.log(`Calculating metrics for ${dateString}`);
    console.log(`Thresholds: DAU >= ${oneDayAgo.toISOString()}, WAU >= ${sevenDaysAgo.toISOString()}, MAU >= ${thirtyDaysAgo.toISOString()}`);

    // Query all users (we'll process in memory for now)
    // For very large user bases, this could be optimized with pagination
    const usersSnapshot = await db.collection("users").get();
    console.log(`Found ${usersSnapshot.size} total users`);

    let dau = 0;
    let wau = 0;
    let mau = 0;

    // Count active users for each metric
    usersSnapshot.forEach((doc) => {
      const userData = doc.data();
      const lastActiveAt = userData.lastActiveAt;

      // Skip users without lastActiveAt (treat as inactive)
      if (!lastActiveAt) {
        return;
      }

      // Convert Firestore Timestamp to Date if needed
      const lastActiveDate = lastActiveAt.toDate ? lastActiveAt.toDate() : new Date(lastActiveAt);

      // Count for MAU (30 days)
      if (lastActiveDate >= thirtyDaysAgo) {
        mau++;
        // Count for WAU (7 days)
        if (lastActiveDate >= sevenDaysAgo) {
          wau++;
          // Count for DAU (24 hours)
          if (lastActiveDate >= oneDayAgo) {
            dau++;
          }
        }
      }
    });

    console.log(`Calculated metrics - DAU: ${dau}, WAU: ${wau}, MAU: ${mau}`);

    // Store metrics in Firestore
    const metricsData = {
      date: Timestamp.fromDate(targetDate),
      dau: dau,
      wau: wau,
      mau: mau,
      calculatedAt: Timestamp.fromDate(now),
    };

    await db.collection("userActivityMetrics").doc(dateString).set(metricsData);
    console.log(`Stored metrics in Firestore for ${dateString}`);

    // Read all metrics from Firestore for Google Sheets sync
    const allMetricsSnapshot = await db
        .collection("userActivityMetrics")
        .orderBy("date", "asc")
        .get();

    console.log(`Retrieved ${allMetricsSnapshot.size} metric records from Firestore`);

    // Prepare data for Google Sheets
    const sheetData = [["Date", "DAU", "WAU", "MAU"]]; // Header row

    allMetricsSnapshot.forEach((doc) => {
      const data = doc.data();
      const date = data.date.toDate ? data.date.toDate() : new Date(data.date);
      const dateStr = date.toISOString().split("T")[0]; // YYYY-MM-DD format
      sheetData.push([
        dateStr,
        data.dau || 0,
        data.wau || 0,
        data.mau || 0,
      ]);
    });

    console.log(`Prepared ${sheetData.length} rows for Google Sheets`);

    // Sync to Google Sheets
    const serviceAccountJson = process.env.GOOGLE_SHEETS_SERVICE_ACCOUNT;
    const sheetId = process.env.GOOGLE_SHEET_ID;
    const sheetName = "Active_Users"; // Hardcoded sheet tab name

    if (!serviceAccountJson) {
      throw new Error("GOOGLE_SHEETS_SERVICE_ACCOUNT secret not configured");
    }
    if (!sheetId) {
      throw new Error("GOOGLE_SHEET_ID secret not configured");
    }

    // Parse service account credentials
    let serviceAccount;
    try {
      serviceAccount = JSON.parse(serviceAccountJson);
    } catch (error) {
      throw new Error(`Failed to parse GOOGLE_SHEETS_SERVICE_ACCOUNT: ${error.message}`);
    }

    // googleapis costs ~115 MiB to load; keep it out of every other function's cold start.
    const {google} = require("googleapis");

    // Authenticate with Google Sheets API
    const auth = new google.auth.GoogleAuth({
      credentials: serviceAccount,
      scopes: ["https://www.googleapis.com/auth/spreadsheets"],
    });

    const sheets = google.sheets({version: "v4", auth});

    // Clear existing data (assuming data starts at A1)
    const clearRange = `${sheetName}!A1:Z10000`; // Adjust range as needed
    await rateLimitedSheetsCall(
        () => sheets.spreadsheets.values.clear({
          spreadsheetId: sheetId,
          range: clearRange,
        }),
        1000, // 1 second delay
    );
    console.log(`Cleared existing sheet data from ${sheetName}`);

    // Write all data
    await rateLimitedSheetsCall(
        () => sheets.spreadsheets.values.update({
          spreadsheetId: sheetId,
          range: `${sheetName}!A1`,
          valueInputOption: "RAW",
          resource: {
            values: sheetData,
          },
        }),
        1000, // 1 second delay
    );
    console.log(`Successfully synced ${sheetData.length} rows to Google Sheets`);

    // Export all spots to Spots sheet (processed in batches to reduce memory usage)
    let spotsExported = 0;
    try {
      console.log("Starting spots export to Google Sheets");

      // Check if Spots sheet exists, create if missing
      const spotsSheetName = "Spots";
      let spotsSheetExists = false;

      try {
        const spreadsheet = await sheets.spreadsheets.get({
          spreadsheetId: sheetId,
        });

        spotsSheetExists = spreadsheet.data.sheets.some(
            (sheet) => sheet.properties.title === spotsSheetName,
        );
      } catch (error) {
        console.warn(`Error checking for Spots sheet: ${error.message}`);
      }

      if (!spotsSheetExists) {
        console.log(`Creating ${spotsSheetName} sheet`);
        await rateLimitedSheetsCall(
            () => sheets.spreadsheets.batchUpdate({
              spreadsheetId: sheetId,
              resource: {
                requests: [
                  {
                    addSheet: {
                      properties: {
                        title: spotsSheetName,
                      },
                    },
                  },
                ],
              },
            }),
            1000, // 1 second delay
        );
        console.log(`Successfully created ${spotsSheetName} sheet`);
      }

      // Clear existing data from Spots sheet
      const spotsClearRange = `${spotsSheetName}!A1:Z100000`;
      await rateLimitedSheetsCall(
          () => sheets.spreadsheets.values.clear({
            spreadsheetId: sheetId,
            range: spotsClearRange,
          }),
          1000, // 1 second delay
      );
      console.log(`Cleared existing data from ${spotsSheetName} sheet`);

      // Write header row first
      const headerRow = [
        [
          "Spot ID",
          "Country Code",
          "City",
          "Spot Source Name",
          "Folder Name",
          "Image Count",
          "Is Duplicate",
          "Is Hidden",
          "Removed From Source",
          "Has Spot Features",
          "Rating Count",
          "Average Rating",
          "Wilson Lower Bound",
          "Created From Create Native",
          "Created At",
          "Updated At",
        ],
      ];
      await rateLimitedSheetsCall(
          () => sheets.spreadsheets.values.update({
            spreadsheetId: sheetId,
            range: `${spotsSheetName}!A1`,
            valueInputOption: "RAW",
            resource: {
              values: headerRow,
            },
          }),
          1000, // 1 second delay
      );

      // Process spots in batches to reduce memory usage
      const BATCH_SIZE = 500; // Process 500 spots at a time
      let lastDoc = null;
      let batchNumber = 0;
      let currentRow = 2; // Start at row 2 (row 1 is header)

      // Format dates helper function
      const formatDate = (timestamp) => {
        if (!timestamp) return "";
        const date = timestamp.toDate ? timestamp.toDate() : new Date(timestamp);
        return date.toISOString();
      };

      let processing = true;
      while (processing) {
        batchNumber++;
        console.log(`Processing batch ${batchNumber}...`);

        // Build query for next batch
        let query = db.collection("spots").limit(BATCH_SIZE);
        if (lastDoc) {
          query = query.startAfter(lastDoc);
        }

        const batchSnapshot = await query.get();

        if (batchSnapshot.empty) {
          console.log(`No more spots to process. Completed ${batchNumber - 1} batches.`);
          processing = false;
          continue;
        }

        console.log(`Batch ${batchNumber}: Processing ${batchSnapshot.size} spots...`);

        // Prepare batch data
        const batchData = [];
        batchSnapshot.forEach((doc) => {
          const spotData = doc.data();

          // Extract and format fields
          const imageUrls = spotData.imageUrls || [];
          const imageCount = Array.isArray(imageUrls) ? imageUrls.length : 0;
          const isDuplicate = spotData.duplicateOf != null;
          const isHidden = spotData.hidden === true;
          const removedFromSource = spotData.spotSourceRemoved === true;
          const spotFeatures = spotData.spotFeatures || [];
          const hasSpotFeatures = Array.isArray(spotFeatures) && spotFeatures.length > 0;
          const ratingCount = spotData.ratingCount || 0;
          const averageRating = spotData.averageRating != null ?
            Number(spotData.averageRating.toFixed(4)) :
            0;
          const wilsonLowerBound = spotData.wilsonLowerBound != null ?
            Number(spotData.wilsonLowerBound.toFixed(4)) :
            0;
          const createdFromCreateNative = spotData.createdFromCreateNative === true;

          batchData.push([
            doc.id, // Spot ID
            spotData.countryCode || "", // Country Code
            spotData.city || "", // City
            spotData.spotSourceName || "", // Spot Source Name
            spotData.folderName || "", // Folder Name
            imageCount, // Image Count
            isDuplicate, // Is Duplicate
            isHidden, // Is Hidden
            removedFromSource, // Removed From Source
            hasSpotFeatures, // Has Spot Features
            ratingCount, // Rating Count
            averageRating, // Average Rating
            wilsonLowerBound, // Wilson Lower Bound
            createdFromCreateNative, // Created From Create Native
            formatDate(spotData.createdAt), // Created At
            formatDate(spotData.updatedAt), // Updated At
          ]);
        });

        // Write batch to Google Sheets
        if (batchData.length > 0) {
          await rateLimitedSheetsCall(
              () => sheets.spreadsheets.values.update({
                spreadsheetId: sheetId,
                range: `${spotsSheetName}!A${currentRow}`,
                valueInputOption: "RAW",
                resource: {
                  values: batchData,
                },
              }),
              1000, // 1 second delay between batches
          );

          spotsExported += batchData.length;
          currentRow += batchData.length;

          console.log(
              `Batch ${batchNumber}: Wrote ${batchData.length} spots ` +
              `(total exported: ${spotsExported})`,
          );
        }

        // Update lastDoc for pagination
        lastDoc = batchSnapshot.docs[batchSnapshot.docs.length - 1];

        // If we got fewer than BATCH_SIZE, we're done
        if (batchSnapshot.size < BATCH_SIZE) {
          processing = false;
        }
      }

      console.log(`Successfully synced ${spotsExported} spots to ${spotsSheetName} sheet`);
    } catch (spotsError) {
      console.error("Error exporting spots to Google Sheets:", spotsError);
      // Don't throw - allow main metrics calculation to succeed even if spots export fails
    }

    // Export all users to Users sheet (processed in batches to reduce memory usage)
    let usersExported = 0;
    try {
      console.log("Starting users export to Google Sheets");

      // Check if Users sheet exists, create if missing
      const usersSheetName = "Users";
      let usersSheetExists = false;

      try {
        const spreadsheet = await sheets.spreadsheets.get({
          spreadsheetId: sheetId,
        });

        usersSheetExists = spreadsheet.data.sheets.some(
            (sheet) => sheet.properties.title === usersSheetName,
        );
      } catch (error) {
        console.warn(`Error checking for Users sheet: ${error.message}`);
      }

      if (!usersSheetExists) {
        console.log(`Creating ${usersSheetName} sheet`);
        await rateLimitedSheetsCall(
            () => sheets.spreadsheets.batchUpdate({
              spreadsheetId: sheetId,
              resource: {
                requests: [
                  {
                    addSheet: {
                      properties: {
                        title: usersSheetName,
                      },
                    },
                  },
                ],
              },
            }),
            1000, // 1 second delay
        );
        console.log(`Successfully created ${usersSheetName} sheet`);
      }

      // Clear existing data from Users sheet
      const usersClearRange = `${usersSheetName}!A1:Z100000`;
      await rateLimitedSheetsCall(
          () => sheets.spreadsheets.values.clear({
            spreadsheetId: sheetId,
            range: usersClearRange,
          }),
          1000, // 1 second delay
      );
      console.log(`Cleared existing data from ${usersSheetName} sheet`);

      // Write header row first
      const usersHeaderRow = [
        [
          "User ID",
          "Created At",
          "Last Login At",
          "Last Active At",
          "Is Admin",
          "Is Moderator",
          "Has Photo URL",
          "Has Instagram URL",
          "Preferred Language Code",
          "Has Username",
          "Is Public Profile",
          "Has Any Visited",
          "Has Any Want To Visit",
          "Has Any Locations Of Interest",
          "Has Any Push Subscriptions",
          "Has Any Saved Spot Lists",
          "Has Any Check Ins",
          "Has Any Training Plans",
          "Spots Added",
          "Spots Improved",
          "Spots Deduplicated",
          "Events Created",
          "Events Improved",
          "Events Deduplicated",
        ],
      ];
      await rateLimitedSheetsCall(
          () => sheets.spreadsheets.values.update({
            spreadsheetId: sheetId,
            range: `${usersSheetName}!A1`,
            valueInputOption: "RAW",
            resource: {
              values: usersHeaderRow,
            },
          }),
          1000, // 1 second delay
      );

      // Process users in batches to reduce memory usage
      const USER_BATCH_SIZE = 500; // Process 500 users at a time
      let lastUserDoc = null;
      let userBatchNumber = 0;
      let currentUserRow = 2; // Start at row 2 (row 1 is header)

      // Format dates helper function
      const formatDate = (timestamp) => {
        if (!timestamp) return "";
        const date = timestamp.toDate ? timestamp.toDate() : new Date(timestamp);
        return date.toISOString();
      };

      /**
       * Build a set of user IDs that have at least one document
       * in the given users subcollection.
       * @param {string} subcollectionName
       * @return {Promise<Set<string>>}
       */
      const getUserIdsWithAnyInSubcollection = async (subcollectionName) => {
        const snapshot = await db.collectionGroup(subcollectionName).select().get();
        const userIds = new Set();
        snapshot.forEach((subDoc) => {
          const userDocRef = subDoc.ref.parent.parent;
          if (userDocRef && userDocRef.id) {
            userIds.add(userDocRef.id);
          }
        });
        return userIds;
      };

      const usersWithLocationsOfInterest = await getUserIdsWithAnyInSubcollection("locationsOfInterest");
      const usersWithPushSubscriptions = await getUserIdsWithAnyInSubcollection("pushSubscriptions");
      const usersWithSavedSpotLists = await getUserIdsWithAnyInSubcollection("savedSpotLists");

      /**
       * Build a set of user IDs that have at least one document
       * in a top-level collection containing a userId field.
       * @param {string} collectionName
       * @return {Promise<Set<string>>}
       */
      const getUserIdsWithAnyInTopLevelCollection = async (collectionName) => {
        const snapshot = await db.collection(collectionName).select("userId").get();
        const userIds = new Set();
        snapshot.forEach((doc) => {
          const userId = doc.get("userId");
          if (typeof userId === "string" && userId.length > 0) {
            userIds.add(userId);
          }
        });
        return userIds;
      };

      const usersWithCheckIns = await getUserIdsWithAnyInTopLevelCollection("spotCheckIns");
      const usersWithTrainingPlans = await getUserIdsWithAnyInTopLevelCollection("spotTrainingPlans");

      // Aggregate per-user spot/event contribution counts for Looker Studio.
      console.log("Building per-user contribution stats from spots and events...");
      const contributionStatsByUser = await buildUserContributionStats(db);

      let processingUsers = true;
      while (processingUsers) {
        userBatchNumber++;
        console.log(`Processing user batch ${userBatchNumber}...`);

        // Build query for next batch
        let userQuery = db.collection("users").limit(USER_BATCH_SIZE);
        if (lastUserDoc) {
          userQuery = userQuery.startAfter(lastUserDoc);
        }

        const userBatchSnapshot = await userQuery.get();

        if (userBatchSnapshot.empty) {
          console.log(
              `No more users to process. Completed ${userBatchNumber - 1} batches.`,
          );
          processingUsers = false;
          continue;
        }

        console.log(
            `User batch ${userBatchNumber}: Processing ${userBatchSnapshot.size} users...`,
        );

        // Prepare batch data
        const userBatchData = [];
        userBatchSnapshot.forEach((doc) => {
          const userData = doc.data();

          // Extract and format fields
          const hasPhotoURL = !!(userData.photoURL && userData.photoURL !== "");
          const hasInstagramUrl = !!(userData.instagramUrl && userData.instagramUrl !== "");
          const preferredLanguageCode = userData.preferredLanguageCode || "";
          const hasUsername = !!(userData.username && userData.username !== "");
          const isAdmin = userData.isAdmin === true;
          const isModerator = userData.isModerator === true;
          const isPublicProfile = userData.isPublicProfile !== false; // Defaults to true
          const hasAnyVisited = Array.isArray(userData.visited) && userData.visited.length > 0;
          const hasAnyWantToVisit = Array.isArray(userData.wantToVisit) && userData.wantToVisit.length > 0;
          const hasAnyLocationsOfInterest = usersWithLocationsOfInterest.has(doc.id);
          const hasAnyPushSubscriptions = usersWithPushSubscriptions.has(doc.id);
          const hasAnySavedSpotLists = usersWithSavedSpotLists.has(doc.id);
          const hasAnyCheckIns = usersWithCheckIns.has(doc.id);
          const hasAnyTrainingPlans = usersWithTrainingPlans.has(doc.id);
          const contributionStats = getUserContributionStats(
              contributionStatsByUser,
              doc.id,
          );

          userBatchData.push([
            doc.id, // User ID
            formatDate(userData.createdAt), // Created At
            formatDate(userData.lastLoginAt), // Last Login At
            formatDate(userData.lastActiveAt), // Last Active At
            isAdmin, // Is Admin
            isModerator, // Is Moderator
            hasPhotoURL, // Has Photo URL
            hasInstagramUrl, // Has Instagram URL
            preferredLanguageCode, // Preferred Language Code
            hasUsername, // Has Username
            isPublicProfile, // Is Public Profile
            hasAnyVisited, // Has Any Visited
            hasAnyWantToVisit, // Has Any Want To Visit
            hasAnyLocationsOfInterest, // Has Any Locations Of Interest
            hasAnyPushSubscriptions, // Has Any Push Subscriptions
            hasAnySavedSpotLists, // Has Any Saved Spot Lists
            hasAnyCheckIns, // Has Any Check Ins
            hasAnyTrainingPlans, // Has Any Training Plans
            contributionStats.spotsAdded, // Spots Added
            contributionStats.spotsImproved, // Spots Improved
            contributionStats.spotsDeduplicated, // Spots Deduplicated
            contributionStats.eventsCreated, // Events Created
            contributionStats.eventsImproved, // Events Improved
            contributionStats.eventsDeduplicated, // Events Deduplicated
          ]);
        });

        // Write batch to Google Sheets
        if (userBatchData.length > 0) {
          await rateLimitedSheetsCall(
              () => sheets.spreadsheets.values.update({
                spreadsheetId: sheetId,
                range: `${usersSheetName}!A${currentUserRow}`,
                valueInputOption: "RAW",
                resource: {
                  values: userBatchData,
                },
              }),
              1000, // 1 second delay between batches
          );

          usersExported += userBatchData.length;
          currentUserRow += userBatchData.length;

          console.log(
              `User batch ${userBatchNumber}: Wrote ${userBatchData.length} users ` +
              `(total exported: ${usersExported})`,
          );
        }

        // Update lastUserDoc for pagination
        lastUserDoc = userBatchSnapshot.docs[userBatchSnapshot.docs.length - 1];

        // If we got fewer than USER_BATCH_SIZE, we're done
        if (userBatchSnapshot.size < USER_BATCH_SIZE) {
          processingUsers = false;
        }
      }

      console.log(`Successfully synced ${usersExported} users to ${usersSheetName} sheet`);
    } catch (usersError) {
      console.error("Error exporting users to Google Sheets:", usersError);
      // Don't throw - allow main metrics calculation to succeed even if users export fails
    }

    // Export all events to Events sheet (processed in batches to reduce memory usage)
    let eventsExported = 0;
    try {
      console.log("Starting events export to Google Sheets");

      // Check if Events sheet exists, create if missing
      const eventsSheetName = "Events";
      let eventsSheetExists = false;

      try {
        const spreadsheet = await sheets.spreadsheets.get({
          spreadsheetId: sheetId,
        });

        eventsSheetExists = spreadsheet.data.sheets.some(
            (sheet) => sheet.properties.title === eventsSheetName,
        );
      } catch (error) {
        console.warn(`Error checking for Events sheet: ${error.message}`);
      }

      if (!eventsSheetExists) {
        console.log(`Creating ${eventsSheetName} sheet`);
        await rateLimitedSheetsCall(
            () => sheets.spreadsheets.batchUpdate({
              spreadsheetId: sheetId,
              resource: {
                requests: [
                  {
                    addSheet: {
                      properties: {
                        title: eventsSheetName,
                      },
                    },
                  },
                ],
              },
            }),
            1000, // 1 second delay
        );
        console.log(`Successfully created ${eventsSheetName} sheet`);
      }

      // Clear existing data from Events sheet
      const eventsClearRange = `${eventsSheetName}!A1:Z100000`;
      await rateLimitedSheetsCall(
          () => sheets.spreadsheets.values.clear({
            spreadsheetId: sheetId,
            range: eventsClearRange,
          }),
          1000, // 1 second delay
      );
      console.log(`Cleared existing data from ${eventsSheetName} sheet`);

      // Write header row first
      const eventsHeaderRow = [
        [
          "Event ID",
          "Title",
          "Country Code",
          "City",
          "Event Source Name",
          "Image Count",
          "Is Duplicate",
          "Is Hidden",
          "Is Date Only",
          "Is Native",
          "Has Website",
          "Has Location",
          "Spot Count",
          "Spot List Count",
          "Contributor Count",
          "Created From Create Native",
          "Start At",
          "End At",
          "Time Zone",
          "Created At",
          "Updated At",
        ],
      ];
      await rateLimitedSheetsCall(
          () => sheets.spreadsheets.values.update({
            spreadsheetId: sheetId,
            range: `${eventsSheetName}!A1`,
            valueInputOption: "RAW",
            resource: {
              values: eventsHeaderRow,
            },
          }),
          1000, // 1 second delay
      );

      // Process events in batches to reduce memory usage
      const EVENT_BATCH_SIZE = 500; // Process 500 events at a time
      let lastEventDoc = null;
      let eventBatchNumber = 0;
      let currentEventRow = 2; // Start at row 2 (row 1 is header)

      // Format dates helper function
      const formatEventDate = (timestamp) => {
        if (!timestamp) return "";
        const date = timestamp.toDate ? timestamp.toDate() : new Date(timestamp);
        return date.toISOString();
      };

      let processingEvents = true;
      while (processingEvents) {
        eventBatchNumber++;
        console.log(`Processing event batch ${eventBatchNumber}...`);

        // Build query for next batch
        let eventQuery = db.collection("events").limit(EVENT_BATCH_SIZE);
        if (lastEventDoc) {
          eventQuery = eventQuery.startAfter(lastEventDoc);
        }

        const eventBatchSnapshot = await eventQuery.get();

        if (eventBatchSnapshot.empty) {
          console.log(
              `No more events to process. Completed ${eventBatchNumber - 1} batches.`,
          );
          processingEvents = false;
          continue;
        }

        console.log(
            `Event batch ${eventBatchNumber}: Processing ${eventBatchSnapshot.size} events...`,
        );

        // Prepare batch data
        const eventBatchData = [];
        eventBatchSnapshot.forEach((doc) => {
          const eventData = doc.data();

          // Extract and format fields
          const imageUrls = eventData.imageUrls || [];
          const imageCount = Array.isArray(imageUrls) ? imageUrls.length : 0;
          const isDuplicate = eventData.duplicateOf != null;
          const isHidden = eventData.hidden === true;
          const isDateOnly = eventData.isDateOnly === true;
          const eventSourceId = typeof eventData.eventSourceId === "string" ?
            eventData.eventSourceId.trim() :
            "";
          const isNative = eventSourceId.length === 0;
          const hasWebsite = !!(eventData.websiteUrl && eventData.websiteUrl !== "");
          const hasLocation = eventData.latitude != null && eventData.longitude != null;
          const spotIds = eventData.spotIds || [];
          const spotCount = Array.isArray(spotIds) ? spotIds.length : 0;
          const spotListIds = eventData.spotListIds || [];
          const spotListCount = Array.isArray(spotListIds) ? spotListIds.length : 0;
          const contributors = eventData.contributors || [];
          const contributorCount = Array.isArray(contributors) ? contributors.length : 0;
          const createdFromCreateNative = eventData.createdFromCreateNative === true;

          eventBatchData.push([
            doc.id, // Event ID
            eventData.title || "", // Title
            eventData.countryCode || "", // Country Code
            eventData.city || "", // City
            eventData.eventSourceName || "", // Event Source Name
            imageCount, // Image Count
            isDuplicate, // Is Duplicate
            isHidden, // Is Hidden
            isDateOnly, // Is Date Only
            isNative, // Is Native
            hasWebsite, // Has Website
            hasLocation, // Has Location
            spotCount, // Spot Count
            spotListCount, // Spot List Count
            contributorCount, // Contributor Count
            createdFromCreateNative, // Created From Create Native
            formatEventDate(eventData.startAt), // Start At
            formatEventDate(eventData.endAt), // End At
            eventData.timeZone || "", // Time Zone
            formatEventDate(eventData.createdAt), // Created At
            formatEventDate(eventData.updatedAt), // Updated At
          ]);
        });

        // Write batch to Google Sheets
        if (eventBatchData.length > 0) {
          await rateLimitedSheetsCall(
              () => sheets.spreadsheets.values.update({
                spreadsheetId: sheetId,
                range: `${eventsSheetName}!A${currentEventRow}`,
                valueInputOption: "RAW",
                resource: {
                  values: eventBatchData,
                },
              }),
              1000, // 1 second delay between batches
          );

          eventsExported += eventBatchData.length;
          currentEventRow += eventBatchData.length;

          console.log(
              `Event batch ${eventBatchNumber}: Wrote ${eventBatchData.length} events ` +
              `(total exported: ${eventsExported})`,
          );
        }

        // Update lastEventDoc for pagination
        lastEventDoc = eventBatchSnapshot.docs[eventBatchSnapshot.docs.length - 1];

        // If we got fewer than EVENT_BATCH_SIZE, we're done
        if (eventBatchSnapshot.size < EVENT_BATCH_SIZE) {
          processingEvents = false;
        }
      }

      console.log(`Successfully synced ${eventsExported} events to ${eventsSheetName} sheet`);
    } catch (eventsError) {
      console.error("Error exporting events to Google Sheets:", eventsError);
      // Don't throw - allow main metrics calculation to succeed even if events export fails
    }

    console.log("User activity metrics calculation completed successfully");

    return {
      success: true,
      date: dateString,
      metrics: {dau, wau, mau},
      rowsSynced: sheetData.length,
      spotsExported: spotsExported,
      usersExported: usersExported,
      eventsExported: eventsExported,
    };
  } catch (error) {
    console.error("Error in user activity metrics calculation:", error);
    // Store error in Firestore for monitoring
    try {
      await db.collection("userActivityMetrics").doc(dateString).set({
        date: Timestamp.fromDate(targetDate),
        error: error.message,
        errorAt: Timestamp.fromDate(new Date()),
      }, {merge: true});
    } catch (firestoreError) {
      console.error("Failed to store error in Firestore:", firestoreError);
    }
    throw error;
  }
}

/**
 * Scheduled function to calculate and store user activity metrics (DAU/WAU/MAU)
 * Runs at 1 minute after midnight UTC every day
 * Stores metrics in Firestore and syncs to Google Sheets
 * Uses yesterday's date since it calculates metrics for the last 24 hours
 */
exports.calculateUserActivityMetrics = onSchedule(
    {
      schedule: "every day 00:01",
      timeZone: "UTC",
      region: "europe-west1",
      memory: "512MiB",
      timeoutSeconds: 1800, // 30 minutes (max for scheduled functions)
      secrets: ["GOOGLE_SHEETS_SERVICE_ACCOUNT", "GOOGLE_SHEET_ID"],
    },
    async () => {
      return await calculateUserActivityMetrics(true); // Use yesterday's date for scheduled runs
    },
);

/**
 * Callable function to manually trigger user activity metrics calculation
 * Useful for testing without waiting for the scheduled run
 * Requires admin authentication
 */
exports.testCalculateUserActivityMetrics = onCall(
    {
      region: "europe-west1",
      timeoutSeconds: 1800, // 30 minutes (same as scheduled function)
      memory: "512MiB",
      secrets: ["GOOGLE_SHEETS_SERVICE_ACCOUNT", "GOOGLE_SHEET_ID"],
    },
    async (request) => {
      await ensureAdmin(request);
      console.log(`Manual metrics calculation triggered by admin: ${request.auth.uid}`);
      const result = await calculateUserActivityMetrics();
      return result;
    },
);

/**
 * Moderator function to find potential duplicate spots within ~50m of each other
 * Compares spots from one source against spots from other sources using geo bounds,
 * then calculates actual distance
 */
exports.findDuplicateSpots = onCall(
    {
      region: "europe-west1",
      timeoutSeconds: 540, // 9 minutes max
      memory: "1GiB",
    },
    async (request) => {
      try {
        await ensureModerator(request);
        const {
          sourceId,
          maxDistanceMeters = 50,
          maxPairs = 1000,
          includeWithinSourceClusters = false,
        } = request.data || {};

        if (!sourceId) {
          throw new Error("sourceId is required");
        }

        console.log(
            `Finding potential duplicate spots for source: ${sourceId} ` +
            `(max distance: ${maxDistanceMeters}m, within-source clusters: ${includeWithinSourceClusters})`,
        );

        // Get the source name
        let sourceName = sourceId;
        try {
          const sourceDoc = await db.collection("syncSources").doc(sourceId).get();
          if (sourceDoc.exists) {
            sourceName = sourceDoc.data().name || sourceId;
          }
        } catch (error) {
          console.warn(`Could not fetch source name for ${sourceId}:`, error.message);
        }

        // Get all spots from the selected source (excluding already-marked duplicates)
        const sourceSpotsSnapshot = await db
            .collection("spots")
            .where("spotSource", "==", sourceId)
            .where("hidden", "==", false)
            .where("duplicateOf", "==", null)
            .get();

        console.log(`Found ${sourceSpotsSnapshot.size} spots from source ${sourceId}`);

        const duplicatePairs = [];
        const seenPairKeys = new Set();
        let spotsChecked = 0;
        let spotsSkipped = 0;

        // Process each spot from the source
        for (const sourceSpotDoc of sourceSpotsSnapshot.docs) {
          const sourceSpot = sourceSpotDoc.data();
          const sourceLat = sourceSpot.latitude;
          const sourceLon = sourceSpot.longitude;

          // Skip spots without valid coordinates
          if (typeof sourceLat !== "number" || typeof sourceLon !== "number") {
            spotsSkipped++;
            continue;
          }

          spotsChecked++;

          // Calculate bounding box for this spot
          const bounds = calculateBounds(sourceLat, sourceLon, maxDistanceMeters);

          // Normalize longitude for dateline crossing
          const normalizeLongitude = (lng) => {
            const normalized = ((lng + 180) % 360 + 360) % 360 - 180;
            return normalized;
          };

          const normalizedMinLng = normalizeLongitude(bounds.minLng);
          const normalizedMaxLng = normalizeLongitude(bounds.maxLng);
          const crossesDateline = normalizedMinLng > normalizedMaxLng;

          // Build query function
          const buildQuery = (lngMin, lngMax) => {
            const query = db
                .collection("spots")
                .where("duplicateOf", "==", null)
                .where("hidden", "==", false)
                .where("latitude", ">=", bounds.minLat)
                .where("latitude", "<=", bounds.maxLat)
                .where("longitude", ">=", lngMin)
                .where("longitude", "<=", lngMax);

            // Note: We filter out spots from the same source in memory
            // since Firestore doesn't support != queries efficiently

            return query;
          };

          // Execute query(ies)
          let candidateSpots = [];
          if (crossesDateline) {
            // Query both sides of dateline
            const [snap1, snap2] = await Promise.all([
              buildQuery(normalizedMinLng, 180).get(),
              buildQuery(-180, normalizedMaxLng).get(),
            ]);
            candidateSpots = [
              ...snap1.docs.map((d) => ({id: d.id, ...d.data()})),
              ...snap2.docs.map((d) => ({id: d.id, ...d.data()})),
            ];
          } else {
            const snap = await buildQuery(normalizedMinLng, normalizedMaxLng).get();
            candidateSpots = snap.docs.map((d) => ({id: d.id, ...d.data()}));
          }

          // Calculate actual distance and filter
          for (const candidate of candidateSpots) {
            const candidateLat = candidate.latitude;
            const candidateLon = candidate.longitude;

            if (typeof candidateLat !== "number" || typeof candidateLon !== "number") {
              continue;
            }

            // Skip if same spot
            if (candidate.id === sourceSpotDoc.id) {
              continue;
            }

            const candidateFromSameSource = candidate.spotSource === sourceId;
            if (candidateFromSameSource && !includeWithinSourceClusters) {
              continue;
            }

            const pairKey = [sourceSpotDoc.id, candidate.id].sort().join("|");
            if (seenPairKeys.has(pairKey)) {
              continue;
            }

            // Calculate actual distance
            const distance = calculateDistance(
                sourceLat,
                sourceLon,
                candidateLat,
                candidateLon,
            );

            if (distance <= maxDistanceMeters) {
              seenPairKeys.add(pairKey);
              duplicatePairs.push({
                spot1: {
                  id: sourceSpotDoc.id,
                  name: sourceSpot.name || "",
                  latitude: sourceLat,
                  longitude: sourceLon,
                  address: sourceSpot.address ?? null,
                  city: sourceSpot.city ?? null,
                  countryCode: sourceSpot.countryCode ?? null,
                  spotSource: sourceSpot.spotSource ?? null,
                  spotSourceName: sourceSpot.spotSourceName ?? null,
                  hasImages: (sourceSpot.imageUrls || []).length > 0,
                },
                spot2: {
                  id: candidate.id,
                  name: candidate.name || "",
                  latitude: candidateLat,
                  longitude: candidateLon,
                  address: candidate.address ?? null,
                  city: candidate.city ?? null,
                  countryCode: candidate.countryCode ?? null,
                  spotSource: candidate.spotSource ?? null,
                  spotSourceName: candidate.spotSourceName ?? null,
                  hasImages: (candidate.imageUrls || []).length > 0,
                },
                distanceMeters: Math.round(distance),
              });

              // Limit results to prevent timeout
              if (duplicatePairs.length >= maxPairs) {
                console.log(`Reached max pairs limit (${maxPairs}), stopping`);
                break;
              }
            }
          }

          // Stop if we've reached the limit
          if (duplicatePairs.length >= maxPairs) {
            break;
          }
        }

        // Sort by distance (closest first)
        duplicatePairs.sort((a, b) => a.distanceMeters - b.distanceMeters);

        // Generate run ID
        const runId = db.collection("duplicateDetectionResults").doc().id;

        // Store results in Firestore
        const resultData = {
          runId: runId,
          sourceId: sourceId,
          sourceName: sourceName,
          includeWithinSourceClusters: includeWithinSourceClusters,
          createdAt: FieldValue.serverTimestamp(),
          stats: {
            spotsChecked: spotsChecked,
            spotsSkipped: spotsSkipped,
            pairsFound: duplicatePairs.length,
          },
          pairs: duplicatePairs,
        };

        await db.collection("duplicateDetectionResults").doc(runId).set(resultData);

        console.log(`Found ${duplicatePairs.length} potential duplicate pairs (checked ${spotsChecked} spots, skipped ${spotsSkipped})`);

        return {
          success: true,
          runId: runId,
          pairsFound: duplicatePairs.length,
          spotsChecked: spotsChecked,
          spotsSkipped: spotsSkipped,
        };
      } catch (error) {
        console.error("Error finding potential duplicates:", error);
        throw new Error(`Failed to find potential duplicates: ${error.message}`);
      }
    },
);

// ========== Spot Details API (external clients) + MCP ==========
const spotApi = createSpotApi({
  db,
  bucket,
  FieldValue,
  executeSearchSpotsByTitle,
  executeTopSpotsInBoundsQuery,
});

const eventApi = createEventApi({db, bucket});
const eventDraftApi = createEventDraftApi({db, FieldValue});

/**
 * Public API - spots, spot lists, events and event drafts under /api/v1.
 * Only drafts can be written. Routes and the
 * grant each one needs are in lib/api-routes.js.
 * Requires X-API-Key or Authorization: Bearer.
 */
exports.getSpotByApi = onRequest(
    {
      region: "europe-west1",
      cors: true,
    },
    async (req, res) => {
      try {
        const path = (req.path || req.url || "/").split("?")[0];
        const route = matchApiRoute(path, req.method);
        const allowed = allowedApiMethods(path);
        if (!route && allowed.length > 0) {
          res.status(405).set("Allow", allowed.join(", "))
              .json({error: "Method not allowed"});
          return;
        }
        if (!route) {
          res.status(404).json({error: "Not found"});
          return;
        }

        const client = await spotApi.authenticateApiClient(req);
        const {clientId, grants} = client;
        requireApiGrant(grants, route.grant);

        const q = req.query || {};
        let result;
        let status = 200;
        if (route.name === "listSpotListSpots") {
          result = await spotApi.listSpotsForSpotList(route.id);
        } else if (route.name === "getEvent") {
          result = await eventApi.getEventForApi(route.id);
        } else if (route.name === "searchEvents") {
          result = await eventApi.searchEventsForApi(q);
        } else if (route.name === "createEventDraft") {
          const {draft, created} = await eventDraftApi.createEventDraft(
              client, req.body, req.get("Idempotency-Key"),
          );
          result = draft;
          status = created ? 201 : 200;
        } else if (route.name === "updateEventDraft") {
          result = await eventDraftApi.updateEventDraft(
              client, route.id, req.body,
          );
        } else if (route.name === "getEventDraft") {
          result = await eventDraftApi.getEventDraft(client, route.id);
        } else if (route.name === "listEventDrafts") {
          result = await eventDraftApi.listEventDrafts(client);
        } else if (route.name === "searchSpots") {
          const searchQ = typeof q.q === "string" ? q.q.trim() : "";
          const minLat = typeof q.minLat === "string" ? parseFloat(q.minLat) : NaN;
          const maxLat = typeof q.maxLat === "string" ? parseFloat(q.maxLat) : NaN;
          const minLng = typeof q.minLng === "string" ? parseFloat(q.minLng) : NaN;
          const maxLng = typeof q.maxLng === "string" ? parseFloat(q.maxLng) : NaN;
          const parsedLimit = Number(q.limit);
          result = await spotApi.searchSpotsForApi({
            query: searchQ,
            limit: Number.isFinite(parsedLimit) ? parsedLimit :
              (searchQ.length >= 2 ? 20 : 100),
            minLat,
            maxLat,
            minLng,
            maxLng,
          });
        } else {
          result = await spotApi.getSpotForApi(route.id);
        }

        await spotApi.recordApiClientUsage(clientId);
        res.set("Content-Type", "application/json; charset=utf-8");
        res.status(status).json(result);
      } catch (error) {
        if (error instanceof SpotApiError) {
          res.status(error.status).json({error: error.message});
          return;
        }
        console.error("getSpotByApi error:", error);
        res.status(500).json({error: "Internal server error"});
      }
    },
);

/**
 * Hosted MCP (Streamable HTTP, JSON responses) at /mcp.
 * Same API-key auth, grants and data as the REST API (/api/v1).
 */
exports.mcpServer = onRequest(
    {
      region: "europe-west1",
      cors: true,
    },
    createMcpHandler(spotApi, eventApi, eventDraftApi),
);

// A draft's photos go when the draft does: submitted, deleted, or removed with
// the account.
exports.onUserDraftDeleted = onDocumentDeleted(
    {document: "users/{userId}/drafts/{draftId}", region: "europe-west1"},
    async (event) => {
      const {userId, draftId} = event.params;
      await bucket.deleteFiles({prefix: `userDrafts/${userId}/${draftId}/`});
    },
);

/**
 * The user whose drafts an API key may write, from an email an admin typed.
 * @param {*} email
 * @return {Promise<string|null>} Null unlinks the key.
 */
async function draftsUserIdFromEmail(email) {
  if (email === null) return null;
  if (typeof email !== "string" || !email.trim()) {
    throw new Error("draftsUserEmail must be an email address");
  }
  try {
    return (await firebaseAuth.getUserByEmail(email.trim())).uid;
  } catch (error) {
    if (error && error.code === "auth/user-not-found") {
      throw new Error(`No user has the email address ${email.trim()}`);
    }
    throw error;
  }
}

/**
 * @param {string|null|undefined} uid
 * @return {Promise<string|null>}
 */
async function draftsUserEmailOf(uid) {
  if (!uid) return null;
  try {
    return (await firebaseAuth.getUser(uid)).email || null;
  } catch (error) {
    console.warn("API client's linked user not found:", {uid, err: error});
    return null;
  }
}

/**
 * @param {string[]} grants
 * @param {string|null|undefined} draftsUserId
 */
function assertDraftsUserLinked(grants, draftsUserId) {
  if (grants.includes(API_GRANT_EVENT_DRAFTS) && !draftsUserId) {
    throw new Error("The event-drafts grant needs a linked user");
  }
}

// Admin callables for API client management
exports.getApiClients = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const clientsSnap = await db.collection(API_CLIENTS_COLLECTION)
        .orderBy("createdAt", "desc")
        .get();

    const clients = [];
    const now = new Date();
    const thirtyDaysAgo = new Date(now);
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    for (const doc of clientsSnap.docs) {
      const d = doc.data();
      const usageSnap = await db.collection(API_CLIENTS_COLLECTION)
          .doc(doc.id)
          .collection("usage")
          .get();

      let totalCalls = 0;
      let last7Days = 0;
      let last30Days = 0;
      for (const u of usageSnap.docs) {
        const uData = u.data();
        const count = uData.count || 0;
        totalCalls += count;
        const dateStr = u.id;
        if (dateStr >= thirtyDaysAgo.toISOString().slice(0, 10)) {
          last30Days += count;
        }
        const sevenDaysAgo = new Date(now);
        sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);
        if (dateStr >= sevenDaysAgo.toISOString().slice(0, 10)) {
          last7Days += count;
        }
      }

      clients.push({
        id: doc.id,
        name: d.name || "",
        active: d.active !== false,
        grants: grantsOfApiClient(d),
        draftsUserEmail: await draftsUserEmailOf(d.draftsUserId),
        createdAt: d.createdAt?.toDate?.()?.toISOString?.() || null,
        createdBy: d.createdBy || null,
        lastUsedAt: d.lastUsedAt?.toDate?.()?.toISOString?.() || null,
        totalCalls,
        last7Days,
        last30Days,
      });
    }
    return {clients};
  } catch (error) {
    console.error("getApiClients error:", error);
    throw new Error(`Failed to list API clients: ${error.message}`);
  }
});

/**
 * Admin: list in-app notification docs across all users (collection group).
 * Implemented server-side because client collection-group queries match every
 * subcollection named "notifications" in the project; stray paths without rules
 * cause permission-denied for the whole query. Admin SDK bypasses rules.
 */
exports.listInAppNotificationsForAdmin = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const rawSize = Number(request.data?.pageSize);
        const pageSize = Math.min(
            Math.max(Number.isFinite(rawSize) ? rawSize : 50, 1),
            100,
        );
        const cursor = request.data?.cursor;
        const docPath =
          cursor && typeof cursor.docPath === "string" ? cursor.docPath : null;

        // Collection-group orderBy(createdAt) needs a fieldOverride on
        // notifications.createdAt with queryScope COLLECTION_GROUP. That
        // override must also keep COLLECTION indexes; otherwise it replaces
        // automatic single-field indexes and breaks users/{uid}/notifications
        // inbox queries.
        let query = db.collectionGroup("notifications")
            .orderBy("createdAt", "desc")
            .limit(pageSize + 1);

        if (docPath) {
          const cursorDoc = await db.doc(docPath).get();
          if (cursorDoc.exists) {
            query = query.startAfter(cursorDoc);
          }
        }

        const snap = await query.get();
        const hasMore = snap.docs.length > pageSize;
        const pageDocs = hasMore ? snap.docs.slice(0, pageSize) : snap.docs;

        const notifications = pageDocs.map((d) => {
          const parent = d.ref.parent.parent;
          return {
            path: d.ref.path,
            recipientUserId: parent ? parent.id : "",
            data: serializeInAppNotificationForAdminClient(d.data()),
          };
        });

        const nextCursor =
          hasMore && pageDocs.length > 0 ?
            {docPath: pageDocs[pageDocs.length - 1].ref.path} :
            null;

        return {notifications, hasMore, nextCursor};
      } catch (error) {
        console.error("listInAppNotificationsForAdmin error:", error);
        const hint =
          error && String(error.message || "").includes("FAILED_PRECONDITION") ?
            " Deploy firestore.indexes.json fieldOverrides for collection " +
            "group `notifications` on `createdAt` (COLLECTION_GROUP DESC, " +
            "and keep COLLECTION indexes so per-user inboxes still work)." :
            "";
        throw new Error(`Failed to list notifications: ${error.message}${hint}`);
      }
    },
);

/**
 * @param {FirebaseFirestore.DocumentData|undefined} data
 * @return {Object}
 */
function serializeInAppNotificationForAdminClient(data) {
  if (!data) {
    return {};
  }
  const createdAt = data.createdAt;
  let createdAtMillis = null;
  if (createdAt && typeof createdAt.toMillis === "function") {
    createdAtMillis = createdAt.toMillis();
  }
  return {
    title: data.title,
    body: data.body,
    notificationKind: data.notificationKind,
    templateArgs: data.templateArgs || null,
    deeplinkKind: data.deeplinkKind,
    deeplinkId: data.deeplinkId,
    read: data.read === true,
    createdAtMillis,
  };
}

/**
 * @param {*} ts Firestore Timestamp or undefined
 * @return {number|null}
 */
function firestoreTimestampToMillis(ts) {
  if (ts && typeof ts.toMillis === "function") {
    return ts.toMillis();
  }
  return null;
}

/**
 * Sanitized push subscription for admin UI (no full FCM token).
 * @param {string} docId
 * @param {FirebaseFirestore.DocumentData|undefined} data
 * @return {Object}
 */
function serializePushSubscriptionForAdmin(docId, data) {
  if (!data) {
    return {id: docId};
  }
  // Admin UI shows the tail of the send target (same preference as
  // pushTargetFromSubscription: token, then FID).
  const rawToken = typeof data.token === "string" ? data.token : "";
  const token = rawToken || (typeof data.fid === "string" ? data.fid : "");
  const tokenSuffix = token.length >= 8 ? token.slice(-8) : (token.length > 0 ? token : null);
  return {
    id: docId,
    installationId: data.installationId || docId,
    enabled: data.enabled === true,
    platform: data.platform || null,
    permission: data.permission || null,
    tokenSuffix,
    userAgent: typeof data.userAgent === "string" ?
      data.userAgent.slice(0, 300) :
      null,
    isMobileDevice: data.isMobileDevice === true,
    isAndroid: data.isAndroid === true,
    isIOS: data.isIOS === true,
    isRunningAsPWA: data.isRunningAsPWA === true,
    isRunningInBrowser: data.isRunningInBrowser === true,
    updatedAtMillis: firestoreTimestampToMillis(data.updatedAt),
    lastSeenAtMillis: firestoreTimestampToMillis(data.lastSeenAt),
  };
}

/** Default notification click-through when admin leaves the link blank. */
const DEFAULT_NOTIFICATION_CLICK_LINK =
    "https://parkour.spot/profile/notifications";

const MAX_NOTIFICATION_CLICK_LINK_LENGTH = 2048;
const MAX_NOTIFICATION_MEDIA_URL_LENGTH = 2048;

/**
 * Normalize and validate admin-provided web push click URL.
 * @param {string} trimmed non-empty trimmed URL string
 * @return {string}
 */
function normalizeAdminNotificationClickLink(trimmed) {
  if (trimmed.length > MAX_NOTIFICATION_CLICK_LINK_LENGTH) {
    throw new HttpsError(
        "invalid-argument",
        "notification click link is too long",
    );
  }
  let parsed;
  try {
    parsed = new URL(trimmed);
  } catch (e) {
    throw new HttpsError(
        "invalid-argument",
        "notification click link must be a valid URL",
    );
  }
  if (parsed.protocol === "https:") {
    return parsed.toString();
  }
  if (parsed.protocol === "http:" &&
      (parsed.hostname === "localhost" || parsed.hostname === "127.0.0.1")) {
    return parsed.toString();
  }
  throw new HttpsError(
      "invalid-argument",
      "notification click link must use https (or http on localhost only)",
  );
}

/**
 * Normalize optional media URL fields for web push notification rendering.
 * Empty strings are treated as absent.
 * @param {*} raw
 * @param {string} fieldName
 * @return {string|undefined}
 */
function normalizeOptionalNotificationMediaUrl(raw, fieldName) {
  if (typeof raw !== "string") {
    return undefined;
  }
  const trimmed = raw.trim();
  if (!trimmed) {
    return undefined;
  }
  if (trimmed.length > MAX_NOTIFICATION_MEDIA_URL_LENGTH) {
    throw new HttpsError(
        "invalid-argument",
        `${fieldName} is too long`,
    );
  }
  let parsed;
  try {
    parsed = new URL(trimmed);
  } catch (e) {
    throw new HttpsError(
        "invalid-argument",
        `${fieldName} must be a valid URL`,
    );
  }
  if (parsed.protocol === "https:") {
    return parsed.toString();
  }
  if (parsed.protocol === "http:" &&
      (parsed.hostname === "localhost" || parsed.hostname === "127.0.0.1")) {
    return parsed.toString();
  }
  throw new HttpsError(
      "invalid-argument",
      `${fieldName} must use https (or http on localhost only)`,
  );
}

/**
 * Admin: list a user's web push subscription docs (Admin SDK).
 */
exports.listPushSubscriptionsForAdmin = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const targetUid = request.data?.targetUid;
        if (!targetUid || typeof targetUid !== "string" ||
            targetUid.length < 1 || targetUid.length > 128) {
          throw new HttpsError("invalid-argument", "targetUid is required");
        }
        const snap = await db.collection("users").doc(targetUid)
            .collection("pushSubscriptions")
            .limit(100)
            .get();
        const subscriptions = snap.docs
            .map((d) => serializePushSubscriptionForAdmin(d.id, d.data()))
            .sort((a, b) =>
              (b.updatedAtMillis || 0) - (a.updatedAtMillis || 0),
            );
        return {subscriptions, targetUid};
      } catch (error) {
        console.error("listPushSubscriptionsForAdmin error:", error);
        if (error instanceof HttpsError) {
          throw error;
        }
        throw new HttpsError(
            "internal",
            error && error.message ?
              `Failed to list push subscriptions: ${error.message}` :
              "Failed to list push subscriptions",
        );
      }
    },
);

/**
 * Admin: send an FCM notification to selected subscription tokens for a user.
 */
exports.sendWebPushToUserSubscriptions = onCall(
    {region: "europe-west1"},
    async (request) => {
      try {
        await ensureAdmin(request);
        const targetUid = request.data?.targetUid;
        const subscriptionIdsRaw = request.data?.subscriptionIds;
        const titleRaw = request.data?.title;
        const bodyRaw = request.data?.body;
        const notificationClickLinkRaw = request.data?.notificationClickLink;
        const notificationIconUrlRaw = request.data?.notificationIconUrl;
        const notificationBadgeUrlRaw = request.data?.notificationBadgeUrl;
        const notificationImageUrlRaw = request.data?.notificationImageUrl;

        if (!targetUid || typeof targetUid !== "string" ||
            targetUid.length < 1 || targetUid.length > 128) {
          throw new HttpsError("invalid-argument", "targetUid is required");
        }
        if (!Array.isArray(subscriptionIdsRaw) || subscriptionIdsRaw.length === 0) {
          throw new HttpsError(
              "invalid-argument",
              "subscriptionIds must be a non-empty array",
          );
        }
        if (subscriptionIdsRaw.length > 20) {
          throw new HttpsError(
              "invalid-argument",
              "At most 20 subscriptions per request",
          );
        }
        if (typeof titleRaw !== "string" || titleRaw.trim().length === 0) {
          throw new HttpsError("invalid-argument", "title is required");
        }
        if (typeof bodyRaw !== "string" || bodyRaw.trim().length === 0) {
          throw new HttpsError("invalid-argument", "body is required");
        }

        const title = titleRaw.trim().slice(0, 200);
        const body = bodyRaw.trim().slice(0, 1000);
        let clickLink = DEFAULT_NOTIFICATION_CLICK_LINK;
        if (typeof notificationClickLinkRaw === "string" &&
            notificationClickLinkRaw.trim().length > 0) {
          clickLink = normalizeAdminNotificationClickLink(
              notificationClickLinkRaw.trim(),
          );
        }
        const iconUrl =
            normalizeOptionalNotificationMediaUrl(
                notificationIconUrlRaw,
                "notification icon URL",
            ) || DEFAULT_NOTIFICATION_ICON_URL;
        const badgeUrl =
            normalizeOptionalNotificationMediaUrl(
                notificationBadgeUrlRaw,
                "notification badge URL",
            ) || DEFAULT_NOTIFICATION_BADGE_URL;
        const imageUrl = normalizeOptionalNotificationMediaUrl(
            notificationImageUrlRaw,
            "notification image URL",
        );

        /** @type {{id: string, fid?: string, token?: string, platform?: *}[]} */
        const targets = [];
        /** @type {{id: string, reason: string}[]} */
        const skipped = [];

        for (const sid of subscriptionIdsRaw) {
          if (typeof sid !== "string" || sid.length < 1 || sid.length > 128) {
            skipped.push({id: String(sid), reason: "invalid_id"});
            continue;
          }
          const doc = await db.collection("users").doc(targetUid)
              .collection("pushSubscriptions")
              .doc(sid)
              .get();
          if (!doc.exists) {
            skipped.push({id: sid, reason: "not_found"});
            continue;
          }
          const data = doc.data() || {};
          if (data.enabled !== true) {
            skipped.push({id: sid, reason: "disabled"});
            continue;
          }
          const target = pushTargetFromSubscription(data);
          if (!target) {
            skipped.push({id: sid, reason: "no_token"});
            continue;
          }
          targets.push({id: sid, ...target, platform: data.platform});
        }

        if (targets.length === 0) {
          return {
            successCount: 0,
            failureCount: 0,
            skipped,
            failures: [],
          };
        }

        const sendResult = await sendWebPushToTargets({
          db,
          FieldValue,
          messaging: getMessaging(),
          uid: targetUid,
          targets: targets.map((t) => ({
            id: t.id,
            fid: t.fid,
            token: t.token,
            title,
            body,
            platform: t.platform,
          })),
          clickLink,
          iconUrl,
          badgeUrl,
          imageUrl,
        });

        return {
          successCount: sendResult.successCount,
          failureCount: sendResult.failureCount,
          skipped,
          failures: sendResult.failures,
          clickLink,
          iconUrl,
          badgeUrl,
          ...(imageUrl ? {imageUrl} : {}),
          deactivatedSubscriptionIds: sendResult.deactivatedSubscriptionIds,
        };
      } catch (error) {
        console.error("sendWebPushToUserSubscriptions error:", error);
        if (error instanceof HttpsError) {
          throw error;
        }
        throw new HttpsError(
            "internal",
            error && error.message ?
              `Failed to send web push: ${error.message}` :
              "Failed to send web push",
        );
      }
    },
);

exports.createApiClient = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const {name, grants: rawGrants, draftsUserEmail} = request.data || {};
    if (!name || typeof name !== "string" || name.trim().length === 0) {
      throw new Error("name is required");
    }
    const grants = rawGrants === undefined ?
      [...DEFAULT_API_GRANTS] :
      parseGrantsInput(rawGrants);
    const draftsUserId = draftsUserEmail === undefined ?
      null :
      await draftsUserIdFromEmail(draftsUserEmail);
    assertDraftsUserLinked(grants, draftsUserId);
    const apiKey = generateApiKey();
    const apiKeyHash = hashApiKey(apiKey);
    const clientRef = db.collection(API_CLIENTS_COLLECTION).doc();

    await clientRef.set({
      name: name.trim(),
      apiKeyHash,
      active: true,
      grants,
      draftsUserId,
      createdAt: FieldValue.serverTimestamp(),
      createdBy: request.auth?.uid || null,
    });

    const actor = await resolveAuditActor(db, request);
    await writeAuditLog(db, FieldValue, {
      action: "apiClientCreate",
      userId: actor.userId,
      userName: actor.userName,
      metadata: {
        clientId: clientRef.id,
        name: name.trim(),
        grants,
        draftsUserId,
      },
    });

    return {
      clientId: clientRef.id,
      apiKey,
      name: name.trim(),
      warning: "Save this API key. It will not be shown again.",
    };
  } catch (error) {
    console.error("createApiClient error:", error);
    throw new Error(`Failed to create API client: ${error.message}`);
  }
});

exports.updateApiClient = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const {clientId, name, active, grants, draftsUserEmail} =
      request.data || {};
    if (!clientId || typeof clientId !== "string") {
      throw new Error("clientId is required");
    }
    const updateData = {};
    if (name !== undefined) {
      if (typeof name !== "string" || name.trim().length === 0) {
        throw new Error("name must be a non-empty string");
      }
      updateData.name = name.trim();
    }
    if (active !== undefined) {
      if (typeof active !== "boolean") {
        throw new Error("active must be a boolean");
      }
      updateData.active = active;
    }
    if (grants !== undefined) {
      updateData.grants = parseGrantsInput(grants);
    }
    if (draftsUserEmail !== undefined) {
      updateData.draftsUserId = await draftsUserIdFromEmail(draftsUserEmail);
    }
    if (updateData.grants || updateData.draftsUserId !== undefined) {
      const current = (await db.collection(API_CLIENTS_COLLECTION)
          .doc(clientId).get()).data() || {};
      const next = {...current, ...updateData};
      assertDraftsUserLinked(grantsOfApiClient(next), next.draftsUserId);
    }
    if (Object.keys(updateData).length === 0) {
      return {success: true};
    }
    await db.collection(API_CLIENTS_COLLECTION).doc(clientId).update(updateData);
    const actor = await resolveAuditActor(db, request);
    await writeAuditLog(db, FieldValue, {
      action: "apiClientUpdate",
      userId: actor.userId,
      userName: actor.userName,
      metadata: {
        clientId,
        name: updateData.name || null,
        active: updateData.active !== undefined ? updateData.active : null,
        grants: updateData.grants || null,
        ...(updateData.draftsUserId !== undefined &&
          {draftsUserId: updateData.draftsUserId}),
      },
    });
    return {success: true};
  } catch (error) {
    console.error("updateApiClient error:", error);
    throw new Error(`Failed to update API client: ${error.message}`);
  }
});

exports.deleteApiClient = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const {clientId} = request.data || {};
    if (!clientId || typeof clientId !== "string") {
      throw new Error("clientId is required");
    }
    const clientRef = db.collection(API_CLIENTS_COLLECTION).doc(clientId);
    const clientSnap = await clientRef.get();
    if (!clientSnap.exists) {
      throw new Error("API client not found");
    }
    const clientName = clientSnap.data().name || null;
    // Usage history and draft idempotency keys go with it.
    await db.recursiveDelete(clientRef);
    const actor = await resolveAuditActor(db, request);
    await writeAuditLog(db, FieldValue, {
      action: "apiClientDelete",
      userId: actor.userId,
      userName: actor.userName,
      metadata: {
        clientId,
        name: clientName,
      },
    });
    return {success: true};
  } catch (error) {
    console.error("deleteApiClient error:", error);
    throw new Error(`Failed to delete API client: ${error.message}`);
  }
});

exports.regenerateApiClientKey = onCall({region: "europe-west1"}, async (request) => {
  try {
    await ensureAdmin(request);
    const {clientId} = request.data || {};
    if (!clientId || typeof clientId !== "string") {
      throw new Error("clientId is required");
    }
    const clientRef = db.collection(API_CLIENTS_COLLECTION).doc(clientId);
    const clientSnap = await clientRef.get();
    if (!clientSnap.exists) {
      throw new Error("API client not found");
    }
    const apiKey = generateApiKey();
    const apiKeyHash = hashApiKey(apiKey);
    await clientRef.update({apiKeyHash});
    return {
      apiKey,
      warning: "Save this API key. It will not be shown again. Previous key is now invalid.",
    };
  } catch (error) {
    console.error("regenerateApiClientKey error:", error);
    throw new Error(`Failed to regenerate API key: ${error.message}`);
  }
});

/**
 * Get or create the signed-in user's secret calendar subscription URL.
 */
exports.getOrCreateMyCalendarFeed = onCall(
    {region: "europe-west1"},
    async (request) => {
      if (!request.auth || !request.auth.uid) {
        throw new HttpsError(
            "unauthenticated",
            "Sign in to get your calendar feed.",
        );
      }
      try {
        const result = await getOrCreateCalendarFeed(
            db,
            FieldValue,
            request.auth.uid,
        );
        return {
          url: result.url,
          created: result.created,
        };
      } catch (error) {
        console.error("getOrCreateMyCalendarFeed error:", error);
        if (error instanceof HttpsError) throw error;
        throw new HttpsError(
            "internal",
            `Failed to get calendar feed: ${error.message}`,
        );
      }
    },
);

/**
 * Rotate the signed-in user's calendar feed token (invalidates the previous URL).
 */
exports.regenerateMyCalendarFeed = onCall(
    {region: "europe-west1"},
    async (request) => {
      if (!request.auth || !request.auth.uid) {
        throw new HttpsError(
            "unauthenticated",
            "Sign in to regenerate your calendar feed.",
        );
      }
      try {
        const result = await regenerateCalendarFeed(
            db,
            FieldValue,
            request.auth.uid,
        );
        return {url: result.url};
      } catch (error) {
        console.error("regenerateMyCalendarFeed error:", error);
        if (error instanceof HttpsError) throw error;
        throw new HttpsError(
            "internal",
            `Failed to regenerate calendar feed: ${error.message}`,
        );
      }
    },
);

/**
 * Serve a user's Going/Interested events as a secret iCal feed.
 * GET /calendar/{token}.ics
 */
exports.serveUserCalendarFeed = onRequest(
    {
      region: "europe-west1",
      cors: true,
    },
    async (req, res) => {
      try {
        if (req.method !== "GET" && req.method !== "HEAD") {
          res.status(405).set("Allow", "GET, HEAD").send("Method not allowed");
          return;
        }

        const path = (req.path || req.url || "/").split("?")[0];
        const token = extractCalendarTokenFromPath(path);
        if (!token) {
          res.status(404).type("text/plain").send("Calendar not found");
          return;
        }

        const userId = await resolveUserIdFromCalendarToken(db, token);
        if (!userId) {
          res.status(404).type("text/plain").send("Calendar not found");
          return;
        }

        const ics = await buildIcsForUser(db, userId);
        res.status(200)
            .set({
              "Content-Type": "text/calendar; charset=utf-8",
              "Cache-Control": "private, max-age=300",
              "Content-Disposition": "inline; filename=\"parkourspot-my-events.ics\"",
            });
        if (req.method === "HEAD") {
          res.end();
          return;
        }
        res.send(ics);
      } catch (error) {
        console.error("serveUserCalendarFeed error:", error);
        res.status(500).type("text/plain").send("Failed to build calendar");
      }
    },
);

/**
 * HTTP function to serve sitemaps on-demand
 * Handles requests for:
 * - /sitemap.xml (sitemap index)
 * - /sitemaps/sitemap-{country}.xml (country sitemaps)
 * - /sitemaps/sitemap-unlocated.xml, /sitemaps/sitemap-lists.xml,
 *   /sitemaps/sitemap-users.xml, /sitemaps/sitemap-events.xml
 */
exports.serveSitemap = onRequest(
    {
      region: "europe-west1",
      cors: true,
    },
    async (req, res) => {
      try {
        // Normalize path - remove query string and trailing slashes
        const path = (req.path || req.url || "/").split("?")[0].replace(/\/$/, "") || "/";

        // Extract sitemap filename from path
        let sitemapName;
        if (path === "/sitemap.xml" || path === "/sitemaps/sitemap.xml") {
          sitemapName = "sitemap.xml";
        } else if (path.startsWith("/sitemaps/")) {
          // Extract filename and decode URL encoding
          const rawFilename = path.replace("/sitemaps/", "");
          sitemapName = decodeURIComponent(rawFilename);

          // Validate filename to prevent path traversal attacks
          // sitemap.xml, sitemap-{country}.xml, sitemap-{country}-{n}.xml,
          // sitemap-unlocated.xml, sitemap-unlocated-{n}.xml,
          // sitemap-lists.xml, sitemap-lists-{n}.xml,
          // sitemap-users.xml, sitemap-users-{n}.xml,
          // sitemap-events.xml, sitemap-events-{n}.xml
          if (!/^sitemap(-(unlocated(-\d+)?|lists(-\d+)?|users(-\d+)?|events(-\d+)?|[a-z]{2}(-\d+)?))?\.xml$/.test(sitemapName)) {
            res.status(400).send("Invalid sitemap filename");
            return;
          }

          // Additional security check: ensure no path traversal sequences
          if (sitemapName.includes("..") || sitemapName.includes("/") || sitemapName.includes("\\")) {
            res.status(400).send("Invalid sitemap filename");
            return;
          }
        } else {
          res.status(404).send("Sitemap not found");
          return;
        }

        // Read sitemap from Storage
        const xml = await getSitemapFromStorage(sitemapName);

        if (!xml) {
          res.status(404).send("Sitemap not found");
          return;
        }

        // Set appropriate headers
        res.set("Content-Type", "application/xml; charset=utf-8");
        res.set("Cache-Control", "public, max-age=3600"); // Cache for 1 hour

        res.status(200).send(xml);
      } catch (error) {
        console.error("Error serving sitemap:", error);
        res.status(500).send("Error generating sitemap");
      }
    },
);
