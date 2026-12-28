// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get tabExplore => 'Entdecken';

  @override
  String get tabAdd => 'Hinzufügen';

  @override
  String get tabAccount => 'Konto';

  @override
  String get profileSettingsTitle => 'Einstellungen';

  @override
  String get profileSettingsSubtitle =>
      'Sprache und Orte, die dir wichtig sind';

  @override
  String get profileSettingsLanguageLabel => 'Sprache';

  @override
  String get profileSettingsLanguageDescription =>
      'Sprache wählen oder Geräteeinstellung verwenden.';

  @override
  String get profileLanguageSystemDefault =>
      'Automatisch (Englisch, wenn nicht unterstützt)';

  @override
  String get profileLoadErrorDefault => 'Profil konnte nicht geladen werden.';

  @override
  String get profileRefreshPage => 'Seite neu laden';

  @override
  String get profileRetry => 'Erneut versuchen';

  @override
  String get profileSignInTitle =>
      'Melde dich an, um auf dein Konto zuzugreifen';

  @override
  String get profileSignInSubtitle =>
      'Melde dich an, um deine Spots zu verwalten und Orte zu bewerten.';

  @override
  String get profileSignInButton => 'Anmelden';

  @override
  String get profileOrDivider => 'ODER';

  @override
  String get profileCreateAccount => 'Konto erstellen';

  @override
  String get profileDefaultDisplayName => 'Nutzer';

  @override
  String get profileViewEditSubtitle => 'Profil ansehen und bearbeiten';

  @override
  String get accountSpotListsSubtitle =>
      'Möchte ich besuchen, schon besucht, Spots, die du hinzugefügt hast, und Listen, die du erstellst oder speicherst';

  @override
  String get mySpotsTitle => 'Meine Spots';

  @override
  String get myActivitiesTitle => 'Meine Aktivitäten';

  @override
  String get accountMyActivitiesSubtitle =>
      'Events, bei denen du dabei bist, geplante Sessions und Kalender-Sync';

  @override
  String get myActivitiesHubSignInPrompt =>
      'Melde dich an, um deine Events und Sessions zu sehen';

  @override
  String get mySessionsTitle => 'Meine Sessions';

  @override
  String get myEventsTitle => 'Meine Events';

  @override
  String get accountMyEventsSubtitle =>
      'Events, bei denen du dabei oder interessiert bist';

  @override
  String get eventInterestGoing => 'Dabei';

  @override
  String get eventInterestInterested => 'Interessiert';

  @override
  String get eventInterestAttended => 'Teilgenommen';

  @override
  String eventInterestGoingLabel(int count) {
    return 'Dabei ($count)';
  }

  @override
  String eventInterestInterestedLabel(int count) {
    return 'Interessiert ($count)';
  }

  @override
  String eventInterestAttendedLabel(int count) {
    return 'Teilgenommen ($count)';
  }

  @override
  String get eventInterestDisclaimer =>
      'Keine Anmeldung — Markierungen sind auf diesem Event öffentlich.';

  @override
  String get eventInterestDisclaimerPast =>
      'Keine Anmeldung — nur wer markiert hat, teilgenommen oder interessiert gewesen zu sein.';

  @override
  String get eventInterestPeopleTitle => 'Wer kommt';

  @override
  String get eventInterestPeopleTitlePast => 'Wer da war';

  @override
  String eventInterestPeopleSubtitle(int going, int interested) {
    return '$going dabei · $interested interessiert';
  }

  @override
  String eventInterestPeopleSubtitlePast(int going, int interested) {
    return '$going teilgenommen · $interested interessiert';
  }

  @override
  String eventInterestPeopleStripLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen · sehen, wer kommt',
      one: '1 Person · sehen, wer kommt',
    );
    return '$_temp0';
  }

  @override
  String eventInterestPeopleStripLabelPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen · sehen, wer da war',
      one: '1 Person · sehen, wer da war',
    );
    return '$_temp0';
  }

  @override
  String get eventInterestPeopleViewAll => 'Alle anzeigen';

  @override
  String get eventInterestPeopleEmpty => 'Noch niemand hat Interesse markiert.';

  @override
  String get eventInterestPeopleLoadError =>
      'Wer Interesse markiert hat, konnte nicht geladen werden.';

  @override
  String get eventInterestUpdateFailed =>
      'Dein Interesse konnte nicht gespeichert werden.';

  @override
  String get myEventsSignInPrompt =>
      'Melde dich an, um Events zu sehen, bei denen du dabei oder interessiert bist';

  @override
  String get myEventsEmptyTitle => 'Noch keine Events';

  @override
  String get myEventsEmptyDescription =>
      'Öffne ein Event und tippe auf Dabei oder Interessiert. Das ist keine Anmeldung — es erscheint nur auf dem Event und in dieser Liste.';

  @override
  String get myEventsUpcomingTitle => 'Bevorstehend';

  @override
  String get myEventsPastTitle => 'Vergangen';

  @override
  String get myEventsLoadFailed => 'Deine Events konnten nicht geladen werden.';

  @override
  String get myEventsCalendarTitle => 'Zu deinem Kalender hinzufügen';

  @override
  String get myEventsCalendarDescription =>
      'Abonniere mit einem privaten Link. Deine Events mit Zusagen und Interesse, Check-ins und geplante Sessions bleiben in deiner Kalender-App aktuell.';

  @override
  String get myEventsCalendarOpenMac => 'Zu Apple Kalender hinzufügen';

  @override
  String get myEventsCalendarOpenGoogle => 'Zu Google Kalender hinzufügen';

  @override
  String get myEventsCalendarOpenOutlook => 'Zu Outlook hinzufügen';

  @override
  String get myEventsCalendarCopyUrl => 'URL kopieren';

  @override
  String get myEventsCalendarMacUnavailable =>
      'Die Übergabe an den Apple-Kalender funktioniert auf einem Mac oder iPhone. Nutze hier Google Kalender, Outlook oder URL kopieren.';

  @override
  String get myEventsCalendarRegenerate => 'Link neu erzeugen…';

  @override
  String get myEventsCalendarCopied => 'Kalenderlink kopiert';

  @override
  String get myEventsCalendarFailed =>
      'Kalenderlink konnte nicht geladen werden. Bitte erneut versuchen.';

  @override
  String get myEventsCalendarRegenerateTitle => 'Kalenderlink neu erzeugen?';

  @override
  String get myEventsCalendarRegenerateBody =>
      'Dein bisheriger Kalenderlink funktioniert dann nicht mehr. Bereits abonnierte Kalender werden erst wieder aktualisiert, wenn du den neuen Link hinzufügst.';

  @override
  String get myEventsCalendarRegenerateConfirm => 'Link neu erzeugen';

  @override
  String get spotListsHubSignInPrompt =>
      'Melde dich an, um deine Listen anzusehen und zu verwalten';

  @override
  String get spotListsHubCouldNotLoad =>
      'Listen konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get spotListsHubAddedByYou => 'Von dir hinzugefügt';

  @override
  String publicProfileAddedByUser(String name) {
    return 'Von $name hinzugefügt';
  }

  @override
  String get spotListsHubRatedByYou => 'Von dir bewertet';

  @override
  String publicProfileRatedByUser(String name) {
    return 'Von $name bewertet';
  }

  @override
  String get notificationsTitle => 'Benachrichtigungen';

  @override
  String get notificationPushOpen => 'Öffnen';

  @override
  String get notificationsSubtitle =>
      'Neue Spots in der Nähe, geplante Sessions, Check-ins und andere Updates für dich';

  @override
  String get notificationsEmptyTitle => 'Hier ist noch nichts los';

  @override
  String get notificationsEmptyBody =>
      'Wenn in der Nähe ein neuer Spot dazukommt, jemand eine Session plant oder dort eincheckt, wo du trainierst, siehst du es hier.';

  @override
  String get notificationsLoadError =>
      'Benachrichtigungen konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get notificationsRetry => 'Erneut versuchen';

  @override
  String get notificationsOpenFailedSnackbar =>
      'Diese Benachrichtigung konnte nicht geöffnet werden. Bitte später erneut versuchen.';

  @override
  String get notificationsMarkAllRead => 'Alle als gelesen markieren';

  @override
  String get notificationsMarkAllReadFailed =>
      'Alle konnten nicht als gelesen markiert werden. Bitte erneut versuchen.';

  @override
  String get notificationsMarkAsReadFailed =>
      'Konnte nicht als gelesen markieren. Bitte erneut versuchen.';

  @override
  String get notificationsMarkAsUnreadFailed =>
      'Konnte nicht als ungelesen markieren. Bitte erneut versuchen.';

  @override
  String get notificationsMarkAsUnreadHint =>
      'Lange drücken, um als ungelesen zu markieren';

  @override
  String get notificationsMarkAsReadHint =>
      'Lange drücken, um als gelesen zu markieren';

  @override
  String get notificationsShowAll => 'Alle anzeigen';

  @override
  String get notificationsUnreadOnly => 'Nur ungelesen';

  @override
  String get notificationsEmptyFilteredTitle => 'Alles gelesen';

  @override
  String get notificationsEmptyFilteredBody =>
      'Zurzeit keine ungelesenen Benachrichtigungen.';

  @override
  String get notificationsPushPromptEmptyHelper =>
      'Erfahre von Spots und Check-ins in der Nähe, auch wenn du nicht in der App bist.';

  @override
  String get notificationsPushPromptListTitle =>
      'Alerts in diesem Browser erhalten';

  @override
  String get notificationsPushPromptListTitleDevice =>
      'Alerts auf diesem Gerät erhalten';

  @override
  String get notificationsPushPromptListBody =>
      'Erfahre von Aktivität in der Nähe, auch wenn du nicht in der App bist.';

  @override
  String get notificationsPushPromptTurnOnEmpty =>
      'Alerts für diesen Browser aktivieren';

  @override
  String get notificationsPushPromptTurnOnEmptyDevice =>
      'Alerts für dieses Gerät aktivieren';

  @override
  String get notificationsPushPromptTurnOn => 'Aktivieren';

  @override
  String get notificationsPushPromptNotNow => 'Nicht jetzt';

  @override
  String get notificationsPushPromptBlockedTitle =>
      'Push-Benachrichtigungen sind in diesem Browser blockiert';

  @override
  String get notificationsPushPromptBlockedTitleDevice =>
      'Push-Benachrichtigungen sind auf diesem Gerät blockiert';

  @override
  String get notificationsPushPromptBlockedBody =>
      'Erlaube Benachrichtigungen für Parkour·Spot in den Browser-Einstellungen, um Alerts zu erhalten, wenn du nicht in der App bist.';

  @override
  String get notificationsPushPromptBlockedBodyDevice =>
      'Erlaube Benachrichtigungen für Parkour·Spot in den Geräteeinstellungen, um Alerts zu erhalten, wenn du nicht in der App bist.';

  @override
  String get notificationsPushPromptEnabledSnackbar =>
      'Alerts sind in diesem Browser aktiv.';

  @override
  String get notificationsPushPromptEnabledSnackbarDevice =>
      'Alerts sind auf diesem Gerät aktiv.';

  @override
  String get notificationsTimeUnknown => 'Kürzlich';

  @override
  String notificationsOpenSemantic(String title) {
    return 'Benachrichtigung öffnen: $title';
  }

  @override
  String get notificationsActorSomeone => 'Jemand';

  @override
  String get notificationsSpotUntitled => 'Unbenannter Spot';

  @override
  String get notificationsEventUntitled => 'Unbenanntes Event';

  @override
  String get notificationsListUntitled => 'Unbenannte Liste';

  @override
  String notificationSpotListInviteTitle(String actorName, String listName) {
    return '$actorName hat dich zu $listName eingeladen';
  }

  @override
  String get notificationSpotListInviteBody =>
      'Annehmen für Zugang, oder ablehnen zum Verwerfen.';

  @override
  String get notificationSpotListInviteBodyAccepted =>
      'Du hast diese Einladung angenommen. Tippe, um die Liste zu öffnen.';

  @override
  String get notificationSpotListInviteBodyDeclined =>
      'Du hast diese Einladung abgelehnt.';

  @override
  String get notificationSpotListInviteBodyRevoked =>
      'Diese Einladung ist nicht mehr verfügbar.';

  @override
  String get notificationSpotListInviteStatusAccepted => 'Angenommen';

  @override
  String get notificationSpotListInviteStatusDeclined => 'Abgelehnt';

  @override
  String get notificationSpotListInviteStatusClosed => 'Geschlossen';

  @override
  String notificationSpotListInviteAcceptedTitle(String actorName) {
    return '$actorName hat deine Einladung angenommen';
  }

  @override
  String notificationSpotListInviteAcceptedBody(String listName) {
    return 'Sie können jetzt auf $listName zugreifen.';
  }

  @override
  String notificationNearbyNewSpotTitle(String spotName) {
    return 'Neuer Spot in der Nähe: $spotName';
  }

  @override
  String notificationNearbyNewSpotBody(String actorName) {
    return '$actorName hat einen neuen Parkour-Spot in der Nähe eines deiner gespeicherten Orte hinzugefügt.';
  }

  @override
  String notificationNearbyCheckInTitle(String actorName, String spotName) {
    return '$actorName trainiert gerade bei $spotName';
  }

  @override
  String get notificationNearbyCheckInBody =>
      'Gerade an diesem Spot eingecheckt.';

  @override
  String notificationNearbyTrainingPlanTitle(
    String actorName,
    String spotName,
  ) {
    return '$actorName hat eine Session bei $spotName geplant';
  }

  @override
  String get notificationNearbyTrainingPlanBody =>
      'Öffentliche geplante Session in der Nähe eines deiner gespeicherten Orte.';

  @override
  String notificationTrainingPlanCheckInReminderTitle(String spotName) {
    return 'Zeit für Check-in bei $spotName';
  }

  @override
  String get notificationTrainingPlanCheckInReminderBody =>
      'Deine geplante Session hat begonnen. Tippe zum Einchecken.';

  @override
  String notificationNearbyNewEventTitle(String eventName) {
    return 'Neues Event in der Nähe: $eventName';
  }

  @override
  String get notificationNearbyNewEventBody =>
      'Ein Event wurde in der Nähe eines deiner gespeicherten Orte hinzugefügt.';

  @override
  String get profileModeratorSectionTitle => 'Moderation';

  @override
  String get profileModeratorToolsTitle => 'Moderations-Tools';

  @override
  String get profileModeratorToolsSubtitle =>
      'Eingehende Spot-Meldungen prüfen und bearbeiten';

  @override
  String get profileAdminSectionTitle => 'Administrator';

  @override
  String get profileAdminToolsTitle => 'Admin-Tools';

  @override
  String get profileAdminToolsSubtitle =>
      'Quellen und Verwaltungsaufgaben verwalten';

  @override
  String get profileSignOut => 'Abmelden';

  @override
  String get profileSignOutMessage => 'Möchtest du dich wirklich abmelden?';

  @override
  String get profileCancel => 'Abbrechen';

  @override
  String get profileLocationAlertsTitle => 'Standort-Benachrichtigungen';

  @override
  String get profileNotificationSettingsTitle =>
      'Benachrichtigungseinstellungen';

  @override
  String get profileNotificationSettingsThisDeviceGroupTitle => 'Dieses Gerät';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelper =>
      'Meldungen bleiben in diesem Browser. Andere angemeldete Geräte behalten ihre eigene Einstellung.';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelperDevice =>
      'Meldungen bleiben auf diesem Gerät. Andere angemeldete Geräte behalten ihre eigene Einstellung.';

  @override
  String get profileNotificationSettingsEveryDeviceGroupTitle =>
      'Auf jedem Gerät';

  @override
  String get profileNotificationSettingsEveryDeviceGroupHelper =>
      'Diese gelten überall, wo du angemeldet bist.';

  @override
  String get profilePushNotificationsThisDeviceTitle =>
      'Push-Benachrichtigungen';

  @override
  String get profilePushNotificationsUnsupported =>
      'Push-Benachrichtigungen werden in diesem Browser nicht unterstützt.';

  @override
  String get profilePushNotificationsUnsupportedDevice =>
      'Push-Benachrichtigungen werden auf diesem Gerät nicht unterstützt.';

  @override
  String get profilePushNotificationsLoading =>
      'Push-Benachrichtigungsstatus für dieses Gerät wird geprüft…';

  @override
  String get profilePushNotificationsPermissionDenied =>
      'Die Push-Berechtigung ist in den Browser-Einstellungen für diese Website blockiert.';

  @override
  String get profilePushNotificationsPermissionDeniedDevice =>
      'Die Push-Berechtigung ist in den Geräteeinstellungen für diese App blockiert.';

  @override
  String get profilePushNotificationsPermissionNotDetermined =>
      'Aktiviere dies, um die Berechtigung anzufragen und diesen Browser anzumelden.';

  @override
  String get profilePushNotificationsPermissionNotDeterminedDevice =>
      'Aktiviere dies, um die Berechtigung anzufragen und dieses Gerät anzumelden.';

  @override
  String get profilePushNotificationsEnabled =>
      'Dieser Browser ist angemeldet und kann Push-Benachrichtigungen erhalten.';

  @override
  String get profilePushNotificationsEnabledDevice =>
      'Dieses Gerät ist angemeldet und kann Push-Benachrichtigungen erhalten.';

  @override
  String get profilePushNotificationsPermissionGrantedButOff =>
      'Die Berechtigung ist erteilt, aber dieser Browser ist derzeit abgemeldet.';

  @override
  String get profilePushNotificationsPermissionGrantedButOffDevice =>
      'Die Berechtigung ist erteilt, aber dieses Gerät ist derzeit abgemeldet.';

  @override
  String get profilePushNotificationsUnknown =>
      'Push-Status ist gerade nicht verfügbar. Versuche es in Kürze erneut.';

  @override
  String get profilePushNotificationsError =>
      'Push-Benachrichtigungen konnten in diesem Browser nicht aktualisiert werden. Bitte erneut versuchen.';

  @override
  String get profilePushNotificationsErrorDevice =>
      'Push-Benachrichtigungen konnten auf diesem Gerät nicht aktualisiert werden. Bitte erneut versuchen.';

  @override
  String get profilePushNotificationsDisableTitle =>
      'Push-Benachrichtigungen ausschalten?';

  @override
  String get profilePushNotificationsDisableMessage =>
      'Auf diesem Browser erhältst du keine Banner mehr. Benachrichtigungen in der App erscheinen weiterhin.';

  @override
  String get profilePushNotificationsDisableMessageDevice =>
      'Auf diesem Gerät erhältst du keine Banner mehr. Benachrichtigungen in der App erscheinen weiterhin.';

  @override
  String get profilePushNotificationsDisableConfirm => 'Ausschalten';

  @override
  String get profileLocationAlertsDescription =>
      'Lege fest, welche Standorte für Benachrichtigungen in der Nähe verwendet werden – z. B. für Check-ins, neue Spots, geplante Sessions und Events.';

  @override
  String get profileLocationAlertsShareLastKnownTitle =>
      'Letzter bekannter Standort';

  @override
  String get profileLocationAlertsShareLastKnownSubtitle =>
      'Wenn diese Option aktiviert ist, wird dieser Standort in der Cloud gespeichert, um Benachrichtigungen in der Nähe zu erhalten.';

  @override
  String get profileLocationAlertsShareLastKnownOnSubtitle =>
      'Deaktiviere diese Option, um diesen Standort nicht mehr zu speichern.';

  @override
  String profileLocationAlertsLastKnownActiveSubtitle(String details) {
    return '$details. Deaktiviere diese Option, um diesen Standort nicht mehr zu speichern.';
  }

  @override
  String get profileLocationAlertsLastKnownLabel =>
      'Letzter bekannter Standort';

  @override
  String get profileLocationAlertsNotifyNewSpotsTitle =>
      'Benachrichtigung über neue Spots in der Nähe';

  @override
  String get profileLocationAlertsNotifyNewSpotsSubtitle =>
      'Erhalte eine Benachrichtigung, wenn jemand einen Spot innerhalb des Umkreises eines aktiven gespeicherten Orts oder deines letzten bekannten Standorts hinzufügt.';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsTitle =>
      'Benachrichtigung über Check-ins in der Nähe';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsSubtitle =>
      'Erhalte eine Benachrichtigung, wenn jemand an einem Spot innerhalb des Umkreises eines aktiven gespeicherten Orts oder deines letzten bekannten Standorts eincheckt.';

  @override
  String get profileLocationAlertsNotifyTrainingPlansTitle =>
      'Benachrichtigung bei geplanten Sessions in der Nähe';

  @override
  String get profileLocationAlertsNotifyTrainingPlansSubtitle =>
      'Erhalte eine Benachrichtigung, wenn jemand eine öffentliche geplante Session an einem Spot innerhalb des Umkreises eines aktiven gespeicherten Orts oder deines letzten bekannten Standorts teilt.';

  @override
  String get profileLocationAlertsNotifyEventsTitle =>
      'Benachrichtigung über Events in der Nähe';

  @override
  String get profileLocationAlertsNotifyEventsSubtitle =>
      'Erhalte eine Benachrichtigung, wenn ein Event innerhalb des Umkreises eines aktiven gespeicherten Orts oder deines letzten bekannten Standorts hinzugefügt wird.';

  @override
  String get profileTrainingPlanCheckInReminderTitle =>
      'Erinnerung zum Einchecken bei geplanten Sessions';

  @override
  String get profileTrainingPlanCheckInReminderSubtitle =>
      'Erhalte eine Erinnerung, wenn dein geplantes Zeitfenster begonnen hat und du an diesem Spot noch nicht eingecheckt bist.';

  @override
  String get profileNotificationSettingsEmailGroupTitle => 'E-Mail';

  @override
  String profileNotificationSettingsEmailGroupHelper(String email) {
    return 'Geht an $email.';
  }

  @override
  String get profileEmailNewsletterTitle => 'Newsletter-E-Mails';

  @override
  String get profileEmailNewsletterSubtitle =>
      'Ab und zu, etwa dein Jahresrückblick. Kein Spam, und du kannst sie jederzeit abbestellen.';

  @override
  String get profileLocationAlertsSavedLocationsTitle =>
      'Meine Orte von Interesse';

  @override
  String get profileLocationAlertsAddLocationButton => 'Hinzufügen';

  @override
  String get profileLocationAlertsNoLocationsEnabledWarning =>
      'Du erhältst keine standortbasierten Benachrichtigungen, bis du den letzten bekannten Standort aktivierst oder mindestens einen gespeicherten Ort einschaltest.';

  @override
  String get profileLocationAlertsEmptyState =>
      'Noch keine gespeicherten Orte. Füge z. B. Zuhause oder Arbeit hinzu.';

  @override
  String get profileLocationAlertsDefaultLabel => 'Gespeicherter Ort';

  @override
  String get profileLocationAlertsDisableTooltip => 'Deaktivieren';

  @override
  String get profileLocationAlertsEnableTooltip => 'Aktivieren';

  @override
  String get profileLocationAlertsEditTooltip => 'Bearbeiten';

  @override
  String get profileLocationAlertsDeleteTooltip => 'Löschen';

  @override
  String get profileLocationAlertsDeleteTitle => 'Gespeicherten Ort löschen?';

  @override
  String profileLocationAlertsDeleteMessage(String label) {
    return 'Möchtest du $label wirklich löschen?';
  }

  @override
  String get profileLocationAlertsDeleteConfirmButton => 'Löschen';

  @override
  String get profileLocationAlertsDialogAddTitle => 'Ort hinzufügen';

  @override
  String get profileLocationAlertsDialogEditTitle => 'Ort bearbeiten';

  @override
  String get profileLocationAlertsDialogEditLastKnownTitle =>
      'Letzten bekannten Standort bearbeiten';

  @override
  String get profileLocationAlertsLabelFieldLabel => 'Bezeichnung';

  @override
  String get profileLocationAlertsLabelFieldPlaceholder => 'Zuhause';

  @override
  String get profileLocationAlertsEnabledLabel => 'Aktiviert';

  @override
  String get profileLocationAlertsRadiusFieldLabel => 'Umkreis';

  @override
  String profileLocationAlertsRadiusOption(int km) {
    return '$km km';
  }

  @override
  String get profileLocationAlertsLabelRequired =>
      'Bitte gib eine Bezeichnung ein';

  @override
  String get profileLocationAlertsLocationRequired =>
      'Bitte wähle einen Ort auf der Karte';

  @override
  String get profileLocationAlertsSaveButton => 'Speichern';

  @override
  String get profileAboutIntro =>
      'Parkour·Spot ist eine Community-App zum Entdecken und Teilen von Parkour- und Freerunning-Spots weltweit. Wir machen es einfach, gute Orte zu finden—egal, wo du trainierst.';

  @override
  String get profileAboutSite => 'Mehr über Parkour·Spot';

  @override
  String get profileCouldNotOpenLink => 'Link konnte nicht geöffnet werden';

  @override
  String get profileViewSourceCode => 'Quellcode ansehen';

  @override
  String get profileContactUs => 'Kontakt';

  @override
  String get entityNotFoundShrineRip => 'RIP';

  @override
  String get entityNotFoundShrineName => 'Vauxhall Maze';

  @override
  String get entityNotFoundShrineMeta => 'London · abgerissen 2015';

  @override
  String get entityNotFoundShrineAlt =>
      'Betonvorsprünge und Mauern des ehemaligen Vauxhall Maze Spots in London, 2015 abgerissen.';

  @override
  String get entityNotFoundLede =>
      'Dieser Link ist auf Parkour·Spot nicht vorhanden—oder war es nie. Erkunde weiter von hier.';

  @override
  String get entityNotFoundContactPrefix => 'Wenn das falsch wirkt, ';

  @override
  String get entityNotFoundContactLink => 'kontaktiere uns';

  @override
  String get entityNotFoundEventShrineRip => 'RIP';

  @override
  String get entityNotFoundEventShrineName => '4 The Love of Movement';

  @override
  String get entityNotFoundEventShrineMeta => '4TLOM · zuletzt 2023';

  @override
  String get entityNotFoundEventShrineAlt =>
      'Vorschaubild von 4 The Love of Movement, einem Parkour-Event, das zuletzt 2023 stattfand.';

  @override
  String get profileReportIssue => 'Problem melden';

  @override
  String get profileInstallBannerTitle => 'Parkour·Spot-App installieren';

  @override
  String get profileInstallBannerSubtitle => 'Die volle App-Erfahrung nutzen';

  @override
  String get profileInstallDialogTitle => 'Parkour·Spot installieren';

  @override
  String profileInstallIntro(String device, String browser) {
    return 'Um Parkour·Spot auf deinem $device zu installieren, öffne diese Seite in $browser und folge diesen Schritten:';
  }

  @override
  String get profileInstallDeviceIphone => 'iPhone';

  @override
  String get profileInstallDeviceAndroid => 'Android-Gerät';

  @override
  String get profileInstallIosStep1 => 'Tippe unten auf den Teilen-Button';

  @override
  String get profileInstallIosStep2 =>
      'Scrolle nach unten und tippe auf „Zum Home-Bildschirm“';

  @override
  String get profileInstallIosStep3 => 'Tippe oben rechts auf „Hinzufügen“';

  @override
  String get profileInstallIosStep4 =>
      'Die App erscheint auf deinem Home-Bildschirm!';

  @override
  String get profileInstallAndroidStep1 => 'Tippe oben rechts auf das Menü (⋯)';

  @override
  String get profileInstallAndroidStep2 =>
      'Tippe auf „Zum Startbildschirm hinzufügen“';

  @override
  String get profileInstallAndroidStep3 => 'Tippe auf „App installieren“';

  @override
  String get profileInstallAndroidStep4 =>
      'Die App erscheint auf deinem Startbildschirm!';

  @override
  String get profileInstallGotIt => 'Verstanden';

  @override
  String get exploreMetaDefaultTitle => 'Parkour·Spot';

  @override
  String get exploreMetaDefaultDescription =>
      'Entdecke, kartiere und teile die besten Parkour-Spots weltweit mit Community-Fotos, Bewertungen und lokalen Tipps für dein nächstes Training.';

  @override
  String exploreMetaTitleCityCountry(String city, String country) {
    return 'Die besten Parkour-Spots in $city, $country';
  }

  @override
  String exploreMetaDescriptionCityCountry(String city, String country) {
    return 'Entdecke die besten Parkour-Spots in $city, $country. Finde Trainingsorte, teile deine Lieblings-Spots und vernetze dich mit der Parkour-Community.';
  }

  @override
  String exploreMetaTitleCountry(String country) {
    return 'Die besten Parkour-Spots in $country';
  }

  @override
  String exploreMetaDescriptionCountry(String country) {
    return 'Entdecke die besten Parkour-Spots in $country. Finde Trainingsorte, teile deine Lieblings-Spots und vernetze dich mit der Parkour-Community.';
  }

  @override
  String get exploreAddSpotTitle => 'Neuen Spot hinzufügen';

  @override
  String get exploreAddSpotSubtitle =>
      'Teile deine Lieblings-Parkour-Spots mit der Community';

  @override
  String get exploreSignInToAddSpot =>
      'Melde dich an, um Spots und Events hinzuzufügen';

  @override
  String get exploreSignInToAddSubtitle =>
      'Trage neue Spots bei oder reiche Event-Vorschläge zur Moderation ein.';

  @override
  String get addHubHeading => 'Was möchtest du hinzufügen?';

  @override
  String get addHubSubtitle => 'Teile dein Wissen auf der Community-Karte.';

  @override
  String get addHubSpotTitle => 'Neuen Spot hinzufügen';

  @override
  String get addHubSpotDescription =>
      'Setze einen Pin, füge Fotos hinzu und bringe einen neuen Trainings-Spot auf die Karte.';

  @override
  String get addHubSpotPublishBadge => 'Sofort live auf der Karte';

  @override
  String get addHubSpotButton => 'Neuen Spot hinzufügen';

  @override
  String get addHubEventTitle => 'Neues Event hinzufügen';

  @override
  String get addHubEventDescription =>
      'Schlage ein Jam, Meetup oder Training vor, damit andere es finden.';

  @override
  String get addHubEventModerationBadge => 'Von Moderatoren geprüft';

  @override
  String get addHubEventButton => 'Neues Event hinzufügen';

  @override
  String get addHubSignInTitle => 'Anmelden und mitmachen';

  @override
  String get addHubSignInSubtitle =>
      'Kostenloses Konto. Füge Spots zur Karte hinzu oder schlage Events für die Community vor.';

  @override
  String get exploreLoadingProfile => 'Profil wird geladen…';

  @override
  String get exploreSearchHint => 'Ort oder Spot suchen…';

  @override
  String get explorePickerTitleLocation => 'Standort wählen';

  @override
  String get explorePickerTitleSpots => 'Spot wählen';

  @override
  String get explorePickerTitleEvents => 'Event auswählen';

  @override
  String get explorePickerTitleSpotsAndEvents => 'Spot oder Event auswählen';

  @override
  String get explorePickerTitleEventWhere => 'Ort oder Spots wählen';

  @override
  String get explorePickerSearchHintEvents => 'Ort oder Event suchen…';

  @override
  String get explorePickerSearchHintLocation => 'Ort suchen…';

  @override
  String get explorePickerConfirmSelect => 'Auswählen';

  @override
  String get explorePickerConfirmAdd => 'Hinzufügen';

  @override
  String get explorePickerReplaceSpotsTitle => 'Diesen Ort verwenden?';

  @override
  String explorePickerReplaceSpotsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Das ersetzt $count ausgewählte Spots.',
      one: 'Das ersetzt den ausgewählten Spot.',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerKeepSpots => 'Spots behalten';

  @override
  String get explorePickerUseLocation => 'Ort verwenden';

  @override
  String get explorePickerReplaceLocationBody => 'Das ersetzt den genauen Ort.';

  @override
  String get explorePickerKeepLocation => 'Ort behalten';

  @override
  String get explorePickerUseSpotInstead => 'Spot hinzufügen';

  @override
  String get explorePickerEventWhereHint =>
      'Wähle einen genauen Ort oder einen oder mehrere Spots.';

  @override
  String explorePickerEventWhereReplacesListHint(String name) {
    return 'Wenn du einen Ort oder Spots wählst, wird $name ersetzt.';
  }

  @override
  String explorePickerEventWhereListLinked(String name) {
    return 'Verknüpfte Liste: $name';
  }

  @override
  String get explorePickerEventWhereNone => 'Noch nichts ausgewählt.';

  @override
  String get explorePickerEventWherePin => 'Genauer Ort festgelegt.';

  @override
  String explorePickerEventWhereSpots(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spots ausgewählt',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerMultiSpotsHint =>
      'Tippe Spots auf der Karte an, um sie hinzuzufügen. Bestätige, wenn du fertig bist.';

  @override
  String explorePickerMultiSpotsSummary(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spots ausgewählt',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerConfirmDone => 'Fertig';

  @override
  String get explorePickerAlreadyAdded => 'Hinzugefügt';

  @override
  String explorePickerDone(int count) {
    return 'Fertig ($count)';
  }

  @override
  String get explorePickerLoading => 'Karte wird geladen…';

  @override
  String get exploreFilterBy => 'Spots filtern nach';

  @override
  String get exploreFilterHasImages => 'Mit Fotos';

  @override
  String get exploreFilterAmenities => 'Attribute';

  @override
  String get exploreFilterSources => 'Quellen';

  @override
  String get exploreSpotPhotosTitle => 'Fotos';

  @override
  String get exploreSpotAccessTitle => 'Zugang';

  @override
  String get exploreSpotFacilitiesTitle => 'Ausstattung';

  @override
  String get exploreFacilitiesMatchAllHint =>
      'Alle ausgewählten müssen vorhanden sein';

  @override
  String get exploreAttributesMatchAnyHint => 'Eine der ausgewählten reicht';

  @override
  String get exploreGoodForSegment => 'Geeignet für';

  @override
  String get exploreSpotFeaturesSegment => 'Features';

  @override
  String get exploreSpotSourceLabel => 'Spot-Quelle';

  @override
  String get exploreSourcesLoadError => 'Quellen konnten nicht geladen werden';

  @override
  String get exploreAllSources => 'Alle Quellen';

  @override
  String get exploreParkourSpotNative => 'Parkour·Spot (Native)';

  @override
  String get exploreAllFolders => 'Alle Ordner';

  @override
  String exploreLocationError(String error) {
    return 'Standort konnte nicht ermittelt werden: $error';
  }

  @override
  String get exploreCloseTooltip => 'Schließen';

  @override
  String get exploreClearSearchTooltip => 'Leeren';

  @override
  String get exploreFiltersTooltip => 'Filter';

  @override
  String get exploreFindingLocation => 'Standort wird gesucht…';

  @override
  String get exploreAddSpotHereTitle => 'Spot an diesem Ort hinzufügen?';

  @override
  String exploreMapRankedTotalBar(int total) {
    return '$total Spots';
  }

  @override
  String exploreMapSpotsFoundLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spots gefunden',
      one: '1 Spot gefunden',
    );
    return '$_temp0';
  }

  @override
  String exploreMapBestShownParenthetical(int count) {
    return ' ($count beste angezeigt)';
  }

  @override
  String get spotCardUpcomingEventBadge => 'Event';

  @override
  String get exploreNoSpotsSearch => 'Keine Spots gefunden';

  @override
  String get exploreNoSpotsArea => 'Keine Spots in diesem Gebiet';

  @override
  String get exploreNoSpotsFiltersHint =>
      'Filter können Spots ausblenden. Setze sie zurück, um mehr zu sehen.';

  @override
  String get exploreNoSpotsMapHint =>
      'Verschiebe die Karte, um andere Gebiete zu erkunden';

  @override
  String get exploreNoSpotsAddSuggestion =>
      'Fehlt ein Spot, den du erwartet hast? Füge ihn für die Community hinzu.';

  @override
  String get exploreRefreshMapTooltip =>
      'Spots in der aktuellen Ansicht aktualisieren';

  @override
  String get exploreSwitchToMap => 'Zur Karte';

  @override
  String get exploreSwitchToSatellite => 'Zu Satellit';

  @override
  String get exploreLocationPermissionDenied => 'Standortzugriff verweigert';

  @override
  String get exploreCenterOnMyLocation => 'Auf meinen Standort zentrieren';

  @override
  String get mapResetOrientation =>
      'Karte nach Norden ausrichten und Neigung zurücksetzen';

  @override
  String get exploreFiltersDialogTitle => 'Filter';

  @override
  String get exploreClearFilters => 'Zurücksetzen';

  @override
  String get exploreClearFiltersAction => 'Filter zurücksetzen';

  @override
  String get exploreDoneFilters => 'Fertig';

  @override
  String exploreDoneFiltersWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fertig · $count Spots',
      one: 'Fertig · 1 Spot',
    );
    return '$_temp0';
  }

  @override
  String exploreSpotCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spots',
      one: '$count Spot',
    );
    return '$_temp0';
  }

  @override
  String get exploreSpotsLoadingLabel => 'Spots';

  @override
  String exploreCommunityCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktivitäten',
      one: '1 Aktivität',
    );
    return '$_temp0';
  }

  @override
  String get exploreCommunityLoadingLabel => 'Aktivitäten';

  @override
  String get exploreNoCommunityArea =>
      'Keine aktuelle Aktivität in diesem Gebiet';

  @override
  String get exploreNoCommunityAreaHint =>
      'Checke ein, plane eine Session oder füge einen Spot hinzu, um loszulegen';

  @override
  String get exploreNoEventsAddSuggestion =>
      'Fehlt ein Event, das du erwartet hast? Füge es für die Community hinzu.';

  @override
  String get communityStreamFilterAll => 'Alle';

  @override
  String get communityStreamFilterEvents => 'Events';

  @override
  String get communityStreamFilterSessions => 'Sessions';

  @override
  String get communityStreamFilterContributions => 'Beiträge';

  @override
  String get communityStreamFilterTooltip => 'Aktivitäten filtern';

  @override
  String get communityStreamFilterEmptyEvents =>
      'Keine aktuellen Events in diesem Gebiet';

  @override
  String get communityStreamFilterEmptySessions =>
      'Keine aktuellen Sessions in diesem Gebiet';

  @override
  String get communityStreamFilterEmptyContributions =>
      'Keine aktuellen Beiträge in diesem Gebiet';

  @override
  String get communityStreamFilterEmptyHint =>
      'Probiere einen anderen Filter oder verschiebe die Karte';

  @override
  String get communityStreamLoadFailed =>
      'Community-Aktivität konnte nicht geladen werden';

  @override
  String get communityStreamRetry => 'Erneut versuchen';

  @override
  String communityStreamShowEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frühere Aktivitäten anzeigen',
      one: '1 frühere Aktivität anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowEarlierGeneric =>
      'Frühere Aktivitäten anzeigen';

  @override
  String communityStreamShowMoreUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere bevorstehende anzeigen',
      one: '1 weiteres bevorstehendes anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowMoreUpcomingGeneric =>
      'Weitere bevorstehende anzeigen';

  @override
  String communityStreamPastHistoryLimit(int days) {
    return 'Es wird nur Aktivität der letzten $days Tage angezeigt';
  }

  @override
  String get communityStreamNowDivider => 'jetzt';

  @override
  String get communityStreamJumpToNow => 'Zu jetzt springen';

  @override
  String get communityStreamAnonymousActor => 'Jemand';

  @override
  String get communityStreamSpotFallback => 'Spot';

  @override
  String communityStreamSpotAdded(String name) {
    return '$name hat diesen neuen Spot hinzugefügt';
  }

  @override
  String communityStreamPhotoAdded(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Fotos',
      one: 'ein neues Foto',
    );
    return '$name hat $_temp0 zu diesem Spot hinzugefügt';
  }

  @override
  String communityStreamCheckedIn(String name) {
    return '$name hat an diesem Spot eingecheckt';
  }

  @override
  String communityStreamCheckedInUntil(String until) {
    return 'Hier bis $until';
  }

  @override
  String communityStreamPlanningToTrain(String name) {
    return '$name plant eine Session an diesem Spot';
  }

  @override
  String communityStreamSpotRated(String name) {
    return '$name hat diesen Spot bewertet';
  }

  @override
  String get communityStreamEventHappeningNow =>
      'Dieses Event findet gerade statt';

  @override
  String get communityStreamEventUpcoming => 'Dieses Event steht bevor';

  @override
  String get communityStreamEventPast => 'Dieses Event ist beendet';

  @override
  String communityStreamEventGoing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen kommen',
      one: '1 Person kommt',
      zero: 'Noch niemand hat Zusage gegeben',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen haben teilgenommen',
      one: '1 Person hat teilgenommen',
      zero: 'Niemand hat Teilnahme markiert',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interessiert',
      one: '1 interessiert',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventWereInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waren interessiert',
      one: '1 war interessiert',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamJustNow => 'gerade eben';

  @override
  String communityStreamMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Min.',
      one: 'vor 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String communityStreamHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Stunden',
      one: 'vor 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Min.',
      one: 'in 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Stunden',
      one: 'in 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get explorePwaBannerInstall => 'Installieren';

  @override
  String get addSpotPickImagesFailed =>
      'Bilder konnten nicht ausgewählt werden. Bitte erneut versuchen.';

  @override
  String get addSpotTakePhotoFailed =>
      'Foto konnte nicht aufgenommen werden. Bitte erneut versuchen.';

  @override
  String get addSpotNeedPhoto =>
      'Bitte lade mindestens ein Foto des Spots hoch';

  @override
  String get addSpotNeedLocation =>
      'Warte auf den Standort oder wähle einen Ort auf der Karte';

  @override
  String addSpotCreateError(String error) {
    return 'Spot konnte nicht erstellt werden: $error';
  }

  @override
  String get addSpotNameLabel => 'Spot-Name *';

  @override
  String get addSpotNameRequired => 'Bitte gib einen Spot-Namen ein';

  @override
  String get addSpotDescriptionLabel => 'Beschreibung';

  @override
  String get addSpotDescriptionRequired => 'Bitte gib eine Beschreibung ein';

  @override
  String get addSpotDescriptionMinLength =>
      'Die Beschreibung muss mindestens 10 Zeichen haben';

  @override
  String get addSpotCreating => 'Spot wird hinzugefügt…';

  @override
  String get addSpotCreateButton => 'Spot hinzufügen';

  @override
  String get addSpotLocationSectionTitle => 'Spot-Standort wählen';

  @override
  String get addSpotGettingLocation => 'Standort wird ermittelt…';

  @override
  String get addSpotLocationNotAvailable => 'Standort nicht verfügbar';

  @override
  String get addSpotPickLocationHint => 'Ort wählen';

  @override
  String get addSpotImagesSectionTitle => 'Spot-Bilder wählen';

  @override
  String get addSpotGalleryButton => 'Galerie';

  @override
  String get addSpotCameraButton => 'Kamera';

  @override
  String get addSpotGoodForTitle => 'Geeignet für';

  @override
  String get addSpotGoodForSubtitle =>
      'Welche Parkour-Fähigkeiten kann man hier trainieren?';

  @override
  String get addSpotFeaturesTitle => 'Spot-Features';

  @override
  String get addSpotFeaturesSubtitle =>
      'Welche körperlichen Merkmale hat dieser Spot?';

  @override
  String get addSpotAccessTitle => 'Spot-Zugang';

  @override
  String get addSpotAccessSubtitle => 'Wie ist der Zugang zu diesem Spot?';

  @override
  String get addSpotFacilitiesFormTitle => 'Spot-Ausstattung';

  @override
  String get addSpotFacilitiesSubtitle =>
      'Welche Annehmlichkeiten gibt es an diesem Spot?';

  @override
  String get addSpotLongPressHintSkill =>
      'Lange auf eine Fähigkeit drücken für mehr Infos';

  @override
  String get addSpotLongPressHintFeature =>
      'Lange auf ein Feature drücken für mehr Infos';

  @override
  String get addSpotLongPressHintFacility =>
      'Lange auf eine Ausstattung drücken für mehr Infos';

  @override
  String get addSpotPickLocationAppBarTitle => 'Ort wählen';

  @override
  String get addSpotTipLongPressMobile =>
      'Tipp: Du kannst Spots auch auf der Explore-Karte per langem Tippen auf einen Ort hinzufügen.';

  @override
  String get addSpotTipRightClickDesktop =>
      'Tipp: Du kannst Spots auch auf der Explore-Karte per Rechtsklick auf einen Ort hinzufügen.';

  @override
  String get addEventTipLongPressMobile =>
      'Tipp: Du kannst Events auch auf der Explore-Karte per langem Tippen auf einen Ort hinzufügen.';

  @override
  String get addEventTipRightClickDesktop =>
      'Tipp: Du kannst Events auch auf der Explore-Karte per Rechtsklick auf einen Ort hinzufügen.';

  @override
  String get addSpotUseThisLocation => 'Diesen Ort verwenden';

  @override
  String get addSpotDirectionsTooltip => 'Route';

  @override
  String get addSpotGettingAddress => 'Adresse wird geladen…';

  @override
  String get addEventTitle => 'Neues Event hinzufügen';

  @override
  String get addEventTitleLabel => 'Event-Titel *';

  @override
  String get addEventTitleRequired => 'Titel ist erforderlich.';

  @override
  String get addEventTitleTooLong => 'Titel ist zu lang.';

  @override
  String get addEventDescriptionLabel => 'Beschreibung';

  @override
  String get addEventDescriptionTooLong => 'Beschreibung ist zu lang.';

  @override
  String get addEventWebsiteLabel => 'Website-URL';

  @override
  String get addEventWebsiteHint => 'https://example.com';

  @override
  String get addEventPhotosSectionTitle => 'Event-Bilder wählen';

  @override
  String get addEventAllDay => 'Ganztägiges Event';

  @override
  String get addEventTimezoneLabel => 'Zeitzone';

  @override
  String get addEventStartLabel => 'Start';

  @override
  String get addEventEndLabel => 'Ende';

  @override
  String get addEventEndNotSet => 'Nicht festgelegt';

  @override
  String get addEventClearEndTooltip => 'Ende löschen';

  @override
  String get addEventSchedulePickStartDate => 'Startdatum wählen';

  @override
  String get addEventSchedulePickStartTime => 'Startzeit wählen';

  @override
  String get addEventSchedulePickEndDateOptional => 'Enddatum wählen';

  @override
  String get addEventSchedulePickEndTimeOptional => 'Endzeit wählen';

  @override
  String get addEventScheduleSkipEnd => 'Überspringen';

  @override
  String get addEventScheduleLabel => 'Daten';

  @override
  String get addEventLinkingSectionTitle => 'Verknüpfung';

  @override
  String get addEventWhereSectionTitle => 'Event-Standort wählen';

  @override
  String get addEventWhenSectionTitle => 'Event-Zeitplan wählen';

  @override
  String get addEventAddressNeedsResolve =>
      'Tippe auf das Suchsymbol neben dem Adressfeld, um die Eingabe zu bestätigen, oder wähle einen Ort auf der Karte.';

  @override
  String get addEventLinkSpotButton => 'Spot verknüpfen';

  @override
  String addEventLinkedSpotLabel(String name) {
    return 'Spot: $name';
  }

  @override
  String addEventLinkedSpotListLabel(String name) {
    return 'Spot-Liste: $name';
  }

  @override
  String get addEventLocationNotSet => 'Standort nicht festgelegt';

  @override
  String get addEventExactLocationSet => 'Kartenort festgelegt';

  @override
  String get addEventLocationSectionTitle => 'Ort';

  @override
  String get addEventLocationSectionHint =>
      'Wähle eines: einen oder mehrere Spots, eine oder mehrere Spotlisten oder einen Kartenort.';

  @override
  String get addEventWhereModeLocation => 'Kartenort';

  @override
  String get addEventWhereModeSpots => 'Spots';

  @override
  String get addEventWhereModeLists => 'Spotlisten';

  @override
  String get addEventChooseOnMapHint => 'Auf der Karte wählen';

  @override
  String get addEventChooseSpotsHint => 'Spots wählen';

  @override
  String get addEventChooseListsHint => 'Spotlisten wählen';

  @override
  String get addEventSpotsNotSet => 'Keine Spots verknüpft';

  @override
  String get addEventListsNotSet => 'Keine Spotliste verknüpft';

  @override
  String get addEventLinkListButton => 'Spotliste hinzufügen';

  @override
  String get addEventAddAnotherListButton => 'Weitere Liste hinzufügen';

  @override
  String get addEventWhereSwitchTitle => 'Standorttyp ändern?';

  @override
  String get addEventWhereSwitchConfirm => 'Ändern';

  @override
  String get addEventWhereSwitchClearsSpots =>
      'Deine verknüpften Spots werden entfernt.';

  @override
  String get addEventWhereSwitchClearsLists =>
      'Deine verknüpften Spotlisten werden entfernt.';

  @override
  String get addEventWhereSwitchClearsLocation =>
      'Dein Kartenort wird entfernt.';

  @override
  String get addEventWhereReplacedSpots =>
      'Der genaue Ort hat die verknüpften Spots ersetzt.';

  @override
  String get addEventWhereReplacedLocation =>
      'Verknüpfte Spots haben den genauen Ort ersetzt.';

  @override
  String get addEventWhereReplacedWithList =>
      'Die Spotliste hat den bisherigen Ort ersetzt.';

  @override
  String addEventWhereReplacedListWithLocation(String name) {
    return 'Der genaue Ort hat $name ersetzt.';
  }

  @override
  String addEventWhereReplacedListWithSpots(String name) {
    return 'Verknüpfte Spots haben $name ersetzt.';
  }

  @override
  String get addEventAddressLabel => 'Genaue Adresse';

  @override
  String get addEventAddressHint => 'Straße, Hausnummer, Stadt';

  @override
  String get addEventUseAddressButton => 'Adresse verwenden';

  @override
  String get addEventPickLocationButton => 'Auf Karte wählen';

  @override
  String get addEventClearAddressTooltip => 'Adresse löschen';

  @override
  String get addEventAddressRequiredToResolve =>
      'Gib eine Adresse ein, die gesucht werden soll.';

  @override
  String get addEventAddressNotFound =>
      'Für diese Adresse konnten keine Koordinaten gefunden werden.';

  @override
  String get addEventPickLocationHint => 'Wähle einen Standort auf der Karte.';

  @override
  String get addEventClearLocationTooltip => 'Standort löschen';

  @override
  String get addEventPickLocationTooltip => 'Standort wählen';

  @override
  String addEventApproxCoordinates(String latitude, String longitude) {
    return 'Ca. $latitude, $longitude';
  }

  @override
  String get addEventSubmitting => 'Wird eingereicht…';

  @override
  String get addEventSubmitButton => 'Zur Prüfung einreichen';

  @override
  String get addEventWebsiteInvalid =>
      'Die Website-URL muss eine gültige http(s)-URL sein.';

  @override
  String get addEventEndBeforeStart =>
      'Endzeit darf nicht vor der Startzeit liegen.';

  @override
  String get addEventNeedLocationOrLink => 'Standort ist erforderlich.';

  @override
  String addEventMaxPhotos(int count) {
    return 'Maximal $count Fotos erlaubt.';
  }

  @override
  String get addEventUploadPhotosFailed =>
      'Fotos konnten nicht hochgeladen werden. Bitte erneut versuchen.';

  @override
  String get addEventSubmitFailed =>
      'Event-Vorschlag konnte nicht eingereicht werden.';

  @override
  String get addEventSubmitSuccess =>
      'Event an die Moderatoren-Warteschlange gesendet.';

  @override
  String get noImagesYet => 'Noch keine Bilder';

  @override
  String get spotCardNoDescription => 'Noch keine Beschreibung';

  @override
  String get spotCardPartOfPrefix => 'Teil von ';

  @override
  String get spotCardRemoveFromListTooltip => 'Aus Liste entfernen';

  @override
  String get spotCardCopiedToClipboard => 'Spot in die Zwischenablage kopiert!';

  @override
  String spotCardShareFailed(String error) {
    return 'Spot konnte nicht geteilt werden: $error';
  }

  @override
  String get spotCardRemovedFromSource => 'Aus Quelle entfernt';

  @override
  String get spotCheckInUnnamedPerson => 'Diese Person';

  @override
  String spotCheckInTooltipPublic(String name, String time) {
    return '$name ist gerade hier bis $time';
  }

  @override
  String spotCheckInTooltipPrivate(String time) {
    return 'Du bist gerade hier bis $time — nur du siehst diesen Check-in';
  }

  @override
  String spotTrainingPlanTooltipPublic(String name, String timeRange) {
    return '$name plant hier eine Session $timeRange';
  }

  @override
  String spotTrainingPlanTooltipPrivate(String timeRange) {
    return 'Du planst hier eine Session $timeRange — nur du siehst diese Session';
  }

  @override
  String spotTrainingPlanTooltipPublicUntil(String name, String untilTime) {
    return '$name plant hier eine Session bis $untilTime';
  }

  @override
  String spotTrainingPlanTooltipPrivateUntil(String untilTime) {
    return 'Du planst hier eine Session bis $untilTime — nur du siehst diese Session';
  }

  @override
  String get spotDetailRouteErrorLoading => 'Fehler beim Laden des Spots';

  @override
  String get spotDetailRouteTryAgainLater => 'Bitte versuche es später erneut';

  @override
  String get spotDetailRouteNotFound => 'Spot nicht gefunden';

  @override
  String get spotDetailRouteGoToExplore => 'Zur Entdecken-Ansicht';

  @override
  String get spotDetailCheckInVerifyFailed =>
      'Check-ins konnten nicht geprüft werden';

  @override
  String get spotDetailCheckInEndPreviousFailed =>
      'Vorheriger Check-in konnte nicht beendet werden';

  @override
  String get spotDetailCheckInSuccess => 'Du bist eingecheckt';

  @override
  String get spotDetailCheckInFailed => 'Check-in fehlgeschlagen';

  @override
  String get spotDetailCheckInRemoved => 'Check-in entfernt';

  @override
  String get spotDetailCheckInDeleteFailed =>
      'Check-in konnte nicht gelöscht werden';

  @override
  String get spotDetailCheckInUpdated => 'Check-in aktualisiert';

  @override
  String get spotDetailCheckInUpdateFailed =>
      'Check-in konnte nicht aktualisiert werden';

  @override
  String get spotDetailCheckInFabTooltipSignIn => 'Zum Einchecken anmelden';

  @override
  String get spotDetailCheckInFabTooltipEdit => 'Check-in bearbeiten';

  @override
  String get spotDetailCheckInFabTooltipCheckIn => 'Einchecken';

  @override
  String spotDetailSpotCreatedOnDateBy(String date) {
    return 'Spot erstellt $date von ';
  }

  @override
  String get spotDetailSpotCreatedBy => 'Spot erstellt von ';

  @override
  String get spotDetailUnknownSource => 'Unbekannte Quelle';

  @override
  String spotDetailSpotImportedOnDateFrom(String date) {
    return 'Spot importiert $date von ';
  }

  @override
  String get spotDetailSpotImportedFrom => 'Spot importiert von ';

  @override
  String get spotDetailFromFolder => ' aus dem Ordner ';

  @override
  String get spotDetailImprovedByAfterComma => ', verbessert von ';

  @override
  String get spotDetailImprovedByAfterAnd => ' und verbessert von ';

  @override
  String get spotDetailListJoinAnd => ' und ';

  @override
  String get spotDetailListJoinComma => ', ';

  @override
  String spotDetailLastUpdatedAfterCommaAnd(String date) {
    return ', zuletzt aktualisiert $date.';
  }

  @override
  String spotDetailLastUpdatedAfterAnd(String date) {
    return ' und zuletzt aktualisiert $date.';
  }

  @override
  String get spotDetailDateToday => 'heute';

  @override
  String get spotDetailDateYesterday => 'gestern';

  @override
  String get communityDateTomorrow => 'morgen';

  @override
  String communityActivityTrainSameDay(
    String startTime,
    String endTime,
    String day,
  ) {
    return 'Von $startTime bis $endTime $day';
  }

  @override
  String communityActivityTrainSpan(
    String startTime,
    String startDay,
    String endTime,
    String endDay,
  ) {
    return 'Von $startTime $startDay bis $endTime $endDay';
  }

  @override
  String get communityShareSpotFallbackName => 'diesem Spot';

  @override
  String communityShareCheckInNarrative(String spotName, String untilPhrase) {
    return 'Ich trainiere gerade bei $spotName bis etwa $untilPhrase';
  }

  @override
  String communityShareTrainingPlanNarrative(
    String spotName,
    String relativeDay,
    String startTime,
  ) {
    return 'Ich plane eine Session bei $spotName $relativeDay ab $startTime';
  }

  @override
  String get communityActivityShareCopiedToClipboard =>
      'Nachricht in die Zwischenablage kopiert!';

  @override
  String communityActivityShareFailed(String error) {
    return 'Teilen fehlgeschlagen: $error';
  }

  @override
  String spotDetailDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Wochen',
      one: 'vor 1 Woche',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Monaten',
      one: 'vor 1 Monat',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Jahren',
      one: 'vor 1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Tagen',
      one: 'in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Wochen',
      one: 'in 1 Woche',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Monaten',
      one: 'in 1 Monat',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Jahren',
      one: 'in 1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCopySpotFailed(String error) {
    return 'Spot konnte nicht kopiert werden: $error';
  }

  @override
  String get spotDetailAddressCopiedToClipboard =>
      'Adresse in die Zwischenablage kopiert!';

  @override
  String get nameCopiedToClipboard => 'Name in die Zwischenablage kopiert!';

  @override
  String get copyToClipboardHint => 'Kopieren';

  @override
  String spotDetailCopyAddressFailed(String error) {
    return 'Adresse konnte nicht kopiert werden: $error';
  }

  @override
  String spotDetailOpenMapsFailed(String error) {
    return 'Karten-App konnte nicht geöffnet werden: $error';
  }

  @override
  String get spotDetailMoreActionsTooltip => 'Weitere Aktionen';

  @override
  String get spotDetailMenuLogin => 'Anmelden';

  @override
  String get spotDetailMenuLoginSubtitle => 'Zum Fortfahren anmelden';

  @override
  String get spotDetailMenuFlagDuplicate => 'Als Duplikat markieren';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleYes =>
      'Dieser Spot ist ein Duplikat';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleNo =>
      'Bereits als Duplikat markiert';

  @override
  String get spotDetailMenuSuggestPhoto => 'Foto vorschlagen';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleYes =>
      'Fotos für diesen Spot einreichen';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleNo =>
      'Keine Fotos für Duplikate möglich';

  @override
  String get spotDetailMenuSuggestEdit => 'Bearbeitung vorschlagen';

  @override
  String get spotDetailMenuSuggestEditSubtitleYes =>
      'Änderungen an diesem Spot vorschlagen';

  @override
  String get spotDetailMenuSuggestEditSubtitleNo =>
      'Keine Bearbeitungen für Duplikate möglich';

  @override
  String get spotDetailMenuReportSpot => 'Spot melden';

  @override
  String get spotDetailMenuReportSpotSubtitle =>
      'Hilf uns, diesen Spot zu prüfen';

  @override
  String get spotDetailMenuEditSpot => 'Spot bearbeiten';

  @override
  String get spotDetailMenuEditSpotSubtitleNative =>
      'Zuerst nativen Spot erstellen';

  @override
  String get spotDetailMenuEditSpotSubtitleMod => 'Nur Moderatoren';

  @override
  String get spotDetailMenuMarkDuplicate => 'Als Duplikat markieren';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleDup =>
      'Bereits als Duplikat markiert';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleMod => 'Nur Moderatoren';

  @override
  String get spotDetailMenuRemoveDuplicateStatus => 'Duplikat entfernen';

  @override
  String get spotDetailMenuRemoveDuplicateSubtitle =>
      'Ursprünglichen Eintrag wiederherstellen';

  @override
  String get spotDetailMenuCreateNative => 'Nativen Spot erstellen';

  @override
  String get spotDetailMenuCreateNativeSubtitle =>
      'Aus externer Quelle kopieren';

  @override
  String get spotDetailMenuCreateEvent => 'Event erstellen';

  @override
  String get spotDetailMenuCreateEventSubtitle => 'An diesem Spot';

  @override
  String get spotDetailMenuHideSpot => 'Spot ausblenden';

  @override
  String get spotDetailMenuHideSpotSubtitle =>
      'Für die Öffentlichkeit ausblenden';

  @override
  String get spotDetailMenuUnhideSpot => 'Spot wieder anzeigen';

  @override
  String get spotDetailMenuUnhideSpotSubtitle => 'In der App wieder anzeigen';

  @override
  String get spotDetailMenuDeleteSpot => 'Spot löschen';

  @override
  String get spotDetailMenuDeleteSubtitleAdmin => 'Nur Administratoren';

  @override
  String get spotDetailMenuTriggerResize => 'Bildgrößenänderung auslösen';

  @override
  String get spotDetailMenuTriggerResizeSubtitle =>
      'Neu skalierte Versionen erzeugen';

  @override
  String get spotDetailMenuImageUrls => 'Bild-URL-Übersicht';

  @override
  String get spotDetailMenuImageUrlsSubtitle =>
      'Original, skaliert und API-URLs';

  @override
  String adminImageUrlsDialogTitle(String entityLabel) {
    return 'Bild-URLs — $entityLabel';
  }

  @override
  String get adminImageUrlsEmpty => 'Keine Bilder anzuzeigen.';

  @override
  String adminImageUrlsImageIndex(int index, int total) {
    return 'Bild $index von $total';
  }

  @override
  String get adminImageUrlsLabelFirestore => 'Firestore (Original)';

  @override
  String get adminImageUrlsLabel1200x1200 => 'Erwartet 1200×1200';

  @override
  String get adminImageUrlsLabel1200x630 => 'Erwartet 1200×630';

  @override
  String get adminImageUrlsLabelActualDownload =>
      'Tatsächliche Download-URL (skaliert)';

  @override
  String get adminImageUrlsLabelSpotsApi => 'Spots-API-URL';

  @override
  String get adminImageUrlsStatusExists => 'Vorhanden';

  @override
  String get adminImageUrlsStatusMissing => 'Fehlt';

  @override
  String get adminImageUrlsStatusNotApplicable =>
      'Kein skalierbares Firebase-Storage-Bild.';

  @override
  String get adminImageUrlsPreviewOriginal => 'Original';

  @override
  String get adminImageUrlsPreview1200 => '1200×1200';

  @override
  String get adminImageUrlsPreview630 => '1200×630';

  @override
  String get adminImageUrlsCopyRow => 'URL kopieren';

  @override
  String get adminImageUrlsCopyAll => 'Alles kopieren';

  @override
  String get adminImageUrlsCopiedToClipboard => 'In Zwischenablage kopiert';

  @override
  String get adminImageUrlsApiFootnote =>
      'Die Spots-API liefert die API-URL auch ohne skalierte Datei; Clients können bis zum Resize eine 404 erhalten.';

  @override
  String get adminImageUrlsEventApiFootnote =>
      'Es gibt keine Events-API. Die Spots-API-URL nutzt dieselbe 1200×1200-Transformation wie bei Spot-imageUrls.';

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
      'Spots aus externen Quellen können nicht bearbeitet werden. Erstelle zuerst einen nativen Spot über „Als Duplikat markieren“ → „Nativen Spot erstellen“.';

  @override
  String get spotDetailOk => 'OK';

  @override
  String get spotDetailUnableEditNow =>
      'Dieser Spot kann gerade nicht bearbeitet werden.';

  @override
  String get spotDetailOnlyAdminsDelete =>
      'Nur Administratoren können Spots löschen.';

  @override
  String get spotDetailResizeAllHaveVersions =>
      'Alle Bilder haben bereits skalierte Versionen';

  @override
  String spotDetailResizeSummary(
    int triggered,
    int verified,
    String failedPart,
  ) {
    return 'Größe ändern: $triggered gestartet, $verified geprüft$failedPart';
  }

  @override
  String spotDetailResizeFailedPart(int failed) {
    return ', $failed fehlgeschlagen';
  }

  @override
  String spotDetailResizeTriggerFailed(String error) {
    return 'Größenänderung konnte nicht gestartet werden: $error';
  }

  @override
  String get spotDetailUnableFlagDuplicate =>
      'Dieser Spot kann gerade nicht als Duplikat gemeldet werden.';

  @override
  String get spotDetailThanksDuplicateReport =>
      'Danke! Deine Duplikat-Meldung wurde gesendet.';

  @override
  String get spotDetailUnableSuggestPhotos =>
      'Für diesen Spot können gerade keine Fotos vorgeschlagen werden.';

  @override
  String get spotDetailCannotSuggestPhotosDuplicate =>
      'Keine Fotos für Duplikat-Spots möglich.';

  @override
  String get spotDetailThanksPhotoSuggestion =>
      'Danke! Dein Foto-Vorschlag wurde zur Prüfung eingereicht.';

  @override
  String get spotDetailUnableSuggestEdits =>
      'Für diesen Spot können gerade keine Bearbeitungen vorgeschlagen werden.';

  @override
  String get spotDetailCannotSuggestEditsDuplicate =>
      'Keine Bearbeitungen für Duplikat-Spots möglich.';

  @override
  String get spotDetailThanksEditSuggestion =>
      'Danke! Dein Änderungsvorschlag wurde zur Prüfung eingereicht.';

  @override
  String get spotDetailUnableReportNow =>
      'Dieser Spot kann gerade nicht gemeldet werden.';

  @override
  String get spotDetailThanksReportSubmitted =>
      'Danke! Deine Meldung wurde gesendet.';

  @override
  String get spotDetailUnableAddToList =>
      'Dieser Spot kann gerade keiner Liste hinzugefügt werden.';

  @override
  String get spotDetailNoSpotListsAccess =>
      'Du hast keinen Zugriff auf Spot-Listen.';

  @override
  String get spotDetailListCreatedAndAdded =>
      'Liste erstellt und Spot hinzugefügt!';

  @override
  String get spotDetailSpotAddedToList => 'Spot zur Liste hinzugefügt!';

  @override
  String get spotDetailEditReportTooltip => 'Bearbeiten & melden';

  @override
  String get spotDetailShareTooltip => 'Teilen';

  @override
  String get spotDetailQuickActionSave => 'Speichern';

  @override
  String get spotDetailQuickActionEdit => 'Bearbeiten';

  @override
  String get spotDetailQuickActionShare => 'Teilen';

  @override
  String get spotDetailQuickActionRate => 'Bewerten';

  @override
  String get spotDetailRatingTooltip => 'Community-Bewertung und deine Sterne';

  @override
  String get spotDetailPresenceHereNow => 'Gerade hier';

  @override
  String get spotDetailCommunitySectionTitle => 'Community';

  @override
  String get spotDetailCommunitySectionSubtitle =>
      'Checke dich ein oder plane eine Session, damit andere wissen, wann du hier bist.';

  @override
  String get spotDetailCommunityNobodyHere =>
      'Noch niemand eingecheckt. Checke ein, damit andere Bescheid wissen.';

  @override
  String get spotDetailCommunityNobodyHereShort => 'Noch niemand hier.';

  @override
  String get spotDetailCommunityNobodySocialShort =>
      'Noch niemand hier oder mit Plan.';

  @override
  String get spotDetailCommunityActivityLoadError =>
      'Community-Aktivität konnte nicht geladen werden.';

  @override
  String get spotDetailCommunityActivityEmpty => 'Gerade nichts anzuzeigen.';

  @override
  String get spotDetailCommunityViewAll => 'Alle anzeigen';

  @override
  String get spotDetailCommunityCheckInButton => 'Einchecken';

  @override
  String get spotDetailCommunityEditCheckInButton => 'Check-in bearbeiten';

  @override
  String get spotDetailCommunitySignInToCheckInButton =>
      'Anmelden zum Einchecken';

  @override
  String get spotDetailCommunityPlanningVisitButton => 'Session planen';

  @override
  String get spotDetailCommunityPlanningVisitTooltip =>
      'Lege fest, wann du hier trainierst.';

  @override
  String get spotDetailCommunityCheckInButtonTooltip =>
      'Zeig anderen, dass du gerade hier bist.';

  @override
  String get spotDetailCommunityEditCheckInButtonTooltip =>
      'Check-in anpassen.';

  @override
  String get spotDetailCommunitySignInToCheckInButtonTooltip =>
      'Zum Einchecken anmelden.';

  @override
  String get spotDetailCommunityPlanningToTrain => 'Geplante Sessions';

  @override
  String get spotDetailCommunityRecentlyTrained => 'Kürzlich trainiert';

  @override
  String get spotDetailCommunityRecentTrainersTooltip =>
      'Personen, die hier in den letzten 90 Tagen eingecheckt haben';

  @override
  String spotDetailCommunityTrainingVolumeBoth(
    int peopleCount,
    int checkInCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount Personen',
      one: '1 Person',
    );
    return '$_temp0 haben hier in den letzten 90 Tagen $checkInCount Mal trainiert';
  }

  @override
  String spotDetailCommunityTrainingVolumePeople(int peopleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other:
          '$peopleCount Personen haben hier in den letzten 90 Tagen trainiert',
      one: '1 Person hat hier in den letzten 90 Tagen trainiert',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCommunityRecentLastTrained(String when) {
    return 'Zuletzt trainiert $when';
  }

  @override
  String get spotDetailCommunityNobodyPlanningShort =>
      'Noch keine geplanten Sessions.';

  @override
  String get spotDetailCommunitySignInToPlanButton =>
      'Anmelden, um eine Session zu planen';

  @override
  String get spotDetailCommunityEditTrainingPlanButton => 'Session bearbeiten';

  @override
  String get spotCheckInDialogTitle => 'Einchecken';

  @override
  String get spotCheckInDialogTitleEdit => 'Check-in bearbeiten';

  @override
  String get spotCheckInDialogIntroNew =>
      'Zeig anderen, dass du hier trainierst und ungefähr bis wann.';

  @override
  String get spotCheckInDialogIntroEdit =>
      'Passe Ankunfts- und Endzeit, Sichtbarkeit und Notiz an.';

  @override
  String get spotCheckInDialogSharePublic => 'Öffentlich teilen';

  @override
  String get spotCheckInDialogShareSub =>
      'Erscheint auf diesem Spot bis zu deiner Endzeit und bleibt danach unter Aktivitäten.';

  @override
  String get spotCheckInDialogLabelArrived => 'Ankunft';

  @override
  String get spotCheckInDialogLabelHereUntil => 'Hier bis';

  @override
  String get spotCheckInDialogLabelUntil => 'Bis';

  @override
  String get spotCheckInDialogStillHere => 'Noch hier';

  @override
  String get spotCheckInDialogEndNow => 'Jetzt beenden';

  @override
  String get spotCheckInDialogCancel => 'Abbrechen';

  @override
  String get spotCheckInDialogSave => 'Speichern';

  @override
  String get spotCheckInDialogDelete => 'Löschen';

  @override
  String get spotCheckInDialogConfirmDeleteTitle => 'Check-in löschen?';

  @override
  String get spotCheckInDialogConfirmDeleteBody =>
      'Entfernt diesen Besuch aus deinem Verlauf. Der Spot bleibt in „War dort“, falls du ihn dort hattest.';

  @override
  String get spotCheckInDialogExtendBannerText =>
      'Du hast hier kürzlich einen abgelaufenen Check-in.';

  @override
  String get spotCheckInDialogExtendInstead =>
      'Stattdessen diesen Check-in verlängern';

  @override
  String spotCheckInDialogActiveElsewhereAtNamed(String spotName) {
    return 'Du bist aktuell bei $spotName eingecheckt. Ein Check-in hier beendet jenen Check-in.';
  }

  @override
  String get spotCheckInDialogActiveElsewhereUnnamed =>
      'Du bist an einem anderen Spot eingecheckt. Ein Check-in hier beendet jenen Check-in.';

  @override
  String get spotCheckInDialogActiveElsewhereMultiple =>
      'Du hast an anderen Spots aktive Check-ins. Ein Check-in hier beendet diese Check-ins.';

  @override
  String get spotCheckInDialogNudgeEarlier => '15 Minuten früher';

  @override
  String get spotCheckInDialogNudgeLater => '15 Minuten später';

  @override
  String get spotCheckInDialogTrainingPlanConversionBanner =>
      'Beim Speichern wird deine geplante Session durch diesen Check-in ersetzt. Dein geplantes Ende ist unten vorausgefüllt.';

  @override
  String get spotDetailSessionNoteLabel => 'Notiz (optional)';

  @override
  String get spotDetailSessionNoteHint => 'z. B. Skills oder Drills';

  @override
  String get spotTrainingPlanDialogTitle => 'Session hier planen';

  @override
  String get spotTrainingPlanDialogTitleEdit => 'Session bearbeiten';

  @override
  String get spotTrainingPlanDialogCheckInCtaBody =>
      'Schon da? Check-in, damit andere wissen, dass du angekommen bist.';

  @override
  String get spotTrainingPlanDialogCheckInCtaBodyEarly =>
      'Schon vor Ort? Check-in, damit andere Bescheid wissen.';

  @override
  String get spotTrainingPlanDialogCheckInCtaButton => 'Check-in';

  @override
  String get spotTrainingPlanDialogBody => 'Wähle Start und Ende.';

  @override
  String get spotTrainingPlanDialogSharePublic => 'Öffentlich teilen';

  @override
  String get spotTrainingPlanDialogShareSub =>
      'Erscheint auf diesem Spot und unter Aktivitäten.';

  @override
  String get spotTrainingPlanDialogStartLabel => 'Beginn';

  @override
  String get spotTrainingPlanDialogEndLabel => 'Ende';

  @override
  String get spotTrainingPlanDialogSave => 'Speichern';

  @override
  String get spotTrainingPlanDialogCancel => 'Abbrechen';

  @override
  String get spotTrainingPlanDialogDelete => 'Session entfernen';

  @override
  String get spotTrainingPlanDialogDeleteTitle => 'Diese Session entfernen?';

  @override
  String get spotTrainingPlanDialogDeleteBody =>
      'Du kannst jederzeit eine neue Session planen.';

  @override
  String get spotTrainingPlanValidationOrder =>
      'Ende muss nach dem Start liegen.';

  @override
  String get spotTrainingPlanValidationMinDuration => 'Mindestens 15 Minuten.';

  @override
  String get spotTrainingPlanValidationMaxDuration => 'Höchstens 12 Stunden.';

  @override
  String get spotTrainingPlanValidationStartTooFar =>
      'Start darf höchstens 30 Tage in der Zukunft liegen.';

  @override
  String get spotTrainingPlanValidationEndNotFuture =>
      'Ende muss in der Zukunft liegen.';

  @override
  String get spotTrainingPlanValidationInvalid => 'Ungültiger Zeitraum.';

  @override
  String get spotDetailTrainingPlanSaved => 'Geplante Session gespeichert';

  @override
  String get spotDetailTrainingPlanUpdated => 'Geplante Session aktualisiert';

  @override
  String get spotDetailTrainingPlanFailed =>
      'Geplante Session konnte nicht gespeichert werden';

  @override
  String get spotDetailTrainingPlanRemoved => 'Geplante Session entfernt';

  @override
  String get spotDetailTrainingPlanDeleteFailed =>
      'Geplante Session konnte nicht entfernt werden';

  @override
  String get spotTrainingPlanListDialogTitle => 'Geplante Sessions';

  @override
  String get spotTrainingPlanListDialogSubtitle =>
      'Personen mit öffentlicher Session für diesen Spot.';

  @override
  String get spotTrainingPlanListDialogClose => 'Schließen';

  @override
  String get spotTrainingPlanListEmpty => 'Noch keine öffentlichen Sessions.';

  @override
  String get spotTrainingPlanListLoadError =>
      'Geplante Sessions konnten nicht geladen werden';

  @override
  String get spotTrainingPlanEditMine => 'Session bearbeiten';

  @override
  String get spotTrainingPlanJoin => 'Mitmachen';

  @override
  String get spotTrainingPlanOnlyYou => 'Nur du';

  @override
  String get spotTrainingPlanUnnamedPerson => 'Jemand';

  @override
  String spotTrainingPlanTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get spotDetailHiddenBanner =>
      'Dieser Spot ist für die Öffentlichkeit ausgeblendet. Er existiert wahrscheinlich nicht mehr oder entspricht nicht unseren Richtlinien. Er erscheint nicht in Suchergebnissen oder auf der Karte.';

  @override
  String spotDetailSourceRemovedBanner(String source) {
    return 'Dieser Spot ist in $source nicht mehr gelistet. Angaben können veraltet sein—prüfe vor dem Besuch.';
  }

  @override
  String get spotDetailSourceRemovedUnknownSource =>
      'der ursprünglichen Quelle';

  @override
  String get spotDetailSectionFeatures => 'Merkmale';

  @override
  String get spotDetailSectionAccess => 'Zugang';

  @override
  String get spotDetailSectionFacilities => 'Ausstattung';

  @override
  String spotDetailJumpflixFetchFailed(String error) {
    return 'Jumpflix-Abruf fehlgeschlagen: $error';
  }

  @override
  String get spotDetailBrandYoutube => 'YouTube';

  @override
  String get spotDetailBrandJumpflix => 'Jumpflix';

  @override
  String get spotDetailBrandAsSeenIn => 'Wie zu sehen in';

  @override
  String get spotDetailLoading => 'Lädt…';

  @override
  String get spotDetailLoadingYourRating => 'Deine Bewertung wird geladen…';

  @override
  String get spotDetailRateThisSpot => 'Diesen Spot bewerten';

  @override
  String get spotDetailHeaderNoRatingsYet => 'Noch keine Bewertungen';

  @override
  String get spotDetailCouldNotLoadProfile =>
      'Profil konnte nicht geladen werden.';

  @override
  String get spotDetailRefreshPageToRate =>
      'Bitte die Seite aktualisieren, um zu bewerten.';

  @override
  String get spotDetailSignInToRateTitle => 'Zum Bewerten anmelden';

  @override
  String get spotDetailSignInToRateSubtitle =>
      'Melde dich an, um eine Bewertung abzugeben.';

  @override
  String get spotDetailSignInButton => 'Anmelden';

  @override
  String get spotDetailCreateAccountButton => 'Konto erstellen';

  @override
  String get spotDetailMapSwitchToMap => 'Zur Karte';

  @override
  String get spotDetailMapSwitchToSatellite => 'Zur Satellitenansicht';

  @override
  String get spotDetailMapLocateOnMap => 'Auf der Karte anzeigen';

  @override
  String get spotDetailDuplicateOf => 'Duplikat von';

  @override
  String get spotDetailOriginalSpotFallback => 'Original-Spot';

  @override
  String get spotDetailAlsoBasedOn => 'Außerdem basierend auf';

  @override
  String get imageSectionViewPhoto => 'Foto ansehen';

  @override
  String spotDetailGalleryPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get spotDetailSaveMenuTooltip => 'Spot speichern';

  @override
  String get spotDetailSaveMenuSignInTitle =>
      'Zum Speichern von Spots anmelden';

  @override
  String get spotDetailSaveMenuSignInBody =>
      'Füge diesen Spot zu „Möchte ich besuchen“, „War ich schon“ oder eigenen Listen hinzu. Melde dich an oder erstelle ein kostenloses Konto.';

  @override
  String get spotDetailSaveMenuLogInOrCreate => 'Anmelden oder Konto erstellen';

  @override
  String get spotDetailSaveTooltipUpdating => 'Aktualisiert…';

  @override
  String get spotDetailSaveTooltipWantToVisit =>
      'Gespeichert: Möchte ich besuchen';

  @override
  String get spotDetailSaveTooltipBeenHere => 'Gespeichert: War ich schon';

  @override
  String get spotDetailSaveTooltipGeneric => 'Spot speichern';

  @override
  String get spotDetailRemovedFromWantToVisit =>
      'Aus „Möchte ich besuchen“ entfernt';

  @override
  String get spotDetailFailedToRemove => 'Entfernen fehlgeschlagen';

  @override
  String get spotDetailAddedToWantToVisit =>
      'Zu „Möchte ich besuchen“ hinzugefügt';

  @override
  String get spotDetailFailedToAdd => 'Hinzufügen fehlgeschlagen';

  @override
  String get spotDetailRemovedFromBeenHere => 'Aus „War ich schon“ entfernt';

  @override
  String get spotDetailAddedToBeenHere => 'Zu „War ich schon“ hinzugefügt';

  @override
  String get spotDetailWantToVisit => 'Möchte ich besuchen';

  @override
  String get spotDetailBeenHere => 'War ich schon';

  @override
  String get spotDetailViewFullListTooltip => 'Gesamte Liste anzeigen';

  @override
  String get spotDetailAddToCustomList => 'Zu einer Liste hinzufügen';

  @override
  String get spotDetailListNameEmpty => 'Listenname darf nicht leer sein';

  @override
  String get spotDetailFailedAddToListGeneric =>
      'Spot konnte nicht zur Liste hinzugefügt werden';

  @override
  String get spotDetailFailedCreateList => 'Liste konnte nicht erstellt werden';

  @override
  String get spotDetailFailedAddToSomeLists =>
      'Spot konnte nicht zu einigen Listen hinzugefügt werden';

  @override
  String spotDetailAddToListTitle(String name) {
    return 'Zu $name hinzufügen';
  }

  @override
  String get spotDetailSelectSections => 'Abschnitt wählen';

  @override
  String spotDetailSectionEntryCount(int count) {
    return 'Bereich ($count Spots)';
  }

  @override
  String get spotDetailAddToNewSection => 'Zu neuem Bereich hinzufügen';

  @override
  String get spotDetailSectionNameOptional => 'Bereichsname (optional)';

  @override
  String get spotDetailNoteOptional => 'Notiz (optional)';

  @override
  String get spotDetailSkip => 'Überspringen';

  @override
  String get spotDetailAdd => 'Hinzufügen';

  @override
  String get spotDetailAddToListDialogTitle => 'Zur Liste hinzufügen';

  @override
  String get spotDetailAlreadyInLists => 'Bereits in diesen Listen:';

  @override
  String get spotDetailNoListsYet =>
      'Du hast noch keine Listen. Erstelle eine, um zu starten!';

  @override
  String get spotDetailSelectListsPrompt => 'Liste wählen';

  @override
  String get spotDetailCreateNewList => 'Neue Liste erstellen';

  @override
  String get spotDetailListNameLabel => 'Listenname';

  @override
  String get spotDetailListNameHint => 'z. B. Meine Lieblingsspots';

  @override
  String get spotDetailListDescriptionLabel => 'Beschreibung';

  @override
  String get spotDetailListDescriptionHint =>
      'Beschreibung für diese Liste hinzufügen';

  @override
  String get spotDetailVisibilityLabel => 'Sichtbarkeit';

  @override
  String get spotDetailCreateAndAdd => 'Erstellen & hinzufügen';

  @override
  String get spotDetailReportDuplicateTitle => 'Duplikat-Spot melden';

  @override
  String get spotDetailReportDuplicateIntro =>
      'Bitte wähle den Spot aus, dessen Duplikat dies ist.';

  @override
  String get spotDetailEmailInvalid =>
      'Bitte eine gültige E-Mail-Adresse eingeben.';

  @override
  String get spotDetailEmailRequired => 'Bitte eine E-Mail-Adresse angeben.';

  @override
  String get spotDetailSubmitReport => 'Meldung senden';

  @override
  String get spotDetailReportThisSpotTitle => 'Diesen Spot melden';

  @override
  String spotDetailReportIntro(String name) {
    return 'Sag uns, was mit $name nicht stimmt. Moderatoren prüfen deine Meldung bald.';
  }

  @override
  String get spotDetailReportWhatWrong => 'Was ist passiert?';

  @override
  String get spotDetailReportCategoryLabel => 'Kategorie auswählen';

  @override
  String get spotDetailReportCategoryHint => 'Meldekategorie wählen';

  @override
  String get spotDetailReportDescribeIssue => 'Problem beschreiben';

  @override
  String get spotDetailReportDescribeIssueHint =>
      'Sag uns, was nicht der Realität entspricht';

  @override
  String get spotDetailReportAdditionalDetails => 'Zusätzliche Details';

  @override
  String get spotDetailReportAdditionalDetailsHint =>
      'Noch etwas, das wir wissen sollten?';

  @override
  String get spotDetailReportEmailLabel => 'E-Mail-Adresse';

  @override
  String get spotDetailReportEmailHelper =>
      'Wir melden uns nur wegen dieser Meldung.';

  @override
  String spotDetailReportReachOutAt(String email) {
    return 'Bei Rückfragen kontaktieren wir dich unter $email.';
  }

  @override
  String get spotDetailReportReachOutAccount =>
      'Bei Rückfragen nutzen wir die E-Mail deines Kontos.';

  @override
  String get spotDetailReportCategoryOtherDescribe =>
      'Bitte das Problem beschreiben, wenn du „Sonstiges“ wählst.';

  @override
  String get spotDetailReportCategoryRequired =>
      'Bitte eine Kategorie auswählen.';

  @override
  String get spotDetailReportSendFailed =>
      'Meldung konnte nicht gesendet werden. Bitte erneut versuchen.';

  @override
  String get spotDetailReportCategoryClosed => 'Spot geschlossen oder entfernt';

  @override
  String get spotDetailReportCategoryInaccurate =>
      'Standort oder Angaben wirken falsch';

  @override
  String get spotDetailReportCategoryUnsafe => 'Unsichere Bedingungen';

  @override
  String get spotDetailReportCategoryNotASpot => 'Kein Spot';

  @override
  String get spotDetailReportCategoryOther => 'Sonstiges';

  @override
  String get spotDetailReportCategoryClosedDesc =>
      'Der Spot wurde dauerhaft geschlossen, abgerissen oder entfernt und ist nicht mehr zugänglich. Bitte mehr Details unten angeben.';

  @override
  String get spotDetailReportCategoryInaccurateDesc =>
      'Etwas an diesem Spot wirkt falsch: Pin, Name, Beschreibung oder Adresse können nicht stimmen. Nutze dies, wenn du nicht weißt, wie es richtig sein sollte. Beschreibe unten, was nicht passt. Kennst du die Korrektur? Nutze stattdessen „Bearbeitung vorschlagen“ im Spot-Menü.';

  @override
  String get spotDetailReportCategoryUnsafeDesc =>
      'Der Spot ist durch Bausubstanz, Umwelt oder andere Risiken gefährlich geworden. Bitte unten angeben, was unsicher ist.';

  @override
  String get spotDetailReportCategoryNotASpotDesc =>
      'Nur für objektive Fälle wie Spam, ungültige Orte (z. B. Meeresmitte), Privatgrundstücke, ganze Städte oder eindeutig ungültige Einträge. Für Meinungen zur Spot-Qualität bitte eine Bewertung nutzen. Unten erklären, warum dies kein Spot ist.';

  @override
  String get spotDetailReportCategoryOtherDesc =>
      'Jedes andere Problem, das oben nicht passt. Bitte im Feld unten beschreiben.';

  @override
  String get spotDetailMarkDuplicateTitle => 'Als Duplikat markieren';

  @override
  String get spotDetailMarkDuplicateBody =>
      'Diesen Spot wirklich als Duplikat markieren? Das kann später rückgängig gemacht werden.';

  @override
  String get spotDetailMarkDuplicateAddToOriginal =>
      'Wähle, was zum Original-Spot hinzugefügt werden soll:';

  @override
  String get spotDetailMarkDuplicatePhotos => 'Fotos';

  @override
  String get spotDetailMarkDuplicateYoutube => 'YouTube-Links';

  @override
  String get spotDetailMarkDuplicateOverwrite =>
      'Wähle, was im Original-Spot überschrieben werden soll (falls gesetzt):';

  @override
  String get spotDetailMarkDuplicateName => 'Name';

  @override
  String get spotDetailMarkDuplicateDescription => 'Beschreibung';

  @override
  String get spotDetailMarkDuplicateLocation => 'Standort';

  @override
  String get spotDetailMarkDuplicateSpotAttributes => 'Spot-Eigenschaften';

  @override
  String get spotDetailConfirm => 'Bestätigen';

  @override
  String get spotDetailPickImagesFailed =>
      'Bilder konnten nicht ausgewählt werden. Bitte erneut versuchen.';

  @override
  String get spotDetailSelectAtLeastOnePhoto =>
      'Bitte mindestens ein Foto auswählen';

  @override
  String get spotDetailSuggestPhotosTitle => 'Fotos vorschlagen';

  @override
  String get spotDetailSuggestPhotosIntro =>
      'Schlag Fotos vor, die zu diesem Spot hinzugefügt werden sollen. Moderatoren prüfen sie vor der Veröffentlichung.';

  @override
  String get spotDetailSelectPhotos => 'Fotos auswählen';

  @override
  String get spotDetailPickPhotos => 'Fotos wählen';

  @override
  String get spotDetailAdditionalDetailsOptional =>
      'Zusätzliche Details (optional)';

  @override
  String get spotDetailAdditionalDetailsHint =>
      'Weitere Infos zu diesen Fotos…';

  @override
  String get spotDetailSuggestPhotosEmailHelper =>
      'Wir melden uns nur wegen dieses Vorschlags.';

  @override
  String get spotDetailSuggestPhotosSubmitFailed =>
      'Foto-Vorschlag konnte nicht gesendet werden. Bitte erneut versuchen.';

  @override
  String spotDetailSuggestPhotosSubmitError(String error) {
    return 'Fehler beim Foto-Vorschlag: $error';
  }

  @override
  String get spotDetailSuggestEditTitle => 'Bearbeitung vorschlagen';

  @override
  String get spotDetailSuggestEditIntro =>
      'Schlag Änderungen an diesem Spot vor. Moderatoren prüfen deine Vorschläge.';

  @override
  String get spotDetailSuggestEditSuggestChange =>
      'Bitte mindestens eine Änderung vorschlagen.';

  @override
  String get spotDetailSuggestEditSubmitFailed =>
      'Änderungsvorschlag konnte nicht gesendet werden. Bitte erneut versuchen.';

  @override
  String spotDetailSuggestEditSubmitError(String error) {
    return 'Fehler beim Änderungsvorschlag: $error';
  }

  @override
  String get spotDetailGeocoding => 'Geocoding…';

  @override
  String get spotDetailChangeLocationPicked => 'Standort ändern (gewählt)';

  @override
  String get spotDetailPickLocationOnMap =>
      'Anderen Standort auf der Karte wählen';

  @override
  String get spotDetailFieldTitle => 'Titel';

  @override
  String get spotDetailFieldTitleHint => 'Spot-Titel';

  @override
  String get spotDetailFieldDescription => 'Beschreibung';

  @override
  String get spotDetailFieldDescriptionHint => 'Spot-Beschreibung';

  @override
  String get spotDetailFieldSpotAttributes => 'Spot-Eigenschaften';

  @override
  String get spotDetailSuggestEditEmailHelper =>
      'Wir melden uns nur wegen dieses Vorschlags.';

  @override
  String get spotDetailSuggestEditYoutubeHint =>
      'Schlage ein oder mehrere YouTube-Videos für diesen Spot vor. Gib Video-IDs oder URLs ein (z. B. dQw4w9WgXcQ oder https://www.youtube.com/watch?v=dQw4w9WgXcQ). Zum Sortieren ziehen.';

  @override
  String get spotDetailMustBeLoggedInToRate =>
      'Zum Bewerten von Spots musst du angemeldet sein';

  @override
  String spotDetailRatingSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bewertung $count Sterne gesendet!',
      one: 'Bewertung 1 Stern gesendet!',
    );
    return '$_temp0';
  }

  @override
  String get spotDetailRatingSubmitFailed =>
      'Bewertung konnte nicht gesendet werden. Bitte erneut versuchen.';

  @override
  String get spotDetailRatingCleared => 'Bewertung entfernt';

  @override
  String get spotDetailRatingClearFailed =>
      'Bewertung konnte nicht entfernt werden. Bitte erneut versuchen.';

  @override
  String get spotDetailRatingPublicDisclosure =>
      'Bewertungen sind auf diesem Spot öffentlich und können in der Nähe erscheinen.';

  @override
  String get spotDetailClearRating => 'Bewertung entfernen';

  @override
  String get spotDetailCurrentRatings => 'Wer bewertet hat';

  @override
  String get spotDetailRemoveRaterRating => 'Bewertung entfernen';

  @override
  String get spotDetailRemoveRaterRatingTitle => 'Diese Bewertung entfernen?';

  @override
  String spotDetailRemoveRaterRatingMessage(String name, String score) {
    return 'Damit entfernst du die Bewertung von $name ($score ★) von diesem Spot, und die Durchschnittsbewertung wird aktualisiert. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get spotDetailRemoveRaterRatingConfirm => 'Entfernen';

  @override
  String get spotDetailRemoveRaterRatingCancel => 'Abbrechen';

  @override
  String get communityAdminRemoveCheckIn => 'Check-in entfernen';

  @override
  String get communityAdminRemoveCheckInTitle => 'Diesen Check-in entfernen?';

  @override
  String communityAdminRemoveCheckInMessage(String name) {
    return 'Damit entfernst du den Check-in von $name von diesem Spot. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get communityAdminRemoveTrainingPlan => 'Geplante Session entfernen';

  @override
  String get communityAdminRemoveTrainingPlanTitle =>
      'Diese geplante Session entfernen?';

  @override
  String communityAdminRemoveTrainingPlanMessage(String name) {
    return 'Damit entfernst du die geplante Session von $name von diesem Spot. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get communityAdminRemoveConfirm => 'Entfernen';

  @override
  String get communityAdminRemoveCancel => 'Abbrechen';

  @override
  String get communityAdminRemoveRecentTrainer => 'Letzte Check-ins entfernen';

  @override
  String get communityAdminRemoveRecentTrainerTitle =>
      'Letzte Check-ins entfernen?';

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
          'Damit entfernst du die $count Check-ins von $name an diesem Spot aus den letzten $days Tagen. Das kann nicht rückgängig gemacht werden.',
      one:
          'Damit entfernst du den Check-in von $name an diesem Spot aus den letzten $days Tagen. Das kann nicht rückgängig gemacht werden.',
    );
    return '$_temp0';
  }

  @override
  String communityAdminRemoveRecentTrainerDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Check-ins entfernt',
      one: 'Check-in entfernt',
    );
    return '$_temp0';
  }

  @override
  String get communityAdminRemoveRecentTrainerNothing =>
      'Keine öffentlichen Check-ins mehr zum Entfernen';

  @override
  String get eventInterestAdminRemove => 'Von der Liste entfernen';

  @override
  String get eventInterestAdminRemoveTitle => 'Diese Person entfernen?';

  @override
  String eventInterestAdminRemoveMessage(String name, String status) {
    return 'Damit entfernst du $name ($status) von der Liste dieses Events. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get eventInterestAdminRemoved => 'Von der Liste entfernt';

  @override
  String get eventInterestAdminRemoveFailed =>
      'Konnte nicht von der Liste entfernt werden';

  @override
  String spotDetailRatingSubmitError(String error) {
    return 'Fehler bei der Bewertung: $error';
  }

  @override
  String get spotDetailNotExternalSource =>
      'Dieser Spot stammt nicht von einer externen Quelle.';

  @override
  String get spotDetailMustBeLoggedInCreateNative =>
      'Zum Erstellen eines nativen Spots musst du angemeldet sein.';

  @override
  String get spotDetailCreateNativeDialogTitle => 'Nativen Spot erstellen';

  @override
  String get spotDetailCreateNativeDialogBody =>
      'Es wird ein neuer nativer Spot auf Basis dieses Spots erstellt und der aktuelle Spot als dessen Duplikat markiert. Alle Daten (Name, Beschreibung, Standort, Fotos, YouTube-Links, Eigenschaften) werden kopiert.\n\nHinweis: Admins können Spots löschen und Duplikat-Verknüpfungen bei Bedarf entfernen.';

  @override
  String get spotDetailCreateButton => 'Erstellen';

  @override
  String get spotDetailUnableCreateNativeNow =>
      'Nativer Spot kann gerade nicht erstellt werden.';

  @override
  String get spotDetailFailedCreateNativeSpot =>
      'Nativer Spot konnte nicht erstellt werden';

  @override
  String get spotDetailNativeCreatedDuplicateMarked =>
      'Nativer Spot erstellt und aktueller Spot als Duplikat markiert.';

  @override
  String get spotDetailFailedMarkDuplicateGeneric =>
      'Spot konnte nicht als Duplikat markiert werden';

  @override
  String spotDetailErrorCreatingNativeSpot(String error) {
    return 'Fehler beim Erstellen des nativen Spots: $error';
  }

  @override
  String get spotDetailUnableMarkDuplicateNow =>
      'Dieser Spot kann gerade nicht als Duplikat markiert werden.';

  @override
  String get spotDetailAlreadyMarkedDuplicate =>
      'Dieser Spot ist bereits als Duplikat markiert.';

  @override
  String get spotDetailSpotMarkedDuplicateSuccess =>
      'Spot als Duplikat markiert.';

  @override
  String spotDetailErrorMarkingDuplicateSpot(String error) {
    return 'Fehler beim Markieren als Duplikat: $error';
  }

  @override
  String get spotDetailModeratorsOnlyHideUnhide =>
      'Nur Moderatoren können Spots aus-/einblenden.';

  @override
  String get spotDetailHideSpotTitle => 'Spot ausblenden';

  @override
  String get spotDetailUnhideSpotTitle => 'Spot einblenden';

  @override
  String get spotDetailHideSpotMessage =>
      'Der Spot wird für die Öffentlichkeit ausgeblendet. Ausgeblendete Spots erscheinen nicht in Suche oder auf der Karte; Daten bleiben erhalten und können später wieder sichtbar gemacht werden.';

  @override
  String get spotDetailUnhideSpotMessage =>
      'Der Spot wird wieder öffentlich sichtbar und erscheint wieder in Suche und auf der Karte.';

  @override
  String get spotDetailActionHide => 'Ausblenden';

  @override
  String get spotDetailActionUnhide => 'Einblenden';

  @override
  String get spotDetailUnableHideUnhideNow =>
      'Dieser Spot kann gerade nicht aus-/eingeblendet werden.';

  @override
  String get spotDetailSpotHiddenSuccess => 'Spot ausgeblendet.';

  @override
  String get spotDetailSpotUnhiddenSuccess => 'Spot wieder sichtbar.';

  @override
  String get spotDetailFailedHideSpot =>
      'Spot konnte nicht ausgeblendet werden';

  @override
  String get spotDetailFailedUnhideSpot =>
      'Spot konnte nicht eingeblendet werden';

  @override
  String spotDetailErrorHidingSpot(String error) {
    return 'Fehler beim Ausblenden: $error';
  }

  @override
  String spotDetailErrorUnhidingSpot(String error) {
    return 'Fehler beim Einblenden: $error';
  }

  @override
  String get spotDetailNotMarkedAsDuplicate =>
      'Dieser Spot ist nicht als Duplikat markiert.';

  @override
  String get spotDetailModeratorsOnlyRemoveDuplicateStatus =>
      'Nur Moderatoren können den Duplikat-Status entfernen.';

  @override
  String get spotDetailRemoveDuplicateDialogBody =>
      'Der Duplikat-Status wird entfernt; der Spot gilt nicht mehr als Duplikat.\n\nFortfahren?';

  @override
  String get spotDetailRemoveButton => 'Entfernen';

  @override
  String get spotDetailUnableRemoveDuplicateStatusNow =>
      'Duplikat-Status kann gerade nicht entfernt werden.';

  @override
  String get spotDetailDuplicateStatusRemovedSuccess =>
      'Duplikat-Status entfernt.';

  @override
  String get spotDetailFailedRemoveDuplicateStatusGeneric =>
      'Duplikat-Status konnte nicht entfernt werden';

  @override
  String spotDetailErrorRemovingDuplicateStatus(String error) {
    return 'Fehler beim Entfernen des Duplikat-Status: $error';
  }

  @override
  String get spotDetailCheckingLinkedData => 'Verknüpfte Daten werden geprüft…';

  @override
  String get spotDetailDeleteSpotDialogTitle => 'Spot löschen';

  @override
  String get spotDetailDeleteSpotConfirmMessage =>
      'Diesen Spot wirklich löschen? Das kann nicht rückgängig gemacht werden.';

  @override
  String get spotDetailLinkedDataHeading => 'Dieser Spot hat verknüpfte Daten:';

  @override
  String spotDetailLinkedRatingsLine(int count) {
    return '• Bewertungen: $count';
  }

  @override
  String spotDetailLinkedReportsLine(int count) {
    return '• Offene Spot-Meldungen: $count';
  }

  @override
  String spotDetailLinkedDuplicatesLine(int count) {
    return '• Duplikat-Spots: $count';
  }

  @override
  String spotDetailLinkedCheckInsLine(int count) {
    return '• Check-ins: $count';
  }

  @override
  String spotDetailLinkedTrainingPlansLine(int count) {
    return '• Geplante Sessions: $count';
  }

  @override
  String spotDetailLinkedSpotListsLine(int count) {
    return '• Spot-Listen: $count';
  }

  @override
  String spotDetailLinkedEventsLine(int count) {
    return '• Events: $count';
  }

  @override
  String spotDetailLinkedVisitedLine(int count) {
    return '• Als „War ich schon“ markiert: $count';
  }

  @override
  String spotDetailLinkedWantToVisitLine(int count) {
    return '• Als „Möchte ich besuchen“ markiert: $count';
  }

  @override
  String get spotDetailResolveLinksBeforeDelete =>
      'Bitte diese Verknüpfungen auflösen, bevor du den Spot löschst.';

  @override
  String get spotDetailDeleteCheckFailed =>
      'Wir konnten nicht prüfen, was mit diesem Spot verknüpft ist, daher kann er gerade nicht gelöscht werden. Schließe dies und versuche es erneut.';

  @override
  String get spotDetailDeleteReportsHeading => 'Meldungen zu diesem Spot';

  @override
  String get spotDetailDeleteDoneReportsDontBlock =>
      'Erledigte Meldungen verhindern das Löschen nicht.';

  @override
  String get spotDetailDeleteReportStatusNew => 'Neu';

  @override
  String get spotDetailDeleteReportStatusReviewing => 'In Prüfung';

  @override
  String get spotDetailDeleteReportStatusDone => 'Erledigt';

  @override
  String get spotDetailDeleteReportCategoryDuplicate => 'Doppelter Spot';

  @override
  String get spotDetailDeleteReportCategoryPhotos => 'Fotovorschlag';

  @override
  String get spotDetailDeleteReportCategoryEdit => 'Änderungsvorschlag';

  @override
  String spotDetailDeleteReportNamesThisOriginal(String spotName) {
    return 'Meldet $spotName als Duplikat dieses Spots';
  }

  @override
  String get spotDetailDeleteOpenReportQueue => 'Meldungswarteschlange öffnen';

  @override
  String get spotDetailSpotDeletedSuccess => 'Spot gelöscht.';

  @override
  String get spotDetailFailedDeleteSpot => 'Spot konnte nicht gelöscht werden';

  @override
  String spotDetailErrorDeletingSpot(String error) {
    return 'Fehler beim Löschen des Spots: $error';
  }

  @override
  String get spotDetailFlagDuplicateDialogTitle => 'Als Duplikat melden';

  @override
  String get spotDetailFlagDuplicateIntro =>
      'Dieser Spot scheint ein Duplikat eines anderen zu sein. Bitte den Original-Spot unten auswählen.';

  @override
  String get spotDetailFlagDuplicateWhichQuestion =>
      'Von welchem Spot ist dies ein Duplikat?';

  @override
  String get spotDetailDuplicateSearchHint =>
      'Spot-URL einfügen oder Spot-ID eingeben';

  @override
  String get spotDetailSearch => 'Suchen';

  @override
  String get spotDetailNearbySpotsWithin50m =>
      'Spots in der Nähe (innerhalb ~50 m)';

  @override
  String get spotDetailFoundSpot => 'Gefundener Spot';

  @override
  String spotDetailSpotIdLabel(String id) {
    return 'Spot-ID: $id';
  }

  @override
  String get spotDetailRemoveSelectionTooltip => 'Auswahl entfernen';

  @override
  String get spotDetailImageFailedToLoad => 'Bild konnte nicht geladen werden';

  @override
  String get spotDetailClose => 'Schließen';

  @override
  String spotDetailExpandMoreCount(int count) {
    return 'noch $count';
  }

  @override
  String get spotDetailSubmit => 'Senden';

  @override
  String get spotDetailDuplicateReportSelectRequired =>
      'Bitte den Spot auswählen, dessen Duplikat dies ist.';

  @override
  String get spotDetailDuplicateSearchEmpty =>
      'Bitte Spot-ID oder URL eingeben';

  @override
  String get spotDetailDuplicateInvalidUrl => 'Ungültige Spot-ID oder URL';

  @override
  String get spotDetailDuplicateCannotSelectSelf =>
      'Ein Spot kann kein Duplikat von sich selbst sein';

  @override
  String get spotDetailDuplicateSpotNotFound => 'Spot nicht gefunden';

  @override
  String spotDetailDuplicateFailedLoadSpot(String error) {
    return 'Spot konnte nicht geladen werden: $error';
  }

  @override
  String get sourceDetailsLoadingSource => 'Quelle wird geladen...';

  @override
  String get sourceDetailsErrorTitle => 'Fehler';

  @override
  String get sourceDetailsNotFound => 'Quelle nicht gefunden';

  @override
  String get sourceDetailsTotalSpots => 'Spots gesamt';

  @override
  String get sourceDetailsFolders => 'Ordner';

  @override
  String get sourceDetailsGoToSource => 'Zur Quelle';

  @override
  String get sourceDetailsAdded => 'Hinzugefügt';

  @override
  String get sourceDetailsLastImported => 'Zuletzt importiert';

  @override
  String sourceDetailsRelativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Stunden',
      one: 'vor 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Minuten',
      one: 'vor 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get sourceDetailsRelativeJustNow => 'Gerade eben';

  @override
  String get eventSourceDetailsLoadingSource => 'Eventquelle wird geladen...';

  @override
  String get eventSourceDetailsTotalEvents => 'Events gesamt';

  @override
  String exploreEventCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Events',
      one: '1 Event',
    );
    return '$_temp0';
  }

  @override
  String spotTrackingSignInToViewList(String listName) {
    return 'Melde dich an, um deine Liste „$listName“ zu sehen';
  }

  @override
  String spotTrackingNoSpotsInList(String listName) {
    return 'Keine Spots in „$listName“';
  }

  @override
  String get spotTrackingAddedEmptyHint =>
      'Spots, die du zur Karte hinzufügst, erscheinen hier';

  @override
  String get spotTrackingAddedVisibilityUpdateFailed =>
      'Listensichtbarkeit konnte nicht aktualisiert werden';

  @override
  String get spotTrackingBuiltInListVisibilityUpdateFailed =>
      'Listensichtbarkeit konnte nicht aktualisiert werden';

  @override
  String get spotTrackingRatedEmptyHint =>
      'Spots, die du bewertest, erscheinen hier';

  @override
  String get spotTrackingAddedListPublicVisibilityHelp =>
      'Auf deinem Profil sichtbar. Du wirst auch als Ersteller:in auf jedem Spot genannt.';

  @override
  String get spotTrackingAddedListPrivateVisibilityHelp =>
      'Nur du siehst diese Liste. Du wirst weiterhin als Ersteller:in auf jedem Spot genannt.';

  @override
  String get spotTrackingRatedListPublicVisibilityHelp =>
      'Auf deinem Profil sichtbar. Deine Bewertungen erscheinen auch auf jedem Spot.';

  @override
  String get spotTrackingRatedListPrivateVisibilityHelp =>
      'Nur du siehst diese Liste. Deine Bewertungen erscheinen weiterhin auf jedem Spot.';

  @override
  String get spotListSaveTooltipSaveList => 'Liste speichern';

  @override
  String get spotListSaveTooltipSavedList => 'Liste gespeichert';

  @override
  String get spotListSaveSignInTitle => 'Anmelden, um Listen zu speichern';

  @override
  String get spotListSaveSignInBody =>
      'Speichere die Spot-Liste einer anderen Person in deinen Listen, damit du sie später wieder öffnen kannst.';

  @override
  String get spotListSaveSavedToProfile => 'Liste in deinen Listen gespeichert';

  @override
  String get spotListSaveCouldNotSaveList =>
      'Liste konnte nicht gespeichert werden';

  @override
  String get spotListSaveRemovedFromSavedLists =>
      'Aus gespeicherten Listen entfernt';

  @override
  String get spotListSaveCouldNotRemoveList =>
      'Liste konnte nicht entfernt werden';

  @override
  String get spotListSaveActionSaveList => 'Liste speichern';

  @override
  String get spotListSaveActionRemoveFromSaved => 'Aus Gespeichert entfernen';

  @override
  String get spotListSaveActionViewSavedLists => 'Gespeicherte Listen anzeigen';

  @override
  String get spotListDetailListNotFoundOrNotAccessible =>
      'Liste nicht gefunden oder nicht zugänglich';

  @override
  String get spotListDetailDeleteListTitle => 'Liste löschen';

  @override
  String spotListDetailDeleteListConfirmation(String name) {
    return 'Möchtest du „$name“ wirklich löschen? Diese Aktion kann nicht rückgängig gemacht werden.';
  }

  @override
  String get spotListDetailDeleteAction => 'Löschen';

  @override
  String get spotListDetailListDeleted => 'Liste gelöscht';

  @override
  String get spotListDetailFailedToDeleteList =>
      'Liste konnte nicht gelöscht werden';

  @override
  String get spotListDetailNoSpotsInThisList => 'Keine Spots in dieser Liste';

  @override
  String get spotListDetailEditListTitle => 'Liste bearbeiten';

  @override
  String get spotListEditNameLabel => 'Listenname *';

  @override
  String get spotListDetailMoreInfoLinkLabel => 'Link mit mehr Infos';

  @override
  String get spotListDetailMoreInfoLinkHint => 'https://…';

  @override
  String get spotListDetailMoreInfoLinkHelper =>
      'Eine Seite im Web mit mehr Informationen zu dieser Liste';

  @override
  String get spotListDetailMoreInfoLinkValidationError =>
      'Der Link mit mehr Infos muss eine gültige URL sein (http oder https), z. B. example.com oder https://example.com/page';

  @override
  String get spotListDetailSave => 'Speichern';

  @override
  String get spotListDetailListUpdated => 'Liste aktualisiert';

  @override
  String get spotListDetailFailedToUpdateList =>
      'Liste konnte nicht aktualisiert werden';

  @override
  String get spotListDetailVisibilityPublicList => 'Öffentliche Liste';

  @override
  String get spotListDetailVisibilityUnlistedList => 'Nicht gelistete Liste';

  @override
  String get spotListDetailVisibilityPrivateList => 'Private Liste';

  @override
  String get spotListDetailCouldNotOpenProfile =>
      'Profil konnte nicht geöffnet werden';

  @override
  String spotListDetailCreatedPart(String visibility, int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spots',
      one: '$count Spot',
    );
    return '$visibility mit $_temp0, erstellt $date';
  }

  @override
  String get spotListDetailCreatedBySuffix => ' von ';

  @override
  String spotListDetailLastUpdatedPart(String date) {
    return ', zuletzt aktualisiert $date.';
  }

  @override
  String get spotListDetailMoreInformationOn => 'Mehr Informationen auf ';

  @override
  String get detailExternalLinkCaption => 'Mehr Informationen';

  @override
  String detailExternalLinkOpenSemantics(String host) {
    return '$host öffnen';
  }

  @override
  String get spotListDetailCopiedToClipboard =>
      'Liste in die Zwischenablage kopiert!';

  @override
  String spotListDetailCopyFailed(String error) {
    return 'Liste konnte nicht kopiert werden: $error';
  }

  @override
  String get spotListDetailHighlightListOnMap => 'Liste auf Karte hervorheben';

  @override
  String get spotListDetailEditListTooltip => 'Liste bearbeiten';

  @override
  String get spotListDetailMenuEditList => 'Liste bearbeiten';

  @override
  String get spotListDetailMenuManageAccess => 'Zugriff verwalten';

  @override
  String get spotListsHubSharedWithMe => 'Mit mir geteilt';

  @override
  String spotListsHubSharedPending(String role) {
    return 'Einladung ausstehend · $role';
  }

  @override
  String spotListsHubSharedAccepted(String role) {
    return 'Geteilt · $role';
  }

  @override
  String get spotListAccessTitle => 'Zugriff';

  @override
  String get spotListAccessSubtitle =>
      'Lade Personen per Benutzername, User-ID oder Profil-URL ein.';

  @override
  String get spotListAccessInviteeLabel =>
      'Benutzername, User-ID oder Profil-URL';

  @override
  String get spotListAccessInviteeHint =>
      'trainer oder https://parkour.spot/user/…';

  @override
  String get spotListAccessInviteeRequired =>
      'Benutzername, User-ID oder Profil-URL eingeben';

  @override
  String get spotListAccessRoleEdit => 'Kann bearbeiten';

  @override
  String get spotListAccessRoleView => 'Nur ansehen';

  @override
  String get spotListAccessSendInvite => 'Einladung senden';

  @override
  String get spotListAccessPeopleTitle => 'Personen mit Zugriff';

  @override
  String get spotListAccessNobodyYet => 'Noch niemand sonst hat Zugriff';

  @override
  String get spotListAccessStatusPending => 'Ausstehend';

  @override
  String get spotListAccessStatusAccepted => 'Angenommen';

  @override
  String get spotListAccessCancelInvite => 'Einladung abbrechen';

  @override
  String get spotListAccessRemoveAccess => 'Zugriff entfernen';

  @override
  String get spotListAccessInviteSent => 'Einladung gesendet';

  @override
  String get spotListAccessInviteFailed =>
      'Einladung konnte nicht gesendet werden';

  @override
  String get spotListAccessUpdateFailed =>
      'Zugriff konnte nicht aktualisiert werden';

  @override
  String get spotListAccessRemovedMember => 'Zugriff entfernt';

  @override
  String get spotListAccessLeftList => 'Du hast diese Liste verlassen';

  @override
  String get spotListAccessAccept => 'Annehmen';

  @override
  String get spotListAccessDecline => 'Ablehnen';

  @override
  String get spotListAccessLeave => 'Liste verlassen';

  @override
  String get spotListAccessAccepted => 'Einladung angenommen';

  @override
  String get spotListAccessDeclined => 'Einladung abgelehnt';

  @override
  String get spotListAccessNoAccess =>
      'Du hast keinen geteilten Zugriff auf diese Liste';

  @override
  String get spotListAccessYourPendingInvite =>
      'Du hast eine ausstehende Einladung zu dieser Liste';

  @override
  String spotListAccessYourAccess(String role) {
    return 'Dein Zugriff: $role';
  }

  @override
  String get featuredSpotListsSectionTitle => 'Empfohlene Spot-Listen';

  @override
  String get spotListFeaturedBadge => 'Empfohlene Spot-Liste';

  @override
  String get spotListFeaturedBadgeShort => 'Empfohlen';

  @override
  String spotListSummaryMeta(String visibility, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spots',
      one: '$count Spot',
    );
    return '$visibility mit $_temp0';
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
      other: '$count Spots',
      one: '$count Spot',
    );
    return '$visibility mit $_temp0 von $name';
  }

  @override
  String get spotListFeaturedTooltip =>
      'Vom Parkour·Spot-Team hervorgehoben, damit die Community sie entdecken kann.';

  @override
  String get spotListFeatureThisList => 'Empfehlen';

  @override
  String get spotListRemoveFromFeatured => 'Nicht mehr empfehlen';

  @override
  String get spotListFeaturedUpdated => 'Empfehlungsstatus aktualisiert';

  @override
  String get spotListFeaturedUpdateFailed =>
      'Empfehlungsstatus konnte nicht aktualisiert werden';

  @override
  String get spotListFeaturePublicOnlyHint =>
      'Nur öffentliche Listen können empfohlen werden';

  @override
  String get spotOnFeaturedListsTitle => 'In empfohlenen Listen';

  @override
  String get spotListEditDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get spotListEditDiscardMessage =>
      'Deine Bearbeitungen an dieser Liste gehen verloren.';

  @override
  String get spotListEditDiscardAction => 'Verwerfen';

  @override
  String get spotListEditAddSection => 'Abschnitt hinzufügen';

  @override
  String get spotListEditAddSpots => 'Spots hinzufügen';

  @override
  String get spotListEditAddSpotsTooltip =>
      'Spots zu diesem Abschnitt hinzufügen';

  @override
  String get spotListEditAddSpotsToListTooltip => 'Spots hinzufügen';

  @override
  String get spotListEditNoSpotsInList => 'Noch keine Spots in dieser Liste';

  @override
  String get spotListEditSectionTitleLabel => 'Abschnittstitel';

  @override
  String get spotListEditSectionTextLabel => 'Abschnittstext';

  @override
  String get spotListEditAddSectionTitle => 'Titel hinzufügen';

  @override
  String get spotListEditEditSectionTooltip => 'Abschnitt bearbeiten';

  @override
  String get spotListEditDoneSectionTooltip => 'Fertig';

  @override
  String get spotListEditNoSpotsInSection => 'Keine Spots in diesem Abschnitt';

  @override
  String get spotListEditEmptySectionsRemovedOnSave =>
      'Leere Abschnitte werden beim Speichern entfernt';

  @override
  String get spotListEditRemoveSpotTitle => 'Aus Liste entfernen';

  @override
  String spotListEditRemoveSpotMessage(String name) {
    return '„$name“ aus dieser Liste entfernen?';
  }

  @override
  String get spotListEditRemoveSpotAction => 'Entfernen';

  @override
  String get spotListEditRemoveSpotTooltip => 'Aus Liste entfernen';

  @override
  String get spotListEditAddNoteTooltip => 'Notiz hinzufügen';

  @override
  String get spotListEditEditNoteTooltip => 'Notiz bearbeiten';

  @override
  String get spotListEditNoteLabel => 'Notiz zu diesem Spot';

  @override
  String get spotListEditRemoveNoteTooltip => 'Notiz entfernen';

  @override
  String get spotListEditDoneNoteTooltip => 'Fertig';

  @override
  String get spotListEditDeleteSectionTooltip => 'Abschnitt löschen';

  @override
  String get spotListEditDeleteSectionTitle => 'Abschnitt löschen?';

  @override
  String get spotListEditDeleteSectionMessage =>
      'Spots in diesem Abschnitt werden aus der Liste entfernt.';

  @override
  String get spotListEditDragHandleTooltip => 'Ziehen zum Umsortieren';

  @override
  String get spotListEditVisibilityPublic => 'Öffentlich';

  @override
  String get spotListEditVisibilityUnlisted => 'Nicht gelistet';

  @override
  String get spotListEditVisibilityPrivate => 'Privat';

  @override
  String get spotListEditVisibilityPublicHelp =>
      'Auf deinem Profil gelistet und für alle sichtbar';

  @override
  String get spotListEditVisibilityUnlistedHelp =>
      'Über einen direkten Link sichtbar, aber auf deinem Profil verborgen';

  @override
  String get spotListEditVisibilityPrivateHelp =>
      'Nur für dich und eingeladene Personen sichtbar';

  @override
  String get spotListDetailMenuDeleteList => 'Liste löschen';

  @override
  String get spotListDetailPageTitle => 'Spot-Liste';

  @override
  String get spotListDetailListNotFound => 'Liste nicht gefunden';

  @override
  String spotListDetailMetaDescriptionFallback(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Parkour-Spots',
      one: '1 Parkour-Spot',
    );
    return 'Eine kuratierte Liste mit $_temp0 auf Parkour·Spot';
  }

  @override
  String detailUpcomingEventLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bevorstehende Events',
      one: 'Bevorstehendes Event',
    );
    return '$_temp0';
  }

  @override
  String detailUpcomingEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere',
      one: '1 weiteres',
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
      other: 'Vergangene Events',
      one: 'Vergangenes Event',
    );
    return '$_temp0';
  }

  @override
  String detailPastEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vergangene Events',
      one: '1 vergangenes Event',
    );
    return '$_temp0';
  }

  @override
  String get detailLinkedEventHappeningLabel => 'Läuft gerade';

  @override
  String get detailLinkedEventPastLabel => 'Vergangen';

  @override
  String get publicProfilePageTitle => 'Profil';

  @override
  String get publicProfileShareProfileTooltip => 'Profil teilen';

  @override
  String get publicProfileErrorLoadingProfile =>
      'Fehler beim Laden des Profils';

  @override
  String get publicProfilePleaseTryAgainLater =>
      'Bitte versuche es später erneut';

  @override
  String publicProfileMetaDescription(String name, String defaultDescription) {
    return 'Sieh dir die Parkour-Spots und Listen von $name auf Parkour·Spot an — $defaultDescription';
  }

  @override
  String get publicProfileProfileNotFound => 'Profil nicht gefunden';

  @override
  String get publicProfileNotFoundOrPrivate =>
      'Dieses Profil existiert nicht oder ist privat.';

  @override
  String publicProfileMemberSince(String date) {
    return 'Mitglied seit $date';
  }

  @override
  String get publicProfileEditProfileTooltip => 'Profil bearbeiten';

  @override
  String get publicProfileSpotTracking => 'Spot-Tracking';

  @override
  String get publicProfileNoSpotsYet => 'Noch keine Spots';

  @override
  String get publicProfileAddSpotsFromSpotDetailPages =>
      'Füge Spots von Spot-Detailseiten hinzu';

  @override
  String get publicProfileBeenTo => 'Schon besucht';

  @override
  String get publicProfileMyCheckInsSubtitle =>
      'Anstehende geplante Sessions und deine Check-in-Historie';

  @override
  String get myCheckInsSignInPrompt =>
      'Melde dich an, um deine Check-ins und geplanten Sessions zu sehen';

  @override
  String get myCheckInsLoadMore => 'Mehr laden';

  @override
  String get myCheckInsEmptyTitle =>
      'Noch keine Check-ins oder geplanten Sessions';

  @override
  String get myCheckInsEmptyDescription =>
      'Öffne einen Spot, um einzuchecken oder eine Session zu planen. Bis zur von dir gesetzten Endzeit sehen andere dich dort als „gerade hier“, sofern du es nicht privat hältst.';

  @override
  String get myCheckInsIntro =>
      'Geplante Sessions zeigen anstehende Zeiten, die du an Spots geplant hast. Ein Check-in speichert einen Besuch – wann du angekommen bist und bis wann du voraussichtlich bleibst. Öffentliche Einträge können dich auf einem Spot bis zu deiner Endzeit zeigen; private sind nur für dich sichtbar.';

  @override
  String get myCheckInsUpcomingPlansTitle => 'Bevorstehende Sessions';

  @override
  String get myCheckInsPastCheckInsTitle => 'Check-ins';

  @override
  String get myCheckInsNoCheckInsYet => 'Noch keine Check-ins erfasst.';

  @override
  String get myCheckInsCheckInsLoadFailed =>
      'Check-ins konnten nicht geladen werden.';

  @override
  String get myCheckInsSpotFallback => 'Spot';

  @override
  String get myCheckInsPrivateOnlyYou => 'Privat — nur du kannst das sehen';

  @override
  String myCheckInsDurationDaysShort(int count) {
    return '${count}T';
  }

  @override
  String myCheckInsDurationHoursShort(int count) {
    return '${count}Std';
  }

  @override
  String myCheckInsDurationMinutesShort(int count) {
    return '${count}Min';
  }

  @override
  String get publicProfileYours => 'Deine Spot-Listen';

  @override
  String get publicProfileCreateYourFirstList => 'Erstelle deine erste Liste';

  @override
  String get publicProfileSaved => 'Gespeicherte Spot-Listen';

  @override
  String get publicProfilePublicSpotLists => 'Öffentliche Spot-Listen';

  @override
  String get publicProfilePublicSpotListsEmpty =>
      'Listen, die du öffentlich machst, erscheinen hier für alle, die dein Profil besuchen – ebenso die Spots, die du hinzugefügt oder bewertet hast, wenn du sie teilen möchtest.';

  @override
  String get publicProfileManageLists => 'Listen verwalten';

  @override
  String get publicProfileNoSavedListsYet => 'Noch keine gespeicherten Listen';

  @override
  String get publicProfileSaveListsHint =>
      'Speichere Listen, die du auf Listenseiten anderer Nutzer findest';

  @override
  String get publicProfileSavedListsUnavailable =>
      'Deine gespeicherten Listen sind nicht mehr verfügbar oder wurden entfernt.';

  @override
  String get publicProfileListCreatedSuccessfully =>
      'Liste erfolgreich erstellt';

  @override
  String get publicProfileChangeProfilePicture => 'Profilbild ändern';

  @override
  String get publicProfileChooseFromGallery => 'Aus Galerie wählen';

  @override
  String get publicProfileTakePhoto => 'Foto aufnehmen';

  @override
  String get publicProfileRemovePicture => 'Bild entfernen';

  @override
  String publicProfileErrorPickingImage(String error) {
    return 'Fehler beim Auswählen des Bildes: $error';
  }

  @override
  String publicProfileErrorTakingPhoto(String error) {
    return 'Fehler beim Aufnehmen des Fotos: $error';
  }

  @override
  String get publicProfileProcessingImage => 'Bild wird verarbeitet...';

  @override
  String get publicProfileReadingImage => 'Bild wird gelesen...';

  @override
  String get publicProfileUploading => 'Wird hochgeladen...';

  @override
  String get publicProfileFinishing => 'Wird abgeschlossen...';

  @override
  String get publicProfileUpdatingProfile => 'Profil wird aktualisiert...';

  @override
  String get publicProfileProfilePictureUpdatedSuccessfully =>
      'Profilbild erfolgreich aktualisiert';

  @override
  String get publicProfileFailedToUpdateProfilePicture =>
      'Profilbild konnte nicht aktualisiert werden';

  @override
  String publicProfileErrorUploadingProfilePicture(String error) {
    return 'Fehler beim Hochladen des Profilbildes: $error';
  }

  @override
  String get publicProfileRemoveProfilePicture => 'Profilbild entfernen';

  @override
  String get publicProfileRemoveProfilePictureConfirmation =>
      'Möchtest du dein Profilbild wirklich entfernen?';

  @override
  String get publicProfileProfilePictureRemovedSuccessfully =>
      'Profilbild erfolgreich entfernt';

  @override
  String get publicProfileFailedToRemoveProfilePicture =>
      'Profilbild konnte nicht entfernt werden';

  @override
  String publicProfileErrorRemovingProfilePicture(String error) {
    return 'Fehler beim Entfernen des Profilbildes: $error';
  }

  @override
  String get publicProfileProfileCopiedToClipboard =>
      'Profil in die Zwischenablage kopiert!';

  @override
  String publicProfileFailedToCopyProfile(String error) {
    return 'Profil konnte nicht kopiert werden: $error';
  }

  @override
  String get yearReviewPageTitle => 'Jahresrückblick';

  @override
  String get yearReviewCardLoading => 'Die Karte wird erstellt…';

  @override
  String get yearReviewAboutTitle => 'Eine Karte von Leuten, die trainieren';

  @override
  String yearReviewAboutBody(String name) {
    return 'Parkour·Spot ist eine freie, offene Karte mit Parkour-Spots auf der ganzen Welt. Jeder Spot, jedes Foto und jede Bewertung darauf kommt von Leuten wie $name. Füg die Orte hinzu, an denen du trainierst, damit andere sie auch finden.';
  }

  @override
  String get yearReviewAddSpot => 'Einen Spot hinzufügen';

  @override
  String yearReviewOwnCardHint(String year) {
    return 'Trag bis zum 31. Dezember etwas bei und du bekommst deine eigene $year-Karte.';
  }

  @override
  String get yearReviewIsThisYou => 'Bist du das? Anmelden';

  @override
  String get yearReviewShareStory => 'In deiner Story teilen';

  @override
  String get yearReviewShareSquare => 'Quadratisches Bild teilen';

  @override
  String get yearReviewCopyLink => 'Link kopieren';

  @override
  String get yearReviewLinkCopied => 'Link kopiert';

  @override
  String get yearReviewImageSaved => 'Bild in deinen Downloads gespeichert';

  @override
  String get yearReviewImageFailed =>
      'Das Bild konnte nicht geladen werden. Versuche es gleich noch einmal.';

  @override
  String get yearReviewOpenMap => 'Karte öffnen';

  @override
  String yearReviewSeeProfile(String name) {
    return 'Profil von $name ansehen';
  }

  @override
  String yearReviewSpotsTitle(String year) {
    return 'Spots aus $year';
  }

  @override
  String yearReviewMoreSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Und $count weitere Spots',
      one: 'Und 1 weiterer Spot',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewSoFarNote =>
      'Diese Zahlen werden bis zum 31. Dezember aktualisiert. Trag bis dahin einen Spot ein, dann erscheint er auf deiner Karte.';

  @override
  String get yearReviewNotFoundTitle => 'Kein Jahresrückblick gefunden';

  @override
  String yearReviewNotFoundBody(String year) {
    return 'Dieses Profil ist privat oder hat keine Beiträge aus $year.';
  }

  @override
  String get yearReviewLoadError =>
      'Der Jahresrückblick konnte nicht geladen werden. Prüf deine Verbindung und versuch es noch einmal.';

  @override
  String get yearReviewRetry => 'Erneut versuchen';

  @override
  String get yearReviewKindSpotAdded => 'Hinzugefügt';

  @override
  String get yearReviewKindPhotosAdded => 'Fotos hinzugefügt';

  @override
  String get yearReviewKindSpotImproved => 'Verbessert';

  @override
  String get yearReviewKindCheckIn => 'Hier trainiert';

  @override
  String get yearReviewKindRated => 'Bewertet';

  @override
  String yearReviewBannerOwnTitle(String year) {
    return 'Dein $year auf Parkour·Spot';
  }

  @override
  String get yearReviewBannerOwnBody =>
      'Sieh dir die Spots an, die du dieses Jahr mitgestaltet hast, und teile sie.';

  @override
  String yearReviewBannerOtherTitle(String name, String year) {
    return 'Jahresrückblick $year von $name';
  }

  @override
  String get yearReviewAboutBodyNoName =>
      'Parkour·Spot ist eine freie, offene Karte mit Parkour-Spots auf der ganzen Welt. Jeder Spot, jedes Foto und jede Bewertung darauf kommt von Leuten, die trainieren, wie der Person hinter dieser Karte. Füg die Orte hinzu, an denen du trainierst, damit andere sie auch finden.';

  @override
  String get yearReviewSeeProfileNoName => 'Profil ansehen';

  @override
  String get yearReviewShareThisCard => 'Diese Karte teilen';

  @override
  String yearReviewOwnThanks(String year) {
    return 'Danke, dass du $year die Karte mitgestaltet hast';
  }

  @override
  String get yearReviewOwnPrivateTitle => 'Dein Jahr ist privat';

  @override
  String yearReviewOwnPrivateBody(String year) {
    return 'Dein Profil ist privat, darum hat dein $year keine öffentliche Seite und keine Karte. Mach dein Profil in den Einstellungen öffentlich, um eine zum Teilen zu bekommen.';
  }

  @override
  String get yearReviewOpenSettings => 'Einstellungen öffnen';

  @override
  String yearReviewCardImageLabel(String sentence) {
    return 'Jahresrückblick: $sentence';
  }

  @override
  String get profileContributionsTitle => 'Beiträge';

  @override
  String get profileContributionsGroupMap => 'Die Karte aufbauen';

  @override
  String get profileContributionsGroupPeople => 'Leute zusammenbringen';

  @override
  String get profileContributionsGroupGuide => 'Anderen weiterhelfen';

  @override
  String profileContributionsSpotsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spots hinzugefügt',
      one: 'Spot hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsSpotsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spots verbessert',
      one: 'Spot verbessert',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsPhotosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fotos hinzugefügt',
      one: 'Foto hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Events erstellt',
      one: 'Event erstellt',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Events verbessert',
      one: 'Event verbessert',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Check-ins',
      one: 'Check-in',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsRatings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spots bewertet',
      one: 'Spot bewertet',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listen geteilt',
      one: 'Liste geteilt',
    );
    return '$_temp0';
  }

  @override
  String get profileContributionsEmptyTitle => 'Hier erscheinen deine Beiträge';

  @override
  String get profileContributionsEmptyBody =>
      'Füge einen Spot hinzu, teile ein Foto oder bewerte einen Spot, an dem du trainierst. Alles, was du beiträgst, hilft anderen, gute Trainingsorte zu finden.';

  @override
  String get profileContributionsEmptyAction => 'Spot hinzufügen';

  @override
  String get publicProfileSettingsTitle => 'Profileinstellungen';

  @override
  String get publicProfileEmailLabel => 'E-Mail';

  @override
  String get publicProfileEmailNotShownHint =>
      'Deine E-Mail wird nicht öffentlich angezeigt.';

  @override
  String get publicProfileDisplayNameLabel => 'Anzeigename';

  @override
  String get publicProfileNoDisplayNameSet => 'Kein Anzeigename gesetzt';

  @override
  String get publicProfileEditAction => 'Bearbeiten';

  @override
  String get publicProfileDisplayNameHint => 'Gib deinen Namen ein';

  @override
  String publicProfileDisplayNameHelper(int max) {
    return 'So wird dein Name anderen angezeigt';
  }

  @override
  String publicProfileDisplayNameMaxLengthError(int max) {
    return 'Der Anzeigename darf höchstens 50 Zeichen haben';
  }

  @override
  String get publicProfileDisplayNameUpdated => 'Anzeigename aktualisiert';

  @override
  String get publicProfileDisplayNameRemoved => 'Anzeigename entfernt';

  @override
  String get publicProfileDisplayNameUpdateFailed =>
      'Anzeigename konnte nicht aktualisiert werden';

  @override
  String get publicProfileSaveAction => 'Speichern';

  @override
  String get publicProfileUsernameLabel => 'Benutzername';

  @override
  String get publicProfileNoUsernameSet => 'Kein Benutzername gesetzt';

  @override
  String get publicProfileUsernameHint => 'Gib einen Benutzernamen ein';

  @override
  String get publicProfileUsernameHelper =>
      'Eindeutig und Teil deiner Profil-URL';

  @override
  String get publicProfileUsernameEmpty => 'Benutzername darf nicht leer sein';

  @override
  String get publicProfileUsernameTaken =>
      'Dieser Benutzername ist bereits vergeben';

  @override
  String get publicProfileUsernameUpdated => 'Benutzername aktualisiert';

  @override
  String get publicProfileUsernameUpdateFailed =>
      'Benutzername konnte nicht aktualisiert werden';

  @override
  String get publicProfileInstagramLabel => 'Instagram';

  @override
  String get publicProfileNoInstagramSet => 'Kein Instagram gesetzt';

  @override
  String get publicProfileAddAction => 'Hinzufügen';

  @override
  String get publicProfileInstagramLinkLabel => 'Instagram-Link';

  @override
  String get publicProfileInstagramLinkHint => 'https://instagram.com/deinname';

  @override
  String get publicProfileInstagramLinkHelper =>
      'Vollständige URL zu deinem Instagram-Profil';

  @override
  String get publicProfileInstagramInvalid =>
      'Bitte gib eine gültige Instagram-URL ein';

  @override
  String get publicProfileInstagramRemoved => 'Instagram-Link entfernt';

  @override
  String get publicProfileInstagramUpdated => 'Instagram-Link aktualisiert';

  @override
  String get publicProfileInstagramUpdateFailed =>
      'Instagram-Link konnte nicht aktualisiert werden';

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
  String get publicProfilePrivacyTitle => 'Privatsphäre';

  @override
  String get publicProfilePrivacyPublicLabel => 'Öffentliches Profil';

  @override
  String get publicProfilePrivacyPrivateLabel => 'Privates Profil';

  @override
  String get publicProfilePrivacyPublicDescription =>
      'Jeder kann dein Profil und öffentliche Listen sehen.';

  @override
  String get publicProfilePrivacyPrivateDescription =>
      'Nur du kannst dein Profil sehen.';

  @override
  String get publicProfilePrivacyNowPublic =>
      'Dein Profil ist jetzt öffentlich';

  @override
  String get publicProfilePrivacyNowPrivate => 'Dein Profil ist jetzt privat';

  @override
  String get publicProfileFailedToUpdateProfilePrivacy =>
      'Profil-Privatsphäre konnte nicht aktualisiert werden';

  @override
  String get eventDetailRouteErrorLoading => 'Fehler beim Laden des Events';

  @override
  String get eventDetailRouteTryAgainLater => 'Bitte versuche es später erneut';

  @override
  String get eventDetailRouteNotFound => 'Event nicht gefunden';

  @override
  String get eventDetailRouteGoToExplore => 'Zur Entdecken-Ansicht';

  @override
  String get eventDetailStartsLabel => 'Beginn';

  @override
  String get eventDetailEndsLabel => 'Ende';

  @override
  String get eventDetailLocationLabel => 'Ort';

  @override
  String get eventDetailOpenInMaps => 'In Karten öffnen';

  @override
  String get eventDetailLinkedSpotsLabel => 'Verknüpfte Spots';

  @override
  String get eventDetailNoLinkedSpots => 'Keine verknüpften Spots gefunden.';

  @override
  String get eventDetailLinkedSpotListsLabel => 'Verknüpfte Spot-Listen';

  @override
  String get eventDetailNoLinkedSpotLists =>
      'Keine verknüpften Spot-Listen gefunden.';

  @override
  String get eventDetailEventSpotsLabel => 'Spots für dieses Event';

  @override
  String get eventDetailNoEventSpots => 'Event-Spotliste nicht gefunden.';

  @override
  String get eventDetailEventSpotListViewAll => 'Spotliste ansehen';

  @override
  String get eventDetailEventSpotListSeeOnMap => 'Auf der Karte anzeigen';

  @override
  String eventDetailEventSpotListMoreSpots(int count) {
    return '+ $count weitere';
  }

  @override
  String get eventDetailEventSpotLocationsLabel => 'Event-Standorte';

  @override
  String get eventDetailNoEventSpotLocations => 'Event-Spots nicht gefunden.';

  @override
  String get eventDetailEventSpotViewDetails => 'Spot ansehen';

  @override
  String get adminEventEditTitle => 'Event bearbeiten';

  @override
  String get adminEventEditSave => 'Änderungen speichern';

  @override
  String get adminEventExternalSyncWarningTitle => 'Externes Kalender-Event';

  @override
  String get adminEventExternalSyncWarningBody =>
      'Die nächste Synchronisation kann Titel, Zeitplan, Beschreibung und Veranstaltungsort aus dem externen Feed überschreiben. Verknüpfte Spots und Spot-Listen werden hier verwaltet und werden durch die Synchronisation nicht gelöscht.';

  @override
  String get adminEventLinkedSpotListsTitle => 'Verknüpfte Spot-Listen';

  @override
  String get adminEventAddSpotList => 'Liste hinzufügen';

  @override
  String get adminEventNoLinkedSpotLists => 'Noch keine Spot-Listen ausgewählt';

  @override
  String get adminSpotListSelectionTitle => 'Spot-Liste auswählen';

  @override
  String get adminSpotListSelectionInputLabel => 'Listen-ID oder URL';

  @override
  String get adminSpotListSelectionInputHint =>
      'listen-id oder https://parkour.spot/list/…';

  @override
  String get adminSpotListSelectionLookup => 'Suchen';

  @override
  String get adminSpotListSelectionSelect => 'Auswählen';

  @override
  String get adminSpotListSelectionInvalidInput =>
      'Listen-ID oder /list/…-URL eingeben';

  @override
  String get adminSpotListSelectionNotFound =>
      'Spot-Liste nicht gefunden oder nicht zugänglich';

  @override
  String get adminSpotListSelectionPrivateList =>
      'Private Listen können nicht mit Events verknüpft werden';

  @override
  String get adminSpotListSelectionLoadFailed =>
      'Spot-Liste konnte nicht geladen werden';

  @override
  String adminSpotListSelectionFoundSubtitle(String visibility, int count) {
    return '$visibility · $count Spots';
  }

  @override
  String get spotListSelectionYourLists => 'Deine Listen';

  @override
  String get spotListSelectionLookUpOther => 'Oder eine andere Liste suchen';

  @override
  String get spotListSelectionAlreadyLinked =>
      'Diese Liste ist bereits verknüpft';

  @override
  String get eventDetailAdminEditEvent => 'Event bearbeiten';

  @override
  String get eventDetailMenuEditEventSubtitleNative =>
      'Zuerst natives Event erstellen';

  @override
  String get eventDetailMenuEditEventSubtitleMod => 'Nur Moderator';

  @override
  String get eventDetailExternalSourceCannotEdit =>
      'Events aus externen Quellen können nicht bearbeitet werden. Erstelle zuerst ein natives Event über „Als Duplikat markieren“ → „Natives Event erstellen“.';

  @override
  String get eventDetailSourceLabel => 'Quelle';

  @override
  String get eventDetailAdminMenuTooltip => 'Admin';

  @override
  String get eventDetailStaffMenuTooltip => 'Team';

  @override
  String get eventDetailMenuCreateNative => 'Natives Event erstellen';

  @override
  String get eventDetailMenuCreateNativeSubtitle =>
      'Aus externer Quelle kopieren';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleYes =>
      'Fotos für dieses Event einreichen';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleNo =>
      'Für Duplikate nicht verfügbar';

  @override
  String get eventDetailMenuSuggestEditSubtitleYes =>
      'Änderungen an diesem Event vorschlagen';

  @override
  String get eventDetailMenuSuggestEditSubtitleNo =>
      'Für Duplikate nicht verfügbar';

  @override
  String get eventDetailMenuSuggestBlockedUnavailable =>
      'Gerade nicht verfügbar';

  @override
  String get eventDetailCreateNativeDialogTitle => 'Natives Event erstellen';

  @override
  String get eventDetailCreateNativeDialogBody =>
      'Dadurch wird ein neues natives Event auf Basis dieses Events erstellt und das aktuelle Event als Duplikat markiert. Eventdaten (Titel, Beschreibung, Zeitplan, Ort, Bilder, Website und verknüpfte Spots) werden in das neue native Event kopiert.';

  @override
  String get eventDetailNotExternalSource =>
      'Dieses Event stammt nicht aus einer externen Quelle.';

  @override
  String get eventDetailMustBeLoggedInCreateNative =>
      'Du musst angemeldet sein, um ein natives Event zu erstellen.';

  @override
  String get eventDetailUnableCreateNativeNow =>
      'Natives Event kann gerade nicht erstellt werden.';

  @override
  String get eventDetailFailedCreateNative =>
      'Natives Event konnte nicht erstellt werden';

  @override
  String get eventDetailNativeCreatedDuplicateMarked =>
      'Natives Event erstellt und aktuelles Event als Duplikat markiert.';

  @override
  String get eventDetailMarkDuplicateNativeOnlyHint =>
      'Nur native Events können ausgewählt werden. Um ein natives Event aus einem externen Event zu erstellen, nutze „Natives Event erstellen“ im Event-Menü.';

  @override
  String eventDetailEventCreatedOnDateBy(String date) {
    return 'Event erstellt $date von ';
  }

  @override
  String get eventDetailEventCreatedBy => 'Event erstellt von ';

  @override
  String eventDetailEventCreatedOnDate(String date) {
    return 'Event erstellt $date';
  }

  @override
  String eventDetailEventImportedOnDateFrom(String date) {
    return 'Event importiert $date von ';
  }

  @override
  String get eventDetailEventImportedFrom => 'Event importiert von ';

  @override
  String get eventDetailOriginalEventFallback => 'Original-Event';

  @override
  String get eventDetailDuplicateBannerTitle => 'Doppelter Eintrag';

  @override
  String get eventDetailDuplicateBannerBody =>
      'Dieser Eintrag ist als Duplikat markiert. Öffne das Haupt-Event für die kanonischen Details.';

  @override
  String get eventDetailLinkedDuplicatesHeading => 'Duplikat-Einträge';

  @override
  String get eventDetailMarkDuplicateStaffOnly =>
      'Nur Teammitglieder können Event-Duplikate verwalten.';

  @override
  String get eventDetailMenuHideEvent => 'Event ausblenden';

  @override
  String get eventDetailMenuHideEventSubtitle =>
      'Für die Öffentlichkeit ausblenden';

  @override
  String get eventDetailMenuUnhideEvent => 'Event einblenden';

  @override
  String get eventDetailMenuUnhideEventSubtitle => 'Wieder öffentlich anzeigen';

  @override
  String get eventDetailHiddenBanner =>
      'Dieses Event ist für die Öffentlichkeit ausgeblendet. Es existiert wahrscheinlich nicht mehr oder entspricht nicht unseren Richtlinien. Es erscheint nicht in Suchergebnissen oder auf der Karte.';

  @override
  String get eventDetailModeratorsOnlyHideUnhide =>
      'Nur Moderatoren können Events aus- oder einblenden.';

  @override
  String get eventDetailHideEventTitle => 'Event ausblenden';

  @override
  String get eventDetailUnhideEventTitle => 'Event einblenden';

  @override
  String get eventDetailHideEventMessage =>
      'Das Event wird für die Öffentlichkeit ausgeblendet. Ausgeblendete Events erscheinen nicht in Suche oder auf der Karte; Daten bleiben erhalten und können später wieder sichtbar gemacht werden.';

  @override
  String get eventDetailUnhideEventMessage =>
      'Das Event wird wieder öffentlich sichtbar und erscheint erneut in Suche und auf der Karte.';

  @override
  String get eventDetailUnableHideUnhideNow =>
      'Event kann gerade nicht aus- oder eingeblendet werden.';

  @override
  String get eventDetailEventHiddenSuccess => 'Event erfolgreich ausgeblendet.';

  @override
  String get eventDetailEventUnhiddenSuccess =>
      'Event erfolgreich eingeblendet.';

  @override
  String get eventDetailFailedHideEvent =>
      'Event konnte nicht ausgeblendet werden';

  @override
  String get eventDetailFailedUnhideEvent =>
      'Event konnte nicht eingeblendet werden';

  @override
  String get eventDetailMarkDuplicatePickNativeTitle =>
      'Als Duplikat eines nativen Events markieren';

  @override
  String get eventDetailMarkDuplicateSearchHint => 'Eventname, URL oder ID';

  @override
  String get eventDetailMarkDuplicateNotFoundOrInvalid =>
      'Wähle ein passendes Event aus der Liste oder gib eine gültige Event-ID oder einen /event/…-Link ein.';

  @override
  String get eventDetailMarkDuplicateTargetNotNative =>
      'Dieses Event ist kein natives parkour.spot-Event. Nur native Events können das Original sein.';

  @override
  String get eventDetailMarkDuplicateTargetIsDuplicate =>
      'Dieses Event ist bereits als Duplikat eines anderen Events markiert.';

  @override
  String get eventDetailMarkDuplicateUseButton => 'Dieses Event verwenden';

  @override
  String get eventDetailMarkDuplicateSuggestionsHeader =>
      'Events in der Nähe um diese Termine';

  @override
  String get eventDetailMarkDuplicateNoSuggestions =>
      'Keine Events in der Nähe innerhalb einer Woche um die Termine dieses Events gefunden.';

  @override
  String get eventDetailDuplicatePickerNativeChip => 'Nativ';

  @override
  String get eventDetailMarkDuplicateSuggestionNotSelectable =>
      'Kann nicht ausgewählt werden. Erstelle zuerst ein natives Event.';

  @override
  String eventDetailMarkDuplicateConfirmBody(String title) {
    return 'Dieses Event als Duplikat von „$title“ markieren?';
  }

  @override
  String get eventDetailMarkDuplicateTitle => 'Als Duplikat markieren';

  @override
  String eventDetailMarkDuplicateBody(String title) {
    return 'Dieses Event als Duplikat von „$title“ markieren? Das kann später rückgängig gemacht werden.';
  }

  @override
  String get eventDetailMarkDuplicateAddToOriginal =>
      'Wähle, was zum Original-Event hinzugefügt werden soll:';

  @override
  String get eventDetailMarkDuplicatePhotos => 'Fotos';

  @override
  String get eventDetailMarkDuplicateLinkedSpots => 'Verknüpfte Spots';

  @override
  String get eventDetailMarkDuplicateOverwrite =>
      'Wähle, was im Original-Event überschrieben werden soll (falls gesetzt):';

  @override
  String get eventDetailMarkDuplicateEventTitle => 'Titel';

  @override
  String get eventDetailMarkDuplicateDescription => 'Beschreibung';

  @override
  String get eventDetailMarkDuplicateLocation => 'Standort';

  @override
  String get eventDetailMarkDuplicateSchedule => 'Zeitplan';

  @override
  String get eventDetailMarkDuplicateWebsite => 'Website';

  @override
  String get eventDetailMarkDuplicateParkourScoreIds => 'ParkourScore-IDs';

  @override
  String get eventDetailMarkDuplicateSuccess => 'Event als Duplikat markiert.';

  @override
  String get eventDuplicateChangesTitle => 'Duplikat aktualisiert';

  @override
  String eventDuplicateChangesBody(String title) {
    return 'Dieses Duplikat hat sich geändert, nachdem es als solches markiert wurde. Wähle Werte, die nach „$title“ kopiert werden sollen. Auswahl übernehmen kopiert diese und verwirft alle nicht ausgewählten. Alles verwerfen löscht jede Änderung ohne zu kopieren.';
  }

  @override
  String get eventDuplicateChangesReview => 'Änderungen prüfen';

  @override
  String get eventDuplicateChangesApply => 'Auswahl übernehmen';

  @override
  String get eventDuplicateChangesDismiss => 'Alles verwerfen';

  @override
  String get eventDuplicateChangesApplySuccess =>
      'Original-Event aktualisiert.';

  @override
  String get eventDuplicateChangesDismissSuccess =>
      'Duplikatänderungen verworfen.';

  @override
  String get eventDuplicateChangesChip => 'Duplikat aktualisiert';

  @override
  String get eventDuplicateChangesQueueTitle => 'Duplikat-Updates';

  @override
  String get eventDuplicateChangesQueueSubtitle =>
      'Duplikate prüfen, die nach der Verknüpfung geändert wurden';

  @override
  String get eventDuplicateChangesQueueEmpty =>
      'Keine Duplikat-Events mit ausstehenden Änderungen';

  @override
  String get eventDuplicateChangesBannerTitle => 'Duplikat aktualisiert';

  @override
  String get eventDuplicateChangesBannerBody =>
      'Felder haben sich geändert, nachdem dieses Event als Duplikat markiert wurde.';

  @override
  String get eventDuplicateChangesMenuItem => 'Duplikatänderungen prüfen';

  @override
  String get eventDuplicateChangesMenuSubtitle =>
      'Ausgewählte Felder ins Original kopieren oder alles verwerfen';

  @override
  String get eventDuplicateChangesFailed =>
      'Duplikatänderungen konnten nicht aktualisiert werden';

  @override
  String eventDuplicateChangesPhotosValue(int count) {
    return '$count Fotos';
  }

  @override
  String eventDuplicateChangesParkourScoreIdsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ParkourScore-IDs',
      one: '1 ParkourScore-ID',
    );
    return '$_temp0';
  }

  @override
  String eventDuplicateChangesLinkedSpotsValue(int count) {
    return '$count verknüpfte Spots';
  }

  @override
  String get eventDuplicateChangesNoValue => '(leer)';

  @override
  String get spotDuplicateChangesTitle => 'Duplikat aktualisiert';

  @override
  String spotDuplicateChangesBody(String name) {
    return 'Dieses Duplikat hat sich geändert, nachdem es als solches markiert wurde. Wähle Werte, die nach „$name“ kopiert werden sollen. Auswahl übernehmen kopiert diese und verwirft alle nicht ausgewählten. Alles verwerfen löscht jede Änderung ohne zu kopieren.';
  }

  @override
  String get spotDuplicateChangesReview => 'Änderungen prüfen';

  @override
  String get spotDuplicateChangesApply => 'Auswahl übernehmen';

  @override
  String get spotDuplicateChangesDismiss => 'Alles verwerfen';

  @override
  String get spotDuplicateChangesApplySuccess => 'Original-Spot aktualisiert.';

  @override
  String get spotDuplicateChangesDismissSuccess =>
      'Duplikatänderungen verworfen.';

  @override
  String get spotDuplicateChangesChip => 'Duplikat aktualisiert';

  @override
  String get spotDuplicateChangesQueueTitle => 'Duplikat-Updates';

  @override
  String get spotDuplicateChangesQueueSubtitle =>
      'Duplikate prüfen, die nach der Verknüpfung geändert wurden';

  @override
  String get spotDuplicateChangesQueueEmpty =>
      'Keine Duplikat-Spots mit ausstehenden Änderungen';

  @override
  String get spotDuplicateChangesBannerTitle => 'Duplikat aktualisiert';

  @override
  String get spotDuplicateChangesBannerBody =>
      'Felder haben sich geändert, nachdem dieser Spot als Duplikat markiert wurde.';

  @override
  String get spotDuplicateChangesMenuItem => 'Duplikatänderungen prüfen';

  @override
  String get spotDuplicateChangesMenuSubtitle =>
      'Ausgewählte Felder ins Original kopieren oder alles verwerfen';

  @override
  String get spotDuplicateChangesFailed =>
      'Duplikatänderungen konnten nicht aktualisiert werden';

  @override
  String spotDuplicateChangesPhotosValue(int count) {
    return '$count Fotos';
  }

  @override
  String spotDuplicateChangesYoutubeValue(int count) {
    return '$count YouTube-Links';
  }

  @override
  String get spotDuplicateChangesNoValue => '(leer)';

  @override
  String get duplicateChangesExternal => 'Aktualisiert am Duplikat';

  @override
  String get duplicateChangesNativeSpot => 'Aktuell am Original';

  @override
  String get duplicateChangesNativeEvent => 'Aktuell am Original';

  @override
  String get duplicateChangesSameAsPrevious => 'Gleich wie zuvor am Duplikat';

  @override
  String get duplicateChangesDiffersFromPrevious =>
      'Weicht vom vorherigen am Duplikat ab';

  @override
  String get duplicateChangesPreviousUnavailable =>
      'Vorheriger Duplikatwert nicht verfügbar';

  @override
  String get duplicateChangesNativeSpotUnavailable =>
      'Original-Spot nicht verfügbar';

  @override
  String get duplicateChangesNativeEventUnavailable =>
      'Original-Event nicht verfügbar';

  @override
  String get duplicateChangesContentsChanged => 'Inhalte geändert';

  @override
  String get duplicateChangesAddress => 'Adresse';

  @override
  String get duplicateChangesCity => 'Stadt';

  @override
  String get duplicateChangesCountry => 'Land';

  @override
  String get duplicateChangesCoordinates => 'Koordinaten';

  @override
  String duplicateChangesPlaceSpot(String name) {
    return 'Spot: $name';
  }

  @override
  String duplicateChangesPlaceSpotList(String name) {
    return 'Spotliste: $name';
  }

  @override
  String duplicateChangesPlaceMap(String location) {
    return 'Kartenstandort: $location';
  }

  @override
  String get duplicateChangesAccess => 'Zugang';

  @override
  String get duplicateChangesFeatures => 'Merkmale';

  @override
  String get duplicateChangesFacilities => 'Einrichtungen';

  @override
  String get duplicateChangesGoodFor => 'Gut für';

  @override
  String get duplicateChangesStart => 'Beginn';

  @override
  String get duplicateChangesEnd => 'Ende';

  @override
  String get duplicateChangesDateOnly => 'Nur Datum';

  @override
  String get duplicateChangesTimeZone => 'Zeitzone';

  @override
  String get duplicateChangesTimeZoneSource => 'Zeitzonenquelle';

  @override
  String get duplicateChangesYes => 'Ja';

  @override
  String get duplicateChangesNo => 'Nein';

  @override
  String get spotDuplicateChangesOpenSpot => 'Spot-Seite öffnen';

  @override
  String get eventDetailRemoveDuplicateConfirmBody =>
      'Duplikatstatus von diesem Event entfernen? Es verweist dann nicht mehr auf ein anderes Event als Original.';

  @override
  String get eventDetailRemoveDuplicateSuccess => 'Duplikatstatus entfernt.';

  @override
  String get eventDetailCopiedToClipboard =>
      'Event in die Zwischenablage kopiert!';

  @override
  String eventDetailShareFailed(String error) {
    return 'Teilen fehlgeschlagen: $error';
  }

  @override
  String get eventDetailQuickActionSuggestPhoto => 'Foto vorschlagen';

  @override
  String get eventDetailQuickActionSuggestEdit => 'Bearbeitung vorschlagen';

  @override
  String get eventDetailUnableSuggestNow =>
      'Für dieses Event können gerade keine Änderungen vorgeschlagen werden.';

  @override
  String get eventDetailCannotSuggestForDuplicate =>
      'Für Duplikat-Events können keine Änderungen vorgeschlagen werden.';

  @override
  String get eventDetailCannotSuggestForExternal =>
      'Für extern gespeicherte Events können keine Änderungen vorgeschlagen werden. Erstelle zuerst ein natives Event.';

  @override
  String get eventDetailThanksPhotoSuggestion =>
      'Danke! Dein Foto-Vorschlag wurde zur Prüfung eingereicht.';

  @override
  String get eventDetailThanksEditSuggestion =>
      'Danke! Dein Änderungsvorschlag wurde zur Prüfung eingereicht.';

  @override
  String get eventDetailMenuFlagDuplicate => 'Als Duplikat melden';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleYes =>
      'Dieses Event ist ein Duplikat';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleNo =>
      'Bereits als Duplikat markiert';

  @override
  String get eventDetailFlagDuplicateDialogTitle => 'Als Duplikat melden';

  @override
  String get eventDetailFlagDuplicateIntro =>
      'Dieses Event scheint ein Duplikat eines anderen zu sein. Wähle unten das Original-Event.';

  @override
  String get eventDetailFlagDuplicateWhichQuestion =>
      'Von welchem Event ist dies ein Duplikat?';

  @override
  String get eventDetailFlagDuplicateSuggestionsHeader =>
      'Events in der Nähe um diese Termine';

  @override
  String get eventDetailThanksDuplicateSuggestion =>
      'Danke! Dein Duplikat-Vorschlag wurde zur Prüfung eingereicht.';

  @override
  String get eventDetailUnableFlagDuplicate =>
      'Dieses Event kann gerade nicht als Duplikat gemeldet werden.';

  @override
  String get eventDetailDuplicateReportSelectRequired =>
      'Bitte wähle das Original-Event.';

  @override
  String get eventReportQueueDuplicateSuggestion => 'Duplikat-Vorschlag';

  @override
  String get eventReportQueueApproveDuplicate =>
      'Duplikat-Verknüpfung genehmigen';

  @override
  String get eventReportQueueOpenOriginalEvent =>
      'Vorgeschlagenes Original-Event öffnen';

  @override
  String get eventDuplicateApprovalExternalOriginalHint =>
      'Der Nutzer hat ein Event aus einer externen Quelle vorgeschlagen. Wähle das native parkour.spot-Event als kanonisches Original.';

  @override
  String get eventDuplicateApprovalPickNativeTitle =>
      'Wähle das native Event als kanonisches Original.';

  @override
  String get eventDetailSuggestPhotosTitle => 'Fotos vorschlagen';

  @override
  String get eventDetailSuggestPhotosIntro =>
      'Lade Fotos für dieses Event hoch. Moderatoren prüfen deinen Vorschlag.';

  @override
  String get eventDetailSuggestPhotosPickRequired =>
      'Bitte mindestens ein Foto hinzufügen.';

  @override
  String get eventDetailSuggestPhotosSubmitFailed =>
      'Foto-Vorschlag konnte nicht gesendet werden. Bitte erneut versuchen.';

  @override
  String eventDetailSuggestPhotosSubmitError(String error) {
    return 'Fehler beim Foto-Vorschlag: $error';
  }

  @override
  String get eventDetailSuggestEditTitle => 'Bearbeitung vorschlagen';

  @override
  String get eventDetailSuggestEditIntro =>
      'Schlage Aktualisierungen für dieses Event vor. Moderatoren prüfen deinen Vorschlag.';

  @override
  String get eventDetailSuggestEditNoChanges =>
      'Bitte mindestens eine Änderung vorschlagen.';

  @override
  String get eventDetailSuggestEditSubmitFailed =>
      'Änderungsvorschlag konnte nicht gesendet werden. Bitte erneut versuchen.';

  @override
  String eventDetailSuggestEditSubmitError(String error) {
    return 'Fehler beim Änderungsvorschlag: $error';
  }

  @override
  String get eventSuggestionApprovalTitle => 'Event-Vorschlag prüfen';

  @override
  String get eventSuggestionCannotApproveExternalTitle =>
      'Vorschlag kann nicht genehmigt werden';

  @override
  String eventSuggestionCannotApproveExternalBody(String sourceName) {
    return 'Das ausgewählte Event stammt aus einer externen Quelle ($sourceName). Vorschläge können nur für native Events genehmigt werden.\n\nUm diesen Vorschlag zu genehmigen, erstelle zuerst ein natives Event über das Event-Menü.';
  }

  @override
  String get eventSuggestionCannotApproveDuplicateTitle =>
      'Vorschlag kann nicht genehmigt werden';

  @override
  String get eventSuggestionCannotApproveDuplicateBody =>
      'Das ausgewählte Event ist ein Duplikat eines anderen Events. Vorschläge können nur für das native Original-Event genehmigt werden.\n\nBitte wähle unten das Original-Event aus.';

  @override
  String get eventSuggestionTargetEventLabel => 'Ziel-Event';

  @override
  String eventSuggestionCurrentEventLabel(String title) {
    return 'Gemeldetes Event: $title';
  }

  @override
  String eventSuggestionOriginalEventLabel(String title) {
    return 'Original-Event: $title';
  }

  @override
  String eventSuggestionReportedEventDuplicateSubtitle(String title) {
    return 'Das gemeldete Event (Duplikat von $title)';
  }

  @override
  String eventSuggestionReportedEventExternalSubtitle(String sourceName) {
    return 'Das gemeldete Event (von $sourceName)';
  }

  @override
  String get eventSuggestionReportedEventSubtitle => 'Das gemeldete Event';

  @override
  String eventSuggestionOriginalEventExternalSubtitle(String sourceName) {
    return 'Das Original-Event (von $sourceName)';
  }

  @override
  String get eventSuggestionOriginalEventRecommendedSubtitle =>
      'Das Original-Event (empfohlen)';

  @override
  String get eventSuggestionModeratorNotesLabel => 'Kommentar (optional)';

  @override
  String get eventSuggestionModeratorNotesHint =>
      'Dokumentiere, warum du diesen Vorschlag genehmigt oder abgelehnt hast…';

  @override
  String get eventSuggestionApproveButton => 'Vorschlag genehmigen';

  @override
  String get eventSuggestionApprovalFailed =>
      'Dieser Event-Vorschlag konnte nicht genehmigt werden.';

  @override
  String eventSuggestionApprovalSuccess(String eventId) {
    return 'Genehmigt und auf Event $eventId angewendet.';
  }

  @override
  String get eventSuggestionChangedFieldsTitle => 'Vorgeschlagene Änderungen';

  @override
  String get eventSuggestionLocationRemoved => 'Standort entfernen';

  @override
  String eventSuggestionLinkedSpotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verknüpfte Spots',
      one: '1 verknüpfter Spot',
      zero: 'Keine verknüpften Spots',
    );
    return '$_temp0';
  }

  @override
  String get locationReviewCurrentLabel => 'Aktuell';

  @override
  String get locationReviewSuggestedLabel => 'Vorgeschlagen';

  @override
  String get locationSuggestionReviewHint =>
      'Prüfe den vorgeschlagenen Standort auf der Karte unten.';

  @override
  String get editSpotYoutubeSectionTitle => 'YouTube-Links';

  @override
  String get editSpotYoutubeAddTooltip => 'YouTube-Link hinzufügen';

  @override
  String get editSpotYoutubeHint =>
      'YouTube-Video-IDs oder URLs eingeben (z. B. dQw4w9WgXcQ oder https://www.youtube.com/watch?v=dQw4w9WgXcQ). Zum Sortieren ziehen.';

  @override
  String get editSpotYoutubeEmpty =>
      'Keine YouTube-Links hinzugefügt. Klicke auf +, um einen hinzuzufügen.';

  @override
  String editSpotYoutubeLinkLabel(int index) {
    return 'YouTube-Link $index';
  }

  @override
  String get editSpotYoutubeLinkHint => 'YouTube-Video-ID oder URL eingeben';

  @override
  String get editSpotYoutubeRemoveTooltip => 'YouTube-Link entfernen';

  @override
  String get editSpotYoutubeReorderTooltip => 'YouTube-Link neu anordnen';

  @override
  String get editSpotYoutubeThumbnailSemanticLabel => 'YouTube-Vorschaubild';

  @override
  String get editSuggestionYoutubeEffectHint =>
      'Wenn du zustimmst, wird der YouTube-Link zu diesem Spot hinzugefügt und das Video-Vorschaubild zu den Fotos.';

  @override
  String get editSuggestionYoutubeToAddHeading => 'Videos zum Hinzufügen';

  @override
  String get editSuggestionYoutubeExistingHeading => 'Bereits auf diesem Spot';

  @override
  String get editSuggestionYoutubeOutcomes =>
      'Fügt Video-Link und Spot-Vorschaubild hinzu';

  @override
  String get editSuggestionYoutubeOpenLink => 'Auf YouTube öffnen';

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
      'Für die, die zusammen starten und zusammen ankommen';

  @override
  String get splashSloganLeaveSpotBetter =>
      'Für die, die ihren Spot besser hinterlassen, als sie ihn vorgefunden haben';

  @override
  String get splashSloganStrongToBeUseful =>
      'Für die, die stark sind, um nützlich zu sein';

  @override
  String get splashSloganTrainToLast =>
      'Für die, die trainieren, um zu bleiben';

  @override
  String get splashSloganStrongBodyStrongMind =>
      'Für die, die einen starken Körper und einen starken Geist trainieren';

  @override
  String get splashSloganObstaclesIntoPaths =>
      'Für die, die Hindernisse in Wege verwandeln';

  @override
  String get legalPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get legalPrivacyPolicyLink => 'Datenschutzerklärung';

  @override
  String legalSignInNotice(String terms, String policy) {
    return 'Wenn du fortfährst, akzeptierst du unsere $terms und unsere $policy.';
  }

  @override
  String get legalTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get legalTermsOfUseLink => 'Nutzungsbedingungen';

  @override
  String get settingsTermsOfUseSubtitle =>
      'Die Regeln für die Nutzung von Parkour·Spot';

  @override
  String get settingsPrivacyCardTitle =>
      'Bedingungen, Datenschutz und deine Daten';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'Was wir erfassen und wer es sehen kann';

  @override
  String get settingsDeleteAccountTitle => 'Konto löschen';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Dein Konto und deine Daten endgültig löschen';

  @override
  String get parkourScoreCardUpcoming =>
      'Die Wertungen gibt es live auf ParkourScore';

  @override
  String get parkourScoreCardLive => 'Live-Wertungen auf ParkourScore ansehen';

  @override
  String get parkourScoreCardFinished => 'Ergebnisse auf ParkourScore ansehen';

  @override
  String get parkourScoreLiveLabel => 'Live';

  @override
  String parkourScoreCompetitionLabel(int number) {
    return 'Wettkampf $number';
  }

  @override
  String get supaTakeoverCardUpcoming =>
      'Die Challenges gehen live auf SUPA Takeover';

  @override
  String supaTakeoverCardLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die $count Challenges live auf SUPA Takeover ansehen',
      one: 'Die Challenge live auf SUPA Takeover ansehen',
      zero: 'Die Challenges live auf SUPA Takeover ansehen',
    );
    return '$_temp0';
  }

  @override
  String supaTakeoverCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die $count Challenges auf SUPA Takeover ansehen',
      one: 'Die Challenge auf SUPA Takeover ansehen',
      zero: 'Die Challenges auf SUPA Takeover ansehen',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterResolveAction => 'Auflösen';

  @override
  String get eventClusterTitle => 'Duplikate auflösen';

  @override
  String get eventClusterEditTitle => 'Ergebnis bearbeiten';

  @override
  String get eventClusterUseEdits => 'Diese Änderungen übernehmen';

  @override
  String get eventClusterCandidatesHeading => 'Dasselbe Event?';

  @override
  String get eventClusterCandidatesHint =>
      'Markierte Events werden zu einem Event. Wahrscheinliche Treffer sind schon markiert.';

  @override
  String get eventClusterOtherEventsHeading => 'Andere Events um diese Daten';

  @override
  String get eventClusterNoCandidates =>
      'Keine anderen Events um diese Daten gefunden. Du kannst das Ergebnis unten trotzdem bearbeiten.';

  @override
  String get eventClusterThisEvent => 'Dieses Event';

  @override
  String get eventClusterNativeBadge => 'Nativ';

  @override
  String get eventClusterHiddenBadge => 'Ausgeblendet';

  @override
  String get eventClusterPastBadge => 'Vorbei';

  @override
  String get eventClusterReasonSameStart => 'Gleicher Start';

  @override
  String get eventClusterReasonOverlappingDates => 'Überlappende Daten';

  @override
  String get eventClusterReasonSameSpot => 'Gleicher Spot';

  @override
  String get eventClusterReasonSameList => 'Gleiche Spotliste';

  @override
  String get eventClusterReasonSameWebsite => 'Gleiche Website';

  @override
  String get eventClusterReasonSameParkourScore =>
      'Gleiches ParkourScore-Event';

  @override
  String get eventClusterReasonSimilarTitle => 'Ähnlicher Titel';

  @override
  String eventClusterDistanceKm(String distance) {
    return '$distance km entfernt';
  }

  @override
  String eventClusterDistanceM(String distance) {
    return '$distance m entfernt';
  }

  @override
  String get eventClusterBaseHeading => 'Natives Event, das bleibt';

  @override
  String get eventClusterFieldsHeading => 'Wähle, was bleibt';

  @override
  String get eventClusterFieldsLocked =>
      'Du hast das Ergebnis bearbeitet, daher sind diese Auswahlen gesperrt. Verwirf deine Änderungen, um sie anzupassen.';

  @override
  String eventClusterAllAgree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count gleich',
      two: 'Beide gleich',
      one: 'Nur ein Wert',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterNoPhotos => 'Keines dieser Events hat Fotos';

  @override
  String eventClusterPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '1 Foto',
      zero: 'Keine Fotos',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verknüpfte Spots',
      one: '1 verknüpfter Spot',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpotsNamed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Spots',
      one: '1 weiterer Spot',
    );
    return '$name und $_temp0';
  }

  @override
  String eventClusterWhereLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spotlisten',
      one: '1 Spotliste',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPreviewHeading => 'Ergebnis';

  @override
  String get eventClusterEdit => 'Bearbeiten';

  @override
  String get eventClusterDiscardEdits => 'Änderungen verwerfen';

  @override
  String get eventClusterEditedBadge => 'Bearbeitet';

  @override
  String eventClusterPlanUpdate(String title) {
    return 'Aktualisiert das native Event „$title“.';
  }

  @override
  String get eventClusterPlanCreate => 'Erstellt ein neues natives Event.';

  @override
  String eventClusterPlanDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Events werden seine Duplikate und gelten als geprüft.',
      one: '1 Event wird sein Duplikat und gilt als geprüft.',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPlanReviewOnly =>
      'Markiert dieses Event als geprüft. Sonst ändert sich nichts.';

  @override
  String get eventClusterNotifyYes =>
      'Nutzer in der Nähe werden benachrichtigt.';

  @override
  String get eventClusterNotifyAlready =>
      'Nutzer in der Nähe kennen dieses Event schon, also keine neue Benachrichtigung.';

  @override
  String get eventClusterNotifyNone =>
      'Keine Benachrichtigung: Vergangene und ausgeblendete Events werden nie angekündigt.';

  @override
  String get eventClusterApplyReviewed => 'Als geprüft markieren';

  @override
  String get eventClusterApplyCreate => 'Natives Event erstellen';

  @override
  String get eventClusterApplyUpdate => 'Natives Event aktualisieren';

  @override
  String eventClusterApplyMerge(int count) {
    return '$count Events zusammenführen';
  }

  @override
  String get eventClusterApplying => 'Speichern…';

  @override
  String eventClusterDoneCreated(String title) {
    return '„$title“ erstellt';
  }

  @override
  String eventClusterDoneUpdated(String title) {
    return '„$title“ aktualisiert';
  }

  @override
  String eventClusterDoneReviewed(String title) {
    return '„$title“ als geprüft markiert';
  }

  @override
  String get eventClusterStale =>
      'Diese Events haben sich geändert, seit du die Seite geöffnet hast. Sie wurden neu geladen; prüfe deine Auswahl und versuche es erneut.';

  @override
  String get eventClusterLoadError =>
      'Dieses Event konnte nicht geladen werden. Geh zurück und versuche es erneut.';

  @override
  String get deleteAccountDialogTitle => 'Konto löschen?';

  @override
  String get deleteAccountDialogDeleted =>
      'Wir löschen dein Profil, deine gespeicherten Spots und Listen, Check-ins, geplanten Sessions, Einstellungen und Benachrichtigungen.';

  @override
  String get deleteAccountDialogKept =>
      'Spots, Fotos, Events, Bewertungen und öffentliche Listen, die du hinzugefügt hast, bleiben auf der Karte, ohne deinen Namen.';

  @override
  String get deleteAccountDialogIrreversible =>
      'Das kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountMoreInfo => 'Was gelöscht wird und was bleibt';

  @override
  String get deleteAccountPasswordPrompt =>
      'Gib zur Bestätigung dein Passwort ein.';

  @override
  String get deleteAccountPasswordLabel => 'Passwort';

  @override
  String get deleteAccountGooglePrompt =>
      'Zur Bestätigung meldest du dich noch einmal mit Google an.';

  @override
  String get deleteAccountApplePrompt =>
      'Zur Bestätigung meldest du dich noch einmal mit Apple an. Wir entfernen Parkour·Spot außerdem aus den Apps, die bei deiner Apple-ID „Mit Apple anmelden“ verwenden.';

  @override
  String get deleteAccountConfirmButton => 'Konto löschen';

  @override
  String get deleteAccountCancel => 'Abbrechen';

  @override
  String get deleteAccountWrongPassword =>
      'Das Passwort stimmt nicht. Versuch es noch einmal.';

  @override
  String get deleteAccountReauthFailed =>
      'Wir konnten nicht bestätigen, dass du es bist. Versuch es noch einmal.';

  @override
  String get deleteAccountAdminError =>
      'Admin-Konten können hier nicht gelöscht werden. Bitte zuerst einen anderen Admin, dir die Admin-Rolle zu entziehen.';

  @override
  String get deleteAccountRecentLoginError =>
      'Bitte melde dich ab, wieder an und versuch es dann noch einmal.';

  @override
  String get deleteAccountFailed =>
      'Dein Konto konnte nicht gelöscht werden. Bitte versuch es noch einmal.';

  @override
  String get deleteAccountDeleting => 'Dein Konto wird gelöscht…';

  @override
  String get deleteAccountDone => 'Dein Konto wurde gelöscht.';

  @override
  String get loginWelcomeBack => 'Willkommen zurück!';

  @override
  String get loginCreateAccountHeading => 'Erstelle dein Konto';

  @override
  String get loginAccountExistsNotice =>
      'Du hast schon ein Konto mit dieser E-Mail-Adresse. Melde dich unten an oder fahre mit Google fort, wenn du dich so registriert hast.';

  @override
  String get loginNewsletterTitle =>
      'Schick mir ab und zu eine E-Mail, etwa meinen Jahresrückblick';

  @override
  String get loginNewsletterSubtitle =>
      'Kein Spam. Du kannst das jederzeit in den Einstellungen ändern.';

  @override
  String get loginContinueWithApple => 'Weiter mit Apple';

  @override
  String get loginContinueWithGoogle => 'Weiter mit Google';

  @override
  String get loginSigningIn => 'Anmeldung läuft…';

  @override
  String get loginOr => 'ODER';

  @override
  String get loginDisplayNameLabel => 'Anzeigename';

  @override
  String get loginDisplayNameRequired => 'Gib deinen Anzeigenamen ein';

  @override
  String get loginEmailLabel => 'E-Mail';

  @override
  String get loginEmailRequired => 'Gib deine E-Mail-Adresse ein';

  @override
  String get loginEmailInvalid => 'Gib eine gültige E-Mail-Adresse ein';

  @override
  String get loginPasswordLabel => 'Passwort';

  @override
  String get loginPasswordRequired => 'Gib dein Passwort ein';

  @override
  String loginPasswordTooShort(int minLength) {
    return 'Das Passwort muss mindestens $minLength Zeichen lang sein';
  }

  @override
  String get loginPleaseWait => 'Bitte warten…';

  @override
  String get loginLogInButton => 'Anmelden';

  @override
  String get loginSignUpButton => 'Konto erstellen';

  @override
  String get loginSwitchToSignUp => 'Noch kein Konto? Registrieren';

  @override
  String get loginSwitchToLogIn => 'Schon ein Konto? Anmelden';

  @override
  String get loginForgotPassword => 'Passwort vergessen?';

  @override
  String get loginResetPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get loginResetPasswordSent =>
      'Falls die Adresse existiert, haben wir dir eine E-Mail zum Zurücksetzen des Passworts geschickt.';

  @override
  String get loginResetPasswordFailed =>
      'Die E-Mail konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get loginCancel => 'Abbrechen';

  @override
  String get loginSend => 'Senden';

  @override
  String get loginSuccess => 'Erfolgreich angemeldet!';

  @override
  String get loginGoogleSuccess => 'Mit Google angemeldet!';

  @override
  String get loginGoogleFailed =>
      'Anmeldung mit Google fehlgeschlagen. Versuch es noch einmal.';

  @override
  String get loginAppleSuccess => 'Mit Apple angemeldet!';

  @override
  String get loginAppleFailed =>
      'Anmeldung mit Apple fehlgeschlagen. Versuch es noch einmal.';

  @override
  String get loginAppleAccountExists =>
      'Es gibt schon ein Konto mit dieser E-Mail-Adresse. Melde dich stattdessen mit Google oder mit E-Mail und Passwort an.';

  @override
  String get loginNotVerifiedYet =>
      'Noch nicht bestätigt. Klick auf den Link in der E-Mail, die wir dir geschickt haben, und versuch es dann noch einmal.';

  @override
  String get loginVerifyTitle => 'Schau in dein Postfach';

  @override
  String loginVerifyBody(String email) {
    return 'Um deine Adresse zu bestätigen, klick auf den Link in der E-Mail, die wir an $email geschickt haben. Komm dann hierher zurück.';
  }

  @override
  String get loginVerifyWaiting =>
      'Sobald du bestätigt hast, geht es automatisch weiter. Oder melde dich unten an. Keine E-Mail? Schau in deinen Spam-Ordner.';

  @override
  String get loginVerifyResend => 'E-Mail erneut senden';

  @override
  String loginVerifyResendCountdown(int seconds) {
    return 'E-Mail erneut senden ($seconds s)';
  }

  @override
  String get loginVerifyUseDifferentEmail => 'Andere E-Mail-Adresse verwenden';

  @override
  String get loginVerifySuccess =>
      'E-Mail bestätigt. Willkommen bei Parkour·Spot!';

  @override
  String get loginVerifyResendNeedsLogin =>
      'Melde dich zuerst unten an, dann können wir dir einen neuen Link schicken.';

  @override
  String loginVerifyResent(String email) {
    return 'Wir haben einen neuen Link an $email geschickt.';
  }

  @override
  String get loginVerifyResendFailed =>
      'Die E-Mail konnte nicht gesendet werden. Warte ein paar Minuten und versuch es noch einmal.';

  @override
  String get loginErrorWrongCredentials =>
      'E-Mail-Adresse oder Passwort ist falsch.';

  @override
  String get loginErrorInvalidEmail =>
      'Diese E-Mail-Adresse sieht nicht richtig aus. Prüf sie und versuch es noch einmal.';

  @override
  String get loginErrorWeakPassword => 'Wähle ein sichereres Passwort.';

  @override
  String get loginErrorUserDisabled => 'Dieses Konto wurde deaktiviert.';

  @override
  String get loginErrorTooManyRequests =>
      'Zu viele Versuche. Warte ein paar Minuten und versuch es noch einmal.';

  @override
  String get loginErrorNetwork =>
      'Keine Verbindung. Prüf deine Internetverbindung und versuch es noch einmal.';

  @override
  String get loginErrorGeneric =>
      'Etwas ist schiefgelaufen. Versuch es noch einmal.';

  @override
  String get loginShowPassword => 'Passwort anzeigen';

  @override
  String get loginHidePassword => 'Passwort verbergen';

  @override
  String get deleteAccountShowPassword => 'Passwort anzeigen';

  @override
  String get deleteAccountHidePassword => 'Passwort verbergen';

  @override
  String get draftsTitle => 'Entwürfe';

  @override
  String get draftsSignInPrompt => 'Melde dich an, um deine Entwürfe zu sehen';

  @override
  String get draftsEmptyTitle => 'Keine Entwürfe';

  @override
  String get draftsEmptyDescription =>
      'Noch nicht bereit, einen Spot oder ein Event einzureichen? Speichere es als Entwurf und stelle es später hier fertig. Nur du siehst deine Entwürfe.';

  @override
  String get draftsLoadFailed => 'Deine Entwürfe konnten nicht geladen werden.';

  @override
  String get draftsUntitledEvent => 'Event ohne Titel';

  @override
  String get draftsUntitledSpot => 'Spot ohne Namen';

  @override
  String draftsMissing(String items) {
    return 'Fehlt noch: $items';
  }

  @override
  String get draftsMissingTitle => 'Titel';

  @override
  String get draftsMissingName => 'Name';

  @override
  String get draftsMissingDate => 'Datum';

  @override
  String get draftsMissingLocation => 'Ort';

  @override
  String get draftsMissingPhoto => 'Foto';

  @override
  String get draftsReady => 'Bereit zum Einreichen';

  @override
  String get draftsDatePassed => 'Das Datum ist vorbei';

  @override
  String draftsCreatedBy(String name) {
    return 'Hinzugefügt von $name';
  }

  @override
  String get draftsDeleteTooltip => 'Entwurf löschen';

  @override
  String get draftsDeleteTitle => 'Diesen Entwurf löschen?';

  @override
  String get draftsDeleteMessage =>
      'Auch die Fotos werden gelöscht. Das kann nicht rückgängig gemacht werden.';

  @override
  String get draftsDeleteConfirm => 'Löschen';

  @override
  String get draftsDeleteFailed =>
      'Der Entwurf konnte nicht gelöscht werden. Bitte versuche es erneut.';

  @override
  String get draftEditTitle => 'Entwurf bearbeiten';

  @override
  String get draftNotFound => 'Diesen Entwurf gibt es nicht mehr.';

  @override
  String get draftLoadFailed => 'Der Entwurf konnte nicht geöffnet werden.';

  @override
  String get draftSaveButton => 'Entwurf speichern';

  @override
  String get draftSaving => 'Entwurf wird gespeichert…';

  @override
  String get draftSaved => 'Entwurf gespeichert. Nur du kannst ihn sehen.';

  @override
  String get draftSavedOffline =>
      'Entwurf auf diesem Gerät gespeichert. Er wird synchronisiert, sobald du wieder online bist.';

  @override
  String get draftSaveFailed =>
      'Der Entwurf konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get draftPhotosSaveFailed =>
      'Der Entwurf ist gespeichert, aber nicht alle Fotos. Bleib auf dieser Seite und versuche es erneut.';

  @override
  String get draftLeaveTitle => 'Als Entwurf speichern?';

  @override
  String get draftLeaveMessage =>
      'Du kannst es später fertigstellen. Nur du siehst deine Entwürfe.';

  @override
  String get draftLeaveKeepEditing => 'Weiter bearbeiten';

  @override
  String get draftLeaveDiscard => 'Änderungen verwerfen';

  @override
  String get addEventDateRequired => 'Wähle ein Datum.';

  @override
  String draftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Entwürfe',
      one: '$count Entwurf',
    );
    return '$_temp0';
  }
}
