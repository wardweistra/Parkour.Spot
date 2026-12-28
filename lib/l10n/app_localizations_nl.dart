// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get tabExplore => 'Verkennen';

  @override
  String get tabAdd => 'Toevoegen';

  @override
  String get tabAccount => 'Account';

  @override
  String get profileSettingsTitle => 'Instellingen';

  @override
  String get profileSettingsSubtitle => 'Taal en locaties die je interesseren';

  @override
  String get profileSettingsLanguageLabel => 'Taal';

  @override
  String get profileSettingsLanguageDescription =>
      'Kies een taal of volg je apparaatinstellingen.';

  @override
  String get profileLanguageSystemDefault =>
      'Automatisch (Engels als niet ondersteund)';

  @override
  String get profileLoadErrorDefault => 'Profiel laden mislukt.';

  @override
  String get profileRefreshPage => 'Pagina vernieuwen';

  @override
  String get profileRetry => 'Opnieuw proberen';

  @override
  String get profileSignInTitle => 'Log in om je account te gebruiken';

  @override
  String get profileSignInSubtitle =>
      'Log in om je spots te beheren en locaties te beoordelen.';

  @override
  String get profileSignInButton => 'Inloggen';

  @override
  String get profileOrDivider => 'OF';

  @override
  String get profileCreateAccount => 'Account aanmaken';

  @override
  String get profileDefaultDisplayName => 'Gebruiker';

  @override
  String get profileViewEditSubtitle => 'Profiel bekijken en bewerken';

  @override
  String get accountSpotListsSubtitle =>
      'Wil ik bezoeken, al geweest, spots die je hebt toegevoegd en lijsten die je maakt of opslaat';

  @override
  String get mySpotsTitle => 'Mijn spots';

  @override
  String get myActivitiesTitle => 'Mijn activiteiten';

  @override
  String get accountMyActivitiesSubtitle =>
      'Events waar je naartoe gaat, geplande sessies en agendasync';

  @override
  String get myActivitiesHubSignInPrompt =>
      'Log in om je events en sessies te bekijken';

  @override
  String get mySessionsTitle => 'Mijn sessies';

  @override
  String get myEventsTitle => 'Mijn events';

  @override
  String get accountMyEventsSubtitle =>
      'Events waar je naartoe gaat of in geïnteresseerd bent';

  @override
  String get eventInterestGoing => 'Ik ga';

  @override
  String get eventInterestInterested => 'Geïnteresseerd';

  @override
  String get eventInterestAttended => 'Aanwezig';

  @override
  String eventInterestGoingLabel(int count) {
    return 'Ik ga ($count)';
  }

  @override
  String eventInterestInterestedLabel(int count) {
    return 'Geïnteresseerd ($count)';
  }

  @override
  String eventInterestAttendedLabel(int count) {
    return 'Aanwezig ($count)';
  }

  @override
  String get eventInterestDisclaimer =>
      'Geen inschrijving — markeringen zijn openbaar op dit event.';

  @override
  String get eventInterestDisclaimerPast =>
      'Geen inschrijving — alleen wie heeft aangegeven aanwezig of geïnteresseerd te zijn geweest.';

  @override
  String get eventInterestPeopleTitle => 'Wie komt er';

  @override
  String get eventInterestPeopleTitlePast => 'Wie er was';

  @override
  String eventInterestPeopleSubtitle(int going, int interested) {
    return '$going gaan · $interested geïnteresseerd';
  }

  @override
  String eventInterestPeopleSubtitlePast(int going, int interested) {
    return '$going aanwezig · $interested geïnteresseerd';
  }

  @override
  String eventInterestPeopleStripLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensen · zie wie komt',
      one: '1 persoon · zie wie komt',
    );
    return '$_temp0';
  }

  @override
  String eventInterestPeopleStripLabelPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensen · zie wie er was',
      one: '1 persoon · zie wie er was',
    );
    return '$_temp0';
  }

  @override
  String get eventInterestPeopleViewAll => 'Alles bekijken';

  @override
  String get eventInterestPeopleEmpty =>
      'Nog niemand heeft interesse gemarkeerd.';

  @override
  String get eventInterestPeopleLoadError =>
      'Kon niet laden wie interesse heeft gemarkeerd.';

  @override
  String get eventInterestUpdateFailed =>
      'Je interesse kon niet worden bijgewerkt.';

  @override
  String get myEventsSignInPrompt =>
      'Log in om events te zien waar je naartoe gaat of in geïnteresseerd bent';

  @override
  String get myEventsEmptyTitle => 'Nog geen events';

  @override
  String get myEventsEmptyDescription =>
      'Open een event en tik op Ik ga of Geïnteresseerd. Dit is geen inschrijving — het verschijnt alleen op het event en in deze lijst.';

  @override
  String get myEventsUpcomingTitle => 'Aankomend';

  @override
  String get myEventsPastTitle => 'Afgelopen';

  @override
  String get myEventsLoadFailed => 'Je events konden niet worden geladen.';

  @override
  String get myEventsCalendarTitle => 'Toevoegen aan je agenda';

  @override
  String get myEventsCalendarDescription =>
      'Abonneer met een privélink. Je events waarop je gaat of geïnteresseerd bent, check-ins en geplande sessies blijven bijgewerkt in je agenda-app.';

  @override
  String get myEventsCalendarOpenMac => 'Toevoegen aan Apple Agenda';

  @override
  String get myEventsCalendarOpenGoogle => 'Toevoegen aan Google Agenda';

  @override
  String get myEventsCalendarOpenOutlook => 'Toevoegen aan Outlook';

  @override
  String get myEventsCalendarCopyUrl => 'URL kopiëren';

  @override
  String get myEventsCalendarMacUnavailable =>
      'Doorsturen naar Apple Agenda werkt op een Mac of iPhone. Gebruik hier Google Agenda, Outlook of URL kopiëren.';

  @override
  String get myEventsCalendarRegenerate => 'Link opnieuw genereren…';

  @override
  String get myEventsCalendarCopied => 'Agendalink gekopieerd';

  @override
  String get myEventsCalendarFailed =>
      'Kon je agendalink niet ophalen. Probeer het opnieuw.';

  @override
  String get myEventsCalendarRegenerateTitle => 'Agendalink opnieuw genereren?';

  @override
  String get myEventsCalendarRegenerateBody =>
      'Je vorige agendalink werkt dan niet meer. Agenda\'s die al geabonneerd zijn, worden pas weer bijgewerkt nadat je de nieuwe link toevoegt.';

  @override
  String get myEventsCalendarRegenerateConfirm => 'Link opnieuw genereren';

  @override
  String get spotListsHubSignInPrompt =>
      'Log in om je lijsten te bekijken en te beheren';

  @override
  String get spotListsHubCouldNotLoad =>
      'Lijsten konden niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get spotListsHubAddedByYou => 'Door jou toegevoegd';

  @override
  String publicProfileAddedByUser(String name) {
    return 'Toegevoegd door $name';
  }

  @override
  String get spotListsHubRatedByYou => 'Door jou beoordeeld';

  @override
  String publicProfileRatedByUser(String name) {
    return 'Beoordeeld door $name';
  }

  @override
  String get notificationsTitle => 'Meldingen';

  @override
  String get notificationPushOpen => 'Openen';

  @override
  String get notificationsSubtitle =>
      'Nieuwe spots in de buurt, geplande sessies, check-ins en andere updates voor jou';

  @override
  String get notificationsEmptyTitle => 'Hier is het nog stil';

  @override
  String get notificationsEmptyBody =>
      'Als iemand een spot in de buurt toevoegt, een sessie plant of incheckt waar jij traint, zie je het hier.';

  @override
  String get notificationsLoadError =>
      'We konden je meldingen niet laden. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get notificationsRetry => 'Opnieuw proberen';

  @override
  String get notificationsOpenFailedSnackbar =>
      'Deze melding kon niet worden geopend. Probeer het later opnieuw.';

  @override
  String get notificationsMarkAllRead => 'Alles als gelezen markeren';

  @override
  String get notificationsMarkAllReadFailed =>
      'Kon niet alles als gelezen markeren. Probeer het opnieuw.';

  @override
  String get notificationsMarkAsReadFailed =>
      'Kon niet als gelezen markeren. Probeer het opnieuw.';

  @override
  String get notificationsMarkAsUnreadFailed =>
      'Kon niet als ongelezen markeren. Probeer het opnieuw.';

  @override
  String get notificationsMarkAsUnreadHint =>
      'Lang indrukken om als ongelezen te markeren';

  @override
  String get notificationsMarkAsReadHint =>
      'Lang indrukken om als gelezen te markeren';

  @override
  String get notificationsShowAll => 'Alles tonen';

  @override
  String get notificationsUnreadOnly => 'Alleen ongelezen';

  @override
  String get notificationsEmptyFilteredTitle => 'Je bent bij';

  @override
  String get notificationsEmptyFilteredBody =>
      'Geen ongelezen meldingen op dit moment.';

  @override
  String get notificationsPushPromptEmptyHelper =>
      'Hoor over spots en check-ins in de buurt, ook als je niet in de app bent.';

  @override
  String get notificationsPushPromptListTitle => 'Meldingen in deze browser';

  @override
  String get notificationsPushPromptListTitleDevice =>
      'Meldingen op dit apparaat';

  @override
  String get notificationsPushPromptListBody =>
      'Hoor over activiteit in de buurt, ook als je niet in de app bent.';

  @override
  String get notificationsPushPromptTurnOnEmpty =>
      'Meldingen in deze browser inschakelen';

  @override
  String get notificationsPushPromptTurnOnEmptyDevice =>
      'Meldingen op dit apparaat inschakelen';

  @override
  String get notificationsPushPromptTurnOn => 'Inschakelen';

  @override
  String get notificationsPushPromptNotNow => 'Niet nu';

  @override
  String get notificationsPushPromptBlockedTitle =>
      'Pushmeldingen zijn geblokkeerd in deze browser';

  @override
  String get notificationsPushPromptBlockedTitleDevice =>
      'Pushmeldingen zijn geblokkeerd op dit apparaat';

  @override
  String get notificationsPushPromptBlockedBody =>
      'Sta meldingen voor Parkour·Spot toe in je browserinstellingen om alerts te krijgen wanneer je niet in de app bent.';

  @override
  String get notificationsPushPromptBlockedBodyDevice =>
      'Sta meldingen voor Parkour·Spot toe in de instellingen van je apparaat om alerts te krijgen wanneer je niet in de app bent.';

  @override
  String get notificationsPushPromptEnabledSnackbar =>
      'Meldingen staan aan in deze browser.';

  @override
  String get notificationsPushPromptEnabledSnackbarDevice =>
      'Meldingen staan aan op dit apparaat.';

  @override
  String get notificationsTimeUnknown => 'Recent';

  @override
  String notificationsOpenSemantic(String title) {
    return 'Melding openen: $title';
  }

  @override
  String get notificationsActorSomeone => 'Iemand';

  @override
  String get notificationsSpotUntitled => 'Spot zonder naam';

  @override
  String get notificationsEventUntitled => 'Evenement zonder naam';

  @override
  String get notificationsListUntitled => 'Lijst zonder naam';

  @override
  String notificationSpotListInviteTitle(String actorName, String listName) {
    return '$actorName heeft je uitgenodigd voor $listName';
  }

  @override
  String get notificationSpotListInviteBody =>
      'Accepteer voor toegang, of weiger om de uitnodiging te sluiten.';

  @override
  String get notificationSpotListInviteBodyAccepted =>
      'Je hebt deze uitnodiging geaccepteerd. Tik om de lijst te openen.';

  @override
  String get notificationSpotListInviteBodyDeclined =>
      'Je hebt deze uitnodiging geweigerd.';

  @override
  String get notificationSpotListInviteBodyRevoked =>
      'Deze uitnodiging is niet meer beschikbaar.';

  @override
  String get notificationSpotListInviteStatusAccepted => 'Geaccepteerd';

  @override
  String get notificationSpotListInviteStatusDeclined => 'Geweigerd';

  @override
  String get notificationSpotListInviteStatusClosed => 'Gesloten';

  @override
  String notificationSpotListInviteAcceptedTitle(String actorName) {
    return '$actorName heeft je uitnodiging geaccepteerd';
  }

  @override
  String notificationSpotListInviteAcceptedBody(String listName) {
    return 'Ze hebben nu toegang tot $listName.';
  }

  @override
  String notificationNearbyNewSpotTitle(String spotName) {
    return 'Nieuwe spot in de buurt: $spotName';
  }

  @override
  String notificationNearbyNewSpotBody(String actorName) {
    return '$actorName heeft een nieuwe parkourspot toegevoegd nabij een van je opgeslagen locaties.';
  }

  @override
  String notificationNearbyCheckInTitle(String actorName, String spotName) {
    return '$actorName traint nu bij $spotName';
  }

  @override
  String get notificationNearbyCheckInBody => 'Net ingecheckt bij deze spot.';

  @override
  String notificationNearbyTrainingPlanTitle(
    String actorName,
    String spotName,
  ) {
    return '$actorName plant een sessie bij $spotName';
  }

  @override
  String get notificationNearbyTrainingPlanBody =>
      'Ze deelden een openbare geplande sessie nabij een van je opgeslagen locaties.';

  @override
  String notificationTrainingPlanCheckInReminderTitle(String spotName) {
    return 'Tijd om in te checken bij $spotName';
  }

  @override
  String get notificationTrainingPlanCheckInReminderBody =>
      'Je geplande sessie is begonnen. Tik om in te checken.';

  @override
  String notificationNearbyNewEventTitle(String eventName) {
    return 'Nieuw evenement in de buurt: $eventName';
  }

  @override
  String get notificationNearbyNewEventBody =>
      'Er is een evenement toegevoegd nabij een van je opgeslagen locaties.';

  @override
  String get profileModeratorSectionTitle => 'Moderator';

  @override
  String get profileModeratorToolsTitle => 'Moderatortools';

  @override
  String get profileModeratorToolsSubtitle =>
      'Inkomende spotmeldingen bekijken en afhandelen';

  @override
  String get profileAdminSectionTitle => 'Beheerder';

  @override
  String get profileAdminToolsTitle => 'Beheerderstools';

  @override
  String get profileAdminToolsSubtitle => 'Bronnen en beheertaken beheren';

  @override
  String get profileSignOut => 'Uitloggen';

  @override
  String get profileSignOutMessage => 'Weet je zeker dat je wilt uitloggen?';

  @override
  String get profileCancel => 'Annuleren';

  @override
  String get profileLocationAlertsTitle => 'Locatiemeldingen';

  @override
  String get profileNotificationSettingsTitle => 'Meldingsinstellingen';

  @override
  String get profileNotificationSettingsThisDeviceGroupTitle => 'Dit apparaat';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelper =>
      'Meldingen blijven in deze browser. Andere ingelogde apparaten behouden hun eigen instelling.';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelperDevice =>
      'Meldingen blijven op dit apparaat. Andere ingelogde apparaten behouden hun eigen instelling.';

  @override
  String get profileNotificationSettingsEveryDeviceGroupTitle =>
      'Op elk apparaat';

  @override
  String get profileNotificationSettingsEveryDeviceGroupHelper =>
      'Deze gelden overal waar je bent ingelogd.';

  @override
  String get profilePushNotificationsThisDeviceTitle => 'Pushmeldingen';

  @override
  String get profilePushNotificationsUnsupported =>
      'Pushmeldingen worden niet ondersteund in deze browser.';

  @override
  String get profilePushNotificationsUnsupportedDevice =>
      'Pushmeldingen worden niet ondersteund op dit apparaat.';

  @override
  String get profilePushNotificationsLoading =>
      'Pushmeldingsstatus voor dit apparaat controleren…';

  @override
  String get profilePushNotificationsPermissionDenied =>
      'Pushmachtiging is geblokkeerd in de browserinstellingen voor deze site.';

  @override
  String get profilePushNotificationsPermissionDeniedDevice =>
      'Pushmachtiging is geblokkeerd in de apparaatinstellingen voor deze app.';

  @override
  String get profilePushNotificationsPermissionNotDetermined =>
      'Schakel dit in om toestemming te vragen en deze browser te abonneren.';

  @override
  String get profilePushNotificationsPermissionNotDeterminedDevice =>
      'Schakel dit in om toestemming te vragen en dit apparaat te abonneren.';

  @override
  String get profilePushNotificationsEnabled =>
      'Deze browser is geabonneerd en kan pushmeldingen ontvangen.';

  @override
  String get profilePushNotificationsEnabledDevice =>
      'Dit apparaat is geabonneerd en kan pushmeldingen ontvangen.';

  @override
  String get profilePushNotificationsPermissionGrantedButOff =>
      'Toestemming is verleend, maar deze browser is momenteel niet geabonneerd.';

  @override
  String get profilePushNotificationsPermissionGrantedButOffDevice =>
      'Toestemming is verleend, maar dit apparaat is momenteel niet geabonneerd.';

  @override
  String get profilePushNotificationsUnknown =>
      'Pushstatus is nu niet beschikbaar. Probeer het over enkele ogenblikken opnieuw.';

  @override
  String get profilePushNotificationsError =>
      'Pushmeldingen konden niet worden bijgewerkt in deze browser. Probeer het opnieuw.';

  @override
  String get profilePushNotificationsErrorDevice =>
      'Pushmeldingen konden niet worden bijgewerkt op dit apparaat. Probeer het opnieuw.';

  @override
  String get profilePushNotificationsDisableTitle => 'Pushmeldingen uitzetten?';

  @override
  String get profilePushNotificationsDisableMessage =>
      'Je krijgt geen banners meer in deze browser. Meldingen in de app blijven verschijnen.';

  @override
  String get profilePushNotificationsDisableMessageDevice =>
      'Je krijgt geen banners meer op dit apparaat. Meldingen in de app blijven verschijnen.';

  @override
  String get profilePushNotificationsDisableConfirm => 'Uitzetten';

  @override
  String get profileLocationAlertsDescription =>
      'Bepaal welke locaties worden gebruikt voor meldingen in de buurt, waaronder check-ins, nieuwe spots, geplande sessies en evenementen.';

  @override
  String get profileLocationAlertsShareLastKnownTitle =>
      'Laatst bekende locatie';

  @override
  String get profileLocationAlertsShareLastKnownSubtitle =>
      'Als dit aan staat, wordt deze locatie in de cloud opgeslagen voor meldingen in de buurt.';

  @override
  String get profileLocationAlertsShareLastKnownOnSubtitle =>
      'Zet dit uit om deze locatie niet meer op te slaan.';

  @override
  String profileLocationAlertsLastKnownActiveSubtitle(String details) {
    return '$details. Zet dit uit om deze locatie niet meer op te slaan.';
  }

  @override
  String get profileLocationAlertsLastKnownLabel => 'Laatst bekende locatie';

  @override
  String get profileLocationAlertsNotifyNewSpotsTitle =>
      'Melding bij nieuwe spots in de buurt';

  @override
  String get profileLocationAlertsNotifyNewSpotsSubtitle =>
      'Ontvang een melding wanneer iemand een spot toevoegt binnen de meldingsstraal van een actieve opgeslagen plek of je laatst bekende locatie.';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsTitle =>
      'Melding bij check-ins in de buurt';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsSubtitle =>
      'Ontvang een melding wanneer iemand incheckt op een spot binnen de meldingsstraal van een actieve opgeslagen plek of je laatst bekende locatie.';

  @override
  String get profileLocationAlertsNotifyTrainingPlansTitle =>
      'Melding bij geplande sessies in de buurt';

  @override
  String get profileLocationAlertsNotifyTrainingPlansSubtitle =>
      'Ontvang een melding wanneer iemand een openbare geplande sessie deelt op een spot binnen de meldingsstraal van een actieve opgeslagen plek of je laatst bekende locatie.';

  @override
  String get profileLocationAlertsNotifyEventsTitle =>
      'Melding bij evenementen in de buurt';

  @override
  String get profileLocationAlertsNotifyEventsSubtitle =>
      'Ontvang een melding wanneer een evenement wordt toegevoegd binnen de meldingsstraal van een actieve opgeslagen plek of je laatst bekende locatie.';

  @override
  String get profileTrainingPlanCheckInReminderTitle =>
      'Herinner me om in te checken voor geplande sessies';

  @override
  String get profileTrainingPlanCheckInReminderSubtitle =>
      'Ontvang een herinnering wanneer je geplande sessie is begonnen en je nog niet bent ingecheckt op die spot.';

  @override
  String get profileNotificationSettingsEmailGroupTitle => 'E-mail';

  @override
  String profileNotificationSettingsEmailGroupHelper(String email) {
    return 'Naar $email.';
  }

  @override
  String get profileEmailNewsletterTitle => 'Nieuwsbrief-e-mails';

  @override
  String get profileEmailNewsletterSubtitle =>
      'Af en toe, zoals je jaaroverzicht. Geen spam, en je kunt altijd stoppen.';

  @override
  String get profileLocationAlertsSavedLocationsTitle =>
      'Mijn locaties van interesse';

  @override
  String get profileLocationAlertsAddLocationButton => 'Toevoegen';

  @override
  String get profileLocationAlertsNoLocationsEnabledWarning =>
      'Je ontvangt geen meldingen op basis van locatie totdat je de laatst bekende locatie inschakelt of minstens één opgeslagen plek activeert.';

  @override
  String get profileLocationAlertsEmptyState =>
      'Nog geen opgeslagen locaties. Voeg plekken toe, zoals Thuis of Werk.';

  @override
  String get profileLocationAlertsDefaultLabel => 'Opgeslagen locatie';

  @override
  String get profileLocationAlertsDisableTooltip => 'Uitschakelen';

  @override
  String get profileLocationAlertsEnableTooltip => 'Inschakelen';

  @override
  String get profileLocationAlertsEditTooltip => 'Bewerken';

  @override
  String get profileLocationAlertsDeleteTooltip => 'Verwijderen';

  @override
  String get profileLocationAlertsDeleteTitle =>
      'Opgeslagen locatie verwijderen?';

  @override
  String profileLocationAlertsDeleteMessage(String label) {
    return 'Weet je zeker dat je $label wilt verwijderen?';
  }

  @override
  String get profileLocationAlertsDeleteConfirmButton => 'Verwijderen';

  @override
  String get profileLocationAlertsDialogAddTitle => 'Locatie toevoegen';

  @override
  String get profileLocationAlertsDialogEditTitle => 'Locatie bewerken';

  @override
  String get profileLocationAlertsDialogEditLastKnownTitle =>
      'Laatst bekende locatie bewerken';

  @override
  String get profileLocationAlertsLabelFieldLabel => 'Label';

  @override
  String get profileLocationAlertsLabelFieldPlaceholder => 'Thuis';

  @override
  String get profileLocationAlertsEnabledLabel => 'Ingeschakeld';

  @override
  String get profileLocationAlertsRadiusFieldLabel => 'Meldingsstraal';

  @override
  String profileLocationAlertsRadiusOption(int km) {
    return '$km km';
  }

  @override
  String get profileLocationAlertsLabelRequired =>
      'Voer een label in alsjeblieft';

  @override
  String get profileLocationAlertsLocationRequired =>
      'Kies een locatie op de kaart';

  @override
  String get profileLocationAlertsSaveButton => 'Opslaan';

  @override
  String get profileAboutIntro =>
      'Parkour·Spot is een community-app om parkour- en freerunningspots wereldwijd te ontdekken en te delen. We maken het eenvoudig om goede locaties te vinden—waar je ook traint.';

  @override
  String get profileAboutSite => 'Meer over Parkour·Spot';

  @override
  String get profileCouldNotOpenLink => 'Link kon niet worden geopend';

  @override
  String get profileViewSourceCode => 'Broncode bekijken';

  @override
  String get profileContactUs => 'Contact';

  @override
  String get entityNotFoundShrineRip => 'RIP';

  @override
  String get entityNotFoundShrineName => 'Vauxhall Maze';

  @override
  String get entityNotFoundShrineMeta => 'Londen · gesloopt in 2015';

  @override
  String get entityNotFoundShrineAlt =>
      'Betonnen randen en muren van de voormalige Vauxhall Maze-spot in Londen, gesloopt in 2015.';

  @override
  String get entityNotFoundLede =>
      'Die link staat niet op Parkour·Spot—of heeft er nooit gestaan. Ga hier verder met ontdekken.';

  @override
  String get entityNotFoundContactPrefix => 'Als dit niet klopt, ';

  @override
  String get entityNotFoundContactLink => 'neem contact op';

  @override
  String get entityNotFoundEventShrineRip => 'RIP';

  @override
  String get entityNotFoundEventShrineName => '4 The Love of Movement';

  @override
  String get entityNotFoundEventShrineMeta => '4TLOM · voor het laatst in 2023';

  @override
  String get entityNotFoundEventShrineAlt =>
      'Thumbnail van 4 The Love of Movement, een parkourevenement dat voor het laatst in 2023 werd georganiseerd.';

  @override
  String get profileReportIssue => 'Probleem melden';

  @override
  String get profileInstallBannerTitle => 'Installeer de Parkour·Spot-app';

  @override
  String get profileInstallBannerSubtitle => 'De volledige app-ervaring';

  @override
  String get profileInstallDialogTitle => 'Parkour·Spot installeren';

  @override
  String profileInstallIntro(String device, String browser) {
    return 'Open deze pagina in $browser en volg deze stappen om Parkour·Spot op je $device te installeren:';
  }

  @override
  String get profileInstallDeviceIphone => 'iPhone';

  @override
  String get profileInstallDeviceAndroid => 'Android-apparaat';

  @override
  String get profileInstallIosStep1 => 'Tik onderaan op de Deel-knop';

  @override
  String get profileInstallIosStep2 =>
      'Scroll naar beneden en tik op ‘Zet op beginscherm’';

  @override
  String get profileInstallIosStep3 => 'Tik rechtsboven op ‘Voeg toe’';

  @override
  String get profileInstallIosStep4 => 'De app verschijnt op je beginscherm!';

  @override
  String get profileInstallAndroidStep1 => 'Tik rechtsboven op het menu (⋯)';

  @override
  String get profileInstallAndroidStep2 => 'Tik op ‘Toevoegen aan startscherm’';

  @override
  String get profileInstallAndroidStep3 => 'Tik op ‘App installeren’';

  @override
  String get profileInstallAndroidStep4 =>
      'De app verschijnt op je startscherm!';

  @override
  String get profileInstallGotIt => 'Begrepen';

  @override
  String get exploreMetaDefaultTitle => 'Parkour·Spot';

  @override
  String get exploreMetaDefaultDescription =>
      'Ontdek, breng in kaart en deel de beste parkour-spots wereldwijd met communityfoto\'s, beoordelingen en lokale tips voor je volgende training.';

  @override
  String exploreMetaTitleCityCountry(String city, String country) {
    return 'Beste parkour-spots in $city, $country';
  }

  @override
  String exploreMetaDescriptionCityCountry(String city, String country) {
    return 'Ontdek de beste parkour-spots in $city, $country. Vind trainingsplekken, deel je favoriete spots en maak contact met de parkour-community.';
  }

  @override
  String exploreMetaTitleCountry(String country) {
    return 'Beste parkour-spots in $country';
  }

  @override
  String exploreMetaDescriptionCountry(String country) {
    return 'Ontdek de beste parkour-spots in $country. Vind trainingsplekken, deel je favoriete spots en maak contact met de parkour-community.';
  }

  @override
  String get exploreAddSpotTitle => 'Nieuwe spot toevoegen';

  @override
  String get exploreAddSpotSubtitle =>
      'Deel je favoriete parkour-spots met de community';

  @override
  String get exploreSignInToAddSpot =>
      'Log in om spots en evenementen toe te voegen';

  @override
  String get exploreSignInToAddSubtitle =>
      'Draag nieuwe spots bij of dien evenementvoorstellen in ter beoordeling door moderators.';

  @override
  String get addHubHeading => 'Wat wil je toevoegen?';

  @override
  String get addHubSubtitle => 'Deel wat je weet op de communitykaart.';

  @override
  String get addHubSpotTitle => 'Nieuwe spot toevoegen';

  @override
  String get addHubSpotDescription =>
      'Zet een pin, voeg foto\'s toe en plaats een nieuwe trainingspot op de kaart.';

  @override
  String get addHubSpotPublishBadge => 'Direct live op de kaart';

  @override
  String get addHubSpotButton => 'Nieuwe spot toevoegen';

  @override
  String get addHubEventTitle => 'Nieuw evenement toevoegen';

  @override
  String get addHubEventDescription =>
      'Stel een jam, meetup of sessie voor die anderen kunnen vinden.';

  @override
  String get addHubEventModerationBadge => 'Beoordeeld door moderators';

  @override
  String get addHubEventButton => 'Nieuw evenement toevoegen';

  @override
  String get addHubSignInTitle => 'Log in om bij te dragen';

  @override
  String get addHubSignInSubtitle =>
      'Gratis account. Voeg spots toe aan de kaart of stel evenementen voor de community voor.';

  @override
  String get exploreLoadingProfile => 'Profiel laden…';

  @override
  String get exploreSearchHint => 'Zoek locatie of spot…';

  @override
  String get explorePickerTitleLocation => 'Locatie kiezen';

  @override
  String get explorePickerTitleSpots => 'Spot kiezen';

  @override
  String get explorePickerTitleEvents => 'Event kiezen';

  @override
  String get explorePickerTitleSpotsAndEvents => 'Spot of event kiezen';

  @override
  String get explorePickerTitleEventWhere => 'Locatie of spots kiezen';

  @override
  String get explorePickerSearchHintEvents => 'Zoek locatie of event…';

  @override
  String get explorePickerSearchHintLocation => 'Zoek locatie…';

  @override
  String get explorePickerConfirmSelect => 'Selecteren';

  @override
  String get explorePickerConfirmAdd => 'Toevoegen';

  @override
  String get explorePickerReplaceSpotsTitle => 'Deze locatie gebruiken?';

  @override
  String explorePickerReplaceSpotsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dit vervangt $count geselecteerde spots.',
      one: 'Dit vervangt de geselecteerde spot.',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerKeepSpots => 'Spots behouden';

  @override
  String get explorePickerUseLocation => 'Locatie gebruiken';

  @override
  String get explorePickerReplaceLocationBody =>
      'Dit vervangt de exacte locatie.';

  @override
  String get explorePickerKeepLocation => 'Locatie behouden';

  @override
  String get explorePickerUseSpotInstead => 'Spot toevoegen';

  @override
  String get explorePickerEventWhereHint =>
      'Kies een exacte locatie, of een of meer spots.';

  @override
  String explorePickerEventWhereReplacesListHint(String name) {
    return 'Als je een locatie of spots kiest, wordt $name vervangen.';
  }

  @override
  String explorePickerEventWhereListLinked(String name) {
    return 'Gekoppelde lijst: $name';
  }

  @override
  String get explorePickerEventWhereNone => 'Nog niets geselecteerd.';

  @override
  String get explorePickerEventWherePin => 'Exacte locatie ingesteld.';

  @override
  String explorePickerEventWhereSpots(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots geselecteerd',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerMultiSpotsHint =>
      'Tik spots op de kaart om ze toe te voegen. Bevestig als je klaar bent.';

  @override
  String explorePickerMultiSpotsSummary(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots geselecteerd',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerConfirmDone => 'Klaar';

  @override
  String get explorePickerAlreadyAdded => 'Toegevoegd';

  @override
  String explorePickerDone(int count) {
    return 'Klaar ($count)';
  }

  @override
  String get explorePickerLoading => 'Kaart laden…';

  @override
  String get exploreFilterBy => 'Spots filteren op';

  @override
  String get exploreFilterHasImages => 'Met foto\'s';

  @override
  String get exploreFilterAmenities => 'Kenmerken';

  @override
  String get exploreFilterSources => 'Bronnen';

  @override
  String get exploreSpotPhotosTitle => 'Foto\'s';

  @override
  String get exploreSpotAccessTitle => 'Toegang';

  @override
  String get exploreSpotFacilitiesTitle => 'Voorzieningen';

  @override
  String get exploreFacilitiesMatchAllHint => 'Moet alle geselecteerde hebben';

  @override
  String get exploreAttributesMatchAnyHint =>
      'Eén van de geselecteerde volstaat';

  @override
  String get exploreGoodForSegment => 'Geschikt voor';

  @override
  String get exploreSpotFeaturesSegment => 'Features';

  @override
  String get exploreSpotSourceLabel => 'Spotbron';

  @override
  String get exploreSourcesLoadError => 'Bronnen laden mislukt';

  @override
  String get exploreAllSources => 'Alle bronnen';

  @override
  String get exploreParkourSpotNative => 'Parkour·Spot (native)';

  @override
  String get exploreAllFolders => 'Alle mappen';

  @override
  String exploreLocationError(String error) {
    return 'Fout bij ophalen locatie: $error';
  }

  @override
  String get exploreCloseTooltip => 'Sluiten';

  @override
  String get exploreClearSearchTooltip => 'Wissen';

  @override
  String get exploreFiltersTooltip => 'Filters';

  @override
  String get exploreFindingLocation => 'Locatie zoeken…';

  @override
  String get exploreAddSpotHereTitle => 'Spot op deze locatie toevoegen?';

  @override
  String exploreMapRankedTotalBar(int total) {
    return '$total spots';
  }

  @override
  String exploreMapSpotsFoundLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots gevonden',
      one: '1 spot gevonden',
    );
    return '$_temp0';
  }

  @override
  String exploreMapBestShownParenthetical(int count) {
    return ' ($count beste getoond)';
  }

  @override
  String get spotCardUpcomingEventBadge => 'Evenement';

  @override
  String get exploreNoSpotsSearch => 'Geen spots gevonden';

  @override
  String get exploreNoSpotsArea => 'Geen spots in dit gebied';

  @override
  String get exploreNoSpotsFiltersHint =>
      'Filters kunnen spots verbergen. Wis ze om meer te zien.';

  @override
  String get exploreNoSpotsMapHint =>
      'Verplaats de kaart om andere gebieden te verkennen';

  @override
  String get exploreNoSpotsAddSuggestion =>
      'Mis je een spot die je verwachtte? Voeg hem toe voor de community.';

  @override
  String get exploreRefreshMapTooltip => 'Spots in huidig beeld vernieuwen';

  @override
  String get exploreSwitchToMap => 'Naar kaart';

  @override
  String get exploreSwitchToSatellite => 'Naar satelliet';

  @override
  String get exploreLocationPermissionDenied => 'Locatietoegang geweigerd';

  @override
  String get exploreCenterOnMyLocation => 'Centreren op mijn locatie';

  @override
  String get mapResetOrientation => 'Kaart terug naar noorden en plat';

  @override
  String get exploreFiltersDialogTitle => 'Filters';

  @override
  String get exploreClearFilters => 'Wissen';

  @override
  String get exploreClearFiltersAction => 'Filters wissen';

  @override
  String get exploreDoneFilters => 'Klaar';

  @override
  String exploreDoneFiltersWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Klaar · $count spots',
      one: 'Klaar · 1 spot',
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
      other: '$count activiteiten',
      one: '1 activiteit',
    );
    return '$_temp0';
  }

  @override
  String get exploreCommunityLoadingLabel => 'activiteiten';

  @override
  String get exploreNoCommunityArea => 'Geen recente activiteit in dit gebied';

  @override
  String get exploreNoCommunityAreaHint =>
      'Check in, plan een sessie of voeg een spot toe om het op gang te brengen';

  @override
  String get exploreNoEventsAddSuggestion =>
      'Mis je een event dat je verwachtte? Voeg het toe voor de community.';

  @override
  String get communityStreamFilterAll => 'Alles';

  @override
  String get communityStreamFilterEvents => 'Events';

  @override
  String get communityStreamFilterSessions => 'Sessies';

  @override
  String get communityStreamFilterContributions => 'Bijdragen';

  @override
  String get communityStreamFilterTooltip => 'Activiteiten filteren';

  @override
  String get communityStreamFilterEmptyEvents =>
      'Geen recente events in dit gebied';

  @override
  String get communityStreamFilterEmptySessions =>
      'Geen recente sessies in dit gebied';

  @override
  String get communityStreamFilterEmptyContributions =>
      'Geen recente bijdragen in dit gebied';

  @override
  String get communityStreamFilterEmptyHint =>
      'Probeer een ander filter of verschuif de kaart';

  @override
  String get communityStreamLoadFailed =>
      'Community-activiteit kon niet worden geladen';

  @override
  String get communityStreamRetry => 'Opnieuw proberen';

  @override
  String communityStreamShowEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toon $count eerdere activiteiten',
      one: 'Toon 1 eerdere activiteit',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowEarlierGeneric => 'Toon eerdere activiteiten';

  @override
  String communityStreamShowMoreUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toon $count meer aankomende',
      one: 'Toon 1 meer aankomende',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowMoreUpcomingGeneric => 'Toon meer aankomende';

  @override
  String communityStreamPastHistoryLimit(int days) {
    return 'Alleen activiteit van de laatste $days dagen wordt getoond';
  }

  @override
  String get communityStreamNowDivider => 'nu';

  @override
  String get communityStreamJumpToNow => 'Ga naar nu';

  @override
  String get communityStreamAnonymousActor => 'Iemand';

  @override
  String get communityStreamSpotFallback => 'Spot';

  @override
  String communityStreamSpotAdded(String name) {
    return '$name heeft deze nieuwe spot toegevoegd';
  }

  @override
  String communityStreamPhotoAdded(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe foto\'s',
      one: 'een nieuwe foto',
    );
    return '$name heeft $_temp0 aan deze spot toegevoegd';
  }

  @override
  String communityStreamCheckedIn(String name) {
    return '$name heeft ingecheckt bij deze spot';
  }

  @override
  String communityStreamCheckedInUntil(String until) {
    return 'Hier tot $until';
  }

  @override
  String communityStreamPlanningToTrain(String name) {
    return '$name plant een sessie bij deze spot';
  }

  @override
  String communityStreamSpotRated(String name) {
    return '$name heeft deze spot beoordeeld';
  }

  @override
  String get communityStreamEventHappeningNow => 'Dit evenement is nu bezig';

  @override
  String get communityStreamEventUpcoming => 'Dit evenement komt eraan';

  @override
  String get communityStreamEventPast => 'Dit evenement is afgelopen';

  @override
  String communityStreamEventGoing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensen komen',
      one: '1 persoon komt',
      zero: 'Nog niemand heeft aangegeven te komen',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensen waren er',
      one: '1 persoon was er',
      zero: 'Niemand heeft aangegeven er te zijn geweest',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geïnteresseerd',
      one: '1 geïnteresseerd',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventWereInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waren geïnteresseerd',
      one: '1 was geïnteresseerd',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamJustNow => 'zojuist';

  @override
  String communityStreamMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min geleden',
      one: '1 min geleden',
    );
    return '$_temp0';
  }

  @override
  String communityStreamHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur geleden',
      one: '1 uur geleden',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count min',
      one: 'over 1 min',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count uur',
      one: 'over 1 uur',
    );
    return '$_temp0';
  }

  @override
  String get explorePwaBannerInstall => 'Installeren';

  @override
  String get addSpotPickImagesFailed =>
      'Foto\'s kiezen mislukt. Probeer het opnieuw.';

  @override
  String get addSpotTakePhotoFailed =>
      'Foto maken mislukt. Probeer het opnieuw.';

  @override
  String get addSpotNeedPhoto => 'Upload minstens één foto van de spot';

  @override
  String get addSpotNeedLocation =>
      'Wacht tot de locatie bekend is of kies een locatie op de kaart';

  @override
  String addSpotCreateError(String error) {
    return 'Spot aanmaken mislukt: $error';
  }

  @override
  String get addSpotNameLabel => 'Spotnaam *';

  @override
  String get addSpotNameRequired => 'Voer een spotnaam in';

  @override
  String get addSpotDescriptionLabel => 'Beschrijving';

  @override
  String get addSpotDescriptionRequired => 'Voer een beschrijving in';

  @override
  String get addSpotDescriptionMinLength =>
      'Beschrijving moet minstens 10 tekens zijn';

  @override
  String get addSpotCreating => 'Spot wordt toegevoegd…';

  @override
  String get addSpotCreateButton => 'Spot toevoegen';

  @override
  String get addSpotLocationSectionTitle => 'Spotlocatie kiezen';

  @override
  String get addSpotGettingLocation => 'Je locatie ophalen…';

  @override
  String get addSpotLocationNotAvailable => 'Locatie niet beschikbaar';

  @override
  String get addSpotPickLocationHint => 'Locatie kiezen';

  @override
  String get addSpotImagesSectionTitle => 'Spotfoto\'s kiezen';

  @override
  String get addSpotGalleryButton => 'Galerij';

  @override
  String get addSpotCameraButton => 'Camera';

  @override
  String get addSpotGoodForTitle => 'Geschikt voor';

  @override
  String get addSpotGoodForSubtitle =>
      'Welke parkour-vaardigheden kun je hier trainen?';

  @override
  String get addSpotFeaturesTitle => 'Spotfeatures';

  @override
  String get addSpotFeaturesSubtitle =>
      'Welke fysieke kenmerken heeft deze spot?';

  @override
  String get addSpotAccessTitle => 'Spottoegang';

  @override
  String get addSpotAccessSubtitle =>
      'Wat is het toegangsniveau voor deze spot?';

  @override
  String get addSpotFacilitiesFormTitle => 'Spotvoorzieningen';

  @override
  String get addSpotFacilitiesSubtitle =>
      'Welke voorzieningen zijn er op deze spot?';

  @override
  String get addSpotLongPressHintSkill =>
      'Lang indrukken op een vaardigheid voor meer info';

  @override
  String get addSpotLongPressHintFeature =>
      'Lang indrukken op een feature voor meer info';

  @override
  String get addSpotLongPressHintFacility =>
      'Lang indrukken op een voorziening voor meer info';

  @override
  String get addSpotPickLocationAppBarTitle => 'Locatie kiezen';

  @override
  String get addSpotTipLongPressMobile =>
      'Tip: je kunt ook spots toevoegen vanaf de Verkennen-kaart door lang op een plek te drukken.';

  @override
  String get addSpotTipRightClickDesktop =>
      'Tip: je kunt ook spots toevoegen vanaf de Verkennen-kaart door ergens rechts te klikken.';

  @override
  String get addEventTipLongPressMobile =>
      'Tip: je kunt ook evenementen toevoegen vanaf de Verkennen-kaart door lang op een plek te drukken.';

  @override
  String get addEventTipRightClickDesktop =>
      'Tip: je kunt ook evenementen toevoegen vanaf de Verkennen-kaart door ergens rechts te klikken.';

  @override
  String get addSpotUseThisLocation => 'Deze locatie gebruiken';

  @override
  String get addSpotDirectionsTooltip => 'Route';

  @override
  String get addSpotGettingAddress => 'Adres ophalen…';

  @override
  String get addEventTitle => 'Nieuw evenement toevoegen';

  @override
  String get addEventTitleLabel => 'Evenementtitel *';

  @override
  String get addEventTitleRequired => 'Titel is verplicht.';

  @override
  String get addEventTitleTooLong => 'Titel is te lang.';

  @override
  String get addEventDescriptionLabel => 'Beschrijving';

  @override
  String get addEventDescriptionTooLong => 'Beschrijving is te lang.';

  @override
  String get addEventWebsiteLabel => 'Website-URL';

  @override
  String get addEventWebsiteHint => 'https://example.com';

  @override
  String get addEventPhotosSectionTitle => 'Evenementafbeeldingen kiezen';

  @override
  String get addEventAllDay => 'Hele-dag-evenement';

  @override
  String get addEventTimezoneLabel => 'Tijdzone';

  @override
  String get addEventStartLabel => 'Start';

  @override
  String get addEventEndLabel => 'Einde';

  @override
  String get addEventEndNotSet => 'Niet ingesteld';

  @override
  String get addEventClearEndTooltip => 'Einde wissen';

  @override
  String get addEventSchedulePickStartDate => 'Kies startdatum';

  @override
  String get addEventSchedulePickStartTime => 'Kies starttijd';

  @override
  String get addEventSchedulePickEndDateOptional => 'Kies einddatum';

  @override
  String get addEventSchedulePickEndTimeOptional => 'Kies eindtijd';

  @override
  String get addEventScheduleSkipEnd => 'Overslaan';

  @override
  String get addEventScheduleLabel => 'Datums';

  @override
  String get addEventLinkingSectionTitle => 'Koppeling';

  @override
  String get addEventWhereSectionTitle => 'Evenementlocatie kiezen';

  @override
  String get addEventWhenSectionTitle => 'Evenementplanning kiezen';

  @override
  String get addEventAddressNeedsResolve =>
      'Tik op het zoekpictogram naast het adres om het te bevestigen, of kies een locatie op de kaart.';

  @override
  String get addEventLinkSpotButton => 'Spot koppelen';

  @override
  String addEventLinkedSpotLabel(String name) {
    return 'Spot: $name';
  }

  @override
  String addEventLinkedSpotListLabel(String name) {
    return 'Spotlijst: $name';
  }

  @override
  String get addEventLocationNotSet => 'Locatie niet ingesteld';

  @override
  String get addEventExactLocationSet => 'Kaartlocatie ingesteld';

  @override
  String get addEventLocationSectionTitle => 'Locatie';

  @override
  String get addEventLocationSectionHint =>
      'Kies er één: een of meer spots, een of meer spotlijsten, of een kaartlocatie.';

  @override
  String get addEventWhereModeLocation => 'Kaartlocatie';

  @override
  String get addEventWhereModeSpots => 'Spots';

  @override
  String get addEventWhereModeLists => 'Spotlijsten';

  @override
  String get addEventChooseOnMapHint => 'Kies op de kaart';

  @override
  String get addEventChooseSpotsHint => 'Kies spots';

  @override
  String get addEventChooseListsHint => 'Kies spotlijsten';

  @override
  String get addEventSpotsNotSet => 'Geen spots gekoppeld';

  @override
  String get addEventListsNotSet => 'Geen spotlijst gekoppeld';

  @override
  String get addEventLinkListButton => 'Spotlijst toevoegen';

  @override
  String get addEventAddAnotherListButton => 'Nog een lijst toevoegen';

  @override
  String get addEventWhereSwitchTitle => 'Locatietype wijzigen?';

  @override
  String get addEventWhereSwitchConfirm => 'Wijzigen';

  @override
  String get addEventWhereSwitchClearsSpots =>
      'Je gekoppelde spots worden verwijderd.';

  @override
  String get addEventWhereSwitchClearsLists =>
      'Je gekoppelde spotlijsten worden verwijderd.';

  @override
  String get addEventWhereSwitchClearsLocation =>
      'Je kaartlocatie wordt verwijderd.';

  @override
  String get addEventWhereReplacedSpots =>
      'Exacte locatie heeft de gekoppelde spots vervangen.';

  @override
  String get addEventWhereReplacedLocation =>
      'Gekoppelde spots hebben de exacte locatie vervangen.';

  @override
  String get addEventWhereReplacedWithList =>
      'Spotlijst heeft de vorige locatie vervangen.';

  @override
  String addEventWhereReplacedListWithLocation(String name) {
    return 'Exacte locatie heeft $name vervangen.';
  }

  @override
  String addEventWhereReplacedListWithSpots(String name) {
    return 'Gekoppelde spots hebben $name vervangen.';
  }

  @override
  String get addEventAddressLabel => 'Exact adres';

  @override
  String get addEventAddressHint => 'Straat, huisnummer, plaats';

  @override
  String get addEventUseAddressButton => 'Adres gebruiken';

  @override
  String get addEventPickLocationButton => 'Kies op kaart';

  @override
  String get addEventClearAddressTooltip => 'Adres wissen';

  @override
  String get addEventAddressRequiredToResolve =>
      'Voer een adres in om te zoeken.';

  @override
  String get addEventAddressNotFound =>
      'Geen coördinaten gevonden voor dit adres.';

  @override
  String get addEventPickLocationHint => 'Kies een locatie op de kaart.';

  @override
  String get addEventClearLocationTooltip => 'Locatie wissen';

  @override
  String get addEventPickLocationTooltip => 'Locatie kiezen';

  @override
  String addEventApproxCoordinates(String latitude, String longitude) {
    return 'Ca. $latitude, $longitude';
  }

  @override
  String get addEventSubmitting => 'Indienen…';

  @override
  String get addEventSubmitButton => 'Indienen ter beoordeling';

  @override
  String get addEventWebsiteInvalid =>
      'Website-URL moet een geldige http(s)-URL zijn.';

  @override
  String get addEventEndBeforeStart =>
      'Eindtijd mag niet vóór starttijd liggen.';

  @override
  String get addEventNeedLocationOrLink => 'Locatie is verplicht.';

  @override
  String addEventMaxPhotos(int count) {
    return 'Maximaal $count foto\'s toegestaan.';
  }

  @override
  String get addEventUploadPhotosFailed =>
      'Foto\'s konden niet worden geüpload. Probeer het opnieuw.';

  @override
  String get addEventSubmitFailed =>
      'Evenementvoorstel kon niet worden ingediend.';

  @override
  String get addEventSubmitSuccess =>
      'Evenement ingediend in de moderatorwachtrij.';

  @override
  String get noImagesYet => 'Nog geen afbeeldingen';

  @override
  String get spotCardNoDescription => 'Nog geen beschrijving';

  @override
  String get spotCardPartOfPrefix => 'Onderdeel van ';

  @override
  String get spotCardRemoveFromListTooltip => 'Uit lijst verwijderen';

  @override
  String get spotCardCopiedToClipboard => 'Spot gekopieerd naar klembord!';

  @override
  String spotCardShareFailed(String error) {
    return 'Spot delen mislukt: $error';
  }

  @override
  String get spotCardRemovedFromSource => 'Verwijderd uit bron';

  @override
  String get spotCheckInUnnamedPerson => 'Deze persoon';

  @override
  String spotCheckInTooltipPublic(String name, String time) {
    return '$name is nu hier tot $time';
  }

  @override
  String spotCheckInTooltipPrivate(String time) {
    return 'Je bent nu hier tot $time — alleen jij ziet deze check-in';
  }

  @override
  String spotTrainingPlanTooltipPublic(String name, String timeRange) {
    return '$name plant hier een sessie $timeRange';
  }

  @override
  String spotTrainingPlanTooltipPrivate(String timeRange) {
    return 'Je plant hier een sessie $timeRange — alleen jij ziet deze sessie';
  }

  @override
  String spotTrainingPlanTooltipPublicUntil(String name, String untilTime) {
    return '$name plant hier een sessie tot $untilTime';
  }

  @override
  String spotTrainingPlanTooltipPrivateUntil(String untilTime) {
    return 'Je plant hier een sessie tot $untilTime — alleen jij ziet deze sessie';
  }

  @override
  String get spotDetailRouteErrorLoading => 'Fout bij laden van spot';

  @override
  String get spotDetailRouteTryAgainLater => 'Probeer het later opnieuw';

  @override
  String get spotDetailRouteNotFound => 'Spot niet gevonden';

  @override
  String get spotDetailRouteGoToExplore => 'Naar Verkennen';

  @override
  String get spotDetailCheckInVerifyFailed =>
      'Je check-ins konden niet worden gecontroleerd';

  @override
  String get spotDetailCheckInEndPreviousFailed =>
      'Je vorige check-in kon niet worden beëindigd';

  @override
  String get spotDetailCheckInSuccess => 'Je bent ingecheckt';

  @override
  String get spotDetailCheckInFailed => 'Check-in mislukt';

  @override
  String get spotDetailCheckInRemoved => 'Check-in verwijderd';

  @override
  String get spotDetailCheckInDeleteFailed =>
      'Check-in kon niet worden verwijderd';

  @override
  String get spotDetailCheckInUpdated => 'Check-in bijgewerkt';

  @override
  String get spotDetailCheckInUpdateFailed => 'Check-in bijwerken mislukt';

  @override
  String get spotDetailCheckInFabTooltipSignIn => 'Log in om in te checken';

  @override
  String get spotDetailCheckInFabTooltipEdit => 'Check-in bewerken';

  @override
  String get spotDetailCheckInFabTooltipCheckIn => 'Inchecken';

  @override
  String spotDetailSpotCreatedOnDateBy(String date) {
    return 'Spot aangemaakt $date door ';
  }

  @override
  String get spotDetailSpotCreatedBy => 'Spot aangemaakt door ';

  @override
  String get spotDetailUnknownSource => 'Onbekende bron';

  @override
  String spotDetailSpotImportedOnDateFrom(String date) {
    return 'Spot geïmporteerd $date van ';
  }

  @override
  String get spotDetailSpotImportedFrom => 'Spot geïmporteerd van ';

  @override
  String get spotDetailFromFolder => ' uit de map ';

  @override
  String get spotDetailImprovedByAfterComma => ', verbeterd door ';

  @override
  String get spotDetailImprovedByAfterAnd => ' en verbeterd door ';

  @override
  String get spotDetailListJoinAnd => ' en ';

  @override
  String get spotDetailListJoinComma => ', ';

  @override
  String spotDetailLastUpdatedAfterCommaAnd(String date) {
    return ', en voor het laatst bijgewerkt $date.';
  }

  @override
  String spotDetailLastUpdatedAfterAnd(String date) {
    return ' en voor het laatst bijgewerkt $date.';
  }

  @override
  String get spotDetailDateToday => 'vandaag';

  @override
  String get spotDetailDateYesterday => 'gisteren';

  @override
  String get communityDateTomorrow => 'morgen';

  @override
  String communityActivityTrainSameDay(
    String startTime,
    String endTime,
    String day,
  ) {
    return 'Van $startTime tot $endTime $day';
  }

  @override
  String communityActivityTrainSpan(
    String startTime,
    String startDay,
    String endTime,
    String endDay,
  ) {
    return 'Van $startTime $startDay tot $endTime $endDay';
  }

  @override
  String get communityShareSpotFallbackName => 'deze spot';

  @override
  String communityShareCheckInNarrative(String spotName, String untilPhrase) {
    return 'Ik train nu bij $spotName tot ongeveer $untilPhrase';
  }

  @override
  String communityShareTrainingPlanNarrative(
    String spotName,
    String relativeDay,
    String startTime,
  ) {
    return 'Ik plan een sessie bij $spotName $relativeDay vanaf $startTime';
  }

  @override
  String get communityActivityShareCopiedToClipboard =>
      'Bericht gekopieerd naar klembord!';

  @override
  String communityActivityShareFailed(String error) {
    return 'Delen mislukt: $error';
  }

  @override
  String spotDetailDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken geleden',
      one: '1 week geleden',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden geleden',
      one: '1 maand geleden',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jaar geleden',
      one: '1 jaar geleden',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count dagen',
      one: 'over 1 dag',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count weken',
      one: 'over 1 week',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count maanden',
      one: 'over 1 maand',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count jaar',
      one: 'over 1 jaar',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCopySpotFailed(String error) {
    return 'Spot kopiëren mislukt: $error';
  }

  @override
  String get spotDetailAddressCopiedToClipboard =>
      'Adres gekopieerd naar klembord!';

  @override
  String get nameCopiedToClipboard => 'Naam gekopieerd naar klembord!';

  @override
  String get copyToClipboardHint => 'Kopiëren';

  @override
  String spotDetailCopyAddressFailed(String error) {
    return 'Adres kopiëren mislukt: $error';
  }

  @override
  String spotDetailOpenMapsFailed(String error) {
    return 'Kaarten-app kon niet worden geopend: $error';
  }

  @override
  String get spotDetailMoreActionsTooltip => 'Meer acties';

  @override
  String get spotDetailMenuLogin => 'Inloggen';

  @override
  String get spotDetailMenuLoginSubtitle => 'Log in om door te gaan';

  @override
  String get spotDetailMenuFlagDuplicate => 'Markeer als duplicaat';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleYes =>
      'Deze spot is een duplicaat';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleNo =>
      'Al gemarkeerd als duplicaat';

  @override
  String get spotDetailMenuSuggestPhoto => 'Foto voorstellen';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleYes =>
      'Stel foto’s voor deze spot voor';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleNo =>
      'Geen foto’s voor duplicaatspots';

  @override
  String get spotDetailMenuSuggestEdit => 'Bewerking voorstellen';

  @override
  String get spotDetailMenuSuggestEditSubtitleYes =>
      'Stel wijzigingen voor deze spot voor';

  @override
  String get spotDetailMenuSuggestEditSubtitleNo =>
      'Geen bewerkingen voor duplicaatspots';

  @override
  String get spotDetailMenuReportSpot => 'Spot melden';

  @override
  String get spotDetailMenuReportSpotSubtitle =>
      'Help ons deze spot te beoordelen';

  @override
  String get spotDetailMenuEditSpot => 'Spot bewerken';

  @override
  String get spotDetailMenuEditSpotSubtitleNative =>
      'Maak eerst een native spot';

  @override
  String get spotDetailMenuEditSpotSubtitleMod => 'Alleen moderators';

  @override
  String get spotDetailMenuMarkDuplicate => 'Markeer als duplicaat';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleDup =>
      'Al gemarkeerd als duplicaat';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleMod => 'Alleen moderators';

  @override
  String get spotDetailMenuRemoveDuplicateStatus => 'Duplicaat verwijderen';

  @override
  String get spotDetailMenuRemoveDuplicateSubtitle =>
      'Originele vermelding herstellen';

  @override
  String get spotDetailMenuCreateNative => 'Native spot aanmaken';

  @override
  String get spotDetailMenuCreateNativeSubtitle => 'Kopiëren van externe bron';

  @override
  String get spotDetailMenuCreateEvent => 'Evenement aanmaken';

  @override
  String get spotDetailMenuCreateEventSubtitle => 'Op deze spot';

  @override
  String get spotDetailMenuHideSpot => 'Spot verbergen';

  @override
  String get spotDetailMenuHideSpotSubtitle => 'Verbergen voor publiek';

  @override
  String get spotDetailMenuUnhideSpot => 'Spot tonen';

  @override
  String get spotDetailMenuUnhideSpotSubtitle => 'Tonen in de app';

  @override
  String get spotDetailMenuDeleteSpot => 'Spot verwijderen';

  @override
  String get spotDetailMenuDeleteSubtitleAdmin => 'Alleen beheerders';

  @override
  String get spotDetailMenuTriggerResize => 'Afbeeldingsresize starten';

  @override
  String get spotDetailMenuTriggerResizeSubtitle =>
      'Opnieuw verkleinde versies maken';

  @override
  String get spotDetailMenuImageUrls => 'Overzicht afbeeldings-URL\'s';

  @override
  String get spotDetailMenuImageUrlsSubtitle =>
      'Origineel, verkleind en API-URL\'s';

  @override
  String adminImageUrlsDialogTitle(String entityLabel) {
    return 'Afbeeldings-URL\'s — $entityLabel';
  }

  @override
  String get adminImageUrlsEmpty => 'Geen afbeeldingen om te tonen.';

  @override
  String adminImageUrlsImageIndex(int index, int total) {
    return 'Afbeelding $index van $total';
  }

  @override
  String get adminImageUrlsLabelFirestore => 'Firestore (origineel)';

  @override
  String get adminImageUrlsLabel1200x1200 => 'Verwacht 1200×1200';

  @override
  String get adminImageUrlsLabel1200x630 => 'Verwacht 1200×630';

  @override
  String get adminImageUrlsLabelActualDownload =>
      'Werkelijke download-URL verkleind';

  @override
  String get adminImageUrlsLabelSpotsApi => 'Spots API-URL';

  @override
  String get adminImageUrlsStatusExists => 'Aanwezig';

  @override
  String get adminImageUrlsStatusMissing => 'Ontbreekt';

  @override
  String get adminImageUrlsStatusNotApplicable =>
      'Geen verkleinbare Firebase Storage-afbeelding.';

  @override
  String get adminImageUrlsPreviewOriginal => 'Origineel';

  @override
  String get adminImageUrlsPreview1200 => '1200×1200';

  @override
  String get adminImageUrlsPreview630 => '1200×630';

  @override
  String get adminImageUrlsCopyRow => 'URL kopiëren';

  @override
  String get adminImageUrlsCopyAll => 'Alles kopiëren';

  @override
  String get adminImageUrlsCopiedToClipboard => 'Gekopieerd naar klembord';

  @override
  String get adminImageUrlsApiFootnote =>
      'De spots API geeft de Spots API-URL terug ook als het verkleinde bestand ontbreekt; clients kunnen een 404 krijgen tot de resize klaar is.';

  @override
  String get adminImageUrlsEventApiFootnote =>
      'Er is geen events API. De Spots API-URL gebruikt dezelfde 1200×1200-transform als voor spot imageUrls.';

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
      'Spots van externe bronnen kunnen niet worden bewerkt. Maak eerst een native spot via ‘Markeer als duplicaat’ → ‘Native spot aanmaken’.';

  @override
  String get spotDetailOk => 'OK';

  @override
  String get spotDetailUnableEditNow => 'Deze spot kan nu niet worden bewerkt.';

  @override
  String get spotDetailOnlyAdminsDelete =>
      'Alleen beheerders kunnen spots verwijderen.';

  @override
  String get spotDetailResizeAllHaveVersions =>
      'Alle afbeeldingen hebben al verkleinde versies';

  @override
  String spotDetailResizeSummary(
    int triggered,
    int verified,
    String failedPart,
  ) {
    return 'Resize: $triggered gestart, $verified gecontroleerd$failedPart';
  }

  @override
  String spotDetailResizeFailedPart(int failed) {
    return ', $failed mislukt';
  }

  @override
  String spotDetailResizeTriggerFailed(String error) {
    return 'Resize starten mislukt: $error';
  }

  @override
  String get spotDetailUnableFlagDuplicate =>
      'Deze spot kan nu niet als duplicaat worden gemarkeerd.';

  @override
  String get spotDetailThanksDuplicateReport =>
      'Bedankt! Je duplicaatmelding is verstuurd.';

  @override
  String get spotDetailUnableSuggestPhotos =>
      'Je kunt nu geen foto’s voor deze spot voorstellen.';

  @override
  String get spotDetailCannotSuggestPhotosDuplicate =>
      'Geen foto’s voor duplicaatspots.';

  @override
  String get spotDetailThanksPhotoSuggestion =>
      'Bedankt! Je fotovoorstel is ingediend voor beoordeling.';

  @override
  String get spotDetailUnableSuggestEdits =>
      'Je kunt nu geen bewerkingen voor deze spot voorstellen.';

  @override
  String get spotDetailCannotSuggestEditsDuplicate =>
      'Geen bewerkingen voor duplicaatspots.';

  @override
  String get spotDetailThanksEditSuggestion =>
      'Bedankt! Je bewerkingsvoorstel is ingediend voor beoordeling.';

  @override
  String get spotDetailUnableReportNow => 'Je kunt deze spot nu niet melden.';

  @override
  String get spotDetailThanksReportSubmitted =>
      'Bedankt! Je melding is verstuurd.';

  @override
  String get spotDetailUnableAddToList =>
      'Deze spot kan nu niet aan een lijst worden toegevoegd.';

  @override
  String get spotDetailNoSpotListsAccess =>
      'Je hebt geen toegang tot spotlijsten.';

  @override
  String get spotDetailListCreatedAndAdded =>
      'Lijst aangemaakt en spot toegevoegd!';

  @override
  String get spotDetailSpotAddedToList => 'Spot toegevoegd aan lijst!';

  @override
  String get spotDetailEditReportTooltip => 'Bewerken en melden';

  @override
  String get spotDetailShareTooltip => 'Delen';

  @override
  String get spotDetailQuickActionSave => 'Opslaan';

  @override
  String get spotDetailQuickActionEdit => 'Bewerken';

  @override
  String get spotDetailQuickActionShare => 'Delen';

  @override
  String get spotDetailQuickActionRate => 'Beoordeel';

  @override
  String get spotDetailRatingTooltip =>
      'Gemiddelde van de community en jouw sterren';

  @override
  String get spotDetailPresenceHereNow => 'Nu hier';

  @override
  String get spotDetailCommunitySectionTitle => 'Community';

  @override
  String get spotDetailCommunitySectionSubtitle =>
      'Check in of plan een sessie zodat anderen weten wanneer je hier bent.';

  @override
  String get spotDetailCommunityNobodyHere =>
      'Nog niemand ingecheckt. Check in zodat anderen weten dat je er bent.';

  @override
  String get spotDetailCommunityNobodyHereShort => 'Nog niemand hier.';

  @override
  String get spotDetailCommunityNobodySocialShort =>
      'Nog niemand hier of met een plan.';

  @override
  String get spotDetailCommunityActivityLoadError =>
      'Kon activiteit niet laden.';

  @override
  String get spotDetailCommunityActivityEmpty => 'Niks om te tonen.';

  @override
  String get spotDetailCommunityViewAll => 'Alles tonen';

  @override
  String get spotDetailCommunityCheckInButton => 'Check in';

  @override
  String get spotDetailCommunityEditCheckInButton => 'Check-in bewerken';

  @override
  String get spotDetailCommunitySignInToCheckInButton =>
      'Log in om in te checken';

  @override
  String get spotDetailCommunityPlanningVisitButton => 'Sessie plannen';

  @override
  String get spotDetailCommunityPlanningVisitTooltip =>
      'Stel in wanneer je hier gaat trainen.';

  @override
  String get spotDetailCommunityCheckInButtonTooltip =>
      'Laat anderen zien dat je nu hier bent.';

  @override
  String get spotDetailCommunityEditCheckInButtonTooltip =>
      'Je check-in aanpassen.';

  @override
  String get spotDetailCommunitySignInToCheckInButtonTooltip =>
      'Log in om in te checken.';

  @override
  String get spotDetailCommunityPlanningToTrain => 'Geplande sessies';

  @override
  String get spotDetailCommunityRecentlyTrained => 'Recent getraind';

  @override
  String get spotDetailCommunityRecentTrainersTooltip =>
      'Mensen die hier de afgelopen 90 dagen hebben ingecheckt';

  @override
  String spotDetailCommunityTrainingVolumeBoth(
    int peopleCount,
    int checkInCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount personen',
      one: '1 persoon',
    );
    return '$_temp0 hebben hier de afgelopen 90 dagen $checkInCount keer getraind';
  }

  @override
  String spotDetailCommunityTrainingVolumePeople(int peopleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount personen hebben hier de afgelopen 90 dagen getraind',
      one: '1 persoon heeft hier de afgelopen 90 dagen getraind',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCommunityRecentLastTrained(String when) {
    return 'Laatst getraind $when';
  }

  @override
  String get spotDetailCommunityNobodyPlanningShort =>
      'Nog geen geplande sessies.';

  @override
  String get spotDetailCommunitySignInToPlanButton =>
      'Log in om een sessie te plannen';

  @override
  String get spotDetailCommunityEditTrainingPlanButton => 'Sessie bewerken';

  @override
  String get spotCheckInDialogTitle => 'Check in';

  @override
  String get spotCheckInDialogTitleEdit => 'Check-in bewerken';

  @override
  String get spotCheckInDialogIntroNew =>
      'Laat anderen weten dat je hier traint en ongeveer tot wanneer.';

  @override
  String get spotCheckInDialogIntroEdit =>
      'Pas aankomst- en eindtijd, zichtbaarheid en je notitie aan.';

  @override
  String get spotCheckInDialogSharePublic => 'Openbaar delen';

  @override
  String get spotCheckInDialogShareSub =>
      'Verschijnt op deze spot tot je eindtijd, en blijft daarna onder Activiteiten.';

  @override
  String get spotCheckInDialogLabelArrived => 'Aangekomen';

  @override
  String get spotCheckInDialogLabelHereUntil => 'Hier tot';

  @override
  String get spotCheckInDialogLabelUntil => 'Tot';

  @override
  String get spotCheckInDialogStillHere => 'Nog hier';

  @override
  String get spotCheckInDialogEndNow => 'Nu beëindigen';

  @override
  String get spotCheckInDialogCancel => 'Annuleren';

  @override
  String get spotCheckInDialogSave => 'Opslaan';

  @override
  String get spotCheckInDialogDelete => 'Verwijderen';

  @override
  String get spotCheckInDialogConfirmDeleteTitle => 'Check-in verwijderen?';

  @override
  String get spotCheckInDialogConfirmDeleteBody =>
      'Verwijdert dit bezoek uit je geschiedenis. De spot blijft op je lijst ‘Geweest’ staan.';

  @override
  String get spotCheckInDialogExtendBannerText =>
      'Je hebt hier onlangs een verlopen check-in.';

  @override
  String get spotCheckInDialogExtendInstead => 'Die check-in verlengen';

  @override
  String spotCheckInDialogActiveElsewhereAtNamed(String spotName) {
    return 'Je bent nu ingecheckt bij $spotName. Inchecken hier beëindigt die check-in.';
  }

  @override
  String get spotCheckInDialogActiveElsewhereUnnamed =>
      'Je bent op een andere plek ingecheckt. Inchecken hier beëindigt die check-in.';

  @override
  String get spotCheckInDialogActiveElsewhereMultiple =>
      'Je hebt actieve check-ins op andere plekken. Inchecken hier beëindigt die check-ins.';

  @override
  String get spotCheckInDialogNudgeEarlier => '15 minuten eerder';

  @override
  String get spotCheckInDialogNudgeLater => '15 minuten later';

  @override
  String get spotCheckInDialogTrainingPlanConversionBanner =>
      'Opslaan vervangt je geplande sessie door deze check-in. Je geplande eindtijd staat hieronder ingevuld.';

  @override
  String get spotDetailSessionNoteLabel => 'Notitie (optioneel)';

  @override
  String get spotDetailSessionNoteHint => 'bijv. skills of oefeningen';

  @override
  String get spotTrainingPlanDialogTitle => 'Sessie hier plannen';

  @override
  String get spotTrainingPlanDialogTitleEdit => 'Sessie bewerken';

  @override
  String get spotTrainingPlanDialogCheckInCtaBody =>
      'Nu hier? Check in zodat anderen weten dat je er bent.';

  @override
  String get spotTrainingPlanDialogCheckInCtaBodyEarly =>
      'Al hier? Check in zodat anderen weten dat je er bent.';

  @override
  String get spotTrainingPlanDialogCheckInCtaButton => 'Check in';

  @override
  String get spotTrainingPlanDialogBody => 'Kies begin- en eindtijd.';

  @override
  String get spotTrainingPlanDialogSharePublic => 'Openbaar delen';

  @override
  String get spotTrainingPlanDialogShareSub =>
      'Verschijnt op deze spot en onder Activiteiten.';

  @override
  String get spotTrainingPlanDialogStartLabel => 'Start';

  @override
  String get spotTrainingPlanDialogEndLabel => 'Einde';

  @override
  String get spotTrainingPlanDialogSave => 'Opslaan';

  @override
  String get spotTrainingPlanDialogCancel => 'Annuleren';

  @override
  String get spotTrainingPlanDialogDelete => 'Sessie verwijderen';

  @override
  String get spotTrainingPlanDialogDeleteTitle => 'Deze sessie verwijderen?';

  @override
  String get spotTrainingPlanDialogDeleteBody =>
      'Je kunt later altijd een nieuwe sessie plannen.';

  @override
  String get spotTrainingPlanValidationOrder => 'Einde moet na de start zijn.';

  @override
  String get spotTrainingPlanValidationMinDuration => 'Minimaal 15 minuten.';

  @override
  String get spotTrainingPlanValidationMaxDuration => 'Maximaal 12 uur.';

  @override
  String get spotTrainingPlanValidationStartTooFar =>
      'Start mag niet meer dan 30 dagen vooruit zijn.';

  @override
  String get spotTrainingPlanValidationEndNotFuture =>
      'Einde moet in de toekomst liggen.';

  @override
  String get spotTrainingPlanValidationInvalid => 'Ongeldig tijdsbereik.';

  @override
  String get spotDetailTrainingPlanSaved => 'Geplande sessie opgeslagen';

  @override
  String get spotDetailTrainingPlanUpdated => 'Geplande sessie bijgewerkt';

  @override
  String get spotDetailTrainingPlanFailed => 'Geplande sessie opslaan mislukt';

  @override
  String get spotDetailTrainingPlanRemoved => 'Geplande sessie verwijderd';

  @override
  String get spotDetailTrainingPlanDeleteFailed =>
      'Geplande sessie verwijderen mislukt';

  @override
  String get spotTrainingPlanListDialogTitle => 'Geplande sessies';

  @override
  String get spotTrainingPlanListDialogSubtitle =>
      'Mensen met een openbare sessie voor deze spot.';

  @override
  String get spotTrainingPlanListDialogClose => 'Sluiten';

  @override
  String get spotTrainingPlanListEmpty => 'Nog geen openbare sessies.';

  @override
  String get spotTrainingPlanListLoadError => 'Kon geplande sessies niet laden';

  @override
  String get spotTrainingPlanEditMine => 'Sessie bewerken';

  @override
  String get spotTrainingPlanJoin => 'Aansluiten';

  @override
  String get spotTrainingPlanOnlyYou => 'Alleen jij';

  @override
  String get spotTrainingPlanUnnamedPerson => 'Iemand';

  @override
  String spotTrainingPlanTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get spotDetailHiddenBanner =>
      'Deze spot is verborgen voor het publiek. Hij bestaat waarschijnlijk niet meer of voldoet niet aan ons beleid. Hij verschijnt niet in zoekresultaten of op de kaart.';

  @override
  String spotDetailSourceRemovedBanner(String source) {
    return 'Deze spot staat niet meer vermeld in $source. Details kunnen verouderd zijn—controleer voor je bezoek.';
  }

  @override
  String get spotDetailSourceRemovedUnknownSource => 'de oorspronkelijke bron';

  @override
  String get spotDetailSectionFeatures => 'Kenmerken';

  @override
  String get spotDetailSectionAccess => 'Toegang';

  @override
  String get spotDetailSectionFacilities => 'Voorzieningen';

  @override
  String spotDetailJumpflixFetchFailed(String error) {
    return 'Jumpflix ophalen mislukt: $error';
  }

  @override
  String get spotDetailBrandYoutube => 'YouTube';

  @override
  String get spotDetailBrandJumpflix => 'Jumpflix';

  @override
  String get spotDetailBrandAsSeenIn => 'Zoals te zien in';

  @override
  String get spotDetailLoading => 'Laden…';

  @override
  String get spotDetailLoadingYourRating => 'Je beoordeling laden…';

  @override
  String get spotDetailRateThisSpot => 'Beoordeel deze spot';

  @override
  String get spotDetailHeaderNoRatingsYet => 'Nog geen beoordelingen';

  @override
  String get spotDetailCouldNotLoadProfile =>
      'Je profiel kon niet worden geladen.';

  @override
  String get spotDetailRefreshPageToRate =>
      'Vernieuw de pagina om te beoordelen.';

  @override
  String get spotDetailSignInToRateTitle => 'Log in om deze spot te beoordelen';

  @override
  String get spotDetailSignInToRateSubtitle =>
      'Log in om een beoordeling te geven.';

  @override
  String get spotDetailSignInButton => 'Inloggen';

  @override
  String get spotDetailCreateAccountButton => 'Account aanmaken';

  @override
  String get spotDetailMapSwitchToMap => 'Naar kaart';

  @override
  String get spotDetailMapSwitchToSatellite => 'Naar satelliet';

  @override
  String get spotDetailMapLocateOnMap => 'Op kaart tonen';

  @override
  String get spotDetailDuplicateOf => 'Duplicaat van';

  @override
  String get spotDetailOriginalSpotFallback => 'Originele spot';

  @override
  String get spotDetailAlsoBasedOn => 'Ook gebaseerd op';

  @override
  String get imageSectionViewPhoto => 'Foto bekijken';

  @override
  String spotDetailGalleryPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get spotDetailSaveMenuTooltip => 'Spot opslaan';

  @override
  String get spotDetailSaveMenuSignInTitle => 'Log in om spots op te slaan';

  @override
  String get spotDetailSaveMenuSignInBody =>
      'Voeg deze spot toe aan Wil ik bezoeken, Ben ik geweest of je eigen lijsten. Log in of maak een gratis account om te beginnen.';

  @override
  String get spotDetailSaveMenuLogInOrCreate => 'Inloggen of account aanmaken';

  @override
  String get spotDetailSaveTooltipUpdating => 'Bijwerken…';

  @override
  String get spotDetailSaveTooltipWantToVisit => 'Opgeslagen: Wil ik bezoeken';

  @override
  String get spotDetailSaveTooltipBeenHere => 'Opgeslagen: Ben ik geweest';

  @override
  String get spotDetailSaveTooltipGeneric => 'Spot opslaan';

  @override
  String get spotDetailRemovedFromWantToVisit =>
      'Verwijderd uit Wil ik bezoeken';

  @override
  String get spotDetailFailedToRemove => 'Verwijderen mislukt';

  @override
  String get spotDetailAddedToWantToVisit => 'Toegevoegd aan Wil ik bezoeken';

  @override
  String get spotDetailFailedToAdd => 'Toevoegen mislukt';

  @override
  String get spotDetailRemovedFromBeenHere => 'Verwijderd uit Ben ik geweest';

  @override
  String get spotDetailAddedToBeenHere => 'Toegevoegd aan Ben ik geweest';

  @override
  String get spotDetailWantToVisit => 'Wil ik bezoeken';

  @override
  String get spotDetailBeenHere => 'Ben ik geweest';

  @override
  String get spotDetailViewFullListTooltip => 'Volledige lijst bekijken';

  @override
  String get spotDetailAddToCustomList => 'Toevoegen aan een lijst';

  @override
  String get spotDetailListNameEmpty => 'Lijstnaam mag niet leeg zijn';

  @override
  String get spotDetailFailedAddToListGeneric =>
      'Spot toevoegen aan lijst mislukt';

  @override
  String get spotDetailFailedCreateList => 'Lijst aanmaken mislukt';

  @override
  String get spotDetailFailedAddToSomeLists =>
      'Spot toevoegen aan sommige lijsten mislukt';

  @override
  String spotDetailAddToListTitle(String name) {
    return 'Toevoegen aan $name';
  }

  @override
  String get spotDetailSelectSections => 'Kies een sectie';

  @override
  String spotDetailSectionEntryCount(int count) {
    return 'Sectie ($count spots)';
  }

  @override
  String get spotDetailAddToNewSection => 'Toevoegen aan nieuwe sectie';

  @override
  String get spotDetailSectionNameOptional => 'Sectienaam (optioneel)';

  @override
  String get spotDetailNoteOptional => 'Notitie (optioneel)';

  @override
  String get spotDetailSkip => 'Overslaan';

  @override
  String get spotDetailAdd => 'Toevoegen';

  @override
  String get spotDetailAddToListDialogTitle => 'Toevoegen aan lijst';

  @override
  String get spotDetailAlreadyInLists => 'Al in deze lijsten:';

  @override
  String get spotDetailNoListsYet =>
      'Je hebt nog geen lijsten. Maak er een om te beginnen!';

  @override
  String get spotDetailSelectListsPrompt => 'Kies een lijst';

  @override
  String get spotDetailCreateNewList => 'Nieuwe lijst maken';

  @override
  String get spotDetailListNameLabel => 'Lijstnaam';

  @override
  String get spotDetailListNameHint => 'bijv. Mijn favoriete spots';

  @override
  String get spotDetailListDescriptionLabel => 'Beschrijving';

  @override
  String get spotDetailListDescriptionHint =>
      'Voeg een beschrijving voor deze lijst toe';

  @override
  String get spotDetailVisibilityLabel => 'Zichtbaarheid';

  @override
  String get spotDetailCreateAndAdd => 'Maken en toevoegen';

  @override
  String get spotDetailReportDuplicateTitle => 'Duplicaatspot melden';

  @override
  String get spotDetailReportDuplicateIntro =>
      'Selecteer de spot waarvan dit een duplicaat is.';

  @override
  String get spotDetailEmailInvalid => 'Voer een geldig e-mailadres in.';

  @override
  String get spotDetailEmailRequired => 'Voer een e-mailadres in.';

  @override
  String get spotDetailSubmitReport => 'Melding versturen';

  @override
  String get spotDetailReportThisSpotTitle => 'Deze spot melden';

  @override
  String spotDetailReportIntro(String name) {
    return 'Laat weten wat er mis is met $name. Moderators bekijken je melding binnenkort.';
  }

  @override
  String get spotDetailReportWhatWrong => 'Wat is er aan de hand?';

  @override
  String get spotDetailReportCategoryLabel => 'Kies een categorie';

  @override
  String get spotDetailReportCategoryHint => 'Kies een meldcategorie';

  @override
  String get spotDetailReportDescribeIssue => 'Beschrijf het probleem';

  @override
  String get spotDetailReportDescribeIssueHint =>
      'Vertel wat niet klopt met de werkelijkheid';

  @override
  String get spotDetailReportAdditionalDetails => 'Extra details';

  @override
  String get spotDetailReportAdditionalDetailsHint =>
      'Nog iets dat we moeten weten?';

  @override
  String get spotDetailReportEmailLabel => 'E-mailadres';

  @override
  String get spotDetailReportEmailHelper =>
      'We nemen alleen contact op over deze melding.';

  @override
  String spotDetailReportReachOutAt(String email) {
    return 'We nemen zo nodig contact op via $email.';
  }

  @override
  String get spotDetailReportReachOutAccount =>
      'We nemen zo nodig contact op via het e-mailadres van je account.';

  @override
  String get spotDetailReportCategoryOtherDescribe =>
      'Beschrijf het probleem als je ‘Overig’ kiest.';

  @override
  String get spotDetailReportCategoryRequired => 'Kies een categorie.';

  @override
  String get spotDetailReportSendFailed =>
      'Melding kon niet worden verstuurd. Probeer het opnieuw.';

  @override
  String get spotDetailReportCategoryClosed => 'Spot gesloten of verwijderd';

  @override
  String get spotDetailReportCategoryInaccurate =>
      'Locatie of gegevens lijken onjuist';

  @override
  String get spotDetailReportCategoryUnsafe => 'Onveilige omstandigheden';

  @override
  String get spotDetailReportCategoryNotASpot => 'Geen spot';

  @override
  String get spotDetailReportCategoryOther => 'Overig';

  @override
  String get spotDetailReportCategoryClosedDesc =>
      'De spot is permanent gesloten, gesloopt of verwijderd en is niet meer toegankelijk. Geef hieronder meer details.';

  @override
  String get spotDetailReportCategoryInaccurateDesc =>
      'Iets aan deze spot lijkt niet te kloppen: de pin, naam, beschrijving of het adres kan fout zijn. Gebruik dit als je niet zeker weet wat de juiste informatie is. Beschrijf hieronder wat er mis lijkt. Weet je wat er moet veranderen? Gebruik dan «Bewerking voorstellen» in het spotmenu.';

  @override
  String get spotDetailReportCategoryUnsafeDesc =>
      'De spot is gevaarlijk geworden door constructie, omgeving of andere risico’s. Geef hieronder aan wat onveilig is.';

  @override
  String get spotDetailReportCategoryNotASpotDesc =>
      'Alleen voor objectieve issues zoals spam, ongeldige locaties (bijv. midden op zee), privéwoningen, hele steden of duidelijk ongeldige entries. Voor mening over kwaliteit: gebruik een beoordeling. Leg hieronder uit waarom dit geen spot is.';

  @override
  String get spotDetailReportCategoryOtherDesc =>
      'Elk ander probleem dat hierboven niet past. Beschrijf het in het veld hieronder.';

  @override
  String get spotDetailMarkDuplicateTitle => 'Markeer als duplicaat';

  @override
  String get spotDetailMarkDuplicateBody =>
      'Weet je zeker dat je deze spot als duplicaat wilt markeren? Dit kan later weer ongedaan worden gemaakt.';

  @override
  String get spotDetailMarkDuplicateAddToOriginal =>
      'Kies wat je aan de originele spot wilt toevoegen:';

  @override
  String get spotDetailMarkDuplicatePhotos => 'Foto’s';

  @override
  String get spotDetailMarkDuplicateYoutube => 'YouTube-links';

  @override
  String get spotDetailMarkDuplicateOverwrite =>
      'Kies wat je in de originele spot wilt overschrijven (indien ingesteld):';

  @override
  String get spotDetailMarkDuplicateName => 'Naam';

  @override
  String get spotDetailMarkDuplicateDescription => 'Beschrijving';

  @override
  String get spotDetailMarkDuplicateLocation => 'Locatie';

  @override
  String get spotDetailMarkDuplicateSpotAttributes => 'Spotkenmerken';

  @override
  String get spotDetailConfirm => 'Bevestigen';

  @override
  String get spotDetailPickImagesFailed =>
      'Foto’s kiezen mislukt. Probeer het opnieuw.';

  @override
  String get spotDetailSelectAtLeastOnePhoto => 'Selecteer minstens één foto';

  @override
  String get spotDetailSuggestPhotosTitle => 'Foto’s voorstellen';

  @override
  String get spotDetailSuggestPhotosIntro =>
      'Stel foto’s voor om toe te voegen aan deze spot. Moderators beoordelen ze voordat ze worden toegevoegd.';

  @override
  String get spotDetailSelectPhotos => 'Foto’s selecteren';

  @override
  String get spotDetailPickPhotos => 'Foto’s kiezen';

  @override
  String get spotDetailAdditionalDetailsOptional => 'Extra details (optioneel)';

  @override
  String get spotDetailAdditionalDetailsHint =>
      'Voeg extra informatie over deze foto’s toe…';

  @override
  String get spotDetailSuggestPhotosEmailHelper =>
      'We nemen alleen contact op over dit voorstel.';

  @override
  String get spotDetailSuggestPhotosSubmitFailed =>
      'Fotovoorstel versturen mislukt. Probeer het opnieuw.';

  @override
  String spotDetailSuggestPhotosSubmitError(String error) {
    return 'Fout bij fotovoorstel: $error';
  }

  @override
  String get spotDetailSuggestEditTitle => 'Bewerking voorstellen';

  @override
  String get spotDetailSuggestEditIntro =>
      'Stel wijzigingen voor deze spot voor. Moderators beoordelen je voorstellen.';

  @override
  String get spotDetailSuggestEditSuggestChange =>
      'Stel minstens één wijziging voor.';

  @override
  String get spotDetailSuggestEditSubmitFailed =>
      'Bewerkingsvoorstel versturen mislukt. Probeer het opnieuw.';

  @override
  String spotDetailSuggestEditSubmitError(String error) {
    return 'Fout bij bewerkingsvoorstel: $error';
  }

  @override
  String get spotDetailGeocoding => 'Geocoding…';

  @override
  String get spotDetailChangeLocationPicked => 'Locatie wijzigen (gekozen)';

  @override
  String get spotDetailPickLocationOnMap => 'Andere locatie op kaart kiezen';

  @override
  String get spotDetailFieldTitle => 'Titel';

  @override
  String get spotDetailFieldTitleHint => 'Spotnaam';

  @override
  String get spotDetailFieldDescription => 'Beschrijving';

  @override
  String get spotDetailFieldDescriptionHint => 'Spotbeschrijving';

  @override
  String get spotDetailFieldSpotAttributes => 'Spotkenmerken';

  @override
  String get spotDetailSuggestEditEmailHelper =>
      'We nemen alleen contact op over dit voorstel.';

  @override
  String get spotDetailSuggestEditYoutubeHint =>
      'Stel één of meer YouTube-video\'s voor op deze spot. Voer video-ID\'s of URL\'s in (bijv. dQw4w9WgXcQ of https://www.youtube.com/watch?v=dQw4w9WgXcQ). Sleep om te herschikken.';

  @override
  String get spotDetailMustBeLoggedInToRate =>
      'Je moet ingelogd zijn om spots te beoordelen';

  @override
  String spotDetailRatingSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Beoordeling $count sterren verstuurd!',
      one: 'Beoordeling 1 ster verstuurd!',
    );
    return '$_temp0';
  }

  @override
  String get spotDetailRatingSubmitFailed =>
      'Beoordeling versturen mislukt. Probeer het opnieuw.';

  @override
  String get spotDetailRatingCleared => 'Beoordeling verwijderd';

  @override
  String get spotDetailRatingClearFailed =>
      'Beoordeling verwijderen mislukt. Probeer het opnieuw.';

  @override
  String get spotDetailRatingPublicDisclosure =>
      'Beoordelingen zijn openbaar op deze spot en kunnen in de buurt verschijnen.';

  @override
  String get spotDetailClearRating => 'Beoordeling wissen';

  @override
  String get spotDetailCurrentRatings => 'Wie beoordeelde';

  @override
  String get spotDetailRemoveRaterRating => 'Beoordeling verwijderen';

  @override
  String get spotDetailRemoveRaterRatingTitle =>
      'Deze beoordeling verwijderen?';

  @override
  String spotDetailRemoveRaterRatingMessage(String name, String score) {
    return 'Hiermee verwijder je de beoordeling van $name ($score ★) van deze spot en wordt de gemiddelde beoordeling bijgewerkt. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get spotDetailRemoveRaterRatingConfirm => 'Verwijderen';

  @override
  String get spotDetailRemoveRaterRatingCancel => 'Annuleren';

  @override
  String get communityAdminRemoveCheckIn => 'Check-in verwijderen';

  @override
  String get communityAdminRemoveCheckInTitle => 'Deze check-in verwijderen?';

  @override
  String communityAdminRemoveCheckInMessage(String name) {
    return 'Hiermee verwijder je de check-in van $name van deze spot. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get communityAdminRemoveTrainingPlan => 'Geplande sessie verwijderen';

  @override
  String get communityAdminRemoveTrainingPlanTitle =>
      'Deze geplande sessie verwijderen?';

  @override
  String communityAdminRemoveTrainingPlanMessage(String name) {
    return 'Hiermee verwijder je de geplande sessie van $name van deze spot. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get communityAdminRemoveConfirm => 'Verwijderen';

  @override
  String get communityAdminRemoveCancel => 'Annuleren';

  @override
  String get communityAdminRemoveRecentTrainer =>
      'Recente check-ins verwijderen';

  @override
  String get communityAdminRemoveRecentTrainerTitle =>
      'Recente check-ins verwijderen?';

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
          'Hiermee verwijder je de $count check-ins van $name op deze spot uit de afgelopen $days dagen. Dit kan niet ongedaan worden gemaakt.',
      one:
          'Hiermee verwijder je de check-in van $name op deze spot uit de afgelopen $days dagen. Dit kan niet ongedaan worden gemaakt.',
    );
    return '$_temp0';
  }

  @override
  String communityAdminRemoveRecentTrainerDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins verwijderd',
      one: 'Check-in verwijderd',
    );
    return '$_temp0';
  }

  @override
  String get communityAdminRemoveRecentTrainerNothing =>
      'Geen openbare check-ins meer om te verwijderen';

  @override
  String get eventInterestAdminRemove => 'Van de lijst verwijderen';

  @override
  String get eventInterestAdminRemoveTitle => 'Deze persoon verwijderen?';

  @override
  String eventInterestAdminRemoveMessage(String name, String status) {
    return 'Hiermee verwijder je $name ($status) van de lijst van dit event. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get eventInterestAdminRemoved => 'Van de lijst verwijderd';

  @override
  String get eventInterestAdminRemoveFailed =>
      'Kon niet van de lijst worden verwijderd';

  @override
  String spotDetailRatingSubmitError(String error) {
    return 'Fout bij beoordeling: $error';
  }

  @override
  String get spotDetailNotExternalSource =>
      'Deze spot komt niet van een externe bron.';

  @override
  String get spotDetailMustBeLoggedInCreateNative =>
      'Je moet ingelogd zijn om een native spot aan te maken.';

  @override
  String get spotDetailCreateNativeDialogTitle => 'Native spot aanmaken';

  @override
  String get spotDetailCreateNativeDialogBody =>
      'Hiermee maak je een nieuwe native spot op basis van deze spot en markeer je de huidige spot als duplicaat daarvan. Alle spotgegevens (naam, beschrijving, locatie, foto’s, YouTube-links en kenmerken) worden gekopieerd naar de nieuwe native spot.\n\nLet op: beheerders kunnen spots verwijderen en duplicaatlinks kunnen indien nodig worden verwijderd.';

  @override
  String get spotDetailCreateButton => 'Aanmaken';

  @override
  String get spotDetailUnableCreateNativeNow =>
      'Native spot kan nu niet worden aangemaakt.';

  @override
  String get spotDetailFailedCreateNativeSpot => 'Native spot aanmaken mislukt';

  @override
  String get spotDetailNativeCreatedDuplicateMarked =>
      'Native spot aangemaakt en huidige spot als duplicaat gemarkeerd.';

  @override
  String get spotDetailFailedMarkDuplicateGeneric =>
      'Spot als duplicaat markeren mislukt';

  @override
  String spotDetailErrorCreatingNativeSpot(String error) {
    return 'Fout bij aanmaken native spot: $error';
  }

  @override
  String get spotDetailUnableMarkDuplicateNow =>
      'Deze spot kan nu niet als duplicaat worden gemarkeerd.';

  @override
  String get spotDetailAlreadyMarkedDuplicate =>
      'Deze spot is al als duplicaat gemarkeerd.';

  @override
  String get spotDetailSpotMarkedDuplicateSuccess =>
      'Spot als duplicaat gemarkeerd.';

  @override
  String spotDetailErrorMarkingDuplicateSpot(String error) {
    return 'Fout bij markeren als duplicaat: $error';
  }

  @override
  String get spotDetailModeratorsOnlyHideUnhide =>
      'Alleen moderators kunnen spots verbergen/tonen.';

  @override
  String get spotDetailHideSpotTitle => 'Spot verbergen';

  @override
  String get spotDetailUnhideSpotTitle => 'Spot tonen';

  @override
  String get spotDetailHideSpotMessage =>
      'Hiermee verberg je de spot voor het publiek. Verborgen spots verschijnen niet in zoekresultaten of op de kaart, maar de gegevens blijven bewaard en kunnen later weer zichtbaar worden gemaakt.';

  @override
  String get spotDetailUnhideSpotMessage =>
      'Hiermee zet je de spot weer publiek. Hij verschijnt weer in zoekresultaten en op de kaart.';

  @override
  String get spotDetailActionHide => 'Verbergen';

  @override
  String get spotDetailActionUnhide => 'Tonen';

  @override
  String get spotDetailUnableHideUnhideNow =>
      'Deze spot kan nu niet verborgen/getoond worden.';

  @override
  String get spotDetailSpotHiddenSuccess => 'Spot verborgen.';

  @override
  String get spotDetailSpotUnhiddenSuccess => 'Spot weer zichtbaar.';

  @override
  String get spotDetailFailedHideSpot => 'Spot verbergen mislukt';

  @override
  String get spotDetailFailedUnhideSpot => 'Spot tonen mislukt';

  @override
  String spotDetailErrorHidingSpot(String error) {
    return 'Fout bij verbergen spot: $error';
  }

  @override
  String spotDetailErrorUnhidingSpot(String error) {
    return 'Fout bij tonen spot: $error';
  }

  @override
  String get spotDetailNotMarkedAsDuplicate =>
      'Deze spot is niet als duplicaat gemarkeerd.';

  @override
  String get spotDetailModeratorsOnlyRemoveDuplicateStatus =>
      'Alleen moderators kunnen de duplicaatstatus verwijderen.';

  @override
  String get spotDetailRemoveDuplicateDialogBody =>
      'Hiermee verwijder je de duplicaatstatus van deze spot. De spot wordt niet langer als duplicaat getoond.\n\nWil je doorgaan?';

  @override
  String get spotDetailRemoveButton => 'Verwijderen';

  @override
  String get spotDetailUnableRemoveDuplicateStatusNow =>
      'Duplicaatstatus kan nu niet worden verwijderd.';

  @override
  String get spotDetailDuplicateStatusRemovedSuccess =>
      'Duplicaatstatus verwijderd.';

  @override
  String get spotDetailFailedRemoveDuplicateStatusGeneric =>
      'Duplicaatstatus verwijderen mislukt';

  @override
  String spotDetailErrorRemovingDuplicateStatus(String error) {
    return 'Fout bij verwijderen duplicaatstatus: $error';
  }

  @override
  String get spotDetailCheckingLinkedData => 'Gekoppelde gegevens controleren…';

  @override
  String get spotDetailDeleteSpotDialogTitle => 'Spot verwijderen';

  @override
  String get spotDetailDeleteSpotConfirmMessage =>
      'Weet je zeker dat je deze spot wilt verwijderen? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get spotDetailLinkedDataHeading =>
      'Deze spot heeft gekoppelde gegevens:';

  @override
  String spotDetailLinkedRatingsLine(int count) {
    return '• Beoordelingen: $count';
  }

  @override
  String spotDetailLinkedReportsLine(int count) {
    return '• Open spotmeldingen: $count';
  }

  @override
  String spotDetailLinkedDuplicatesLine(int count) {
    return '• Duplicaatspots: $count';
  }

  @override
  String spotDetailLinkedCheckInsLine(int count) {
    return '• Check-ins: $count';
  }

  @override
  String spotDetailLinkedTrainingPlansLine(int count) {
    return '• Geplande sessies: $count';
  }

  @override
  String spotDetailLinkedSpotListsLine(int count) {
    return '• Spotlijsten: $count';
  }

  @override
  String spotDetailLinkedEventsLine(int count) {
    return '• Evenementen: $count';
  }

  @override
  String spotDetailLinkedVisitedLine(int count) {
    return '• Gemarkeerd als “Ben ik geweest”: $count';
  }

  @override
  String spotDetailLinkedWantToVisitLine(int count) {
    return '• Gemarkeerd als “Wil ik bezoeken”: $count';
  }

  @override
  String get spotDetailResolveLinksBeforeDelete =>
      'Los deze koppelingen op voordat je de spot verwijdert.';

  @override
  String get spotDetailDeleteCheckFailed =>
      'We konden niet controleren wat aan deze spot gekoppeld is, dus je kunt hem nu niet verwijderen. Sluit dit en probeer het opnieuw.';

  @override
  String get spotDetailDeleteReportsHeading => 'Meldingen over deze spot';

  @override
  String get spotDetailDeleteDoneReportsDontBlock =>
      'Meldingen met status Klaar blokkeren het verwijderen niet.';

  @override
  String get spotDetailDeleteReportStatusNew => 'Nieuw';

  @override
  String get spotDetailDeleteReportStatusReviewing => 'In behandeling';

  @override
  String get spotDetailDeleteReportStatusDone => 'Klaar';

  @override
  String get spotDetailDeleteReportCategoryDuplicate => 'Dubbele spot';

  @override
  String get spotDetailDeleteReportCategoryPhotos => 'Fotosuggestie';

  @override
  String get spotDetailDeleteReportCategoryEdit => 'Wijzigingsvoorstel';

  @override
  String spotDetailDeleteReportNamesThisOriginal(String spotName) {
    return 'Meldt $spotName als dubbele van deze spot';
  }

  @override
  String get spotDetailDeleteOpenReportQueue => 'Meldingenwachtrij openen';

  @override
  String get spotDetailSpotDeletedSuccess => 'Spot verwijderd.';

  @override
  String get spotDetailFailedDeleteSpot => 'Spot verwijderen mislukt';

  @override
  String spotDetailErrorDeletingSpot(String error) {
    return 'Fout bij verwijderen spot: $error';
  }

  @override
  String get spotDetailFlagDuplicateDialogTitle => 'Markeer als duplicaat';

  @override
  String get spotDetailFlagDuplicateIntro =>
      'Deze spot lijkt een duplicaat van een andere spot. Selecteer hieronder de originele spot.';

  @override
  String get spotDetailFlagDuplicateWhichQuestion =>
      'Van welke spot is dit een duplicaat?';

  @override
  String get spotDetailDuplicateSearchHint =>
      'Plak spot-URL of voer spot-ID in';

  @override
  String get spotDetailSearch => 'Zoeken';

  @override
  String get spotDetailNearbySpotsWithin50m =>
      'Spots in de buurt (binnen ~50 m)';

  @override
  String get spotDetailFoundSpot => 'Gevonden spot';

  @override
  String spotDetailSpotIdLabel(String id) {
    return 'Spot-ID: $id';
  }

  @override
  String get spotDetailRemoveSelectionTooltip => 'Selectie verwijderen';

  @override
  String get spotDetailImageFailedToLoad => 'Afbeelding laden mislukt';

  @override
  String get spotDetailClose => 'Sluiten';

  @override
  String spotDetailExpandMoreCount(int count) {
    return 'nog $count';
  }

  @override
  String get spotDetailSubmit => 'Versturen';

  @override
  String get spotDetailDuplicateReportSelectRequired =>
      'Selecteer de spot waarvan dit een duplicaat is.';

  @override
  String get spotDetailDuplicateSearchEmpty => 'Voer een spot-ID of URL in';

  @override
  String get spotDetailDuplicateInvalidUrl => 'Ongeldig spot-ID of URL-formaat';

  @override
  String get spotDetailDuplicateCannotSelectSelf =>
      'Een spot kan geen duplicaat van zichzelf zijn';

  @override
  String get spotDetailDuplicateSpotNotFound => 'Spot niet gevonden';

  @override
  String spotDetailDuplicateFailedLoadSpot(String error) {
    return 'Spot laden mislukt: $error';
  }

  @override
  String get sourceDetailsLoadingSource => 'Bron laden...';

  @override
  String get sourceDetailsErrorTitle => 'Fout';

  @override
  String get sourceDetailsNotFound => 'Bron niet gevonden';

  @override
  String get sourceDetailsTotalSpots => 'Totaal aantal spots';

  @override
  String get sourceDetailsFolders => 'Mappen';

  @override
  String get sourceDetailsGoToSource => 'Ga naar bron';

  @override
  String get sourceDetailsAdded => 'Toegevoegd';

  @override
  String get sourceDetailsLastImported => 'Laatst geïmporteerd';

  @override
  String sourceDetailsRelativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur geleden',
      one: '1 uur geleden',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten geleden',
      one: '1 minuut geleden',
    );
    return '$_temp0';
  }

  @override
  String get sourceDetailsRelativeJustNow => 'Zojuist';

  @override
  String get eventSourceDetailsLoadingSource => 'Evenementbron laden...';

  @override
  String get eventSourceDetailsTotalEvents => 'Totaal aantal evenementen';

  @override
  String exploreEventCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count evenementen',
      one: '1 evenement',
    );
    return '$_temp0';
  }

  @override
  String spotTrackingSignInToViewList(String listName) {
    return 'Log in om je $listName-lijst te bekijken';
  }

  @override
  String spotTrackingNoSpotsInList(String listName) {
    return 'Geen spots in $listName';
  }

  @override
  String get spotTrackingAddedEmptyHint =>
      'Spots die je aan de kaart toevoegt, verschijnen hier';

  @override
  String get spotTrackingAddedVisibilityUpdateFailed =>
      'Lijstzichtbaarheid kon niet worden bijgewerkt';

  @override
  String get spotTrackingBuiltInListVisibilityUpdateFailed =>
      'Lijstzichtbaarheid kon niet worden bijgewerkt';

  @override
  String get spotTrackingRatedEmptyHint =>
      'Spots die je beoordeelt, verschijnen hier';

  @override
  String get spotTrackingAddedListPublicVisibilityHelp =>
      'Zichtbaar op je profiel. Je wordt ook als maker op elke spot genoemd.';

  @override
  String get spotTrackingAddedListPrivateVisibilityHelp =>
      'Alleen jij ziet deze lijst. Je wordt nog steeds als maker op elke spot genoemd.';

  @override
  String get spotTrackingRatedListPublicVisibilityHelp =>
      'Zichtbaar op je profiel. Je beoordelingen staan ook op elke spot.';

  @override
  String get spotTrackingRatedListPrivateVisibilityHelp =>
      'Alleen jij ziet deze lijst. Je beoordelingen blijven op elke spot zichtbaar.';

  @override
  String get spotListSaveTooltipSaveList => 'Lijst opslaan';

  @override
  String get spotListSaveTooltipSavedList => 'Lijst opgeslagen';

  @override
  String get spotListSaveSignInTitle => 'Log in om lijsten op te slaan';

  @override
  String get spotListSaveSignInBody =>
      'Sla iemands spotlijst op in je lijsten zodat je die later opnieuw kunt openen.';

  @override
  String get spotListSaveSavedToProfile => 'Lijst opgeslagen in je lijsten';

  @override
  String get spotListSaveCouldNotSaveList => 'Lijst kon niet worden opgeslagen';

  @override
  String get spotListSaveRemovedFromSavedLists =>
      'Verwijderd uit opgeslagen lijsten';

  @override
  String get spotListSaveCouldNotRemoveList =>
      'Lijst kon niet worden verwijderd';

  @override
  String get spotListSaveActionSaveList => 'Lijst opslaan';

  @override
  String get spotListSaveActionRemoveFromSaved => 'Verwijderen uit opgeslagen';

  @override
  String get spotListSaveActionViewSavedLists => 'Opgeslagen lijsten bekijken';

  @override
  String get spotListDetailListNotFoundOrNotAccessible =>
      'Lijst niet gevonden of niet toegankelijk';

  @override
  String get spotListDetailDeleteListTitle => 'Lijst verwijderen';

  @override
  String spotListDetailDeleteListConfirmation(String name) {
    return 'Weet je zeker dat je \"$name\" wilt verwijderen? Deze actie kan niet ongedaan worden gemaakt.';
  }

  @override
  String get spotListDetailDeleteAction => 'Verwijderen';

  @override
  String get spotListDetailListDeleted => 'Lijst verwijderd';

  @override
  String get spotListDetailFailedToDeleteList => 'Lijst verwijderen mislukt';

  @override
  String get spotListDetailNoSpotsInThisList => 'Geen spots in deze lijst';

  @override
  String get spotListDetailEditListTitle => 'Lijst bewerken';

  @override
  String get spotListEditNameLabel => 'Lijstnaam *';

  @override
  String get spotListDetailMoreInfoLinkLabel => 'Meer-infolink';

  @override
  String get spotListDetailMoreInfoLinkHint => 'https://…';

  @override
  String get spotListDetailMoreInfoLinkHelper =>
      'Een pagina elders op het web met meer informatie over deze lijst';

  @override
  String get spotListDetailMoreInfoLinkValidationError =>
      'Meer-infolink moet een geldige URL zijn (http of https), bijvoorbeeld example.com of https://example.com/pagina';

  @override
  String get spotListDetailSave => 'Opslaan';

  @override
  String get spotListDetailListUpdated => 'Lijst bijgewerkt';

  @override
  String get spotListDetailFailedToUpdateList => 'Lijst bijwerken mislukt';

  @override
  String get spotListDetailVisibilityPublicList => 'Openbare lijst';

  @override
  String get spotListDetailVisibilityUnlistedList => 'Niet-vermelde lijst';

  @override
  String get spotListDetailVisibilityPrivateList => 'Privélijst';

  @override
  String get spotListDetailCouldNotOpenProfile =>
      'Profiel kon niet worden geopend';

  @override
  String spotListDetailCreatedPart(String visibility, int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility met $_temp0, aangemaakt $date';
  }

  @override
  String get spotListDetailCreatedBySuffix => ' door ';

  @override
  String spotListDetailLastUpdatedPart(String date) {
    return ', en laatst bijgewerkt $date.';
  }

  @override
  String get spotListDetailMoreInformationOn => 'Meer informatie op ';

  @override
  String get detailExternalLinkCaption => 'Meer informatie';

  @override
  String detailExternalLinkOpenSemantics(String host) {
    return 'Open $host';
  }

  @override
  String get spotListDetailCopiedToClipboard =>
      'Lijst gekopieerd naar klembord!';

  @override
  String spotListDetailCopyFailed(String error) {
    return 'Lijst kopiëren mislukt: $error';
  }

  @override
  String get spotListDetailHighlightListOnMap => 'Lijst markeren op kaart';

  @override
  String get spotListDetailEditListTooltip => 'Lijst bewerken';

  @override
  String get spotListDetailMenuEditList => 'Lijst bewerken';

  @override
  String get spotListDetailMenuManageAccess => 'Toegang beheren';

  @override
  String get spotListsHubSharedWithMe => 'Met mij gedeeld';

  @override
  String spotListsHubSharedPending(String role) {
    return 'Uitnodiging openstaand · $role';
  }

  @override
  String spotListsHubSharedAccepted(String role) {
    return 'Gedeeld · $role';
  }

  @override
  String get spotListAccessTitle => 'Toegang';

  @override
  String get spotListAccessSubtitle =>
      'Nodig mensen uit via gebruikersnaam, gebruikers-id of profiel-URL.';

  @override
  String get spotListAccessInviteeLabel =>
      'Gebruikersnaam, gebruikers-id of profiel-URL';

  @override
  String get spotListAccessInviteeHint =>
      'trainer of https://parkour.spot/user/…';

  @override
  String get spotListAccessInviteeRequired =>
      'Voer een gebruikersnaam, gebruikers-id of profiel-URL in';

  @override
  String get spotListAccessRoleEdit => 'Kan bewerken';

  @override
  String get spotListAccessRoleView => 'Alleen bekijken';

  @override
  String get spotListAccessSendInvite => 'Uitnodiging sturen';

  @override
  String get spotListAccessPeopleTitle => 'Mensen met toegang';

  @override
  String get spotListAccessNobodyYet => 'Nog niemand anders heeft toegang';

  @override
  String get spotListAccessStatusPending => 'Openstaand';

  @override
  String get spotListAccessStatusAccepted => 'Geaccepteerd';

  @override
  String get spotListAccessCancelInvite => 'Uitnodiging annuleren';

  @override
  String get spotListAccessRemoveAccess => 'Toegang verwijderen';

  @override
  String get spotListAccessInviteSent => 'Uitnodiging verstuurd';

  @override
  String get spotListAccessInviteFailed => 'Uitnodiging versturen mislukt';

  @override
  String get spotListAccessUpdateFailed => 'Toegang bijwerken mislukt';

  @override
  String get spotListAccessRemovedMember => 'Toegang verwijderd';

  @override
  String get spotListAccessLeftList => 'Je hebt deze lijst verlaten';

  @override
  String get spotListAccessAccept => 'Accepteren';

  @override
  String get spotListAccessDecline => 'Weigeren';

  @override
  String get spotListAccessLeave => 'Lijst verlaten';

  @override
  String get spotListAccessAccepted => 'Uitnodiging geaccepteerd';

  @override
  String get spotListAccessDeclined => 'Uitnodiging geweigerd';

  @override
  String get spotListAccessNoAccess =>
      'Je hebt geen gedeelde toegang tot deze lijst';

  @override
  String get spotListAccessYourPendingInvite =>
      'Je hebt een openstaande uitnodiging voor deze lijst';

  @override
  String spotListAccessYourAccess(String role) {
    return 'Jouw toegang: $role';
  }

  @override
  String get featuredSpotListsSectionTitle => 'Uitgelichte spotlijsten';

  @override
  String get spotListFeaturedBadge => 'Uitgelichte spotlijst';

  @override
  String get spotListFeaturedBadgeShort => 'Uitgelicht';

  @override
  String spotListSummaryMeta(String visibility, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility met $_temp0';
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
    return '$visibility met $_temp0 door $name';
  }

  @override
  String get spotListFeaturedTooltip =>
      'Uitgelicht door het Parkour·Spot-team zodat de community ze kan ontdekken.';

  @override
  String get spotListFeatureThisList => 'Uitlichten';

  @override
  String get spotListRemoveFromFeatured => 'Niet meer uitlichten';

  @override
  String get spotListFeaturedUpdated => 'Uitgelichte status bijgewerkt';

  @override
  String get spotListFeaturedUpdateFailed =>
      'Uitgelichte status bijwerken mislukt';

  @override
  String get spotListFeaturePublicOnlyHint =>
      'Alleen openbare lijsten kunnen worden uitgelicht';

  @override
  String get spotOnFeaturedListsTitle => 'Op uitgelichte lijsten';

  @override
  String get spotListEditDiscardTitle => 'Wijzigingen verwerpen?';

  @override
  String get spotListEditDiscardMessage =>
      'Je bewerkingen aan deze lijst gaan verloren.';

  @override
  String get spotListEditDiscardAction => 'Verwerpen';

  @override
  String get spotListEditAddSection => 'Sectie toevoegen';

  @override
  String get spotListEditAddSpots => 'Spots toevoegen';

  @override
  String get spotListEditAddSpotsTooltip => 'Spots aan deze sectie toevoegen';

  @override
  String get spotListEditAddSpotsToListTooltip => 'Spots toevoegen';

  @override
  String get spotListEditNoSpotsInList => 'Nog geen spots in deze lijst';

  @override
  String get spotListEditSectionTitleLabel => 'Sectietitel';

  @override
  String get spotListEditSectionTextLabel => 'Sectietekst';

  @override
  String get spotListEditAddSectionTitle => 'Titel toevoegen';

  @override
  String get spotListEditEditSectionTooltip => 'Sectie bewerken';

  @override
  String get spotListEditDoneSectionTooltip => 'Klaar';

  @override
  String get spotListEditNoSpotsInSection => 'Geen spots in deze sectie';

  @override
  String get spotListEditEmptySectionsRemovedOnSave =>
      'Lege secties worden verwijderd als je opslaat';

  @override
  String get spotListEditRemoveSpotTitle => 'Verwijderen uit lijst';

  @override
  String spotListEditRemoveSpotMessage(String name) {
    return '\"$name\" uit deze lijst verwijderen?';
  }

  @override
  String get spotListEditRemoveSpotAction => 'Verwijderen';

  @override
  String get spotListEditRemoveSpotTooltip => 'Verwijderen uit lijst';

  @override
  String get spotListEditAddNoteTooltip => 'Notitie toevoegen';

  @override
  String get spotListEditEditNoteTooltip => 'Notitie bewerken';

  @override
  String get spotListEditNoteLabel => 'Notitie bij deze spot';

  @override
  String get spotListEditRemoveNoteTooltip => 'Notitie verwijderen';

  @override
  String get spotListEditDoneNoteTooltip => 'Klaar';

  @override
  String get spotListEditDeleteSectionTooltip => 'Sectie verwijderen';

  @override
  String get spotListEditDeleteSectionTitle => 'Sectie verwijderen?';

  @override
  String get spotListEditDeleteSectionMessage =>
      'Spots in deze sectie worden uit de lijst verwijderd.';

  @override
  String get spotListEditDragHandleTooltip => 'Sleep om te herschikken';

  @override
  String get spotListEditVisibilityPublic => 'Openbaar';

  @override
  String get spotListEditVisibilityUnlisted => 'Niet vermeld';

  @override
  String get spotListEditVisibilityPrivate => 'Privé';

  @override
  String get spotListEditVisibilityPublicHelp =>
      'Zichtbaar op je profiel en voor iedereen';

  @override
  String get spotListEditVisibilityUnlistedHelp =>
      'Zichtbaar via een directe link, maar verborgen op je profiel';

  @override
  String get spotListEditVisibilityPrivateHelp =>
      'Alleen zichtbaar voor jou en mensen die je uitnodigt';

  @override
  String get spotListDetailMenuDeleteList => 'Lijst verwijderen';

  @override
  String get spotListDetailPageTitle => 'Spotlijst';

  @override
  String get spotListDetailListNotFound => 'Lijst niet gevonden';

  @override
  String spotListDetailMetaDescriptionFallback(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parkourspots',
      one: '1 parkourspot',
    );
    return 'Een samengestelde lijst met $_temp0 op Parkour·Spot';
  }

  @override
  String detailUpcomingEventLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aankomende evenementen',
      one: 'Aankomend evenement',
    );
    return '$_temp0';
  }

  @override
  String detailUpcomingEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere',
      one: '1 ander',
    );
    return '$_temp0';
  }

  @override
  String get detailUpcomingEventsSheetTitle => 'Evenementen';

  @override
  String detailPastEventLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afgelopen evenementen',
      one: 'Afgelopen evenement',
    );
    return '$_temp0';
  }

  @override
  String detailPastEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afgelopen evenementen',
      one: '1 afgelopen evenement',
    );
    return '$_temp0';
  }

  @override
  String get detailLinkedEventHappeningLabel => 'Nu bezig';

  @override
  String get detailLinkedEventPastLabel => 'Afgelopen';

  @override
  String get publicProfilePageTitle => 'Profiel';

  @override
  String get publicProfileShareProfileTooltip => 'Profiel delen';

  @override
  String get publicProfileErrorLoadingProfile => 'Fout bij laden van profiel';

  @override
  String get publicProfilePleaseTryAgainLater => 'Probeer het later opnieuw';

  @override
  String publicProfileMetaDescription(String name, String defaultDescription) {
    return 'Bekijk de parkourspots en lijsten van $name op Parkour·Spot — $defaultDescription';
  }

  @override
  String get publicProfileProfileNotFound => 'Profiel niet gevonden';

  @override
  String get publicProfileNotFoundOrPrivate =>
      'Dit profiel bestaat niet of is privé.';

  @override
  String publicProfileMemberSince(String date) {
    return 'Lid sinds $date';
  }

  @override
  String get publicProfileEditProfileTooltip => 'Profiel bewerken';

  @override
  String get publicProfileSpotTracking => 'Spottracking';

  @override
  String get publicProfileNoSpotsYet => 'Nog geen spots';

  @override
  String get publicProfileAddSpotsFromSpotDetailPages =>
      'Voeg spots toe vanaf spotdetailpagina’s';

  @override
  String get publicProfileBeenTo => 'Geweest';

  @override
  String get publicProfileMyCheckInsSubtitle =>
      'Je geplande sessies en je check-inhistorie';

  @override
  String get myCheckInsSignInPrompt =>
      'Log in om je check-ins en geplande sessies te bekijken';

  @override
  String get myCheckInsLoadMore => 'Meer laden';

  @override
  String get myCheckInsEmptyTitle => 'Nog geen check-ins of geplande sessies';

  @override
  String get myCheckInsEmptyDescription =>
      'Open een spot om in te checken of een sessie te plannen. Tot de door jou ingestelde eindtijd kunnen anderen je op die spot als ‘nu hier’ zien, tenzij je het privé houdt.';

  @override
  String get myCheckInsIntro =>
      'Geplande sessies tonen aankomende tijden die je op spots hebt gepland. Een check-in legt een bezoek vast — wanneer je aankwam en tot wanneer je verwacht te blijven. Openbare items kunnen je op een spot tonen tot je eindtijd; privé-items zijn alleen voor jou zichtbaar.';

  @override
  String get myCheckInsUpcomingPlansTitle => 'Aankomende sessies';

  @override
  String get myCheckInsPastCheckInsTitle => 'Check-ins';

  @override
  String get myCheckInsNoCheckInsYet => 'Nog geen check-ins vastgelegd.';

  @override
  String get myCheckInsCheckInsLoadFailed =>
      'Check-ins konden niet worden geladen.';

  @override
  String get myCheckInsSpotFallback => 'Spot';

  @override
  String get myCheckInsPrivateOnlyYou => 'Privé — alleen jij kunt dit zien';

  @override
  String myCheckInsDurationDaysShort(int count) {
    return '${count}d';
  }

  @override
  String myCheckInsDurationHoursShort(int count) {
    return '${count}u';
  }

  @override
  String myCheckInsDurationMinutesShort(int count) {
    return '${count}m';
  }

  @override
  String get publicProfileYours => 'Jouw spotlijsten';

  @override
  String get publicProfileCreateYourFirstList => 'Maak je eerste lijst';

  @override
  String get publicProfileSaved => 'Opgeslagen spotlijsten';

  @override
  String get publicProfilePublicSpotLists => 'Openbare spotlijsten';

  @override
  String get publicProfilePublicSpotListsEmpty =>
      'Lijsten die je openbaar maakt verschijnen hier voor iedereen die je profiel bekijkt, net als de spots die je toevoegde of beoordeelde als je die wilt delen.';

  @override
  String get publicProfileManageLists => 'Lijsten beheren';

  @override
  String get publicProfileNoSavedListsYet => 'Nog geen opgeslagen lijsten';

  @override
  String get publicProfileSaveListsHint =>
      'Sla lijsten op die je vindt op lijstpagina’s van andere gebruikers';

  @override
  String get publicProfileSavedListsUnavailable =>
      'Je opgeslagen lijsten zijn niet meer beschikbaar of zijn verwijderd.';

  @override
  String get publicProfileListCreatedSuccessfully =>
      'Lijst succesvol aangemaakt';

  @override
  String get publicProfileChangeProfilePicture => 'Profielfoto wijzigen';

  @override
  String get publicProfileChooseFromGallery => 'Kies uit galerij';

  @override
  String get publicProfileTakePhoto => 'Foto maken';

  @override
  String get publicProfileRemovePicture => 'Foto verwijderen';

  @override
  String publicProfileErrorPickingImage(String error) {
    return 'Fout bij kiezen van afbeelding: $error';
  }

  @override
  String publicProfileErrorTakingPhoto(String error) {
    return 'Fout bij maken van foto: $error';
  }

  @override
  String get publicProfileProcessingImage => 'Afbeelding verwerken...';

  @override
  String get publicProfileReadingImage => 'Afbeelding lezen...';

  @override
  String get publicProfileUploading => 'Uploaden...';

  @override
  String get publicProfileFinishing => 'Afronden...';

  @override
  String get publicProfileUpdatingProfile => 'Profiel bijwerken...';

  @override
  String get publicProfileProfilePictureUpdatedSuccessfully =>
      'Profielfoto succesvol bijgewerkt';

  @override
  String get publicProfileFailedToUpdateProfilePicture =>
      'Bijwerken van profielfoto mislukt';

  @override
  String publicProfileErrorUploadingProfilePicture(String error) {
    return 'Fout bij uploaden van profielfoto: $error';
  }

  @override
  String get publicProfileRemoveProfilePicture => 'Profielfoto verwijderen';

  @override
  String get publicProfileRemoveProfilePictureConfirmation =>
      'Weet je zeker dat je je profielfoto wilt verwijderen?';

  @override
  String get publicProfileProfilePictureRemovedSuccessfully =>
      'Profielfoto succesvol verwijderd';

  @override
  String get publicProfileFailedToRemoveProfilePicture =>
      'Verwijderen van profielfoto mislukt';

  @override
  String publicProfileErrorRemovingProfilePicture(String error) {
    return 'Fout bij verwijderen van profielfoto: $error';
  }

  @override
  String get publicProfileProfileCopiedToClipboard =>
      'Profiel gekopieerd naar klembord!';

  @override
  String publicProfileFailedToCopyProfile(String error) {
    return 'Profiel kopiëren mislukt: $error';
  }

  @override
  String get yearReviewPageTitle => 'Jaaroverzicht';

  @override
  String get yearReviewCardLoading => 'De kaart wordt gemaakt…';

  @override
  String get yearReviewAboutTitle =>
      'Een kaart gemaakt door mensen die trainen';

  @override
  String yearReviewAboutBody(String name) {
    return 'Parkour·Spot is een gratis, open kaart van parkourspots over de hele wereld. Elke spot, foto en beoordeling erop komt van mensen zoals $name. Voeg de plekken toe waar jij traint, zodat anderen ze ook vinden.';
  }

  @override
  String get yearReviewAddSpot => 'Voeg een spot toe';

  @override
  String yearReviewOwnCardHint(String year) {
    return 'Voeg vóór 31 december iets toe en je krijgt je eigen $year-kaart.';
  }

  @override
  String get yearReviewIsThisYou => 'Ben jij dit? Log in';

  @override
  String get yearReviewShareStory => 'Delen in je story';

  @override
  String get yearReviewShareSquare => 'Vierkante afbeelding delen';

  @override
  String get yearReviewCopyLink => 'Link kopiëren';

  @override
  String get yearReviewLinkCopied => 'Link gekopieerd';

  @override
  String get yearReviewImageSaved => 'Afbeelding opgeslagen in je downloads';

  @override
  String get yearReviewImageFailed =>
      'De afbeelding kon niet laden. Probeer het zo opnieuw.';

  @override
  String get yearReviewOpenMap => 'Open de kaart';

  @override
  String yearReviewSeeProfile(String name) {
    return 'Bekijk het profiel van $name';
  }

  @override
  String yearReviewSpotsTitle(String year) {
    return 'Spots uit $year';
  }

  @override
  String yearReviewMoreSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En nog $count spots',
      one: 'En nog 1 spot',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewSoFarNote =>
      'Deze cijfers worden bijgewerkt tot 31 december. Voeg voor die tijd een spot toe en hij komt op je kaart.';

  @override
  String get yearReviewNotFoundTitle => 'Geen jaaroverzicht gevonden';

  @override
  String yearReviewNotFoundBody(String year) {
    return 'Dit profiel is privé, of heeft geen bijdragen uit $year.';
  }

  @override
  String get yearReviewLoadError =>
      'Dit jaaroverzicht kon niet laden. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get yearReviewRetry => 'Opnieuw proberen';

  @override
  String get yearReviewKindSpotAdded => 'Toegevoegd';

  @override
  String get yearReviewKindPhotosAdded => 'Foto\'s toegevoegd';

  @override
  String get yearReviewKindSpotImproved => 'Verbeterd';

  @override
  String get yearReviewKindCheckIn => 'Hier getraind';

  @override
  String get yearReviewKindRated => 'Beoordeeld';

  @override
  String yearReviewBannerOwnTitle(String year) {
    return 'Jouw $year op Parkour·Spot';
  }

  @override
  String get yearReviewBannerOwnBody =>
      'Bekijk de spots die je dit jaar vorm gaf en deel ze.';

  @override
  String yearReviewBannerOtherTitle(String name, String year) {
    return 'Het $year van $name op Parkour·Spot';
  }

  @override
  String get yearReviewAboutBodyNoName =>
      'Parkour·Spot is een gratis, open kaart van parkourspots over de hele wereld. Elke spot, foto en beoordeling erop komt van mensen die trainen, zoals wie deze kaart maakte. Voeg de plekken toe waar jij traint, zodat anderen ze ook vinden.';

  @override
  String get yearReviewSeeProfileNoName => 'Bekijk het profiel';

  @override
  String get yearReviewShareThisCard => 'Deel deze kaart';

  @override
  String yearReviewOwnThanks(String year) {
    return 'Bedankt dat je in $year de kaart mee vormgaf';
  }

  @override
  String get yearReviewOwnPrivateTitle => 'Je jaar is privé';

  @override
  String yearReviewOwnPrivateBody(String year) {
    return 'Je profiel is privé, dus je $year heeft geen openbare pagina of kaart. Maak je profiel openbaar in Instellingen om er een te krijgen die je kunt delen.';
  }

  @override
  String get yearReviewOpenSettings => 'Instellingen openen';

  @override
  String yearReviewCardImageLabel(String sentence) {
    return 'Jaaroverzicht: $sentence';
  }

  @override
  String get profileContributionsTitle => 'Bijdragen';

  @override
  String get profileContributionsGroupMap => 'De kaart bouwen';

  @override
  String get profileContributionsGroupPeople => 'Mensen samenbrengen';

  @override
  String get profileContributionsGroupGuide => 'Anderen op weg helpen';

  @override
  String profileContributionsSpotsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots toegevoegd',
      one: 'spot toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsSpotsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots verbeterd',
      one: 'spot verbeterd',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsPhotosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'foto\'s toegevoegd',
      one: 'foto toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'events aangemaakt',
      one: 'event aangemaakt',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'events verbeterd',
      one: 'event verbeterd',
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
      other: 'spots beoordeeld',
      one: 'spot beoordeeld',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lijsten gedeeld',
      one: 'lijst gedeeld',
    );
    return '$_temp0';
  }

  @override
  String get profileContributionsEmptyTitle => 'Hier verschijnen je bijdragen';

  @override
  String get profileContributionsEmptyBody =>
      'Voeg een spot toe, deel een foto of beoordeel een spot waar je traint. Alles wat je toevoegt helpt anderen goede plekken te vinden.';

  @override
  String get profileContributionsEmptyAction => 'Spot toevoegen';

  @override
  String get publicProfileSettingsTitle => 'Profielinstellingen';

  @override
  String get publicProfileEmailLabel => 'E-mail';

  @override
  String get publicProfileEmailNotShownHint =>
      'Je e-mail wordt niet openbaar getoond.';

  @override
  String get publicProfileDisplayNameLabel => 'Weergavenaam';

  @override
  String get publicProfileNoDisplayNameSet => 'Geen weergavenaam ingesteld';

  @override
  String get publicProfileEditAction => 'Bewerken';

  @override
  String get publicProfileDisplayNameHint => 'Voer je naam in';

  @override
  String publicProfileDisplayNameHelper(int max) {
    return 'Hoe je naam aan anderen wordt getoond';
  }

  @override
  String publicProfileDisplayNameMaxLengthError(int max) {
    return 'Weergavenaam mag maximaal 50 tekens bevatten';
  }

  @override
  String get publicProfileDisplayNameUpdated => 'Weergavenaam bijgewerkt';

  @override
  String get publicProfileDisplayNameRemoved => 'Weergavenaam verwijderd';

  @override
  String get publicProfileDisplayNameUpdateFailed =>
      'Bijwerken van weergavenaam mislukt';

  @override
  String get publicProfileSaveAction => 'Opslaan';

  @override
  String get publicProfileUsernameLabel => 'Gebruikersnaam';

  @override
  String get publicProfileNoUsernameSet => 'Geen gebruikersnaam ingesteld';

  @override
  String get publicProfileUsernameHint => 'Voer een gebruikersnaam in';

  @override
  String get publicProfileUsernameHelper =>
      'Uniek en gebruikt in je profiel-URL';

  @override
  String get publicProfileUsernameEmpty => 'Gebruikersnaam mag niet leeg zijn';

  @override
  String get publicProfileUsernameTaken =>
      'Deze gebruikersnaam is al in gebruik';

  @override
  String get publicProfileUsernameUpdated => 'Gebruikersnaam bijgewerkt';

  @override
  String get publicProfileUsernameUpdateFailed =>
      'Bijwerken van gebruikersnaam mislukt';

  @override
  String get publicProfileInstagramLabel => 'Instagram';

  @override
  String get publicProfileNoInstagramSet => 'Geen Instagram ingesteld';

  @override
  String get publicProfileAddAction => 'Toevoegen';

  @override
  String get publicProfileInstagramLinkLabel => 'Instagram-link';

  @override
  String get publicProfileInstagramLinkHint => 'https://instagram.com/jouwnaam';

  @override
  String get publicProfileInstagramLinkHelper =>
      'Volledige URL naar je Instagram-profiel';

  @override
  String get publicProfileInstagramInvalid =>
      'Voer een geldige Instagram-URL in';

  @override
  String get publicProfileInstagramRemoved => 'Instagram-link verwijderd';

  @override
  String get publicProfileInstagramUpdated => 'Instagram-link bijgewerkt';

  @override
  String get publicProfileInstagramUpdateFailed =>
      'Bijwerken van Instagram-link mislukt';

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
  String get publicProfilePrivacyTitle => 'Privacy';

  @override
  String get publicProfilePrivacyPublicLabel => 'Openbaar profiel';

  @override
  String get publicProfilePrivacyPrivateLabel => 'Privéprofiel';

  @override
  String get publicProfilePrivacyPublicDescription =>
      'Iedereen kan je profiel en openbare lijsten bekijken.';

  @override
  String get publicProfilePrivacyPrivateDescription =>
      'Alleen jij kunt je profiel bekijken.';

  @override
  String get publicProfilePrivacyNowPublic => 'Je profiel is nu openbaar';

  @override
  String get publicProfilePrivacyNowPrivate => 'Je profiel is nu privé';

  @override
  String get publicProfileFailedToUpdateProfilePrivacy =>
      'Bijwerken van profielprivacy mislukt';

  @override
  String get eventDetailRouteErrorLoading => 'Fout bij laden van event';

  @override
  String get eventDetailRouteTryAgainLater => 'Probeer het later opnieuw';

  @override
  String get eventDetailRouteNotFound => 'Event niet gevonden';

  @override
  String get eventDetailRouteGoToExplore => 'Naar Ontdekken';

  @override
  String get eventDetailStartsLabel => 'Start';

  @override
  String get eventDetailEndsLabel => 'Eindigt';

  @override
  String get eventDetailLocationLabel => 'Locatie';

  @override
  String get eventDetailOpenInMaps => 'Openen in kaarten';

  @override
  String get eventDetailLinkedSpotsLabel => 'Gekoppelde spots';

  @override
  String get eventDetailNoLinkedSpots => 'Geen gekoppelde spots gevonden.';

  @override
  String get eventDetailLinkedSpotListsLabel => 'Gekoppelde spotlijsten';

  @override
  String get eventDetailNoLinkedSpotLists =>
      'Geen gekoppelde spotlijsten gevonden.';

  @override
  String get eventDetailEventSpotsLabel => 'Spots voor dit evenement';

  @override
  String get eventDetailNoEventSpots =>
      'Spotlijst voor evenement niet gevonden.';

  @override
  String get eventDetailEventSpotListViewAll => 'Spotlijst bekijken';

  @override
  String get eventDetailEventSpotListSeeOnMap => 'Op kaart bekijken';

  @override
  String eventDetailEventSpotListMoreSpots(int count) {
    return '+ $count extra';
  }

  @override
  String get eventDetailEventSpotLocationsLabel => 'Locaties van het evenement';

  @override
  String get eventDetailNoEventSpotLocations => 'Evenementspots niet gevonden.';

  @override
  String get eventDetailEventSpotViewDetails => 'Spot bekijken';

  @override
  String get adminEventEditTitle => 'Evenement bewerken';

  @override
  String get adminEventEditSave => 'Wijzigingen opslaan';

  @override
  String get adminEventExternalSyncWarningTitle => 'Extern kalender-evenement';

  @override
  String get adminEventExternalSyncWarningBody =>
      'De volgende sync kan titel, planning, beschrijving en locatie uit de externe feed overschrijven. Gekoppelde spots en lijsten beheer je hier en worden niet gewist bij sync.';

  @override
  String get adminEventLinkedSpotListsTitle => 'Gekoppelde spotlijsten';

  @override
  String get adminEventAddSpotList => 'Lijst toevoegen';

  @override
  String get adminEventNoLinkedSpotLists => 'Nog geen lijsten geselecteerd';

  @override
  String get adminSpotListSelectionTitle => 'Spotlijst kiezen';

  @override
  String get adminSpotListSelectionInputLabel => 'Lijst-ID of URL';

  @override
  String get adminSpotListSelectionInputHint =>
      'lijst-id of https://parkour.spot/list/…';

  @override
  String get adminSpotListSelectionLookup => 'Zoeken';

  @override
  String get adminSpotListSelectionSelect => 'Selecteren';

  @override
  String get adminSpotListSelectionInvalidInput =>
      'Voer een lijst-ID of /list/…-URL in';

  @override
  String get adminSpotListSelectionNotFound =>
      'Spotlijst niet gevonden of niet toegankelijk';

  @override
  String get adminSpotListSelectionPrivateList =>
      'Privélijsten kunnen niet aan evenementen worden gekoppeld';

  @override
  String get adminSpotListSelectionLoadFailed => 'Kon de spotlijst niet laden';

  @override
  String adminSpotListSelectionFoundSubtitle(String visibility, int count) {
    return '$visibility · $count spots';
  }

  @override
  String get spotListSelectionYourLists => 'Jouw lijsten';

  @override
  String get spotListSelectionLookUpOther => 'Of zoek een andere lijst';

  @override
  String get spotListSelectionAlreadyLinked => 'Deze lijst is al gekoppeld';

  @override
  String get eventDetailAdminEditEvent => 'Evenement bewerken';

  @override
  String get eventDetailMenuEditEventSubtitleNative =>
      'Maak eerst een native evenement';

  @override
  String get eventDetailMenuEditEventSubtitleMod => 'Alleen moderator';

  @override
  String get eventDetailExternalSourceCannotEdit =>
      'Evenementen van externe bronnen kunnen niet worden bewerkt. Maak eerst een native evenement via ‘Markeer als duplicaat’ → ‘Native evenement aanmaken’.';

  @override
  String get eventDetailSourceLabel => 'Bron';

  @override
  String get eventDetailAdminMenuTooltip => 'Beheer';

  @override
  String get eventDetailStaffMenuTooltip => 'Team';

  @override
  String get eventDetailMenuCreateNative => 'Native evenement aanmaken';

  @override
  String get eventDetailMenuCreateNativeSubtitle => 'Kopiëren van externe bron';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleYes =>
      'Foto’s voor dit evenement indienen';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleNo =>
      'Niet beschikbaar voor duplicaten';

  @override
  String get eventDetailMenuSuggestEditSubtitleYes =>
      'Wijzigingen voor dit evenement voorstellen';

  @override
  String get eventDetailMenuSuggestEditSubtitleNo =>
      'Niet beschikbaar voor duplicaten';

  @override
  String get eventDetailMenuSuggestBlockedUnavailable => 'Nu niet beschikbaar';

  @override
  String get eventDetailCreateNativeDialogTitle => 'Native evenement aanmaken';

  @override
  String get eventDetailCreateNativeDialogBody =>
      'Dit maakt een nieuw native evenement op basis van dit evenement en markeert het huidige evenement als duplicaat. Evenementgegevens (titel, beschrijving, schema, locatie, afbeeldingen, website en gekoppelde spots) worden naar het nieuwe native evenement gekopieerd.';

  @override
  String get eventDetailNotExternalSource =>
      'Dit evenement komt niet van een externe bron.';

  @override
  String get eventDetailMustBeLoggedInCreateNative =>
      'Je moet ingelogd zijn om een native evenement aan te maken.';

  @override
  String get eventDetailUnableCreateNativeNow =>
      'Kan nu geen native evenement aanmaken.';

  @override
  String get eventDetailFailedCreateNative =>
      'Native evenement aanmaken mislukt';

  @override
  String get eventDetailNativeCreatedDuplicateMarked =>
      'Native evenement aangemaakt en huidig evenement als duplicaat gemarkeerd.';

  @override
  String get eventDetailMarkDuplicateNativeOnlyHint =>
      'Alleen native evenementen kunnen worden geselecteerd. Gebruik \"Native evenement aanmaken\" in het evenementmenu om een native evenement van een extern evenement te maken.';

  @override
  String eventDetailEventCreatedOnDateBy(String date) {
    return 'Event aangemaakt $date door ';
  }

  @override
  String get eventDetailEventCreatedBy => 'Event aangemaakt door ';

  @override
  String eventDetailEventCreatedOnDate(String date) {
    return 'Event aangemaakt $date';
  }

  @override
  String eventDetailEventImportedOnDateFrom(String date) {
    return 'Event geïmporteerd $date van ';
  }

  @override
  String get eventDetailEventImportedFrom => 'Event geïmporteerd van ';

  @override
  String get eventDetailOriginalEventFallback => 'Bronevent';

  @override
  String get eventDetailDuplicateBannerTitle => 'Dubbele vermelding';

  @override
  String get eventDetailDuplicateBannerBody =>
      'Deze vermelding is als duplicaat gemarkeerd. Open het hoofdevenement voor de canonieke details.';

  @override
  String get eventDetailLinkedDuplicatesHeading => 'Dubbele vermeldingen';

  @override
  String get eventDetailMarkDuplicateStaffOnly =>
      'Alleen teamleden kunnen eventduplicaten beheren.';

  @override
  String get eventDetailMenuHideEvent => 'Event verbergen';

  @override
  String get eventDetailMenuHideEventSubtitle => 'Verbergen voor publiek';

  @override
  String get eventDetailMenuUnhideEvent => 'Event zichtbaar maken';

  @override
  String get eventDetailMenuUnhideEventSubtitle => 'Weer publiek tonen';

  @override
  String get eventDetailHiddenBanner =>
      'Dit event is verborgen voor het publiek. Het bestaat waarschijnlijk niet meer of voldoet niet aan ons beleid. Het verschijnt niet in zoekresultaten of op de kaart.';

  @override
  String get eventDetailModeratorsOnlyHideUnhide =>
      'Alleen moderators kunnen events verbergen of zichtbaar maken.';

  @override
  String get eventDetailHideEventTitle => 'Event verbergen';

  @override
  String get eventDetailUnhideEventTitle => 'Event zichtbaar maken';

  @override
  String get eventDetailHideEventMessage =>
      'Hiermee verberg je het event voor het publiek. Verborgen events verschijnen niet in zoekresultaten of op de kaart, maar de gegevens blijven bewaard en kunnen later weer zichtbaar worden gemaakt.';

  @override
  String get eventDetailUnhideEventMessage =>
      'Het event wordt weer publiek zichtbaar en verschijnt opnieuw in zoekresultaten en op de kaart.';

  @override
  String get eventDetailUnableHideUnhideNow =>
      'Dit event kan nu niet verborgen of zichtbaar worden gemaakt.';

  @override
  String get eventDetailEventHiddenSuccess => 'Event succesvol verborgen.';

  @override
  String get eventDetailEventUnhiddenSuccess =>
      'Event succesvol zichtbaar gemaakt.';

  @override
  String get eventDetailFailedHideEvent => 'Event verbergen mislukt';

  @override
  String get eventDetailFailedUnhideEvent => 'Event zichtbaar maken mislukt';

  @override
  String get eventDetailMarkDuplicatePickNativeTitle =>
      'Als duplicaat van een native event markeren';

  @override
  String get eventDetailMarkDuplicateSearchHint => 'Eventnaam, URL of ID';

  @override
  String get eventDetailMarkDuplicateNotFoundOrInvalid =>
      'Kies een passend event uit de lijst of voer een geldige event-ID of /event/…-link in.';

  @override
  String get eventDetailMarkDuplicateTargetNotNative =>
      'Dat event is geen native parkour.spot-event. Alleen native events kunnen het origineel zijn.';

  @override
  String get eventDetailMarkDuplicateTargetIsDuplicate =>
      'Dat event is al als duplicaat van een ander event gemarkeerd.';

  @override
  String get eventDetailMarkDuplicateUseButton => 'Dit event gebruiken';

  @override
  String get eventDetailMarkDuplicateSuggestionsHeader =>
      'Events in de buurt rond deze data';

  @override
  String get eventDetailMarkDuplicateNoSuggestions =>
      'Geen events in de buurt gevonden binnen een week van de data van dit event.';

  @override
  String get eventDetailDuplicatePickerNativeChip => 'Native';

  @override
  String get eventDetailMarkDuplicateSuggestionNotSelectable =>
      'Kan niet worden geselecteerd. Maak eerst een native event.';

  @override
  String eventDetailMarkDuplicateConfirmBody(String title) {
    return 'Dit event als duplicaat van «$title» markeren?';
  }

  @override
  String get eventDetailMarkDuplicateTitle => 'Markeer als duplicaat';

  @override
  String eventDetailMarkDuplicateBody(String title) {
    return 'Dit event als duplicaat van «$title» markeren? Dit kan later weer ongedaan worden gemaakt.';
  }

  @override
  String get eventDetailMarkDuplicateAddToOriginal =>
      'Kies wat je aan het originele event wilt toevoegen:';

  @override
  String get eventDetailMarkDuplicatePhotos => 'Foto’s';

  @override
  String get eventDetailMarkDuplicateLinkedSpots => 'Gekoppelde spots';

  @override
  String get eventDetailMarkDuplicateOverwrite =>
      'Kies wat je in het originele event wilt overschrijven (indien ingesteld):';

  @override
  String get eventDetailMarkDuplicateEventTitle => 'Titel';

  @override
  String get eventDetailMarkDuplicateDescription => 'Beschrijving';

  @override
  String get eventDetailMarkDuplicateLocation => 'Locatie';

  @override
  String get eventDetailMarkDuplicateSchedule => 'Planning';

  @override
  String get eventDetailMarkDuplicateWebsite => 'Website';

  @override
  String get eventDetailMarkDuplicateParkourScoreIds => 'ParkourScore-ID\'s';

  @override
  String get eventDetailMarkDuplicateSuccess =>
      'Event als duplicaat gemarkeerd.';

  @override
  String get eventDuplicateChangesTitle => 'Duplicaat bijgewerkt';

  @override
  String eventDuplicateChangesBody(String title) {
    return 'Dit duplicaat is gewijzigd nadat het als zodanig is gemarkeerd. Selecteer waarden om naar «$title» te kopiëren. Geselecteerde toepassen kopieert die en negeert alle niet-geselecteerde. Alles negeren wist elke wijziging zonder te kopiëren.';
  }

  @override
  String get eventDuplicateChangesReview => 'Wijzigingen beoordelen';

  @override
  String get eventDuplicateChangesApply => 'Geselecteerde toepassen';

  @override
  String get eventDuplicateChangesDismiss => 'Alles negeren';

  @override
  String get eventDuplicateChangesApplySuccess => 'Origineel event bijgewerkt.';

  @override
  String get eventDuplicateChangesDismissSuccess =>
      'Duplicaatwijzigingen genegeerd.';

  @override
  String get eventDuplicateChangesChip => 'Duplicaat bijgewerkt';

  @override
  String get eventDuplicateChangesQueueTitle => 'Duplicaatupdates';

  @override
  String get eventDuplicateChangesQueueSubtitle =>
      'Beoordeel duplicaten die na koppeling zijn gewijzigd';

  @override
  String get eventDuplicateChangesQueueEmpty =>
      'Geen duplicaatevents met openstaande wijzigingen';

  @override
  String get eventDuplicateChangesBannerTitle => 'Duplicaat bijgewerkt';

  @override
  String get eventDuplicateChangesBannerBody =>
      'Velden zijn gewijzigd nadat dit event als duplicaat is gemarkeerd.';

  @override
  String get eventDuplicateChangesMenuItem => 'Duplicaatwijzigingen beoordelen';

  @override
  String get eventDuplicateChangesMenuSubtitle =>
      'Kopieer geselecteerde velden naar het origineel, of negeer alles';

  @override
  String get eventDuplicateChangesFailed =>
      'Duplicaatwijzigingen bijwerken mislukt';

  @override
  String eventDuplicateChangesPhotosValue(int count) {
    return '$count foto’s';
  }

  @override
  String eventDuplicateChangesParkourScoreIdsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ParkourScore-ID\'s',
      one: '1 ParkourScore-ID',
    );
    return '$_temp0';
  }

  @override
  String eventDuplicateChangesLinkedSpotsValue(int count) {
    return '$count gekoppelde spots';
  }

  @override
  String get eventDuplicateChangesNoValue => '(leeg)';

  @override
  String get spotDuplicateChangesTitle => 'Duplicaat bijgewerkt';

  @override
  String spotDuplicateChangesBody(String name) {
    return 'Dit duplicaat is gewijzigd nadat het als zodanig is gemarkeerd. Selecteer waarden om naar «$name» te kopiëren. Geselecteerde toepassen kopieert die en negeert alle niet-geselecteerde. Alles negeren wist elke wijziging zonder te kopiëren.';
  }

  @override
  String get spotDuplicateChangesReview => 'Wijzigingen beoordelen';

  @override
  String get spotDuplicateChangesApply => 'Geselecteerde toepassen';

  @override
  String get spotDuplicateChangesDismiss => 'Alles negeren';

  @override
  String get spotDuplicateChangesApplySuccess => 'Originele spot bijgewerkt.';

  @override
  String get spotDuplicateChangesDismissSuccess =>
      'Duplicaatwijzigingen genegeerd.';

  @override
  String get spotDuplicateChangesChip => 'Duplicaat bijgewerkt';

  @override
  String get spotDuplicateChangesQueueTitle => 'Duplicaatupdates';

  @override
  String get spotDuplicateChangesQueueSubtitle =>
      'Beoordeel duplicaten die na koppeling zijn gewijzigd';

  @override
  String get spotDuplicateChangesQueueEmpty =>
      'Geen duplicaatspots met openstaande wijzigingen';

  @override
  String get spotDuplicateChangesBannerTitle => 'Duplicaat bijgewerkt';

  @override
  String get spotDuplicateChangesBannerBody =>
      'Velden zijn gewijzigd nadat deze spot als duplicaat is gemarkeerd.';

  @override
  String get spotDuplicateChangesMenuItem => 'Duplicaatwijzigingen beoordelen';

  @override
  String get spotDuplicateChangesMenuSubtitle =>
      'Kopieer geselecteerde velden naar het origineel, of negeer alles';

  @override
  String get spotDuplicateChangesFailed =>
      'Duplicaatwijzigingen bijwerken mislukt';

  @override
  String spotDuplicateChangesPhotosValue(int count) {
    return '$count foto’s';
  }

  @override
  String spotDuplicateChangesYoutubeValue(int count) {
    return '$count YouTube-links';
  }

  @override
  String get spotDuplicateChangesNoValue => '(leeg)';

  @override
  String get duplicateChangesExternal => 'Bijgewerkt op duplicaat';

  @override
  String get duplicateChangesNativeSpot => 'Huidig op origineel';

  @override
  String get duplicateChangesNativeEvent => 'Huidig op origineel';

  @override
  String get duplicateChangesSameAsPrevious => 'Zelfde als vorige op duplicaat';

  @override
  String get duplicateChangesDiffersFromPrevious =>
      'Wijkt af van vorige op duplicaat';

  @override
  String get duplicateChangesPreviousUnavailable =>
      'Vorige duplicaatwaarde niet beschikbaar';

  @override
  String get duplicateChangesNativeSpotUnavailable =>
      'Originele spot niet beschikbaar';

  @override
  String get duplicateChangesNativeEventUnavailable =>
      'Origineel event niet beschikbaar';

  @override
  String get duplicateChangesContentsChanged => 'Inhoud gewijzigd';

  @override
  String get duplicateChangesAddress => 'Adres';

  @override
  String get duplicateChangesCity => 'Stad';

  @override
  String get duplicateChangesCountry => 'Land';

  @override
  String get duplicateChangesCoordinates => 'Coördinaten';

  @override
  String duplicateChangesPlaceSpot(String name) {
    return 'Spot: $name';
  }

  @override
  String duplicateChangesPlaceSpotList(String name) {
    return 'Spotlijst: $name';
  }

  @override
  String duplicateChangesPlaceMap(String location) {
    return 'Kaartlocatie: $location';
  }

  @override
  String get duplicateChangesAccess => 'Toegang';

  @override
  String get duplicateChangesFeatures => 'Kenmerken';

  @override
  String get duplicateChangesFacilities => 'Voorzieningen';

  @override
  String get duplicateChangesGoodFor => 'Geschikt voor';

  @override
  String get duplicateChangesStart => 'Start';

  @override
  String get duplicateChangesEnd => 'Einde';

  @override
  String get duplicateChangesDateOnly => 'Alleen datum';

  @override
  String get duplicateChangesTimeZone => 'Tijdzone';

  @override
  String get duplicateChangesTimeZoneSource => 'Tijdzonebron';

  @override
  String get duplicateChangesYes => 'Ja';

  @override
  String get duplicateChangesNo => 'Nee';

  @override
  String get spotDuplicateChangesOpenSpot => 'Spotpagina openen';

  @override
  String get eventDetailRemoveDuplicateConfirmBody =>
      'Duplicaatstatus van dit event verwijderen? Het wijst dan niet meer naar een ander event als origineel.';

  @override
  String get eventDetailRemoveDuplicateSuccess => 'Duplicaatstatus verwijderd.';

  @override
  String get eventDetailCopiedToClipboard => 'Event gekopieerd naar klembord!';

  @override
  String eventDetailShareFailed(String error) {
    return 'Delen mislukt: $error';
  }

  @override
  String get eventDetailQuickActionSuggestPhoto => 'Foto voorstellen';

  @override
  String get eventDetailQuickActionSuggestEdit => 'Bewerking voorstellen';

  @override
  String get eventDetailUnableSuggestNow =>
      'Er kunnen nu geen wijzigingen voor dit evenement worden voorgesteld.';

  @override
  String get eventDetailCannotSuggestForDuplicate =>
      'Er kunnen geen wijzigingen worden voorgesteld voor duplicaatevenementen.';

  @override
  String get eventDetailCannotSuggestForExternal =>
      'Er kunnen geen wijzigingen worden voorgesteld voor externe evenementen. Maak eerst een native evenement aan.';

  @override
  String get eventDetailThanksPhotoSuggestion =>
      'Bedankt! Je fotovoorstel is ingediend ter beoordeling.';

  @override
  String get eventDetailThanksEditSuggestion =>
      'Bedankt! Je bewerkingsvoorstel is ingediend ter beoordeling.';

  @override
  String get eventDetailMenuFlagDuplicate => 'Markeer als duplicaat';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleYes =>
      'Dit event is een duplicaat';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleNo =>
      'Al gemarkeerd als duplicaat';

  @override
  String get eventDetailFlagDuplicateDialogTitle => 'Markeer als duplicaat';

  @override
  String get eventDetailFlagDuplicateIntro =>
      'Dit event lijkt een duplicaat van een ander. Selecteer hieronder het originele event.';

  @override
  String get eventDetailFlagDuplicateWhichQuestion =>
      'Van welk event is dit een duplicaat?';

  @override
  String get eventDetailFlagDuplicateSuggestionsHeader =>
      'Events in de buurt rond deze data';

  @override
  String get eventDetailThanksDuplicateSuggestion =>
      'Bedankt! Je duplicaatvoorstel is ingediend ter beoordeling.';

  @override
  String get eventDetailUnableFlagDuplicate =>
      'Dit event kan nu niet als duplicaat worden gemarkeerd.';

  @override
  String get eventDetailDuplicateReportSelectRequired =>
      'Selecteer het originele event.';

  @override
  String get eventReportQueueDuplicateSuggestion => 'Duplicaatvoorstel';

  @override
  String get eventReportQueueApproveDuplicate =>
      'Duplicaatkoppeling goedkeuren';

  @override
  String get eventReportQueueOpenOriginalEvent =>
      'Voorgesteld origineel event openen';

  @override
  String get eventDuplicateApprovalExternalOriginalHint =>
      'De gebruiker stelde een event van een externe bron voor. Kies het native parkour.spot-event als canoniek origineel.';

  @override
  String get eventDuplicateApprovalPickNativeTitle =>
      'Kies het native event als canoniek origineel.';

  @override
  String get eventDetailSuggestPhotosTitle => 'Foto’s voorstellen';

  @override
  String get eventDetailSuggestPhotosIntro =>
      'Upload foto’s voor dit evenement. Moderators beoordelen je voorstel.';

  @override
  String get eventDetailSuggestPhotosPickRequired =>
      'Voeg minstens één foto toe.';

  @override
  String get eventDetailSuggestPhotosSubmitFailed =>
      'Fotovoorstel versturen mislukt. Probeer het opnieuw.';

  @override
  String eventDetailSuggestPhotosSubmitError(String error) {
    return 'Fout bij fotovoorstel: $error';
  }

  @override
  String get eventDetailSuggestEditTitle => 'Bewerking voorstellen';

  @override
  String get eventDetailSuggestEditIntro =>
      'Stel updates voor dit evenement voor. Moderators beoordelen je voorstel.';

  @override
  String get eventDetailSuggestEditNoChanges =>
      'Stel minstens één wijziging voor.';

  @override
  String get eventDetailSuggestEditSubmitFailed =>
      'Bewerkingsvoorstel versturen mislukt. Probeer het opnieuw.';

  @override
  String eventDetailSuggestEditSubmitError(String error) {
    return 'Fout bij bewerkingsvoorstel: $error';
  }

  @override
  String get eventSuggestionApprovalTitle => 'Evenementvoorstel beoordelen';

  @override
  String get eventSuggestionCannotApproveExternalTitle =>
      'Voorstel kan niet worden goedgekeurd';

  @override
  String eventSuggestionCannotApproveExternalBody(String sourceName) {
    return 'Het geselecteerde evenement komt uit een externe bron ($sourceName). Voorstellen kunnen alleen worden goedgekeurd voor native evenementen.\n\nOm dit voorstel goed te keuren, maak je eerst een native evenement aan via het evenementmenu.';
  }

  @override
  String get eventSuggestionCannotApproveDuplicateTitle =>
      'Voorstel kan niet worden goedgekeurd';

  @override
  String get eventSuggestionCannotApproveDuplicateBody =>
      'Het geselecteerde evenement is een duplicaat van een ander evenement. Voorstellen kunnen alleen worden goedgekeurd voor het native bronevenement.\n\nSelecteer hieronder het bronevenement.';

  @override
  String get eventSuggestionTargetEventLabel => 'Doel-evenement';

  @override
  String eventSuggestionCurrentEventLabel(String title) {
    return 'Gemeld evenement: $title';
  }

  @override
  String eventSuggestionOriginalEventLabel(String title) {
    return 'Bronevenement: $title';
  }

  @override
  String eventSuggestionReportedEventDuplicateSubtitle(String title) {
    return 'Het gemelde evenement (duplicaat van $title)';
  }

  @override
  String eventSuggestionReportedEventExternalSubtitle(String sourceName) {
    return 'Het gemelde evenement (van $sourceName)';
  }

  @override
  String get eventSuggestionReportedEventSubtitle => 'Het gemelde evenement';

  @override
  String eventSuggestionOriginalEventExternalSubtitle(String sourceName) {
    return 'Het bronevenement (van $sourceName)';
  }

  @override
  String get eventSuggestionOriginalEventRecommendedSubtitle =>
      'Het bronevenement (aanbevolen)';

  @override
  String get eventSuggestionModeratorNotesLabel => 'Opmerking (optioneel)';

  @override
  String get eventSuggestionModeratorNotesHint =>
      'Documenteer waarom je dit voorstel hebt goedgekeurd of afgewezen…';

  @override
  String get eventSuggestionApproveButton => 'Voorstel goedkeuren';

  @override
  String get eventSuggestionApprovalFailed =>
      'Dit evenementvoorstel kon niet worden goedgekeurd.';

  @override
  String eventSuggestionApprovalSuccess(String eventId) {
    return 'Goedgekeurd en toegepast op evenement $eventId.';
  }

  @override
  String get eventSuggestionChangedFieldsTitle => 'Voorgestelde wijzigingen';

  @override
  String get eventSuggestionLocationRemoved => 'Locatie verwijderen';

  @override
  String eventSuggestionLinkedSpotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gekoppelde spots',
      one: '1 gekoppelde spot',
      zero: 'Geen gekoppelde spots',
    );
    return '$_temp0';
  }

  @override
  String get locationReviewCurrentLabel => 'Huidig';

  @override
  String get locationReviewSuggestedLabel => 'Voorgesteld';

  @override
  String get locationSuggestionReviewHint =>
      'Bekijk de voorgestelde locatie op de kaart hieronder.';

  @override
  String get editSpotYoutubeSectionTitle => 'YouTube-links';

  @override
  String get editSpotYoutubeAddTooltip => 'YouTube-link toevoegen';

  @override
  String get editSpotYoutubeHint =>
      'Voer YouTube-video-ID’s of URL’s in (bijv. dQw4w9WgXcQ of https://www.youtube.com/watch?v=dQw4w9WgXcQ). Sleep om te herschikken.';

  @override
  String get editSpotYoutubeEmpty =>
      'Geen YouTube-links toegevoegd. Klik op + om er een toe te voegen.';

  @override
  String editSpotYoutubeLinkLabel(int index) {
    return 'YouTube-link $index';
  }

  @override
  String get editSpotYoutubeLinkHint => 'Voer YouTube-video-ID of URL in';

  @override
  String get editSpotYoutubeRemoveTooltip => 'YouTube-link verwijderen';

  @override
  String get editSpotYoutubeReorderTooltip => 'YouTube-link herschikken';

  @override
  String get editSpotYoutubeThumbnailSemanticLabel => 'YouTube-miniatuur';

  @override
  String get editSuggestionYoutubeEffectHint =>
      'Bij goedkeuring wordt de YouTube-link aan deze spot toegevoegd en de videominiatuur aan de foto’s.';

  @override
  String get editSuggestionYoutubeToAddHeading => 'Video’s om toe te voegen';

  @override
  String get editSuggestionYoutubeExistingHeading => 'Al op deze spot';

  @override
  String get editSuggestionYoutubeOutcomes =>
      'Voegt videolink en spotminiatuur toe';

  @override
  String get editSuggestionYoutubeOpenLink => 'Openen op YouTube';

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
      'Voor wie samen begint en samen eindigt';

  @override
  String get splashSloganLeaveSpotBetter =>
      'Voor wie hun spot beter achterlaat dan ze hem aantroffen';

  @override
  String get splashSloganStrongToBeUseful =>
      'Voor wie sterk is om nuttig te zijn';

  @override
  String get splashSloganTrainToLast => 'Voor wie traint om te blijven';

  @override
  String get splashSloganStrongBodyStrongMind =>
      'Voor wie een sterk lichaam en een sterke geest traint';

  @override
  String get splashSloganObstaclesIntoPaths =>
      'Voor wie obstakels in paden verandert';

  @override
  String get legalPrivacyPolicy => 'Privacybeleid';

  @override
  String get legalPrivacyPolicyLink => 'privacybeleid';

  @override
  String legalSignInNotice(String terms, String policy) {
    return 'Door verder te gaan, ga je akkoord met onze $terms en ons $policy.';
  }

  @override
  String get legalTermsOfUse => 'Gebruiksvoorwaarden';

  @override
  String get legalTermsOfUseLink => 'gebruiksvoorwaarden';

  @override
  String get settingsTermsOfUseSubtitle =>
      'De regels voor het gebruik van Parkour·Spot';

  @override
  String get settingsPrivacyCardTitle => 'Voorwaarden, privacy en je gegevens';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'Wat we verzamelen en wie het kan zien';

  @override
  String get settingsDeleteAccountTitle => 'Account verwijderen';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Je account en gegevens definitief verwijderen';

  @override
  String get parkourScoreCardUpcoming => 'Scores komen live op ParkourScore';

  @override
  String get parkourScoreCardLive => 'Bekijk live scores op ParkourScore';

  @override
  String get parkourScoreCardFinished => 'Bekijk de uitslagen op ParkourScore';

  @override
  String get parkourScoreLiveLabel => 'Live';

  @override
  String parkourScoreCompetitionLabel(int number) {
    return 'Wedstrijd $number';
  }

  @override
  String get supaTakeoverCardUpcoming =>
      'De challenges komen live op SUPA Takeover';

  @override
  String supaTakeoverCardLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bekijk de $count challenges live op SUPA Takeover',
      one: 'Bekijk de challenge live op SUPA Takeover',
      zero: 'Bekijk de challenges live op SUPA Takeover',
    );
    return '$_temp0';
  }

  @override
  String supaTakeoverCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bekijk de $count challenges op SUPA Takeover',
      one: 'Bekijk de challenge op SUPA Takeover',
      zero: 'Bekijk de challenges op SUPA Takeover',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterResolveAction => 'Oplossen';

  @override
  String get eventClusterTitle => 'Duplicaten oplossen';

  @override
  String get eventClusterEditTitle => 'Resultaat bewerken';

  @override
  String get eventClusterUseEdits => 'Deze wijzigingen gebruiken';

  @override
  String get eventClusterCandidatesHeading => 'Hetzelfde event?';

  @override
  String get eventClusterCandidatesHint =>
      'Aangevinkte events worden één event. Waarschijnlijke matches zijn al aangevinkt.';

  @override
  String get eventClusterOtherEventsHeading => 'Andere events rond deze data';

  @override
  String get eventClusterNoCandidates =>
      'Geen andere events rond deze data gevonden. Je kunt het resultaat hieronder nog bewerken.';

  @override
  String get eventClusterThisEvent => 'Dit event';

  @override
  String get eventClusterNativeBadge => 'Native';

  @override
  String get eventClusterHiddenBadge => 'Verborgen';

  @override
  String get eventClusterPastBadge => 'Voorbij';

  @override
  String get eventClusterReasonSameStart => 'Zelfde start';

  @override
  String get eventClusterReasonOverlappingDates => 'Overlappende data';

  @override
  String get eventClusterReasonSameSpot => 'Zelfde spot';

  @override
  String get eventClusterReasonSameList => 'Zelfde spotlijst';

  @override
  String get eventClusterReasonSameWebsite => 'Zelfde website';

  @override
  String get eventClusterReasonSameParkourScore => 'Zelfde ParkourScore-event';

  @override
  String get eventClusterReasonSimilarTitle => 'Vergelijkbare titel';

  @override
  String eventClusterDistanceKm(String distance) {
    return '$distance km verderop';
  }

  @override
  String eventClusterDistanceM(String distance) {
    return '$distance m verderop';
  }

  @override
  String get eventClusterBaseHeading => 'Native event om te houden';

  @override
  String get eventClusterFieldsHeading => 'Kies wat je houdt';

  @override
  String get eventClusterFieldsLocked =>
      'Je hebt het resultaat bewerkt, dus deze keuzes liggen vast. Verwerp je wijzigingen om ze aan te passen.';

  @override
  String eventClusterAllAgree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count gelijk',
      two: 'Beide gelijk',
      one: 'Maar één waarde',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterNoPhotos => 'Geen van deze events heeft foto\'s';

  @override
  String eventClusterPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s',
      one: '1 foto',
      zero: 'Geen foto\'s',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gekoppelde spots',
      one: '1 gekoppelde spot',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpotsNamed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count spots',
      one: 'nog 1 spot',
    );
    return '$name en $_temp0';
  }

  @override
  String eventClusterWhereLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spotlijsten',
      one: '1 spotlijst',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPreviewHeading => 'Resultaat';

  @override
  String get eventClusterEdit => 'Bewerken';

  @override
  String get eventClusterDiscardEdits => 'Wijzigingen verwerpen';

  @override
  String get eventClusterEditedBadge => 'Bewerkt';

  @override
  String eventClusterPlanUpdate(String title) {
    return 'Werkt het native event “$title” bij.';
  }

  @override
  String get eventClusterPlanCreate => 'Maakt een nieuw native event.';

  @override
  String eventClusterPlanDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events worden duplicaten ervan en zijn beoordeeld.',
      one: '1 event wordt een duplicaat ervan en is beoordeeld.',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPlanReviewOnly =>
      'Markeert dit event als beoordeeld. Verder verandert er niets.';

  @override
  String get eventClusterNotifyYes =>
      'Gebruikers in de buurt krijgen een melding.';

  @override
  String get eventClusterNotifyAlready =>
      'Gebruikers in de buurt weten al van dit event, dus geen nieuwe melding.';

  @override
  String get eventClusterNotifyNone =>
      'Geen melding: voorbije en verborgen events worden nooit aangekondigd.';

  @override
  String get eventClusterApplyReviewed => 'Markeren als beoordeeld';

  @override
  String get eventClusterApplyCreate => 'Native event maken';

  @override
  String get eventClusterApplyUpdate => 'Native event bijwerken';

  @override
  String eventClusterApplyMerge(int count) {
    return '$count events samenvoegen';
  }

  @override
  String get eventClusterApplying => 'Opslaan…';

  @override
  String eventClusterDoneCreated(String title) {
    return '“$title” gemaakt';
  }

  @override
  String eventClusterDoneUpdated(String title) {
    return '“$title” bijgewerkt';
  }

  @override
  String eventClusterDoneReviewed(String title) {
    return '“$title” gemarkeerd als beoordeeld';
  }

  @override
  String get eventClusterStale =>
      'Deze events zijn gewijzigd sinds je de pagina opende. Ze zijn opnieuw geladen; controleer je keuzes en probeer het opnieuw.';

  @override
  String get eventClusterLoadError =>
      'Kon dit event niet laden. Ga terug en probeer het opnieuw.';

  @override
  String get deleteAccountDialogTitle => 'Account verwijderen?';

  @override
  String get deleteAccountDialogDeleted =>
      'We verwijderen je profiel, opgeslagen spots en lijsten, check-ins, geplande sessies, instellingen en meldingen.';

  @override
  String get deleteAccountDialogKept =>
      'Spots, foto\'s, events, beoordelingen en openbare lijsten die je hebt toegevoegd blijven op de kaart, zonder je naam.';

  @override
  String get deleteAccountDialogIrreversible =>
      'Dit kan niet ongedaan worden gemaakt.';

  @override
  String get deleteAccountMoreInfo => 'Wat er verwijderd wordt en wat blijft';

  @override
  String get deleteAccountPasswordPrompt =>
      'Vul je wachtwoord in om te bevestigen.';

  @override
  String get deleteAccountPasswordLabel => 'Wachtwoord';

  @override
  String get deleteAccountGooglePrompt =>
      'Ter bevestiging log je nog een keer in met Google.';

  @override
  String get deleteAccountApplePrompt =>
      'Ter bevestiging log je nog een keer in met Apple. We halen Parkour·Spot ook weg uit de apps die ‘Log in met Apple’ gebruiken op je Apple Account.';

  @override
  String get deleteAccountConfirmButton => 'Account verwijderen';

  @override
  String get deleteAccountCancel => 'Annuleren';

  @override
  String get deleteAccountWrongPassword =>
      'Dat wachtwoord klopt niet. Probeer het opnieuw.';

  @override
  String get deleteAccountReauthFailed =>
      'We konden niet bevestigen dat jij het bent. Probeer het opnieuw.';

  @override
  String get deleteAccountAdminError =>
      'Beheerdersaccounts kun je hier niet verwijderen. Vraag eerst een andere beheerder om je beheerdersrol weg te halen.';

  @override
  String get deleteAccountRecentLoginError =>
      'Log uit, log opnieuw in en probeer het nog een keer.';

  @override
  String get deleteAccountFailed =>
      'Je account kon niet worden verwijderd. Probeer het opnieuw.';

  @override
  String get deleteAccountDeleting => 'Je account wordt verwijderd…';

  @override
  String get deleteAccountDone => 'Je account is verwijderd.';

  @override
  String get loginWelcomeBack => 'Welkom terug!';

  @override
  String get loginCreateAccountHeading => 'Maak je account aan';

  @override
  String get loginAccountExistsNotice =>
      'Je hebt al een account met dit e-mailadres. Log hieronder in, of ga verder met Google als je je daarmee hebt aangemeld.';

  @override
  String get loginNewsletterTitle =>
      'Mail me af en toe, zoals mijn jaaroverzicht';

  @override
  String get loginNewsletterSubtitle =>
      'Geen spam. Je kunt dit altijd wijzigen in Instellingen.';

  @override
  String get loginContinueWithApple => 'Doorgaan met Apple';

  @override
  String get loginContinueWithGoogle => 'Doorgaan met Google';

  @override
  String get loginSigningIn => 'Bezig met inloggen…';

  @override
  String get loginOr => 'OF';

  @override
  String get loginDisplayNameLabel => 'Weergavenaam';

  @override
  String get loginDisplayNameRequired => 'Vul je weergavenaam in';

  @override
  String get loginEmailLabel => 'E-mail';

  @override
  String get loginEmailRequired => 'Vul je e-mailadres in';

  @override
  String get loginEmailInvalid => 'Vul een geldig e-mailadres in';

  @override
  String get loginPasswordLabel => 'Wachtwoord';

  @override
  String get loginPasswordRequired => 'Vul je wachtwoord in';

  @override
  String loginPasswordTooShort(int minLength) {
    return 'Het wachtwoord moet minstens $minLength tekens hebben';
  }

  @override
  String get loginPleaseWait => 'Even geduld…';

  @override
  String get loginLogInButton => 'Inloggen';

  @override
  String get loginSignUpButton => 'Account aanmaken';

  @override
  String get loginSwitchToSignUp => 'Nog geen account? Maak er een aan';

  @override
  String get loginSwitchToLogIn => 'Heb je al een account? Log in';

  @override
  String get loginForgotPassword => 'Wachtwoord vergeten?';

  @override
  String get loginResetPasswordTitle => 'Wachtwoord opnieuw instellen';

  @override
  String get loginResetPasswordSent =>
      'Als het adres bestaat, hebben we een e-mail gestuurd om je wachtwoord opnieuw in te stellen.';

  @override
  String get loginResetPasswordFailed =>
      'De e-mail kon niet worden verstuurd. Probeer het opnieuw.';

  @override
  String get loginCancel => 'Annuleren';

  @override
  String get loginSend => 'Versturen';

  @override
  String get loginSuccess => 'Je bent ingelogd!';

  @override
  String get loginGoogleSuccess => 'Ingelogd met Google!';

  @override
  String get loginGoogleFailed =>
      'Inloggen met Google is mislukt. Probeer het opnieuw.';

  @override
  String get loginAppleSuccess => 'Ingelogd met Apple!';

  @override
  String get loginAppleFailed =>
      'Inloggen met Apple is mislukt. Probeer het opnieuw.';

  @override
  String get loginAppleAccountExists =>
      'Er bestaat al een account met dit e-mailadres. Log in plaats daarvan in met Google of met je e-mailadres en wachtwoord.';

  @override
  String get loginNotVerifiedYet =>
      'Nog niet bevestigd. Klik op de link in de e-mail die we je stuurden en probeer het dan opnieuw.';

  @override
  String get loginVerifyTitle => 'Check je inbox';

  @override
  String loginVerifyBody(String email) {
    return 'Klik op de link in de e-mail die we naar $email stuurden om je adres te bevestigen. Kom daarna hier terug.';
  }

  @override
  String get loginVerifyWaiting =>
      'We gaan automatisch verder zodra je hebt bevestigd, of log hieronder in. Geen e-mail? Kijk in je spammap.';

  @override
  String get loginVerifyResend => 'E-mail opnieuw sturen';

  @override
  String loginVerifyResendCountdown(int seconds) {
    return 'E-mail opnieuw sturen ($seconds s)';
  }

  @override
  String get loginVerifyUseDifferentEmail => 'Ander e-mailadres gebruiken';

  @override
  String get loginVerifySuccess => 'E-mail bevestigd. Welkom bij Parkour·Spot!';

  @override
  String get loginVerifyResendNeedsLogin =>
      'Log eerst hieronder in, dan kunnen we een nieuwe link sturen.';

  @override
  String loginVerifyResent(String email) {
    return 'We hebben een nieuwe link naar $email gestuurd.';
  }

  @override
  String get loginVerifyResendFailed =>
      'De e-mail kon niet worden verstuurd. Wacht een paar minuten en probeer het opnieuw.';

  @override
  String get loginErrorWrongCredentials =>
      'E-mailadres of wachtwoord klopt niet.';

  @override
  String get loginErrorInvalidEmail =>
      'Dat e-mailadres lijkt niet te kloppen. Controleer het en probeer het opnieuw.';

  @override
  String get loginErrorWeakPassword => 'Kies een sterker wachtwoord.';

  @override
  String get loginErrorUserDisabled => 'Dit account is uitgeschakeld.';

  @override
  String get loginErrorTooManyRequests =>
      'Te veel pogingen. Wacht een paar minuten en probeer het opnieuw.';

  @override
  String get loginErrorNetwork =>
      'Geen verbinding. Controleer je internet en probeer het opnieuw.';

  @override
  String get loginErrorGeneric => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get loginShowPassword => 'Wachtwoord tonen';

  @override
  String get loginHidePassword => 'Wachtwoord verbergen';

  @override
  String get deleteAccountShowPassword => 'Wachtwoord tonen';

  @override
  String get deleteAccountHidePassword => 'Wachtwoord verbergen';

  @override
  String get draftsTitle => 'Concepten';

  @override
  String get draftsSignInPrompt => 'Log in om je concepten te zien';

  @override
  String get draftsEmptyTitle => 'Geen concepten';

  @override
  String get draftsEmptyDescription =>
      'Nog niet klaar om een spot of evenement in te dienen? Bewaar het als concept en maak het hier later af. Alleen jij ziet je concepten.';

  @override
  String get draftsLoadFailed => 'Je concepten konden niet worden geladen.';

  @override
  String get draftsUntitledEvent => 'Evenement zonder titel';

  @override
  String get draftsUntitledSpot => 'Spot zonder naam';

  @override
  String draftsMissing(String items) {
    return 'Nog nodig: $items';
  }

  @override
  String get draftsMissingTitle => 'titel';

  @override
  String get draftsMissingName => 'naam';

  @override
  String get draftsMissingDate => 'datum';

  @override
  String get draftsMissingLocation => 'locatie';

  @override
  String get draftsMissingPhoto => 'foto';

  @override
  String get draftsReady => 'Klaar om in te dienen';

  @override
  String get draftsDatePassed => 'De datum is voorbij';

  @override
  String draftsCreatedBy(String name) {
    return 'Toegevoegd door $name';
  }

  @override
  String get draftsDeleteTooltip => 'Concept verwijderen';

  @override
  String get draftsDeleteTitle => 'Dit concept verwijderen?';

  @override
  String get draftsDeleteMessage =>
      'De foto\'s worden ook verwijderd. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get draftsDeleteConfirm => 'Verwijderen';

  @override
  String get draftsDeleteFailed =>
      'Het concept kon niet worden verwijderd. Probeer het opnieuw.';

  @override
  String get draftEditTitle => 'Concept bewerken';

  @override
  String get draftNotFound => 'Dit concept bestaat niet meer.';

  @override
  String get draftLoadFailed => 'Het concept kon niet worden geopend.';

  @override
  String get draftSaveButton => 'Concept bewaren';

  @override
  String get draftSaving => 'Concept bewaren…';

  @override
  String get draftSaved => 'Concept bewaard. Alleen jij kunt het zien.';

  @override
  String get draftSavedOffline =>
      'Concept op dit apparaat bewaard. Het synchroniseert zodra je weer online bent.';

  @override
  String get draftSaveFailed =>
      'Het concept kon niet worden bewaard. Probeer het opnieuw.';

  @override
  String get draftPhotosSaveFailed =>
      'Het concept is bewaard, maar niet alle foto\'s. Blijf op deze pagina en probeer het opnieuw.';

  @override
  String get draftLeaveTitle => 'Als concept bewaren?';

  @override
  String get draftLeaveMessage =>
      'Je kunt het later afmaken. Alleen jij ziet je concepten.';

  @override
  String get draftLeaveKeepEditing => 'Verder bewerken';

  @override
  String get draftLeaveDiscard => 'Wijzigingen weggooien';

  @override
  String get addEventDateRequired => 'Kies een datum.';

  @override
  String draftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concepten',
      one: '$count concept',
    );
    return '$_temp0';
  }
}
