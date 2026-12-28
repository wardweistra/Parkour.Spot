import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('nl'),
    Locale('pt'),
  ];

  /// Bottom navigation: map and search tab
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// Bottom navigation: add spot or event
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get tabAdd;

  /// Bottom navigation: profile and settings
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tabAccount;

  /// Profile: settings card title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsTitle;

  /// Account tab: settings cover language and locations of interest
  ///
  /// In en, this message translates to:
  /// **'Language and locations you care about'**
  String get profileSettingsSubtitle;

  /// Profile settings: language row label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileSettingsLanguageLabel;

  /// Profile settings: short hint for language control
  ///
  /// In en, this message translates to:
  /// **'Choose a language or follow your device settings.'**
  String get profileSettingsLanguageDescription;

  /// Use OS/browser locale resolution instead of a fixed app language
  ///
  /// In en, this message translates to:
  /// **'Automatic (English if unsupported)'**
  String get profileLanguageSystemDefault;

  /// Account tab: shown when profile could not be loaded
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile.'**
  String get profileLoadErrorDefault;

  /// Account tab error: reload on web
  ///
  /// In en, this message translates to:
  /// **'Refresh page'**
  String get profileRefreshPage;

  /// Account tab error: retry loading profile on native
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get profileRetry;

  /// Account tab signed-out: card heading
  ///
  /// In en, this message translates to:
  /// **'Log in to access your account'**
  String get profileSignInTitle;

  /// Account tab signed-out: supporting text
  ///
  /// In en, this message translates to:
  /// **'Log in to manage your spots and rate locations.'**
  String get profileSignInSubtitle;

  /// Account tab: primary sign-in button
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get profileSignInButton;

  /// Account tab: divider between sign-in and sign-up
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get profileOrDivider;

  /// Account tab: secondary sign-up button
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get profileCreateAccount;

  /// Fallback display name when missing
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get profileDefaultDisplayName;

  /// Account card subtitle linking to full profile
  ///
  /// In en, this message translates to:
  /// **'View and edit your profile'**
  String get profileViewEditSubtitle;

  /// Account tab: subtitle for the My spots row
  ///
  /// In en, this message translates to:
  /// **'Want to visit, been to, spots you added, and lists you create or save'**
  String get accountSpotListsSubtitle;

  /// Account tab row and My spots screen title
  ///
  /// In en, this message translates to:
  /// **'My spots'**
  String get mySpotsTitle;

  /// Account tab row and My activities hub screen title
  ///
  /// In en, this message translates to:
  /// **'My activities'**
  String get myActivitiesTitle;

  /// Account tab: subtitle for the My activities row
  ///
  /// In en, this message translates to:
  /// **'Events you\'re going to, planned sessions, and calendar sync'**
  String get accountMyActivitiesSubtitle;

  /// My activities hub when signed out
  ///
  /// In en, this message translates to:
  /// **'Log in to see your events and sessions'**
  String get myActivitiesHubSignInPrompt;

  /// Account tab row and My sessions screen title
  ///
  /// In en, this message translates to:
  /// **'My sessions'**
  String get mySessionsTitle;

  /// Account tab row and My events screen title
  ///
  /// In en, this message translates to:
  /// **'My events'**
  String get myEventsTitle;

  /// Account tab: subtitle for the My events row
  ///
  /// In en, this message translates to:
  /// **'Events you\'re going to or interested in'**
  String get accountMyEventsSubtitle;

  /// RSVP status: user plans to attend the event
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get eventInterestGoing;

  /// RSVP status: user is considering the event
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get eventInterestInterested;

  /// RSVP status for a past event: user marked Going
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get eventInterestAttended;

  /// Event detail Going button with public total
  ///
  /// In en, this message translates to:
  /// **'Going ({count})'**
  String eventInterestGoingLabel(int count);

  /// Event detail Interested button with public total
  ///
  /// In en, this message translates to:
  /// **'Interested ({count})'**
  String eventInterestInterestedLabel(int count);

  /// Past event Going button with public total
  ///
  /// In en, this message translates to:
  /// **'Attended ({count})'**
  String eventInterestAttendedLabel(int count);

  /// Event detail: RSVP is interest only and publicly visible
  ///
  /// In en, this message translates to:
  /// **'Not a registration — marks show publicly on this event.'**
  String get eventInterestDisclaimer;

  /// Past event detail: RSVP is interest only and publicly visible
  ///
  /// In en, this message translates to:
  /// **'Not a registration — just who marked they attended or were interested.'**
  String get eventInterestDisclaimerPast;

  /// Dialog title listing people who marked Going or Interested
  ///
  /// In en, this message translates to:
  /// **'Who\'s coming'**
  String get eventInterestPeopleTitle;

  /// Past-event dialog title listing people who marked Attended or Interested
  ///
  /// In en, this message translates to:
  /// **'Who was there'**
  String get eventInterestPeopleTitlePast;

  /// Dialog subtitle with Going and Interested counts
  ///
  /// In en, this message translates to:
  /// **'{going} going · {interested} interested'**
  String eventInterestPeopleSubtitle(int going, int interested);

  /// Past-event dialog subtitle with Attended and Interested counts
  ///
  /// In en, this message translates to:
  /// **'{going} attended · {interested} interested'**
  String eventInterestPeopleSubtitlePast(int going, int interested);

  /// Event detail presence strip copy for upcoming events
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 person · see who\'s coming} other{{count} people · see who\'s coming}}'**
  String eventInterestPeopleStripLabel(int count);

  /// Event detail presence strip copy for past events
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 person · see who was there} other{{count} people · see who was there}}'**
  String eventInterestPeopleStripLabelPast(int count);

  /// Affordance on the event interest avatar stack (fallback)
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get eventInterestPeopleViewAll;

  /// Empty state in the event interest people dialog
  ///
  /// In en, this message translates to:
  /// **'No one has marked interest yet.'**
  String get eventInterestPeopleEmpty;

  /// Error loading the event interest people dialog
  ///
  /// In en, this message translates to:
  /// **'Could not load who marked interest.'**
  String get eventInterestPeopleLoadError;

  /// Error when saving Going or Interested fails
  ///
  /// In en, this message translates to:
  /// **'Could not update your interest.'**
  String get eventInterestUpdateFailed;

  /// Prompt on My events when signed out
  ///
  /// In en, this message translates to:
  /// **'Log in to see events you\'re going to or interested in'**
  String get myEventsSignInPrompt;

  /// Empty state title on My events
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get myEventsEmptyTitle;

  /// Empty state body on My events
  ///
  /// In en, this message translates to:
  /// **'Open an event and tap Going or Interested. This is not a registration — it only shows on the event and in this list.'**
  String get myEventsEmptyDescription;

  /// My events section heading for future events
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get myEventsUpcomingTitle;

  /// My events section heading for past events
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get myEventsPastTitle;

  /// Error state on My events
  ///
  /// In en, this message translates to:
  /// **'Could not load your events.'**
  String get myEventsLoadFailed;

  /// My events section for secret iCal subscribe URL
  ///
  /// In en, this message translates to:
  /// **'Add to your calendar'**
  String get myEventsCalendarTitle;

  /// Explains the live calendar feed on My events
  ///
  /// In en, this message translates to:
  /// **'Subscribe with a private link. Your Going and Interested events, check-ins, and planned sessions stay updated in your calendar app.'**
  String get myEventsCalendarDescription;

  /// Subscribe via webcal:// into Apple Calendar on Mac/iPhone
  ///
  /// In en, this message translates to:
  /// **'Add to Apple Calendar'**
  String get myEventsCalendarOpenMac;

  /// Subscribe via Google Calendar add-by-URL deep link
  ///
  /// In en, this message translates to:
  /// **'Add to Google Calendar'**
  String get myEventsCalendarOpenGoogle;

  /// Subscribe via Outlook add-from-web deep link
  ///
  /// In en, this message translates to:
  /// **'Add to Outlook'**
  String get myEventsCalendarOpenOutlook;

  /// Copy the https iCal subscribe URL to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get myEventsCalendarCopyUrl;

  /// Snackbar when Add to Apple Calendar is tapped off Apple platforms
  ///
  /// In en, this message translates to:
  /// **'Adding to Apple Calendar works on a Mac or iPhone. Use Google Calendar, Outlook, or Copy URL here.'**
  String get myEventsCalendarMacUnavailable;

  /// Secondary action to rotate the calendar feed token
  ///
  /// In en, this message translates to:
  /// **'Regenerate link…'**
  String get myEventsCalendarRegenerate;

  /// SnackBar after copying the calendar subscribe URL
  ///
  /// In en, this message translates to:
  /// **'Calendar link copied'**
  String get myEventsCalendarCopied;

  /// SnackBar when get/create or regenerate calendar feed fails
  ///
  /// In en, this message translates to:
  /// **'Could not get your calendar link. Try again.'**
  String get myEventsCalendarFailed;

  /// Confirm dialog title before rotating calendar feed token
  ///
  /// In en, this message translates to:
  /// **'Regenerate calendar link?'**
  String get myEventsCalendarRegenerateTitle;

  /// Strong warning that regenerating invalidates the old feed URL
  ///
  /// In en, this message translates to:
  /// **'Your previous calendar link will stop working. Calendars already subscribed will stop updating until you add the new link.'**
  String get myEventsCalendarRegenerateBody;

  /// Destructive confirm button for regenerating calendar feed
  ///
  /// In en, this message translates to:
  /// **'Regenerate link'**
  String get myEventsCalendarRegenerateConfirm;

  /// My spots: prompt when signed out
  ///
  /// In en, this message translates to:
  /// **'Log in to view and manage your lists'**
  String get spotListsHubSignInPrompt;

  /// My spots: error loading owned lists
  ///
  /// In en, this message translates to:
  /// **'Could not load lists. Check your connection and try again.'**
  String get spotListsHubCouldNotLoad;

  /// Private list of spots the signed-in user added
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get spotListsHubAddedByYou;

  /// Public profile and list title for another user's added-spots list
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String publicProfileAddedByUser(String name);

  /// Private list of spots the signed-in user rated
  ///
  /// In en, this message translates to:
  /// **'Rated by you'**
  String get spotListsHubRatedByYou;

  /// Public profile and list title for another user's rated-spots list
  ///
  /// In en, this message translates to:
  /// **'Rated by {name}'**
  String publicProfileRatedByUser(String name);

  /// Notifications inbox screen title and Account tab row
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// Foreground push snackbar: open the spot or event from the alert
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationPushOpen;

  /// Account tab: hint that notifications reflect nearby map/community activity
  ///
  /// In en, this message translates to:
  /// **'New spots nearby, planned sessions, check-ins, and other updates for you'**
  String get notificationsSubtitle;

  /// Notifications inbox empty state heading
  ///
  /// In en, this message translates to:
  /// **'All quiet for now'**
  String get notificationsEmptyTitle;

  /// Notifications inbox empty state supporting text
  ///
  /// In en, this message translates to:
  /// **'When someone adds a spot nearby, plans a session where you train, or checks in nearby, it’ll show up here.'**
  String get notificationsEmptyBody;

  /// Notifications inbox error message
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load your notifications. Check your connection and try again.'**
  String get notificationsLoadError;

  /// Notifications inbox: retry after load error
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get notificationsRetry;

  /// Shown when a notification row has no valid link target
  ///
  /// In en, this message translates to:
  /// **'This notification couldn’t be opened. Please try again later.'**
  String get notificationsOpenFailedSnackbar;

  /// App bar: mark every notification read
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// Snack bar when batch mark-as-read fails
  ///
  /// In en, this message translates to:
  /// **'Couldn’t mark all as read. Try again.'**
  String get notificationsMarkAllReadFailed;

  /// Snack bar when single mark-as-read fails
  ///
  /// In en, this message translates to:
  /// **'Couldn’t mark as read. Try again.'**
  String get notificationsMarkAsReadFailed;

  /// Snack bar when mark-as-unread fails
  ///
  /// In en, this message translates to:
  /// **'Couldn’t mark as unread. Try again.'**
  String get notificationsMarkAsUnreadFailed;

  /// Semantics hint on read notification rows
  ///
  /// In en, this message translates to:
  /// **'Long-press to mark as unread'**
  String get notificationsMarkAsUnreadHint;

  /// Semantics hint on unread notification rows
  ///
  /// In en, this message translates to:
  /// **'Long-press to mark as read'**
  String get notificationsMarkAsReadHint;

  /// Tooltip: disable unread-only filter
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get notificationsShowAll;

  /// Tooltip: show only unread notifications
  ///
  /// In en, this message translates to:
  /// **'Unread only'**
  String get notificationsUnreadOnly;

  /// Empty state when unread filter is on but there are no unread items
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up'**
  String get notificationsEmptyFilteredTitle;

  /// Supporting text for filtered empty inbox
  ///
  /// In en, this message translates to:
  /// **'No unread notifications right now.'**
  String get notificationsEmptyFilteredBody;

  /// Empty inbox: helper under empty body when this browser can subscribe to push
  ///
  /// In en, this message translates to:
  /// **'Hear about nearby spots and check-ins even when you\'re not in the app.'**
  String get notificationsPushPromptEmptyHelper;

  /// Inbox list callout title when this browser is not subscribed to push
  ///
  /// In en, this message translates to:
  /// **'Get alerts on this browser'**
  String get notificationsPushPromptListTitle;

  /// Native app variant (this device instead of this browser). Inbox list callout title when this browser is not subscribed to push
  ///
  /// In en, this message translates to:
  /// **'Get alerts on this device'**
  String get notificationsPushPromptListTitleDevice;

  /// Inbox list callout body when this browser is not subscribed to push
  ///
  /// In en, this message translates to:
  /// **'Hear about nearby activity even when you\'re not in the app.'**
  String get notificationsPushPromptListBody;

  /// Empty inbox primary CTA to subscribe this browser to push
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts for this browser'**
  String get notificationsPushPromptTurnOnEmpty;

  /// Native app variant (this device instead of this browser). Empty inbox primary CTA to subscribe this browser to push
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts for this device'**
  String get notificationsPushPromptTurnOnEmptyDevice;

  /// Inbox list callout primary CTA to subscribe this browser to push
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notificationsPushPromptTurnOn;

  /// Dismiss the inbox push prompt for the rest of this session
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notificationsPushPromptNotNow;

  /// Inbox prompt title when the browser has denied notification permission
  ///
  /// In en, this message translates to:
  /// **'Push notifications are blocked in this browser'**
  String get notificationsPushPromptBlockedTitle;

  /// Native app variant (this device instead of this browser). Inbox prompt title when the browser has denied notification permission
  ///
  /// In en, this message translates to:
  /// **'Push notifications are blocked on this device'**
  String get notificationsPushPromptBlockedTitleDevice;

  /// Inbox prompt body when the browser has denied notification permission
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Parkour·Spot in your browser settings to get alerts when you\'re not in the app.'**
  String get notificationsPushPromptBlockedBody;

  /// Native app variant (this device instead of this browser). Inbox prompt body when the browser has denied notification permission
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Parkour·Spot in your device settings to get alerts when you\'re not in the app.'**
  String get notificationsPushPromptBlockedBodyDevice;

  /// Snack bar after push is successfully enabled from the notifications inbox
  ///
  /// In en, this message translates to:
  /// **'Alerts are on for this browser.'**
  String get notificationsPushPromptEnabledSnackbar;

  /// Native app variant (this device instead of this browser). Snack bar after push is successfully enabled from the notifications inbox
  ///
  /// In en, this message translates to:
  /// **'Alerts are on for this device.'**
  String get notificationsPushPromptEnabledSnackbarDevice;

  /// Fallback timestamp when createdAt is missing
  ///
  /// In en, this message translates to:
  /// **'Recently'**
  String get notificationsTimeUnknown;

  /// Accessibility label for a notification list row
  ///
  /// In en, this message translates to:
  /// **'Open notification: {title}'**
  String notificationsOpenSemantic(String title);

  /// Fallback when a notification has no person display name
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get notificationsActorSomeone;

  /// Fallback spot name in notifications when the spot title is empty
  ///
  /// In en, this message translates to:
  /// **'Untitled spot'**
  String get notificationsSpotUntitled;

  /// Fallback event name in notifications when the event title is empty
  ///
  /// In en, this message translates to:
  /// **'Untitled event'**
  String get notificationsEventUntitled;

  /// Fallback list name in notifications when the list title is empty
  ///
  /// In en, this message translates to:
  /// **'Untitled list'**
  String get notificationsListUntitled;

  /// Inbox title when someone invites you to a spot list
  ///
  /// In en, this message translates to:
  /// **'{actorName} invited you to {listName}'**
  String notificationSpotListInviteTitle(String actorName, String listName);

  /// Inbox body for a spot list invite
  ///
  /// In en, this message translates to:
  /// **'Accept to get access, or decline to dismiss the invite.'**
  String get notificationSpotListInviteBody;

  /// Inbox body after the invitee accepted a spot list invite
  ///
  /// In en, this message translates to:
  /// **'You accepted this invite. Tap to open the list.'**
  String get notificationSpotListInviteBodyAccepted;

  /// Inbox body after the invitee declined a spot list invite
  ///
  /// In en, this message translates to:
  /// **'You declined this invite.'**
  String get notificationSpotListInviteBodyDeclined;

  /// Inbox body when an invite was revoked or otherwise closed
  ///
  /// In en, this message translates to:
  /// **'This invite is no longer available.'**
  String get notificationSpotListInviteBodyRevoked;

  /// Status label on an inbox invite row after accept
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get notificationSpotListInviteStatusAccepted;

  /// Status label on an inbox invite row after decline
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get notificationSpotListInviteStatusDeclined;

  /// Status label when an invite was revoked or left
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get notificationSpotListInviteStatusClosed;

  /// Inbox title when an invitee accepts a spot list invite
  ///
  /// In en, this message translates to:
  /// **'{actorName} accepted your invite'**
  String notificationSpotListInviteAcceptedTitle(String actorName);

  /// Inbox body when an invitee accepts a spot list invite
  ///
  /// In en, this message translates to:
  /// **'They can now access {listName}.'**
  String notificationSpotListInviteAcceptedBody(String listName);

  /// In-app notification title when a new spot was added near a saved location
  ///
  /// In en, this message translates to:
  /// **'New spot nearby: {spotName}'**
  String notificationNearbyNewSpotTitle(String spotName);

  /// In-app notification body for nearby new spot
  ///
  /// In en, this message translates to:
  /// **'{actorName} added a new parkour spot near one of your saved locations.'**
  String notificationNearbyNewSpotBody(String actorName);

  /// In-app notification title when someone checked in at a spot nearby
  ///
  /// In en, this message translates to:
  /// **'{actorName} is training now at {spotName}'**
  String notificationNearbyCheckInTitle(String actorName, String spotName);

  /// In-app notification body for nearby public check-in (actor is in the title)
  ///
  /// In en, this message translates to:
  /// **'They’ve just checked in to this spot.'**
  String get notificationNearbyCheckInBody;

  /// In-app notification title when someone created a public planned session at a spot nearby
  ///
  /// In en, this message translates to:
  /// **'{actorName} planned a session at {spotName}'**
  String notificationNearbyTrainingPlanTitle(String actorName, String spotName);

  /// In-app notification body for nearby public planned session (names are in the title)
  ///
  /// In en, this message translates to:
  /// **'They shared a public planned session near one of your saved locations.'**
  String get notificationNearbyTrainingPlanBody;

  /// In-app notification when the user's planned session has started but they have not checked in
  ///
  /// In en, this message translates to:
  /// **'Time to check in at {spotName}'**
  String notificationTrainingPlanCheckInReminderTitle(String spotName);

  /// In-app notification body for planned-session check-in reminder
  ///
  /// In en, this message translates to:
  /// **'Your planned session has started. Tap to check in.'**
  String get notificationTrainingPlanCheckInReminderBody;

  /// In-app notification title when an event was added near a saved location
  ///
  /// In en, this message translates to:
  /// **'New event nearby: {eventName}'**
  String notificationNearbyNewEventTitle(String eventName);

  /// In-app notification body for a nearby new community event
  ///
  /// In en, this message translates to:
  /// **'An event was added near one of your saved locations.'**
  String get notificationNearbyNewEventBody;

  /// Account tab: moderator section heading
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get profileModeratorSectionTitle;

  /// Account tab: moderator tools row title
  ///
  /// In en, this message translates to:
  /// **'Moderator tools'**
  String get profileModeratorToolsTitle;

  /// Account tab: moderator tools row subtitle
  ///
  /// In en, this message translates to:
  /// **'Review and resolve incoming spot reports'**
  String get profileModeratorToolsSubtitle;

  /// Account tab: admin section heading
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get profileAdminSectionTitle;

  /// Account tab: admin tools row title
  ///
  /// In en, this message translates to:
  /// **'Admin tools'**
  String get profileAdminToolsTitle;

  /// Account tab: admin tools row subtitle
  ///
  /// In en, this message translates to:
  /// **'Manage sources and administrative tasks'**
  String get profileAdminToolsSubtitle;

  /// Account tab: sign out button and dialog action
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileSignOut;

  /// Account tab: sign out confirmation body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get profileSignOutMessage;

  /// Dismiss dialog without action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileCancel;

  /// Account settings: location alerts section title
  ///
  /// In en, this message translates to:
  /// **'Location alerts'**
  String get profileLocationAlertsTitle;

  /// Account settings: notification settings section title
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get profileNotificationSettingsTitle;

  /// Account settings: heading for per-browser push notification controls
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get profileNotificationSettingsThisDeviceGroupTitle;

  /// Account settings: explains that push subscription does not sync across devices
  ///
  /// In en, this message translates to:
  /// **'Alerts stay on this browser. Other logged-in devices keep their own setting.'**
  String get profileNotificationSettingsThisDeviceGroupHelper;

  /// Native app variant (this device instead of this browser). Account settings: explains that push subscription does not sync across devices
  ///
  /// In en, this message translates to:
  /// **'Alerts stay on this device. Other logged-in devices keep their own setting.'**
  String get profileNotificationSettingsThisDeviceGroupHelperDevice;

  /// Account settings: heading for account-wide notification preference toggles
  ///
  /// In en, this message translates to:
  /// **'On every device'**
  String get profileNotificationSettingsEveryDeviceGroupTitle;

  /// Account settings: explains that category notification prefs sync across devices
  ///
  /// In en, this message translates to:
  /// **'These apply wherever you\'re logged in.'**
  String get profileNotificationSettingsEveryDeviceGroupHelper;

  /// Account settings: toggle title for browser-specific push subscription
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get profilePushNotificationsThisDeviceTitle;

  /// Account settings: status text when push API/FCM is unavailable
  ///
  /// In en, this message translates to:
  /// **'Push notifications are not supported on this browser.'**
  String get profilePushNotificationsUnsupported;

  /// Native app variant (this device instead of this browser). Account settings: status text when push API/FCM is unavailable
  ///
  /// In en, this message translates to:
  /// **'Push notifications are not supported on this device.'**
  String get profilePushNotificationsUnsupportedDevice;

  /// Account settings: temporary status while push subscription state is loading
  ///
  /// In en, this message translates to:
  /// **'Checking push notification status for this device...'**
  String get profilePushNotificationsLoading;

  /// Account settings: status text when browser notification permission is denied
  ///
  /// In en, this message translates to:
  /// **'Push permission is blocked in your browser settings for this site.'**
  String get profilePushNotificationsPermissionDenied;

  /// Native app variant (this device instead of this browser). Account settings: status text when browser notification permission is denied
  ///
  /// In en, this message translates to:
  /// **'Push permission is blocked in your device settings for this app.'**
  String get profilePushNotificationsPermissionDeniedDevice;

  /// Account settings: status text before permission has been requested
  ///
  /// In en, this message translates to:
  /// **'Turn this on to ask for permission and subscribe this browser.'**
  String get profilePushNotificationsPermissionNotDetermined;

  /// Native app variant (this device instead of this browser). Account settings: status text before permission has been requested
  ///
  /// In en, this message translates to:
  /// **'Turn this on to ask for permission and subscribe this device.'**
  String get profilePushNotificationsPermissionNotDeterminedDevice;

  /// Account settings: status text when current device is subscribed
  ///
  /// In en, this message translates to:
  /// **'This browser is subscribed and can receive push alerts.'**
  String get profilePushNotificationsEnabled;

  /// Native app variant (this device instead of this browser). Account settings: status text when current device is subscribed
  ///
  /// In en, this message translates to:
  /// **'This device is subscribed and can receive push alerts.'**
  String get profilePushNotificationsEnabledDevice;

  /// Account settings: status text when permission is granted but no active token/subscription
  ///
  /// In en, this message translates to:
  /// **'Permission is granted, but this browser is currently unsubscribed.'**
  String get profilePushNotificationsPermissionGrantedButOff;

  /// Native app variant (this device instead of this browser). Account settings: status text when permission is granted but no active token/subscription
  ///
  /// In en, this message translates to:
  /// **'Permission is granted, but this device is currently unsubscribed.'**
  String get profilePushNotificationsPermissionGrantedButOffDevice;

  /// Account settings: fallback status text for unknown permission/subscription state
  ///
  /// In en, this message translates to:
  /// **'Push status is currently unavailable. Try again shortly.'**
  String get profilePushNotificationsUnknown;

  /// Account settings: generic error shown under push subscription toggle
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update push notifications on this browser. Please try again.'**
  String get profilePushNotificationsError;

  /// Native app variant (this device instead of this browser). Account settings: generic error shown under push subscription toggle
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update push notifications on this device. Please try again.'**
  String get profilePushNotificationsErrorDevice;

  /// Confirm dialog title when turning off this-browser push
  ///
  /// In en, this message translates to:
  /// **'Turn off push notifications?'**
  String get profilePushNotificationsDisableTitle;

  /// Confirm dialog body when turning off this-browser push
  ///
  /// In en, this message translates to:
  /// **'You\'ll stop getting banners on this browser. In-app notifications will still appear.'**
  String get profilePushNotificationsDisableMessage;

  /// Native app variant (this device instead of this browser). Confirm dialog body when turning off this-browser push
  ///
  /// In en, this message translates to:
  /// **'You\'ll stop getting banners on this device. In-app notifications will still appear.'**
  String get profilePushNotificationsDisableMessageDevice;

  /// Confirm dialog button to disable this-browser push
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get profilePushNotificationsDisableConfirm;

  /// Account settings: location alerts section description
  ///
  /// In en, this message translates to:
  /// **'Control which locations are used for nearby alerts, including check-ins, new spots, planned sessions, and events.'**
  String get profileLocationAlertsDescription;

  /// Account settings: toggle title for using last known location in alerts
  ///
  /// In en, this message translates to:
  /// **'Last known location'**
  String get profileLocationAlertsShareLastKnownTitle;

  /// Account settings: last-known subtitle when storing is off
  ///
  /// In en, this message translates to:
  /// **'When this is on, this location is stored in the cloud for nearby alerts.'**
  String get profileLocationAlertsShareLastKnownSubtitle;

  /// Account settings: last-known subtitle when storing is on but no stored point exists yet
  ///
  /// In en, this message translates to:
  /// **'Turn off to stop storing this location in the cloud.'**
  String get profileLocationAlertsShareLastKnownOnSubtitle;

  /// Account settings: last-known subtitle when a stored point exists; details is address and radius
  ///
  /// In en, this message translates to:
  /// **'{details}. Turn off to stop storing this location in the cloud.'**
  String profileLocationAlertsLastKnownActiveSubtitle(String details);

  /// Account settings: list row title for the last-known location of interest
  ///
  /// In en, this message translates to:
  /// **'Last known location'**
  String get profileLocationAlertsLastKnownLabel;

  /// Account settings: toggle for notifications when a new spot is added near an enabled location of interest
  ///
  /// In en, this message translates to:
  /// **'Notify me about new spots nearby'**
  String get profileLocationAlertsNotifyNewSpotsTitle;

  /// Account settings: explains new spot notification opt-in and range
  ///
  /// In en, this message translates to:
  /// **'Get a notification when someone adds a spot within the alert radius of an active saved place or your last known location.'**
  String get profileLocationAlertsNotifyNewSpotsSubtitle;

  /// Account settings: toggle for notifications when someone checks in near an enabled location of interest
  ///
  /// In en, this message translates to:
  /// **'Notify me about nearby check-ins'**
  String get profileLocationAlertsNotifyNearbyCheckInsTitle;

  /// Account settings: explains nearby check-in notification opt-in and range
  ///
  /// In en, this message translates to:
  /// **'Get a notification when someone checks in at a spot within the alert radius of an active saved place or your last known location.'**
  String get profileLocationAlertsNotifyNearbyCheckInsSubtitle;

  /// Account settings: toggle for notifications when someone creates a public planned session near an enabled location of interest
  ///
  /// In en, this message translates to:
  /// **'Notify me about nearby planned sessions'**
  String get profileLocationAlertsNotifyTrainingPlansTitle;

  /// Account settings: explains nearby planned-session notification opt-in and range
  ///
  /// In en, this message translates to:
  /// **'Get a notification when someone shares a public planned session at a spot within the alert radius of an active saved place or your last known location.'**
  String get profileLocationAlertsNotifyTrainingPlansSubtitle;

  /// Account settings: toggle for notifications when an event is added near an enabled location of interest
  ///
  /// In en, this message translates to:
  /// **'Notify me about nearby events'**
  String get profileLocationAlertsNotifyEventsTitle;

  /// Account settings: explains nearby event notification opt-in and range
  ///
  /// In en, this message translates to:
  /// **'Get a notification when an event is added within the alert radius of an active saved place or your last known location.'**
  String get profileLocationAlertsNotifyEventsSubtitle;

  /// Account settings: toggle for reminders when a planned session starts
  ///
  /// In en, this message translates to:
  /// **'Remind me to check in for planned sessions'**
  String get profileTrainingPlanCheckInReminderTitle;

  /// Account settings: explains planned-session check-in reminder opt-in
  ///
  /// In en, this message translates to:
  /// **'Get a reminder when your planned session has started and you haven’t checked in at that spot yet.'**
  String get profileTrainingPlanCheckInReminderSubtitle;

  /// Account settings: group title for email preferences
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileNotificationSettingsEmailGroupTitle;

  /// Account settings: names the address email goes to
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}.'**
  String profileNotificationSettingsEmailGroupHelper(String email);

  /// Account settings: newsletter email opt-out toggle title
  ///
  /// In en, this message translates to:
  /// **'Newsletter emails'**
  String get profileEmailNewsletterTitle;

  /// Account settings: explains what newsletter emails are
  ///
  /// In en, this message translates to:
  /// **'Now and then, like your yearly review. No spam, and you can stop any time.'**
  String get profileEmailNewsletterSubtitle;

  /// Account settings: saved locations subsection title
  ///
  /// In en, this message translates to:
  /// **'Locations of interest'**
  String get profileLocationAlertsSavedLocationsTitle;

  /// Account settings: button label for adding a saved location
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get profileLocationAlertsAddLocationButton;

  /// Account settings: shown when last-known is off and no saved locations are enabled for alerts
  ///
  /// In en, this message translates to:
  /// **'You won’t receive any location-based notifications until you turn on last known location or enable at least one saved place.'**
  String get profileLocationAlertsNoLocationsEnabledWarning;

  /// Account settings: empty state text when no saved locations exist
  ///
  /// In en, this message translates to:
  /// **'No saved locations yet. Add places like Home or Work.'**
  String get profileLocationAlertsEmptyState;

  /// Account settings: fallback label for saved location items
  ///
  /// In en, this message translates to:
  /// **'Saved location'**
  String get profileLocationAlertsDefaultLabel;

  /// Account settings: tooltip for disabling saved location alerts
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get profileLocationAlertsDisableTooltip;

  /// Account settings: tooltip for enabling saved location alerts
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get profileLocationAlertsEnableTooltip;

  /// Account settings: tooltip for editing a saved location
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileLocationAlertsEditTooltip;

  /// Account settings: tooltip for deleting a saved location
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get profileLocationAlertsDeleteTooltip;

  /// Account settings: confirmation dialog title before deleting a saved location
  ///
  /// In en, this message translates to:
  /// **'Delete saved location?'**
  String get profileLocationAlertsDeleteTitle;

  /// Account settings: confirmation dialog body before deleting a saved location
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {label}?'**
  String profileLocationAlertsDeleteMessage(String label);

  /// Account settings: confirmation button label for deleting a saved location
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get profileLocationAlertsDeleteConfirmButton;

  /// Account settings: dialog title for adding a saved location
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get profileLocationAlertsDialogAddTitle;

  /// Account settings: dialog title for editing a saved location
  ///
  /// In en, this message translates to:
  /// **'Edit location'**
  String get profileLocationAlertsDialogEditTitle;

  /// Account settings: dialog title for editing last-known location alert radius
  ///
  /// In en, this message translates to:
  /// **'Edit last known location'**
  String get profileLocationAlertsDialogEditLastKnownTitle;

  /// Account settings: label field label in saved location dialog
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get profileLocationAlertsLabelFieldLabel;

  /// Account settings: label field placeholder in saved location dialog
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get profileLocationAlertsLabelFieldPlaceholder;

  /// Account settings: enabled toggle label in saved location dialog
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get profileLocationAlertsEnabledLabel;

  /// Account settings: label for 10/50/100 km nearby-alert radius control
  ///
  /// In en, this message translates to:
  /// **'Alert radius'**
  String get profileLocationAlertsRadiusFieldLabel;

  /// Account settings: segmented-button and list label for an alert radius in kilometers
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String profileLocationAlertsRadiusOption(int km);

  /// Account settings: validation error when label is missing
  ///
  /// In en, this message translates to:
  /// **'Please enter a label'**
  String get profileLocationAlertsLabelRequired;

  /// Account settings: validation error when no location is selected
  ///
  /// In en, this message translates to:
  /// **'Please pick a location on the map'**
  String get profileLocationAlertsLocationRequired;

  /// Account settings: save button on add/edit location dialog
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileLocationAlertsSaveButton;

  /// About section: short intro paragraph
  ///
  /// In en, this message translates to:
  /// **'Parkour·Spot is a community-driven app for discovering and sharing parkour and freerunning spots worldwide. We\'re making it simple to find quality locations—wherever you train.'**
  String get profileAboutIntro;

  /// About section: primary exit to marketing About site
  ///
  /// In en, this message translates to:
  /// **'More about Parkour·Spot'**
  String get profileAboutSite;

  /// SnackBar when an external URL or mailto fails to launch
  ///
  /// In en, this message translates to:
  /// **'Could not open link'**
  String get profileCouldNotOpenLink;

  /// About section: GitHub button
  ///
  /// In en, this message translates to:
  /// **'View source code'**
  String get profileViewSourceCode;

  /// About section: email button
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get profileContactUs;

  /// Memorial plaque mark on entity not-found shrine
  ///
  /// In en, this message translates to:
  /// **'RIP'**
  String get entityNotFoundShrineRip;

  /// Memorial plaque name for Vauxhall Maze shrine
  ///
  /// In en, this message translates to:
  /// **'Vauxhall Maze'**
  String get entityNotFoundShrineName;

  /// Memorial plaque meta for Vauxhall Maze shrine
  ///
  /// In en, this message translates to:
  /// **'London · demolished 2015'**
  String get entityNotFoundShrineMeta;

  /// Accessibility label for Vauxhall Maze shrine photo
  ///
  /// In en, this message translates to:
  /// **'Concrete ledges and walls of the former Vauxhall Maze spot in London, demolished in 2015.'**
  String get entityNotFoundShrineAlt;

  /// Shared lede under entity-specific not-found titles
  ///
  /// In en, this message translates to:
  /// **'That link isn’t on Parkour·Spot—or never was. Keep exploring from here.'**
  String get entityNotFoundLede;

  /// Prefix before contact link on entity not-found views
  ///
  /// In en, this message translates to:
  /// **'If this looks wrong, '**
  String get entityNotFoundContactPrefix;

  /// Inline contact link label on entity not-found views
  ///
  /// In en, this message translates to:
  /// **'contact us'**
  String get entityNotFoundContactLink;

  /// Memorial plaque mark on event not-found shrine
  ///
  /// In en, this message translates to:
  /// **'RIP'**
  String get entityNotFoundEventShrineRip;

  /// Memorial plaque name for 4TLOM event shrine
  ///
  /// In en, this message translates to:
  /// **'4 The Love of Movement'**
  String get entityNotFoundEventShrineName;

  /// Memorial plaque meta for 4TLOM event shrine
  ///
  /// In en, this message translates to:
  /// **'4TLOM · last held 2023'**
  String get entityNotFoundEventShrineMeta;

  /// Accessibility label for 4TLOM shrine image
  ///
  /// In en, this message translates to:
  /// **'Thumbnail from 4 The Love of Movement, a parkour event last organized in 2023.'**
  String get entityNotFoundEventShrineAlt;

  /// About section: GitHub issues button
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get profileReportIssue;

  /// Account tab: PWA install card title
  ///
  /// In en, this message translates to:
  /// **'Install the Parkour·Spot app'**
  String get profileInstallBannerTitle;

  /// Account tab: PWA install card subtitle
  ///
  /// In en, this message translates to:
  /// **'Get the full app experience'**
  String get profileInstallBannerSubtitle;

  /// PWA install instructions dialog title
  ///
  /// In en, this message translates to:
  /// **'Install Parkour·Spot'**
  String get profileInstallDialogTitle;

  /// PWA install dialog: intro before steps
  ///
  /// In en, this message translates to:
  /// **'To install Parkour·Spot on your {device}, open this page in {browser} and follow these steps:'**
  String profileInstallIntro(String device, String browser);

  /// Device name for iOS install instructions
  ///
  /// In en, this message translates to:
  /// **'iPhone'**
  String get profileInstallDeviceIphone;

  /// Device name for Android install instructions
  ///
  /// In en, this message translates to:
  /// **'Android device'**
  String get profileInstallDeviceAndroid;

  /// PWA install iOS step 1
  ///
  /// In en, this message translates to:
  /// **'Tap the Share button at the bottom of the screen'**
  String get profileInstallIosStep1;

  /// PWA install iOS step 2
  ///
  /// In en, this message translates to:
  /// **'Scroll down and tap \"Add to Home Screen\"'**
  String get profileInstallIosStep2;

  /// PWA install iOS step 3
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add\" in the top right corner'**
  String get profileInstallIosStep3;

  /// PWA install iOS step 4
  ///
  /// In en, this message translates to:
  /// **'The app will appear on your home screen!'**
  String get profileInstallIosStep4;

  /// PWA install Android step 1
  ///
  /// In en, this message translates to:
  /// **'Tap the More menu (⋯) in the top right corner'**
  String get profileInstallAndroidStep1;

  /// PWA install Android step 2
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add to home screen\"'**
  String get profileInstallAndroidStep2;

  /// PWA install Android step 3
  ///
  /// In en, this message translates to:
  /// **'Tap \"Install app\"'**
  String get profileInstallAndroidStep3;

  /// PWA install Android step 4
  ///
  /// In en, this message translates to:
  /// **'The app will appear on your home screen!'**
  String get profileInstallAndroidStep4;

  /// Close PWA install instructions dialog
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get profileInstallGotIt;

  /// Web: default document title when leaving a location page
  ///
  /// In en, this message translates to:
  /// **'Parkour·Spot'**
  String get exploreMetaDefaultTitle;

  /// Web: default meta description when leaving a location page
  ///
  /// In en, this message translates to:
  /// **'Discover, map, and share the best parkour spots worldwide with community photos, ratings, and local tips for your next training session.'**
  String get exploreMetaDefaultDescription;

  /// Web SEO title for city pages
  ///
  /// In en, this message translates to:
  /// **'Best parkour spots in {city}, {country}'**
  String exploreMetaTitleCityCountry(String city, String country);

  /// Web SEO description for city pages
  ///
  /// In en, this message translates to:
  /// **'Discover the best parkour spots in {city}, {country}. Find training locations, share your favorite spots, and connect with the parkour community.'**
  String exploreMetaDescriptionCityCountry(String city, String country);

  /// Web SEO title for country-only pages
  ///
  /// In en, this message translates to:
  /// **'Best parkour spots in {country}'**
  String exploreMetaTitleCountry(String country);

  /// Web SEO description for country-only pages
  ///
  /// In en, this message translates to:
  /// **'Discover the best parkour spots in {country}. Find training locations, share your favorite spots, and connect with the parkour community.'**
  String exploreMetaDescriptionCountry(String country);

  /// Add spot tab: heading when not signed in
  ///
  /// In en, this message translates to:
  /// **'Add new spot'**
  String get exploreAddSpotTitle;

  /// Add spot tab: supporting text when not signed in
  ///
  /// In en, this message translates to:
  /// **'Share your favorite parkour spots with the community'**
  String get exploreAddSpotSubtitle;

  /// Add tab: sign-in prompt title
  ///
  /// In en, this message translates to:
  /// **'Log in to add spots and events'**
  String get exploreSignInToAddSpot;

  /// Add tab: sign-in prompt supporting text
  ///
  /// In en, this message translates to:
  /// **'Contribute new spots or submit event proposals for moderator review.'**
  String get exploreSignInToAddSubtitle;

  /// Add tab hub: main heading
  ///
  /// In en, this message translates to:
  /// **'What do you want to add?'**
  String get addHubHeading;

  /// Add tab hub: supporting text
  ///
  /// In en, this message translates to:
  /// **'Share what you know with the community map.'**
  String get addHubSubtitle;

  /// Add tab hub: spot card title
  ///
  /// In en, this message translates to:
  /// **'Add new spot'**
  String get addHubSpotTitle;

  /// Add tab hub: spot card description
  ///
  /// In en, this message translates to:
  /// **'Drop a pin, add photos, and put a new training spot on the map.'**
  String get addHubSpotDescription;

  /// Add tab hub: spot publish status badge
  ///
  /// In en, this message translates to:
  /// **'Live on the map right away'**
  String get addHubSpotPublishBadge;

  /// Add tab hub: spot card action
  ///
  /// In en, this message translates to:
  /// **'Add new spot'**
  String get addHubSpotButton;

  /// Add tab hub: event card title
  ///
  /// In en, this message translates to:
  /// **'Add new event'**
  String get addHubEventTitle;

  /// Add tab hub: event card description
  ///
  /// In en, this message translates to:
  /// **'Propose a jam, meetup, or session for others to find.'**
  String get addHubEventDescription;

  /// Add tab hub: event moderation status badge
  ///
  /// In en, this message translates to:
  /// **'Reviewed by moderators'**
  String get addHubEventModerationBadge;

  /// Add tab hub: event card action
  ///
  /// In en, this message translates to:
  /// **'Add new event'**
  String get addHubEventButton;

  /// Add tab sign-in callout: heading
  ///
  /// In en, this message translates to:
  /// **'Log in to contribute'**
  String get addHubSignInTitle;

  /// Add tab sign-in callout: supporting text
  ///
  /// In en, this message translates to:
  /// **'Free account. Add spots to the map or propose events for the community.'**
  String get addHubSignInSubtitle;

  /// Shown while profile loads before add spot
  ///
  /// In en, this message translates to:
  /// **'Loading your profile…'**
  String get exploreLoadingProfile;

  /// Map search field placeholder
  ///
  /// In en, this message translates to:
  /// **'Search location or spot…'**
  String get exploreSearchHint;

  /// Explore entity picker: title when choosing a map location
  ///
  /// In en, this message translates to:
  /// **'Pick location'**
  String get explorePickerTitleLocation;

  /// Explore entity picker: title when choosing a spot
  ///
  /// In en, this message translates to:
  /// **'Choose spot'**
  String get explorePickerTitleSpots;

  /// Explore entity picker: title when choosing an event
  ///
  /// In en, this message translates to:
  /// **'Choose event'**
  String get explorePickerTitleEvents;

  /// Explore entity picker: title when choosing a spot or event
  ///
  /// In en, this message translates to:
  /// **'Choose spot or event'**
  String get explorePickerTitleSpotsAndEvents;

  /// Explore entity picker: title when choosing an event pin or spots
  ///
  /// In en, this message translates to:
  /// **'Choose location or spots'**
  String get explorePickerTitleEventWhere;

  /// Explore entity picker: search placeholder for events mode
  ///
  /// In en, this message translates to:
  /// **'Search location or event…'**
  String get explorePickerSearchHintEvents;

  /// Explore entity picker: search placeholder for location-only mode
  ///
  /// In en, this message translates to:
  /// **'Search location…'**
  String get explorePickerSearchHintLocation;

  /// Explore entity picker: confirm single selection
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get explorePickerConfirmSelect;

  /// Explore entity picker: add to multi selection
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get explorePickerConfirmAdd;

  /// Event where picker: title when a map pin would replace selected spots
  ///
  /// In en, this message translates to:
  /// **'Use this location?'**
  String get explorePickerReplaceSpotsTitle;

  /// Event where picker: explain that confirming a pin drops selected spots
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This replaces the selected spot.} other{This replaces {count} selected spots.}}'**
  String explorePickerReplaceSpotsBody(int count);

  /// Event where picker: cancel replacing selected spots with a pin
  ///
  /// In en, this message translates to:
  /// **'Keep spots'**
  String get explorePickerKeepSpots;

  /// Event where picker: confirm replacing selected spots with a pin
  ///
  /// In en, this message translates to:
  /// **'Use location'**
  String get explorePickerUseLocation;

  /// Event where picker: explain that adding a spot drops the pin
  ///
  /// In en, this message translates to:
  /// **'This replaces the exact location.'**
  String get explorePickerReplaceLocationBody;

  /// Event where picker: cancel replacing a pin with a spot
  ///
  /// In en, this message translates to:
  /// **'Keep location'**
  String get explorePickerKeepLocation;

  /// Event where picker: confirm replacing a pin with a spot
  ///
  /// In en, this message translates to:
  /// **'Add spot'**
  String get explorePickerUseSpotInstead;

  /// Event where picker: short instruction above the map
  ///
  /// In en, this message translates to:
  /// **'Select an exact location, or one or more spots.'**
  String get explorePickerEventWhereHint;

  /// Event where picker: warn that pin or spots replace a linked list
  ///
  /// In en, this message translates to:
  /// **'Choosing a location or spots will replace {name}.'**
  String explorePickerEventWhereReplacesListHint(String name);

  /// Event where picker: summary while a list is linked and nothing else is chosen
  ///
  /// In en, this message translates to:
  /// **'Linked list: {name}'**
  String explorePickerEventWhereListLinked(String name);

  /// Event where picker: summary when neither pin nor spots are chosen
  ///
  /// In en, this message translates to:
  /// **'Nothing selected yet.'**
  String get explorePickerEventWhereNone;

  /// Event where picker: summary when a map pin is chosen
  ///
  /// In en, this message translates to:
  /// **'Exact location set.'**
  String get explorePickerEventWherePin;

  /// Event where picker: summary of selected spots
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}} other{{count} spots selected}}'**
  String explorePickerEventWhereSpots(int count, String name);

  /// Multi-spot picker: short instruction above the map
  ///
  /// In en, this message translates to:
  /// **'Tap spots on the map to add them. Confirm when done.'**
  String get explorePickerMultiSpotsHint;

  /// Multi-spot picker: summary of selected spots
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}} other{{count} spots selected}}'**
  String explorePickerMultiSpotsSummary(int count, String name);

  /// Event where picker: confirm the current pin or spots
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get explorePickerConfirmDone;

  /// Explore entity picker: entity already in selection
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get explorePickerAlreadyAdded;

  /// Explore entity picker: finish multi selection
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String explorePickerDone(int count);

  /// Explore entity picker: loading indicator
  ///
  /// In en, this message translates to:
  /// **'Loading map…'**
  String get explorePickerLoading;

  /// Filters: section label above Attributes/Sources tabs
  ///
  /// In en, this message translates to:
  /// **'Filter spots by'**
  String get exploreFilterBy;

  /// Amenity chip: only spots that have at least one photo
  ///
  /// In en, this message translates to:
  /// **'Has photos'**
  String get exploreFilterHasImages;

  /// Filter mode: spot attributes (photos, access, facilities, skills)
  ///
  /// In en, this message translates to:
  /// **'Attributes'**
  String get exploreFilterAmenities;

  /// Filter mode: spot data sources
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get exploreFilterSources;

  /// Filter card: photos
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get exploreSpotPhotosTitle;

  /// Filter card: access
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get exploreSpotAccessTitle;

  /// Filter card: facilities
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get exploreSpotFacilitiesTitle;

  /// Facilities filter: AND match logic
  ///
  /// In en, this message translates to:
  /// **'Must have all selected'**
  String get exploreFacilitiesMatchAllHint;

  /// Skills/features filter: OR match logic
  ///
  /// In en, this message translates to:
  /// **'Match any selected'**
  String get exploreAttributesMatchAnyHint;

  /// Attribute filter: good-for mode; also used on spot detail
  ///
  /// In en, this message translates to:
  /// **'Good for'**
  String get exploreGoodForSegment;

  /// Attribute filter: features mode
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get exploreSpotFeaturesSegment;

  /// Source filter section label
  ///
  /// In en, this message translates to:
  /// **'Spot Source'**
  String get exploreSpotSourceLabel;

  /// Error loading sync source list for filters
  ///
  /// In en, this message translates to:
  /// **'Failed to load sources'**
  String get exploreSourcesLoadError;

  /// Source filter: all sources option
  ///
  /// In en, this message translates to:
  /// **'All Sources'**
  String get exploreAllSources;

  /// Source filter: native app spots only
  ///
  /// In en, this message translates to:
  /// **'Parkour·Spot (Native)'**
  String get exploreParkourSpotNative;

  /// Source filter: all folders chip
  ///
  /// In en, this message translates to:
  /// **'All Folders'**
  String get exploreAllFolders;

  /// SnackBar when geolocation fails
  ///
  /// In en, this message translates to:
  /// **'Error getting location: {error}'**
  String exploreLocationError(String error);

  /// Close button tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get exploreCloseTooltip;

  /// Clear search field
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get exploreClearSearchTooltip;

  /// Open filters
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get exploreFiltersTooltip;

  /// Loading state in search
  ///
  /// In en, this message translates to:
  /// **'Finding location...'**
  String get exploreFindingLocation;

  /// Long-press map: add spot prompt
  ///
  /// In en, this message translates to:
  /// **'Add spot at this location?'**
  String get exploreAddSpotHereTitle;

  /// Bottom sheet: total spots in view when ranked
  ///
  /// In en, this message translates to:
  /// **'{total} spots'**
  String exploreMapRankedTotalBar(int total);

  /// Bottom sheet: how many spots matched (unranked summary)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 spot found} other{{count} spots found}}'**
  String exploreMapSpotsFoundLine(int count);

  /// Suffix when not all spots are listed
  ///
  /// In en, this message translates to:
  /// **' ({count} best shown)'**
  String exploreMapBestShownParenthetical(int count);

  /// Short badge on spot cards when an upcoming event is linked
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get spotCardUpcomingEventBadge;

  /// Empty state when search has no results
  ///
  /// In en, this message translates to:
  /// **'No spots found'**
  String get exploreNoSpotsSearch;

  /// Empty state when map area has no spots
  ///
  /// In en, this message translates to:
  /// **'No spots in this area'**
  String get exploreNoSpotsArea;

  /// Empty state hint when spot filters are active
  ///
  /// In en, this message translates to:
  /// **'Filters may be hiding spots. Clear them to see more.'**
  String get exploreNoSpotsFiltersHint;

  /// Empty state hint for map
  ///
  /// In en, this message translates to:
  /// **'Move the map to explore different areas'**
  String get exploreNoSpotsMapHint;

  /// Empty state and end-of-list suggestion to add a spot
  ///
  /// In en, this message translates to:
  /// **'Missing a spot you expected? Add it for the community.'**
  String get exploreNoSpotsAddSuggestion;

  /// FAB: reload spots
  ///
  /// In en, this message translates to:
  /// **'Refresh spots in current view'**
  String get exploreRefreshMapTooltip;

  /// FAB: from satellite to map
  ///
  /// In en, this message translates to:
  /// **'Switch to Map'**
  String get exploreSwitchToMap;

  /// FAB: to satellite/hybrid
  ///
  /// In en, this message translates to:
  /// **'Switch to Satellite'**
  String get exploreSwitchToSatellite;

  /// FAB tooltip when location blocked
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get exploreLocationPermissionDenied;

  /// FAB tooltip for my location
  ///
  /// In en, this message translates to:
  /// **'Center on my location'**
  String get exploreCenterOnMyLocation;

  /// FAB tooltip: turn the map back to north-up and remove its tilt
  ///
  /// In en, this message translates to:
  /// **'Reset map to north and flat'**
  String get mapResetOrientation;

  /// Fullscreen filters panel title
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get exploreFiltersDialogTitle;

  /// Reset all filters
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get exploreClearFilters;

  /// Empty-state action to clear active spot filters
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get exploreClearFiltersAction;

  /// Close filters panel; filters already apply live
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get exploreDoneFilters;

  /// Close filters panel, with live matching spot count in the current map view
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Done · 1 spot} other{Done · {count} spots}}'**
  String exploreDoneFiltersWithCount(int count);

  /// Spot list preview: spot count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} spot} other{{count} spots}}'**
  String exploreSpotCountShort(int count);

  /// Explore spots toggle label shown before the first spot count for the map view has loaded
  ///
  /// In en, this message translates to:
  /// **'spots'**
  String get exploreSpotsLoadingLabel;

  /// Explore activities toggle label: number of activity items in the map view
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 activity} other{{count} activities}}'**
  String exploreCommunityCountShort(int count);

  /// Explore activities toggle label shown before the first activity for the map view has loaded
  ///
  /// In en, this message translates to:
  /// **'activities'**
  String get exploreCommunityLoadingLabel;

  /// Explore activities stream: empty state title
  ///
  /// In en, this message translates to:
  /// **'No recent activity in this area'**
  String get exploreNoCommunityArea;

  /// Explore activities stream: empty state hint
  ///
  /// In en, this message translates to:
  /// **'Check in, plan a session or add a spot to get things going'**
  String get exploreNoCommunityAreaHint;

  /// Empty upcoming and end-of-upcoming suggestion to add an event
  ///
  /// In en, this message translates to:
  /// **'Missing an event you expected? Add it for the community.'**
  String get exploreNoEventsAddSuggestion;

  /// Explore activities kind lens: show every activity type
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get communityStreamFilterAll;

  /// Explore activities kind lens: events only
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get communityStreamFilterEvents;

  /// Explore activities kind lens: check-ins and training plans
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get communityStreamFilterSessions;

  /// Explore activities kind lens: new spots and photos
  ///
  /// In en, this message translates to:
  /// **'Contributions'**
  String get communityStreamFilterContributions;

  /// Explore activities: tooltip and semantics for the kind-lens control on the now row
  ///
  /// In en, this message translates to:
  /// **'Filter activities'**
  String get communityStreamFilterTooltip;

  /// Explore activities: empty state when Events lens has nothing in the retention window
  ///
  /// In en, this message translates to:
  /// **'No recent events in this area'**
  String get communityStreamFilterEmptyEvents;

  /// Explore activities: empty state when Sessions lens has nothing in the retention window
  ///
  /// In en, this message translates to:
  /// **'No recent sessions in this area'**
  String get communityStreamFilterEmptySessions;

  /// Explore activities: empty state when Contributions lens has nothing in the retention window
  ///
  /// In en, this message translates to:
  /// **'No recent contributions in this area'**
  String get communityStreamFilterEmptyContributions;

  /// Explore activities: hint under a kind-lens empty state
  ///
  /// In en, this message translates to:
  /// **'Try another filter or pan the map'**
  String get communityStreamFilterEmptyHint;

  /// Explore community stream: error state title
  ///
  /// In en, this message translates to:
  /// **'Could not load community activity'**
  String get communityStreamLoadFailed;

  /// Explore community stream: retry button in the error state
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get communityStreamRetry;

  /// Explore activities stream: button that loads older past activity from the server
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Show 1 earlier activity} other{Show {count} earlier activities}}'**
  String communityStreamShowEarlier(int count);

  /// Explore activities stream: load-more past button when remaining count is unknown
  ///
  /// In en, this message translates to:
  /// **'Show earlier activities'**
  String get communityStreamShowEarlierGeneric;

  /// Explore activities stream: button that loads further upcoming plans and events with remaining count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Show 1 more upcoming} other{Show {count} more upcoming}}'**
  String communityStreamShowMoreUpcoming(int count);

  /// Explore activities stream: load-more upcoming button when remaining count is unknown
  ///
  /// In en, this message translates to:
  /// **'Show more upcoming'**
  String get communityStreamShowMoreUpcomingGeneric;

  /// Explore activities stream: shown at the top of past history when older pages are exhausted
  ///
  /// In en, this message translates to:
  /// **'Only activity from the last {days} days is shown'**
  String communityStreamPastHistoryLimit(int days);

  /// Explore community stream: divider label between past activity and upcoming plans/events
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get communityStreamNowDivider;

  /// Explore community stream: accessibility label for the floating control that scrolls back to the now divider
  ///
  /// In en, this message translates to:
  /// **'Go to now'**
  String get communityStreamJumpToNow;

  /// Explore community stream: fallback actor name when the user has no display name
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get communityStreamAnonymousActor;

  /// Explore community stream: fallback spot name when none is stored
  ///
  /// In en, this message translates to:
  /// **'Spot'**
  String get communityStreamSpotFallback;

  /// Explore community stream: someone created a spot
  ///
  /// In en, this message translates to:
  /// **'{name} has added this new spot'**
  String communityStreamSpotAdded(String name);

  /// Explore community stream: someone added photo(s) to a spot
  ///
  /// In en, this message translates to:
  /// **'{name} has added {count, plural, one{a new photo} other{{count} new photos}} to this spot'**
  String communityStreamPhotoAdded(String name, int count);

  /// Explore community stream: someone checked in at a spot
  ///
  /// In en, this message translates to:
  /// **'{name} has checked in to this spot'**
  String communityStreamCheckedIn(String name);

  /// Explore community stream: check-in still active, with its expected end (e.g. '3:45 PM today')
  ///
  /// In en, this message translates to:
  /// **'Here until {until}'**
  String communityStreamCheckedInUntil(String until);

  /// Explore community stream: someone has a public training plan at a spot
  ///
  /// In en, this message translates to:
  /// **'{name} is planning a session at this spot'**
  String communityStreamPlanningToTrain(String name);

  /// Explore community stream: someone rated a spot (stars shown separately)
  ///
  /// In en, this message translates to:
  /// **'{name} rated this spot'**
  String communityStreamSpotRated(String name);

  /// Explore community stream: event whose time window includes now
  ///
  /// In en, this message translates to:
  /// **'This event is happening now'**
  String get communityStreamEventHappeningNow;

  /// Explore community stream: event that starts in the future
  ///
  /// In en, this message translates to:
  /// **'This event is coming up'**
  String get communityStreamEventUpcoming;

  /// Explore community stream: event whose end (or start) is in the past
  ///
  /// In en, this message translates to:
  /// **'This event has ended'**
  String get communityStreamEventPast;

  /// Explore community stream: public count of people who marked Going for an event
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one has marked they are going yet} one{1 person is going} other{{count} people are going}}'**
  String communityStreamEventGoing(int count);

  /// Explore community stream: past-tense public count of people who marked Going for an ended event
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one marked they attended} one{1 person attended} other{{count} people attended}}'**
  String communityStreamEventAttended(int count);

  /// Explore community stream: public count of people who marked Interested for an event
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 interested} other{{count} interested}}'**
  String communityStreamEventInterested(int count);

  /// Explore community stream: past-tense public count of people who marked Interested for an ended event
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 was interested} other{{count} were interested}}'**
  String communityStreamEventWereInterested(int count);

  /// Explore community stream: relative time for activity less than a minute old
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get communityStreamJustNow;

  /// Explore community stream: relative time in minutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 min ago} other{{count} min ago}}'**
  String communityStreamMinutesAgo(int count);

  /// Explore community stream: relative time in hours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 hour ago} other{{count} hours ago}}'**
  String communityStreamHoursAgo(int count);

  /// Explore community stream: relative time until an upcoming activity in minutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in 1 min} other{in {count} min}}'**
  String communityStreamInMinutes(int count);

  /// Explore community stream: relative time until an upcoming activity in hours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in 1 hour} other{in {count} hours}}'**
  String communityStreamInHours(int count);

  /// Compact install button on explore PWA banner
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get explorePwaBannerInstall;

  /// Add spot: gallery picker error
  ///
  /// In en, this message translates to:
  /// **'Failed to pick images. Please try again.'**
  String get addSpotPickImagesFailed;

  /// Add spot: camera error
  ///
  /// In en, this message translates to:
  /// **'Failed to take photo. Please try again.'**
  String get addSpotTakePhotoFailed;

  /// Add spot: validation
  ///
  /// In en, this message translates to:
  /// **'Please upload at least one photo of the spot'**
  String get addSpotNeedPhoto;

  /// Add spot: validation
  ///
  /// In en, this message translates to:
  /// **'Please wait for location to be determined or pick a location on the map'**
  String get addSpotNeedLocation;

  /// Add spot: submit failed
  ///
  /// In en, this message translates to:
  /// **'Error creating spot: {error}'**
  String addSpotCreateError(String error);

  /// Add spot: name field label
  ///
  /// In en, this message translates to:
  /// **'Spot name *'**
  String get addSpotNameLabel;

  /// Add spot: name validation
  ///
  /// In en, this message translates to:
  /// **'Please enter a spot name'**
  String get addSpotNameRequired;

  /// Add spot: description label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get addSpotDescriptionLabel;

  /// Add spot: description validation empty
  ///
  /// In en, this message translates to:
  /// **'Please enter a description'**
  String get addSpotDescriptionRequired;

  /// Add spot: description validation length
  ///
  /// In en, this message translates to:
  /// **'Description must be at least 10 characters'**
  String get addSpotDescriptionMinLength;

  /// Add spot: submit in progress
  ///
  /// In en, this message translates to:
  /// **'Adding spot...'**
  String get addSpotCreating;

  /// Add spot: primary submit
  ///
  /// In en, this message translates to:
  /// **'Add spot'**
  String get addSpotCreateButton;

  /// Add spot: map card title
  ///
  /// In en, this message translates to:
  /// **'Select spot location'**
  String get addSpotLocationSectionTitle;

  /// Add spot: GPS loading row
  ///
  /// In en, this message translates to:
  /// **'Getting your location...'**
  String get addSpotGettingLocation;

  /// Add spot: no GPS
  ///
  /// In en, this message translates to:
  /// **'Location not available'**
  String get addSpotLocationNotAvailable;

  /// Add spot: overlay on mini map
  ///
  /// In en, this message translates to:
  /// **'Pick location'**
  String get addSpotPickLocationHint;

  /// Add spot: photos card title
  ///
  /// In en, this message translates to:
  /// **'Select spot images'**
  String get addSpotImagesSectionTitle;

  /// Add spot: choose from gallery
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get addSpotGalleryButton;

  /// Add spot: take photo
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get addSpotCameraButton;

  /// Add spot attributes: good for card
  ///
  /// In en, this message translates to:
  /// **'Good for'**
  String get addSpotGoodForTitle;

  /// Add spot attributes: good for hint
  ///
  /// In en, this message translates to:
  /// **'What parkour skills can be practiced here?'**
  String get addSpotGoodForSubtitle;

  /// Add spot attributes: features card
  ///
  /// In en, this message translates to:
  /// **'Spot features'**
  String get addSpotFeaturesTitle;

  /// Add spot attributes: features hint
  ///
  /// In en, this message translates to:
  /// **'What physical features does this spot have?'**
  String get addSpotFeaturesSubtitle;

  /// Add spot attributes: access card
  ///
  /// In en, this message translates to:
  /// **'Spot access'**
  String get addSpotAccessTitle;

  /// Add spot attributes: access hint
  ///
  /// In en, this message translates to:
  /// **'What is the access level for this spot?'**
  String get addSpotAccessSubtitle;

  /// Add spot attributes: facilities card (form)
  ///
  /// In en, this message translates to:
  /// **'Spot facilities'**
  String get addSpotFacilitiesFormTitle;

  /// Add spot attributes: facilities hint
  ///
  /// In en, this message translates to:
  /// **'What amenities are available at this spot?'**
  String get addSpotFacilitiesSubtitle;

  /// Add spot: long-press hint for good-for chips
  ///
  /// In en, this message translates to:
  /// **'Long press any skill for more info'**
  String get addSpotLongPressHintSkill;

  /// Add spot: long-press hint for feature chips
  ///
  /// In en, this message translates to:
  /// **'Long press any feature for more info'**
  String get addSpotLongPressHintFeature;

  /// Add spot: long-press hint for facilities
  ///
  /// In en, this message translates to:
  /// **'Long press any facility for more info'**
  String get addSpotLongPressHintFacility;

  /// Full-screen map: choose coordinates
  ///
  /// In en, this message translates to:
  /// **'Pick location'**
  String get addSpotPickLocationAppBarTitle;

  /// Location picker hint on mobile
  ///
  /// In en, this message translates to:
  /// **'Tip: You can also add spots from the Explore map by long-pressing on any location.'**
  String get addSpotTipLongPressMobile;

  /// Location picker hint on desktop web
  ///
  /// In en, this message translates to:
  /// **'Tip: You can also add spots from the Explore map by right-clicking on any location.'**
  String get addSpotTipRightClickDesktop;

  /// Event location picker hint on mobile
  ///
  /// In en, this message translates to:
  /// **'Tip: You can also add events from the Explore map by long-pressing on any location.'**
  String get addEventTipLongPressMobile;

  /// Event location picker hint on desktop web
  ///
  /// In en, this message translates to:
  /// **'Tip: You can also add events from the Explore map by right-clicking on any location.'**
  String get addEventTipRightClickDesktop;

  /// Location picker: confirm FAB
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get addSpotUseThisLocation;

  /// Open in maps from address row
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get addSpotDirectionsTooltip;

  /// While reverse-geocoding coordinates
  ///
  /// In en, this message translates to:
  /// **'Getting address...'**
  String get addSpotGettingAddress;

  /// Add event page: app bar title
  ///
  /// In en, this message translates to:
  /// **'Add new event'**
  String get addEventTitle;

  /// Add event page: title field label
  ///
  /// In en, this message translates to:
  /// **'Event title *'**
  String get addEventTitleLabel;

  /// Add event page: title validation empty
  ///
  /// In en, this message translates to:
  /// **'Title is required.'**
  String get addEventTitleRequired;

  /// Add event page: title validation length
  ///
  /// In en, this message translates to:
  /// **'Title is too long.'**
  String get addEventTitleTooLong;

  /// Add event page: description field label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get addEventDescriptionLabel;

  /// Add event page: description validation length
  ///
  /// In en, this message translates to:
  /// **'Description is too long.'**
  String get addEventDescriptionTooLong;

  /// Add event page: website field label
  ///
  /// In en, this message translates to:
  /// **'Website URL'**
  String get addEventWebsiteLabel;

  /// Add event page: website field placeholder
  ///
  /// In en, this message translates to:
  /// **'https://example.com'**
  String get addEventWebsiteHint;

  /// Add event page: poster/cover image section title
  ///
  /// In en, this message translates to:
  /// **'Select event images'**
  String get addEventPhotosSectionTitle;

  /// Add event page: all-day toggle
  ///
  /// In en, this message translates to:
  /// **'All-day event'**
  String get addEventAllDay;

  /// Add event page: timezone field label
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get addEventTimezoneLabel;

  /// Add event page: start date/time row
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get addEventStartLabel;

  /// Add event page: end date/time row
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get addEventEndLabel;

  /// Add event page: end time not chosen
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get addEventEndNotSet;

  /// Add event page: clear end time button
  ///
  /// In en, this message translates to:
  /// **'Clear end'**
  String get addEventClearEndTooltip;

  /// Add event page: date picker title when choosing start date
  ///
  /// In en, this message translates to:
  /// **'Select start date'**
  String get addEventSchedulePickStartDate;

  /// Add event page: time picker title when choosing start time
  ///
  /// In en, this message translates to:
  /// **'Select start time'**
  String get addEventSchedulePickStartTime;

  /// Add event page: date picker title when choosing optional end date after start
  ///
  /// In en, this message translates to:
  /// **'Select end date'**
  String get addEventSchedulePickEndDateOptional;

  /// Add event page: time picker title when choosing optional end time after start
  ///
  /// In en, this message translates to:
  /// **'Select end time'**
  String get addEventSchedulePickEndTimeOptional;

  /// Add event page: skip optional end date/time in chained schedule picker
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get addEventScheduleSkipEnd;

  /// Add event page: combined start/end schedule field label
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get addEventScheduleLabel;

  /// Add event page: spot/list linking section
  ///
  /// In en, this message translates to:
  /// **'Linking'**
  String get addEventLinkingSectionTitle;

  /// Add event page: combined spot link and location section
  ///
  /// In en, this message translates to:
  /// **'Select event location'**
  String get addEventWhereSectionTitle;

  /// Add event page: schedule section title
  ///
  /// In en, this message translates to:
  /// **'Select event schedule'**
  String get addEventWhenSectionTitle;

  /// Add event page: submit blocked until address is geocoded
  ///
  /// In en, this message translates to:
  /// **'Tap the search icon next to the address to confirm it, or pick a location on the map.'**
  String get addEventAddressNeedsResolve;

  /// Add event page: open map picker to link spots
  ///
  /// In en, this message translates to:
  /// **'Link spot'**
  String get addEventLinkSpotButton;

  /// Add event page: linked spot chip
  ///
  /// In en, this message translates to:
  /// **'Spot: {name}'**
  String addEventLinkedSpotLabel(String name);

  /// Add event page: linked spot list chip
  ///
  /// In en, this message translates to:
  /// **'Spot list: {name}'**
  String addEventLinkedSpotListLabel(String name);

  /// Add event page: no map location chosen
  ///
  /// In en, this message translates to:
  /// **'Location not set'**
  String get addEventLocationNotSet;

  /// Event where section: confirmation when a map pin is active
  ///
  /// In en, this message translates to:
  /// **'Map location set'**
  String get addEventExactLocationSet;

  /// Add event page: location section title
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get addEventLocationSectionTitle;

  /// Event where section: explains the three exclusive location modes
  ///
  /// In en, this message translates to:
  /// **'Pick one: one or more spots, one or more spot lists, or a map location.'**
  String get addEventLocationSectionHint;

  /// Event where section: map-pin mode
  ///
  /// In en, this message translates to:
  /// **'Map location'**
  String get addEventWhereModeLocation;

  /// Event where section: linked spots mode
  ///
  /// In en, this message translates to:
  /// **'Spots'**
  String get addEventWhereModeSpots;

  /// Event where section: linked spot list mode
  ///
  /// In en, this message translates to:
  /// **'Spot lists'**
  String get addEventWhereModeLists;

  /// Event where section: map overlay for exact location mode
  ///
  /// In en, this message translates to:
  /// **'Choose on map'**
  String get addEventChooseOnMapHint;

  /// Event where section: map overlay for spots mode
  ///
  /// In en, this message translates to:
  /// **'Choose spots'**
  String get addEventChooseSpotsHint;

  /// Event where section: map overlay for spot lists mode
  ///
  /// In en, this message translates to:
  /// **'Choose spot lists'**
  String get addEventChooseListsHint;

  /// Event where section: empty state in spots mode
  ///
  /// In en, this message translates to:
  /// **'No spots linked'**
  String get addEventSpotsNotSet;

  /// Event where section: empty state in spot lists mode
  ///
  /// In en, this message translates to:
  /// **'No spot list linked'**
  String get addEventListsNotSet;

  /// Event where section: open dialog to link the first spot list
  ///
  /// In en, this message translates to:
  /// **'Add spot list'**
  String get addEventLinkListButton;

  /// Event where section: link an additional spot list
  ///
  /// In en, this message translates to:
  /// **'Add another list'**
  String get addEventAddAnotherListButton;

  /// Event where section: confirm before switching modes with a selection
  ///
  /// In en, this message translates to:
  /// **'Change location type?'**
  String get addEventWhereSwitchTitle;

  /// Event where section: confirm switching location type
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get addEventWhereSwitchConfirm;

  /// Event where section: body when leaving spots mode
  ///
  /// In en, this message translates to:
  /// **'Your linked spots will be removed.'**
  String get addEventWhereSwitchClearsSpots;

  /// Event where section: body when leaving spot lists mode
  ///
  /// In en, this message translates to:
  /// **'Your linked spot lists will be removed.'**
  String get addEventWhereSwitchClearsLists;

  /// Event where section: body when leaving map location mode
  ///
  /// In en, this message translates to:
  /// **'Your map location will be removed.'**
  String get addEventWhereSwitchClearsLocation;

  /// Add event page: snackbar when a pin replaces spots
  ///
  /// In en, this message translates to:
  /// **'Exact location replaced the linked spots.'**
  String get addEventWhereReplacedSpots;

  /// Add event page: snackbar when spots replace a pin
  ///
  /// In en, this message translates to:
  /// **'Linked spots replaced the exact location.'**
  String get addEventWhereReplacedLocation;

  /// Add event page: snackbar when a list replaces pin or spots
  ///
  /// In en, this message translates to:
  /// **'Spot list replaced the previous location.'**
  String get addEventWhereReplacedWithList;

  /// Add event page: snackbar when a pin replaces a linked list
  ///
  /// In en, this message translates to:
  /// **'Exact location replaced {name}.'**
  String addEventWhereReplacedListWithLocation(String name);

  /// Add event page: snackbar when spots replace a linked list
  ///
  /// In en, this message translates to:
  /// **'Linked spots replaced {name}.'**
  String addEventWhereReplacedListWithSpots(String name);

  /// Add event page: address input label
  ///
  /// In en, this message translates to:
  /// **'Exact address'**
  String get addEventAddressLabel;

  /// Add event page: address input hint
  ///
  /// In en, this message translates to:
  /// **'Street, number, city'**
  String get addEventAddressHint;

  /// Add event page: geocode typed address button
  ///
  /// In en, this message translates to:
  /// **'Use address'**
  String get addEventUseAddressButton;

  /// Add event page: open location picker button
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get addEventPickLocationButton;

  /// Add event page: clear typed address button tooltip
  ///
  /// In en, this message translates to:
  /// **'Clear address'**
  String get addEventClearAddressTooltip;

  /// Add event page: validation when resolving an empty address
  ///
  /// In en, this message translates to:
  /// **'Enter an address to search for.'**
  String get addEventAddressRequiredToResolve;

  /// Add event page: typed address geocoding failed
  ///
  /// In en, this message translates to:
  /// **'Could not find coordinates for this address.'**
  String get addEventAddressNotFound;

  /// Add event page: map location helper text
  ///
  /// In en, this message translates to:
  /// **'Pick a location on the map.'**
  String get addEventPickLocationHint;

  /// Add event page: clear map location button
  ///
  /// In en, this message translates to:
  /// **'Clear location'**
  String get addEventClearLocationTooltip;

  /// Add event page: open map picker button
  ///
  /// In en, this message translates to:
  /// **'Pick location'**
  String get addEventPickLocationTooltip;

  /// Add event page: fallback address from coordinates
  ///
  /// In en, this message translates to:
  /// **'Approx. {latitude}, {longitude}'**
  String addEventApproxCoordinates(String latitude, String longitude);

  /// Add event page: submit in progress
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get addEventSubmitting;

  /// Add event page: primary submit
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get addEventSubmitButton;

  /// Add event page: website validation
  ///
  /// In en, this message translates to:
  /// **'Website URL must be a valid http(s) URL.'**
  String get addEventWebsiteInvalid;

  /// Add event page: schedule validation
  ///
  /// In en, this message translates to:
  /// **'End time cannot be before start time.'**
  String get addEventEndBeforeStart;

  /// Add event page: location validation when none is selected
  ///
  /// In en, this message translates to:
  /// **'Location is required.'**
  String get addEventNeedLocationOrLink;

  /// Add event page: photo count validation
  ///
  /// In en, this message translates to:
  /// **'At most {count} photos allowed.'**
  String addEventMaxPhotos(int count);

  /// Add event page: photo upload error
  ///
  /// In en, this message translates to:
  /// **'Could not upload photos. Please try again.'**
  String get addEventUploadPhotosFailed;

  /// Add event page: submit failed
  ///
  /// In en, this message translates to:
  /// **'Could not submit event proposal.'**
  String get addEventSubmitFailed;

  /// Add event page: submit succeeded
  ///
  /// In en, this message translates to:
  /// **'Event submitted to the moderator queue.'**
  String get addEventSubmitSuccess;

  /// Placeholder when a spot or event has no photos yet (cards, detail carousel)
  ///
  /// In en, this message translates to:
  /// **'No images yet'**
  String get noImagesYet;

  /// Spot card: empty description
  ///
  /// In en, this message translates to:
  /// **'No description yet'**
  String get spotCardNoDescription;

  /// Spot card list chip: text before list name (keep trailing space)
  ///
  /// In en, this message translates to:
  /// **'Part of '**
  String get spotCardPartOfPrefix;

  /// Spot card: remove from editable list
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get spotCardRemoveFromListTooltip;

  /// After copying share link
  ///
  /// In en, this message translates to:
  /// **'Spot copied to clipboard!'**
  String get spotCardCopiedToClipboard;

  /// Share or clipboard error
  ///
  /// In en, this message translates to:
  /// **'Failed to share spot: {error}'**
  String spotCardShareFailed(String error);

  /// Badge when external source dropped the spot
  ///
  /// In en, this message translates to:
  /// **'Removed from source'**
  String get spotCardRemovedFromSource;

  /// Check-in tooltip when display name missing
  ///
  /// In en, this message translates to:
  /// **'This person'**
  String get spotCheckInUnnamedPerson;

  /// Avatar tooltip: public check-in
  ///
  /// In en, this message translates to:
  /// **'{name} is here now until {time}'**
  String spotCheckInTooltipPublic(String name, String time);

  /// Avatar tooltip: private check-in
  ///
  /// In en, this message translates to:
  /// **'You\'re here now until {time} — only you can see this check-in'**
  String spotCheckInTooltipPrivate(String time);

  /// Avatar tooltip: public planned session
  ///
  /// In en, this message translates to:
  /// **'{name} plans a session here {timeRange}'**
  String spotTrainingPlanTooltipPublic(String name, String timeRange);

  /// Avatar tooltip: private planned session
  ///
  /// In en, this message translates to:
  /// **'You plan a session here {timeRange} — only you can see this session'**
  String spotTrainingPlanTooltipPrivate(String timeRange);

  /// Avatar tooltip: public planned session during its scheduled window (start time has passed)
  ///
  /// In en, this message translates to:
  /// **'{name} plans a session here until {untilTime}'**
  String spotTrainingPlanTooltipPublicUntil(String name, String untilTime);

  /// Avatar tooltip: private planned session during its scheduled window
  ///
  /// In en, this message translates to:
  /// **'You plan a session here until {untilTime} — only you can see this session'**
  String spotTrainingPlanTooltipPrivateUntil(String untilTime);

  /// No description provided for @spotDetailRouteErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading spot'**
  String get spotDetailRouteErrorLoading;

  /// No description provided for @spotDetailRouteTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Please try again later'**
  String get spotDetailRouteTryAgainLater;

  /// No description provided for @spotDetailRouteNotFound.
  ///
  /// In en, this message translates to:
  /// **'Spot not found'**
  String get spotDetailRouteNotFound;

  /// No description provided for @spotDetailRouteGoToExplore.
  ///
  /// In en, this message translates to:
  /// **'Go to Explore'**
  String get spotDetailRouteGoToExplore;

  /// No description provided for @spotDetailCheckInVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify your check-ins'**
  String get spotDetailCheckInVerifyFailed;

  /// No description provided for @spotDetailCheckInEndPreviousFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not end your previous check-in'**
  String get spotDetailCheckInEndPreviousFailed;

  /// No description provided for @spotDetailCheckInSuccess.
  ///
  /// In en, this message translates to:
  /// **'You’re checked in'**
  String get spotDetailCheckInSuccess;

  /// No description provided for @spotDetailCheckInFailed.
  ///
  /// In en, this message translates to:
  /// **'Check-in failed'**
  String get spotDetailCheckInFailed;

  /// No description provided for @spotDetailCheckInRemoved.
  ///
  /// In en, this message translates to:
  /// **'Check-in removed'**
  String get spotDetailCheckInRemoved;

  /// No description provided for @spotDetailCheckInDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete check-in'**
  String get spotDetailCheckInDeleteFailed;

  /// No description provided for @spotDetailCheckInUpdated.
  ///
  /// In en, this message translates to:
  /// **'Check-in updated'**
  String get spotDetailCheckInUpdated;

  /// No description provided for @spotDetailCheckInUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update check-in'**
  String get spotDetailCheckInUpdateFailed;

  /// No description provided for @spotDetailCheckInFabTooltipSignIn.
  ///
  /// In en, this message translates to:
  /// **'Log in to check in'**
  String get spotDetailCheckInFabTooltipSignIn;

  /// No description provided for @spotDetailCheckInFabTooltipEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit check-in'**
  String get spotDetailCheckInFabTooltipEdit;

  /// No description provided for @spotDetailCheckInFabTooltipCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get spotDetailCheckInFabTooltipCheckIn;

  /// No description provided for @spotDetailSpotCreatedOnDateBy.
  ///
  /// In en, this message translates to:
  /// **'Spot created {date} by '**
  String spotDetailSpotCreatedOnDateBy(String date);

  /// No description provided for @spotDetailSpotCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Spot created by '**
  String get spotDetailSpotCreatedBy;

  /// No description provided for @spotDetailUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'Unknown Source'**
  String get spotDetailUnknownSource;

  /// No description provided for @spotDetailSpotImportedOnDateFrom.
  ///
  /// In en, this message translates to:
  /// **'Spot imported {date} from '**
  String spotDetailSpotImportedOnDateFrom(String date);

  /// No description provided for @spotDetailSpotImportedFrom.
  ///
  /// In en, this message translates to:
  /// **'Spot imported from '**
  String get spotDetailSpotImportedFrom;

  /// No description provided for @spotDetailFromFolder.
  ///
  /// In en, this message translates to:
  /// **' from the folder '**
  String get spotDetailFromFolder;

  /// No description provided for @spotDetailImprovedByAfterComma.
  ///
  /// In en, this message translates to:
  /// **', improved by '**
  String get spotDetailImprovedByAfterComma;

  /// No description provided for @spotDetailImprovedByAfterAnd.
  ///
  /// In en, this message translates to:
  /// **' and improved by '**
  String get spotDetailImprovedByAfterAnd;

  /// No description provided for @spotDetailListJoinAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get spotDetailListJoinAnd;

  /// No description provided for @spotDetailListJoinComma.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get spotDetailListJoinComma;

  /// No description provided for @spotDetailLastUpdatedAfterCommaAnd.
  ///
  /// In en, this message translates to:
  /// **', and last updated {date}.'**
  String spotDetailLastUpdatedAfterCommaAnd(String date);

  /// No description provided for @spotDetailLastUpdatedAfterAnd.
  ///
  /// In en, this message translates to:
  /// **' and last updated {date}.'**
  String spotDetailLastUpdatedAfterAnd(String date);

  /// No description provided for @spotDetailDateToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get spotDetailDateToday;

  /// No description provided for @spotDetailDateYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get spotDetailDateYesterday;

  /// No description provided for @communityDateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get communityDateTomorrow;

  /// Training window on one calendar day for community UI
  ///
  /// In en, this message translates to:
  /// **'From {startTime} until {endTime} {day}'**
  String communityActivityTrainSameDay(
    String startTime,
    String endTime,
    String day,
  );

  /// Training window spanning two calendar days for community UI
  ///
  /// In en, this message translates to:
  /// **'From {startTime} {startDay} until {endTime} {endDay}'**
  String communityActivityTrainSpan(
    String startTime,
    String startDay,
    String endTime,
    String endDay,
  );

  /// No description provided for @communityShareSpotFallbackName.
  ///
  /// In en, this message translates to:
  /// **'this spot'**
  String get communityShareSpotFallbackName;

  /// No description provided for @communityShareCheckInNarrative.
  ///
  /// In en, this message translates to:
  /// **'I\'m now training at {spotName} until about {untilPhrase}'**
  String communityShareCheckInNarrative(String spotName, String untilPhrase);

  /// No description provided for @communityShareTrainingPlanNarrative.
  ///
  /// In en, this message translates to:
  /// **'I\'m planning a session at {spotName} {relativeDay} from {startTime}'**
  String communityShareTrainingPlanNarrative(
    String spotName,
    String relativeDay,
    String startTime,
  );

  /// No description provided for @communityActivityShareCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Message copied to clipboard!'**
  String get communityActivityShareCopiedToClipboard;

  /// No description provided for @communityActivityShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to share: {error}'**
  String communityActivityShareFailed(String error);

  /// No description provided for @spotDetailDateDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day ago} other{{count} days ago}}'**
  String spotDetailDateDaysAgo(int count);

  /// No description provided for @spotDetailDateWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 week ago} other{{count} weeks ago}}'**
  String spotDetailDateWeeksAgo(int count);

  /// No description provided for @spotDetailDateMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 month ago} other{{count} months ago}}'**
  String spotDetailDateMonthsAgo(int count);

  /// No description provided for @spotDetailDateYearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 year ago} other{{count} years ago}}'**
  String spotDetailDateYearsAgo(int count);

  /// Relative future date in days
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in 1 day} other{in {count} days}}'**
  String spotDetailDateInDays(int count);

  /// Relative future date in weeks
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in 1 week} other{in {count} weeks}}'**
  String spotDetailDateInWeeks(int count);

  /// Relative future date in months
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in 1 month} other{in {count} months}}'**
  String spotDetailDateInMonths(int count);

  /// Relative future date in years
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in 1 year} other{in {count} years}}'**
  String spotDetailDateInYears(int count);

  /// No description provided for @spotDetailCopySpotFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to copy spot: {error}'**
  String spotDetailCopySpotFailed(String error);

  /// No description provided for @spotDetailAddressCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Address copied to clipboard!'**
  String get spotDetailAddressCopiedToClipboard;

  /// Snackbar after long-pressing a spot or event name to copy it
  ///
  /// In en, this message translates to:
  /// **'Name copied to clipboard!'**
  String get nameCopiedToClipboard;

  /// Screen reader hint for the long-press action that copies a name or address
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyToClipboardHint;

  /// No description provided for @spotDetailCopyAddressFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to copy address: {error}'**
  String spotDetailCopyAddressFailed(String error);

  /// No description provided for @spotDetailOpenMapsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open maps app: {error}'**
  String spotDetailOpenMapsFailed(String error);

  /// No description provided for @spotDetailMoreActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get spotDetailMoreActionsTooltip;

  /// No description provided for @spotDetailMenuLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get spotDetailMenuLogin;

  /// No description provided for @spotDetailMenuLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue'**
  String get spotDetailMenuLoginSubtitle;

  /// No description provided for @spotDetailMenuFlagDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Flag as duplicate'**
  String get spotDetailMenuFlagDuplicate;

  /// No description provided for @spotDetailMenuFlagDuplicateSubtitleYes.
  ///
  /// In en, this message translates to:
  /// **'This spot is a duplicate'**
  String get spotDetailMenuFlagDuplicateSubtitleYes;

  /// No description provided for @spotDetailMenuFlagDuplicateSubtitleNo.
  ///
  /// In en, this message translates to:
  /// **'Already marked as duplicate'**
  String get spotDetailMenuFlagDuplicateSubtitleNo;

  /// No description provided for @spotDetailMenuSuggestPhoto.
  ///
  /// In en, this message translates to:
  /// **'Suggest photo'**
  String get spotDetailMenuSuggestPhoto;

  /// No description provided for @spotDetailMenuSuggestPhotoSubtitleYes.
  ///
  /// In en, this message translates to:
  /// **'Submit photos for this spot'**
  String get spotDetailMenuSuggestPhotoSubtitleYes;

  /// No description provided for @spotDetailMenuSuggestPhotoSubtitleNo.
  ///
  /// In en, this message translates to:
  /// **'Cannot suggest photos for duplicates'**
  String get spotDetailMenuSuggestPhotoSubtitleNo;

  /// No description provided for @spotDetailMenuSuggestEdit.
  ///
  /// In en, this message translates to:
  /// **'Suggest an edit'**
  String get spotDetailMenuSuggestEdit;

  /// No description provided for @spotDetailMenuSuggestEditSubtitleYes.
  ///
  /// In en, this message translates to:
  /// **'Propose changes to this spot'**
  String get spotDetailMenuSuggestEditSubtitleYes;

  /// No description provided for @spotDetailMenuSuggestEditSubtitleNo.
  ///
  /// In en, this message translates to:
  /// **'Cannot suggest edits for duplicates'**
  String get spotDetailMenuSuggestEditSubtitleNo;

  /// No description provided for @spotDetailMenuReportSpot.
  ///
  /// In en, this message translates to:
  /// **'Report spot'**
  String get spotDetailMenuReportSpot;

  /// No description provided for @spotDetailMenuReportSpotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help us review this spot'**
  String get spotDetailMenuReportSpotSubtitle;

  /// No description provided for @spotDetailMenuEditSpot.
  ///
  /// In en, this message translates to:
  /// **'Edit spot'**
  String get spotDetailMenuEditSpot;

  /// No description provided for @spotDetailMenuEditSpotSubtitleNative.
  ///
  /// In en, this message translates to:
  /// **'Create native spot first'**
  String get spotDetailMenuEditSpotSubtitleNative;

  /// No description provided for @spotDetailMenuEditSpotSubtitleMod.
  ///
  /// In en, this message translates to:
  /// **'Moderator only'**
  String get spotDetailMenuEditSpotSubtitleMod;

  /// No description provided for @spotDetailMenuMarkDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Mark as duplicate'**
  String get spotDetailMenuMarkDuplicate;

  /// No description provided for @spotDetailMenuMarkDuplicateSubtitleDup.
  ///
  /// In en, this message translates to:
  /// **'Already marked as duplicate'**
  String get spotDetailMenuMarkDuplicateSubtitleDup;

  /// No description provided for @spotDetailMenuMarkDuplicateSubtitleMod.
  ///
  /// In en, this message translates to:
  /// **'Moderator only'**
  String get spotDetailMenuMarkDuplicateSubtitleMod;

  /// No description provided for @spotDetailMenuRemoveDuplicateStatus.
  ///
  /// In en, this message translates to:
  /// **'Remove duplicate'**
  String get spotDetailMenuRemoveDuplicateStatus;

  /// No description provided for @spotDetailMenuRemoveDuplicateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore original listing'**
  String get spotDetailMenuRemoveDuplicateSubtitle;

  /// No description provided for @spotDetailMenuCreateNative.
  ///
  /// In en, this message translates to:
  /// **'Create native spot'**
  String get spotDetailMenuCreateNative;

  /// No description provided for @spotDetailMenuCreateNativeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy from external source'**
  String get spotDetailMenuCreateNativeSubtitle;

  /// No description provided for @spotDetailMenuCreateEvent.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get spotDetailMenuCreateEvent;

  /// No description provided for @spotDetailMenuCreateEventSubtitle.
  ///
  /// In en, this message translates to:
  /// **'At this spot'**
  String get spotDetailMenuCreateEventSubtitle;

  /// No description provided for @spotDetailMenuHideSpot.
  ///
  /// In en, this message translates to:
  /// **'Hide spot'**
  String get spotDetailMenuHideSpot;

  /// No description provided for @spotDetailMenuHideSpotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide from public view'**
  String get spotDetailMenuHideSpotSubtitle;

  /// No description provided for @spotDetailMenuUnhideSpot.
  ///
  /// In en, this message translates to:
  /// **'Unhide spot'**
  String get spotDetailMenuUnhideSpot;

  /// No description provided for @spotDetailMenuUnhideSpotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show in app again'**
  String get spotDetailMenuUnhideSpotSubtitle;

  /// No description provided for @spotDetailMenuDeleteSpot.
  ///
  /// In en, this message translates to:
  /// **'Delete spot'**
  String get spotDetailMenuDeleteSpot;

  /// No description provided for @spotDetailMenuDeleteSubtitleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin only'**
  String get spotDetailMenuDeleteSubtitleAdmin;

  /// No description provided for @spotDetailMenuTriggerResize.
  ///
  /// In en, this message translates to:
  /// **'Trigger image resize'**
  String get spotDetailMenuTriggerResize;

  /// No description provided for @spotDetailMenuTriggerResizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create missing 1200×1200 versions'**
  String get spotDetailMenuTriggerResizeSubtitle;

  /// Admin spot/event detail menu: open image URL diagnostics
  ///
  /// In en, this message translates to:
  /// **'Image URLs overview'**
  String get spotDetailMenuImageUrls;

  /// Admin spot/event detail menu subtitle for image URL diagnostics
  ///
  /// In en, this message translates to:
  /// **'Original, resized, and API URLs'**
  String get spotDetailMenuImageUrlsSubtitle;

  /// Admin image URL overview dialog title
  ///
  /// In en, this message translates to:
  /// **'Image URLs — {entityLabel}'**
  String adminImageUrlsDialogTitle(String entityLabel);

  /// No description provided for @adminImageUrlsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No images to show.'**
  String get adminImageUrlsEmpty;

  /// No description provided for @adminImageUrlsImageIndex.
  ///
  /// In en, this message translates to:
  /// **'Image {index} of {total}'**
  String adminImageUrlsImageIndex(int index, int total);

  /// No description provided for @adminImageUrlsLabelFirestore.
  ///
  /// In en, this message translates to:
  /// **'Firestore (original)'**
  String get adminImageUrlsLabelFirestore;

  /// No description provided for @adminImageUrlsLabel1200x1200.
  ///
  /// In en, this message translates to:
  /// **'Expected 1200×1200'**
  String get adminImageUrlsLabel1200x1200;

  /// No description provided for @adminImageUrlsLabel1200x630.
  ///
  /// In en, this message translates to:
  /// **'Expected 1200×630'**
  String get adminImageUrlsLabel1200x630;

  /// No description provided for @adminImageUrlsLabelActualDownload.
  ///
  /// In en, this message translates to:
  /// **'Actual resized download URL'**
  String get adminImageUrlsLabelActualDownload;

  /// No description provided for @adminImageUrlsLabelSpotsApi.
  ///
  /// In en, this message translates to:
  /// **'Spots API URL'**
  String get adminImageUrlsLabelSpotsApi;

  /// No description provided for @adminImageUrlsStatusExists.
  ///
  /// In en, this message translates to:
  /// **'Exists'**
  String get adminImageUrlsStatusExists;

  /// No description provided for @adminImageUrlsStatusMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get adminImageUrlsStatusMissing;

  /// No description provided for @adminImageUrlsStatusNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not a resizable Firebase Storage image.'**
  String get adminImageUrlsStatusNotApplicable;

  /// No description provided for @adminImageUrlsPreviewOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get adminImageUrlsPreviewOriginal;

  /// No description provided for @adminImageUrlsPreview1200.
  ///
  /// In en, this message translates to:
  /// **'1200×1200'**
  String get adminImageUrlsPreview1200;

  /// No description provided for @adminImageUrlsPreview630.
  ///
  /// In en, this message translates to:
  /// **'1200×630'**
  String get adminImageUrlsPreview630;

  /// No description provided for @adminImageUrlsCopyRow.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get adminImageUrlsCopyRow;

  /// No description provided for @adminImageUrlsCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get adminImageUrlsCopyAll;

  /// No description provided for @adminImageUrlsCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get adminImageUrlsCopiedToClipboard;

  /// No description provided for @adminImageUrlsApiFootnote.
  ///
  /// In en, this message translates to:
  /// **'The Spots API URL row shows the preferred 1200×1200 transform. At runtime the API falls back to 1200×630 or the original when 1200×1200 is missing.'**
  String get adminImageUrlsApiFootnote;

  /// No description provided for @adminImageUrlsEventApiFootnote.
  ///
  /// In en, this message translates to:
  /// **'There is no events API. The Spots API URL row shows the same 1200×1200 transform used for spot imageUrls.'**
  String get adminImageUrlsEventApiFootnote;

  /// Admin screen: classify spot/event resized Storage variants
  ///
  /// In en, this message translates to:
  /// **'Resized images'**
  String get adminResizedImagesTitle;

  /// No description provided for @adminResizedImagesAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Administrator access required'**
  String get adminResizedImagesAccessDenied;

  /// No description provided for @adminResizedImagesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get adminResizedImagesRetry;

  /// No description provided for @adminResizedImagesRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get adminResizedImagesRefresh;

  /// No description provided for @adminResizedImagesLoading.
  ///
  /// In en, this message translates to:
  /// **'Scanning Storage and Firestore…'**
  String get adminResizedImagesLoading;

  /// No description provided for @adminResizedImagesTabNone.
  ///
  /// In en, this message translates to:
  /// **'No resize'**
  String get adminResizedImagesTabNone;

  /// No description provided for @adminResizedImagesTabOnly630.
  ///
  /// In en, this message translates to:
  /// **'Only 1200×630'**
  String get adminResizedImagesTabOnly630;

  /// No description provided for @adminResizedImagesTabHas1200.
  ///
  /// In en, this message translates to:
  /// **'Has 1200×1200'**
  String get adminResizedImagesTabHas1200;

  /// No description provided for @adminResizedImagesSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'No resize: {images} images · {entities} spots/events'**
  String adminResizedImagesSummaryNone(int images, int entities);

  /// No description provided for @adminResizedImagesSummaryOnly630.
  ///
  /// In en, this message translates to:
  /// **'Only 1200×630: {images} images · {entities} spots/events'**
  String adminResizedImagesSummaryOnly630(int images, int entities);

  /// No description provided for @adminResizedImagesSummaryHas1200.
  ///
  /// In en, this message translates to:
  /// **'Has 1200×1200: {images} images · {entities} spots/events'**
  String adminResizedImagesSummaryHas1200(int images, int entities);

  /// No description provided for @adminResizedImagesBreakdownSpots.
  ///
  /// In en, this message translates to:
  /// **'Spots: {images} images · {entities} places'**
  String adminResizedImagesBreakdownSpots(int images, int entities);

  /// No description provided for @adminResizedImagesBreakdownEvents.
  ///
  /// In en, this message translates to:
  /// **'Events: {images} images · {entities} events'**
  String adminResizedImagesBreakdownEvents(int images, int entities);

  /// No description provided for @adminResizedImagesEmptyNone.
  ///
  /// In en, this message translates to:
  /// **'Every spot and event image has at least one resized version.'**
  String get adminResizedImagesEmptyNone;

  /// No description provided for @adminResizedImagesEmptyOnly630.
  ///
  /// In en, this message translates to:
  /// **'No images are stuck on 1200×630 only.'**
  String get adminResizedImagesEmptyOnly630;

  /// No description provided for @adminResizedImagesOkTitle.
  ///
  /// In en, this message translates to:
  /// **'Images with 1200×1200'**
  String get adminResizedImagesOkTitle;

  /// No description provided for @adminResizedImagesOkBody.
  ///
  /// In en, this message translates to:
  /// **'Counts only — open a spot or event’s image URLs overview to inspect individual files.'**
  String get adminResizedImagesOkBody;

  /// No description provided for @adminResizedImagesKindSpot.
  ///
  /// In en, this message translates to:
  /// **'Spot'**
  String get adminResizedImagesKindSpot;

  /// No description provided for @adminResizedImagesKindEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get adminResizedImagesKindEvent;

  /// No description provided for @adminResizedImagesMissingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 image with no resized version} other{{count} images with no resized version}}'**
  String adminResizedImagesMissingCount(int count);

  /// No description provided for @adminResizedImagesOnly630Count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 image with 1200×630 only} other{{count} images with 1200×630 only}}'**
  String adminResizedImagesOnly630Count(int count);

  /// No description provided for @adminResizedImagesViewSpot.
  ///
  /// In en, this message translates to:
  /// **'View spot'**
  String get adminResizedImagesViewSpot;

  /// No description provided for @adminResizedImagesViewEvent.
  ///
  /// In en, this message translates to:
  /// **'View event'**
  String get adminResizedImagesViewEvent;

  /// No description provided for @adminResizedImagesEditSpot.
  ///
  /// In en, this message translates to:
  /// **'Edit spot'**
  String get adminResizedImagesEditSpot;

  /// No description provided for @adminResizedImagesAndMore.
  ///
  /// In en, this message translates to:
  /// **'… and {count} more'**
  String adminResizedImagesAndMore(int count);

  /// No description provided for @adminResizedImagesCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to check: {error}'**
  String adminResizedImagesCheckFailed(String error);

  /// No description provided for @spotDetailExternalSourceCannotEdit.
  ///
  /// In en, this message translates to:
  /// **'Spots from external sources cannot be edited. Please create a native spot first using “Mark as Duplicate” → “Create Native Spot”.'**
  String get spotDetailExternalSourceCannotEdit;

  /// No description provided for @spotDetailOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get spotDetailOk;

  /// No description provided for @spotDetailUnableEditNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to edit this spot right now.'**
  String get spotDetailUnableEditNow;

  /// No description provided for @spotDetailOnlyAdminsDelete.
  ///
  /// In en, this message translates to:
  /// **'Only administrators can delete spots.'**
  String get spotDetailOnlyAdminsDelete;

  /// No description provided for @spotDetailResizeAllHaveVersions.
  ///
  /// In en, this message translates to:
  /// **'All images already have 1200×1200 versions'**
  String get spotDetailResizeAllHaveVersions;

  /// No description provided for @spotDetailResizeSummary.
  ///
  /// In en, this message translates to:
  /// **'Resize: {triggered} triggered, {verified} verified{failedPart}'**
  String spotDetailResizeSummary(
    int triggered,
    int verified,
    String failedPart,
  );

  /// No description provided for @spotDetailResizeFailedPart.
  ///
  /// In en, this message translates to:
  /// **', {failed} failed'**
  String spotDetailResizeFailedPart(int failed);

  /// No description provided for @spotDetailResizeTriggerFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to trigger resize: {error}'**
  String spotDetailResizeTriggerFailed(String error);

  /// No description provided for @spotDetailUnableFlagDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Unable to flag this spot as duplicate right now.'**
  String get spotDetailUnableFlagDuplicate;

  /// No description provided for @spotDetailThanksDuplicateReport.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your duplicate report has been submitted.'**
  String get spotDetailThanksDuplicateReport;

  /// No description provided for @spotDetailUnableSuggestPhotos.
  ///
  /// In en, this message translates to:
  /// **'Unable to suggest photos for this spot right now.'**
  String get spotDetailUnableSuggestPhotos;

  /// No description provided for @spotDetailCannotSuggestPhotosDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Cannot suggest photos for duplicate spots.'**
  String get spotDetailCannotSuggestPhotosDuplicate;

  /// No description provided for @spotDetailThanksPhotoSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your photo suggestion has been submitted for review.'**
  String get spotDetailThanksPhotoSuggestion;

  /// No description provided for @spotDetailUnableSuggestEdits.
  ///
  /// In en, this message translates to:
  /// **'Unable to suggest edits for this spot right now.'**
  String get spotDetailUnableSuggestEdits;

  /// No description provided for @spotDetailCannotSuggestEditsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Cannot suggest edits for duplicate spots.'**
  String get spotDetailCannotSuggestEditsDuplicate;

  /// No description provided for @spotDetailThanksEditSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your edit suggestion has been submitted for review.'**
  String get spotDetailThanksEditSuggestion;

  /// No description provided for @spotDetailUnableReportNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to report this spot right now.'**
  String get spotDetailUnableReportNow;

  /// No description provided for @spotDetailThanksReportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your report has been submitted.'**
  String get spotDetailThanksReportSubmitted;

  /// No description provided for @spotDetailUnableAddToList.
  ///
  /// In en, this message translates to:
  /// **'Unable to add this spot to a list right now.'**
  String get spotDetailUnableAddToList;

  /// No description provided for @spotDetailNoSpotListsAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to spot lists.'**
  String get spotDetailNoSpotListsAccess;

  /// No description provided for @spotDetailListCreatedAndAdded.
  ///
  /// In en, this message translates to:
  /// **'List created and spot added!'**
  String get spotDetailListCreatedAndAdded;

  /// No description provided for @spotDetailSpotAddedToList.
  ///
  /// In en, this message translates to:
  /// **'Spot added to list!'**
  String get spotDetailSpotAddedToList;

  /// No description provided for @spotDetailEditReportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit & report'**
  String get spotDetailEditReportTooltip;

  /// No description provided for @spotDetailShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get spotDetailShareTooltip;

  /// No description provided for @spotDetailQuickActionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get spotDetailQuickActionSave;

  /// No description provided for @spotDetailQuickActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get spotDetailQuickActionEdit;

  /// No description provided for @spotDetailQuickActionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get spotDetailQuickActionShare;

  /// No description provided for @spotDetailQuickActionRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get spotDetailQuickActionRate;

  /// No description provided for @spotDetailRatingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Community rating and your stars'**
  String get spotDetailRatingTooltip;

  /// No description provided for @spotDetailPresenceHereNow.
  ///
  /// In en, this message translates to:
  /// **'Here now'**
  String get spotDetailPresenceHereNow;

  /// No description provided for @spotDetailCommunitySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get spotDetailCommunitySectionTitle;

  /// No description provided for @spotDetailCommunitySectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check in or plan a session so others know when you’re here.'**
  String get spotDetailCommunitySectionSubtitle;

  /// No description provided for @spotDetailCommunityNobodyHere.
  ///
  /// In en, this message translates to:
  /// **'No one’s checked in yet. Check in to let others know you’re here.'**
  String get spotDetailCommunityNobodyHere;

  /// No description provided for @spotDetailCommunityNobodyHereShort.
  ///
  /// In en, this message translates to:
  /// **'No one’s here yet.'**
  String get spotDetailCommunityNobodyHereShort;

  /// No description provided for @spotDetailCommunityNobodySocialShort.
  ///
  /// In en, this message translates to:
  /// **'No one’s here or planning ahead yet.'**
  String get spotDetailCommunityNobodySocialShort;

  /// No description provided for @spotDetailCommunityActivityLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load community activity.'**
  String get spotDetailCommunityActivityLoadError;

  /// No description provided for @spotDetailCommunityActivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show right now.'**
  String get spotDetailCommunityActivityEmpty;

  /// No description provided for @spotDetailCommunityViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get spotDetailCommunityViewAll;

  /// No description provided for @spotDetailCommunityCheckInButton.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get spotDetailCommunityCheckInButton;

  /// No description provided for @spotDetailCommunityEditCheckInButton.
  ///
  /// In en, this message translates to:
  /// **'Edit check-in'**
  String get spotDetailCommunityEditCheckInButton;

  /// No description provided for @spotDetailCommunitySignInToCheckInButton.
  ///
  /// In en, this message translates to:
  /// **'Log in to check in'**
  String get spotDetailCommunitySignInToCheckInButton;

  /// No description provided for @spotDetailCommunityPlanningVisitButton.
  ///
  /// In en, this message translates to:
  /// **'Plan a session'**
  String get spotDetailCommunityPlanningVisitButton;

  /// No description provided for @spotDetailCommunityPlanningVisitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Set when you’ll train here.'**
  String get spotDetailCommunityPlanningVisitTooltip;

  /// Hover text for Community Check in button (no active check-in)
  ///
  /// In en, this message translates to:
  /// **'Show others you’re here now.'**
  String get spotDetailCommunityCheckInButtonTooltip;

  /// Hover text for Community Edit check-in button
  ///
  /// In en, this message translates to:
  /// **'Update your check-in.'**
  String get spotDetailCommunityEditCheckInButtonTooltip;

  /// Hover text for Community sign-in-to-check-in button
  ///
  /// In en, this message translates to:
  /// **'Log in to check in here.'**
  String get spotDetailCommunitySignInToCheckInButtonTooltip;

  /// No description provided for @spotDetailCommunityPlanningToTrain.
  ///
  /// In en, this message translates to:
  /// **'Planned sessions'**
  String get spotDetailCommunityPlanningToTrain;

  /// Community dialog section for people who publicly checked in during the last 90 days
  ///
  /// In en, this message translates to:
  /// **'Recently trained'**
  String get spotDetailCommunityRecentlyTrained;

  /// Tooltip for the recent-trainers avatar stack on spot detail Community
  ///
  /// In en, this message translates to:
  /// **'People who checked in here in the last 90 days'**
  String get spotDetailCommunityRecentTrainersTooltip;

  /// Spot Community caption when unique people and check-in counts differ
  ///
  /// In en, this message translates to:
  /// **'{peopleCount, plural, one{1 person} other{{peopleCount} people}} trained here {checkInCount} times in the last 90 days'**
  String spotDetailCommunityTrainingVolumeBoth(
    int peopleCount,
    int checkInCount,
  );

  /// Spot Community caption when unique people equals check-in count
  ///
  /// In en, this message translates to:
  /// **'{peopleCount, plural, one{1 person trained here in the last 90 days} other{{peopleCount} people trained here in the last 90 days}}'**
  String spotDetailCommunityTrainingVolumePeople(int peopleCount);

  /// Subtitle under a recent trainer in the Community dialog
  ///
  /// In en, this message translates to:
  /// **'Last trained {when}'**
  String spotDetailCommunityRecentLastTrained(String when);

  /// No description provided for @spotDetailCommunityNobodyPlanningShort.
  ///
  /// In en, this message translates to:
  /// **'No planned sessions yet.'**
  String get spotDetailCommunityNobodyPlanningShort;

  /// No description provided for @spotDetailCommunitySignInToPlanButton.
  ///
  /// In en, this message translates to:
  /// **'Log in to plan a session'**
  String get spotDetailCommunitySignInToPlanButton;

  /// No description provided for @spotDetailCommunityEditTrainingPlanButton.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get spotDetailCommunityEditTrainingPlanButton;

  /// Title for new check-in dialog on spot detail
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get spotCheckInDialogTitle;

  /// Title for edit check-in dialog on spot detail
  ///
  /// In en, this message translates to:
  /// **'Edit check-in'**
  String get spotCheckInDialogTitleEdit;

  /// Intro paragraph for new check-in dialog; task purpose only—visibility lives on the share switch
  ///
  /// In en, this message translates to:
  /// **'Let others know you’re training here and roughly when you’ll finish.'**
  String get spotCheckInDialogIntroNew;

  /// Intro paragraph for edit check-in dialog
  ///
  /// In en, this message translates to:
  /// **'Change your arrival and end times, who can see this check-in, and your note.'**
  String get spotCheckInDialogIntroEdit;

  /// Title for visibility switch on check-in dialog
  ///
  /// In en, this message translates to:
  /// **'Share publicly'**
  String get spotCheckInDialogSharePublic;

  /// Subtitle for share switch: where a public check-in appears
  ///
  /// In en, this message translates to:
  /// **'Shows on this spot until that time, then stays in Activities.'**
  String get spotCheckInDialogShareSub;

  /// No description provided for @spotCheckInDialogLabelArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get spotCheckInDialogLabelArrived;

  /// No description provided for @spotCheckInDialogLabelHereUntil.
  ///
  /// In en, this message translates to:
  /// **'Here until'**
  String get spotCheckInDialogLabelHereUntil;

  /// No description provided for @spotCheckInDialogLabelUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get spotCheckInDialogLabelUntil;

  /// No description provided for @spotCheckInDialogStillHere.
  ///
  /// In en, this message translates to:
  /// **'Still here'**
  String get spotCheckInDialogStillHere;

  /// No description provided for @spotCheckInDialogEndNow.
  ///
  /// In en, this message translates to:
  /// **'End now'**
  String get spotCheckInDialogEndNow;

  /// No description provided for @spotCheckInDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get spotCheckInDialogCancel;

  /// No description provided for @spotCheckInDialogSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get spotCheckInDialogSave;

  /// No description provided for @spotCheckInDialogDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get spotCheckInDialogDelete;

  /// No description provided for @spotCheckInDialogConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete check-in?'**
  String get spotCheckInDialogConfirmDeleteTitle;

  /// No description provided for @spotCheckInDialogConfirmDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes this visit from your history. It doesn’t remove the spot from your Been to list.'**
  String get spotCheckInDialogConfirmDeleteBody;

  /// No description provided for @spotCheckInDialogExtendBannerText.
  ///
  /// In en, this message translates to:
  /// **'You have a recently expired check-in here.'**
  String get spotCheckInDialogExtendBannerText;

  /// No description provided for @spotCheckInDialogExtendInstead.
  ///
  /// In en, this message translates to:
  /// **'Extend that check-in instead'**
  String get spotCheckInDialogExtendInstead;

  /// Warning when user has an active check-in at a named spot
  ///
  /// In en, this message translates to:
  /// **'You’re currently checked in at {spotName}. Checking in here will end that check-in.'**
  String spotCheckInDialogActiveElsewhereAtNamed(String spotName);

  /// No description provided for @spotCheckInDialogActiveElsewhereUnnamed.
  ///
  /// In en, this message translates to:
  /// **'You’re checked in at another spot. Checking in here will end that check-in.'**
  String get spotCheckInDialogActiveElsewhereUnnamed;

  /// No description provided for @spotCheckInDialogActiveElsewhereMultiple.
  ///
  /// In en, this message translates to:
  /// **'You have active check-ins at other spots. Checking in here will end those check-ins.'**
  String get spotCheckInDialogActiveElsewhereMultiple;

  /// No description provided for @spotCheckInDialogNudgeEarlier.
  ///
  /// In en, this message translates to:
  /// **'15 minutes earlier'**
  String get spotCheckInDialogNudgeEarlier;

  /// No description provided for @spotCheckInDialogNudgeLater.
  ///
  /// In en, this message translates to:
  /// **'15 minutes later'**
  String get spotCheckInDialogNudgeLater;

  /// Shown when checking in from an eligible training plan; explains the plan will be removed
  ///
  /// In en, this message translates to:
  /// **'Saving replaces your planned session with this check-in. Your planned end time is pre-filled below.'**
  String get spotCheckInDialogTrainingPlanConversionBanner;

  /// Shared label for optional note field on check-in and training-plan dialogs
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get spotDetailSessionNoteLabel;

  /// Placeholder hint for optional session note
  ///
  /// In en, this message translates to:
  /// **'e.g. skills or drills you’re working on'**
  String get spotDetailSessionNoteHint;

  /// No description provided for @spotTrainingPlanDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan a session here'**
  String get spotTrainingPlanDialogTitle;

  /// No description provided for @spotTrainingPlanDialogTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get spotTrainingPlanDialogTitleEdit;

  /// Prompt in edit planned-session dialog to switch to a live check-in
  ///
  /// In en, this message translates to:
  /// **'Here now? Check in so others know you’ve arrived.'**
  String get spotTrainingPlanDialogCheckInCtaBody;

  /// Edit planned session: prompt to check in before the planned window starts (linked check-in still allowed)
  ///
  /// In en, this message translates to:
  /// **'Here already? Check in so others know you’ve arrived.'**
  String get spotTrainingPlanDialogCheckInCtaBodyEarly;

  /// Button to leave edit plan and open check-in
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get spotTrainingPlanDialogCheckInCtaButton;

  /// Body for plan-session dialog; task only—visibility lives on the share switch
  ///
  /// In en, this message translates to:
  /// **'Choose start and end times.'**
  String get spotTrainingPlanDialogBody;

  /// No description provided for @spotTrainingPlanDialogSharePublic.
  ///
  /// In en, this message translates to:
  /// **'Share publicly'**
  String get spotTrainingPlanDialogSharePublic;

  /// Subtitle for share switch: where a public planned session appears
  ///
  /// In en, this message translates to:
  /// **'Shows on this spot and in Activities.'**
  String get spotTrainingPlanDialogShareSub;

  /// No description provided for @spotTrainingPlanDialogStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get spotTrainingPlanDialogStartLabel;

  /// No description provided for @spotTrainingPlanDialogEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get spotTrainingPlanDialogEndLabel;

  /// No description provided for @spotTrainingPlanDialogSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get spotTrainingPlanDialogSave;

  /// No description provided for @spotTrainingPlanDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get spotTrainingPlanDialogCancel;

  /// No description provided for @spotTrainingPlanDialogDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove session'**
  String get spotTrainingPlanDialogDelete;

  /// No description provided for @spotTrainingPlanDialogDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this session?'**
  String get spotTrainingPlanDialogDeleteTitle;

  /// No description provided for @spotTrainingPlanDialogDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'You can plan a new session anytime.'**
  String get spotTrainingPlanDialogDeleteBody;

  /// No description provided for @spotTrainingPlanValidationOrder.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time.'**
  String get spotTrainingPlanValidationOrder;

  /// No description provided for @spotTrainingPlanValidationMinDuration.
  ///
  /// In en, this message translates to:
  /// **'Session must be at least 15 minutes.'**
  String get spotTrainingPlanValidationMinDuration;

  /// No description provided for @spotTrainingPlanValidationMaxDuration.
  ///
  /// In en, this message translates to:
  /// **'Session cannot be longer than 12 hours.'**
  String get spotTrainingPlanValidationMaxDuration;

  /// No description provided for @spotTrainingPlanValidationStartTooFar.
  ///
  /// In en, this message translates to:
  /// **'Start time cannot be more than 30 days away.'**
  String get spotTrainingPlanValidationStartTooFar;

  /// No description provided for @spotTrainingPlanValidationEndNotFuture.
  ///
  /// In en, this message translates to:
  /// **'End time must be in the future.'**
  String get spotTrainingPlanValidationEndNotFuture;

  /// No description provided for @spotTrainingPlanValidationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid time range.'**
  String get spotTrainingPlanValidationInvalid;

  /// No description provided for @spotDetailTrainingPlanSaved.
  ///
  /// In en, this message translates to:
  /// **'Planned session saved'**
  String get spotDetailTrainingPlanSaved;

  /// No description provided for @spotDetailTrainingPlanUpdated.
  ///
  /// In en, this message translates to:
  /// **'Planned session updated'**
  String get spotDetailTrainingPlanUpdated;

  /// No description provided for @spotDetailTrainingPlanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save planned session'**
  String get spotDetailTrainingPlanFailed;

  /// No description provided for @spotDetailTrainingPlanRemoved.
  ///
  /// In en, this message translates to:
  /// **'Planned session removed'**
  String get spotDetailTrainingPlanRemoved;

  /// No description provided for @spotDetailTrainingPlanDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove planned session'**
  String get spotDetailTrainingPlanDeleteFailed;

  /// No description provided for @spotTrainingPlanListDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Planned sessions'**
  String get spotTrainingPlanListDialogTitle;

  /// No description provided for @spotTrainingPlanListDialogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People who shared a public session for this spot.'**
  String get spotTrainingPlanListDialogSubtitle;

  /// No description provided for @spotTrainingPlanListDialogClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get spotTrainingPlanListDialogClose;

  /// No description provided for @spotTrainingPlanListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No public sessions yet.'**
  String get spotTrainingPlanListEmpty;

  /// No description provided for @spotTrainingPlanListLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load planned sessions'**
  String get spotTrainingPlanListLoadError;

  /// No description provided for @spotTrainingPlanEditMine.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get spotTrainingPlanEditMine;

  /// No description provided for @spotTrainingPlanJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get spotTrainingPlanJoin;

  /// No description provided for @spotTrainingPlanOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get spotTrainingPlanOnlyYou;

  /// No description provided for @spotTrainingPlanUnnamedPerson.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get spotTrainingPlanUnnamedPerson;

  /// No description provided for @spotTrainingPlanTimeRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String spotTrainingPlanTimeRange(String start, String end);

  /// No description provided for @spotDetailHiddenBanner.
  ///
  /// In en, this message translates to:
  /// **'This spot is hidden from public view. It likely no longer exists or doesn’t meet our policies. It will not appear in search results or on the map.'**
  String get spotDetailHiddenBanner;

  /// No description provided for @spotDetailSourceRemovedBanner.
  ///
  /// In en, this message translates to:
  /// **'This spot is no longer listed in {source}. Details might be outdated, so double-check before visiting.'**
  String spotDetailSourceRemovedBanner(String source);

  /// No description provided for @spotDetailSourceRemovedUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'its original source'**
  String get spotDetailSourceRemovedUnknownSource;

  /// No description provided for @spotDetailSectionFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get spotDetailSectionFeatures;

  /// No description provided for @spotDetailSectionAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get spotDetailSectionAccess;

  /// No description provided for @spotDetailSectionFacilities.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get spotDetailSectionFacilities;

  /// No description provided for @spotDetailJumpflixFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Jumpflix fetch failed: {error}'**
  String spotDetailJumpflixFetchFailed(String error);

  /// No description provided for @spotDetailBrandYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get spotDetailBrandYoutube;

  /// No description provided for @spotDetailBrandJumpflix.
  ///
  /// In en, this message translates to:
  /// **'Jumpflix'**
  String get spotDetailBrandJumpflix;

  /// No description provided for @spotDetailBrandAsSeenIn.
  ///
  /// In en, this message translates to:
  /// **'As seen in'**
  String get spotDetailBrandAsSeenIn;

  /// No description provided for @spotDetailLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get spotDetailLoading;

  /// No description provided for @spotDetailLoadingYourRating.
  ///
  /// In en, this message translates to:
  /// **'Loading your rating...'**
  String get spotDetailLoadingYourRating;

  /// No description provided for @spotDetailRateThisSpot.
  ///
  /// In en, this message translates to:
  /// **'Rate this spot'**
  String get spotDetailRateThisSpot;

  /// No description provided for @spotDetailHeaderNoRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get spotDetailHeaderNoRatingsYet;

  /// No description provided for @spotDetailCouldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your profile.'**
  String get spotDetailCouldNotLoadProfile;

  /// No description provided for @spotDetailRefreshPageToRate.
  ///
  /// In en, this message translates to:
  /// **'Please refresh the page to rate.'**
  String get spotDetailRefreshPageToRate;

  /// No description provided for @spotDetailSignInToRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to rate this spot'**
  String get spotDetailSignInToRateTitle;

  /// No description provided for @spotDetailSignInToRateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to leave a rating.'**
  String get spotDetailSignInToRateSubtitle;

  /// No description provided for @spotDetailSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get spotDetailSignInButton;

  /// No description provided for @spotDetailCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get spotDetailCreateAccountButton;

  /// No description provided for @spotDetailMapSwitchToMap.
  ///
  /// In en, this message translates to:
  /// **'Switch to Map'**
  String get spotDetailMapSwitchToMap;

  /// No description provided for @spotDetailMapSwitchToSatellite.
  ///
  /// In en, this message translates to:
  /// **'Switch to Satellite'**
  String get spotDetailMapSwitchToSatellite;

  /// No description provided for @spotDetailMapLocateOnMap.
  ///
  /// In en, this message translates to:
  /// **'Locate on map'**
  String get spotDetailMapLocateOnMap;

  /// No description provided for @spotDetailDuplicateOf.
  ///
  /// In en, this message translates to:
  /// **'Duplicate of'**
  String get spotDetailDuplicateOf;

  /// No description provided for @spotDetailOriginalSpotFallback.
  ///
  /// In en, this message translates to:
  /// **'Original spot'**
  String get spotDetailOriginalSpotFallback;

  /// No description provided for @spotDetailAlsoBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Also based on'**
  String get spotDetailAlsoBasedOn;

  /// Spot and event forms: accessibility label for a photo thumbnail that opens the photo full screen
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get imageSectionViewPhoto;

  /// No description provided for @spotDetailGalleryPageIndicator.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String spotDetailGalleryPageIndicator(int current, int total);

  /// No description provided for @spotDetailSaveMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save spot'**
  String get spotDetailSaveMenuTooltip;

  /// No description provided for @spotDetailSaveMenuSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to save spots'**
  String get spotDetailSaveMenuSignInTitle;

  /// No description provided for @spotDetailSaveMenuSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Add this spot to Want to visit, Been here, or your own lists. Log in or create a free account to get started.'**
  String get spotDetailSaveMenuSignInBody;

  /// No description provided for @spotDetailSaveMenuLogInOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Log in or create account'**
  String get spotDetailSaveMenuLogInOrCreate;

  /// No description provided for @spotDetailSaveTooltipUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get spotDetailSaveTooltipUpdating;

  /// No description provided for @spotDetailSaveTooltipWantToVisit.
  ///
  /// In en, this message translates to:
  /// **'Saved: Want to visit'**
  String get spotDetailSaveTooltipWantToVisit;

  /// No description provided for @spotDetailSaveTooltipBeenHere.
  ///
  /// In en, this message translates to:
  /// **'Saved: Been here'**
  String get spotDetailSaveTooltipBeenHere;

  /// No description provided for @spotDetailSaveTooltipGeneric.
  ///
  /// In en, this message translates to:
  /// **'Save spot'**
  String get spotDetailSaveTooltipGeneric;

  /// No description provided for @spotDetailRemovedFromWantToVisit.
  ///
  /// In en, this message translates to:
  /// **'Removed from Want to visit'**
  String get spotDetailRemovedFromWantToVisit;

  /// No description provided for @spotDetailFailedToRemove.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove'**
  String get spotDetailFailedToRemove;

  /// No description provided for @spotDetailAddedToWantToVisit.
  ///
  /// In en, this message translates to:
  /// **'Added to Want to visit'**
  String get spotDetailAddedToWantToVisit;

  /// No description provided for @spotDetailFailedToAdd.
  ///
  /// In en, this message translates to:
  /// **'Failed to add'**
  String get spotDetailFailedToAdd;

  /// No description provided for @spotDetailRemovedFromBeenHere.
  ///
  /// In en, this message translates to:
  /// **'Removed from Been here'**
  String get spotDetailRemovedFromBeenHere;

  /// No description provided for @spotDetailAddedToBeenHere.
  ///
  /// In en, this message translates to:
  /// **'Added to Been here'**
  String get spotDetailAddedToBeenHere;

  /// No description provided for @spotDetailWantToVisit.
  ///
  /// In en, this message translates to:
  /// **'Want to visit'**
  String get spotDetailWantToVisit;

  /// No description provided for @spotDetailBeenHere.
  ///
  /// In en, this message translates to:
  /// **'Been here'**
  String get spotDetailBeenHere;

  /// No description provided for @spotDetailViewFullListTooltip.
  ///
  /// In en, this message translates to:
  /// **'View full list'**
  String get spotDetailViewFullListTooltip;

  /// No description provided for @spotDetailAddToCustomList.
  ///
  /// In en, this message translates to:
  /// **'Add to a list'**
  String get spotDetailAddToCustomList;

  /// No description provided for @spotDetailListNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'List name cannot be empty'**
  String get spotDetailListNameEmpty;

  /// No description provided for @spotDetailFailedAddToListGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to add spot to list'**
  String get spotDetailFailedAddToListGeneric;

  /// No description provided for @spotDetailFailedCreateList.
  ///
  /// In en, this message translates to:
  /// **'Failed to create list'**
  String get spotDetailFailedCreateList;

  /// No description provided for @spotDetailFailedAddToSomeLists.
  ///
  /// In en, this message translates to:
  /// **'Failed to add spot to some lists'**
  String get spotDetailFailedAddToSomeLists;

  /// No description provided for @spotDetailAddToListTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}'**
  String spotDetailAddToListTitle(String name);

  /// No description provided for @spotDetailSelectSections.
  ///
  /// In en, this message translates to:
  /// **'Choose a section'**
  String get spotDetailSelectSections;

  /// No description provided for @spotDetailSectionEntryCount.
  ///
  /// In en, this message translates to:
  /// **'Section ({count} spots)'**
  String spotDetailSectionEntryCount(int count);

  /// No description provided for @spotDetailAddToNewSection.
  ///
  /// In en, this message translates to:
  /// **'Add to new section'**
  String get spotDetailAddToNewSection;

  /// No description provided for @spotDetailSectionNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Section name (optional)'**
  String get spotDetailSectionNameOptional;

  /// No description provided for @spotDetailNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get spotDetailNoteOptional;

  /// No description provided for @spotDetailSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get spotDetailSkip;

  /// No description provided for @spotDetailAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get spotDetailAdd;

  /// No description provided for @spotDetailAddToListDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to List'**
  String get spotDetailAddToListDialogTitle;

  /// No description provided for @spotDetailAlreadyInLists.
  ///
  /// In en, this message translates to:
  /// **'Already in these lists:'**
  String get spotDetailAlreadyInLists;

  /// No description provided for @spotDetailNoListsYet.
  ///
  /// In en, this message translates to:
  /// **'You don’t have any lists yet. Create one to get started!'**
  String get spotDetailNoListsYet;

  /// No description provided for @spotDetailSelectListsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose a list'**
  String get spotDetailSelectListsPrompt;

  /// No description provided for @spotDetailCreateNewList.
  ///
  /// In en, this message translates to:
  /// **'Create New List'**
  String get spotDetailCreateNewList;

  /// No description provided for @spotDetailListNameLabel.
  ///
  /// In en, this message translates to:
  /// **'List Name'**
  String get spotDetailListNameLabel;

  /// No description provided for @spotDetailListNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., My Favorite Spots'**
  String get spotDetailListNameHint;

  /// No description provided for @spotDetailListDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get spotDetailListDescriptionLabel;

  /// No description provided for @spotDetailListDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a description for this list'**
  String get spotDetailListDescriptionHint;

  /// No description provided for @spotDetailVisibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get spotDetailVisibilityLabel;

  /// No description provided for @spotDetailCreateAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Create & Add'**
  String get spotDetailCreateAndAdd;

  /// No description provided for @spotDetailReportDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Report duplicate spot'**
  String get spotDetailReportDuplicateTitle;

  /// No description provided for @spotDetailReportDuplicateIntro.
  ///
  /// In en, this message translates to:
  /// **'Please select the spot this is a duplicate of.'**
  String get spotDetailReportDuplicateIntro;

  /// No description provided for @spotDetailEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get spotDetailEmailInvalid;

  /// No description provided for @spotDetailEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please provide an email address.'**
  String get spotDetailEmailRequired;

  /// No description provided for @spotDetailSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get spotDetailSubmitReport;

  /// No description provided for @spotDetailReportThisSpotTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this spot'**
  String get spotDetailReportThisSpotTitle;

  /// No description provided for @spotDetailReportIntro.
  ///
  /// In en, this message translates to:
  /// **'Let us know what is wrong with {name}. Moderators will review your report shortly.'**
  String spotDetailReportIntro(String name);

  /// No description provided for @spotDetailReportWhatWrong.
  ///
  /// In en, this message translates to:
  /// **'What is happening?'**
  String get spotDetailReportWhatWrong;

  /// No description provided for @spotDetailReportCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Select a category'**
  String get spotDetailReportCategoryLabel;

  /// No description provided for @spotDetailReportCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a report category'**
  String get spotDetailReportCategoryHint;

  /// No description provided for @spotDetailReportDescribeIssue.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue'**
  String get spotDetailReportDescribeIssue;

  /// No description provided for @spotDetailReportDescribeIssueHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what does not match reality'**
  String get spotDetailReportDescribeIssueHint;

  /// No description provided for @spotDetailReportAdditionalDetails.
  ///
  /// In en, this message translates to:
  /// **'Additional details'**
  String get spotDetailReportAdditionalDetails;

  /// No description provided for @spotDetailReportAdditionalDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know?'**
  String get spotDetailReportAdditionalDetailsHint;

  /// No description provided for @spotDetailReportEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get spotDetailReportEmailLabel;

  /// No description provided for @spotDetailReportEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'We will contact you only about this report.'**
  String get spotDetailReportEmailHelper;

  /// No description provided for @spotDetailReportReachOutAt.
  ///
  /// In en, this message translates to:
  /// **'We will reach out at {email} if we need more info.'**
  String spotDetailReportReachOutAt(String email);

  /// No description provided for @spotDetailReportReachOutAccount.
  ///
  /// In en, this message translates to:
  /// **'We will reach out using your account email if we need more info.'**
  String get spotDetailReportReachOutAccount;

  /// No description provided for @spotDetailReportCategoryOtherDescribe.
  ///
  /// In en, this message translates to:
  /// **'Please describe the issue when selecting Other.'**
  String get spotDetailReportCategoryOtherDescribe;

  /// No description provided for @spotDetailReportCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a category.'**
  String get spotDetailReportCategoryRequired;

  /// No description provided for @spotDetailReportSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send your report. Please try again.'**
  String get spotDetailReportSendFailed;

  /// No description provided for @spotDetailReportCategoryClosed.
  ///
  /// In en, this message translates to:
  /// **'Spot closed or removed'**
  String get spotDetailReportCategoryClosed;

  /// No description provided for @spotDetailReportCategoryInaccurate.
  ///
  /// In en, this message translates to:
  /// **'Location or details seem wrong'**
  String get spotDetailReportCategoryInaccurate;

  /// No description provided for @spotDetailReportCategoryUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Unsafe conditions'**
  String get spotDetailReportCategoryUnsafe;

  /// No description provided for @spotDetailReportCategoryNotASpot.
  ///
  /// In en, this message translates to:
  /// **'Not a spot'**
  String get spotDetailReportCategoryNotASpot;

  /// No description provided for @spotDetailReportCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get spotDetailReportCategoryOther;

  /// No description provided for @spotDetailReportCategoryClosedDesc.
  ///
  /// In en, this message translates to:
  /// **'The spot has been permanently closed, demolished, or removed and is no longer accessible. Please provide more details below.'**
  String get spotDetailReportCategoryClosedDesc;

  /// No description provided for @spotDetailReportCategoryInaccurateDesc.
  ///
  /// In en, this message translates to:
  /// **'Something about this spot looks wrong: the pin, name, description, or address may be incorrect. Use this when you are not sure what the correct information should be. Describe what seems off below. If you know what to change, use Suggest an edit from the spot menu instead.'**
  String get spotDetailReportCategoryInaccurateDesc;

  /// No description provided for @spotDetailReportCategoryUnsafeDesc.
  ///
  /// In en, this message translates to:
  /// **'The spot has become dangerous due to structural issues, environmental hazards, or other safety concerns. Please provide more details below on what is unsafe.'**
  String get spotDetailReportCategoryUnsafeDesc;

  /// No description provided for @spotDetailReportCategoryNotASpotDesc.
  ///
  /// In en, this message translates to:
  /// **'Only for objective issues like spam, spots in invalid locations (e.g., middle of the sea), private residences, entire cities, or other clearly invalid entries. For subjective opinions about spot quality, please use a rating instead. Please provide more details below on why this is not a spot.'**
  String get spotDetailReportCategoryNotASpotDesc;

  /// No description provided for @spotDetailReportCategoryOtherDesc.
  ///
  /// In en, this message translates to:
  /// **'Any other issue not covered by the categories above. Please describe the issue in the field below.'**
  String get spotDetailReportCategoryOtherDesc;

  /// No description provided for @spotDetailMarkDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as Duplicate'**
  String get spotDetailMarkDuplicateTitle;

  /// No description provided for @spotDetailMarkDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to mark this spot as a duplicate? This action can be reversed later.'**
  String get spotDetailMarkDuplicateBody;

  /// No description provided for @spotDetailMarkDuplicateAddToOriginal.
  ///
  /// In en, this message translates to:
  /// **'Select which items to add to the original spot:'**
  String get spotDetailMarkDuplicateAddToOriginal;

  /// No description provided for @spotDetailMarkDuplicatePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get spotDetailMarkDuplicatePhotos;

  /// No description provided for @spotDetailMarkDuplicateYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube links'**
  String get spotDetailMarkDuplicateYoutube;

  /// No description provided for @spotDetailMarkDuplicateOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Select which items to overwrite in the original spot (if set):'**
  String get spotDetailMarkDuplicateOverwrite;

  /// No description provided for @spotDetailMarkDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get spotDetailMarkDuplicateName;

  /// No description provided for @spotDetailMarkDuplicateDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get spotDetailMarkDuplicateDescription;

  /// No description provided for @spotDetailMarkDuplicateLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get spotDetailMarkDuplicateLocation;

  /// No description provided for @spotDetailMarkDuplicateSpotAttributes.
  ///
  /// In en, this message translates to:
  /// **'Spot attributes'**
  String get spotDetailMarkDuplicateSpotAttributes;

  /// No description provided for @spotDetailConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get spotDetailConfirm;

  /// No description provided for @spotDetailPickImagesFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick images. Please try again.'**
  String get spotDetailPickImagesFailed;

  /// No description provided for @spotDetailSelectAtLeastOnePhoto.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one photo'**
  String get spotDetailSelectAtLeastOnePhoto;

  /// No description provided for @spotDetailSuggestPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest Photos'**
  String get spotDetailSuggestPhotosTitle;

  /// No description provided for @spotDetailSuggestPhotosIntro.
  ///
  /// In en, this message translates to:
  /// **'Submit photos to be added to this spot. Photos will be reviewed by moderators before being added.'**
  String get spotDetailSuggestPhotosIntro;

  /// No description provided for @spotDetailSelectPhotos.
  ///
  /// In en, this message translates to:
  /// **'Select Photos'**
  String get spotDetailSelectPhotos;

  /// No description provided for @spotDetailPickPhotos.
  ///
  /// In en, this message translates to:
  /// **'Pick Photos'**
  String get spotDetailPickPhotos;

  /// No description provided for @spotDetailAdditionalDetailsOptional.
  ///
  /// In en, this message translates to:
  /// **'Additional Details (Optional)'**
  String get spotDetailAdditionalDetailsOptional;

  /// No description provided for @spotDetailAdditionalDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Add any additional information about these photos...'**
  String get spotDetailAdditionalDetailsHint;

  /// No description provided for @spotDetailSuggestPhotosEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'We will contact you only about this suggestion.'**
  String get spotDetailSuggestPhotosEmailHelper;

  /// No description provided for @spotDetailSuggestPhotosSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit photo suggestion. Please try again.'**
  String get spotDetailSuggestPhotosSubmitFailed;

  /// No description provided for @spotDetailSuggestPhotosSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Error submitting photo suggestion: {error}'**
  String spotDetailSuggestPhotosSubmitError(String error);

  /// No description provided for @spotDetailSuggestEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest an Edit'**
  String get spotDetailSuggestEditTitle;

  /// No description provided for @spotDetailSuggestEditIntro.
  ///
  /// In en, this message translates to:
  /// **'Propose changes to this spot. Moderators will review your suggestions.'**
  String get spotDetailSuggestEditIntro;

  /// No description provided for @spotDetailSuggestEditSuggestChange.
  ///
  /// In en, this message translates to:
  /// **'Please suggest at least one change.'**
  String get spotDetailSuggestEditSuggestChange;

  /// No description provided for @spotDetailSuggestEditSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit edit suggestion. Please try again.'**
  String get spotDetailSuggestEditSubmitFailed;

  /// No description provided for @spotDetailSuggestEditSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Error submitting edit suggestion: {error}'**
  String spotDetailSuggestEditSubmitError(String error);

  /// No description provided for @spotDetailGeocoding.
  ///
  /// In en, this message translates to:
  /// **'Geocoding...'**
  String get spotDetailGeocoding;

  /// No description provided for @spotDetailChangeLocationPicked.
  ///
  /// In en, this message translates to:
  /// **'Change location (picked)'**
  String get spotDetailChangeLocationPicked;

  /// No description provided for @spotDetailPickLocationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick different location on map'**
  String get spotDetailPickLocationOnMap;

  /// No description provided for @spotDetailFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get spotDetailFieldTitle;

  /// No description provided for @spotDetailFieldTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Spot title'**
  String get spotDetailFieldTitleHint;

  /// No description provided for @spotDetailFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get spotDetailFieldDescription;

  /// No description provided for @spotDetailFieldDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Spot description'**
  String get spotDetailFieldDescriptionHint;

  /// No description provided for @spotDetailFieldSpotAttributes.
  ///
  /// In en, this message translates to:
  /// **'Spot attributes'**
  String get spotDetailFieldSpotAttributes;

  /// No description provided for @spotDetailSuggestEditEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'We will contact you only about this suggestion.'**
  String get spotDetailSuggestEditEmailHelper;

  /// Hint under YouTube links in Suggest an edit
  ///
  /// In en, this message translates to:
  /// **'Suggest one or more YouTube videos to add to this spot. Enter video IDs or URLs (e.g., dQw4w9WgXcQ or https://www.youtube.com/watch?v=dQw4w9WgXcQ). Drag to reorder.'**
  String get spotDetailSuggestEditYoutubeHint;

  /// No description provided for @spotDetailMustBeLoggedInToRate.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to rate spots'**
  String get spotDetailMustBeLoggedInToRate;

  /// No description provided for @spotDetailRatingSubmitted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Rating 1 star submitted!} other{Rating {count} stars submitted!}}'**
  String spotDetailRatingSubmitted(int count);

  /// No description provided for @spotDetailRatingSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit rating. Please try again.'**
  String get spotDetailRatingSubmitFailed;

  /// No description provided for @spotDetailRatingCleared.
  ///
  /// In en, this message translates to:
  /// **'Rating removed'**
  String get spotDetailRatingCleared;

  /// No description provided for @spotDetailRatingClearFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove rating. Please try again.'**
  String get spotDetailRatingClearFailed;

  /// Rate-this-spot sheet: informs that ratings are public and may appear in Explore activities
  ///
  /// In en, this message translates to:
  /// **'Ratings are public on this spot and may appear in nearby activity.'**
  String get spotDetailRatingPublicDisclosure;

  /// No description provided for @spotDetailClearRating.
  ///
  /// In en, this message translates to:
  /// **'Clear rating'**
  String get spotDetailClearRating;

  /// Rate-this-spot sheet: heading above the list of people who rated
  ///
  /// In en, this message translates to:
  /// **'Who rated'**
  String get spotDetailCurrentRatings;

  /// Rate-this-spot sheet, admins only: tooltip of the button that removes someone's rating
  ///
  /// In en, this message translates to:
  /// **'Remove rating'**
  String get spotDetailRemoveRaterRating;

  /// Admin confirm dialog title: remove someone's rating from the spot
  ///
  /// In en, this message translates to:
  /// **'Remove this rating?'**
  String get spotDetailRemoveRaterRatingTitle;

  /// Admin confirm dialog body: remove someone's rating from the spot
  ///
  /// In en, this message translates to:
  /// **'This removes {name}\'s rating ({score} ★) from this spot and updates its average rating. This can\'t be undone.'**
  String spotDetailRemoveRaterRatingMessage(String name, String score);

  /// No description provided for @spotDetailRemoveRaterRatingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get spotDetailRemoveRaterRatingConfirm;

  /// No description provided for @spotDetailRemoveRaterRatingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get spotDetailRemoveRaterRatingCancel;

  /// Community dialog, admins only: tooltip of the button that removes someone's check-in
  ///
  /// In en, this message translates to:
  /// **'Remove check-in'**
  String get communityAdminRemoveCheckIn;

  /// Admin confirm dialog title: remove someone's check-in from the spot
  ///
  /// In en, this message translates to:
  /// **'Remove this check-in?'**
  String get communityAdminRemoveCheckInTitle;

  /// Admin confirm dialog body: remove someone's check-in from the spot
  ///
  /// In en, this message translates to:
  /// **'This removes {name}\'s check-in from this spot. This can\'t be undone.'**
  String communityAdminRemoveCheckInMessage(String name);

  /// Community dialog, admins only: tooltip of the button that removes someone's planned session
  ///
  /// In en, this message translates to:
  /// **'Remove planned session'**
  String get communityAdminRemoveTrainingPlan;

  /// Admin confirm dialog title: remove someone's planned session from the spot
  ///
  /// In en, this message translates to:
  /// **'Remove this planned session?'**
  String get communityAdminRemoveTrainingPlanTitle;

  /// Admin confirm dialog body: remove someone's planned session from the spot
  ///
  /// In en, this message translates to:
  /// **'This removes {name}\'s planned session from this spot. This can\'t be undone.'**
  String communityAdminRemoveTrainingPlanMessage(String name);

  /// Admin confirm dialog: button that removes a check-in or planned session
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get communityAdminRemoveConfirm;

  /// Admin confirm dialog: cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get communityAdminRemoveCancel;

  /// Community dialog, admins only: tooltip of the button on a 'Recently trained' row that removes that person's recent public check-ins at the spot
  ///
  /// In en, this message translates to:
  /// **'Remove recent check-ins'**
  String get communityAdminRemoveRecentTrainer;

  /// Admin confirm dialog title: remove someone's recent check-ins at the spot
  ///
  /// In en, this message translates to:
  /// **'Remove recent check-ins?'**
  String get communityAdminRemoveRecentTrainerTitle;

  /// Admin confirm dialog body: remove someone's recent public check-ins at the spot
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This removes {name}\'s check-in at this spot from the last {days} days. This can\'t be undone.} other{This removes {name}\'s {count} check-ins at this spot from the last {days} days. This can\'t be undone.}}'**
  String communityAdminRemoveRecentTrainerMessage(
    int count,
    String name,
    int days,
  );

  /// Snackbar after an admin removed someone's recent check-ins
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Check-in removed} other{{count} check-ins removed}}'**
  String communityAdminRemoveRecentTrainerDone(int count);

  /// Snackbar: the person has no public check-ins at this spot left in the window (stats not refreshed yet)
  ///
  /// In en, this message translates to:
  /// **'No public check-ins left to remove'**
  String get communityAdminRemoveRecentTrainerNothing;

  /// Event Going / Interested dialog, admins only: tooltip of the button that removes someone's RSVP
  ///
  /// In en, this message translates to:
  /// **'Remove from the list'**
  String get eventInterestAdminRemove;

  /// Admin confirm dialog title: remove someone's Going / Interested RSVP from an event
  ///
  /// In en, this message translates to:
  /// **'Remove this person?'**
  String get eventInterestAdminRemoveTitle;

  /// Admin confirm dialog body: remove someone's RSVP. status is their RSVP label (Going, Interested or Attended)
  ///
  /// In en, this message translates to:
  /// **'This removes {name} ({status}) from this event\'s list. This can\'t be undone.'**
  String eventInterestAdminRemoveMessage(String name, String status);

  /// Snackbar after an admin removed someone's RSVP
  ///
  /// In en, this message translates to:
  /// **'Removed from the list'**
  String get eventInterestAdminRemoved;

  /// Snackbar when an admin could not remove someone's RSVP
  ///
  /// In en, this message translates to:
  /// **'Could not remove them from the list'**
  String get eventInterestAdminRemoveFailed;

  /// No description provided for @spotDetailRatingSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Error submitting rating: {error}'**
  String spotDetailRatingSubmitError(String error);

  /// No description provided for @spotDetailNotExternalSource.
  ///
  /// In en, this message translates to:
  /// **'This spot is not from an external source.'**
  String get spotDetailNotExternalSource;

  /// No description provided for @spotDetailMustBeLoggedInCreateNative.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to create a native spot.'**
  String get spotDetailMustBeLoggedInCreateNative;

  /// No description provided for @spotDetailCreateNativeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Native Spot'**
  String get spotDetailCreateNativeDialogTitle;

  /// No description provided for @spotDetailCreateNativeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will create a new native spot based on this spot and mark the current spot as a duplicate of it. All spot data (name, description, location, photos, YouTube links, and attributes) will be copied to the new native spot.\n\nNote: Admins can remove spots and duplicate links can be removed if needed.'**
  String get spotDetailCreateNativeDialogBody;

  /// No description provided for @spotDetailCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get spotDetailCreateButton;

  /// No description provided for @spotDetailUnableCreateNativeNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to create native spot right now.'**
  String get spotDetailUnableCreateNativeNow;

  /// No description provided for @spotDetailFailedCreateNativeSpot.
  ///
  /// In en, this message translates to:
  /// **'Failed to create native spot'**
  String get spotDetailFailedCreateNativeSpot;

  /// No description provided for @spotDetailNativeCreatedDuplicateMarked.
  ///
  /// In en, this message translates to:
  /// **'Native spot created and current spot marked as duplicate.'**
  String get spotDetailNativeCreatedDuplicateMarked;

  /// No description provided for @spotDetailFailedMarkDuplicateGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark spot as duplicate'**
  String get spotDetailFailedMarkDuplicateGeneric;

  /// No description provided for @spotDetailErrorCreatingNativeSpot.
  ///
  /// In en, this message translates to:
  /// **'Error creating native spot: {error}'**
  String spotDetailErrorCreatingNativeSpot(String error);

  /// No description provided for @spotDetailUnableMarkDuplicateNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to mark this spot as duplicate right now.'**
  String get spotDetailUnableMarkDuplicateNow;

  /// No description provided for @spotDetailAlreadyMarkedDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This spot is already marked as a duplicate.'**
  String get spotDetailAlreadyMarkedDuplicate;

  /// No description provided for @spotDetailSpotMarkedDuplicateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Spot marked as duplicate.'**
  String get spotDetailSpotMarkedDuplicateSuccess;

  /// No description provided for @spotDetailErrorMarkingDuplicateSpot.
  ///
  /// In en, this message translates to:
  /// **'Error marking spot as duplicate: {error}'**
  String spotDetailErrorMarkingDuplicateSpot(String error);

  /// No description provided for @spotDetailModeratorsOnlyHideUnhide.
  ///
  /// In en, this message translates to:
  /// **'Only moderators can hide/unhide spots.'**
  String get spotDetailModeratorsOnlyHideUnhide;

  /// No description provided for @spotDetailHideSpotTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide Spot'**
  String get spotDetailHideSpotTitle;

  /// No description provided for @spotDetailUnhideSpotTitle.
  ///
  /// In en, this message translates to:
  /// **'Unhide Spot'**
  String get spotDetailUnhideSpotTitle;

  /// No description provided for @spotDetailHideSpotMessage.
  ///
  /// In en, this message translates to:
  /// **'This will hide the spot from public view. Hidden spots will not appear in search results or on the map, but the spot data will be preserved and can be unhidden later.'**
  String get spotDetailHideSpotMessage;

  /// No description provided for @spotDetailUnhideSpotMessage.
  ///
  /// In en, this message translates to:
  /// **'This will restore the spot to public view. The spot will appear in search results and on the map again.'**
  String get spotDetailUnhideSpotMessage;

  /// No description provided for @spotDetailActionHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get spotDetailActionHide;

  /// No description provided for @spotDetailActionUnhide.
  ///
  /// In en, this message translates to:
  /// **'Unhide'**
  String get spotDetailActionUnhide;

  /// No description provided for @spotDetailUnableHideUnhideNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to hide/unhide this spot right now.'**
  String get spotDetailUnableHideUnhideNow;

  /// No description provided for @spotDetailSpotHiddenSuccess.
  ///
  /// In en, this message translates to:
  /// **'Spot hidden successfully.'**
  String get spotDetailSpotHiddenSuccess;

  /// No description provided for @spotDetailSpotUnhiddenSuccess.
  ///
  /// In en, this message translates to:
  /// **'Spot unhidden successfully.'**
  String get spotDetailSpotUnhiddenSuccess;

  /// No description provided for @spotDetailFailedHideSpot.
  ///
  /// In en, this message translates to:
  /// **'Failed to hide spot'**
  String get spotDetailFailedHideSpot;

  /// No description provided for @spotDetailFailedUnhideSpot.
  ///
  /// In en, this message translates to:
  /// **'Failed to unhide spot'**
  String get spotDetailFailedUnhideSpot;

  /// No description provided for @spotDetailErrorHidingSpot.
  ///
  /// In en, this message translates to:
  /// **'Error hiding spot: {error}'**
  String spotDetailErrorHidingSpot(String error);

  /// No description provided for @spotDetailErrorUnhidingSpot.
  ///
  /// In en, this message translates to:
  /// **'Error unhiding spot: {error}'**
  String spotDetailErrorUnhidingSpot(String error);

  /// No description provided for @spotDetailNotMarkedAsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This spot is not marked as a duplicate.'**
  String get spotDetailNotMarkedAsDuplicate;

  /// No description provided for @spotDetailModeratorsOnlyRemoveDuplicateStatus.
  ///
  /// In en, this message translates to:
  /// **'Only moderators can remove duplicate status.'**
  String get spotDetailModeratorsOnlyRemoveDuplicateStatus;

  /// No description provided for @spotDetailRemoveDuplicateDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove the duplicate status from this spot. The spot will no longer be marked as a duplicate.\n\nDo you want to continue?'**
  String get spotDetailRemoveDuplicateDialogBody;

  /// No description provided for @spotDetailRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get spotDetailRemoveButton;

  /// No description provided for @spotDetailUnableRemoveDuplicateStatusNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to remove duplicate status right now.'**
  String get spotDetailUnableRemoveDuplicateStatusNow;

  /// No description provided for @spotDetailDuplicateStatusRemovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Duplicate status removed successfully.'**
  String get spotDetailDuplicateStatusRemovedSuccess;

  /// No description provided for @spotDetailFailedRemoveDuplicateStatusGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove duplicate status'**
  String get spotDetailFailedRemoveDuplicateStatusGeneric;

  /// No description provided for @spotDetailErrorRemovingDuplicateStatus.
  ///
  /// In en, this message translates to:
  /// **'Error removing duplicate status: {error}'**
  String spotDetailErrorRemovingDuplicateStatus(String error);

  /// No description provided for @spotDetailCheckingLinkedData.
  ///
  /// In en, this message translates to:
  /// **'Checking linked data...'**
  String get spotDetailCheckingLinkedData;

  /// No description provided for @spotDetailDeleteSpotDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Spot'**
  String get spotDetailDeleteSpotDialogTitle;

  /// No description provided for @spotDetailDeleteSpotConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this spot? This action cannot be undone.'**
  String get spotDetailDeleteSpotConfirmMessage;

  /// No description provided for @spotDetailLinkedDataHeading.
  ///
  /// In en, this message translates to:
  /// **'This spot has linked data:'**
  String get spotDetailLinkedDataHeading;

  /// No description provided for @spotDetailLinkedRatingsLine.
  ///
  /// In en, this message translates to:
  /// **'• Ratings: {count}'**
  String spotDetailLinkedRatingsLine(int count);

  /// No description provided for @spotDetailLinkedReportsLine.
  ///
  /// In en, this message translates to:
  /// **'• Open spot reports: {count}'**
  String spotDetailLinkedReportsLine(int count);

  /// No description provided for @spotDetailLinkedDuplicatesLine.
  ///
  /// In en, this message translates to:
  /// **'• Duplicate spots: {count}'**
  String spotDetailLinkedDuplicatesLine(int count);

  /// No description provided for @spotDetailLinkedCheckInsLine.
  ///
  /// In en, this message translates to:
  /// **'• Check-ins: {count}'**
  String spotDetailLinkedCheckInsLine(int count);

  /// No description provided for @spotDetailLinkedTrainingPlansLine.
  ///
  /// In en, this message translates to:
  /// **'• Planned sessions: {count}'**
  String spotDetailLinkedTrainingPlansLine(int count);

  /// No description provided for @spotDetailLinkedSpotListsLine.
  ///
  /// In en, this message translates to:
  /// **'• Spot lists: {count}'**
  String spotDetailLinkedSpotListsLine(int count);

  /// No description provided for @spotDetailLinkedEventsLine.
  ///
  /// In en, this message translates to:
  /// **'• Events: {count}'**
  String spotDetailLinkedEventsLine(int count);

  /// Delete spot dialog: number of people who marked the spot Been here
  ///
  /// In en, this message translates to:
  /// **'• Marked “Been here”: {count}'**
  String spotDetailLinkedVisitedLine(int count);

  /// Delete spot dialog: number of people who marked the spot Want to visit
  ///
  /// In en, this message translates to:
  /// **'• Marked “Want to visit”: {count}'**
  String spotDetailLinkedWantToVisitLine(int count);

  /// No description provided for @spotDetailResolveLinksBeforeDelete.
  ///
  /// In en, this message translates to:
  /// **'Please resolve these links before deleting the spot.'**
  String get spotDetailResolveLinksBeforeDelete;

  /// No description provided for @spotDetailDeleteCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check what\'s linked to this spot, so it can\'t be deleted right now. Close this and try again.'**
  String get spotDetailDeleteCheckFailed;

  /// Delete spot dialog: heading above the list of reports linked to the spot
  ///
  /// In en, this message translates to:
  /// **'Reports about this spot'**
  String get spotDetailDeleteReportsHeading;

  /// No description provided for @spotDetailDeleteDoneReportsDontBlock.
  ///
  /// In en, this message translates to:
  /// **'Reports marked Done don\'t block deleting.'**
  String get spotDetailDeleteDoneReportsDontBlock;

  /// No description provided for @spotDetailDeleteReportStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get spotDetailDeleteReportStatusNew;

  /// No description provided for @spotDetailDeleteReportStatusReviewing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get spotDetailDeleteReportStatusReviewing;

  /// No description provided for @spotDetailDeleteReportStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get spotDetailDeleteReportStatusDone;

  /// No description provided for @spotDetailDeleteReportCategoryDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate spot'**
  String get spotDetailDeleteReportCategoryDuplicate;

  /// No description provided for @spotDetailDeleteReportCategoryPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photo suggestion'**
  String get spotDetailDeleteReportCategoryPhotos;

  /// No description provided for @spotDetailDeleteReportCategoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit suggestion'**
  String get spotDetailDeleteReportCategoryEdit;

  /// Delete spot dialog: a duplicate report that names the spot being deleted as the original
  ///
  /// In en, this message translates to:
  /// **'Reports {spotName} as a duplicate of this spot'**
  String spotDetailDeleteReportNamesThisOriginal(String spotName);

  /// No description provided for @spotDetailDeleteOpenReportQueue.
  ///
  /// In en, this message translates to:
  /// **'Open the report queue'**
  String get spotDetailDeleteOpenReportQueue;

  /// No description provided for @spotDetailSpotDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Spot deleted successfully'**
  String get spotDetailSpotDeletedSuccess;

  /// No description provided for @spotDetailFailedDeleteSpot.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete spot'**
  String get spotDetailFailedDeleteSpot;

  /// No description provided for @spotDetailErrorDeletingSpot.
  ///
  /// In en, this message translates to:
  /// **'Error deleting spot: {error}'**
  String spotDetailErrorDeletingSpot(String error);

  /// No description provided for @spotDetailFlagDuplicateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Flag as duplicate'**
  String get spotDetailFlagDuplicateDialogTitle;

  /// No description provided for @spotDetailFlagDuplicateIntro.
  ///
  /// In en, this message translates to:
  /// **'This spot appears to be a duplicate of another spot. Please select the original spot below.'**
  String get spotDetailFlagDuplicateIntro;

  /// No description provided for @spotDetailFlagDuplicateWhichQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which spot is this a duplicate of?'**
  String get spotDetailFlagDuplicateWhichQuestion;

  /// No description provided for @spotDetailDuplicateSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Paste spot URL or enter spot ID'**
  String get spotDetailDuplicateSearchHint;

  /// No description provided for @spotDetailSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get spotDetailSearch;

  /// No description provided for @spotDetailNearbySpotsWithin50m.
  ///
  /// In en, this message translates to:
  /// **'Nearby spots (within ~50m)'**
  String get spotDetailNearbySpotsWithin50m;

  /// No description provided for @spotDetailFoundSpot.
  ///
  /// In en, this message translates to:
  /// **'Found Spot'**
  String get spotDetailFoundSpot;

  /// No description provided for @spotDetailSpotIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Spot ID: {id}'**
  String spotDetailSpotIdLabel(String id);

  /// No description provided for @spotDetailRemoveSelectionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove selection'**
  String get spotDetailRemoveSelectionTooltip;

  /// No description provided for @spotDetailImageFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Image failed to load'**
  String get spotDetailImageFailedToLoad;

  /// No description provided for @spotDetailClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get spotDetailClose;

  /// No description provided for @spotDetailExpandMoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String spotDetailExpandMoreCount(int count);

  /// No description provided for @spotDetailSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get spotDetailSubmit;

  /// No description provided for @spotDetailDuplicateReportSelectRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select the spot this is a duplicate of.'**
  String get spotDetailDuplicateReportSelectRequired;

  /// No description provided for @spotDetailDuplicateSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter a spot ID or URL'**
  String get spotDetailDuplicateSearchEmpty;

  /// No description provided for @spotDetailDuplicateInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid spot ID or URL format'**
  String get spotDetailDuplicateInvalidUrl;

  /// No description provided for @spotDetailDuplicateCannotSelectSelf.
  ///
  /// In en, this message translates to:
  /// **'Cannot mark a spot as duplicate of itself'**
  String get spotDetailDuplicateCannotSelectSelf;

  /// No description provided for @spotDetailDuplicateSpotNotFound.
  ///
  /// In en, this message translates to:
  /// **'Spot not found'**
  String get spotDetailDuplicateSpotNotFound;

  /// No description provided for @spotDetailDuplicateFailedLoadSpot.
  ///
  /// In en, this message translates to:
  /// **'Failed to load spot: {error}'**
  String spotDetailDuplicateFailedLoadSpot(String error);

  /// Source details dialog loading state
  ///
  /// In en, this message translates to:
  /// **'Loading source...'**
  String get sourceDetailsLoadingSource;

  /// Source details dialog generic error title
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get sourceDetailsErrorTitle;

  /// Source details dialog missing source fallback
  ///
  /// In en, this message translates to:
  /// **'Source not found'**
  String get sourceDetailsNotFound;

  /// Source details: total number of imported spots label
  ///
  /// In en, this message translates to:
  /// **'Total Spots'**
  String get sourceDetailsTotalSpots;

  /// Source details: folders section label
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get sourceDetailsFolders;

  /// Source details: external source link button
  ///
  /// In en, this message translates to:
  /// **'Go to Source'**
  String get sourceDetailsGoToSource;

  /// Source details: created date label
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get sourceDetailsAdded;

  /// Source details: last import date label
  ///
  /// In en, this message translates to:
  /// **'Last Imported'**
  String get sourceDetailsLastImported;

  /// Relative time in days for source details
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day ago} other{{count} days ago}}'**
  String sourceDetailsRelativeDaysAgo(int count);

  /// Relative time in hours for source details
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 hour ago} other{{count} hours ago}}'**
  String sourceDetailsRelativeHoursAgo(int count);

  /// Relative time in minutes for source details
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 minute ago} other{{count} minutes ago}}'**
  String sourceDetailsRelativeMinutesAgo(int count);

  /// Relative time for very recent source updates
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get sourceDetailsRelativeJustNow;

  /// Event source details dialog loading state
  ///
  /// In en, this message translates to:
  /// **'Loading event source...'**
  String get eventSourceDetailsLoadingSource;

  /// Event source details: total number of imported events label
  ///
  /// In en, this message translates to:
  /// **'Total Events'**
  String get eventSourceDetailsTotalEvents;

  /// Short event count label for event source details
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 event} other{{count} events}}'**
  String exploreEventCountShort(int count);

  /// Prompt on spot tracking list pages when user is signed out
  ///
  /// In en, this message translates to:
  /// **'Log in to view your {listName} list'**
  String spotTrackingSignInToViewList(String listName);

  /// Empty state title for spot tracking list pages
  ///
  /// In en, this message translates to:
  /// **'No spots in {listName}'**
  String spotTrackingNoSpotsInList(String listName);

  /// Empty state hint for the private added-by-you spot list
  ///
  /// In en, this message translates to:
  /// **'Spots you add to the map show up here'**
  String get spotTrackingAddedEmptyHint;

  /// Error when toggling added-by-you list public/private
  ///
  /// In en, this message translates to:
  /// **'Could not update list visibility'**
  String get spotTrackingAddedVisibilityUpdateFailed;

  /// Error when toggling added-by-you or rated-by-you list public/private
  ///
  /// In en, this message translates to:
  /// **'Could not update list visibility'**
  String get spotTrackingBuiltInListVisibilityUpdateFailed;

  /// Empty state hint for the private rated-by-you spot list
  ///
  /// In en, this message translates to:
  /// **'Spots you rate show up here'**
  String get spotTrackingRatedEmptyHint;

  /// Added-by-you list: public toggle help when the list is public
  ///
  /// In en, this message translates to:
  /// **'Shown on your profile. You’re also named as creator on each spot.'**
  String get spotTrackingAddedListPublicVisibilityHelp;

  /// Added-by-you list: public toggle help when the list is private
  ///
  /// In en, this message translates to:
  /// **'Only you see this list. You’re still named as creator on each spot.'**
  String get spotTrackingAddedListPrivateVisibilityHelp;

  /// Rated-by-you list: public toggle help when the list is public
  ///
  /// In en, this message translates to:
  /// **'Shown on your profile. Your ratings also appear on each spot.'**
  String get spotTrackingRatedListPublicVisibilityHelp;

  /// Rated-by-you list: public toggle help when the list is private
  ///
  /// In en, this message translates to:
  /// **'Only you see this list. Your ratings still appear on each spot.'**
  String get spotTrackingRatedListPrivateVisibilityHelp;

  /// Tooltip on list save button when list is not saved
  ///
  /// In en, this message translates to:
  /// **'Save list'**
  String get spotListSaveTooltipSaveList;

  /// Tooltip on list save button when list is already saved
  ///
  /// In en, this message translates to:
  /// **'Saved list'**
  String get spotListSaveTooltipSavedList;

  /// Title in save-list popup shown to signed-out users
  ///
  /// In en, this message translates to:
  /// **'Log in to save lists'**
  String get spotListSaveSignInTitle;

  /// Description in save-list popup shown to signed-out users
  ///
  /// In en, this message translates to:
  /// **'Save someone else’s spot list to your lists so you can open it again later.'**
  String get spotListSaveSignInBody;

  /// Snackbar when a list is saved
  ///
  /// In en, this message translates to:
  /// **'List saved to your lists'**
  String get spotListSaveSavedToProfile;

  /// Snackbar when saving a list fails
  ///
  /// In en, this message translates to:
  /// **'Could not save list'**
  String get spotListSaveCouldNotSaveList;

  /// Snackbar when a list is removed from saved
  ///
  /// In en, this message translates to:
  /// **'Removed from saved lists'**
  String get spotListSaveRemovedFromSavedLists;

  /// Snackbar when unsaving a list fails
  ///
  /// In en, this message translates to:
  /// **'Could not remove list'**
  String get spotListSaveCouldNotRemoveList;

  /// Popup action to save list
  ///
  /// In en, this message translates to:
  /// **'Save list'**
  String get spotListSaveActionSaveList;

  /// Popup action to remove list from saved
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get spotListSaveActionRemoveFromSaved;

  /// Popup action to navigate to saved lists section
  ///
  /// In en, this message translates to:
  /// **'View saved lists'**
  String get spotListSaveActionViewSavedLists;

  /// Error message when list detail cannot load requested list
  ///
  /// In en, this message translates to:
  /// **'List not found or not accessible'**
  String get spotListDetailListNotFoundOrNotAccessible;

  /// Delete list confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete List'**
  String get spotListDetailDeleteListTitle;

  /// Delete list confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This action cannot be undone.'**
  String spotListDetailDeleteListConfirmation(String name);

  /// Delete action label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get spotListDetailDeleteAction;

  /// Snackbar after deleting a list
  ///
  /// In en, this message translates to:
  /// **'List deleted'**
  String get spotListDetailListDeleted;

  /// Snackbar when deleting list fails
  ///
  /// In en, this message translates to:
  /// **'Failed to delete list'**
  String get spotListDetailFailedToDeleteList;

  /// Empty state title for list detail page
  ///
  /// In en, this message translates to:
  /// **'No spots in this list'**
  String get spotListDetailNoSpotsInThisList;

  /// Edit list dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit List'**
  String get spotListDetailEditListTitle;

  /// Edit list page label for required list name
  ///
  /// In en, this message translates to:
  /// **'List Name *'**
  String get spotListEditNameLabel;

  /// Edit list dialog label for optional external info URL
  ///
  /// In en, this message translates to:
  /// **'More info link'**
  String get spotListDetailMoreInfoLinkLabel;

  /// Edit list dialog hint for optional external info URL
  ///
  /// In en, this message translates to:
  /// **'https://…'**
  String get spotListDetailMoreInfoLinkHint;

  /// Edit list dialog helper text for optional external info URL
  ///
  /// In en, this message translates to:
  /// **'A page elsewhere on the web with more about this list'**
  String get spotListDetailMoreInfoLinkHelper;

  /// Validation error for list more-info URL field
  ///
  /// In en, this message translates to:
  /// **'More info link must be a valid URL (http or https), e.g. example.com or https://example.com/page'**
  String get spotListDetailMoreInfoLinkValidationError;

  /// Save action label in list edit flows
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get spotListDetailSave;

  /// Snackbar when list update succeeds
  ///
  /// In en, this message translates to:
  /// **'List updated'**
  String get spotListDetailListUpdated;

  /// Snackbar when list update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update list'**
  String get spotListDetailFailedToUpdateList;

  /// List provenance visibility prefix
  ///
  /// In en, this message translates to:
  /// **'Public list'**
  String get spotListDetailVisibilityPublicList;

  /// List provenance visibility prefix
  ///
  /// In en, this message translates to:
  /// **'Unlisted list'**
  String get spotListDetailVisibilityUnlistedList;

  /// List provenance visibility prefix
  ///
  /// In en, this message translates to:
  /// **'Private list'**
  String get spotListDetailVisibilityPrivateList;

  /// Snackbar when creator profile navigation fails
  ///
  /// In en, this message translates to:
  /// **'Could not open profile'**
  String get spotListDetailCouldNotOpenProfile;

  /// First phrase in list provenance sentence (comma before created so the date attaches to the list, not the spots)
  ///
  /// In en, this message translates to:
  /// **'{visibility} with {count, plural, one{{count} spot} other{{count} spots}}, created {date}'**
  String spotListDetailCreatedPart(String visibility, int count, String date);

  /// Suffix before creator name in list provenance sentence (keep spaces)
  ///
  /// In en, this message translates to:
  /// **' by '**
  String get spotListDetailCreatedBySuffix;

  /// Suffix after creator in list provenance sentence
  ///
  /// In en, this message translates to:
  /// **', and last updated {date}.'**
  String spotListDetailLastUpdatedPart(String date);

  /// Legacy prefix for inline more-info links (prefer detailExternalLinkCaption)
  ///
  /// In en, this message translates to:
  /// **'More information on '**
  String get spotListDetailMoreInformationOn;

  /// Caption on external link tile on event and list detail pages
  ///
  /// In en, this message translates to:
  /// **'More information'**
  String get detailExternalLinkCaption;

  /// Accessibility label for external link tile
  ///
  /// In en, this message translates to:
  /// **'Open {host}'**
  String detailExternalLinkOpenSemantics(String host);

  /// Snackbar after copying list share text
  ///
  /// In en, this message translates to:
  /// **'List copied to clipboard!'**
  String get spotListDetailCopiedToClipboard;

  /// Snackbar when list copy fails
  ///
  /// In en, this message translates to:
  /// **'Failed to copy list: {error}'**
  String spotListDetailCopyFailed(String error);

  /// Hint badge shown on list mini-map
  ///
  /// In en, this message translates to:
  /// **'Highlight list on map'**
  String get spotListDetailHighlightListOnMap;

  /// Tooltip for list management menu button
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get spotListDetailEditListTooltip;

  /// List management menu item that enters inline list edit mode
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get spotListDetailMenuEditList;

  /// List management menu item that opens collaborator access sheet
  ///
  /// In en, this message translates to:
  /// **'Manage access'**
  String get spotListDetailMenuManageAccess;

  /// Hub section title for lists shared with the current user
  ///
  /// In en, this message translates to:
  /// **'Shared with me'**
  String get spotListsHubSharedWithMe;

  /// Subtitle for a pending shared list invite
  ///
  /// In en, this message translates to:
  /// **'Invite pending · {role}'**
  String spotListsHubSharedPending(String role);

  /// Subtitle for an accepted shared list
  ///
  /// In en, this message translates to:
  /// **'Shared · {role}'**
  String spotListsHubSharedAccepted(String role);

  /// Title for spot list access management sheet
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get spotListAccessTitle;

  /// Subtitle explaining how to invite collaborators
  ///
  /// In en, this message translates to:
  /// **'Invite people by username, user id, or profile URL.'**
  String get spotListAccessSubtitle;

  /// Label for invitee input field
  ///
  /// In en, this message translates to:
  /// **'Username, user id, or profile URL'**
  String get spotListAccessInviteeLabel;

  /// Hint for invitee input field
  ///
  /// In en, this message translates to:
  /// **'trainer or https://parkour.spot/user/…'**
  String get spotListAccessInviteeHint;

  /// Validation when invitee field is empty
  ///
  /// In en, this message translates to:
  /// **'Enter a username, user id, or profile URL'**
  String get spotListAccessInviteeRequired;

  /// Edit role label for spot list sharing
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get spotListAccessRoleEdit;

  /// View-only role label for spot list sharing
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get spotListAccessRoleView;

  /// Button to send a spot list invite
  ///
  /// In en, this message translates to:
  /// **'Send invite'**
  String get spotListAccessSendInvite;

  /// Section heading for current members and pending invites
  ///
  /// In en, this message translates to:
  /// **'People with access'**
  String get spotListAccessPeopleTitle;

  /// Empty state when a list has no collaborators
  ///
  /// In en, this message translates to:
  /// **'Nobody else has access yet'**
  String get spotListAccessNobodyYet;

  /// Status chip for a pending invite
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get spotListAccessStatusPending;

  /// Status chip for an accepted invite
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get spotListAccessStatusAccepted;

  /// Action to cancel a pending invite
  ///
  /// In en, this message translates to:
  /// **'Cancel invite'**
  String get spotListAccessCancelInvite;

  /// Action for owner to revoke accepted access
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get spotListAccessRemoveAccess;

  /// Snackbar after successfully sending an invite
  ///
  /// In en, this message translates to:
  /// **'Invite sent'**
  String get spotListAccessInviteSent;

  /// Snackbar when invite fails
  ///
  /// In en, this message translates to:
  /// **'Could not send invite'**
  String get spotListAccessInviteFailed;

  /// Snackbar when access update fails
  ///
  /// In en, this message translates to:
  /// **'Could not update access'**
  String get spotListAccessUpdateFailed;

  /// Snackbar after owner removes a member
  ///
  /// In en, this message translates to:
  /// **'Access removed'**
  String get spotListAccessRemovedMember;

  /// Snackbar after leaving a shared list
  ///
  /// In en, this message translates to:
  /// **'You left this list'**
  String get spotListAccessLeftList;

  /// Accept a spot list invite
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get spotListAccessAccept;

  /// Decline a spot list invite
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get spotListAccessDecline;

  /// Leave a shared list after accepting
  ///
  /// In en, this message translates to:
  /// **'Leave list'**
  String get spotListAccessLeave;

  /// Snackbar after accepting an invite
  ///
  /// In en, this message translates to:
  /// **'Invite accepted'**
  String get spotListAccessAccepted;

  /// Snackbar after declining an invite
  ///
  /// In en, this message translates to:
  /// **'Invite declined'**
  String get spotListAccessDeclined;

  /// Shown when opening access sheet without membership
  ///
  /// In en, this message translates to:
  /// **'You do not have shared access to this list'**
  String get spotListAccessNoAccess;

  /// Invitee access sheet pending state
  ///
  /// In en, this message translates to:
  /// **'You have a pending invite to this list'**
  String get spotListAccessYourPendingInvite;

  /// Invitee access sheet accepted state
  ///
  /// In en, this message translates to:
  /// **'Your access: {role}'**
  String spotListAccessYourAccess(String role);

  /// Section title for staff-featured lists on the lists hub
  ///
  /// In en, this message translates to:
  /// **'Featured spot lists'**
  String get featuredSpotListsSectionTitle;

  /// Status chip on a list detail page when the list is staff-featured
  ///
  /// In en, this message translates to:
  /// **'Featured spot list'**
  String get spotListFeaturedBadge;

  /// Compact featured label in list hub rows
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get spotListFeaturedBadgeShort;

  /// Hub/profile list row meta without creator
  ///
  /// In en, this message translates to:
  /// **'{visibility} with {count, plural, one{{count} spot} other{{count} spots}}'**
  String spotListSummaryMeta(String visibility, int count);

  /// Hub Saved/Featured list row meta with creator
  ///
  /// In en, this message translates to:
  /// **'{visibility} with {count, plural, one{{count} spot} other{{count} spots}} by {name}'**
  String spotListSummaryMetaWithCreator(
    String visibility,
    int count,
    String name,
  );

  /// Mouse-over / long-press explanation of the featured spot list badge
  ///
  /// In en, this message translates to:
  /// **'Highlighted by the Parkour·Spot team for the community to discover.'**
  String get spotListFeaturedTooltip;

  /// Admin quick action to promote a public list to featured
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get spotListFeatureThisList;

  /// Admin quick action to remove a list from featured
  ///
  /// In en, this message translates to:
  /// **'Unfeature'**
  String get spotListRemoveFromFeatured;

  /// Snackbar after admin successfully toggles featured
  ///
  /// In en, this message translates to:
  /// **'Featured status updated'**
  String get spotListFeaturedUpdated;

  /// Snackbar when featuring a list fails
  ///
  /// In en, this message translates to:
  /// **'Could not update featured status'**
  String get spotListFeaturedUpdateFailed;

  /// Hint when admin tries to feature a non-public list
  ///
  /// In en, this message translates to:
  /// **'Only public lists can be featured'**
  String get spotListFeaturePublicOnlyHint;

  /// Section title on spot detail listing featured lists that include this spot
  ///
  /// In en, this message translates to:
  /// **'On featured lists'**
  String get spotOnFeaturedListsTitle;

  /// Title of unsaved list edits discard dialog
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get spotListEditDiscardTitle;

  /// Body of unsaved list edits discard dialog
  ///
  /// In en, this message translates to:
  /// **'Your edits to this list will be lost.'**
  String get spotListEditDiscardMessage;

  /// Confirm discarding unsaved list edits
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get spotListEditDiscardAction;

  /// Button to add a section while editing a list
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get spotListEditAddSection;

  /// Spot list edit: add spots to the current section
  ///
  /// In en, this message translates to:
  /// **'Add spots'**
  String get spotListEditAddSpots;

  /// Spot list edit: tooltip for adding spots to a section
  ///
  /// In en, this message translates to:
  /// **'Add spots to this section'**
  String get spotListEditAddSpotsTooltip;

  /// Spot list edit: tooltip for adding spots to a list without sections
  ///
  /// In en, this message translates to:
  /// **'Add spots'**
  String get spotListEditAddSpotsToListTooltip;

  /// Empty state when a simple list has no spots
  ///
  /// In en, this message translates to:
  /// **'No spots in this list yet'**
  String get spotListEditNoSpotsInList;

  /// Hint for section title in list edit mode
  ///
  /// In en, this message translates to:
  /// **'Section title'**
  String get spotListEditSectionTitleLabel;

  /// Hint for section body in list edit mode
  ///
  /// In en, this message translates to:
  /// **'Section text'**
  String get spotListEditSectionTextLabel;

  /// Empty-state action to add a section title while editing a list
  ///
  /// In en, this message translates to:
  /// **'Add title'**
  String get spotListEditAddSectionTitle;

  /// Tooltip to edit a section title and text
  ///
  /// In en, this message translates to:
  /// **'Edit section'**
  String get spotListEditEditSectionTooltip;

  /// Tooltip to finish editing a section title and text
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get spotListEditDoneSectionTooltip;

  /// Empty state inside a list section while editing
  ///
  /// In en, this message translates to:
  /// **'No spots in this section'**
  String get spotListEditNoSpotsInSection;

  /// Hint that empty sections are dropped on save
  ///
  /// In en, this message translates to:
  /// **'Empty sections will be removed when you save'**
  String get spotListEditEmptySectionsRemovedOnSave;

  /// Title of remove-spot confirmation
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get spotListEditRemoveSpotTitle;

  /// Body of remove-spot confirmation
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from this list?'**
  String spotListEditRemoveSpotMessage(String name);

  /// Confirm removing a spot from the list
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get spotListEditRemoveSpotAction;

  /// Tooltip for removing a spot while editing a list
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get spotListEditRemoveSpotTooltip;

  /// Tooltip to add a per-spot note
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get spotListEditAddNoteTooltip;

  /// Tooltip to edit a per-spot note
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get spotListEditEditNoteTooltip;

  /// Label for inline per-spot note field
  ///
  /// In en, this message translates to:
  /// **'Note for this spot'**
  String get spotListEditNoteLabel;

  /// Tooltip to clear a per-spot note while editing a list
  ///
  /// In en, this message translates to:
  /// **'Remove note'**
  String get spotListEditRemoveNoteTooltip;

  /// Tooltip to finish editing a per-spot note
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get spotListEditDoneNoteTooltip;

  /// Tooltip to delete a list section
  ///
  /// In en, this message translates to:
  /// **'Delete section'**
  String get spotListEditDeleteSectionTooltip;

  /// Title of delete-section confirmation
  ///
  /// In en, this message translates to:
  /// **'Delete section?'**
  String get spotListEditDeleteSectionTitle;

  /// Body of delete-section confirmation
  ///
  /// In en, this message translates to:
  /// **'Spots in this section will be removed from the list.'**
  String get spotListEditDeleteSectionMessage;

  /// Semantics label for reorder drag handle
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get spotListEditDragHandleTooltip;

  /// Segmented control label for public list visibility
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get spotListEditVisibilityPublic;

  /// Segmented control label for unlisted list visibility
  ///
  /// In en, this message translates to:
  /// **'Unlisted'**
  String get spotListEditVisibilityUnlisted;

  /// Segmented control label for private list visibility
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get spotListEditVisibilityPrivate;

  /// Helper text for public list visibility
  ///
  /// In en, this message translates to:
  /// **'Listed on your profile and visible to everyone'**
  String get spotListEditVisibilityPublicHelp;

  /// Helper text for unlisted list visibility
  ///
  /// In en, this message translates to:
  /// **'Visible with a direct link, but hidden from your profile'**
  String get spotListEditVisibilityUnlistedHelp;

  /// Helper text for private list visibility
  ///
  /// In en, this message translates to:
  /// **'Only visible to you and people you invite'**
  String get spotListEditVisibilityPrivateHelp;

  /// List management menu item
  ///
  /// In en, this message translates to:
  /// **'Delete List'**
  String get spotListDetailMenuDeleteList;

  /// Fallback page title for list detail
  ///
  /// In en, this message translates to:
  /// **'Spot List'**
  String get spotListDetailPageTitle;

  /// List detail not-found body text
  ///
  /// In en, this message translates to:
  /// **'List not found'**
  String get spotListDetailListNotFound;

  /// Fallback SEO description for list detail pages
  ///
  /// In en, this message translates to:
  /// **'A curated list of {count, plural, one{1 parkour spot} other{{count} parkour spots}} on Parkour·Spot'**
  String spotListDetailMetaDescriptionFallback(int count);

  /// Heading for linked upcoming event callout on spot or list detail
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Upcoming event} other{Upcoming events}}'**
  String detailUpcomingEventLabel(int count);

  /// Secondary action under the linked-event callout when more events remain (upcoming and/or past)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 more} other{{count} more}}'**
  String detailUpcomingEventsAndMore(int count);

  /// Title for bottom sheet listing all linked events at a spot or list
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get detailUpcomingEventsSheetTitle;

  /// Heading for linked past event callout on spot or list detail
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Past event} other{Past events}}'**
  String detailPastEventLabel(int count);

  /// Secondary action under an upcoming callout when the only remaining linked events are in the past
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 past event} other{{count} past events}}'**
  String detailPastEventsAndMore(int count);

  /// Label for an in-progress event on the spot callout and events sheet
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get detailLinkedEventHappeningLabel;

  /// Short status label for a past event in the linked-events sheet
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get detailLinkedEventPastLabel;

  /// Page title for public profile screen
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get publicProfilePageTitle;

  /// Tooltip for profile share action
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get publicProfileShareProfileTooltip;

  /// Error heading on public profile screen
  ///
  /// In en, this message translates to:
  /// **'Error loading profile'**
  String get publicProfileErrorLoadingProfile;

  /// Error hint on public profile screen
  ///
  /// In en, this message translates to:
  /// **'Please try again later'**
  String get publicProfilePleaseTryAgainLater;

  /// SEO description for a user profile page
  ///
  /// In en, this message translates to:
  /// **'View {name}\'s parkour spots and lists on Parkour·Spot — {defaultDescription}'**
  String publicProfileMetaDescription(String name, String defaultDescription);

  /// Heading when profile is missing or inaccessible
  ///
  /// In en, this message translates to:
  /// **'Profile not found'**
  String get publicProfileProfileNotFound;

  /// Body text when profile is missing or inaccessible
  ///
  /// In en, this message translates to:
  /// **'This profile does not exist or is private.'**
  String get publicProfileNotFoundOrPrivate;

  /// Member since line on public profile
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String publicProfileMemberSince(String date);

  /// Tooltip for opening profile settings sheet
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get publicProfileEditProfileTooltip;

  /// Card title for tracking lists section on own profile
  ///
  /// In en, this message translates to:
  /// **'Spot tracking'**
  String get publicProfileSpotTracking;

  /// Empty state title for tracking lists section
  ///
  /// In en, this message translates to:
  /// **'No spots yet'**
  String get publicProfileNoSpotsYet;

  /// Hint for how to populate tracking/lists sections
  ///
  /// In en, this message translates to:
  /// **'Add spots from spot detail pages'**
  String get publicProfileAddSpotsFromSpotDetailPages;

  /// Tracking list title
  ///
  /// In en, this message translates to:
  /// **'Been to'**
  String get publicProfileBeenTo;

  /// Account tab: subtitle for the My sessions row
  ///
  /// In en, this message translates to:
  /// **'Upcoming planned sessions and your check-in history'**
  String get publicProfileMyCheckInsSubtitle;

  /// Prompt shown on My sessions when signed out
  ///
  /// In en, this message translates to:
  /// **'Log in to view your check-ins and planned sessions'**
  String get myCheckInsSignInPrompt;

  /// Button label to load more check-ins
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get myCheckInsLoadMore;

  /// Empty state title on My sessions
  ///
  /// In en, this message translates to:
  /// **'No check-ins or planned sessions yet'**
  String get myCheckInsEmptyTitle;

  /// Empty state helper text on My sessions
  ///
  /// In en, this message translates to:
  /// **'Open a spot to check in or plan a session. Until the end time you set, others can see you as “here now” on that spot unless you keep it private.'**
  String get myCheckInsEmptyDescription;

  /// Introductory text at the top of My sessions
  ///
  /// In en, this message translates to:
  /// **'Planned sessions list upcoming times you scheduled at spots. A check-in records a visit—when you arrived and until when you expect to leave. Public entries can show you on a spot until the end time you set; private ones stay visible only to you.'**
  String get myCheckInsIntro;

  /// Section heading for planned sessions on My sessions
  ///
  /// In en, this message translates to:
  /// **'Upcoming sessions'**
  String get myCheckInsUpcomingPlansTitle;

  /// Section heading for past check-ins when plans are also shown
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get myCheckInsPastCheckInsTitle;

  /// Shown when the user has planned sessions but no check-in history
  ///
  /// In en, this message translates to:
  /// **'No check-ins recorded yet.'**
  String get myCheckInsNoCheckInsYet;

  /// Error when the check-in list failed to load but other content may show
  ///
  /// In en, this message translates to:
  /// **'Could not load check-ins.'**
  String get myCheckInsCheckInsLoadFailed;

  /// Fallback spot name in check-in history tile
  ///
  /// In en, this message translates to:
  /// **'Spot'**
  String get myCheckInsSpotFallback;

  /// Label shown for private check-ins in history
  ///
  /// In en, this message translates to:
  /// **'Private — only you can see this'**
  String get myCheckInsPrivateOnlyYou;

  /// Short day unit in check-in duration summary
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String myCheckInsDurationDaysShort(int count);

  /// Short hour unit in check-in duration summary
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String myCheckInsDurationHoursShort(int count);

  /// Short minute unit in check-in duration summary
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String myCheckInsDurationMinutesShort(int count);

  /// Hub section title for the signed-in user's own spot lists
  ///
  /// In en, this message translates to:
  /// **'Your spot lists'**
  String get publicProfileYours;

  /// CTA in empty owned-lists state
  ///
  /// In en, this message translates to:
  /// **'Create your first list'**
  String get publicProfileCreateYourFirstList;

  /// Hub section title for spot lists the user has saved
  ///
  /// In en, this message translates to:
  /// **'Saved spot lists'**
  String get publicProfileSaved;

  /// Card title for public lists on a user profile
  ///
  /// In en, this message translates to:
  /// **'Public spot lists'**
  String get publicProfilePublicSpotLists;

  /// Own profile, no public lists yet: what the Public spot lists section will show
  ///
  /// In en, this message translates to:
  /// **'Lists you make public show up here for anyone visiting your profile, and so do the spots you added or rated if you choose to share them.'**
  String get publicProfilePublicSpotListsEmpty;

  /// Link from own public profile to the My spots hub
  ///
  /// In en, this message translates to:
  /// **'Manage lists'**
  String get publicProfileManageLists;

  /// Empty state title for saved lists subsection
  ///
  /// In en, this message translates to:
  /// **'No saved lists yet'**
  String get publicProfileNoSavedListsYet;

  /// Empty state hint for saved lists subsection
  ///
  /// In en, this message translates to:
  /// **'Save lists you find on other users’ list pages'**
  String get publicProfileSaveListsHint;

  /// Message shown when saved IDs resolve to no accessible lists
  ///
  /// In en, this message translates to:
  /// **'Your saved lists are no longer available or were removed.'**
  String get publicProfileSavedListsUnavailable;

  /// Snackbar after creating a list from profile
  ///
  /// In en, this message translates to:
  /// **'List created successfully'**
  String get publicProfileListCreatedSuccessfully;

  /// Dialog title for profile picture actions
  ///
  /// In en, this message translates to:
  /// **'Change profile picture'**
  String get publicProfileChangeProfilePicture;

  /// Option in profile picture dialog
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get publicProfileChooseFromGallery;

  /// Option in profile picture dialog
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get publicProfileTakePhoto;

  /// Option in profile picture dialog
  ///
  /// In en, this message translates to:
  /// **'Remove picture'**
  String get publicProfileRemovePicture;

  /// Snackbar when selecting gallery image fails
  ///
  /// In en, this message translates to:
  /// **'Error picking image: {error}'**
  String publicProfileErrorPickingImage(String error);

  /// Snackbar when camera capture fails
  ///
  /// In en, this message translates to:
  /// **'Error taking photo: {error}'**
  String publicProfileErrorTakingPhoto(String error);

  /// Progress status while handling profile image
  ///
  /// In en, this message translates to:
  /// **'Processing image...'**
  String get publicProfileProcessingImage;

  /// Progress status while reading selected image
  ///
  /// In en, this message translates to:
  /// **'Reading image...'**
  String get publicProfileReadingImage;

  /// Progress status while uploading profile image
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get publicProfileUploading;

  /// Progress status near completion of profile image upload
  ///
  /// In en, this message translates to:
  /// **'Finishing...'**
  String get publicProfileFinishing;

  /// Progress status while updating user document
  ///
  /// In en, this message translates to:
  /// **'Updating profile...'**
  String get publicProfileUpdatingProfile;

  /// Snackbar after successful profile picture update
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated successfully'**
  String get publicProfileProfilePictureUpdatedSuccessfully;

  /// Snackbar when profile picture update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile picture'**
  String get publicProfileFailedToUpdateProfilePicture;

  /// Snackbar when profile picture upload throws
  ///
  /// In en, this message translates to:
  /// **'Error uploading profile picture: {error}'**
  String publicProfileErrorUploadingProfilePicture(String error);

  /// Confirmation dialog title for removing profile picture
  ///
  /// In en, this message translates to:
  /// **'Remove profile picture'**
  String get publicProfileRemoveProfilePicture;

  /// Confirmation dialog body for removing profile picture
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove your profile picture?'**
  String get publicProfileRemoveProfilePictureConfirmation;

  /// Snackbar after profile picture removal succeeds
  ///
  /// In en, this message translates to:
  /// **'Profile picture removed successfully'**
  String get publicProfileProfilePictureRemovedSuccessfully;

  /// Snackbar when removing profile picture fails
  ///
  /// In en, this message translates to:
  /// **'Failed to remove profile picture'**
  String get publicProfileFailedToRemoveProfilePicture;

  /// Snackbar when removing profile picture throws
  ///
  /// In en, this message translates to:
  /// **'Error removing profile picture: {error}'**
  String publicProfileErrorRemovingProfilePicture(String error);

  /// Snackbar after profile URL copy succeeds
  ///
  /// In en, this message translates to:
  /// **'Profile copied to clipboard!'**
  String get publicProfileProfileCopiedToClipboard;

  /// Snackbar when sharing/copying profile fails
  ///
  /// In en, this message translates to:
  /// **'Failed to copy profile: {error}'**
  String publicProfileFailedToCopyProfile(String error);

  /// Year review page: app bar title
  ///
  /// In en, this message translates to:
  /// **'Year in review'**
  String get yearReviewPageTitle;

  /// Year review: shown on the card while its image renders
  ///
  /// In en, this message translates to:
  /// **'Putting the card together…'**
  String get yearReviewCardLoading;

  /// Year review, visitor: heading introducing the app as made by its contributors
  ///
  /// In en, this message translates to:
  /// **'A map made by people who train'**
  String get yearReviewAboutTitle;

  /// Year review, visitor: what the app is and an invitation to contribute, for people arriving from a shared card
  ///
  /// In en, this message translates to:
  /// **'Parkour·Spot is a free, open map of parkour spots around the world. Every spot, photo and rating on it comes from people like {name}. Add the places you train, so others can find them too.'**
  String yearReviewAboutBody(String name);

  /// Year review, visitor: primary button that opens the add flow
  ///
  /// In en, this message translates to:
  /// **'Add a spot you know'**
  String get yearReviewAddSpot;

  /// Year review, visitor: shown in December, while the year's numbers still update
  ///
  /// In en, this message translates to:
  /// **'Add something before 31 December and you get your own {year} card.'**
  String yearReviewOwnCardHint(String year);

  /// Year review, visitor: link for the card's owner, who is signed out, to log in and get the share buttons
  ///
  /// In en, this message translates to:
  /// **'Is this you? Log in'**
  String get yearReviewIsThisYou;

  /// Year review: primary button that shares the 9:16 card image
  ///
  /// In en, this message translates to:
  /// **'Share to your story'**
  String get yearReviewShareStory;

  /// Year review: button that shares the 1:1 card image
  ///
  /// In en, this message translates to:
  /// **'Share square image'**
  String get yearReviewShareSquare;

  /// Year review: copy the page link
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get yearReviewCopyLink;

  /// Snackbar after copying the year review link
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get yearReviewLinkCopied;

  /// Snackbar when the card image was downloaded instead of shared
  ///
  /// In en, this message translates to:
  /// **'Image saved to your downloads'**
  String get yearReviewImageSaved;

  /// Year review: card image failed to load or share
  ///
  /// In en, this message translates to:
  /// **'The image couldn\'t load. Try again in a moment.'**
  String get yearReviewImageFailed;

  /// Year review, visitor: primary button to Explore
  ///
  /// In en, this message translates to:
  /// **'Open the map'**
  String get yearReviewOpenMap;

  /// Year review, visitor: button to the person's profile
  ///
  /// In en, this message translates to:
  /// **'See {name}\'s profile'**
  String yearReviewSeeProfile(String name);

  /// Year review: heading above the list of spots
  ///
  /// In en, this message translates to:
  /// **'Spots from {year}'**
  String yearReviewSpotsTitle(String year);

  /// Year review: count of spots beyond the list
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{And 1 more spot} other{And {count} more spots}}'**
  String yearReviewMoreSpots(int count);

  /// Year review, own and in December: the card is not final yet
  ///
  /// In en, this message translates to:
  /// **'These numbers keep updating until 31 December. Add a spot before then and it shows up on your card.'**
  String get yearReviewSoFarNote;

  /// Year review: private profile or no contributions
  ///
  /// In en, this message translates to:
  /// **'No year in review here'**
  String get yearReviewNotFoundTitle;

  /// Year review not found: explanation
  ///
  /// In en, this message translates to:
  /// **'This profile is private, or has no contributions from {year}.'**
  String yearReviewNotFoundBody(String year);

  /// Year review: loading failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this year in review. Check your connection and try again.'**
  String get yearReviewLoadError;

  /// Year review: retry after a load error
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get yearReviewRetry;

  /// Year review spot row: the person added this spot
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get yearReviewKindSpotAdded;

  /// Year review spot row: the person added photos
  ///
  /// In en, this message translates to:
  /// **'Photos added'**
  String get yearReviewKindPhotosAdded;

  /// Year review spot row: the person improved this spot
  ///
  /// In en, this message translates to:
  /// **'Improved'**
  String get yearReviewKindSpotImproved;

  /// Year review spot row: the person checked in here
  ///
  /// In en, this message translates to:
  /// **'Trained here'**
  String get yearReviewKindCheckIn;

  /// Year review spot row: the person rated this spot
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get yearReviewKindRated;

  /// Own profile banner in December/January
  ///
  /// In en, this message translates to:
  /// **'Your {year} on Parkour·Spot'**
  String yearReviewBannerOwnTitle(String year);

  /// Own profile banner body
  ///
  /// In en, this message translates to:
  /// **'See the spots you shaped this year and share them.'**
  String get yearReviewBannerOwnBody;

  /// Other person's profile banner in December/January
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {year} on Parkour·Spot'**
  String yearReviewBannerOtherTitle(String name, String year);

  /// Visitor intro on a year review page whose owner has no name
  ///
  /// In en, this message translates to:
  /// **'Parkour·Spot is a free, open map of parkour spots around the world. Every spot, photo and rating on it comes from people who train, like whoever made this card. Add the places you train, so others can find them too.'**
  String get yearReviewAboutBodyNoName;

  /// Link to the profile of a year review owner with no name
  ///
  /// In en, this message translates to:
  /// **'See their profile'**
  String get yearReviewSeeProfileNoName;

  /// Visitor button sharing the year review card image
  ///
  /// In en, this message translates to:
  /// **'Share this card'**
  String get yearReviewShareThisCard;

  /// Heading above the owner's share buttons on their year review
  ///
  /// In en, this message translates to:
  /// **'Thanks for shaping the map in {year}'**
  String yearReviewOwnThanks(String year);

  /// Year review page title for a signed-in owner whose profile is private
  ///
  /// In en, this message translates to:
  /// **'Your year is private'**
  String get yearReviewOwnPrivateTitle;

  /// Explains to a signed-in owner why their private year has no page
  ///
  /// In en, this message translates to:
  /// **'Your profile is private, so your {year} has no public page or card. Make your profile public in Settings to get one you can share.'**
  String yearReviewOwnPrivateBody(String year);

  /// Button opening profile settings from the year review page
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get yearReviewOpenSettings;

  /// Screen reader label for the card image
  ///
  /// In en, this message translates to:
  /// **'Year in review card: {sentence}'**
  String yearReviewCardImageLabel(String sentence);

  /// Public profile: heading of the contributions section
  ///
  /// In en, this message translates to:
  /// **'Contributions'**
  String get profileContributionsTitle;

  /// Public profile contributions: group of spots added, spots improved and photos
  ///
  /// In en, this message translates to:
  /// **'Building the map'**
  String get profileContributionsGroupMap;

  /// Public profile contributions: group of events, check-ins and planned sessions
  ///
  /// In en, this message translates to:
  /// **'Bringing people together'**
  String get profileContributionsGroupPeople;

  /// Public profile contributions: group of ratings and shared lists
  ///
  /// In en, this message translates to:
  /// **'Guiding others'**
  String get profileContributionsGroupGuide;

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{spot added} other{spots added}}'**
  String profileContributionsSpotsAdded(int count);

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{spot improved} other{spots improved}}'**
  String profileContributionsSpotsImproved(int count);

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{photo added} other{photos added}}'**
  String profileContributionsPhotosAdded(int count);

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{event created} other{events created}}'**
  String profileContributionsEventsCreated(int count);

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{event improved} other{events improved}}'**
  String profileContributionsEventsImproved(int count);

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{check-in} other{check-ins}}'**
  String profileContributionsCheckIns(int count);

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{spot rated} other{spots rated}}'**
  String profileContributionsRatings(int count);

  /// Public profile contributions: row label after the count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{list shared} other{lists shared}}'**
  String profileContributionsLists(int count);

  /// Own profile, no contributions yet: title
  ///
  /// In en, this message translates to:
  /// **'Your contributions show up here'**
  String get profileContributionsEmptyTitle;

  /// Own profile, no contributions yet: body
  ///
  /// In en, this message translates to:
  /// **'Add a spot, share a photo or rate a spot you train at. Everything you add helps others find good places to train.'**
  String get profileContributionsEmptyBody;

  /// Own profile, no contributions yet: button that opens Add spot
  ///
  /// In en, this message translates to:
  /// **'Add a spot'**
  String get profileContributionsEmptyAction;

  /// Bottom sheet title for editing profile
  ///
  /// In en, this message translates to:
  /// **'Profile settings'**
  String get publicProfileSettingsTitle;

  /// Profile settings: email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get publicProfileEmailLabel;

  /// Profile settings: email privacy hint
  ///
  /// In en, this message translates to:
  /// **'Your email is not shown on your public profile.'**
  String get publicProfileEmailNotShownHint;

  /// Profile settings: display name label
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get publicProfileDisplayNameLabel;

  /// Profile settings: fallback when display name is empty
  ///
  /// In en, this message translates to:
  /// **'No display name set'**
  String get publicProfileNoDisplayNameSet;

  /// Generic edit action in profile settings
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get publicProfileEditAction;

  /// Profile settings: display name input hint
  ///
  /// In en, this message translates to:
  /// **'Enter your display name'**
  String get publicProfileDisplayNameHint;

  /// Profile settings: display name helper
  ///
  /// In en, this message translates to:
  /// **'Shown on your profile and spots you create (max {max} characters)'**
  String publicProfileDisplayNameHelper(int max);

  /// Validation error when display name exceeds max length
  ///
  /// In en, this message translates to:
  /// **'Display name must be at most {max} characters'**
  String publicProfileDisplayNameMaxLengthError(int max);

  /// Snackbar when display name update succeeds
  ///
  /// In en, this message translates to:
  /// **'Display name updated successfully'**
  String get publicProfileDisplayNameUpdated;

  /// Snackbar when display name is removed
  ///
  /// In en, this message translates to:
  /// **'Display name removed'**
  String get publicProfileDisplayNameRemoved;

  /// Validation/error text when display name update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update display name'**
  String get publicProfileDisplayNameUpdateFailed;

  /// Generic save action in profile settings
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get publicProfileSaveAction;

  /// Profile settings: username label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get publicProfileUsernameLabel;

  /// Profile settings: fallback when username is empty
  ///
  /// In en, this message translates to:
  /// **'No username set'**
  String get publicProfileNoUsernameSet;

  /// Profile settings: username input hint
  ///
  /// In en, this message translates to:
  /// **'Enter username'**
  String get publicProfileUsernameHint;

  /// Profile settings: username helper text
  ///
  /// In en, this message translates to:
  /// **'3-27 characters, letters, numbers, underscores, and hyphens only'**
  String get publicProfileUsernameHelper;

  /// Validation error when username input is empty
  ///
  /// In en, this message translates to:
  /// **'Username cannot be empty'**
  String get publicProfileUsernameEmpty;

  /// Validation error when username is not available
  ///
  /// In en, this message translates to:
  /// **'Username is already taken'**
  String get publicProfileUsernameTaken;

  /// Snackbar when username update succeeds
  ///
  /// In en, this message translates to:
  /// **'Username updated successfully'**
  String get publicProfileUsernameUpdated;

  /// Fallback error when username update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update username'**
  String get publicProfileUsernameUpdateFailed;

  /// Profile settings: instagram section title
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get publicProfileInstagramLabel;

  /// Profile settings: fallback when instagram link is empty
  ///
  /// In en, this message translates to:
  /// **'No Instagram link set'**
  String get publicProfileNoInstagramSet;

  /// Generic add action in profile settings
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get publicProfileAddAction;

  /// Profile settings: instagram URL field label
  ///
  /// In en, this message translates to:
  /// **'Instagram link'**
  String get publicProfileInstagramLinkLabel;

  /// Profile settings: instagram URL field hint
  ///
  /// In en, this message translates to:
  /// **'https://www.instagram.com/your_handle/'**
  String get publicProfileInstagramLinkHint;

  /// Profile settings: instagram URL helper text
  ///
  /// In en, this message translates to:
  /// **'You can also paste @handle or just the handle'**
  String get publicProfileInstagramLinkHelper;

  /// Validation error for instagram input
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Instagram profile URL or handle'**
  String get publicProfileInstagramInvalid;

  /// Snackbar when instagram link is removed
  ///
  /// In en, this message translates to:
  /// **'Instagram link removed'**
  String get publicProfileInstagramRemoved;

  /// Snackbar when instagram link update succeeds
  ///
  /// In en, this message translates to:
  /// **'Instagram link updated successfully'**
  String get publicProfileInstagramUpdated;

  /// Validation/error text when instagram update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update Instagram link'**
  String get publicProfileInstagramUpdateFailed;

  /// Profile settings: bio section title
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get publicProfileBioLabel;

  /// Profile settings: bio text field hint
  ///
  /// In en, this message translates to:
  /// **'What do you train, where do you explore?'**
  String get publicProfileBioFieldHint;

  /// Profile settings: bio character limit helper
  ///
  /// In en, this message translates to:
  /// **'Up to {maxLength} characters'**
  String publicProfileBioHelper(int maxLength);

  /// Profile settings: fallback when bio is empty
  ///
  /// In en, this message translates to:
  /// **'No bio yet'**
  String get publicProfileNoBioSet;

  /// Own profile card: title when bio is empty
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself'**
  String get publicProfileBioEmptyTitle;

  /// Own profile card: subtitle when bio is empty
  ///
  /// In en, this message translates to:
  /// **'Share your style, home spots, or what you\'re working on.'**
  String get publicProfileBioEmptySubtitle;

  /// Own profile card: action to add bio
  ///
  /// In en, this message translates to:
  /// **'Write bio'**
  String get publicProfileBioAddAction;

  /// Snackbar when bio is removed
  ///
  /// In en, this message translates to:
  /// **'Bio removed'**
  String get publicProfileBioRemoved;

  /// Snackbar when bio update succeeds
  ///
  /// In en, this message translates to:
  /// **'Bio updated successfully'**
  String get publicProfileBioUpdated;

  /// Error when bio update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update bio'**
  String get publicProfileBioUpdateFailed;

  /// Profile settings: privacy section title
  ///
  /// In en, this message translates to:
  /// **'Profile privacy'**
  String get publicProfilePrivacyTitle;

  /// Profile settings: label when profile is public
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get publicProfilePrivacyPublicLabel;

  /// Profile settings: label when profile is private
  ///
  /// In en, this message translates to:
  /// **'Private profile'**
  String get publicProfilePrivacyPrivateLabel;

  /// Profile settings: explanation when profile is public
  ///
  /// In en, this message translates to:
  /// **'Your profile is visible to everyone'**
  String get publicProfilePrivacyPublicDescription;

  /// Profile settings: explanation when profile is private
  ///
  /// In en, this message translates to:
  /// **'Your profile is private and not visible to others'**
  String get publicProfilePrivacyPrivateDescription;

  /// Snackbar when privacy toggled to public
  ///
  /// In en, this message translates to:
  /// **'Profile is now public'**
  String get publicProfilePrivacyNowPublic;

  /// Snackbar when privacy toggled to private
  ///
  /// In en, this message translates to:
  /// **'Profile is now private'**
  String get publicProfilePrivacyNowPrivate;

  /// Snackbar when privacy toggle update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile privacy'**
  String get publicProfileFailedToUpdateProfilePrivacy;

  /// Event detail page failed to load
  ///
  /// In en, this message translates to:
  /// **'Error loading event'**
  String get eventDetailRouteErrorLoading;

  /// Event detail load error subtitle
  ///
  /// In en, this message translates to:
  /// **'Please try again later'**
  String get eventDetailRouteTryAgainLater;

  /// Event document missing
  ///
  /// In en, this message translates to:
  /// **'Event not found'**
  String get eventDetailRouteNotFound;

  /// Navigate away from missing event
  ///
  /// In en, this message translates to:
  /// **'Go to Explore'**
  String get eventDetailRouteGoToExplore;

  /// Label for event start in a multi-day schedule
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get eventDetailStartsLabel;

  /// Label before event end date/time
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get eventDetailEndsLabel;

  /// Section label for event address or coordinates
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get eventDetailLocationLabel;

  /// Button to open event location in maps app
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get eventDetailOpenInMaps;

  /// Section heading for spots tied to this event
  ///
  /// In en, this message translates to:
  /// **'Linked spots'**
  String get eventDetailLinkedSpotsLabel;

  /// Empty state when linked spot ids do not resolve
  ///
  /// In en, this message translates to:
  /// **'No linked spots found.'**
  String get eventDetailNoLinkedSpots;

  /// Section heading for spot lists tied to this event
  ///
  /// In en, this message translates to:
  /// **'Linked spot lists'**
  String get eventDetailLinkedSpotListsLabel;

  /// Empty state when linked spot list ids do not resolve
  ///
  /// In en, this message translates to:
  /// **'No linked spot lists found.'**
  String get eventDetailNoLinkedSpotLists;

  /// Section heading for the event spot list map
  ///
  /// In en, this message translates to:
  /// **'Spots for this event'**
  String get eventDetailEventSpotsLabel;

  /// Empty state when the event spot list id does not resolve
  ///
  /// In en, this message translates to:
  /// **'Event spot list not found.'**
  String get eventDetailNoEventSpots;

  /// Open the full event spot list detail page
  ///
  /// In en, this message translates to:
  /// **'View spot list'**
  String get eventDetailEventSpotListViewAll;

  /// Highlight the event spot list on Explore
  ///
  /// In en, this message translates to:
  /// **'See on map'**
  String get eventDetailEventSpotListSeeOnMap;

  /// How many additional spots are in the event list beyond the preview
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String eventDetailEventSpotListMoreSpots(int count);

  /// Section heading for individually linked event spots when a spot list is also present
  ///
  /// In en, this message translates to:
  /// **'Event locations'**
  String get eventDetailEventSpotLocationsLabel;

  /// Empty state when directly linked event spot ids do not resolve
  ///
  /// In en, this message translates to:
  /// **'Event spots not found.'**
  String get eventDetailNoEventSpotLocations;

  /// Open a directly linked event spot detail page
  ///
  /// In en, this message translates to:
  /// **'View spot'**
  String get eventDetailEventSpotViewDetails;

  /// Title for admin edit event screen
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get adminEventEditTitle;

  /// Save button on admin edit event screen
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get adminEventEditSave;

  /// Banner title when editing an imported event
  ///
  /// In en, this message translates to:
  /// **'External calendar event'**
  String get adminEventExternalSyncWarningTitle;

  /// Banner body when editing an imported event
  ///
  /// In en, this message translates to:
  /// **'The next sync may overwrite the title, schedule, description, and venue address or coordinates from the external feed. Linked spots and spot lists are managed here and are not cleared by sync.'**
  String get adminEventExternalSyncWarningBody;

  /// Section title for spot lists linked to an event in admin form
  ///
  /// In en, this message translates to:
  /// **'Linked spot lists'**
  String get adminEventLinkedSpotListsTitle;

  /// Button to link a spot list to an event
  ///
  /// In en, this message translates to:
  /// **'Add list'**
  String get adminEventAddSpotList;

  /// Empty state for linked spot lists in admin event form
  ///
  /// In en, this message translates to:
  /// **'No spot lists selected yet'**
  String get adminEventNoLinkedSpotLists;

  /// Title for spot list selection dialog
  ///
  /// In en, this message translates to:
  /// **'Select spot list'**
  String get adminSpotListSelectionTitle;

  /// Input label for spot list selection dialog
  ///
  /// In en, this message translates to:
  /// **'List ID or URL'**
  String get adminSpotListSelectionInputLabel;

  /// Input hint for spot list selection dialog
  ///
  /// In en, this message translates to:
  /// **'list-id or https://parkour.spot/list/…'**
  String get adminSpotListSelectionInputHint;

  /// Button to look up a spot list by id or URL
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get adminSpotListSelectionLookup;

  /// Confirm spot list selection
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get adminSpotListSelectionSelect;

  /// Error when spot list lookup input is invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a list ID or a /list/… URL'**
  String get adminSpotListSelectionInvalidInput;

  /// Error when spot list lookup fails
  ///
  /// In en, this message translates to:
  /// **'Spot list not found or not accessible'**
  String get adminSpotListSelectionNotFound;

  /// Error when admin tries to link a private list
  ///
  /// In en, this message translates to:
  /// **'Private lists cannot be linked to events'**
  String get adminSpotListSelectionPrivateList;

  /// Generic error when spot list lookup fails
  ///
  /// In en, this message translates to:
  /// **'Could not load the spot list'**
  String get adminSpotListSelectionLoadFailed;

  /// Subtitle after a spot list is found in selection dialog
  ///
  /// In en, this message translates to:
  /// **'{visibility} · {count} spots'**
  String adminSpotListSelectionFoundSubtitle(String visibility, int count);

  /// Heading for the signed-in user's linkable spot lists
  ///
  /// In en, this message translates to:
  /// **'Your lists'**
  String get spotListSelectionYourLists;

  /// Heading above list ID/URL lookup when the user already has lists
  ///
  /// In en, this message translates to:
  /// **'Or look up another list'**
  String get spotListSelectionLookUpOther;

  /// Error when the chosen spot list is already attached to the event
  ///
  /// In en, this message translates to:
  /// **'This list is already linked'**
  String get spotListSelectionAlreadyLinked;

  /// Admin menu item to edit an event
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventDetailAdminEditEvent;

  /// Subtitle when edit is disabled because the event is from an external source
  ///
  /// In en, this message translates to:
  /// **'Create native event first'**
  String get eventDetailMenuEditEventSubtitleNative;

  /// Subtitle on enabled edit event menu item for staff
  ///
  /// In en, this message translates to:
  /// **'Moderator only'**
  String get eventDetailMenuEditEventSubtitleMod;

  /// Shown when a moderator tries to edit an imported calendar event
  ///
  /// In en, this message translates to:
  /// **'Events from external sources cannot be edited. Please create a native event first using “Mark as Duplicate” → “Create native event”.'**
  String get eventDetailExternalSourceCannotEdit;

  /// Label for external calendar source name
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get eventDetailSourceLabel;

  /// Tooltip for admin actions menu on event detail
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get eventDetailAdminMenuTooltip;

  /// Tooltip for staff actions menu on event detail
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get eventDetailStaffMenuTooltip;

  /// Staff menu item to create a native copy of an external event
  ///
  /// In en, this message translates to:
  /// **'Create native event'**
  String get eventDetailMenuCreateNative;

  /// Subtitle for create native event menu item
  ///
  /// In en, this message translates to:
  /// **'Copy from external source'**
  String get eventDetailMenuCreateNativeSubtitle;

  /// Subtitle on enabled suggest photo menu item
  ///
  /// In en, this message translates to:
  /// **'Submit photos for this event'**
  String get eventDetailMenuSuggestPhotoSubtitleYes;

  /// Subtitle on disabled suggest photo menu item
  ///
  /// In en, this message translates to:
  /// **'Not available for duplicates'**
  String get eventDetailMenuSuggestPhotoSubtitleNo;

  /// Subtitle on enabled suggest edit menu item
  ///
  /// In en, this message translates to:
  /// **'Propose changes to this event'**
  String get eventDetailMenuSuggestEditSubtitleYes;

  /// Subtitle on disabled suggest edit menu item
  ///
  /// In en, this message translates to:
  /// **'Not available for duplicates'**
  String get eventDetailMenuSuggestEditSubtitleNo;

  /// Short subtitle when suggestions are temporarily blocked
  ///
  /// In en, this message translates to:
  /// **'Unavailable right now'**
  String get eventDetailMenuSuggestBlockedUnavailable;

  /// Confirmation dialog title for create native event
  ///
  /// In en, this message translates to:
  /// **'Create native event'**
  String get eventDetailCreateNativeDialogTitle;

  /// Confirmation dialog body for create native event
  ///
  /// In en, this message translates to:
  /// **'This will create a new native event based on this event and mark the current event as a duplicate of it. Event data (title, description, schedule, location, images, website, and linked spots) will be copied to the new native event.'**
  String get eventDetailCreateNativeDialogBody;

  /// Error when create native is attempted on a native event
  ///
  /// In en, this message translates to:
  /// **'This event is not from an external source.'**
  String get eventDetailNotExternalSource;

  /// Error when unauthenticated user tries create native event
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to create a native event.'**
  String get eventDetailMustBeLoggedInCreateNative;

  /// Error when event id is missing for create native
  ///
  /// In en, this message translates to:
  /// **'Unable to create native event right now.'**
  String get eventDetailUnableCreateNativeNow;

  /// Error when create native event Firestore write fails
  ///
  /// In en, this message translates to:
  /// **'Failed to create native event'**
  String get eventDetailFailedCreateNative;

  /// Success snackbar after create native event flow
  ///
  /// In en, this message translates to:
  /// **'Native event created and current event marked as duplicate.'**
  String get eventDetailNativeCreatedDuplicateMarked;

  /// Helper text in event duplicate picker dialog
  ///
  /// In en, this message translates to:
  /// **'Only native events can be selected. If you need to create a native event from an external source event, use \"Create native event\" from the event menu.'**
  String get eventDetailMarkDuplicateNativeOnlyHint;

  /// Event provenance: native event with creator and created date
  ///
  /// In en, this message translates to:
  /// **'Event created {date} by '**
  String eventDetailEventCreatedOnDateBy(String date);

  /// Event provenance: native event with creator, no created date
  ///
  /// In en, this message translates to:
  /// **'Event created by '**
  String get eventDetailEventCreatedBy;

  /// Event provenance: native event with created date only
  ///
  /// In en, this message translates to:
  /// **'Event created {date}'**
  String eventDetailEventCreatedOnDate(String date);

  /// Event provenance: synced event with first-seen date
  ///
  /// In en, this message translates to:
  /// **'Event imported {date} from '**
  String eventDetailEventImportedOnDateFrom(String date);

  /// Event provenance: synced event without created date
  ///
  /// In en, this message translates to:
  /// **'Event imported from '**
  String get eventDetailEventImportedFrom;

  /// Event detail: title unknown while loading duplicate original
  ///
  /// In en, this message translates to:
  /// **'Original event'**
  String get eventDetailOriginalEventFallback;

  /// Heading when viewing an event marked as a duplicate
  ///
  /// In en, this message translates to:
  /// **'Duplicate listing'**
  String get eventDetailDuplicateBannerTitle;

  /// Explanation on duplicate event detail pages
  ///
  /// In en, this message translates to:
  /// **'This listing is marked as a duplicate. Open the main event for the canonical details.'**
  String get eventDetailDuplicateBannerBody;

  /// Collapsible section heading for events marked as duplicates of this one
  ///
  /// In en, this message translates to:
  /// **'Duplicate listings'**
  String get eventDetailLinkedDuplicatesHeading;

  /// Shown when a non-staff user opens staff-only duplicate action
  ///
  /// In en, this message translates to:
  /// **'Only staff can manage event duplicates.'**
  String get eventDetailMarkDuplicateStaffOnly;

  /// No description provided for @eventDetailMenuHideEvent.
  ///
  /// In en, this message translates to:
  /// **'Hide event'**
  String get eventDetailMenuHideEvent;

  /// No description provided for @eventDetailMenuHideEventSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide from public view'**
  String get eventDetailMenuHideEventSubtitle;

  /// No description provided for @eventDetailMenuUnhideEvent.
  ///
  /// In en, this message translates to:
  /// **'Unhide event'**
  String get eventDetailMenuUnhideEvent;

  /// No description provided for @eventDetailMenuUnhideEventSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show to public again'**
  String get eventDetailMenuUnhideEventSubtitle;

  /// No description provided for @eventDetailHiddenBanner.
  ///
  /// In en, this message translates to:
  /// **'This event is hidden from public view. It likely no longer exists or doesn’t meet our policies. It will not appear in search results or on the map.'**
  String get eventDetailHiddenBanner;

  /// No description provided for @eventDetailModeratorsOnlyHideUnhide.
  ///
  /// In en, this message translates to:
  /// **'Only moderators can hide/unhide events.'**
  String get eventDetailModeratorsOnlyHideUnhide;

  /// No description provided for @eventDetailHideEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide Event'**
  String get eventDetailHideEventTitle;

  /// No description provided for @eventDetailUnhideEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Unhide Event'**
  String get eventDetailUnhideEventTitle;

  /// No description provided for @eventDetailHideEventMessage.
  ///
  /// In en, this message translates to:
  /// **'This will hide the event from public view. Hidden events will not appear in search results or on the map, but the event data will be preserved and can be unhidden later.'**
  String get eventDetailHideEventMessage;

  /// No description provided for @eventDetailUnhideEventMessage.
  ///
  /// In en, this message translates to:
  /// **'This will restore the event to public view. The event will appear in search results and on the map again.'**
  String get eventDetailUnhideEventMessage;

  /// No description provided for @eventDetailUnableHideUnhideNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to hide/unhide this event right now.'**
  String get eventDetailUnableHideUnhideNow;

  /// No description provided for @eventDetailEventHiddenSuccess.
  ///
  /// In en, this message translates to:
  /// **'Event hidden successfully.'**
  String get eventDetailEventHiddenSuccess;

  /// No description provided for @eventDetailEventUnhiddenSuccess.
  ///
  /// In en, this message translates to:
  /// **'Event unhidden successfully.'**
  String get eventDetailEventUnhiddenSuccess;

  /// No description provided for @eventDetailFailedHideEvent.
  ///
  /// In en, this message translates to:
  /// **'Failed to hide event'**
  String get eventDetailFailedHideEvent;

  /// No description provided for @eventDetailFailedUnhideEvent.
  ///
  /// In en, this message translates to:
  /// **'Failed to unhide event'**
  String get eventDetailFailedUnhideEvent;

  /// Event selection dialog title
  ///
  /// In en, this message translates to:
  /// **'Mark as duplicate of native event'**
  String get eventDetailMarkDuplicatePickNativeTitle;

  /// Hint for finding canonical event by name, id, or link
  ///
  /// In en, this message translates to:
  /// **'Event name, URL, or ID'**
  String get eventDetailMarkDuplicateSearchHint;

  /// Invalid search input for event duplicate picker
  ///
  /// In en, this message translates to:
  /// **'Pick a matching event from the list, or enter a valid event id or /event/… link.'**
  String get eventDetailMarkDuplicateNotFoundOrInvalid;

  /// Chosen original has an external calendar source
  ///
  /// In en, this message translates to:
  /// **'That event is not a native parkour.spot event. Only native events can be the original.'**
  String get eventDetailMarkDuplicateTargetNotNative;

  /// Chosen original is itself a duplicate
  ///
  /// In en, this message translates to:
  /// **'That event is already marked as a duplicate of another event.'**
  String get eventDetailMarkDuplicateTargetIsDuplicate;

  /// Confirm picked search result in duplicate dialog
  ///
  /// In en, this message translates to:
  /// **'Use this event'**
  String get eventDetailMarkDuplicateUseButton;

  /// Section header in duplicate picker
  ///
  /// In en, this message translates to:
  /// **'Nearby events around these dates'**
  String get eventDetailMarkDuplicateSuggestionsHeader;

  /// Empty suggestions in duplicate picker
  ///
  /// In en, this message translates to:
  /// **'No nearby events found within a week of this event\'s dates.'**
  String get eventDetailMarkDuplicateNoSuggestions;

  /// Chip label for a parkour.spot native event in the duplicate picker
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get eventDetailDuplicatePickerNativeChip;

  /// Caption on an external event suggestion in the moderator duplicate picker
  ///
  /// In en, this message translates to:
  /// **'Can\'t select. Create a native event first.'**
  String get eventDetailMarkDuplicateSuggestionNotSelectable;

  /// Confirm marking duplicate; title is canonical event name
  ///
  /// In en, this message translates to:
  /// **'Mark this event as a duplicate of “{title}”?'**
  String eventDetailMarkDuplicateConfirmBody(String title);

  /// Title of the event duplicate transfer/confirm dialog
  ///
  /// In en, this message translates to:
  /// **'Mark as Duplicate'**
  String get eventDetailMarkDuplicateTitle;

  /// Body of the event duplicate transfer dialog; title is the original event
  ///
  /// In en, this message translates to:
  /// **'Mark this event as a duplicate of “{title}”? This action can be reversed later.'**
  String eventDetailMarkDuplicateBody(String title);

  /// Section header for additive merge options
  ///
  /// In en, this message translates to:
  /// **'Select which items to add to the original event:'**
  String get eventDetailMarkDuplicateAddToOriginal;

  /// Checkbox to append photos from the duplicate
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get eventDetailMarkDuplicatePhotos;

  /// Checkbox to union linked spots and spot lists
  ///
  /// In en, this message translates to:
  /// **'Linked spots'**
  String get eventDetailMarkDuplicateLinkedSpots;

  /// Section header for overwrite merge options
  ///
  /// In en, this message translates to:
  /// **'Select which items to overwrite in the original event (if set):'**
  String get eventDetailMarkDuplicateOverwrite;

  /// Checkbox to overwrite event title
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get eventDetailMarkDuplicateEventTitle;

  /// Checkbox to overwrite event description
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventDetailMarkDuplicateDescription;

  /// Checkbox to overwrite event location
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get eventDetailMarkDuplicateLocation;

  /// Checkbox to overwrite event dates and timezone
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get eventDetailMarkDuplicateSchedule;

  /// Checkbox to overwrite event website URL
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get eventDetailMarkDuplicateWebsite;

  /// Checkbox to add the duplicate's ParkourScore event ids to the original. ParkourScore is a product name.
  ///
  /// In en, this message translates to:
  /// **'ParkourScore IDs'**
  String get eventDetailMarkDuplicateParkourScoreIds;

  /// Snackbar after duplicate link saved
  ///
  /// In en, this message translates to:
  /// **'Event marked as duplicate.'**
  String get eventDetailMarkDuplicateSuccess;

  /// Dialog title when a linked duplicate’s fields changed
  ///
  /// In en, this message translates to:
  /// **'Duplicate updated'**
  String get eventDuplicateChangesTitle;

  /// Dialog body for reviewing post-link duplicate changes
  ///
  /// In en, this message translates to:
  /// **'This duplicate changed after it was marked. Select values to copy to “{title}”. Apply selected copies those and dismisses any unchecked ones. Dismiss all clears every change without copying.'**
  String eventDuplicateChangesBody(String title);

  /// Button to open the duplicate-changes dialog
  ///
  /// In en, this message translates to:
  /// **'Review changes'**
  String get eventDuplicateChangesReview;

  /// Apply selected duplicate field values to the original; unchecked changes are dismissed
  ///
  /// In en, this message translates to:
  /// **'Apply selected'**
  String get eventDuplicateChangesApply;

  /// Dismiss pending duplicate field changes without copying
  ///
  /// In en, this message translates to:
  /// **'Dismiss all'**
  String get eventDuplicateChangesDismiss;

  /// Snackbar after applying duplicate field changes
  ///
  /// In en, this message translates to:
  /// **'Original event updated.'**
  String get eventDuplicateChangesApplySuccess;

  /// Snackbar after dismissing duplicate field changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate changes dismissed.'**
  String get eventDuplicateChangesDismissSuccess;

  /// Status chip when a duplicate has unreviewed field changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate updated'**
  String get eventDuplicateChangesChip;

  /// Moderator queue title for post-link duplicate changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate updates'**
  String get eventDuplicateChangesQueueTitle;

  /// Moderator tools tile subtitle for duplicate updates
  ///
  /// In en, this message translates to:
  /// **'Review duplicates that changed after they were linked'**
  String get eventDuplicateChangesQueueSubtitle;

  /// Empty state for the duplicate-updates queue
  ///
  /// In en, this message translates to:
  /// **'No duplicate events with pending changes'**
  String get eventDuplicateChangesQueueEmpty;

  /// Event detail banner title for pending duplicate changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate updated'**
  String get eventDuplicateChangesBannerTitle;

  /// Event detail banner body for pending duplicate changes
  ///
  /// In en, this message translates to:
  /// **'Fields changed after this event was marked as a duplicate.'**
  String get eventDuplicateChangesBannerBody;

  /// Staff menu item to review post-link duplicate changes
  ///
  /// In en, this message translates to:
  /// **'Review duplicate changes'**
  String get eventDuplicateChangesMenuItem;

  /// Staff menu subtitle for reviewing duplicate changes
  ///
  /// In en, this message translates to:
  /// **'Copy selected fields to the original, or dismiss all'**
  String get eventDuplicateChangesMenuSubtitle;

  /// Error snackbar when apply/dismiss of duplicate changes fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update duplicate changes'**
  String get eventDuplicateChangesFailed;

  /// Subtitle showing how many photos changed on a duplicate
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String eventDuplicateChangesPhotosValue(int count);

  /// How many ParkourScore event ids an event carries. ParkourScore is a product name.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ParkourScore ID} other{{count} ParkourScore IDs}}'**
  String eventDuplicateChangesParkourScoreIdsValue(int count);

  /// Subtitle showing how many linked spots/lists changed
  ///
  /// In en, this message translates to:
  /// **'{count} linked spots'**
  String eventDuplicateChangesLinkedSpotsValue(int count);

  /// Fallback when a changed duplicate field has no value
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get eventDuplicateChangesNoValue;

  /// Dialog title when a linked duplicate spot changed
  ///
  /// In en, this message translates to:
  /// **'Duplicate updated'**
  String get spotDuplicateChangesTitle;

  /// Dialog body for reviewing post-link duplicate spot changes
  ///
  /// In en, this message translates to:
  /// **'This duplicate changed after it was marked. Select values to copy to “{name}”. Apply selected copies those and dismisses any unchecked ones. Dismiss all clears every change without copying.'**
  String spotDuplicateChangesBody(String name);

  /// Button to open the duplicate-spot-changes dialog
  ///
  /// In en, this message translates to:
  /// **'Review changes'**
  String get spotDuplicateChangesReview;

  /// Apply selected duplicate field values to the original spot; unchecked changes are dismissed
  ///
  /// In en, this message translates to:
  /// **'Apply selected'**
  String get spotDuplicateChangesApply;

  /// Dismiss pending duplicate spot field changes without copying
  ///
  /// In en, this message translates to:
  /// **'Dismiss all'**
  String get spotDuplicateChangesDismiss;

  /// Snackbar after applying duplicate spot field changes
  ///
  /// In en, this message translates to:
  /// **'Original spot updated.'**
  String get spotDuplicateChangesApplySuccess;

  /// Snackbar after dismissing duplicate spot field changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate changes dismissed.'**
  String get spotDuplicateChangesDismissSuccess;

  /// Status chip when a duplicate spot has unreviewed field changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate updated'**
  String get spotDuplicateChangesChip;

  /// Moderator queue title for post-link duplicate spot changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate updates'**
  String get spotDuplicateChangesQueueTitle;

  /// Moderator tools tile subtitle for duplicate spot updates
  ///
  /// In en, this message translates to:
  /// **'Review duplicates that changed after they were linked'**
  String get spotDuplicateChangesQueueSubtitle;

  /// Empty state for the duplicate-spot-updates queue
  ///
  /// In en, this message translates to:
  /// **'No duplicate spots with pending changes'**
  String get spotDuplicateChangesQueueEmpty;

  /// Spot detail banner title for pending duplicate changes
  ///
  /// In en, this message translates to:
  /// **'Duplicate updated'**
  String get spotDuplicateChangesBannerTitle;

  /// Spot detail banner body for pending duplicate changes
  ///
  /// In en, this message translates to:
  /// **'Fields changed after this spot was marked as a duplicate.'**
  String get spotDuplicateChangesBannerBody;

  /// Staff menu item to review post-link duplicate spot changes
  ///
  /// In en, this message translates to:
  /// **'Review duplicate changes'**
  String get spotDuplicateChangesMenuItem;

  /// Staff menu subtitle for reviewing duplicate spot changes
  ///
  /// In en, this message translates to:
  /// **'Copy selected fields to the original, or dismiss all'**
  String get spotDuplicateChangesMenuSubtitle;

  /// Error snackbar when apply/dismiss of duplicate spot changes fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update duplicate changes'**
  String get spotDuplicateChangesFailed;

  /// Formatted photo count in the duplicate changes dialog
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String spotDuplicateChangesPhotosValue(int count);

  /// Formatted YouTube count in the duplicate changes dialog
  ///
  /// In en, this message translates to:
  /// **'{count} YouTube links'**
  String spotDuplicateChangesYoutubeValue(int count);

  /// Fallback when a changed duplicate spot field has no value
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get spotDuplicateChangesNoValue;

  /// Label for the updated duplicate values in the review dialog
  ///
  /// In en, this message translates to:
  /// **'Updated on duplicate'**
  String get duplicateChangesExternal;

  /// Label for the current original spot value in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Current on original'**
  String get duplicateChangesNativeSpot;

  /// Label for the current original event value in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Current on original'**
  String get duplicateChangesNativeEvent;

  /// Original value still matches the previous duplicate value
  ///
  /// In en, this message translates to:
  /// **'Same as previous on duplicate'**
  String get duplicateChangesSameAsPrevious;

  /// Original value is not the previous duplicate value
  ///
  /// In en, this message translates to:
  /// **'Differs from previous on duplicate'**
  String get duplicateChangesDiffersFromPrevious;

  /// Shown when the duplicate has no stored previous snapshot
  ///
  /// In en, this message translates to:
  /// **'Previous duplicate value unavailable'**
  String get duplicateChangesPreviousUnavailable;

  /// Shown when the original spot could not be loaded
  ///
  /// In en, this message translates to:
  /// **'Original spot unavailable'**
  String get duplicateChangesNativeSpotUnavailable;

  /// Shown when the original event could not be loaded
  ///
  /// In en, this message translates to:
  /// **'Original event unavailable'**
  String get duplicateChangesNativeEventUnavailable;

  /// Count is unchanged but the photos, links, or linked spots differ
  ///
  /// In en, this message translates to:
  /// **'Contents changed'**
  String get duplicateChangesContentsChanged;

  /// Location sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get duplicateChangesAddress;

  /// Location sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get duplicateChangesCity;

  /// Location sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get duplicateChangesCountry;

  /// Location sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get duplicateChangesCoordinates;

  /// Location value naming a linked spot
  ///
  /// In en, this message translates to:
  /// **'Spot: {name}'**
  String duplicateChangesPlaceSpot(String name);

  /// Location value naming a linked spot list
  ///
  /// In en, this message translates to:
  /// **'Spot list: {name}'**
  String duplicateChangesPlaceSpotList(String name);

  /// Location value for an address or coordinates picked on the map
  ///
  /// In en, this message translates to:
  /// **'Map location: {location}'**
  String duplicateChangesPlaceMap(String location);

  /// Spot attribute sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get duplicateChangesAccess;

  /// Spot attribute sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get duplicateChangesFeatures;

  /// Spot attribute sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get duplicateChangesFacilities;

  /// Spot attribute sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Good for'**
  String get duplicateChangesGoodFor;

  /// Schedule sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get duplicateChangesStart;

  /// Schedule sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get duplicateChangesEnd;

  /// Schedule sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Date only'**
  String get duplicateChangesDateOnly;

  /// Schedule sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get duplicateChangesTimeZone;

  /// Schedule sub-field in the duplicate review dialog
  ///
  /// In en, this message translates to:
  /// **'Time zone source'**
  String get duplicateChangesTimeZoneSource;

  /// Affirmative value for a yes or no schedule field
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get duplicateChangesYes;

  /// Negative value for a yes or no schedule field
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get duplicateChangesNo;

  /// Button on the duplicate-spot-updates queue card to open the spot
  ///
  /// In en, this message translates to:
  /// **'Open spot page'**
  String get spotDuplicateChangesOpenSpot;

  /// Confirm clearing duplicateOf
  ///
  /// In en, this message translates to:
  /// **'Remove duplicate status from this event? It will no longer point to another event as its original.'**
  String get eventDetailRemoveDuplicateConfirmBody;

  /// Snackbar after duplicate cleared
  ///
  /// In en, this message translates to:
  /// **'Duplicate status removed.'**
  String get eventDetailRemoveDuplicateSuccess;

  /// Snackbar after event share URL copied
  ///
  /// In en, this message translates to:
  /// **'Event copied to clipboard!'**
  String get eventDetailCopiedToClipboard;

  /// Share or clipboard error on event detail
  ///
  /// In en, this message translates to:
  /// **'Failed to share event: {error}'**
  String eventDetailShareFailed(String error);

  /// Quick action label for suggesting event photos
  ///
  /// In en, this message translates to:
  /// **'Suggest photo'**
  String get eventDetailQuickActionSuggestPhoto;

  /// Quick action label for suggesting event edits
  ///
  /// In en, this message translates to:
  /// **'Suggest an edit'**
  String get eventDetailQuickActionSuggestEdit;

  /// Shown when event suggestion cannot open
  ///
  /// In en, this message translates to:
  /// **'Unable to suggest changes for this event right now.'**
  String get eventDetailUnableSuggestNow;

  /// Shown when trying to suggest on duplicate events
  ///
  /// In en, this message translates to:
  /// **'Cannot suggest changes for duplicate events.'**
  String get eventDetailCannotSuggestForDuplicate;

  /// Shown when trying to suggest on external events
  ///
  /// In en, this message translates to:
  /// **'Cannot suggest changes for externally sourced events. Create a native event first.'**
  String get eventDetailCannotSuggestForExternal;

  /// Success message after submitting event photo suggestion
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your photo suggestion has been submitted for review.'**
  String get eventDetailThanksPhotoSuggestion;

  /// Success message after submitting event edit suggestion
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your edit suggestion has been submitted for review.'**
  String get eventDetailThanksEditSuggestion;

  /// Event detail menu: flag as duplicate
  ///
  /// In en, this message translates to:
  /// **'Flag as duplicate'**
  String get eventDetailMenuFlagDuplicate;

  /// Event detail menu subtitle when duplicate flag is available
  ///
  /// In en, this message translates to:
  /// **'This event is a duplicate'**
  String get eventDetailMenuFlagDuplicateSubtitleYes;

  /// Event detail menu subtitle when event is already a duplicate
  ///
  /// In en, this message translates to:
  /// **'Already marked as duplicate'**
  String get eventDetailMenuFlagDuplicateSubtitleNo;

  /// Dialog title for flagging an event as duplicate
  ///
  /// In en, this message translates to:
  /// **'Flag as duplicate'**
  String get eventDetailFlagDuplicateDialogTitle;

  /// Dialog intro for flagging an event as duplicate
  ///
  /// In en, this message translates to:
  /// **'This event appears to be a duplicate of another event. Select the original event below.'**
  String get eventDetailFlagDuplicateIntro;

  /// Dialog question for picking duplicate original event
  ///
  /// In en, this message translates to:
  /// **'Which event is this a duplicate of?'**
  String get eventDetailFlagDuplicateWhichQuestion;

  /// Header for permissive duplicate report date suggestions
  ///
  /// In en, this message translates to:
  /// **'Nearby events around these dates'**
  String get eventDetailFlagDuplicateSuggestionsHeader;

  /// Success message after submitting event duplicate suggestion
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your duplicate suggestion has been submitted for review.'**
  String get eventDetailThanksDuplicateSuggestion;

  /// Error when event duplicate flag cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Unable to flag this event as duplicate right now.'**
  String get eventDetailUnableFlagDuplicate;

  /// Validation when no original event selected for duplicate report
  ///
  /// In en, this message translates to:
  /// **'Please select the original event.'**
  String get eventDetailDuplicateReportSelectRequired;

  /// Chip label for duplicate event reports in moderator queue
  ///
  /// In en, this message translates to:
  /// **'Duplicate suggestion'**
  String get eventReportQueueDuplicateSuggestion;

  /// Approve button for duplicate event reports
  ///
  /// In en, this message translates to:
  /// **'Approve duplicate link'**
  String get eventReportQueueApproveDuplicate;

  /// Link to user-suggested original event in moderator queue
  ///
  /// In en, this message translates to:
  /// **'Open suggested original event'**
  String get eventReportQueueOpenOriginalEvent;

  /// Hint when approving duplicate report with external suggested original
  ///
  /// In en, this message translates to:
  /// **'The user suggested an event from an external source. Pick the native parkour.spot event that should be the canonical original.'**
  String get eventDuplicateApprovalExternalOriginalHint;

  /// Prompt for moderator to select native original when approving duplicate report
  ///
  /// In en, this message translates to:
  /// **'Pick the native event to use as the canonical original.'**
  String get eventDuplicateApprovalPickNativeTitle;

  /// Dialog title for event photo suggestions
  ///
  /// In en, this message translates to:
  /// **'Suggest photos'**
  String get eventDetailSuggestPhotosTitle;

  /// Dialog intro for event photo suggestions
  ///
  /// In en, this message translates to:
  /// **'Upload photos for this event. Moderators will review your suggestion.'**
  String get eventDetailSuggestPhotosIntro;

  /// Validation when no photos selected for event photo suggestion
  ///
  /// In en, this message translates to:
  /// **'Please add at least one photo.'**
  String get eventDetailSuggestPhotosPickRequired;

  /// General failure message for event photo suggestion submit
  ///
  /// In en, this message translates to:
  /// **'Failed to submit photo suggestion. Please try again.'**
  String get eventDetailSuggestPhotosSubmitFailed;

  /// Error detail for event photo suggestion submit
  ///
  /// In en, this message translates to:
  /// **'Error submitting photo suggestion: {error}'**
  String eventDetailSuggestPhotosSubmitError(String error);

  /// Dialog title for event edit suggestions
  ///
  /// In en, this message translates to:
  /// **'Suggest an edit'**
  String get eventDetailSuggestEditTitle;

  /// Dialog intro for event edit suggestions
  ///
  /// In en, this message translates to:
  /// **'Propose updates to this event. Moderators will review your suggestion.'**
  String get eventDetailSuggestEditIntro;

  /// Validation when no edit fields changed
  ///
  /// In en, this message translates to:
  /// **'Please suggest at least one change.'**
  String get eventDetailSuggestEditNoChanges;

  /// General failure message for event edit suggestion submit
  ///
  /// In en, this message translates to:
  /// **'Failed to submit edit suggestion. Please try again.'**
  String get eventDetailSuggestEditSubmitFailed;

  /// Error detail for event edit suggestion submit
  ///
  /// In en, this message translates to:
  /// **'Error submitting edit suggestion: {error}'**
  String eventDetailSuggestEditSubmitError(String error);

  /// Dialog title for reviewing event photo/edit suggestions
  ///
  /// In en, this message translates to:
  /// **'Review event suggestion'**
  String get eventSuggestionApprovalTitle;

  /// Warning title when target event is from an external source
  ///
  /// In en, this message translates to:
  /// **'Cannot approve suggestion'**
  String get eventSuggestionCannotApproveExternalTitle;

  /// Warning body when target event is from an external source
  ///
  /// In en, this message translates to:
  /// **'The selected event is from an external source ({sourceName}). Suggestions can only be approved for native events.\n\nTo approve this suggestion, first create a native event from the event details menu.'**
  String eventSuggestionCannotApproveExternalBody(String sourceName);

  /// Warning title when target event is a duplicate
  ///
  /// In en, this message translates to:
  /// **'Cannot approve suggestion'**
  String get eventSuggestionCannotApproveDuplicateTitle;

  /// Warning body when target event is a duplicate
  ///
  /// In en, this message translates to:
  /// **'The selected event is a duplicate of another event. Suggestions can only be approved for the native original event.\n\nPlease select the original event below.'**
  String get eventSuggestionCannotApproveDuplicateBody;

  /// Label for target event selection in approval dialog
  ///
  /// In en, this message translates to:
  /// **'Target event'**
  String get eventSuggestionTargetEventLabel;

  /// Radio label for the reported event in approval dialog
  ///
  /// In en, this message translates to:
  /// **'Reported event: {title}'**
  String eventSuggestionCurrentEventLabel(String title);

  /// Radio label for the original event in approval dialog
  ///
  /// In en, this message translates to:
  /// **'Original event: {title}'**
  String eventSuggestionOriginalEventLabel(String title);

  /// Subtitle when reported event is a duplicate
  ///
  /// In en, this message translates to:
  /// **'The reported event (duplicate of {title})'**
  String eventSuggestionReportedEventDuplicateSubtitle(String title);

  /// Subtitle when reported event is from an external source
  ///
  /// In en, this message translates to:
  /// **'The reported event (from {sourceName})'**
  String eventSuggestionReportedEventExternalSubtitle(String sourceName);

  /// Default subtitle for reported event target option
  ///
  /// In en, this message translates to:
  /// **'The reported event'**
  String get eventSuggestionReportedEventSubtitle;

  /// Subtitle when original event is from an external source
  ///
  /// In en, this message translates to:
  /// **'The original event (from {sourceName})'**
  String eventSuggestionOriginalEventExternalSubtitle(String sourceName);

  /// Subtitle when original event is native and recommended
  ///
  /// In en, this message translates to:
  /// **'The original event (recommended)'**
  String get eventSuggestionOriginalEventRecommendedSubtitle;

  /// Label for optional moderator notes in event suggestion approval
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get eventSuggestionModeratorNotesLabel;

  /// Hint for optional moderator notes in event suggestion approval
  ///
  /// In en, this message translates to:
  /// **'Document why you approved or rejected this suggestion...'**
  String get eventSuggestionModeratorNotesHint;

  /// Confirm button in event suggestion approval dialog
  ///
  /// In en, this message translates to:
  /// **'Approve suggestion'**
  String get eventSuggestionApproveButton;

  /// Generic failure when event suggestion approval fails
  ///
  /// In en, this message translates to:
  /// **'Could not approve this event suggestion.'**
  String get eventSuggestionApprovalFailed;

  /// Success message after approving an event suggestion
  ///
  /// In en, this message translates to:
  /// **'Approved and applied to event {eventId}.'**
  String eventSuggestionApprovalSuccess(String eventId);

  /// Section title listing fields the user proposed changing on an event
  ///
  /// In en, this message translates to:
  /// **'Suggested changes'**
  String get eventSuggestionChangedFieldsTitle;

  /// Label when a user suggests removing the event location
  ///
  /// In en, this message translates to:
  /// **'Remove location'**
  String get eventSuggestionLocationRemoved;

  /// Count of spots proposed in an event edit suggestion
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No linked spots} =1{1 linked spot} other{{count} linked spots}}'**
  String eventSuggestionLinkedSpotsCount(int count);

  /// Legend label for the current location pin on moderator location review maps
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get locationReviewCurrentLabel;

  /// Legend label for the suggested location pin on moderator location review maps
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get locationReviewSuggestedLabel;

  /// Hint above the map when moderators review a location edit suggestion
  ///
  /// In en, this message translates to:
  /// **'Review the suggested location on the map below.'**
  String get locationSuggestionReviewHint;

  /// Moderator edit spot: YouTube links card title
  ///
  /// In en, this message translates to:
  /// **'YouTube links'**
  String get editSpotYoutubeSectionTitle;

  /// Moderator edit spot: add a YouTube video row
  ///
  /// In en, this message translates to:
  /// **'Add YouTube link'**
  String get editSpotYoutubeAddTooltip;

  /// Moderator edit spot: hint under YouTube links title
  ///
  /// In en, this message translates to:
  /// **'Enter YouTube video IDs or URLs (e.g., dQw4w9WgXcQ or https://www.youtube.com/watch?v=dQw4w9WgXcQ). Drag to reorder.'**
  String get editSpotYoutubeHint;

  /// Moderator edit spot: empty YouTube links list
  ///
  /// In en, this message translates to:
  /// **'No YouTube links added. Click the + button to add one.'**
  String get editSpotYoutubeEmpty;

  /// Moderator edit spot: labeled YouTube URL field
  ///
  /// In en, this message translates to:
  /// **'YouTube link {index}'**
  String editSpotYoutubeLinkLabel(int index);

  /// Moderator edit spot: YouTube field placeholder
  ///
  /// In en, this message translates to:
  /// **'Enter YouTube video ID or URL'**
  String get editSpotYoutubeLinkHint;

  /// Moderator edit spot: remove a YouTube video row
  ///
  /// In en, this message translates to:
  /// **'Remove YouTube link'**
  String get editSpotYoutubeRemoveTooltip;

  /// Moderator edit spot: drag handle for YouTube video order
  ///
  /// In en, this message translates to:
  /// **'Reorder YouTube link'**
  String get editSpotYoutubeReorderTooltip;

  /// Moderator edit spot: semantic label for video thumbnail preview
  ///
  /// In en, this message translates to:
  /// **'YouTube thumbnail'**
  String get editSpotYoutubeThumbnailSemanticLabel;

  /// Moderator edit-suggestion review: explains that accepting a YouTube suggestion adds both the video link and a spot photo thumbnail
  ///
  /// In en, this message translates to:
  /// **'Accepting adds the YouTube link to this spot and adds the video thumbnail to its photos.'**
  String get editSuggestionYoutubeEffectHint;

  /// Moderator edit-suggestion review: heading above newly suggested YouTube videos
  ///
  /// In en, this message translates to:
  /// **'Videos to add'**
  String get editSuggestionYoutubeToAddHeading;

  /// Moderator edit-suggestion review: heading above YouTube videos already linked on the spot
  ///
  /// In en, this message translates to:
  /// **'Already on this spot'**
  String get editSuggestionYoutubeExistingHeading;

  /// Moderator edit-suggestion review: per-video reminder of what accepting applies
  ///
  /// In en, this message translates to:
  /// **'Adds video link and spot thumbnail'**
  String get editSuggestionYoutubeOutcomes;

  /// Moderator edit-suggestion review: button/tooltip to open the suggested video
  ///
  /// In en, this message translates to:
  /// **'Open on YouTube'**
  String get editSuggestionYoutubeOpenLink;

  /// Audit log filter chip: spot source sync entries
  ///
  /// In en, this message translates to:
  /// **'Spot syncs'**
  String get auditLogCategorySpotSyncs;

  /// Audit log filter chip: event source sync entries
  ///
  /// In en, this message translates to:
  /// **'Event syncs'**
  String get auditLogCategoryEventSyncs;

  /// Audit log filter chip: moderator and admin actions
  ///
  /// In en, this message translates to:
  /// **'Moderator actions'**
  String get auditLogCategoryModeratorActions;

  /// Audit log filter chip: organic creates, event create, and spot-list activity
  ///
  /// In en, this message translates to:
  /// **'Community activity'**
  String get auditLogCategoryCommunityActivity;

  /// Audit log: extend the visible window further into the past
  ///
  /// In en, this message translates to:
  /// **'Load older'**
  String get auditLogLoadOlder;

  /// Audit log: extend the visible window toward now
  ///
  /// In en, this message translates to:
  /// **'Load newer'**
  String get auditLogLoadNewer;

  /// Audit log: window has data but category chips hide all rows
  ///
  /// In en, this message translates to:
  /// **'No entries match the selected filters'**
  String get auditLogEmptyFiltered;

  /// Audit log: open the durable syncRuns report for a sync entry
  ///
  /// In en, this message translates to:
  /// **'View sync run'**
  String get auditLogViewSyncRun;

  /// Splash screen: random community slogan
  ///
  /// In en, this message translates to:
  /// **'For those who start together and finish together'**
  String get splashSloganStartTogether;

  /// Splash screen: random stewardship slogan
  ///
  /// In en, this message translates to:
  /// **'For those who leave their spot better than they found it'**
  String get splashSloganLeaveSpotBetter;

  /// Splash screen: random slogan from être fort pour être utile
  ///
  /// In en, this message translates to:
  /// **'For those who are strong to be useful'**
  String get splashSloganStrongToBeUseful;

  /// Splash screen: random slogan from être et durer
  ///
  /// In en, this message translates to:
  /// **'For those who train to last'**
  String get splashSloganTrainToLast;

  /// Splash screen: random slogan inspired by Yamakasi strong body/spirit
  ///
  /// In en, this message translates to:
  /// **'For those who train a strong body and a strong mind'**
  String get splashSloganStrongBodyStrongMind;

  /// Splash screen: random obstacle-as-path slogan
  ///
  /// In en, this message translates to:
  /// **'For those who turn obstacles into paths'**
  String get splashSloganObstaclesIntoPaths;

  /// Button or row label that opens the privacy policy on about.parkour.spot
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalPrivacyPolicy;

  /// Link text inside legalSignInNotice; must appear verbatim in that sentence
  ///
  /// In en, this message translates to:
  /// **'privacy policy'**
  String get legalPrivacyPolicyLink;

  /// Sign-in and sign-up screen: notice under the buttons; {terms} is the tappable legalTermsOfUseLink and {policy} the tappable legalPrivacyPolicyLink
  ///
  /// In en, this message translates to:
  /// **'By continuing, you accept our {terms} and {policy}.'**
  String legalSignInNotice(String terms, String policy);

  /// Button or row label that opens the terms of use on about.parkour.spot
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTermsOfUse;

  /// Link text inside legalSignInNotice; must appear verbatim in that sentence
  ///
  /// In en, this message translates to:
  /// **'terms of use'**
  String get legalTermsOfUseLink;

  /// Account settings: subtitle of the terms of use row
  ///
  /// In en, this message translates to:
  /// **'The rules for using Parkour·Spot'**
  String get settingsTermsOfUseSubtitle;

  /// Account settings: card title for the terms, privacy and delete-account links
  ///
  /// In en, this message translates to:
  /// **'Terms, privacy and your data'**
  String get settingsPrivacyCardTitle;

  /// Account settings: subtitle of the privacy policy row
  ///
  /// In en, this message translates to:
  /// **'What we collect and who can see it'**
  String get settingsPrivacyPolicySubtitle;

  /// Account settings: row that starts deleting the account
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccountTitle;

  /// Account settings: subtitle of the delete account row
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and data'**
  String get settingsDeleteAccountSubtitle;

  /// ParkourScore card on an event, before it starts
  ///
  /// In en, this message translates to:
  /// **'Scores will be live on ParkourScore'**
  String get parkourScoreCardUpcoming;

  /// ParkourScore card on an event while it runs
  ///
  /// In en, this message translates to:
  /// **'See live scores on ParkourScore'**
  String get parkourScoreCardLive;

  /// ParkourScore card on an event after it ended
  ///
  /// In en, this message translates to:
  /// **'See results on ParkourScore'**
  String get parkourScoreCardFinished;

  /// Label on the ParkourScore or SUPA Takeover card while the event runs
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get parkourScoreLiveLabel;

  /// Link row for one of several ParkourScore competitions linked to an event
  ///
  /// In en, this message translates to:
  /// **'Competition {number}'**
  String parkourScoreCompetitionLabel(int number);

  /// SUPA Takeover card on an imported takeover, before it starts
  ///
  /// In en, this message translates to:
  /// **'Challenges will go live on SUPA Takeover'**
  String get supaTakeoverCardUpcoming;

  /// SUPA Takeover card while the takeover runs; count is the number of live challenges (0 when unknown)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{View the challenges live on SUPA Takeover} =1{View the challenge live on SUPA Takeover} other{View the {count} challenges live on SUPA Takeover}}'**
  String supaTakeoverCardLive(int count);

  /// SUPA Takeover card after the takeover ended; count is the number of challenges (0 when unknown)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{See the challenges on SUPA Takeover} =1{See the challenge on SUPA Takeover} other{See the {count} challenges on SUPA Takeover}}'**
  String supaTakeoverCardFinished(int count);

  /// Review-queue card button that opens duplicate resolution
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get eventClusterResolveAction;

  /// Title of the duplicate-event resolution screen
  ///
  /// In en, this message translates to:
  /// **'Resolve duplicates'**
  String get eventClusterTitle;

  /// Title of the editor opened from the resolution preview
  ///
  /// In en, this message translates to:
  /// **'Edit result'**
  String get eventClusterEditTitle;

  /// Save button in the resolution preview editor; it does not save yet
  ///
  /// In en, this message translates to:
  /// **'Use these changes'**
  String get eventClusterUseEdits;

  /// Heading above candidate events
  ///
  /// In en, this message translates to:
  /// **'Same event?'**
  String get eventClusterCandidatesHeading;

  /// Hint under candidate heading
  ///
  /// In en, this message translates to:
  /// **'Checked events become one event. Likely matches are already checked.'**
  String get eventClusterCandidatesHint;

  /// Heading for unlikely candidates
  ///
  /// In en, this message translates to:
  /// **'Other events around these dates'**
  String get eventClusterOtherEventsHeading;

  /// Shown when no candidates exist
  ///
  /// In en, this message translates to:
  /// **'No other events found around these dates. You can still edit the result below.'**
  String get eventClusterNoCandidates;

  /// Badge on the event the moderator came from
  ///
  /// In en, this message translates to:
  /// **'This event'**
  String get eventClusterThisEvent;

  /// Badge for an event authored on Parkour·Spot
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get eventClusterNativeBadge;

  /// Badge for a hidden event
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get eventClusterHiddenBadge;

  /// Badge for an event that has ended
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get eventClusterPastBadge;

  /// Match reason chip
  ///
  /// In en, this message translates to:
  /// **'Same start'**
  String get eventClusterReasonSameStart;

  /// Match reason chip
  ///
  /// In en, this message translates to:
  /// **'Overlapping dates'**
  String get eventClusterReasonOverlappingDates;

  /// Match reason chip
  ///
  /// In en, this message translates to:
  /// **'Same spot'**
  String get eventClusterReasonSameSpot;

  /// Match reason chip
  ///
  /// In en, this message translates to:
  /// **'Same spot list'**
  String get eventClusterReasonSameList;

  /// Match reason chip
  ///
  /// In en, this message translates to:
  /// **'Same website'**
  String get eventClusterReasonSameWebsite;

  /// Match reason chip
  ///
  /// In en, this message translates to:
  /// **'Same ParkourScore event'**
  String get eventClusterReasonSameParkourScore;

  /// Match reason chip
  ///
  /// In en, this message translates to:
  /// **'Similar title'**
  String get eventClusterReasonSimilarTitle;

  /// Distance between two events
  ///
  /// In en, this message translates to:
  /// **'{distance} km away'**
  String eventClusterDistanceKm(String distance);

  /// Distance between two events
  ///
  /// In en, this message translates to:
  /// **'{distance} m away'**
  String eventClusterDistanceM(String distance);

  /// Heading of the base-event choice when the cluster has several natives
  ///
  /// In en, this message translates to:
  /// **'Native event to keep'**
  String get eventClusterBaseHeading;

  /// Heading of the per-field value choices
  ///
  /// In en, this message translates to:
  /// **'Choose what to keep'**
  String get eventClusterFieldsHeading;

  /// Shown when preview edits lock the field choices
  ///
  /// In en, this message translates to:
  /// **'You edited the result, so these choices are locked. Discard your edits to change them.'**
  String get eventClusterFieldsLocked;

  /// Shown when every event has the same value
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only one value} =2{Both agree} other{All {count} agree}}'**
  String eventClusterAllAgree(int count);

  /// Shown in the photo choice when no event has photos
  ///
  /// In en, this message translates to:
  /// **'None of these events has photos'**
  String get eventClusterNoPhotos;

  /// Photo count of one event
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photos} =1{1 photo} other{{count} photos}}'**
  String eventClusterPhotoCount(int count);

  /// Where value when an event links spots without a known name
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 linked spot} other{{count} linked spots}}'**
  String eventClusterWhereSpots(int count);

  /// Where value for a named spot plus others
  ///
  /// In en, this message translates to:
  /// **'{name} and {count, plural, =1{1 more spot} other{{count} more spots}}'**
  String eventClusterWhereSpotsNamed(String name, int count);

  /// Where value when an event links spot lists without a known name
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot list} other{{count} spot lists}}'**
  String eventClusterWhereLists(int count);

  /// Heading of the resulting-event preview
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get eventClusterPreviewHeading;

  /// Button to edit the resulting event
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get eventClusterEdit;

  /// Button to drop edits to the resulting event
  ///
  /// In en, this message translates to:
  /// **'Discard edits'**
  String get eventClusterDiscardEdits;

  /// Badge on the preview after manual edits
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get eventClusterEditedBadge;

  /// Consequence summary
  ///
  /// In en, this message translates to:
  /// **'Updates the native event “{title}”.'**
  String eventClusterPlanUpdate(String title);

  /// Consequence summary
  ///
  /// In en, this message translates to:
  /// **'Creates a new native event.'**
  String get eventClusterPlanCreate;

  /// Consequence summary
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event becomes its duplicate and is marked reviewed.} other{{count} events become its duplicates and are marked reviewed.}}'**
  String eventClusterPlanDuplicates(int count);

  /// Consequence summary when nothing is merged or edited
  ///
  /// In en, this message translates to:
  /// **'Marks this event as reviewed. Nothing else changes.'**
  String get eventClusterPlanReviewOnly;

  /// Notification consequence
  ///
  /// In en, this message translates to:
  /// **'Nearby users will be notified.'**
  String get eventClusterNotifyYes;

  /// Notification consequence
  ///
  /// In en, this message translates to:
  /// **'Nearby users already heard about this event, so no new notification.'**
  String get eventClusterNotifyAlready;

  /// Notification consequence
  ///
  /// In en, this message translates to:
  /// **'No notification: past and hidden events are never announced.'**
  String get eventClusterNotifyNone;

  /// Apply button when nothing is merged or edited
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get eventClusterApplyReviewed;

  /// Apply button for a single edited import
  ///
  /// In en, this message translates to:
  /// **'Create native event'**
  String get eventClusterApplyCreate;

  /// Apply button when only the native changes
  ///
  /// In en, this message translates to:
  /// **'Update native event'**
  String get eventClusterApplyUpdate;

  /// Apply button when several events merge
  ///
  /// In en, this message translates to:
  /// **'Merge {count} events'**
  String eventClusterApplyMerge(int count);

  /// Apply button while saving
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get eventClusterApplying;

  /// Snackbar after creating the native event
  ///
  /// In en, this message translates to:
  /// **'Created “{title}”'**
  String eventClusterDoneCreated(String title);

  /// Snackbar after updating the native event
  ///
  /// In en, this message translates to:
  /// **'Updated “{title}”'**
  String eventClusterDoneUpdated(String title);

  /// Snackbar after marking reviewed
  ///
  /// In en, this message translates to:
  /// **'Marked “{title}” as reviewed'**
  String eventClusterDoneReviewed(String title);

  /// Error when the cluster changed under the moderator
  ///
  /// In en, this message translates to:
  /// **'These events changed since you opened this page. They have been reloaded; check your choices and try again.'**
  String get eventClusterStale;

  /// Error when the seed event can't be loaded
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this event. Go back and try again.'**
  String get eventClusterLoadError;

  /// Delete account dialog: title
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountDialogTitle;

  /// Delete account dialog: what gets deleted
  ///
  /// In en, this message translates to:
  /// **'We delete your profile, saved spots and lists, check-ins, planned sessions, settings and notifications.'**
  String get deleteAccountDialogDeleted;

  /// Delete account dialog: what stays on the map
  ///
  /// In en, this message translates to:
  /// **'Spots, photos, events, ratings and public lists you added stay on the map, without your name.'**
  String get deleteAccountDialogKept;

  /// Delete account dialog: warning
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get deleteAccountDialogIrreversible;

  /// Delete account dialog: link to the delete-account page on the About site
  ///
  /// In en, this message translates to:
  /// **'What\'s deleted and what stays'**
  String get deleteAccountMoreInfo;

  /// Delete account dialog: asks for the password to confirm
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm.'**
  String get deleteAccountPasswordPrompt;

  /// Delete account dialog: password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get deleteAccountPasswordLabel;

  /// Delete account dialog: Google accounts confirm by signing in again
  ///
  /// In en, this message translates to:
  /// **'To confirm, you\'ll log in with Google again.'**
  String get deleteAccountGooglePrompt;

  /// Delete account dialog: accounts with Sign in with Apple confirm by signing in with Apple again; their Apple tokens are then revoked
  ///
  /// In en, this message translates to:
  /// **'To confirm, you\'ll log in with Apple again. We also remove Parkour·Spot from the apps that use Sign in with Apple on your Apple ID.'**
  String get deleteAccountApplePrompt;

  /// Delete account dialog: destructive confirm button
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountConfirmButton;

  /// Delete account dialog: cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get deleteAccountCancel;

  /// Delete account dialog: the password was wrong
  ///
  /// In en, this message translates to:
  /// **'That password isn\'t right. Try again.'**
  String get deleteAccountWrongPassword;

  /// Delete account dialog: confirming the sign-in failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm it\'s you. Try again.'**
  String get deleteAccountReauthFailed;

  /// Delete account: admin accounts are refused
  ///
  /// In en, this message translates to:
  /// **'Admin accounts can\'t be deleted here. Ask another admin to remove your admin role first.'**
  String get deleteAccountAdminError;

  /// Delete account: the server wants a fresh sign-in and the app could not get one
  ///
  /// In en, this message translates to:
  /// **'Please log out, log in again and try once more.'**
  String get deleteAccountRecentLoginError;

  /// Delete account: something else went wrong
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Please try again.'**
  String get deleteAccountFailed;

  /// Delete account: shown while the account is being deleted
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get deleteAccountDeleting;

  /// Delete account: snackbar after the account was deleted
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountDone;

  /// Login screen: greeting above the login form
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get loginWelcomeBack;

  /// Login screen: greeting above the sign-up form
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get loginCreateAccountHeading;

  /// Login screen: shown in place of the greeting after signing up with an email that already has an account; the form switched to login
  ///
  /// In en, this message translates to:
  /// **'You already have an account with this email. Log in below, or continue with Google if you signed up that way.'**
  String get loginAccountExistsNotice;

  /// Sign-up form: checkbox to receive occasional emails such as the yearly review
  ///
  /// In en, this message translates to:
  /// **'Email me now and then, like my yearly review'**
  String get loginNewsletterTitle;

  /// Sign-up form: helper under the newsletter checkbox
  ///
  /// In en, this message translates to:
  /// **'No spam. You can change this any time in Settings.'**
  String get loginNewsletterSubtitle;

  /// Login screen: Sign in with Apple button
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get loginContinueWithApple;

  /// Login screen: Sign in with Google button
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginContinueWithGoogle;

  /// Login screen: Apple or Google button label while signing in
  ///
  /// In en, this message translates to:
  /// **'Logging in…'**
  String get loginSigningIn;

  /// Login screen: divider between the Apple/Google buttons and the email form
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get loginOr;

  /// Sign-up form: display name field label
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get loginDisplayNameLabel;

  /// Sign-up form: display name left empty
  ///
  /// In en, this message translates to:
  /// **'Please enter your display name'**
  String get loginDisplayNameRequired;

  /// Login screen: email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// Login screen: email left empty
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get loginEmailRequired;

  /// Login screen: email is not a valid address
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get loginEmailInvalid;

  /// Login screen: password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// Login screen: password left empty
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get loginPasswordRequired;

  /// Sign-up form: password shorter than the minimum
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {minLength} characters'**
  String loginPasswordTooShort(int minLength);

  /// Login screen: main button label while logging in or signing up
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get loginPleaseWait;

  /// Login screen: main button to log in
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginLogInButton;

  /// Sign-up form: main button to create the account
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get loginSignUpButton;

  /// Login screen: link to switch to the sign-up form
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account? Sign up'**
  String get loginSwitchToSignUp;

  /// Sign-up form: link to switch to the login form
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get loginSwitchToLogIn;

  /// Login screen: link that opens the reset password dialog
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// Reset password dialog: title
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get loginResetPasswordTitle;

  /// Reset password dialog: snackbar after sending; does not reveal whether the account exists
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent if the address exists.'**
  String get loginResetPasswordSent;

  /// Reset password dialog: sending failed
  ///
  /// In en, this message translates to:
  /// **'Could not send the reset email. Please try again.'**
  String get loginResetPasswordFailed;

  /// Reset password dialog: cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get loginCancel;

  /// Reset password dialog: send button
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get loginSend;

  /// Login screen: snackbar after logging in with email and password
  ///
  /// In en, this message translates to:
  /// **'Login successful!'**
  String get loginSuccess;

  /// Login screen: snackbar after signing in with Google
  ///
  /// In en, this message translates to:
  /// **'Logged in with Google successfully!'**
  String get loginGoogleSuccess;

  /// Login screen: Google sign-in failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t log in with Google. Please try again.'**
  String get loginGoogleFailed;

  /// Login screen: snackbar after signing in with Apple
  ///
  /// In en, this message translates to:
  /// **'Logged in with Apple successfully!'**
  String get loginAppleSuccess;

  /// Login screen: Apple sign-in failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t log in with Apple. Please try again.'**
  String get loginAppleFailed;

  /// Login screen: Apple sign-in found an account with the same email that uses another sign-in method
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Log in with Google or your email and password instead.'**
  String get loginAppleAccountExists;

  /// Login screen: tapped Log in while the email is still not verified
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Click the link in the email we sent you, then try again.'**
  String get loginNotVerifiedYet;

  /// Verification panel: title, shown after signing up until the email is verified
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get loginVerifyTitle;

  /// Verification panel: what to do; {email} is shown in bold
  ///
  /// In en, this message translates to:
  /// **'To verify your address, click the link in the email we sent to {email}. Then come back here.'**
  String loginVerifyBody(String email);

  /// Verification panel: next to a small spinner; the page continues by itself once verified
  ///
  /// In en, this message translates to:
  /// **'We continue automatically once you have verified, or log in below. No email? Check your spam folder.'**
  String get loginVerifyWaiting;

  /// Verification panel: button to send the verification email again
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get loginVerifyResend;

  /// Verification panel: resend button while waiting; {seconds} counts down
  ///
  /// In en, this message translates to:
  /// **'Resend email ({seconds}s)'**
  String loginVerifyResendCountdown(int seconds);

  /// Verification panel: signs out the unverified account and returns to the form, e.g. to fix a typo
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get loginVerifyUseDifferentEmail;

  /// Verification panel: snackbar once the email is verified, just before continuing
  ///
  /// In en, this message translates to:
  /// **'Email verified. Welcome to Parkour·Spot!'**
  String get loginVerifySuccess;

  /// Verification panel: resend tapped while no longer signed in
  ///
  /// In en, this message translates to:
  /// **'Log in below first, then we can send a new link.'**
  String get loginVerifyResendNeedsLogin;

  /// Verification panel: snackbar after resending the email
  ///
  /// In en, this message translates to:
  /// **'We sent a new link to {email}.'**
  String loginVerifyResent(String email);

  /// Verification panel: resending failed, often because of rate limits
  ///
  /// In en, this message translates to:
  /// **'Could not send the email. Wait a few minutes and try again.'**
  String get loginVerifyResendFailed;

  /// Login screen: email or password is wrong
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get loginErrorWrongCredentials;

  /// Login screen: Firebase rejected the email address
  ///
  /// In en, this message translates to:
  /// **'That email address does not look right. Check it and try again.'**
  String get loginErrorInvalidEmail;

  /// Sign-up form: Firebase rejected the password as too weak
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get loginErrorWeakPassword;

  /// Login screen: the account has been disabled
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get loginErrorUserDisabled;

  /// Login screen: rate limited after too many attempts
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get loginErrorTooManyRequests;

  /// Login screen: no network connection
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get loginErrorNetwork;

  /// Login screen: any other failure while logging in or signing up
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get loginErrorGeneric;

  /// Login screen: tooltip and screen reader label of the eye button while the password is hidden
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// Login screen: tooltip and screen reader label of the eye button while the password is shown
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// Delete account dialog: tooltip and screen reader label of the eye button while the password is hidden
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get deleteAccountShowPassword;

  /// Delete account dialog: tooltip and screen reader label of the eye button while the password is shown
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get deleteAccountHidePassword;

  /// Title of the list of unsubmitted spots and events
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get draftsTitle;

  /// Drafts screen, signed out
  ///
  /// In en, this message translates to:
  /// **'Log in to see your drafts'**
  String get draftsSignInPrompt;

  /// Drafts screen without drafts
  ///
  /// In en, this message translates to:
  /// **'No drafts'**
  String get draftsEmptyTitle;

  /// Drafts screen without drafts: explanation
  ///
  /// In en, this message translates to:
  /// **'Not ready to submit a spot or event? Save it as a draft and finish it here later. Only you can see your drafts.'**
  String get draftsEmptyDescription;

  /// Drafts screen: loading failed
  ///
  /// In en, this message translates to:
  /// **'Could not load your drafts.'**
  String get draftsLoadFailed;

  /// Name of a draft event without a title
  ///
  /// In en, this message translates to:
  /// **'Untitled event'**
  String get draftsUntitledEvent;

  /// Name of a draft spot without a name
  ///
  /// In en, this message translates to:
  /// **'Untitled spot'**
  String get draftsUntitledSpot;

  /// What a draft still needs; items is a comma-separated list like title, date and location
  ///
  /// In en, this message translates to:
  /// **'Still needed: {items}'**
  String draftsMissing(String items);

  /// Item in draftsMissing
  ///
  /// In en, this message translates to:
  /// **'title'**
  String get draftsMissingTitle;

  /// Item in draftsMissing, for a spot
  ///
  /// In en, this message translates to:
  /// **'name'**
  String get draftsMissingName;

  /// Item in draftsMissing
  ///
  /// In en, this message translates to:
  /// **'date'**
  String get draftsMissingDate;

  /// Item in draftsMissing
  ///
  /// In en, this message translates to:
  /// **'location'**
  String get draftsMissingLocation;

  /// Item in draftsMissing, for a spot
  ///
  /// In en, this message translates to:
  /// **'photo'**
  String get draftsMissingPhoto;

  /// Draft has everything it needs
  ///
  /// In en, this message translates to:
  /// **'Ready to submit'**
  String get draftsReady;

  /// Draft of an event in the past
  ///
  /// In en, this message translates to:
  /// **'The date has passed'**
  String get draftsDatePassed;

  /// Draft made by an app or assistant through the API
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String draftsCreatedBy(String name);

  /// Tooltip of the delete button on a draft
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get draftsDeleteTooltip;

  /// Delete draft dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete this draft?'**
  String get draftsDeleteTitle;

  /// Delete draft dialog text
  ///
  /// In en, this message translates to:
  /// **'Its photos are deleted too. This can\'t be undone.'**
  String get draftsDeleteMessage;

  /// Delete draft dialog button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get draftsDeleteConfirm;

  /// Deleting a draft failed
  ///
  /// In en, this message translates to:
  /// **'Could not delete the draft. Please try again.'**
  String get draftsDeleteFailed;

  /// Title of the event form when it shows a draft
  ///
  /// In en, this message translates to:
  /// **'Edit draft'**
  String get draftEditTitle;

  /// Opened a draft that was submitted or deleted
  ///
  /// In en, this message translates to:
  /// **'This draft no longer exists.'**
  String get draftNotFound;

  /// Opening a draft failed
  ///
  /// In en, this message translates to:
  /// **'Could not open the draft.'**
  String get draftLoadFailed;

  /// Button that saves the form as a draft
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get draftSaveButton;

  /// Save draft button while saving
  ///
  /// In en, this message translates to:
  /// **'Saving draft…'**
  String get draftSaving;

  /// Draft was saved
  ///
  /// In en, this message translates to:
  /// **'Draft saved. Only you can see it.'**
  String get draftSaved;

  /// Draft was saved without a connection
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device. It syncs when you\'re back online.'**
  String get draftSavedOffline;

  /// Saving a draft failed
  ///
  /// In en, this message translates to:
  /// **'Could not save the draft. Please try again.'**
  String get draftSaveFailed;

  /// The draft was saved but its photos were not
  ///
  /// In en, this message translates to:
  /// **'The draft is saved, but not all of its photos. Stay on this page and try again.'**
  String get draftPhotosSaveFailed;

  /// Dialog when leaving a form with unsaved changes
  ///
  /// In en, this message translates to:
  /// **'Save as a draft?'**
  String get draftLeaveTitle;

  /// Dialog when leaving a form with unsaved changes: text
  ///
  /// In en, this message translates to:
  /// **'You can finish it later. Only you can see your drafts.'**
  String get draftLeaveMessage;

  /// Dialog when leaving a form: stay
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get draftLeaveKeepEditing;

  /// Dialog when leaving a form: lose the changes
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get draftLeaveDiscard;

  /// Event form opened from a draft that has no date
  ///
  /// In en, this message translates to:
  /// **'Choose a date.'**
  String get addEventDateRequired;

  /// Link to the drafts list on the Add tab, shown only to people with drafts
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} draft} other{{count} drafts}}'**
  String draftsCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'nl',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'nl':
      return AppLocalizationsNl();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
