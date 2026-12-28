// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabAdd => 'Add';

  @override
  String get tabAccount => 'Account';

  @override
  String get profileSettingsTitle => 'Settings';

  @override
  String get profileSettingsSubtitle => 'Language and locations you care about';

  @override
  String get profileSettingsLanguageLabel => 'Language';

  @override
  String get profileSettingsLanguageDescription =>
      'Choose a language or follow your device settings.';

  @override
  String get profileLanguageSystemDefault =>
      'Automatic (English if unsupported)';

  @override
  String get profileLoadErrorDefault => 'Failed to load profile.';

  @override
  String get profileRefreshPage => 'Refresh page';

  @override
  String get profileRetry => 'Retry';

  @override
  String get profileSignInTitle => 'Log in to access your account';

  @override
  String get profileSignInSubtitle =>
      'Log in to manage your spots and rate locations.';

  @override
  String get profileSignInButton => 'Log in';

  @override
  String get profileOrDivider => 'OR';

  @override
  String get profileCreateAccount => 'Create an account';

  @override
  String get profileDefaultDisplayName => 'User';

  @override
  String get profileViewEditSubtitle => 'View and edit your profile';

  @override
  String get accountSpotListsSubtitle =>
      'Want to visit, been to, spots you added, and lists you create or save';

  @override
  String get mySpotsTitle => 'My spots';

  @override
  String get myActivitiesTitle => 'My activities';

  @override
  String get accountMyActivitiesSubtitle =>
      'Events you\'re going to, planned sessions, and calendar sync';

  @override
  String get myActivitiesHubSignInPrompt =>
      'Log in to see your events and sessions';

  @override
  String get mySessionsTitle => 'My sessions';

  @override
  String get myEventsTitle => 'My events';

  @override
  String get accountMyEventsSubtitle =>
      'Events you\'re going to or interested in';

  @override
  String get eventInterestGoing => 'Going';

  @override
  String get eventInterestInterested => 'Interested';

  @override
  String get eventInterestAttended => 'Attended';

  @override
  String eventInterestGoingLabel(int count) {
    return 'Going ($count)';
  }

  @override
  String eventInterestInterestedLabel(int count) {
    return 'Interested ($count)';
  }

  @override
  String eventInterestAttendedLabel(int count) {
    return 'Attended ($count)';
  }

  @override
  String get eventInterestDisclaimer =>
      'Not a registration — marks show publicly on this event.';

  @override
  String get eventInterestDisclaimerPast =>
      'Not a registration — just who marked they attended or were interested.';

  @override
  String get eventInterestPeopleTitle => 'Who\'s coming';

  @override
  String get eventInterestPeopleTitlePast => 'Who was there';

  @override
  String eventInterestPeopleSubtitle(int going, int interested) {
    return '$going going · $interested interested';
  }

  @override
  String eventInterestPeopleSubtitlePast(int going, int interested) {
    return '$going attended · $interested interested';
  }

  @override
  String eventInterestPeopleStripLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people · see who\'s coming',
      one: '1 person · see who\'s coming',
    );
    return '$_temp0';
  }

  @override
  String eventInterestPeopleStripLabelPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people · see who was there',
      one: '1 person · see who was there',
    );
    return '$_temp0';
  }

  @override
  String get eventInterestPeopleViewAll => 'View all';

  @override
  String get eventInterestPeopleEmpty => 'No one has marked interest yet.';

  @override
  String get eventInterestPeopleLoadError =>
      'Could not load who marked interest.';

  @override
  String get eventInterestUpdateFailed => 'Could not update your interest.';

  @override
  String get myEventsSignInPrompt =>
      'Log in to see events you\'re going to or interested in';

  @override
  String get myEventsEmptyTitle => 'No events yet';

  @override
  String get myEventsEmptyDescription =>
      'Open an event and tap Going or Interested. This is not a registration — it only shows on the event and in this list.';

  @override
  String get myEventsUpcomingTitle => 'Upcoming';

  @override
  String get myEventsPastTitle => 'Past';

  @override
  String get myEventsLoadFailed => 'Could not load your events.';

  @override
  String get myEventsCalendarTitle => 'Add to your calendar';

  @override
  String get myEventsCalendarDescription =>
      'Subscribe with a private link. Your Going and Interested events, check-ins, and planned sessions stay updated in your calendar app.';

  @override
  String get myEventsCalendarOpenMac => 'Add to Apple Calendar';

  @override
  String get myEventsCalendarOpenGoogle => 'Add to Google Calendar';

  @override
  String get myEventsCalendarOpenOutlook => 'Add to Outlook';

  @override
  String get myEventsCalendarCopyUrl => 'Copy URL';

  @override
  String get myEventsCalendarMacUnavailable =>
      'Adding to Apple Calendar works on a Mac or iPhone. Use Google Calendar, Outlook, or Copy URL here.';

  @override
  String get myEventsCalendarRegenerate => 'Regenerate link…';

  @override
  String get myEventsCalendarCopied => 'Calendar link copied';

  @override
  String get myEventsCalendarFailed =>
      'Could not get your calendar link. Try again.';

  @override
  String get myEventsCalendarRegenerateTitle => 'Regenerate calendar link?';

  @override
  String get myEventsCalendarRegenerateBody =>
      'Your previous calendar link will stop working. Calendars already subscribed will stop updating until you add the new link.';

  @override
  String get myEventsCalendarRegenerateConfirm => 'Regenerate link';

  @override
  String get spotListsHubSignInPrompt => 'Log in to view and manage your lists';

  @override
  String get spotListsHubCouldNotLoad =>
      'Could not load lists. Check your connection and try again.';

  @override
  String get spotListsHubAddedByYou => 'Added by you';

  @override
  String publicProfileAddedByUser(String name) {
    return 'Added by $name';
  }

  @override
  String get spotListsHubRatedByYou => 'Rated by you';

  @override
  String publicProfileRatedByUser(String name) {
    return 'Rated by $name';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationPushOpen => 'Open';

  @override
  String get notificationsSubtitle =>
      'New spots nearby, planned sessions, check-ins, and other updates for you';

  @override
  String get notificationsEmptyTitle => 'All quiet for now';

  @override
  String get notificationsEmptyBody =>
      'When someone adds a spot nearby, plans a session where you train, or checks in nearby, it’ll show up here.';

  @override
  String get notificationsLoadError =>
      'We couldn’t load your notifications. Check your connection and try again.';

  @override
  String get notificationsRetry => 'Try again';

  @override
  String get notificationsOpenFailedSnackbar =>
      'This notification couldn’t be opened. Please try again later.';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsMarkAllReadFailed =>
      'Couldn’t mark all as read. Try again.';

  @override
  String get notificationsMarkAsReadFailed =>
      'Couldn’t mark as read. Try again.';

  @override
  String get notificationsMarkAsUnreadFailed =>
      'Couldn’t mark as unread. Try again.';

  @override
  String get notificationsMarkAsUnreadHint => 'Long-press to mark as unread';

  @override
  String get notificationsMarkAsReadHint => 'Long-press to mark as read';

  @override
  String get notificationsShowAll => 'Show all';

  @override
  String get notificationsUnreadOnly => 'Unread only';

  @override
  String get notificationsEmptyFilteredTitle => 'You’re all caught up';

  @override
  String get notificationsEmptyFilteredBody =>
      'No unread notifications right now.';

  @override
  String get notificationsPushPromptEmptyHelper =>
      'Hear about nearby spots and check-ins even when you\'re not in the app.';

  @override
  String get notificationsPushPromptListTitle => 'Get alerts on this browser';

  @override
  String get notificationsPushPromptListTitleDevice =>
      'Get alerts on this device';

  @override
  String get notificationsPushPromptListBody =>
      'Hear about nearby activity even when you\'re not in the app.';

  @override
  String get notificationsPushPromptTurnOnEmpty =>
      'Turn on alerts for this browser';

  @override
  String get notificationsPushPromptTurnOnEmptyDevice =>
      'Turn on alerts for this device';

  @override
  String get notificationsPushPromptTurnOn => 'Turn on';

  @override
  String get notificationsPushPromptNotNow => 'Not now';

  @override
  String get notificationsPushPromptBlockedTitle =>
      'Push notifications are blocked in this browser';

  @override
  String get notificationsPushPromptBlockedTitleDevice =>
      'Push notifications are blocked on this device';

  @override
  String get notificationsPushPromptBlockedBody =>
      'Allow notifications for Parkour·Spot in your browser settings to get alerts when you\'re not in the app.';

  @override
  String get notificationsPushPromptBlockedBodyDevice =>
      'Allow notifications for Parkour·Spot in your device settings to get alerts when you\'re not in the app.';

  @override
  String get notificationsPushPromptEnabledSnackbar =>
      'Alerts are on for this browser.';

  @override
  String get notificationsPushPromptEnabledSnackbarDevice =>
      'Alerts are on for this device.';

  @override
  String get notificationsTimeUnknown => 'Recently';

  @override
  String notificationsOpenSemantic(String title) {
    return 'Open notification: $title';
  }

  @override
  String get notificationsActorSomeone => 'Someone';

  @override
  String get notificationsSpotUntitled => 'Untitled spot';

  @override
  String get notificationsEventUntitled => 'Untitled event';

  @override
  String get notificationsListUntitled => 'Untitled list';

  @override
  String notificationSpotListInviteTitle(String actorName, String listName) {
    return '$actorName invited you to $listName';
  }

  @override
  String get notificationSpotListInviteBody =>
      'Accept to get access, or decline to dismiss the invite.';

  @override
  String get notificationSpotListInviteBodyAccepted =>
      'You accepted this invite. Tap to open the list.';

  @override
  String get notificationSpotListInviteBodyDeclined =>
      'You declined this invite.';

  @override
  String get notificationSpotListInviteBodyRevoked =>
      'This invite is no longer available.';

  @override
  String get notificationSpotListInviteStatusAccepted => 'Accepted';

  @override
  String get notificationSpotListInviteStatusDeclined => 'Declined';

  @override
  String get notificationSpotListInviteStatusClosed => 'Closed';

  @override
  String notificationSpotListInviteAcceptedTitle(String actorName) {
    return '$actorName accepted your invite';
  }

  @override
  String notificationSpotListInviteAcceptedBody(String listName) {
    return 'They can now access $listName.';
  }

  @override
  String notificationNearbyNewSpotTitle(String spotName) {
    return 'New spot nearby: $spotName';
  }

  @override
  String notificationNearbyNewSpotBody(String actorName) {
    return '$actorName added a new parkour spot near one of your saved locations.';
  }

  @override
  String notificationNearbyCheckInTitle(String actorName, String spotName) {
    return '$actorName is training now at $spotName';
  }

  @override
  String get notificationNearbyCheckInBody =>
      'They’ve just checked in to this spot.';

  @override
  String notificationNearbyTrainingPlanTitle(
    String actorName,
    String spotName,
  ) {
    return '$actorName planned a session at $spotName';
  }

  @override
  String get notificationNearbyTrainingPlanBody =>
      'They shared a public planned session near one of your saved locations.';

  @override
  String notificationTrainingPlanCheckInReminderTitle(String spotName) {
    return 'Time to check in at $spotName';
  }

  @override
  String get notificationTrainingPlanCheckInReminderBody =>
      'Your planned session has started. Tap to check in.';

  @override
  String notificationNearbyNewEventTitle(String eventName) {
    return 'New event nearby: $eventName';
  }

  @override
  String get notificationNearbyNewEventBody =>
      'An event was added near one of your saved locations.';

  @override
  String get profileModeratorSectionTitle => 'Moderator';

  @override
  String get profileModeratorToolsTitle => 'Moderator tools';

  @override
  String get profileModeratorToolsSubtitle =>
      'Review and resolve incoming spot reports';

  @override
  String get profileAdminSectionTitle => 'Administrator';

  @override
  String get profileAdminToolsTitle => 'Admin tools';

  @override
  String get profileAdminToolsSubtitle =>
      'Manage sources and administrative tasks';

  @override
  String get profileSignOut => 'Log out';

  @override
  String get profileSignOutMessage => 'Are you sure you want to log out?';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileLocationAlertsTitle => 'Location alerts';

  @override
  String get profileNotificationSettingsTitle => 'Notification settings';

  @override
  String get profileNotificationSettingsThisDeviceGroupTitle => 'This device';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelper =>
      'Alerts stay on this browser. Other logged-in devices keep their own setting.';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelperDevice =>
      'Alerts stay on this device. Other logged-in devices keep their own setting.';

  @override
  String get profileNotificationSettingsEveryDeviceGroupTitle =>
      'On every device';

  @override
  String get profileNotificationSettingsEveryDeviceGroupHelper =>
      'These apply wherever you\'re logged in.';

  @override
  String get profilePushNotificationsThisDeviceTitle => 'Push notifications';

  @override
  String get profilePushNotificationsUnsupported =>
      'Push notifications are not supported on this browser.';

  @override
  String get profilePushNotificationsUnsupportedDevice =>
      'Push notifications are not supported on this device.';

  @override
  String get profilePushNotificationsLoading =>
      'Checking push notification status for this device...';

  @override
  String get profilePushNotificationsPermissionDenied =>
      'Push permission is blocked in your browser settings for this site.';

  @override
  String get profilePushNotificationsPermissionDeniedDevice =>
      'Push permission is blocked in your device settings for this app.';

  @override
  String get profilePushNotificationsPermissionNotDetermined =>
      'Turn this on to ask for permission and subscribe this browser.';

  @override
  String get profilePushNotificationsPermissionNotDeterminedDevice =>
      'Turn this on to ask for permission and subscribe this device.';

  @override
  String get profilePushNotificationsEnabled =>
      'This browser is subscribed and can receive push alerts.';

  @override
  String get profilePushNotificationsEnabledDevice =>
      'This device is subscribed and can receive push alerts.';

  @override
  String get profilePushNotificationsPermissionGrantedButOff =>
      'Permission is granted, but this browser is currently unsubscribed.';

  @override
  String get profilePushNotificationsPermissionGrantedButOffDevice =>
      'Permission is granted, but this device is currently unsubscribed.';

  @override
  String get profilePushNotificationsUnknown =>
      'Push status is currently unavailable. Try again shortly.';

  @override
  String get profilePushNotificationsError =>
      'We couldn\'t update push notifications on this browser. Please try again.';

  @override
  String get profilePushNotificationsErrorDevice =>
      'We couldn\'t update push notifications on this device. Please try again.';

  @override
  String get profilePushNotificationsDisableTitle =>
      'Turn off push notifications?';

  @override
  String get profilePushNotificationsDisableMessage =>
      'You\'ll stop getting banners on this browser. In-app notifications will still appear.';

  @override
  String get profilePushNotificationsDisableMessageDevice =>
      'You\'ll stop getting banners on this device. In-app notifications will still appear.';

  @override
  String get profilePushNotificationsDisableConfirm => 'Turn off';

  @override
  String get profileLocationAlertsDescription =>
      'Control which locations are used for nearby alerts, including check-ins, new spots, planned sessions, and events.';

  @override
  String get profileLocationAlertsShareLastKnownTitle => 'Last known location';

  @override
  String get profileLocationAlertsShareLastKnownSubtitle =>
      'When this is on, this location is stored in the cloud for nearby alerts.';

  @override
  String get profileLocationAlertsShareLastKnownOnSubtitle =>
      'Turn off to stop storing this location in the cloud.';

  @override
  String profileLocationAlertsLastKnownActiveSubtitle(String details) {
    return '$details. Turn off to stop storing this location in the cloud.';
  }

  @override
  String get profileLocationAlertsLastKnownLabel => 'Last known location';

  @override
  String get profileLocationAlertsNotifyNewSpotsTitle =>
      'Notify me about new spots nearby';

  @override
  String get profileLocationAlertsNotifyNewSpotsSubtitle =>
      'Get a notification when someone adds a spot within the alert radius of an active saved place or your last known location.';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsTitle =>
      'Notify me about nearby check-ins';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsSubtitle =>
      'Get a notification when someone checks in at a spot within the alert radius of an active saved place or your last known location.';

  @override
  String get profileLocationAlertsNotifyTrainingPlansTitle =>
      'Notify me about nearby planned sessions';

  @override
  String get profileLocationAlertsNotifyTrainingPlansSubtitle =>
      'Get a notification when someone shares a public planned session at a spot within the alert radius of an active saved place or your last known location.';

  @override
  String get profileLocationAlertsNotifyEventsTitle =>
      'Notify me about nearby events';

  @override
  String get profileLocationAlertsNotifyEventsSubtitle =>
      'Get a notification when an event is added within the alert radius of an active saved place or your last known location.';

  @override
  String get profileTrainingPlanCheckInReminderTitle =>
      'Remind me to check in for planned sessions';

  @override
  String get profileTrainingPlanCheckInReminderSubtitle =>
      'Get a reminder when your planned session has started and you haven’t checked in at that spot yet.';

  @override
  String get profileNotificationSettingsEmailGroupTitle => 'Email';

  @override
  String profileNotificationSettingsEmailGroupHelper(String email) {
    return 'Sent to $email.';
  }

  @override
  String get profileEmailNewsletterTitle => 'Newsletter emails';

  @override
  String get profileEmailNewsletterSubtitle =>
      'Now and then, like your yearly review. No spam, and you can stop any time.';

  @override
  String get profileLocationAlertsSavedLocationsTitle =>
      'Locations of interest';

  @override
  String get profileLocationAlertsAddLocationButton => 'Add';

  @override
  String get profileLocationAlertsNoLocationsEnabledWarning =>
      'You won’t receive any location-based notifications until you turn on last known location or enable at least one saved place.';

  @override
  String get profileLocationAlertsEmptyState =>
      'No saved locations yet. Add places like Home or Work.';

  @override
  String get profileLocationAlertsDefaultLabel => 'Saved location';

  @override
  String get profileLocationAlertsDisableTooltip => 'Disable';

  @override
  String get profileLocationAlertsEnableTooltip => 'Enable';

  @override
  String get profileLocationAlertsEditTooltip => 'Edit';

  @override
  String get profileLocationAlertsDeleteTooltip => 'Delete';

  @override
  String get profileLocationAlertsDeleteTitle => 'Delete saved location?';

  @override
  String profileLocationAlertsDeleteMessage(String label) {
    return 'Are you sure you want to delete $label?';
  }

  @override
  String get profileLocationAlertsDeleteConfirmButton => 'Delete';

  @override
  String get profileLocationAlertsDialogAddTitle => 'Add location';

  @override
  String get profileLocationAlertsDialogEditTitle => 'Edit location';

  @override
  String get profileLocationAlertsDialogEditLastKnownTitle =>
      'Edit last known location';

  @override
  String get profileLocationAlertsLabelFieldLabel => 'Label';

  @override
  String get profileLocationAlertsLabelFieldPlaceholder => 'Home';

  @override
  String get profileLocationAlertsEnabledLabel => 'Enabled';

  @override
  String get profileLocationAlertsRadiusFieldLabel => 'Alert radius';

  @override
  String profileLocationAlertsRadiusOption(int km) {
    return '$km km';
  }

  @override
  String get profileLocationAlertsLabelRequired => 'Please enter a label';

  @override
  String get profileLocationAlertsLocationRequired =>
      'Please pick a location on the map';

  @override
  String get profileLocationAlertsSaveButton => 'Save';

  @override
  String get profileAboutIntro =>
      'Parkour·Spot is a community-driven app for discovering and sharing parkour and freerunning spots worldwide. We\'re making it simple to find quality locations—wherever you train.';

  @override
  String get profileAboutSite => 'More about Parkour·Spot';

  @override
  String get profileCouldNotOpenLink => 'Could not open link';

  @override
  String get profileViewSourceCode => 'View source code';

  @override
  String get profileContactUs => 'Contact us';

  @override
  String get entityNotFoundShrineRip => 'RIP';

  @override
  String get entityNotFoundShrineName => 'Vauxhall Maze';

  @override
  String get entityNotFoundShrineMeta => 'London · demolished 2015';

  @override
  String get entityNotFoundShrineAlt =>
      'Concrete ledges and walls of the former Vauxhall Maze spot in London, demolished in 2015.';

  @override
  String get entityNotFoundLede =>
      'That link isn’t on Parkour·Spot—or never was. Keep exploring from here.';

  @override
  String get entityNotFoundContactPrefix => 'If this looks wrong, ';

  @override
  String get entityNotFoundContactLink => 'contact us';

  @override
  String get entityNotFoundEventShrineRip => 'RIP';

  @override
  String get entityNotFoundEventShrineName => '4 The Love of Movement';

  @override
  String get entityNotFoundEventShrineMeta => '4TLOM · last held 2023';

  @override
  String get entityNotFoundEventShrineAlt =>
      'Thumbnail from 4 The Love of Movement, a parkour event last organized in 2023.';

  @override
  String get profileReportIssue => 'Report an issue';

  @override
  String get profileInstallBannerTitle => 'Install the Parkour·Spot app';

  @override
  String get profileInstallBannerSubtitle => 'Get the full app experience';

  @override
  String get profileInstallDialogTitle => 'Install Parkour·Spot';

  @override
  String profileInstallIntro(String device, String browser) {
    return 'To install Parkour·Spot on your $device, open this page in $browser and follow these steps:';
  }

  @override
  String get profileInstallDeviceIphone => 'iPhone';

  @override
  String get profileInstallDeviceAndroid => 'Android device';

  @override
  String get profileInstallIosStep1 =>
      'Tap the Share button at the bottom of the screen';

  @override
  String get profileInstallIosStep2 =>
      'Scroll down and tap \"Add to Home Screen\"';

  @override
  String get profileInstallIosStep3 => 'Tap \"Add\" in the top right corner';

  @override
  String get profileInstallIosStep4 =>
      'The app will appear on your home screen!';

  @override
  String get profileInstallAndroidStep1 =>
      'Tap the More menu (⋯) in the top right corner';

  @override
  String get profileInstallAndroidStep2 => 'Tap \"Add to home screen\"';

  @override
  String get profileInstallAndroidStep3 => 'Tap \"Install app\"';

  @override
  String get profileInstallAndroidStep4 =>
      'The app will appear on your home screen!';

  @override
  String get profileInstallGotIt => 'Got it';

  @override
  String get exploreMetaDefaultTitle => 'Parkour·Spot';

  @override
  String get exploreMetaDefaultDescription =>
      'Discover, map, and share the best parkour spots worldwide with community photos, ratings, and local tips for your next training session.';

  @override
  String exploreMetaTitleCityCountry(String city, String country) {
    return 'Best parkour spots in $city, $country';
  }

  @override
  String exploreMetaDescriptionCityCountry(String city, String country) {
    return 'Discover the best parkour spots in $city, $country. Find training locations, share your favorite spots, and connect with the parkour community.';
  }

  @override
  String exploreMetaTitleCountry(String country) {
    return 'Best parkour spots in $country';
  }

  @override
  String exploreMetaDescriptionCountry(String country) {
    return 'Discover the best parkour spots in $country. Find training locations, share your favorite spots, and connect with the parkour community.';
  }

  @override
  String get exploreAddSpotTitle => 'Add new spot';

  @override
  String get exploreAddSpotSubtitle =>
      'Share your favorite parkour spots with the community';

  @override
  String get exploreSignInToAddSpot => 'Log in to add spots and events';

  @override
  String get exploreSignInToAddSubtitle =>
      'Contribute new spots or submit event proposals for moderator review.';

  @override
  String get addHubHeading => 'What do you want to add?';

  @override
  String get addHubSubtitle => 'Share what you know with the community map.';

  @override
  String get addHubSpotTitle => 'Add new spot';

  @override
  String get addHubSpotDescription =>
      'Drop a pin, add photos, and put a new training spot on the map.';

  @override
  String get addHubSpotPublishBadge => 'Live on the map right away';

  @override
  String get addHubSpotButton => 'Add new spot';

  @override
  String get addHubEventTitle => 'Add new event';

  @override
  String get addHubEventDescription =>
      'Propose a jam, meetup, or session for others to find.';

  @override
  String get addHubEventModerationBadge => 'Reviewed by moderators';

  @override
  String get addHubEventButton => 'Add new event';

  @override
  String get addHubSignInTitle => 'Log in to contribute';

  @override
  String get addHubSignInSubtitle =>
      'Free account. Add spots to the map or propose events for the community.';

  @override
  String get exploreLoadingProfile => 'Loading your profile…';

  @override
  String get exploreSearchHint => 'Search location or spot…';

  @override
  String get explorePickerTitleLocation => 'Pick location';

  @override
  String get explorePickerTitleSpots => 'Choose spot';

  @override
  String get explorePickerTitleEvents => 'Choose event';

  @override
  String get explorePickerTitleSpotsAndEvents => 'Choose spot or event';

  @override
  String get explorePickerTitleEventWhere => 'Choose location or spots';

  @override
  String get explorePickerSearchHintEvents => 'Search location or event…';

  @override
  String get explorePickerSearchHintLocation => 'Search location…';

  @override
  String get explorePickerConfirmSelect => 'Select';

  @override
  String get explorePickerConfirmAdd => 'Add';

  @override
  String get explorePickerReplaceSpotsTitle => 'Use this location?';

  @override
  String explorePickerReplaceSpotsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This replaces $count selected spots.',
      one: 'This replaces the selected spot.',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerKeepSpots => 'Keep spots';

  @override
  String get explorePickerUseLocation => 'Use location';

  @override
  String get explorePickerReplaceLocationBody =>
      'This replaces the exact location.';

  @override
  String get explorePickerKeepLocation => 'Keep location';

  @override
  String get explorePickerUseSpotInstead => 'Add spot';

  @override
  String get explorePickerEventWhereHint =>
      'Select an exact location, or one or more spots.';

  @override
  String explorePickerEventWhereReplacesListHint(String name) {
    return 'Choosing a location or spots will replace $name.';
  }

  @override
  String explorePickerEventWhereListLinked(String name) {
    return 'Linked list: $name';
  }

  @override
  String get explorePickerEventWhereNone => 'Nothing selected yet.';

  @override
  String get explorePickerEventWherePin => 'Exact location set.';

  @override
  String explorePickerEventWhereSpots(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots selected',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerMultiSpotsHint =>
      'Tap spots on the map to add them. Confirm when done.';

  @override
  String explorePickerMultiSpotsSummary(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots selected',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerConfirmDone => 'Done';

  @override
  String get explorePickerAlreadyAdded => 'Added';

  @override
  String explorePickerDone(int count) {
    return 'Done ($count)';
  }

  @override
  String get explorePickerLoading => 'Loading map…';

  @override
  String get exploreFilterBy => 'Filter spots by';

  @override
  String get exploreFilterHasImages => 'Has photos';

  @override
  String get exploreFilterAmenities => 'Attributes';

  @override
  String get exploreFilterSources => 'Sources';

  @override
  String get exploreSpotPhotosTitle => 'Photos';

  @override
  String get exploreSpotAccessTitle => 'Access';

  @override
  String get exploreSpotFacilitiesTitle => 'Facilities';

  @override
  String get exploreFacilitiesMatchAllHint => 'Must have all selected';

  @override
  String get exploreAttributesMatchAnyHint => 'Match any selected';

  @override
  String get exploreGoodForSegment => 'Good for';

  @override
  String get exploreSpotFeaturesSegment => 'Features';

  @override
  String get exploreSpotSourceLabel => 'Spot Source';

  @override
  String get exploreSourcesLoadError => 'Failed to load sources';

  @override
  String get exploreAllSources => 'All Sources';

  @override
  String get exploreParkourSpotNative => 'Parkour·Spot (Native)';

  @override
  String get exploreAllFolders => 'All Folders';

  @override
  String exploreLocationError(String error) {
    return 'Error getting location: $error';
  }

  @override
  String get exploreCloseTooltip => 'Close';

  @override
  String get exploreClearSearchTooltip => 'Clear';

  @override
  String get exploreFiltersTooltip => 'Filters';

  @override
  String get exploreFindingLocation => 'Finding location...';

  @override
  String get exploreAddSpotHereTitle => 'Add spot at this location?';

  @override
  String exploreMapRankedTotalBar(int total) {
    return '$total spots';
  }

  @override
  String exploreMapSpotsFoundLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots found',
      one: '1 spot found',
    );
    return '$_temp0';
  }

  @override
  String exploreMapBestShownParenthetical(int count) {
    return ' ($count best shown)';
  }

  @override
  String get spotCardUpcomingEventBadge => 'Event';

  @override
  String get exploreNoSpotsSearch => 'No spots found';

  @override
  String get exploreNoSpotsArea => 'No spots in this area';

  @override
  String get exploreNoSpotsFiltersHint =>
      'Filters may be hiding spots. Clear them to see more.';

  @override
  String get exploreNoSpotsMapHint => 'Move the map to explore different areas';

  @override
  String get exploreNoSpotsAddSuggestion =>
      'Missing a spot you expected? Add it for the community.';

  @override
  String get exploreRefreshMapTooltip => 'Refresh spots in current view';

  @override
  String get exploreSwitchToMap => 'Switch to Map';

  @override
  String get exploreSwitchToSatellite => 'Switch to Satellite';

  @override
  String get exploreLocationPermissionDenied => 'Location permission denied';

  @override
  String get exploreCenterOnMyLocation => 'Center on my location';

  @override
  String get mapResetOrientation => 'Reset map to north and flat';

  @override
  String get exploreFiltersDialogTitle => 'Filters';

  @override
  String get exploreClearFilters => 'Clear';

  @override
  String get exploreClearFiltersAction => 'Clear filters';

  @override
  String get exploreDoneFilters => 'Done';

  @override
  String exploreDoneFiltersWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done · $count spots',
      one: 'Done · 1 spot',
    );
    return '$_temp0';
  }

  @override
  String exploreSpotCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$_temp0';
  }

  @override
  String get exploreSpotsLoadingLabel => 'spots';

  @override
  String exploreCommunityCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String get exploreCommunityLoadingLabel => 'activities';

  @override
  String get exploreNoCommunityArea => 'No recent activity in this area';

  @override
  String get exploreNoCommunityAreaHint =>
      'Check in, plan a session or add a spot to get things going';

  @override
  String get exploreNoEventsAddSuggestion =>
      'Missing an event you expected? Add it for the community.';

  @override
  String get communityStreamFilterAll => 'All';

  @override
  String get communityStreamFilterEvents => 'Events';

  @override
  String get communityStreamFilterSessions => 'Sessions';

  @override
  String get communityStreamFilterContributions => 'Contributions';

  @override
  String get communityStreamFilterTooltip => 'Filter activities';

  @override
  String get communityStreamFilterEmptyEvents =>
      'No recent events in this area';

  @override
  String get communityStreamFilterEmptySessions =>
      'No recent sessions in this area';

  @override
  String get communityStreamFilterEmptyContributions =>
      'No recent contributions in this area';

  @override
  String get communityStreamFilterEmptyHint =>
      'Try another filter or pan the map';

  @override
  String get communityStreamLoadFailed => 'Could not load community activity';

  @override
  String get communityStreamRetry => 'Try again';

  @override
  String communityStreamShowEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count earlier activities',
      one: 'Show 1 earlier activity',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowEarlierGeneric => 'Show earlier activities';

  @override
  String communityStreamShowMoreUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count more upcoming',
      one: 'Show 1 more upcoming',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowMoreUpcomingGeneric => 'Show more upcoming';

  @override
  String communityStreamPastHistoryLimit(int days) {
    return 'Only activity from the last $days days is shown';
  }

  @override
  String get communityStreamNowDivider => 'now';

  @override
  String get communityStreamJumpToNow => 'Go to now';

  @override
  String get communityStreamAnonymousActor => 'Someone';

  @override
  String get communityStreamSpotFallback => 'Spot';

  @override
  String communityStreamSpotAdded(String name) {
    return '$name has added this new spot';
  }

  @override
  String communityStreamPhotoAdded(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new photos',
      one: 'a new photo',
    );
    return '$name has added $_temp0 to this spot';
  }

  @override
  String communityStreamCheckedIn(String name) {
    return '$name has checked in to this spot';
  }

  @override
  String communityStreamCheckedInUntil(String until) {
    return 'Here until $until';
  }

  @override
  String communityStreamPlanningToTrain(String name) {
    return '$name is planning a session at this spot';
  }

  @override
  String communityStreamSpotRated(String name) {
    return '$name rated this spot';
  }

  @override
  String get communityStreamEventHappeningNow => 'This event is happening now';

  @override
  String get communityStreamEventUpcoming => 'This event is coming up';

  @override
  String get communityStreamEventPast => 'This event has ended';

  @override
  String communityStreamEventGoing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are going',
      one: '1 person is going',
      zero: 'No one has marked they are going yet',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people attended',
      one: '1 person attended',
      zero: 'No one marked they attended',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interested',
      one: '1 interested',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventWereInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count were interested',
      one: '1 was interested',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamJustNow => 'just now';

  @override
  String communityStreamMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String communityStreamHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count min',
      one: 'in 1 min',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count hours',
      one: 'in 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get explorePwaBannerInstall => 'Install';

  @override
  String get addSpotPickImagesFailed =>
      'Failed to pick images. Please try again.';

  @override
  String get addSpotTakePhotoFailed =>
      'Failed to take photo. Please try again.';

  @override
  String get addSpotNeedPhoto => 'Please upload at least one photo of the spot';

  @override
  String get addSpotNeedLocation =>
      'Please wait for location to be determined or pick a location on the map';

  @override
  String addSpotCreateError(String error) {
    return 'Error creating spot: $error';
  }

  @override
  String get addSpotNameLabel => 'Spot name *';

  @override
  String get addSpotNameRequired => 'Please enter a spot name';

  @override
  String get addSpotDescriptionLabel => 'Description';

  @override
  String get addSpotDescriptionRequired => 'Please enter a description';

  @override
  String get addSpotDescriptionMinLength =>
      'Description must be at least 10 characters';

  @override
  String get addSpotCreating => 'Adding spot...';

  @override
  String get addSpotCreateButton => 'Add spot';

  @override
  String get addSpotLocationSectionTitle => 'Select spot location';

  @override
  String get addSpotGettingLocation => 'Getting your location...';

  @override
  String get addSpotLocationNotAvailable => 'Location not available';

  @override
  String get addSpotPickLocationHint => 'Pick location';

  @override
  String get addSpotImagesSectionTitle => 'Select spot images';

  @override
  String get addSpotGalleryButton => 'Gallery';

  @override
  String get addSpotCameraButton => 'Camera';

  @override
  String get addSpotGoodForTitle => 'Good for';

  @override
  String get addSpotGoodForSubtitle =>
      'What parkour skills can be practiced here?';

  @override
  String get addSpotFeaturesTitle => 'Spot features';

  @override
  String get addSpotFeaturesSubtitle =>
      'What physical features does this spot have?';

  @override
  String get addSpotAccessTitle => 'Spot access';

  @override
  String get addSpotAccessSubtitle => 'What is the access level for this spot?';

  @override
  String get addSpotFacilitiesFormTitle => 'Spot facilities';

  @override
  String get addSpotFacilitiesSubtitle =>
      'What amenities are available at this spot?';

  @override
  String get addSpotLongPressHintSkill => 'Long press any skill for more info';

  @override
  String get addSpotLongPressHintFeature =>
      'Long press any feature for more info';

  @override
  String get addSpotLongPressHintFacility =>
      'Long press any facility for more info';

  @override
  String get addSpotPickLocationAppBarTitle => 'Pick location';

  @override
  String get addSpotTipLongPressMobile =>
      'Tip: You can also add spots from the Explore map by long-pressing on any location.';

  @override
  String get addSpotTipRightClickDesktop =>
      'Tip: You can also add spots from the Explore map by right-clicking on any location.';

  @override
  String get addEventTipLongPressMobile =>
      'Tip: You can also add events from the Explore map by long-pressing on any location.';

  @override
  String get addEventTipRightClickDesktop =>
      'Tip: You can also add events from the Explore map by right-clicking on any location.';

  @override
  String get addSpotUseThisLocation => 'Use this location';

  @override
  String get addSpotDirectionsTooltip => 'Directions';

  @override
  String get addSpotGettingAddress => 'Getting address...';

  @override
  String get addEventTitle => 'Add new event';

  @override
  String get addEventTitleLabel => 'Event title *';

  @override
  String get addEventTitleRequired => 'Title is required.';

  @override
  String get addEventTitleTooLong => 'Title is too long.';

  @override
  String get addEventDescriptionLabel => 'Description';

  @override
  String get addEventDescriptionTooLong => 'Description is too long.';

  @override
  String get addEventWebsiteLabel => 'Website URL';

  @override
  String get addEventWebsiteHint => 'https://example.com';

  @override
  String get addEventPhotosSectionTitle => 'Select event images';

  @override
  String get addEventAllDay => 'All-day event';

  @override
  String get addEventTimezoneLabel => 'Timezone';

  @override
  String get addEventStartLabel => 'Start';

  @override
  String get addEventEndLabel => 'End';

  @override
  String get addEventEndNotSet => 'Not set';

  @override
  String get addEventClearEndTooltip => 'Clear end';

  @override
  String get addEventSchedulePickStartDate => 'Select start date';

  @override
  String get addEventSchedulePickStartTime => 'Select start time';

  @override
  String get addEventSchedulePickEndDateOptional => 'Select end date';

  @override
  String get addEventSchedulePickEndTimeOptional => 'Select end time';

  @override
  String get addEventScheduleSkipEnd => 'Skip';

  @override
  String get addEventScheduleLabel => 'Dates';

  @override
  String get addEventLinkingSectionTitle => 'Linking';

  @override
  String get addEventWhereSectionTitle => 'Select event location';

  @override
  String get addEventWhenSectionTitle => 'Select event schedule';

  @override
  String get addEventAddressNeedsResolve =>
      'Tap the search icon next to the address to confirm it, or pick a location on the map.';

  @override
  String get addEventLinkSpotButton => 'Link spot';

  @override
  String addEventLinkedSpotLabel(String name) {
    return 'Spot: $name';
  }

  @override
  String addEventLinkedSpotListLabel(String name) {
    return 'Spot list: $name';
  }

  @override
  String get addEventLocationNotSet => 'Location not set';

  @override
  String get addEventExactLocationSet => 'Map location set';

  @override
  String get addEventLocationSectionTitle => 'Location';

  @override
  String get addEventLocationSectionHint =>
      'Pick one: one or more spots, one or more spot lists, or a map location.';

  @override
  String get addEventWhereModeLocation => 'Map location';

  @override
  String get addEventWhereModeSpots => 'Spots';

  @override
  String get addEventWhereModeLists => 'Spot lists';

  @override
  String get addEventChooseOnMapHint => 'Choose on map';

  @override
  String get addEventChooseSpotsHint => 'Choose spots';

  @override
  String get addEventChooseListsHint => 'Choose spot lists';

  @override
  String get addEventSpotsNotSet => 'No spots linked';

  @override
  String get addEventListsNotSet => 'No spot list linked';

  @override
  String get addEventLinkListButton => 'Add spot list';

  @override
  String get addEventAddAnotherListButton => 'Add another list';

  @override
  String get addEventWhereSwitchTitle => 'Change location type?';

  @override
  String get addEventWhereSwitchConfirm => 'Change';

  @override
  String get addEventWhereSwitchClearsSpots =>
      'Your linked spots will be removed.';

  @override
  String get addEventWhereSwitchClearsLists =>
      'Your linked spot lists will be removed.';

  @override
  String get addEventWhereSwitchClearsLocation =>
      'Your map location will be removed.';

  @override
  String get addEventWhereReplacedSpots =>
      'Exact location replaced the linked spots.';

  @override
  String get addEventWhereReplacedLocation =>
      'Linked spots replaced the exact location.';

  @override
  String get addEventWhereReplacedWithList =>
      'Spot list replaced the previous location.';

  @override
  String addEventWhereReplacedListWithLocation(String name) {
    return 'Exact location replaced $name.';
  }

  @override
  String addEventWhereReplacedListWithSpots(String name) {
    return 'Linked spots replaced $name.';
  }

  @override
  String get addEventAddressLabel => 'Exact address';

  @override
  String get addEventAddressHint => 'Street, number, city';

  @override
  String get addEventUseAddressButton => 'Use address';

  @override
  String get addEventPickLocationButton => 'Pick on map';

  @override
  String get addEventClearAddressTooltip => 'Clear address';

  @override
  String get addEventAddressRequiredToResolve =>
      'Enter an address to search for.';

  @override
  String get addEventAddressNotFound =>
      'Could not find coordinates for this address.';

  @override
  String get addEventPickLocationHint => 'Pick a location on the map.';

  @override
  String get addEventClearLocationTooltip => 'Clear location';

  @override
  String get addEventPickLocationTooltip => 'Pick location';

  @override
  String addEventApproxCoordinates(String latitude, String longitude) {
    return 'Approx. $latitude, $longitude';
  }

  @override
  String get addEventSubmitting => 'Submitting...';

  @override
  String get addEventSubmitButton => 'Submit for review';

  @override
  String get addEventWebsiteInvalid =>
      'Website URL must be a valid http(s) URL.';

  @override
  String get addEventEndBeforeStart => 'End time cannot be before start time.';

  @override
  String get addEventNeedLocationOrLink => 'Location is required.';

  @override
  String addEventMaxPhotos(int count) {
    return 'At most $count photos allowed.';
  }

  @override
  String get addEventUploadPhotosFailed =>
      'Could not upload photos. Please try again.';

  @override
  String get addEventSubmitFailed => 'Could not submit event proposal.';

  @override
  String get addEventSubmitSuccess => 'Event submitted to the moderator queue.';

  @override
  String get noImagesYet => 'No images yet';

  @override
  String get spotCardNoDescription => 'No description yet';

  @override
  String get spotCardPartOfPrefix => 'Part of ';

  @override
  String get spotCardRemoveFromListTooltip => 'Remove from list';

  @override
  String get spotCardCopiedToClipboard => 'Spot copied to clipboard!';

  @override
  String spotCardShareFailed(String error) {
    return 'Failed to share spot: $error';
  }

  @override
  String get spotCardRemovedFromSource => 'Removed from source';

  @override
  String get spotCheckInUnnamedPerson => 'This person';

  @override
  String spotCheckInTooltipPublic(String name, String time) {
    return '$name is here now until $time';
  }

  @override
  String spotCheckInTooltipPrivate(String time) {
    return 'You\'re here now until $time — only you can see this check-in';
  }

  @override
  String spotTrainingPlanTooltipPublic(String name, String timeRange) {
    return '$name plans a session here $timeRange';
  }

  @override
  String spotTrainingPlanTooltipPrivate(String timeRange) {
    return 'You plan a session here $timeRange — only you can see this session';
  }

  @override
  String spotTrainingPlanTooltipPublicUntil(String name, String untilTime) {
    return '$name plans a session here until $untilTime';
  }

  @override
  String spotTrainingPlanTooltipPrivateUntil(String untilTime) {
    return 'You plan a session here until $untilTime — only you can see this session';
  }

  @override
  String get spotDetailRouteErrorLoading => 'Error loading spot';

  @override
  String get spotDetailRouteTryAgainLater => 'Please try again later';

  @override
  String get spotDetailRouteNotFound => 'Spot not found';

  @override
  String get spotDetailRouteGoToExplore => 'Go to Explore';

  @override
  String get spotDetailCheckInVerifyFailed => 'Could not verify your check-ins';

  @override
  String get spotDetailCheckInEndPreviousFailed =>
      'Could not end your previous check-in';

  @override
  String get spotDetailCheckInSuccess => 'You’re checked in';

  @override
  String get spotDetailCheckInFailed => 'Check-in failed';

  @override
  String get spotDetailCheckInRemoved => 'Check-in removed';

  @override
  String get spotDetailCheckInDeleteFailed => 'Could not delete check-in';

  @override
  String get spotDetailCheckInUpdated => 'Check-in updated';

  @override
  String get spotDetailCheckInUpdateFailed => 'Could not update check-in';

  @override
  String get spotDetailCheckInFabTooltipSignIn => 'Log in to check in';

  @override
  String get spotDetailCheckInFabTooltipEdit => 'Edit check-in';

  @override
  String get spotDetailCheckInFabTooltipCheckIn => 'Check in';

  @override
  String spotDetailSpotCreatedOnDateBy(String date) {
    return 'Spot created $date by ';
  }

  @override
  String get spotDetailSpotCreatedBy => 'Spot created by ';

  @override
  String get spotDetailUnknownSource => 'Unknown Source';

  @override
  String spotDetailSpotImportedOnDateFrom(String date) {
    return 'Spot imported $date from ';
  }

  @override
  String get spotDetailSpotImportedFrom => 'Spot imported from ';

  @override
  String get spotDetailFromFolder => ' from the folder ';

  @override
  String get spotDetailImprovedByAfterComma => ', improved by ';

  @override
  String get spotDetailImprovedByAfterAnd => ' and improved by ';

  @override
  String get spotDetailListJoinAnd => ' and ';

  @override
  String get spotDetailListJoinComma => ', ';

  @override
  String spotDetailLastUpdatedAfterCommaAnd(String date) {
    return ', and last updated $date.';
  }

  @override
  String spotDetailLastUpdatedAfterAnd(String date) {
    return ' and last updated $date.';
  }

  @override
  String get spotDetailDateToday => 'today';

  @override
  String get spotDetailDateYesterday => 'yesterday';

  @override
  String get communityDateTomorrow => 'tomorrow';

  @override
  String communityActivityTrainSameDay(
    String startTime,
    String endTime,
    String day,
  ) {
    return 'From $startTime until $endTime $day';
  }

  @override
  String communityActivityTrainSpan(
    String startTime,
    String startDay,
    String endTime,
    String endDay,
  ) {
    return 'From $startTime $startDay until $endTime $endDay';
  }

  @override
  String get communityShareSpotFallbackName => 'this spot';

  @override
  String communityShareCheckInNarrative(String spotName, String untilPhrase) {
    return 'I\'m now training at $spotName until about $untilPhrase';
  }

  @override
  String communityShareTrainingPlanNarrative(
    String spotName,
    String relativeDay,
    String startTime,
  ) {
    return 'I\'m planning a session at $spotName $relativeDay from $startTime';
  }

  @override
  String get communityActivityShareCopiedToClipboard =>
      'Message copied to clipboard!';

  @override
  String communityActivityShareFailed(String error) {
    return 'Failed to share: $error';
  }

  @override
  String spotDetailDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count weeks',
      one: 'in 1 week',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count months',
      one: 'in 1 month',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count years',
      one: 'in 1 year',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCopySpotFailed(String error) {
    return 'Failed to copy spot: $error';
  }

  @override
  String get spotDetailAddressCopiedToClipboard =>
      'Address copied to clipboard!';

  @override
  String get nameCopiedToClipboard => 'Name copied to clipboard!';

  @override
  String get copyToClipboardHint => 'Copy';

  @override
  String spotDetailCopyAddressFailed(String error) {
    return 'Failed to copy address: $error';
  }

  @override
  String spotDetailOpenMapsFailed(String error) {
    return 'Could not open maps app: $error';
  }

  @override
  String get spotDetailMoreActionsTooltip => 'More actions';

  @override
  String get spotDetailMenuLogin => 'Log in';

  @override
  String get spotDetailMenuLoginSubtitle => 'Log in to continue';

  @override
  String get spotDetailMenuFlagDuplicate => 'Flag as duplicate';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleYes =>
      'This spot is a duplicate';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleNo =>
      'Already marked as duplicate';

  @override
  String get spotDetailMenuSuggestPhoto => 'Suggest photo';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleYes =>
      'Submit photos for this spot';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleNo =>
      'Cannot suggest photos for duplicates';

  @override
  String get spotDetailMenuSuggestEdit => 'Suggest an edit';

  @override
  String get spotDetailMenuSuggestEditSubtitleYes =>
      'Propose changes to this spot';

  @override
  String get spotDetailMenuSuggestEditSubtitleNo =>
      'Cannot suggest edits for duplicates';

  @override
  String get spotDetailMenuReportSpot => 'Report spot';

  @override
  String get spotDetailMenuReportSpotSubtitle => 'Help us review this spot';

  @override
  String get spotDetailMenuEditSpot => 'Edit spot';

  @override
  String get spotDetailMenuEditSpotSubtitleNative => 'Create native spot first';

  @override
  String get spotDetailMenuEditSpotSubtitleMod => 'Moderator only';

  @override
  String get spotDetailMenuMarkDuplicate => 'Mark as duplicate';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleDup =>
      'Already marked as duplicate';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleMod => 'Moderator only';

  @override
  String get spotDetailMenuRemoveDuplicateStatus => 'Remove duplicate';

  @override
  String get spotDetailMenuRemoveDuplicateSubtitle =>
      'Restore original listing';

  @override
  String get spotDetailMenuCreateNative => 'Create native spot';

  @override
  String get spotDetailMenuCreateNativeSubtitle => 'Copy from external source';

  @override
  String get spotDetailMenuCreateEvent => 'Create event';

  @override
  String get spotDetailMenuCreateEventSubtitle => 'At this spot';

  @override
  String get spotDetailMenuHideSpot => 'Hide spot';

  @override
  String get spotDetailMenuHideSpotSubtitle => 'Hide from public view';

  @override
  String get spotDetailMenuUnhideSpot => 'Unhide spot';

  @override
  String get spotDetailMenuUnhideSpotSubtitle => 'Show in app again';

  @override
  String get spotDetailMenuDeleteSpot => 'Delete spot';

  @override
  String get spotDetailMenuDeleteSubtitleAdmin => 'Admin only';

  @override
  String get spotDetailMenuTriggerResize => 'Trigger image resize';

  @override
  String get spotDetailMenuTriggerResizeSubtitle =>
      'Create missing 1200×1200 versions';

  @override
  String get spotDetailMenuImageUrls => 'Image URLs overview';

  @override
  String get spotDetailMenuImageUrlsSubtitle =>
      'Original, resized, and API URLs';

  @override
  String adminImageUrlsDialogTitle(String entityLabel) {
    return 'Image URLs — $entityLabel';
  }

  @override
  String get adminImageUrlsEmpty => 'No images to show.';

  @override
  String adminImageUrlsImageIndex(int index, int total) {
    return 'Image $index of $total';
  }

  @override
  String get adminImageUrlsLabelFirestore => 'Firestore (original)';

  @override
  String get adminImageUrlsLabel1200x1200 => 'Expected 1200×1200';

  @override
  String get adminImageUrlsLabel1200x630 => 'Expected 1200×630';

  @override
  String get adminImageUrlsLabelActualDownload => 'Actual resized download URL';

  @override
  String get adminImageUrlsLabelSpotsApi => 'Spots API URL';

  @override
  String get adminImageUrlsStatusExists => 'Exists';

  @override
  String get adminImageUrlsStatusMissing => 'Missing';

  @override
  String get adminImageUrlsStatusNotApplicable =>
      'Not a resizable Firebase Storage image.';

  @override
  String get adminImageUrlsPreviewOriginal => 'Original';

  @override
  String get adminImageUrlsPreview1200 => '1200×1200';

  @override
  String get adminImageUrlsPreview630 => '1200×630';

  @override
  String get adminImageUrlsCopyRow => 'Copy URL';

  @override
  String get adminImageUrlsCopyAll => 'Copy all';

  @override
  String get adminImageUrlsCopiedToClipboard => 'Copied to clipboard';

  @override
  String get adminImageUrlsApiFootnote =>
      'The Spots API URL row shows the preferred 1200×1200 transform. At runtime the API falls back to 1200×630 or the original when 1200×1200 is missing.';

  @override
  String get adminImageUrlsEventApiFootnote =>
      'There is no events API. The Spots API URL row shows the same 1200×1200 transform used for spot imageUrls.';

  @override
  String get adminResizedImagesTitle => 'Resized images';

  @override
  String get adminResizedImagesAccessDenied => 'Administrator access required';

  @override
  String get adminResizedImagesRetry => 'Retry';

  @override
  String get adminResizedImagesRefresh => 'Refresh';

  @override
  String get adminResizedImagesLoading => 'Scanning Storage and Firestore…';

  @override
  String get adminResizedImagesTabNone => 'No resize';

  @override
  String get adminResizedImagesTabOnly630 => 'Only 1200×630';

  @override
  String get adminResizedImagesTabHas1200 => 'Has 1200×1200';

  @override
  String adminResizedImagesSummaryNone(int images, int entities) {
    return 'No resize: $images images · $entities spots/events';
  }

  @override
  String adminResizedImagesSummaryOnly630(int images, int entities) {
    return 'Only 1200×630: $images images · $entities spots/events';
  }

  @override
  String adminResizedImagesSummaryHas1200(int images, int entities) {
    return 'Has 1200×1200: $images images · $entities spots/events';
  }

  @override
  String adminResizedImagesBreakdownSpots(int images, int entities) {
    return 'Spots: $images images · $entities places';
  }

  @override
  String adminResizedImagesBreakdownEvents(int images, int entities) {
    return 'Events: $images images · $entities events';
  }

  @override
  String get adminResizedImagesEmptyNone =>
      'Every spot and event image has at least one resized version.';

  @override
  String get adminResizedImagesEmptyOnly630 =>
      'No images are stuck on 1200×630 only.';

  @override
  String get adminResizedImagesOkTitle => 'Images with 1200×1200';

  @override
  String get adminResizedImagesOkBody =>
      'Counts only — open a spot or event’s image URLs overview to inspect individual files.';

  @override
  String get adminResizedImagesKindSpot => 'Spot';

  @override
  String get adminResizedImagesKindEvent => 'Event';

  @override
  String adminResizedImagesMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images with no resized version',
      one: '1 image with no resized version',
    );
    return '$_temp0';
  }

  @override
  String adminResizedImagesOnly630Count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images with 1200×630 only',
      one: '1 image with 1200×630 only',
    );
    return '$_temp0';
  }

  @override
  String get adminResizedImagesViewSpot => 'View spot';

  @override
  String get adminResizedImagesViewEvent => 'View event';

  @override
  String get adminResizedImagesEditSpot => 'Edit spot';

  @override
  String adminResizedImagesAndMore(int count) {
    return '… and $count more';
  }

  @override
  String adminResizedImagesCheckFailed(String error) {
    return 'Failed to check: $error';
  }

  @override
  String get spotDetailExternalSourceCannotEdit =>
      'Spots from external sources cannot be edited. Please create a native spot first using “Mark as Duplicate” → “Create Native Spot”.';

  @override
  String get spotDetailOk => 'OK';

  @override
  String get spotDetailUnableEditNow => 'Unable to edit this spot right now.';

  @override
  String get spotDetailOnlyAdminsDelete =>
      'Only administrators can delete spots.';

  @override
  String get spotDetailResizeAllHaveVersions =>
      'All images already have 1200×1200 versions';

  @override
  String spotDetailResizeSummary(
    int triggered,
    int verified,
    String failedPart,
  ) {
    return 'Resize: $triggered triggered, $verified verified$failedPart';
  }

  @override
  String spotDetailResizeFailedPart(int failed) {
    return ', $failed failed';
  }

  @override
  String spotDetailResizeTriggerFailed(String error) {
    return 'Failed to trigger resize: $error';
  }

  @override
  String get spotDetailUnableFlagDuplicate =>
      'Unable to flag this spot as duplicate right now.';

  @override
  String get spotDetailThanksDuplicateReport =>
      'Thanks! Your duplicate report has been submitted.';

  @override
  String get spotDetailUnableSuggestPhotos =>
      'Unable to suggest photos for this spot right now.';

  @override
  String get spotDetailCannotSuggestPhotosDuplicate =>
      'Cannot suggest photos for duplicate spots.';

  @override
  String get spotDetailThanksPhotoSuggestion =>
      'Thanks! Your photo suggestion has been submitted for review.';

  @override
  String get spotDetailUnableSuggestEdits =>
      'Unable to suggest edits for this spot right now.';

  @override
  String get spotDetailCannotSuggestEditsDuplicate =>
      'Cannot suggest edits for duplicate spots.';

  @override
  String get spotDetailThanksEditSuggestion =>
      'Thanks! Your edit suggestion has been submitted for review.';

  @override
  String get spotDetailUnableReportNow =>
      'Unable to report this spot right now.';

  @override
  String get spotDetailThanksReportSubmitted =>
      'Thanks! Your report has been submitted.';

  @override
  String get spotDetailUnableAddToList =>
      'Unable to add this spot to a list right now.';

  @override
  String get spotDetailNoSpotListsAccess =>
      'You do not have access to spot lists.';

  @override
  String get spotDetailListCreatedAndAdded => 'List created and spot added!';

  @override
  String get spotDetailSpotAddedToList => 'Spot added to list!';

  @override
  String get spotDetailEditReportTooltip => 'Edit & report';

  @override
  String get spotDetailShareTooltip => 'Share';

  @override
  String get spotDetailQuickActionSave => 'Save';

  @override
  String get spotDetailQuickActionEdit => 'Edit';

  @override
  String get spotDetailQuickActionShare => 'Share';

  @override
  String get spotDetailQuickActionRate => 'Rate';

  @override
  String get spotDetailRatingTooltip => 'Community rating and your stars';

  @override
  String get spotDetailPresenceHereNow => 'Here now';

  @override
  String get spotDetailCommunitySectionTitle => 'Community';

  @override
  String get spotDetailCommunitySectionSubtitle =>
      'Check in or plan a session so others know when you’re here.';

  @override
  String get spotDetailCommunityNobodyHere =>
      'No one’s checked in yet. Check in to let others know you’re here.';

  @override
  String get spotDetailCommunityNobodyHereShort => 'No one’s here yet.';

  @override
  String get spotDetailCommunityNobodySocialShort =>
      'No one’s here or planning ahead yet.';

  @override
  String get spotDetailCommunityActivityLoadError =>
      'Could not load community activity.';

  @override
  String get spotDetailCommunityActivityEmpty => 'Nothing to show right now.';

  @override
  String get spotDetailCommunityViewAll => 'View all';

  @override
  String get spotDetailCommunityCheckInButton => 'Check in';

  @override
  String get spotDetailCommunityEditCheckInButton => 'Edit check-in';

  @override
  String get spotDetailCommunitySignInToCheckInButton => 'Log in to check in';

  @override
  String get spotDetailCommunityPlanningVisitButton => 'Plan a session';

  @override
  String get spotDetailCommunityPlanningVisitTooltip =>
      'Set when you’ll train here.';

  @override
  String get spotDetailCommunityCheckInButtonTooltip =>
      'Show others you’re here now.';

  @override
  String get spotDetailCommunityEditCheckInButtonTooltip =>
      'Update your check-in.';

  @override
  String get spotDetailCommunitySignInToCheckInButtonTooltip =>
      'Log in to check in here.';

  @override
  String get spotDetailCommunityPlanningToTrain => 'Planned sessions';

  @override
  String get spotDetailCommunityRecentlyTrained => 'Recently trained';

  @override
  String get spotDetailCommunityRecentTrainersTooltip =>
      'People who checked in here in the last 90 days';

  @override
  String spotDetailCommunityTrainingVolumeBoth(
    int peopleCount,
    int checkInCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount people',
      one: '1 person',
    );
    return '$_temp0 trained here $checkInCount times in the last 90 days';
  }

  @override
  String spotDetailCommunityTrainingVolumePeople(int peopleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount people trained here in the last 90 days',
      one: '1 person trained here in the last 90 days',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCommunityRecentLastTrained(String when) {
    return 'Last trained $when';
  }

  @override
  String get spotDetailCommunityNobodyPlanningShort =>
      'No planned sessions yet.';

  @override
  String get spotDetailCommunitySignInToPlanButton =>
      'Log in to plan a session';

  @override
  String get spotDetailCommunityEditTrainingPlanButton => 'Edit session';

  @override
  String get spotCheckInDialogTitle => 'Check in';

  @override
  String get spotCheckInDialogTitleEdit => 'Edit check-in';

  @override
  String get spotCheckInDialogIntroNew =>
      'Let others know you’re training here and roughly when you’ll finish.';

  @override
  String get spotCheckInDialogIntroEdit =>
      'Change your arrival and end times, who can see this check-in, and your note.';

  @override
  String get spotCheckInDialogSharePublic => 'Share publicly';

  @override
  String get spotCheckInDialogShareSub =>
      'Shows on this spot until that time, then stays in Activities.';

  @override
  String get spotCheckInDialogLabelArrived => 'Arrived';

  @override
  String get spotCheckInDialogLabelHereUntil => 'Here until';

  @override
  String get spotCheckInDialogLabelUntil => 'Until';

  @override
  String get spotCheckInDialogStillHere => 'Still here';

  @override
  String get spotCheckInDialogEndNow => 'End now';

  @override
  String get spotCheckInDialogCancel => 'Cancel';

  @override
  String get spotCheckInDialogSave => 'Save';

  @override
  String get spotCheckInDialogDelete => 'Delete';

  @override
  String get spotCheckInDialogConfirmDeleteTitle => 'Delete check-in?';

  @override
  String get spotCheckInDialogConfirmDeleteBody =>
      'Deletes this visit from your history. It doesn’t remove the spot from your Been to list.';

  @override
  String get spotCheckInDialogExtendBannerText =>
      'You have a recently expired check-in here.';

  @override
  String get spotCheckInDialogExtendInstead => 'Extend that check-in instead';

  @override
  String spotCheckInDialogActiveElsewhereAtNamed(String spotName) {
    return 'You’re currently checked in at $spotName. Checking in here will end that check-in.';
  }

  @override
  String get spotCheckInDialogActiveElsewhereUnnamed =>
      'You’re checked in at another spot. Checking in here will end that check-in.';

  @override
  String get spotCheckInDialogActiveElsewhereMultiple =>
      'You have active check-ins at other spots. Checking in here will end those check-ins.';

  @override
  String get spotCheckInDialogNudgeEarlier => '15 minutes earlier';

  @override
  String get spotCheckInDialogNudgeLater => '15 minutes later';

  @override
  String get spotCheckInDialogTrainingPlanConversionBanner =>
      'Saving replaces your planned session with this check-in. Your planned end time is pre-filled below.';

  @override
  String get spotDetailSessionNoteLabel => 'Note (optional)';

  @override
  String get spotDetailSessionNoteHint =>
      'e.g. skills or drills you’re working on';

  @override
  String get spotTrainingPlanDialogTitle => 'Plan a session here';

  @override
  String get spotTrainingPlanDialogTitleEdit => 'Edit session';

  @override
  String get spotTrainingPlanDialogCheckInCtaBody =>
      'Here now? Check in so others know you’ve arrived.';

  @override
  String get spotTrainingPlanDialogCheckInCtaBodyEarly =>
      'Here already? Check in so others know you’ve arrived.';

  @override
  String get spotTrainingPlanDialogCheckInCtaButton => 'Check in';

  @override
  String get spotTrainingPlanDialogBody => 'Choose start and end times.';

  @override
  String get spotTrainingPlanDialogSharePublic => 'Share publicly';

  @override
  String get spotTrainingPlanDialogShareSub =>
      'Shows on this spot and in Activities.';

  @override
  String get spotTrainingPlanDialogStartLabel => 'Starts';

  @override
  String get spotTrainingPlanDialogEndLabel => 'Ends';

  @override
  String get spotTrainingPlanDialogSave => 'Save';

  @override
  String get spotTrainingPlanDialogCancel => 'Cancel';

  @override
  String get spotTrainingPlanDialogDelete => 'Remove session';

  @override
  String get spotTrainingPlanDialogDeleteTitle => 'Remove this session?';

  @override
  String get spotTrainingPlanDialogDeleteBody =>
      'You can plan a new session anytime.';

  @override
  String get spotTrainingPlanValidationOrder =>
      'End time must be after start time.';

  @override
  String get spotTrainingPlanValidationMinDuration =>
      'Session must be at least 15 minutes.';

  @override
  String get spotTrainingPlanValidationMaxDuration =>
      'Session cannot be longer than 12 hours.';

  @override
  String get spotTrainingPlanValidationStartTooFar =>
      'Start time cannot be more than 30 days away.';

  @override
  String get spotTrainingPlanValidationEndNotFuture =>
      'End time must be in the future.';

  @override
  String get spotTrainingPlanValidationInvalid => 'Invalid time range.';

  @override
  String get spotDetailTrainingPlanSaved => 'Planned session saved';

  @override
  String get spotDetailTrainingPlanUpdated => 'Planned session updated';

  @override
  String get spotDetailTrainingPlanFailed => 'Could not save planned session';

  @override
  String get spotDetailTrainingPlanRemoved => 'Planned session removed';

  @override
  String get spotDetailTrainingPlanDeleteFailed =>
      'Could not remove planned session';

  @override
  String get spotTrainingPlanListDialogTitle => 'Planned sessions';

  @override
  String get spotTrainingPlanListDialogSubtitle =>
      'People who shared a public session for this spot.';

  @override
  String get spotTrainingPlanListDialogClose => 'Close';

  @override
  String get spotTrainingPlanListEmpty => 'No public sessions yet.';

  @override
  String get spotTrainingPlanListLoadError => 'Could not load planned sessions';

  @override
  String get spotTrainingPlanEditMine => 'Edit session';

  @override
  String get spotTrainingPlanJoin => 'Join';

  @override
  String get spotTrainingPlanOnlyYou => 'Only you';

  @override
  String get spotTrainingPlanUnnamedPerson => 'Someone';

  @override
  String spotTrainingPlanTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get spotDetailHiddenBanner =>
      'This spot is hidden from public view. It likely no longer exists or doesn’t meet our policies. It will not appear in search results or on the map.';

  @override
  String spotDetailSourceRemovedBanner(String source) {
    return 'This spot is no longer listed in $source. Details might be outdated, so double-check before visiting.';
  }

  @override
  String get spotDetailSourceRemovedUnknownSource => 'its original source';

  @override
  String get spotDetailSectionFeatures => 'Features';

  @override
  String get spotDetailSectionAccess => 'Access';

  @override
  String get spotDetailSectionFacilities => 'Facilities';

  @override
  String spotDetailJumpflixFetchFailed(String error) {
    return 'Jumpflix fetch failed: $error';
  }

  @override
  String get spotDetailBrandYoutube => 'YouTube';

  @override
  String get spotDetailBrandJumpflix => 'Jumpflix';

  @override
  String get spotDetailBrandAsSeenIn => 'As seen in';

  @override
  String get spotDetailLoading => 'Loading...';

  @override
  String get spotDetailLoadingYourRating => 'Loading your rating...';

  @override
  String get spotDetailRateThisSpot => 'Rate this spot';

  @override
  String get spotDetailHeaderNoRatingsYet => 'No ratings yet';

  @override
  String get spotDetailCouldNotLoadProfile => 'Couldn’t load your profile.';

  @override
  String get spotDetailRefreshPageToRate => 'Please refresh the page to rate.';

  @override
  String get spotDetailSignInToRateTitle => 'Log in to rate this spot';

  @override
  String get spotDetailSignInToRateSubtitle => 'Log in to leave a rating.';

  @override
  String get spotDetailSignInButton => 'Log in';

  @override
  String get spotDetailCreateAccountButton => 'Create an Account';

  @override
  String get spotDetailMapSwitchToMap => 'Switch to Map';

  @override
  String get spotDetailMapSwitchToSatellite => 'Switch to Satellite';

  @override
  String get spotDetailMapLocateOnMap => 'Locate on map';

  @override
  String get spotDetailDuplicateOf => 'Duplicate of';

  @override
  String get spotDetailOriginalSpotFallback => 'Original spot';

  @override
  String get spotDetailAlsoBasedOn => 'Also based on';

  @override
  String get imageSectionViewPhoto => 'View photo';

  @override
  String spotDetailGalleryPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get spotDetailSaveMenuTooltip => 'Save spot';

  @override
  String get spotDetailSaveMenuSignInTitle => 'Log in to save spots';

  @override
  String get spotDetailSaveMenuSignInBody =>
      'Add this spot to Want to visit, Been here, or your own lists. Log in or create a free account to get started.';

  @override
  String get spotDetailSaveMenuLogInOrCreate => 'Log in or create account';

  @override
  String get spotDetailSaveTooltipUpdating => 'Updating…';

  @override
  String get spotDetailSaveTooltipWantToVisit => 'Saved: Want to visit';

  @override
  String get spotDetailSaveTooltipBeenHere => 'Saved: Been here';

  @override
  String get spotDetailSaveTooltipGeneric => 'Save spot';

  @override
  String get spotDetailRemovedFromWantToVisit => 'Removed from Want to visit';

  @override
  String get spotDetailFailedToRemove => 'Failed to remove';

  @override
  String get spotDetailAddedToWantToVisit => 'Added to Want to visit';

  @override
  String get spotDetailFailedToAdd => 'Failed to add';

  @override
  String get spotDetailRemovedFromBeenHere => 'Removed from Been here';

  @override
  String get spotDetailAddedToBeenHere => 'Added to Been here';

  @override
  String get spotDetailWantToVisit => 'Want to visit';

  @override
  String get spotDetailBeenHere => 'Been here';

  @override
  String get spotDetailViewFullListTooltip => 'View full list';

  @override
  String get spotDetailAddToCustomList => 'Add to a list';

  @override
  String get spotDetailListNameEmpty => 'List name cannot be empty';

  @override
  String get spotDetailFailedAddToListGeneric => 'Failed to add spot to list';

  @override
  String get spotDetailFailedCreateList => 'Failed to create list';

  @override
  String get spotDetailFailedAddToSomeLists =>
      'Failed to add spot to some lists';

  @override
  String spotDetailAddToListTitle(String name) {
    return 'Add to $name';
  }

  @override
  String get spotDetailSelectSections => 'Choose a section';

  @override
  String spotDetailSectionEntryCount(int count) {
    return 'Section ($count spots)';
  }

  @override
  String get spotDetailAddToNewSection => 'Add to new section';

  @override
  String get spotDetailSectionNameOptional => 'Section name (optional)';

  @override
  String get spotDetailNoteOptional => 'Note (optional)';

  @override
  String get spotDetailSkip => 'Skip';

  @override
  String get spotDetailAdd => 'Add';

  @override
  String get spotDetailAddToListDialogTitle => 'Add to List';

  @override
  String get spotDetailAlreadyInLists => 'Already in these lists:';

  @override
  String get spotDetailNoListsYet =>
      'You don’t have any lists yet. Create one to get started!';

  @override
  String get spotDetailSelectListsPrompt => 'Choose a list';

  @override
  String get spotDetailCreateNewList => 'Create New List';

  @override
  String get spotDetailListNameLabel => 'List Name';

  @override
  String get spotDetailListNameHint => 'e.g., My Favorite Spots';

  @override
  String get spotDetailListDescriptionLabel => 'Description';

  @override
  String get spotDetailListDescriptionHint => 'Add a description for this list';

  @override
  String get spotDetailVisibilityLabel => 'Visibility';

  @override
  String get spotDetailCreateAndAdd => 'Create & Add';

  @override
  String get spotDetailReportDuplicateTitle => 'Report duplicate spot';

  @override
  String get spotDetailReportDuplicateIntro =>
      'Please select the spot this is a duplicate of.';

  @override
  String get spotDetailEmailInvalid => 'Enter a valid email address.';

  @override
  String get spotDetailEmailRequired => 'Please provide an email address.';

  @override
  String get spotDetailSubmitReport => 'Submit report';

  @override
  String get spotDetailReportThisSpotTitle => 'Report this spot';

  @override
  String spotDetailReportIntro(String name) {
    return 'Let us know what is wrong with $name. Moderators will review your report shortly.';
  }

  @override
  String get spotDetailReportWhatWrong => 'What is happening?';

  @override
  String get spotDetailReportCategoryLabel => 'Select a category';

  @override
  String get spotDetailReportCategoryHint => 'Choose a report category';

  @override
  String get spotDetailReportDescribeIssue => 'Describe the issue';

  @override
  String get spotDetailReportDescribeIssueHint =>
      'Tell us what does not match reality';

  @override
  String get spotDetailReportAdditionalDetails => 'Additional details';

  @override
  String get spotDetailReportAdditionalDetailsHint =>
      'Anything else we should know?';

  @override
  String get spotDetailReportEmailLabel => 'Email address';

  @override
  String get spotDetailReportEmailHelper =>
      'We will contact you only about this report.';

  @override
  String spotDetailReportReachOutAt(String email) {
    return 'We will reach out at $email if we need more info.';
  }

  @override
  String get spotDetailReportReachOutAccount =>
      'We will reach out using your account email if we need more info.';

  @override
  String get spotDetailReportCategoryOtherDescribe =>
      'Please describe the issue when selecting Other.';

  @override
  String get spotDetailReportCategoryRequired => 'Please select a category.';

  @override
  String get spotDetailReportSendFailed =>
      'Could not send your report. Please try again.';

  @override
  String get spotDetailReportCategoryClosed => 'Spot closed or removed';

  @override
  String get spotDetailReportCategoryInaccurate =>
      'Location or details seem wrong';

  @override
  String get spotDetailReportCategoryUnsafe => 'Unsafe conditions';

  @override
  String get spotDetailReportCategoryNotASpot => 'Not a spot';

  @override
  String get spotDetailReportCategoryOther => 'Other';

  @override
  String get spotDetailReportCategoryClosedDesc =>
      'The spot has been permanently closed, demolished, or removed and is no longer accessible. Please provide more details below.';

  @override
  String get spotDetailReportCategoryInaccurateDesc =>
      'Something about this spot looks wrong: the pin, name, description, or address may be incorrect. Use this when you are not sure what the correct information should be. Describe what seems off below. If you know what to change, use Suggest an edit from the spot menu instead.';

  @override
  String get spotDetailReportCategoryUnsafeDesc =>
      'The spot has become dangerous due to structural issues, environmental hazards, or other safety concerns. Please provide more details below on what is unsafe.';

  @override
  String get spotDetailReportCategoryNotASpotDesc =>
      'Only for objective issues like spam, spots in invalid locations (e.g., middle of the sea), private residences, entire cities, or other clearly invalid entries. For subjective opinions about spot quality, please use a rating instead. Please provide more details below on why this is not a spot.';

  @override
  String get spotDetailReportCategoryOtherDesc =>
      'Any other issue not covered by the categories above. Please describe the issue in the field below.';

  @override
  String get spotDetailMarkDuplicateTitle => 'Mark as Duplicate';

  @override
  String get spotDetailMarkDuplicateBody =>
      'Are you sure you want to mark this spot as a duplicate? This action can be reversed later.';

  @override
  String get spotDetailMarkDuplicateAddToOriginal =>
      'Select which items to add to the original spot:';

  @override
  String get spotDetailMarkDuplicatePhotos => 'Photos';

  @override
  String get spotDetailMarkDuplicateYoutube => 'YouTube links';

  @override
  String get spotDetailMarkDuplicateOverwrite =>
      'Select which items to overwrite in the original spot (if set):';

  @override
  String get spotDetailMarkDuplicateName => 'Name';

  @override
  String get spotDetailMarkDuplicateDescription => 'Description';

  @override
  String get spotDetailMarkDuplicateLocation => 'Location';

  @override
  String get spotDetailMarkDuplicateSpotAttributes => 'Spot attributes';

  @override
  String get spotDetailConfirm => 'Confirm';

  @override
  String get spotDetailPickImagesFailed =>
      'Failed to pick images. Please try again.';

  @override
  String get spotDetailSelectAtLeastOnePhoto =>
      'Please select at least one photo';

  @override
  String get spotDetailSuggestPhotosTitle => 'Suggest Photos';

  @override
  String get spotDetailSuggestPhotosIntro =>
      'Submit photos to be added to this spot. Photos will be reviewed by moderators before being added.';

  @override
  String get spotDetailSelectPhotos => 'Select Photos';

  @override
  String get spotDetailPickPhotos => 'Pick Photos';

  @override
  String get spotDetailAdditionalDetailsOptional =>
      'Additional Details (Optional)';

  @override
  String get spotDetailAdditionalDetailsHint =>
      'Add any additional information about these photos...';

  @override
  String get spotDetailSuggestPhotosEmailHelper =>
      'We will contact you only about this suggestion.';

  @override
  String get spotDetailSuggestPhotosSubmitFailed =>
      'Failed to submit photo suggestion. Please try again.';

  @override
  String spotDetailSuggestPhotosSubmitError(String error) {
    return 'Error submitting photo suggestion: $error';
  }

  @override
  String get spotDetailSuggestEditTitle => 'Suggest an Edit';

  @override
  String get spotDetailSuggestEditIntro =>
      'Propose changes to this spot. Moderators will review your suggestions.';

  @override
  String get spotDetailSuggestEditSuggestChange =>
      'Please suggest at least one change.';

  @override
  String get spotDetailSuggestEditSubmitFailed =>
      'Failed to submit edit suggestion. Please try again.';

  @override
  String spotDetailSuggestEditSubmitError(String error) {
    return 'Error submitting edit suggestion: $error';
  }

  @override
  String get spotDetailGeocoding => 'Geocoding...';

  @override
  String get spotDetailChangeLocationPicked => 'Change location (picked)';

  @override
  String get spotDetailPickLocationOnMap => 'Pick different location on map';

  @override
  String get spotDetailFieldTitle => 'Title';

  @override
  String get spotDetailFieldTitleHint => 'Spot title';

  @override
  String get spotDetailFieldDescription => 'Description';

  @override
  String get spotDetailFieldDescriptionHint => 'Spot description';

  @override
  String get spotDetailFieldSpotAttributes => 'Spot attributes';

  @override
  String get spotDetailSuggestEditEmailHelper =>
      'We will contact you only about this suggestion.';

  @override
  String get spotDetailSuggestEditYoutubeHint =>
      'Suggest one or more YouTube videos to add to this spot. Enter video IDs or URLs (e.g., dQw4w9WgXcQ or https://www.youtube.com/watch?v=dQw4w9WgXcQ). Drag to reorder.';

  @override
  String get spotDetailMustBeLoggedInToRate =>
      'You must be logged in to rate spots';

  @override
  String spotDetailRatingSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rating $count stars submitted!',
      one: 'Rating 1 star submitted!',
    );
    return '$_temp0';
  }

  @override
  String get spotDetailRatingSubmitFailed =>
      'Failed to submit rating. Please try again.';

  @override
  String get spotDetailRatingCleared => 'Rating removed';

  @override
  String get spotDetailRatingClearFailed =>
      'Failed to remove rating. Please try again.';

  @override
  String get spotDetailRatingPublicDisclosure =>
      'Ratings are public on this spot and may appear in nearby activity.';

  @override
  String get spotDetailClearRating => 'Clear rating';

  @override
  String get spotDetailCurrentRatings => 'Who rated';

  @override
  String get spotDetailRemoveRaterRating => 'Remove rating';

  @override
  String get spotDetailRemoveRaterRatingTitle => 'Remove this rating?';

  @override
  String spotDetailRemoveRaterRatingMessage(String name, String score) {
    return 'This removes $name\'s rating ($score ★) from this spot and updates its average rating. This can\'t be undone.';
  }

  @override
  String get spotDetailRemoveRaterRatingConfirm => 'Remove';

  @override
  String get spotDetailRemoveRaterRatingCancel => 'Cancel';

  @override
  String get communityAdminRemoveCheckIn => 'Remove check-in';

  @override
  String get communityAdminRemoveCheckInTitle => 'Remove this check-in?';

  @override
  String communityAdminRemoveCheckInMessage(String name) {
    return 'This removes $name\'s check-in from this spot. This can\'t be undone.';
  }

  @override
  String get communityAdminRemoveTrainingPlan => 'Remove planned session';

  @override
  String get communityAdminRemoveTrainingPlanTitle =>
      'Remove this planned session?';

  @override
  String communityAdminRemoveTrainingPlanMessage(String name) {
    return 'This removes $name\'s planned session from this spot. This can\'t be undone.';
  }

  @override
  String get communityAdminRemoveConfirm => 'Remove';

  @override
  String get communityAdminRemoveCancel => 'Cancel';

  @override
  String get communityAdminRemoveRecentTrainer => 'Remove recent check-ins';

  @override
  String get communityAdminRemoveRecentTrainerTitle =>
      'Remove recent check-ins?';

  @override
  String communityAdminRemoveRecentTrainerMessage(
    int count,
    String name,
    int days,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This removes $name\'s $count check-ins at this spot from the last $days days. This can\'t be undone.',
      one:
          'This removes $name\'s check-in at this spot from the last $days days. This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String communityAdminRemoveRecentTrainerDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins removed',
      one: 'Check-in removed',
    );
    return '$_temp0';
  }

  @override
  String get communityAdminRemoveRecentTrainerNothing =>
      'No public check-ins left to remove';

  @override
  String get eventInterestAdminRemove => 'Remove from the list';

  @override
  String get eventInterestAdminRemoveTitle => 'Remove this person?';

  @override
  String eventInterestAdminRemoveMessage(String name, String status) {
    return 'This removes $name ($status) from this event\'s list. This can\'t be undone.';
  }

  @override
  String get eventInterestAdminRemoved => 'Removed from the list';

  @override
  String get eventInterestAdminRemoveFailed =>
      'Could not remove them from the list';

  @override
  String spotDetailRatingSubmitError(String error) {
    return 'Error submitting rating: $error';
  }

  @override
  String get spotDetailNotExternalSource =>
      'This spot is not from an external source.';

  @override
  String get spotDetailMustBeLoggedInCreateNative =>
      'You must be logged in to create a native spot.';

  @override
  String get spotDetailCreateNativeDialogTitle => 'Create Native Spot';

  @override
  String get spotDetailCreateNativeDialogBody =>
      'This will create a new native spot based on this spot and mark the current spot as a duplicate of it. All spot data (name, description, location, photos, YouTube links, and attributes) will be copied to the new native spot.\n\nNote: Admins can remove spots and duplicate links can be removed if needed.';

  @override
  String get spotDetailCreateButton => 'Create';

  @override
  String get spotDetailUnableCreateNativeNow =>
      'Unable to create native spot right now.';

  @override
  String get spotDetailFailedCreateNativeSpot => 'Failed to create native spot';

  @override
  String get spotDetailNativeCreatedDuplicateMarked =>
      'Native spot created and current spot marked as duplicate.';

  @override
  String get spotDetailFailedMarkDuplicateGeneric =>
      'Failed to mark spot as duplicate';

  @override
  String spotDetailErrorCreatingNativeSpot(String error) {
    return 'Error creating native spot: $error';
  }

  @override
  String get spotDetailUnableMarkDuplicateNow =>
      'Unable to mark this spot as duplicate right now.';

  @override
  String get spotDetailAlreadyMarkedDuplicate =>
      'This spot is already marked as a duplicate.';

  @override
  String get spotDetailSpotMarkedDuplicateSuccess =>
      'Spot marked as duplicate.';

  @override
  String spotDetailErrorMarkingDuplicateSpot(String error) {
    return 'Error marking spot as duplicate: $error';
  }

  @override
  String get spotDetailModeratorsOnlyHideUnhide =>
      'Only moderators can hide/unhide spots.';

  @override
  String get spotDetailHideSpotTitle => 'Hide Spot';

  @override
  String get spotDetailUnhideSpotTitle => 'Unhide Spot';

  @override
  String get spotDetailHideSpotMessage =>
      'This will hide the spot from public view. Hidden spots will not appear in search results or on the map, but the spot data will be preserved and can be unhidden later.';

  @override
  String get spotDetailUnhideSpotMessage =>
      'This will restore the spot to public view. The spot will appear in search results and on the map again.';

  @override
  String get spotDetailActionHide => 'Hide';

  @override
  String get spotDetailActionUnhide => 'Unhide';

  @override
  String get spotDetailUnableHideUnhideNow =>
      'Unable to hide/unhide this spot right now.';

  @override
  String get spotDetailSpotHiddenSuccess => 'Spot hidden successfully.';

  @override
  String get spotDetailSpotUnhiddenSuccess => 'Spot unhidden successfully.';

  @override
  String get spotDetailFailedHideSpot => 'Failed to hide spot';

  @override
  String get spotDetailFailedUnhideSpot => 'Failed to unhide spot';

  @override
  String spotDetailErrorHidingSpot(String error) {
    return 'Error hiding spot: $error';
  }

  @override
  String spotDetailErrorUnhidingSpot(String error) {
    return 'Error unhiding spot: $error';
  }

  @override
  String get spotDetailNotMarkedAsDuplicate =>
      'This spot is not marked as a duplicate.';

  @override
  String get spotDetailModeratorsOnlyRemoveDuplicateStatus =>
      'Only moderators can remove duplicate status.';

  @override
  String get spotDetailRemoveDuplicateDialogBody =>
      'This will remove the duplicate status from this spot. The spot will no longer be marked as a duplicate.\n\nDo you want to continue?';

  @override
  String get spotDetailRemoveButton => 'Remove';

  @override
  String get spotDetailUnableRemoveDuplicateStatusNow =>
      'Unable to remove duplicate status right now.';

  @override
  String get spotDetailDuplicateStatusRemovedSuccess =>
      'Duplicate status removed successfully.';

  @override
  String get spotDetailFailedRemoveDuplicateStatusGeneric =>
      'Failed to remove duplicate status';

  @override
  String spotDetailErrorRemovingDuplicateStatus(String error) {
    return 'Error removing duplicate status: $error';
  }

  @override
  String get spotDetailCheckingLinkedData => 'Checking linked data...';

  @override
  String get spotDetailDeleteSpotDialogTitle => 'Delete Spot';

  @override
  String get spotDetailDeleteSpotConfirmMessage =>
      'Are you sure you want to delete this spot? This action cannot be undone.';

  @override
  String get spotDetailLinkedDataHeading => 'This spot has linked data:';

  @override
  String spotDetailLinkedRatingsLine(int count) {
    return '• Ratings: $count';
  }

  @override
  String spotDetailLinkedReportsLine(int count) {
    return '• Open spot reports: $count';
  }

  @override
  String spotDetailLinkedDuplicatesLine(int count) {
    return '• Duplicate spots: $count';
  }

  @override
  String spotDetailLinkedCheckInsLine(int count) {
    return '• Check-ins: $count';
  }

  @override
  String spotDetailLinkedTrainingPlansLine(int count) {
    return '• Planned sessions: $count';
  }

  @override
  String spotDetailLinkedSpotListsLine(int count) {
    return '• Spot lists: $count';
  }

  @override
  String spotDetailLinkedEventsLine(int count) {
    return '• Events: $count';
  }

  @override
  String spotDetailLinkedVisitedLine(int count) {
    return '• Marked “Been here”: $count';
  }

  @override
  String spotDetailLinkedWantToVisitLine(int count) {
    return '• Marked “Want to visit”: $count';
  }

  @override
  String get spotDetailResolveLinksBeforeDelete =>
      'Please resolve these links before deleting the spot.';

  @override
  String get spotDetailDeleteCheckFailed =>
      'Couldn\'t check what\'s linked to this spot, so it can\'t be deleted right now. Close this and try again.';

  @override
  String get spotDetailDeleteReportsHeading => 'Reports about this spot';

  @override
  String get spotDetailDeleteDoneReportsDontBlock =>
      'Reports marked Done don\'t block deleting.';

  @override
  String get spotDetailDeleteReportStatusNew => 'New';

  @override
  String get spotDetailDeleteReportStatusReviewing => 'Reviewing';

  @override
  String get spotDetailDeleteReportStatusDone => 'Done';

  @override
  String get spotDetailDeleteReportCategoryDuplicate => 'Duplicate spot';

  @override
  String get spotDetailDeleteReportCategoryPhotos => 'Photo suggestion';

  @override
  String get spotDetailDeleteReportCategoryEdit => 'Edit suggestion';

  @override
  String spotDetailDeleteReportNamesThisOriginal(String spotName) {
    return 'Reports $spotName as a duplicate of this spot';
  }

  @override
  String get spotDetailDeleteOpenReportQueue => 'Open the report queue';

  @override
  String get spotDetailSpotDeletedSuccess => 'Spot deleted successfully';

  @override
  String get spotDetailFailedDeleteSpot => 'Failed to delete spot';

  @override
  String spotDetailErrorDeletingSpot(String error) {
    return 'Error deleting spot: $error';
  }

  @override
  String get spotDetailFlagDuplicateDialogTitle => 'Flag as duplicate';

  @override
  String get spotDetailFlagDuplicateIntro =>
      'This spot appears to be a duplicate of another spot. Please select the original spot below.';

  @override
  String get spotDetailFlagDuplicateWhichQuestion =>
      'Which spot is this a duplicate of?';

  @override
  String get spotDetailDuplicateSearchHint => 'Paste spot URL or enter spot ID';

  @override
  String get spotDetailSearch => 'Search';

  @override
  String get spotDetailNearbySpotsWithin50m => 'Nearby spots (within ~50m)';

  @override
  String get spotDetailFoundSpot => 'Found Spot';

  @override
  String spotDetailSpotIdLabel(String id) {
    return 'Spot ID: $id';
  }

  @override
  String get spotDetailRemoveSelectionTooltip => 'Remove selection';

  @override
  String get spotDetailImageFailedToLoad => 'Image failed to load';

  @override
  String get spotDetailClose => 'Close';

  @override
  String spotDetailExpandMoreCount(int count) {
    return '$count more';
  }

  @override
  String get spotDetailSubmit => 'Submit';

  @override
  String get spotDetailDuplicateReportSelectRequired =>
      'Please select the spot this is a duplicate of.';

  @override
  String get spotDetailDuplicateSearchEmpty => 'Please enter a spot ID or URL';

  @override
  String get spotDetailDuplicateInvalidUrl => 'Invalid spot ID or URL format';

  @override
  String get spotDetailDuplicateCannotSelectSelf =>
      'Cannot mark a spot as duplicate of itself';

  @override
  String get spotDetailDuplicateSpotNotFound => 'Spot not found';

  @override
  String spotDetailDuplicateFailedLoadSpot(String error) {
    return 'Failed to load spot: $error';
  }

  @override
  String get sourceDetailsLoadingSource => 'Loading source...';

  @override
  String get sourceDetailsErrorTitle => 'Error';

  @override
  String get sourceDetailsNotFound => 'Source not found';

  @override
  String get sourceDetailsTotalSpots => 'Total Spots';

  @override
  String get sourceDetailsFolders => 'Folders';

  @override
  String get sourceDetailsGoToSource => 'Go to Source';

  @override
  String get sourceDetailsAdded => 'Added';

  @override
  String get sourceDetailsLastImported => 'Last Imported';

  @override
  String sourceDetailsRelativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get sourceDetailsRelativeJustNow => 'Just now';

  @override
  String get eventSourceDetailsLoadingSource => 'Loading event source...';

  @override
  String get eventSourceDetailsTotalEvents => 'Total Events';

  @override
  String exploreEventCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String spotTrackingSignInToViewList(String listName) {
    return 'Log in to view your $listName list';
  }

  @override
  String spotTrackingNoSpotsInList(String listName) {
    return 'No spots in $listName';
  }

  @override
  String get spotTrackingAddedEmptyHint =>
      'Spots you add to the map show up here';

  @override
  String get spotTrackingAddedVisibilityUpdateFailed =>
      'Could not update list visibility';

  @override
  String get spotTrackingBuiltInListVisibilityUpdateFailed =>
      'Could not update list visibility';

  @override
  String get spotTrackingRatedEmptyHint => 'Spots you rate show up here';

  @override
  String get spotTrackingAddedListPublicVisibilityHelp =>
      'Shown on your profile. You’re also named as creator on each spot.';

  @override
  String get spotTrackingAddedListPrivateVisibilityHelp =>
      'Only you see this list. You’re still named as creator on each spot.';

  @override
  String get spotTrackingRatedListPublicVisibilityHelp =>
      'Shown on your profile. Your ratings also appear on each spot.';

  @override
  String get spotTrackingRatedListPrivateVisibilityHelp =>
      'Only you see this list. Your ratings still appear on each spot.';

  @override
  String get spotListSaveTooltipSaveList => 'Save list';

  @override
  String get spotListSaveTooltipSavedList => 'Saved list';

  @override
  String get spotListSaveSignInTitle => 'Log in to save lists';

  @override
  String get spotListSaveSignInBody =>
      'Save someone else’s spot list to your lists so you can open it again later.';

  @override
  String get spotListSaveSavedToProfile => 'List saved to your lists';

  @override
  String get spotListSaveCouldNotSaveList => 'Could not save list';

  @override
  String get spotListSaveRemovedFromSavedLists => 'Removed from saved lists';

  @override
  String get spotListSaveCouldNotRemoveList => 'Could not remove list';

  @override
  String get spotListSaveActionSaveList => 'Save list';

  @override
  String get spotListSaveActionRemoveFromSaved => 'Remove from saved';

  @override
  String get spotListSaveActionViewSavedLists => 'View saved lists';

  @override
  String get spotListDetailListNotFoundOrNotAccessible =>
      'List not found or not accessible';

  @override
  String get spotListDetailDeleteListTitle => 'Delete List';

  @override
  String spotListDetailDeleteListConfirmation(String name) {
    return 'Are you sure you want to delete \"$name\"? This action cannot be undone.';
  }

  @override
  String get spotListDetailDeleteAction => 'Delete';

  @override
  String get spotListDetailListDeleted => 'List deleted';

  @override
  String get spotListDetailFailedToDeleteList => 'Failed to delete list';

  @override
  String get spotListDetailNoSpotsInThisList => 'No spots in this list';

  @override
  String get spotListDetailEditListTitle => 'Edit List';

  @override
  String get spotListEditNameLabel => 'List Name *';

  @override
  String get spotListDetailMoreInfoLinkLabel => 'More info link';

  @override
  String get spotListDetailMoreInfoLinkHint => 'https://…';

  @override
  String get spotListDetailMoreInfoLinkHelper =>
      'A page elsewhere on the web with more about this list';

  @override
  String get spotListDetailMoreInfoLinkValidationError =>
      'More info link must be a valid URL (http or https), e.g. example.com or https://example.com/page';

  @override
  String get spotListDetailSave => 'Save';

  @override
  String get spotListDetailListUpdated => 'List updated';

  @override
  String get spotListDetailFailedToUpdateList => 'Failed to update list';

  @override
  String get spotListDetailVisibilityPublicList => 'Public list';

  @override
  String get spotListDetailVisibilityUnlistedList => 'Unlisted list';

  @override
  String get spotListDetailVisibilityPrivateList => 'Private list';

  @override
  String get spotListDetailCouldNotOpenProfile => 'Could not open profile';

  @override
  String spotListDetailCreatedPart(String visibility, int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility with $_temp0, created $date';
  }

  @override
  String get spotListDetailCreatedBySuffix => ' by ';

  @override
  String spotListDetailLastUpdatedPart(String date) {
    return ', and last updated $date.';
  }

  @override
  String get spotListDetailMoreInformationOn => 'More information on ';

  @override
  String get detailExternalLinkCaption => 'More information';

  @override
  String detailExternalLinkOpenSemantics(String host) {
    return 'Open $host';
  }

  @override
  String get spotListDetailCopiedToClipboard => 'List copied to clipboard!';

  @override
  String spotListDetailCopyFailed(String error) {
    return 'Failed to copy list: $error';
  }

  @override
  String get spotListDetailHighlightListOnMap => 'Highlight list on map';

  @override
  String get spotListDetailEditListTooltip => 'Edit list';

  @override
  String get spotListDetailMenuEditList => 'Edit list';

  @override
  String get spotListDetailMenuManageAccess => 'Manage access';

  @override
  String get spotListsHubSharedWithMe => 'Shared with me';

  @override
  String spotListsHubSharedPending(String role) {
    return 'Invite pending · $role';
  }

  @override
  String spotListsHubSharedAccepted(String role) {
    return 'Shared · $role';
  }

  @override
  String get spotListAccessTitle => 'Access';

  @override
  String get spotListAccessSubtitle =>
      'Invite people by username, user id, or profile URL.';

  @override
  String get spotListAccessInviteeLabel => 'Username, user id, or profile URL';

  @override
  String get spotListAccessInviteeHint =>
      'trainer or https://parkour.spot/user/…';

  @override
  String get spotListAccessInviteeRequired =>
      'Enter a username, user id, or profile URL';

  @override
  String get spotListAccessRoleEdit => 'Can edit';

  @override
  String get spotListAccessRoleView => 'View only';

  @override
  String get spotListAccessSendInvite => 'Send invite';

  @override
  String get spotListAccessPeopleTitle => 'People with access';

  @override
  String get spotListAccessNobodyYet => 'Nobody else has access yet';

  @override
  String get spotListAccessStatusPending => 'Pending';

  @override
  String get spotListAccessStatusAccepted => 'Accepted';

  @override
  String get spotListAccessCancelInvite => 'Cancel invite';

  @override
  String get spotListAccessRemoveAccess => 'Remove access';

  @override
  String get spotListAccessInviteSent => 'Invite sent';

  @override
  String get spotListAccessInviteFailed => 'Could not send invite';

  @override
  String get spotListAccessUpdateFailed => 'Could not update access';

  @override
  String get spotListAccessRemovedMember => 'Access removed';

  @override
  String get spotListAccessLeftList => 'You left this list';

  @override
  String get spotListAccessAccept => 'Accept';

  @override
  String get spotListAccessDecline => 'Decline';

  @override
  String get spotListAccessLeave => 'Leave list';

  @override
  String get spotListAccessAccepted => 'Invite accepted';

  @override
  String get spotListAccessDeclined => 'Invite declined';

  @override
  String get spotListAccessNoAccess =>
      'You do not have shared access to this list';

  @override
  String get spotListAccessYourPendingInvite =>
      'You have a pending invite to this list';

  @override
  String spotListAccessYourAccess(String role) {
    return 'Your access: $role';
  }

  @override
  String get featuredSpotListsSectionTitle => 'Featured spot lists';

  @override
  String get spotListFeaturedBadge => 'Featured spot list';

  @override
  String get spotListFeaturedBadgeShort => 'Featured';

  @override
  String spotListSummaryMeta(String visibility, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility with $_temp0';
  }

  @override
  String spotListSummaryMetaWithCreator(
    String visibility,
    int count,
    String name,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility with $_temp0 by $name';
  }

  @override
  String get spotListFeaturedTooltip =>
      'Highlighted by the Parkour·Spot team for the community to discover.';

  @override
  String get spotListFeatureThisList => 'Feature';

  @override
  String get spotListRemoveFromFeatured => 'Unfeature';

  @override
  String get spotListFeaturedUpdated => 'Featured status updated';

  @override
  String get spotListFeaturedUpdateFailed => 'Could not update featured status';

  @override
  String get spotListFeaturePublicOnlyHint =>
      'Only public lists can be featured';

  @override
  String get spotOnFeaturedListsTitle => 'On featured lists';

  @override
  String get spotListEditDiscardTitle => 'Discard changes?';

  @override
  String get spotListEditDiscardMessage =>
      'Your edits to this list will be lost.';

  @override
  String get spotListEditDiscardAction => 'Discard';

  @override
  String get spotListEditAddSection => 'Add section';

  @override
  String get spotListEditAddSpots => 'Add spots';

  @override
  String get spotListEditAddSpotsTooltip => 'Add spots to this section';

  @override
  String get spotListEditAddSpotsToListTooltip => 'Add spots';

  @override
  String get spotListEditNoSpotsInList => 'No spots in this list yet';

  @override
  String get spotListEditSectionTitleLabel => 'Section title';

  @override
  String get spotListEditSectionTextLabel => 'Section text';

  @override
  String get spotListEditAddSectionTitle => 'Add title';

  @override
  String get spotListEditEditSectionTooltip => 'Edit section';

  @override
  String get spotListEditDoneSectionTooltip => 'Done';

  @override
  String get spotListEditNoSpotsInSection => 'No spots in this section';

  @override
  String get spotListEditEmptySectionsRemovedOnSave =>
      'Empty sections will be removed when you save';

  @override
  String get spotListEditRemoveSpotTitle => 'Remove from list';

  @override
  String spotListEditRemoveSpotMessage(String name) {
    return 'Remove \"$name\" from this list?';
  }

  @override
  String get spotListEditRemoveSpotAction => 'Remove';

  @override
  String get spotListEditRemoveSpotTooltip => 'Remove from list';

  @override
  String get spotListEditAddNoteTooltip => 'Add note';

  @override
  String get spotListEditEditNoteTooltip => 'Edit note';

  @override
  String get spotListEditNoteLabel => 'Note for this spot';

  @override
  String get spotListEditRemoveNoteTooltip => 'Remove note';

  @override
  String get spotListEditDoneNoteTooltip => 'Done';

  @override
  String get spotListEditDeleteSectionTooltip => 'Delete section';

  @override
  String get spotListEditDeleteSectionTitle => 'Delete section?';

  @override
  String get spotListEditDeleteSectionMessage =>
      'Spots in this section will be removed from the list.';

  @override
  String get spotListEditDragHandleTooltip => 'Drag to reorder';

  @override
  String get spotListEditVisibilityPublic => 'Public';

  @override
  String get spotListEditVisibilityUnlisted => 'Unlisted';

  @override
  String get spotListEditVisibilityPrivate => 'Private';

  @override
  String get spotListEditVisibilityPublicHelp =>
      'Listed on your profile and visible to everyone';

  @override
  String get spotListEditVisibilityUnlistedHelp =>
      'Visible with a direct link, but hidden from your profile';

  @override
  String get spotListEditVisibilityPrivateHelp =>
      'Only visible to you and people you invite';

  @override
  String get spotListDetailMenuDeleteList => 'Delete List';

  @override
  String get spotListDetailPageTitle => 'Spot List';

  @override
  String get spotListDetailListNotFound => 'List not found';

  @override
  String spotListDetailMetaDescriptionFallback(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parkour spots',
      one: '1 parkour spot',
    );
    return 'A curated list of $_temp0 on Parkour·Spot';
  }

  @override
  String detailUpcomingEventLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Upcoming events',
      one: 'Upcoming event',
    );
    return '$_temp0';
  }

  @override
  String detailUpcomingEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more',
      one: '1 more',
    );
    return '$_temp0';
  }

  @override
  String get detailUpcomingEventsSheetTitle => 'Events';

  @override
  String detailPastEventLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Past events',
      one: 'Past event',
    );
    return '$_temp0';
  }

  @override
  String detailPastEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count past events',
      one: '1 past event',
    );
    return '$_temp0';
  }

  @override
  String get detailLinkedEventHappeningLabel => 'Happening now';

  @override
  String get detailLinkedEventPastLabel => 'Past';

  @override
  String get publicProfilePageTitle => 'Profile';

  @override
  String get publicProfileShareProfileTooltip => 'Share profile';

  @override
  String get publicProfileErrorLoadingProfile => 'Error loading profile';

  @override
  String get publicProfilePleaseTryAgainLater => 'Please try again later';

  @override
  String publicProfileMetaDescription(String name, String defaultDescription) {
    return 'View $name\'s parkour spots and lists on Parkour·Spot — $defaultDescription';
  }

  @override
  String get publicProfileProfileNotFound => 'Profile not found';

  @override
  String get publicProfileNotFoundOrPrivate =>
      'This profile does not exist or is private.';

  @override
  String publicProfileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get publicProfileEditProfileTooltip => 'Edit profile';

  @override
  String get publicProfileSpotTracking => 'Spot tracking';

  @override
  String get publicProfileNoSpotsYet => 'No spots yet';

  @override
  String get publicProfileAddSpotsFromSpotDetailPages =>
      'Add spots from spot detail pages';

  @override
  String get publicProfileBeenTo => 'Been to';

  @override
  String get publicProfileMyCheckInsSubtitle =>
      'Upcoming planned sessions and your check-in history';

  @override
  String get myCheckInsSignInPrompt =>
      'Log in to view your check-ins and planned sessions';

  @override
  String get myCheckInsLoadMore => 'Load more';

  @override
  String get myCheckInsEmptyTitle => 'No check-ins or planned sessions yet';

  @override
  String get myCheckInsEmptyDescription =>
      'Open a spot to check in or plan a session. Until the end time you set, others can see you as “here now” on that spot unless you keep it private.';

  @override
  String get myCheckInsIntro =>
      'Planned sessions list upcoming times you scheduled at spots. A check-in records a visit—when you arrived and until when you expect to leave. Public entries can show you on a spot until the end time you set; private ones stay visible only to you.';

  @override
  String get myCheckInsUpcomingPlansTitle => 'Upcoming sessions';

  @override
  String get myCheckInsPastCheckInsTitle => 'Check-ins';

  @override
  String get myCheckInsNoCheckInsYet => 'No check-ins recorded yet.';

  @override
  String get myCheckInsCheckInsLoadFailed => 'Could not load check-ins.';

  @override
  String get myCheckInsSpotFallback => 'Spot';

  @override
  String get myCheckInsPrivateOnlyYou => 'Private — only you can see this';

  @override
  String myCheckInsDurationDaysShort(int count) {
    return '${count}d';
  }

  @override
  String myCheckInsDurationHoursShort(int count) {
    return '${count}h';
  }

  @override
  String myCheckInsDurationMinutesShort(int count) {
    return '${count}m';
  }

  @override
  String get publicProfileYours => 'Your spot lists';

  @override
  String get publicProfileCreateYourFirstList => 'Create your first list';

  @override
  String get publicProfileSaved => 'Saved spot lists';

  @override
  String get publicProfilePublicSpotLists => 'Public spot lists';

  @override
  String get publicProfilePublicSpotListsEmpty =>
      'Lists you make public show up here for anyone visiting your profile, and so do the spots you added or rated if you choose to share them.';

  @override
  String get publicProfileManageLists => 'Manage lists';

  @override
  String get publicProfileNoSavedListsYet => 'No saved lists yet';

  @override
  String get publicProfileSaveListsHint =>
      'Save lists you find on other users’ list pages';

  @override
  String get publicProfileSavedListsUnavailable =>
      'Your saved lists are no longer available or were removed.';

  @override
  String get publicProfileListCreatedSuccessfully =>
      'List created successfully';

  @override
  String get publicProfileChangeProfilePicture => 'Change profile picture';

  @override
  String get publicProfileChooseFromGallery => 'Choose from gallery';

  @override
  String get publicProfileTakePhoto => 'Take photo';

  @override
  String get publicProfileRemovePicture => 'Remove picture';

  @override
  String publicProfileErrorPickingImage(String error) {
    return 'Error picking image: $error';
  }

  @override
  String publicProfileErrorTakingPhoto(String error) {
    return 'Error taking photo: $error';
  }

  @override
  String get publicProfileProcessingImage => 'Processing image...';

  @override
  String get publicProfileReadingImage => 'Reading image...';

  @override
  String get publicProfileUploading => 'Uploading...';

  @override
  String get publicProfileFinishing => 'Finishing...';

  @override
  String get publicProfileUpdatingProfile => 'Updating profile...';

  @override
  String get publicProfileProfilePictureUpdatedSuccessfully =>
      'Profile picture updated successfully';

  @override
  String get publicProfileFailedToUpdateProfilePicture =>
      'Failed to update profile picture';

  @override
  String publicProfileErrorUploadingProfilePicture(String error) {
    return 'Error uploading profile picture: $error';
  }

  @override
  String get publicProfileRemoveProfilePicture => 'Remove profile picture';

  @override
  String get publicProfileRemoveProfilePictureConfirmation =>
      'Are you sure you want to remove your profile picture?';

  @override
  String get publicProfileProfilePictureRemovedSuccessfully =>
      'Profile picture removed successfully';

  @override
  String get publicProfileFailedToRemoveProfilePicture =>
      'Failed to remove profile picture';

  @override
  String publicProfileErrorRemovingProfilePicture(String error) {
    return 'Error removing profile picture: $error';
  }

  @override
  String get publicProfileProfileCopiedToClipboard =>
      'Profile copied to clipboard!';

  @override
  String publicProfileFailedToCopyProfile(String error) {
    return 'Failed to copy profile: $error';
  }

  @override
  String get yearReviewPageTitle => 'Year in review';

  @override
  String get yearReviewCardLoading => 'Putting the card together…';

  @override
  String get yearReviewAboutTitle => 'A map made by people who train';

  @override
  String yearReviewAboutBody(String name) {
    return 'Parkour·Spot is a free, open map of parkour spots around the world. Every spot, photo and rating on it comes from people like $name. Add the places you train, so others can find them too.';
  }

  @override
  String get yearReviewAddSpot => 'Add a spot you know';

  @override
  String yearReviewOwnCardHint(String year) {
    return 'Add something before 31 December and you get your own $year card.';
  }

  @override
  String get yearReviewIsThisYou => 'Is this you? Log in';

  @override
  String get yearReviewShareStory => 'Share to your story';

  @override
  String get yearReviewShareSquare => 'Share square image';

  @override
  String get yearReviewCopyLink => 'Copy link';

  @override
  String get yearReviewLinkCopied => 'Link copied';

  @override
  String get yearReviewImageSaved => 'Image saved to your downloads';

  @override
  String get yearReviewImageFailed =>
      'The image couldn\'t load. Try again in a moment.';

  @override
  String get yearReviewOpenMap => 'Open the map';

  @override
  String yearReviewSeeProfile(String name) {
    return 'See $name\'s profile';
  }

  @override
  String yearReviewSpotsTitle(String year) {
    return 'Spots from $year';
  }

  @override
  String yearReviewMoreSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'And $count more spots',
      one: 'And 1 more spot',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewSoFarNote =>
      'These numbers keep updating until 31 December. Add a spot before then and it shows up on your card.';

  @override
  String get yearReviewNotFoundTitle => 'No year in review here';

  @override
  String yearReviewNotFoundBody(String year) {
    return 'This profile is private, or has no contributions from $year.';
  }

  @override
  String get yearReviewLoadError =>
      'Couldn\'t load this year in review. Check your connection and try again.';

  @override
  String get yearReviewRetry => 'Try again';

  @override
  String get yearReviewKindSpotAdded => 'Added';

  @override
  String get yearReviewKindPhotosAdded => 'Photos added';

  @override
  String get yearReviewKindSpotImproved => 'Improved';

  @override
  String get yearReviewKindCheckIn => 'Trained here';

  @override
  String get yearReviewKindRated => 'Rated';

  @override
  String yearReviewBannerOwnTitle(String year) {
    return 'Your $year on Parkour·Spot';
  }

  @override
  String get yearReviewBannerOwnBody =>
      'See the spots you shaped this year and share them.';

  @override
  String yearReviewBannerOtherTitle(String name, String year) {
    return '$name\'s $year on Parkour·Spot';
  }

  @override
  String get yearReviewAboutBodyNoName =>
      'Parkour·Spot is a free, open map of parkour spots around the world. Every spot, photo and rating on it comes from people who train, like whoever made this card. Add the places you train, so others can find them too.';

  @override
  String get yearReviewSeeProfileNoName => 'See their profile';

  @override
  String get yearReviewShareThisCard => 'Share this card';

  @override
  String yearReviewOwnThanks(String year) {
    return 'Thanks for shaping the map in $year';
  }

  @override
  String get yearReviewOwnPrivateTitle => 'Your year is private';

  @override
  String yearReviewOwnPrivateBody(String year) {
    return 'Your profile is private, so your $year has no public page or card. Make your profile public in Settings to get one you can share.';
  }

  @override
  String get yearReviewOpenSettings => 'Open settings';

  @override
  String yearReviewCardImageLabel(String sentence) {
    return 'Year in review card: $sentence';
  }

  @override
  String get profileContributionsTitle => 'Contributions';

  @override
  String get profileContributionsGroupMap => 'Building the map';

  @override
  String get profileContributionsGroupPeople => 'Bringing people together';

  @override
  String get profileContributionsGroupGuide => 'Guiding others';

  @override
  String profileContributionsSpotsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots added',
      one: 'spot added',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsSpotsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots improved',
      one: 'spot improved',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsPhotosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'photos added',
      one: 'photo added',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'events created',
      one: 'event created',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'events improved',
      one: 'event improved',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'check-ins',
      one: 'check-in',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsRatings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots rated',
      one: 'spot rated',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lists shared',
      one: 'list shared',
    );
    return '$_temp0';
  }

  @override
  String get profileContributionsEmptyTitle =>
      'Your contributions show up here';

  @override
  String get profileContributionsEmptyBody =>
      'Add a spot, share a photo or rate a spot you train at. Everything you add helps others find good places to train.';

  @override
  String get profileContributionsEmptyAction => 'Add a spot';

  @override
  String get publicProfileSettingsTitle => 'Profile settings';

  @override
  String get publicProfileEmailLabel => 'Email';

  @override
  String get publicProfileEmailNotShownHint =>
      'Your email is not shown on your public profile.';

  @override
  String get publicProfileDisplayNameLabel => 'Display name';

  @override
  String get publicProfileNoDisplayNameSet => 'No display name set';

  @override
  String get publicProfileEditAction => 'Edit';

  @override
  String get publicProfileDisplayNameHint => 'Enter your display name';

  @override
  String publicProfileDisplayNameHelper(int max) {
    return 'Shown on your profile and spots you create (max $max characters)';
  }

  @override
  String publicProfileDisplayNameMaxLengthError(int max) {
    return 'Display name must be at most $max characters';
  }

  @override
  String get publicProfileDisplayNameUpdated =>
      'Display name updated successfully';

  @override
  String get publicProfileDisplayNameRemoved => 'Display name removed';

  @override
  String get publicProfileDisplayNameUpdateFailed =>
      'Failed to update display name';

  @override
  String get publicProfileSaveAction => 'Save';

  @override
  String get publicProfileUsernameLabel => 'Username';

  @override
  String get publicProfileNoUsernameSet => 'No username set';

  @override
  String get publicProfileUsernameHint => 'Enter username';

  @override
  String get publicProfileUsernameHelper =>
      '3-27 characters, letters, numbers, underscores, and hyphens only';

  @override
  String get publicProfileUsernameEmpty => 'Username cannot be empty';

  @override
  String get publicProfileUsernameTaken => 'Username is already taken';

  @override
  String get publicProfileUsernameUpdated => 'Username updated successfully';

  @override
  String get publicProfileUsernameUpdateFailed => 'Failed to update username';

  @override
  String get publicProfileInstagramLabel => 'Instagram';

  @override
  String get publicProfileNoInstagramSet => 'No Instagram link set';

  @override
  String get publicProfileAddAction => 'Add';

  @override
  String get publicProfileInstagramLinkLabel => 'Instagram link';

  @override
  String get publicProfileInstagramLinkHint =>
      'https://www.instagram.com/your_handle/';

  @override
  String get publicProfileInstagramLinkHelper =>
      'You can also paste @handle or just the handle';

  @override
  String get publicProfileInstagramInvalid =>
      'Enter a valid Instagram profile URL or handle';

  @override
  String get publicProfileInstagramRemoved => 'Instagram link removed';

  @override
  String get publicProfileInstagramUpdated =>
      'Instagram link updated successfully';

  @override
  String get publicProfileInstagramUpdateFailed =>
      'Failed to update Instagram link';

  @override
  String get publicProfileBioLabel => 'Bio';

  @override
  String get publicProfileBioFieldHint =>
      'What do you train, where do you explore?';

  @override
  String publicProfileBioHelper(int maxLength) {
    return 'Up to $maxLength characters';
  }

  @override
  String get publicProfileNoBioSet => 'No bio yet';

  @override
  String get publicProfileBioEmptyTitle => 'Introduce yourself';

  @override
  String get publicProfileBioEmptySubtitle =>
      'Share your style, home spots, or what you\'re working on.';

  @override
  String get publicProfileBioAddAction => 'Write bio';

  @override
  String get publicProfileBioRemoved => 'Bio removed';

  @override
  String get publicProfileBioUpdated => 'Bio updated successfully';

  @override
  String get publicProfileBioUpdateFailed => 'Failed to update bio';

  @override
  String get publicProfilePrivacyTitle => 'Profile privacy';

  @override
  String get publicProfilePrivacyPublicLabel => 'Public profile';

  @override
  String get publicProfilePrivacyPrivateLabel => 'Private profile';

  @override
  String get publicProfilePrivacyPublicDescription =>
      'Your profile is visible to everyone';

  @override
  String get publicProfilePrivacyPrivateDescription =>
      'Your profile is private and not visible to others';

  @override
  String get publicProfilePrivacyNowPublic => 'Profile is now public';

  @override
  String get publicProfilePrivacyNowPrivate => 'Profile is now private';

  @override
  String get publicProfileFailedToUpdateProfilePrivacy =>
      'Failed to update profile privacy';

  @override
  String get eventDetailRouteErrorLoading => 'Error loading event';

  @override
  String get eventDetailRouteTryAgainLater => 'Please try again later';

  @override
  String get eventDetailRouteNotFound => 'Event not found';

  @override
  String get eventDetailRouteGoToExplore => 'Go to Explore';

  @override
  String get eventDetailStartsLabel => 'Starts';

  @override
  String get eventDetailEndsLabel => 'Ends';

  @override
  String get eventDetailLocationLabel => 'Location';

  @override
  String get eventDetailOpenInMaps => 'Open in maps';

  @override
  String get eventDetailLinkedSpotsLabel => 'Linked spots';

  @override
  String get eventDetailNoLinkedSpots => 'No linked spots found.';

  @override
  String get eventDetailLinkedSpotListsLabel => 'Linked spot lists';

  @override
  String get eventDetailNoLinkedSpotLists => 'No linked spot lists found.';

  @override
  String get eventDetailEventSpotsLabel => 'Spots for this event';

  @override
  String get eventDetailNoEventSpots => 'Event spot list not found.';

  @override
  String get eventDetailEventSpotListViewAll => 'View spot list';

  @override
  String get eventDetailEventSpotListSeeOnMap => 'See on map';

  @override
  String eventDetailEventSpotListMoreSpots(int count) {
    return '+ $count more';
  }

  @override
  String get eventDetailEventSpotLocationsLabel => 'Event locations';

  @override
  String get eventDetailNoEventSpotLocations => 'Event spots not found.';

  @override
  String get eventDetailEventSpotViewDetails => 'View spot';

  @override
  String get adminEventEditTitle => 'Edit event';

  @override
  String get adminEventEditSave => 'Save changes';

  @override
  String get adminEventExternalSyncWarningTitle => 'External calendar event';

  @override
  String get adminEventExternalSyncWarningBody =>
      'The next sync may overwrite the title, schedule, description, and venue address or coordinates from the external feed. Linked spots and spot lists are managed here and are not cleared by sync.';

  @override
  String get adminEventLinkedSpotListsTitle => 'Linked spot lists';

  @override
  String get adminEventAddSpotList => 'Add list';

  @override
  String get adminEventNoLinkedSpotLists => 'No spot lists selected yet';

  @override
  String get adminSpotListSelectionTitle => 'Select spot list';

  @override
  String get adminSpotListSelectionInputLabel => 'List ID or URL';

  @override
  String get adminSpotListSelectionInputHint =>
      'list-id or https://parkour.spot/list/…';

  @override
  String get adminSpotListSelectionLookup => 'Look up';

  @override
  String get adminSpotListSelectionSelect => 'Select';

  @override
  String get adminSpotListSelectionInvalidInput =>
      'Enter a list ID or a /list/… URL';

  @override
  String get adminSpotListSelectionNotFound =>
      'Spot list not found or not accessible';

  @override
  String get adminSpotListSelectionPrivateList =>
      'Private lists cannot be linked to events';

  @override
  String get adminSpotListSelectionLoadFailed => 'Could not load the spot list';

  @override
  String adminSpotListSelectionFoundSubtitle(String visibility, int count) {
    return '$visibility · $count spots';
  }

  @override
  String get spotListSelectionYourLists => 'Your lists';

  @override
  String get spotListSelectionLookUpOther => 'Or look up another list';

  @override
  String get spotListSelectionAlreadyLinked => 'This list is already linked';

  @override
  String get eventDetailAdminEditEvent => 'Edit event';

  @override
  String get eventDetailMenuEditEventSubtitleNative =>
      'Create native event first';

  @override
  String get eventDetailMenuEditEventSubtitleMod => 'Moderator only';

  @override
  String get eventDetailExternalSourceCannotEdit =>
      'Events from external sources cannot be edited. Please create a native event first using “Mark as Duplicate” → “Create native event”.';

  @override
  String get eventDetailSourceLabel => 'Source';

  @override
  String get eventDetailAdminMenuTooltip => 'Admin';

  @override
  String get eventDetailStaffMenuTooltip => 'Staff';

  @override
  String get eventDetailMenuCreateNative => 'Create native event';

  @override
  String get eventDetailMenuCreateNativeSubtitle => 'Copy from external source';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleYes =>
      'Submit photos for this event';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleNo =>
      'Not available for duplicates';

  @override
  String get eventDetailMenuSuggestEditSubtitleYes =>
      'Propose changes to this event';

  @override
  String get eventDetailMenuSuggestEditSubtitleNo =>
      'Not available for duplicates';

  @override
  String get eventDetailMenuSuggestBlockedUnavailable =>
      'Unavailable right now';

  @override
  String get eventDetailCreateNativeDialogTitle => 'Create native event';

  @override
  String get eventDetailCreateNativeDialogBody =>
      'This will create a new native event based on this event and mark the current event as a duplicate of it. Event data (title, description, schedule, location, images, website, and linked spots) will be copied to the new native event.';

  @override
  String get eventDetailNotExternalSource =>
      'This event is not from an external source.';

  @override
  String get eventDetailMustBeLoggedInCreateNative =>
      'You must be logged in to create a native event.';

  @override
  String get eventDetailUnableCreateNativeNow =>
      'Unable to create native event right now.';

  @override
  String get eventDetailFailedCreateNative => 'Failed to create native event';

  @override
  String get eventDetailNativeCreatedDuplicateMarked =>
      'Native event created and current event marked as duplicate.';

  @override
  String get eventDetailMarkDuplicateNativeOnlyHint =>
      'Only native events can be selected. If you need to create a native event from an external source event, use \"Create native event\" from the event menu.';

  @override
  String eventDetailEventCreatedOnDateBy(String date) {
    return 'Event created $date by ';
  }

  @override
  String get eventDetailEventCreatedBy => 'Event created by ';

  @override
  String eventDetailEventCreatedOnDate(String date) {
    return 'Event created $date';
  }

  @override
  String eventDetailEventImportedOnDateFrom(String date) {
    return 'Event imported $date from ';
  }

  @override
  String get eventDetailEventImportedFrom => 'Event imported from ';

  @override
  String get eventDetailOriginalEventFallback => 'Original event';

  @override
  String get eventDetailDuplicateBannerTitle => 'Duplicate listing';

  @override
  String get eventDetailDuplicateBannerBody =>
      'This listing is marked as a duplicate. Open the main event for the canonical details.';

  @override
  String get eventDetailLinkedDuplicatesHeading => 'Duplicate listings';

  @override
  String get eventDetailMarkDuplicateStaffOnly =>
      'Only staff can manage event duplicates.';

  @override
  String get eventDetailMenuHideEvent => 'Hide event';

  @override
  String get eventDetailMenuHideEventSubtitle => 'Hide from public view';

  @override
  String get eventDetailMenuUnhideEvent => 'Unhide event';

  @override
  String get eventDetailMenuUnhideEventSubtitle => 'Show to public again';

  @override
  String get eventDetailHiddenBanner =>
      'This event is hidden from public view. It likely no longer exists or doesn’t meet our policies. It will not appear in search results or on the map.';

  @override
  String get eventDetailModeratorsOnlyHideUnhide =>
      'Only moderators can hide/unhide events.';

  @override
  String get eventDetailHideEventTitle => 'Hide Event';

  @override
  String get eventDetailUnhideEventTitle => 'Unhide Event';

  @override
  String get eventDetailHideEventMessage =>
      'This will hide the event from public view. Hidden events will not appear in search results or on the map, but the event data will be preserved and can be unhidden later.';

  @override
  String get eventDetailUnhideEventMessage =>
      'This will restore the event to public view. The event will appear in search results and on the map again.';

  @override
  String get eventDetailUnableHideUnhideNow =>
      'Unable to hide/unhide this event right now.';

  @override
  String get eventDetailEventHiddenSuccess => 'Event hidden successfully.';

  @override
  String get eventDetailEventUnhiddenSuccess => 'Event unhidden successfully.';

  @override
  String get eventDetailFailedHideEvent => 'Failed to hide event';

  @override
  String get eventDetailFailedUnhideEvent => 'Failed to unhide event';

  @override
  String get eventDetailMarkDuplicatePickNativeTitle =>
      'Mark as duplicate of native event';

  @override
  String get eventDetailMarkDuplicateSearchHint => 'Event name, URL, or ID';

  @override
  String get eventDetailMarkDuplicateNotFoundOrInvalid =>
      'Pick a matching event from the list, or enter a valid event id or /event/… link.';

  @override
  String get eventDetailMarkDuplicateTargetNotNative =>
      'That event is not a native parkour.spot event. Only native events can be the original.';

  @override
  String get eventDetailMarkDuplicateTargetIsDuplicate =>
      'That event is already marked as a duplicate of another event.';

  @override
  String get eventDetailMarkDuplicateUseButton => 'Use this event';

  @override
  String get eventDetailMarkDuplicateSuggestionsHeader =>
      'Nearby events around these dates';

  @override
  String get eventDetailMarkDuplicateNoSuggestions =>
      'No nearby events found within a week of this event\'s dates.';

  @override
  String get eventDetailDuplicatePickerNativeChip => 'Native';

  @override
  String get eventDetailMarkDuplicateSuggestionNotSelectable =>
      'Can\'t select. Create a native event first.';

  @override
  String eventDetailMarkDuplicateConfirmBody(String title) {
    return 'Mark this event as a duplicate of “$title”?';
  }

  @override
  String get eventDetailMarkDuplicateTitle => 'Mark as Duplicate';

  @override
  String eventDetailMarkDuplicateBody(String title) {
    return 'Mark this event as a duplicate of “$title”? This action can be reversed later.';
  }

  @override
  String get eventDetailMarkDuplicateAddToOriginal =>
      'Select which items to add to the original event:';

  @override
  String get eventDetailMarkDuplicatePhotos => 'Photos';

  @override
  String get eventDetailMarkDuplicateLinkedSpots => 'Linked spots';

  @override
  String get eventDetailMarkDuplicateOverwrite =>
      'Select which items to overwrite in the original event (if set):';

  @override
  String get eventDetailMarkDuplicateEventTitle => 'Title';

  @override
  String get eventDetailMarkDuplicateDescription => 'Description';

  @override
  String get eventDetailMarkDuplicateLocation => 'Location';

  @override
  String get eventDetailMarkDuplicateSchedule => 'Schedule';

  @override
  String get eventDetailMarkDuplicateWebsite => 'Website';

  @override
  String get eventDetailMarkDuplicateParkourScoreIds => 'ParkourScore IDs';

  @override
  String get eventDetailMarkDuplicateSuccess => 'Event marked as duplicate.';

  @override
  String get eventDuplicateChangesTitle => 'Duplicate updated';

  @override
  String eventDuplicateChangesBody(String title) {
    return 'This duplicate changed after it was marked. Select values to copy to “$title”. Apply selected copies those and dismisses any unchecked ones. Dismiss all clears every change without copying.';
  }

  @override
  String get eventDuplicateChangesReview => 'Review changes';

  @override
  String get eventDuplicateChangesApply => 'Apply selected';

  @override
  String get eventDuplicateChangesDismiss => 'Dismiss all';

  @override
  String get eventDuplicateChangesApplySuccess => 'Original event updated.';

  @override
  String get eventDuplicateChangesDismissSuccess =>
      'Duplicate changes dismissed.';

  @override
  String get eventDuplicateChangesChip => 'Duplicate updated';

  @override
  String get eventDuplicateChangesQueueTitle => 'Duplicate updates';

  @override
  String get eventDuplicateChangesQueueSubtitle =>
      'Review duplicates that changed after they were linked';

  @override
  String get eventDuplicateChangesQueueEmpty =>
      'No duplicate events with pending changes';

  @override
  String get eventDuplicateChangesBannerTitle => 'Duplicate updated';

  @override
  String get eventDuplicateChangesBannerBody =>
      'Fields changed after this event was marked as a duplicate.';

  @override
  String get eventDuplicateChangesMenuItem => 'Review duplicate changes';

  @override
  String get eventDuplicateChangesMenuSubtitle =>
      'Copy selected fields to the original, or dismiss all';

  @override
  String get eventDuplicateChangesFailed =>
      'Failed to update duplicate changes';

  @override
  String eventDuplicateChangesPhotosValue(int count) {
    return '$count photos';
  }

  @override
  String eventDuplicateChangesParkourScoreIdsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ParkourScore IDs',
      one: '1 ParkourScore ID',
    );
    return '$_temp0';
  }

  @override
  String eventDuplicateChangesLinkedSpotsValue(int count) {
    return '$count linked spots';
  }

  @override
  String get eventDuplicateChangesNoValue => '(empty)';

  @override
  String get spotDuplicateChangesTitle => 'Duplicate updated';

  @override
  String spotDuplicateChangesBody(String name) {
    return 'This duplicate changed after it was marked. Select values to copy to “$name”. Apply selected copies those and dismisses any unchecked ones. Dismiss all clears every change without copying.';
  }

  @override
  String get spotDuplicateChangesReview => 'Review changes';

  @override
  String get spotDuplicateChangesApply => 'Apply selected';

  @override
  String get spotDuplicateChangesDismiss => 'Dismiss all';

  @override
  String get spotDuplicateChangesApplySuccess => 'Original spot updated.';

  @override
  String get spotDuplicateChangesDismissSuccess =>
      'Duplicate changes dismissed.';

  @override
  String get spotDuplicateChangesChip => 'Duplicate updated';

  @override
  String get spotDuplicateChangesQueueTitle => 'Duplicate updates';

  @override
  String get spotDuplicateChangesQueueSubtitle =>
      'Review duplicates that changed after they were linked';

  @override
  String get spotDuplicateChangesQueueEmpty =>
      'No duplicate spots with pending changes';

  @override
  String get spotDuplicateChangesBannerTitle => 'Duplicate updated';

  @override
  String get spotDuplicateChangesBannerBody =>
      'Fields changed after this spot was marked as a duplicate.';

  @override
  String get spotDuplicateChangesMenuItem => 'Review duplicate changes';

  @override
  String get spotDuplicateChangesMenuSubtitle =>
      'Copy selected fields to the original, or dismiss all';

  @override
  String get spotDuplicateChangesFailed => 'Failed to update duplicate changes';

  @override
  String spotDuplicateChangesPhotosValue(int count) {
    return '$count photos';
  }

  @override
  String spotDuplicateChangesYoutubeValue(int count) {
    return '$count YouTube links';
  }

  @override
  String get spotDuplicateChangesNoValue => '(empty)';

  @override
  String get duplicateChangesExternal => 'Updated on duplicate';

  @override
  String get duplicateChangesNativeSpot => 'Current on original';

  @override
  String get duplicateChangesNativeEvent => 'Current on original';

  @override
  String get duplicateChangesSameAsPrevious => 'Same as previous on duplicate';

  @override
  String get duplicateChangesDiffersFromPrevious =>
      'Differs from previous on duplicate';

  @override
  String get duplicateChangesPreviousUnavailable =>
      'Previous duplicate value unavailable';

  @override
  String get duplicateChangesNativeSpotUnavailable =>
      'Original spot unavailable';

  @override
  String get duplicateChangesNativeEventUnavailable =>
      'Original event unavailable';

  @override
  String get duplicateChangesContentsChanged => 'Contents changed';

  @override
  String get duplicateChangesAddress => 'Address';

  @override
  String get duplicateChangesCity => 'City';

  @override
  String get duplicateChangesCountry => 'Country';

  @override
  String get duplicateChangesCoordinates => 'Coordinates';

  @override
  String duplicateChangesPlaceSpot(String name) {
    return 'Spot: $name';
  }

  @override
  String duplicateChangesPlaceSpotList(String name) {
    return 'Spot list: $name';
  }

  @override
  String duplicateChangesPlaceMap(String location) {
    return 'Map location: $location';
  }

  @override
  String get duplicateChangesAccess => 'Access';

  @override
  String get duplicateChangesFeatures => 'Features';

  @override
  String get duplicateChangesFacilities => 'Facilities';

  @override
  String get duplicateChangesGoodFor => 'Good for';

  @override
  String get duplicateChangesStart => 'Start';

  @override
  String get duplicateChangesEnd => 'End';

  @override
  String get duplicateChangesDateOnly => 'Date only';

  @override
  String get duplicateChangesTimeZone => 'Time zone';

  @override
  String get duplicateChangesTimeZoneSource => 'Time zone source';

  @override
  String get duplicateChangesYes => 'Yes';

  @override
  String get duplicateChangesNo => 'No';

  @override
  String get spotDuplicateChangesOpenSpot => 'Open spot page';

  @override
  String get eventDetailRemoveDuplicateConfirmBody =>
      'Remove duplicate status from this event? It will no longer point to another event as its original.';

  @override
  String get eventDetailRemoveDuplicateSuccess => 'Duplicate status removed.';

  @override
  String get eventDetailCopiedToClipboard => 'Event copied to clipboard!';

  @override
  String eventDetailShareFailed(String error) {
    return 'Failed to share event: $error';
  }

  @override
  String get eventDetailQuickActionSuggestPhoto => 'Suggest photo';

  @override
  String get eventDetailQuickActionSuggestEdit => 'Suggest an edit';

  @override
  String get eventDetailUnableSuggestNow =>
      'Unable to suggest changes for this event right now.';

  @override
  String get eventDetailCannotSuggestForDuplicate =>
      'Cannot suggest changes for duplicate events.';

  @override
  String get eventDetailCannotSuggestForExternal =>
      'Cannot suggest changes for externally sourced events. Create a native event first.';

  @override
  String get eventDetailThanksPhotoSuggestion =>
      'Thanks! Your photo suggestion has been submitted for review.';

  @override
  String get eventDetailThanksEditSuggestion =>
      'Thanks! Your edit suggestion has been submitted for review.';

  @override
  String get eventDetailMenuFlagDuplicate => 'Flag as duplicate';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleYes =>
      'This event is a duplicate';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleNo =>
      'Already marked as duplicate';

  @override
  String get eventDetailFlagDuplicateDialogTitle => 'Flag as duplicate';

  @override
  String get eventDetailFlagDuplicateIntro =>
      'This event appears to be a duplicate of another event. Select the original event below.';

  @override
  String get eventDetailFlagDuplicateWhichQuestion =>
      'Which event is this a duplicate of?';

  @override
  String get eventDetailFlagDuplicateSuggestionsHeader =>
      'Nearby events around these dates';

  @override
  String get eventDetailThanksDuplicateSuggestion =>
      'Thanks! Your duplicate suggestion has been submitted for review.';

  @override
  String get eventDetailUnableFlagDuplicate =>
      'Unable to flag this event as duplicate right now.';

  @override
  String get eventDetailDuplicateReportSelectRequired =>
      'Please select the original event.';

  @override
  String get eventReportQueueDuplicateSuggestion => 'Duplicate suggestion';

  @override
  String get eventReportQueueApproveDuplicate => 'Approve duplicate link';

  @override
  String get eventReportQueueOpenOriginalEvent =>
      'Open suggested original event';

  @override
  String get eventDuplicateApprovalExternalOriginalHint =>
      'The user suggested an event from an external source. Pick the native parkour.spot event that should be the canonical original.';

  @override
  String get eventDuplicateApprovalPickNativeTitle =>
      'Pick the native event to use as the canonical original.';

  @override
  String get eventDetailSuggestPhotosTitle => 'Suggest photos';

  @override
  String get eventDetailSuggestPhotosIntro =>
      'Upload photos for this event. Moderators will review your suggestion.';

  @override
  String get eventDetailSuggestPhotosPickRequired =>
      'Please add at least one photo.';

  @override
  String get eventDetailSuggestPhotosSubmitFailed =>
      'Failed to submit photo suggestion. Please try again.';

  @override
  String eventDetailSuggestPhotosSubmitError(String error) {
    return 'Error submitting photo suggestion: $error';
  }

  @override
  String get eventDetailSuggestEditTitle => 'Suggest an edit';

  @override
  String get eventDetailSuggestEditIntro =>
      'Propose updates to this event. Moderators will review your suggestion.';

  @override
  String get eventDetailSuggestEditNoChanges =>
      'Please suggest at least one change.';

  @override
  String get eventDetailSuggestEditSubmitFailed =>
      'Failed to submit edit suggestion. Please try again.';

  @override
  String eventDetailSuggestEditSubmitError(String error) {
    return 'Error submitting edit suggestion: $error';
  }

  @override
  String get eventSuggestionApprovalTitle => 'Review event suggestion';

  @override
  String get eventSuggestionCannotApproveExternalTitle =>
      'Cannot approve suggestion';

  @override
  String eventSuggestionCannotApproveExternalBody(String sourceName) {
    return 'The selected event is from an external source ($sourceName). Suggestions can only be approved for native events.\n\nTo approve this suggestion, first create a native event from the event details menu.';
  }

  @override
  String get eventSuggestionCannotApproveDuplicateTitle =>
      'Cannot approve suggestion';

  @override
  String get eventSuggestionCannotApproveDuplicateBody =>
      'The selected event is a duplicate of another event. Suggestions can only be approved for the native original event.\n\nPlease select the original event below.';

  @override
  String get eventSuggestionTargetEventLabel => 'Target event';

  @override
  String eventSuggestionCurrentEventLabel(String title) {
    return 'Reported event: $title';
  }

  @override
  String eventSuggestionOriginalEventLabel(String title) {
    return 'Original event: $title';
  }

  @override
  String eventSuggestionReportedEventDuplicateSubtitle(String title) {
    return 'The reported event (duplicate of $title)';
  }

  @override
  String eventSuggestionReportedEventExternalSubtitle(String sourceName) {
    return 'The reported event (from $sourceName)';
  }

  @override
  String get eventSuggestionReportedEventSubtitle => 'The reported event';

  @override
  String eventSuggestionOriginalEventExternalSubtitle(String sourceName) {
    return 'The original event (from $sourceName)';
  }

  @override
  String get eventSuggestionOriginalEventRecommendedSubtitle =>
      'The original event (recommended)';

  @override
  String get eventSuggestionModeratorNotesLabel => 'Comment (optional)';

  @override
  String get eventSuggestionModeratorNotesHint =>
      'Document why you approved or rejected this suggestion...';

  @override
  String get eventSuggestionApproveButton => 'Approve suggestion';

  @override
  String get eventSuggestionApprovalFailed =>
      'Could not approve this event suggestion.';

  @override
  String eventSuggestionApprovalSuccess(String eventId) {
    return 'Approved and applied to event $eventId.';
  }

  @override
  String get eventSuggestionChangedFieldsTitle => 'Suggested changes';

  @override
  String get eventSuggestionLocationRemoved => 'Remove location';

  @override
  String eventSuggestionLinkedSpotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linked spots',
      one: '1 linked spot',
      zero: 'No linked spots',
    );
    return '$_temp0';
  }

  @override
  String get locationReviewCurrentLabel => 'Current';

  @override
  String get locationReviewSuggestedLabel => 'Suggested';

  @override
  String get locationSuggestionReviewHint =>
      'Review the suggested location on the map below.';

  @override
  String get editSpotYoutubeSectionTitle => 'YouTube links';

  @override
  String get editSpotYoutubeAddTooltip => 'Add YouTube link';

  @override
  String get editSpotYoutubeHint =>
      'Enter YouTube video IDs or URLs (e.g., dQw4w9WgXcQ or https://www.youtube.com/watch?v=dQw4w9WgXcQ). Drag to reorder.';

  @override
  String get editSpotYoutubeEmpty =>
      'No YouTube links added. Click the + button to add one.';

  @override
  String editSpotYoutubeLinkLabel(int index) {
    return 'YouTube link $index';
  }

  @override
  String get editSpotYoutubeLinkHint => 'Enter YouTube video ID or URL';

  @override
  String get editSpotYoutubeRemoveTooltip => 'Remove YouTube link';

  @override
  String get editSpotYoutubeReorderTooltip => 'Reorder YouTube link';

  @override
  String get editSpotYoutubeThumbnailSemanticLabel => 'YouTube thumbnail';

  @override
  String get editSuggestionYoutubeEffectHint =>
      'Accepting adds the YouTube link to this spot and adds the video thumbnail to its photos.';

  @override
  String get editSuggestionYoutubeToAddHeading => 'Videos to add';

  @override
  String get editSuggestionYoutubeExistingHeading => 'Already on this spot';

  @override
  String get editSuggestionYoutubeOutcomes =>
      'Adds video link and spot thumbnail';

  @override
  String get editSuggestionYoutubeOpenLink => 'Open on YouTube';

  @override
  String get auditLogCategorySpotSyncs => 'Spot syncs';

  @override
  String get auditLogCategoryEventSyncs => 'Event syncs';

  @override
  String get auditLogCategoryModeratorActions => 'Moderator actions';

  @override
  String get auditLogCategoryCommunityActivity => 'Community activity';

  @override
  String get auditLogLoadOlder => 'Load older';

  @override
  String get auditLogLoadNewer => 'Load newer';

  @override
  String get auditLogEmptyFiltered => 'No entries match the selected filters';

  @override
  String get auditLogViewSyncRun => 'View sync run';

  @override
  String get splashSloganStartTogether =>
      'For those who start together and finish together';

  @override
  String get splashSloganLeaveSpotBetter =>
      'For those who leave their spot better than they found it';

  @override
  String get splashSloganStrongToBeUseful =>
      'For those who are strong to be useful';

  @override
  String get splashSloganTrainToLast => 'For those who train to last';

  @override
  String get splashSloganStrongBodyStrongMind =>
      'For those who train a strong body and a strong mind';

  @override
  String get splashSloganObstaclesIntoPaths =>
      'For those who turn obstacles into paths';

  @override
  String get legalPrivacyPolicy => 'Privacy policy';

  @override
  String get legalPrivacyPolicyLink => 'privacy policy';

  @override
  String legalSignInNotice(String terms, String policy) {
    return 'By continuing, you accept our $terms and $policy.';
  }

  @override
  String get legalTermsOfUse => 'Terms of use';

  @override
  String get legalTermsOfUseLink => 'terms of use';

  @override
  String get settingsTermsOfUseSubtitle => 'The rules for using Parkour·Spot';

  @override
  String get settingsPrivacyCardTitle => 'Terms, privacy and your data';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'What we collect and who can see it';

  @override
  String get settingsDeleteAccountTitle => 'Delete account';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Permanently delete your account and data';

  @override
  String get parkourScoreCardUpcoming => 'Scores will be live on ParkourScore';

  @override
  String get parkourScoreCardLive => 'See live scores on ParkourScore';

  @override
  String get parkourScoreCardFinished => 'See results on ParkourScore';

  @override
  String get parkourScoreLiveLabel => 'Live';

  @override
  String parkourScoreCompetitionLabel(int number) {
    return 'Competition $number';
  }

  @override
  String get supaTakeoverCardUpcoming =>
      'Challenges will go live on SUPA Takeover';

  @override
  String supaTakeoverCardLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View the $count challenges live on SUPA Takeover',
      one: 'View the challenge live on SUPA Takeover',
      zero: 'View the challenges live on SUPA Takeover',
    );
    return '$_temp0';
  }

  @override
  String supaTakeoverCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See the $count challenges on SUPA Takeover',
      one: 'See the challenge on SUPA Takeover',
      zero: 'See the challenges on SUPA Takeover',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterResolveAction => 'Resolve';

  @override
  String get eventClusterTitle => 'Resolve duplicates';

  @override
  String get eventClusterEditTitle => 'Edit result';

  @override
  String get eventClusterUseEdits => 'Use these changes';

  @override
  String get eventClusterCandidatesHeading => 'Same event?';

  @override
  String get eventClusterCandidatesHint =>
      'Checked events become one event. Likely matches are already checked.';

  @override
  String get eventClusterOtherEventsHeading =>
      'Other events around these dates';

  @override
  String get eventClusterNoCandidates =>
      'No other events found around these dates. You can still edit the result below.';

  @override
  String get eventClusterThisEvent => 'This event';

  @override
  String get eventClusterNativeBadge => 'Native';

  @override
  String get eventClusterHiddenBadge => 'Hidden';

  @override
  String get eventClusterPastBadge => 'Past';

  @override
  String get eventClusterReasonSameStart => 'Same start';

  @override
  String get eventClusterReasonOverlappingDates => 'Overlapping dates';

  @override
  String get eventClusterReasonSameSpot => 'Same spot';

  @override
  String get eventClusterReasonSameList => 'Same spot list';

  @override
  String get eventClusterReasonSameWebsite => 'Same website';

  @override
  String get eventClusterReasonSameParkourScore => 'Same ParkourScore event';

  @override
  String get eventClusterReasonSimilarTitle => 'Similar title';

  @override
  String eventClusterDistanceKm(String distance) {
    return '$distance km away';
  }

  @override
  String eventClusterDistanceM(String distance) {
    return '$distance m away';
  }

  @override
  String get eventClusterBaseHeading => 'Native event to keep';

  @override
  String get eventClusterFieldsHeading => 'Choose what to keep';

  @override
  String get eventClusterFieldsLocked =>
      'You edited the result, so these choices are locked. Discard your edits to change them.';

  @override
  String eventClusterAllAgree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count agree',
      two: 'Both agree',
      one: 'Only one value',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterNoPhotos => 'None of these events has photos';

  @override
  String eventClusterPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photos',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linked spots',
      one: '1 linked spot',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpotsNamed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more spots',
      one: '1 more spot',
    );
    return '$name and $_temp0';
  }

  @override
  String eventClusterWhereLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spot lists',
      one: '1 spot list',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPreviewHeading => 'Result';

  @override
  String get eventClusterEdit => 'Edit';

  @override
  String get eventClusterDiscardEdits => 'Discard edits';

  @override
  String get eventClusterEditedBadge => 'Edited';

  @override
  String eventClusterPlanUpdate(String title) {
    return 'Updates the native event “$title”.';
  }

  @override
  String get eventClusterPlanCreate => 'Creates a new native event.';

  @override
  String eventClusterPlanDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events become its duplicates and are marked reviewed.',
      one: '1 event becomes its duplicate and is marked reviewed.',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPlanReviewOnly =>
      'Marks this event as reviewed. Nothing else changes.';

  @override
  String get eventClusterNotifyYes => 'Nearby users will be notified.';

  @override
  String get eventClusterNotifyAlready =>
      'Nearby users already heard about this event, so no new notification.';

  @override
  String get eventClusterNotifyNone =>
      'No notification: past and hidden events are never announced.';

  @override
  String get eventClusterApplyReviewed => 'Mark reviewed';

  @override
  String get eventClusterApplyCreate => 'Create native event';

  @override
  String get eventClusterApplyUpdate => 'Update native event';

  @override
  String eventClusterApplyMerge(int count) {
    return 'Merge $count events';
  }

  @override
  String get eventClusterApplying => 'Saving…';

  @override
  String eventClusterDoneCreated(String title) {
    return 'Created “$title”';
  }

  @override
  String eventClusterDoneUpdated(String title) {
    return 'Updated “$title”';
  }

  @override
  String eventClusterDoneReviewed(String title) {
    return 'Marked “$title” as reviewed';
  }

  @override
  String get eventClusterStale =>
      'These events changed since you opened this page. They have been reloaded; check your choices and try again.';

  @override
  String get eventClusterLoadError =>
      'Couldn\'t load this event. Go back and try again.';

  @override
  String get deleteAccountDialogTitle => 'Delete your account?';

  @override
  String get deleteAccountDialogDeleted =>
      'We delete your profile, saved spots and lists, check-ins, planned sessions, settings and notifications.';

  @override
  String get deleteAccountDialogKept =>
      'Spots, photos, events, ratings and public lists you added stay on the map, without your name.';

  @override
  String get deleteAccountDialogIrreversible => 'This can\'t be undone.';

  @override
  String get deleteAccountMoreInfo => 'What\'s deleted and what stays';

  @override
  String get deleteAccountPasswordPrompt => 'Enter your password to confirm.';

  @override
  String get deleteAccountPasswordLabel => 'Password';

  @override
  String get deleteAccountGooglePrompt =>
      'To confirm, you\'ll log in with Google again.';

  @override
  String get deleteAccountApplePrompt =>
      'To confirm, you\'ll log in with Apple again. We also remove Parkour·Spot from the apps that use Sign in with Apple on your Apple ID.';

  @override
  String get deleteAccountConfirmButton => 'Delete account';

  @override
  String get deleteAccountCancel => 'Cancel';

  @override
  String get deleteAccountWrongPassword =>
      'That password isn\'t right. Try again.';

  @override
  String get deleteAccountReauthFailed =>
      'Couldn\'t confirm it\'s you. Try again.';

  @override
  String get deleteAccountAdminError =>
      'Admin accounts can\'t be deleted here. Ask another admin to remove your admin role first.';

  @override
  String get deleteAccountRecentLoginError =>
      'Please log out, log in again and try once more.';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete your account. Please try again.';

  @override
  String get deleteAccountDeleting => 'Deleting your account…';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get loginWelcomeBack => 'Welcome back!';

  @override
  String get loginCreateAccountHeading => 'Create your account';

  @override
  String get loginAccountExistsNotice =>
      'You already have an account with this email. Log in below, or continue with Google if you signed up that way.';

  @override
  String get loginNewsletterTitle =>
      'Email me now and then, like my yearly review';

  @override
  String get loginNewsletterSubtitle =>
      'No spam. You can change this any time in Settings.';

  @override
  String get loginContinueWithApple => 'Continue with Apple';

  @override
  String get loginContinueWithGoogle => 'Continue with Google';

  @override
  String get loginSigningIn => 'Logging in…';

  @override
  String get loginOr => 'OR';

  @override
  String get loginDisplayNameLabel => 'Display name';

  @override
  String get loginDisplayNameRequired => 'Please enter your display name';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailRequired => 'Please enter your email';

  @override
  String get loginEmailInvalid => 'Please enter a valid email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordRequired => 'Please enter your password';

  @override
  String loginPasswordTooShort(int minLength) {
    return 'Password must be at least $minLength characters';
  }

  @override
  String get loginPleaseWait => 'Please wait…';

  @override
  String get loginLogInButton => 'Log in';

  @override
  String get loginSignUpButton => 'Sign up';

  @override
  String get loginSwitchToSignUp => 'Don’t have an account? Sign up';

  @override
  String get loginSwitchToLogIn => 'Already have an account? Log in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginResetPasswordTitle => 'Reset password';

  @override
  String get loginResetPasswordSent =>
      'Password reset email sent if the address exists.';

  @override
  String get loginResetPasswordFailed =>
      'Could not send the reset email. Please try again.';

  @override
  String get loginCancel => 'Cancel';

  @override
  String get loginSend => 'Send';

  @override
  String get loginSuccess => 'Login successful!';

  @override
  String get loginGoogleSuccess => 'Logged in with Google successfully!';

  @override
  String get loginGoogleFailed =>
      'Couldn\'t log in with Google. Please try again.';

  @override
  String get loginAppleSuccess => 'Logged in with Apple successfully!';

  @override
  String get loginAppleFailed =>
      'Couldn\'t log in with Apple. Please try again.';

  @override
  String get loginAppleAccountExists =>
      'An account with this email already exists. Log in with Google or your email and password instead.';

  @override
  String get loginNotVerifiedYet =>
      'Not verified yet. Click the link in the email we sent you, then try again.';

  @override
  String get loginVerifyTitle => 'Check your inbox';

  @override
  String loginVerifyBody(String email) {
    return 'To verify your address, click the link in the email we sent to $email. Then come back here.';
  }

  @override
  String get loginVerifyWaiting =>
      'We continue automatically once you have verified, or log in below. No email? Check your spam folder.';

  @override
  String get loginVerifyResend => 'Resend email';

  @override
  String loginVerifyResendCountdown(int seconds) {
    return 'Resend email (${seconds}s)';
  }

  @override
  String get loginVerifyUseDifferentEmail => 'Use a different email';

  @override
  String get loginVerifySuccess => 'Email verified. Welcome to Parkour·Spot!';

  @override
  String get loginVerifyResendNeedsLogin =>
      'Log in below first, then we can send a new link.';

  @override
  String loginVerifyResent(String email) {
    return 'We sent a new link to $email.';
  }

  @override
  String get loginVerifyResendFailed =>
      'Could not send the email. Wait a few minutes and try again.';

  @override
  String get loginErrorWrongCredentials => 'Email or password is incorrect.';

  @override
  String get loginErrorInvalidEmail =>
      'That email address does not look right. Check it and try again.';

  @override
  String get loginErrorWeakPassword => 'Choose a stronger password.';

  @override
  String get loginErrorUserDisabled => 'This account has been disabled.';

  @override
  String get loginErrorTooManyRequests =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get loginErrorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get loginErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get deleteAccountShowPassword => 'Show password';

  @override
  String get deleteAccountHidePassword => 'Hide password';

  @override
  String get draftsTitle => 'Drafts';

  @override
  String get draftsSignInPrompt => 'Log in to see your drafts';

  @override
  String get draftsEmptyTitle => 'No drafts';

  @override
  String get draftsEmptyDescription =>
      'Not ready to submit a spot or event? Save it as a draft and finish it here later. Only you can see your drafts.';

  @override
  String get draftsLoadFailed => 'Could not load your drafts.';

  @override
  String get draftsUntitledEvent => 'Untitled event';

  @override
  String get draftsUntitledSpot => 'Untitled spot';

  @override
  String draftsMissing(String items) {
    return 'Still needed: $items';
  }

  @override
  String get draftsMissingTitle => 'title';

  @override
  String get draftsMissingName => 'name';

  @override
  String get draftsMissingDate => 'date';

  @override
  String get draftsMissingLocation => 'location';

  @override
  String get draftsMissingPhoto => 'photo';

  @override
  String get draftsReady => 'Ready to submit';

  @override
  String get draftsDatePassed => 'The date has passed';

  @override
  String draftsCreatedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get draftsDeleteTooltip => 'Delete draft';

  @override
  String get draftsDeleteTitle => 'Delete this draft?';

  @override
  String get draftsDeleteMessage =>
      'Its photos are deleted too. This can\'t be undone.';

  @override
  String get draftsDeleteConfirm => 'Delete';

  @override
  String get draftsDeleteFailed =>
      'Could not delete the draft. Please try again.';

  @override
  String get draftEditTitle => 'Edit draft';

  @override
  String get draftNotFound => 'This draft no longer exists.';

  @override
  String get draftLoadFailed => 'Could not open the draft.';

  @override
  String get draftSaveButton => 'Save draft';

  @override
  String get draftSaving => 'Saving draft…';

  @override
  String get draftSaved => 'Draft saved. Only you can see it.';

  @override
  String get draftSavedOffline =>
      'Draft saved on this device. It syncs when you\'re back online.';

  @override
  String get draftSaveFailed => 'Could not save the draft. Please try again.';

  @override
  String get draftPhotosSaveFailed =>
      'The draft is saved, but not all of its photos. Stay on this page and try again.';

  @override
  String get draftLeaveTitle => 'Save as a draft?';

  @override
  String get draftLeaveMessage =>
      'You can finish it later. Only you can see your drafts.';

  @override
  String get draftLeaveKeepEditing => 'Keep editing';

  @override
  String get draftLeaveDiscard => 'Discard changes';

  @override
  String get addEventDateRequired => 'Choose a date.';

  @override
  String draftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drafts',
      one: '$count draft',
    );
    return '$_temp0';
  }
}
