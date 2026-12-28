// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get tabExplore => 'Explorar';

  @override
  String get tabAdd => 'Añadir';

  @override
  String get tabAccount => 'Cuenta';

  @override
  String get profileSettingsTitle => 'Ajustes';

  @override
  String get profileSettingsSubtitle => 'Idioma y lugares de tu interés';

  @override
  String get profileSettingsLanguageLabel => 'Idioma';

  @override
  String get profileSettingsLanguageDescription =>
      'Elige un idioma o usa el de tu dispositivo.';

  @override
  String get profileLanguageSystemDefault =>
      'Automático (inglés si no es compatible)';

  @override
  String get profileLoadErrorDefault => 'No se pudo cargar el perfil.';

  @override
  String get profileRefreshPage => 'Actualizar página';

  @override
  String get profileRetry => 'Reintentar';

  @override
  String get profileSignInTitle => 'Inicia sesión para acceder a tu cuenta';

  @override
  String get profileSignInSubtitle =>
      'Inicia sesión para gestionar tus spots y valorar lugares.';

  @override
  String get profileSignInButton => 'Iniciar sesión';

  @override
  String get profileOrDivider => 'O';

  @override
  String get profileCreateAccount => 'Crear una cuenta';

  @override
  String get profileDefaultDisplayName => 'Usuario';

  @override
  String get profileViewEditSubtitle => 'Ver y editar tu perfil';

  @override
  String get accountSpotListsSubtitle =>
      'Quiero visitar, ya visité, spots que añadiste y listas que creas o guardas';

  @override
  String get mySpotsTitle => 'Mis spots';

  @override
  String get myActivitiesTitle => 'Mis actividades';

  @override
  String get accountMyActivitiesSubtitle =>
      'Eventos a los que vas, sesiones planificadas y sincronización con el calendario';

  @override
  String get myActivitiesHubSignInPrompt =>
      'Inicia sesión para ver tus eventos y sesiones';

  @override
  String get mySessionsTitle => 'Mis sesiones';

  @override
  String get myEventsTitle => 'Mis eventos';

  @override
  String get accountMyEventsSubtitle =>
      'Eventos a los que vas o que te interesan';

  @override
  String get eventInterestGoing => 'Voy';

  @override
  String get eventInterestInterested => 'Me interesa';

  @override
  String get eventInterestAttended => 'Asistí';

  @override
  String eventInterestGoingLabel(int count) {
    return 'Voy ($count)';
  }

  @override
  String eventInterestInterestedLabel(int count) {
    return 'Me interesa ($count)';
  }

  @override
  String eventInterestAttendedLabel(int count) {
    return 'Asistí ($count)';
  }

  @override
  String get eventInterestDisclaimer =>
      'No es un registro: las marcas son públicas en este evento.';

  @override
  String get eventInterestDisclaimerPast =>
      'No es un registro: solo quién marcó que asistió o que le interesaba.';

  @override
  String get eventInterestPeopleTitle => 'Quién viene';

  @override
  String get eventInterestPeopleTitlePast => 'Quién estuvo';

  @override
  String eventInterestPeopleSubtitle(int going, int interested) {
    return '$going van · $interested interesados';
  }

  @override
  String eventInterestPeopleSubtitlePast(int going, int interested) {
    return '$going asistieron · $interested interesados';
  }

  @override
  String eventInterestPeopleStripLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas · ver quién viene',
      one: '1 persona · ver quién viene',
    );
    return '$_temp0';
  }

  @override
  String eventInterestPeopleStripLabelPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas · ver quién estuvo',
      one: '1 persona · ver quién estuvo',
    );
    return '$_temp0';
  }

  @override
  String get eventInterestPeopleViewAll => 'Ver todos';

  @override
  String get eventInterestPeopleEmpty => 'Nadie ha marcado interés todavía.';

  @override
  String get eventInterestPeopleLoadError =>
      'No se pudo cargar quién marcó interés.';

  @override
  String get eventInterestUpdateFailed => 'No se pudo actualizar tu interés.';

  @override
  String get myEventsSignInPrompt =>
      'Inicia sesión para ver los eventos a los que vas o que te interesan';

  @override
  String get myEventsEmptyTitle => 'Aún no hay eventos';

  @override
  String get myEventsEmptyDescription =>
      'Abre un evento y toca Voy o Me interesa. Esto no es un registro: solo aparece en el evento y en esta lista.';

  @override
  String get myEventsUpcomingTitle => 'Próximos';

  @override
  String get myEventsPastTitle => 'Pasados';

  @override
  String get myEventsLoadFailed => 'No se pudieron cargar tus eventos.';

  @override
  String get myEventsCalendarTitle => 'Añadir a tu calendario';

  @override
  String get myEventsCalendarDescription =>
      'Suscríbete con un enlace privado. Tus eventos a los que vas o te interesan, los check-ins y las sesiones planificadas se mantienen actualizados en tu app de calendario.';

  @override
  String get myEventsCalendarOpenMac => 'Añadir a Apple Calendar';

  @override
  String get myEventsCalendarOpenGoogle => 'Añadir a Google Calendar';

  @override
  String get myEventsCalendarOpenOutlook => 'Añadir a Outlook';

  @override
  String get myEventsCalendarCopyUrl => 'Copiar URL';

  @override
  String get myEventsCalendarMacUnavailable =>
      'Añadir al calendario de Apple funciona en un Mac o iPhone. Usa aquí Google Calendar, Outlook o Copiar URL.';

  @override
  String get myEventsCalendarRegenerate => 'Regenerar enlace…';

  @override
  String get myEventsCalendarCopied => 'Enlace del calendario copiado';

  @override
  String get myEventsCalendarFailed =>
      'No se pudo obtener tu enlace del calendario. Inténtalo de nuevo.';

  @override
  String get myEventsCalendarRegenerateTitle =>
      '¿Regenerar el enlace del calendario?';

  @override
  String get myEventsCalendarRegenerateBody =>
      'Tu enlace anterior dejará de funcionar. Los calendarios ya suscritos dejarán de actualizarse hasta que añadas el nuevo enlace.';

  @override
  String get myEventsCalendarRegenerateConfirm => 'Regenerar enlace';

  @override
  String get spotListsHubSignInPrompt =>
      'Inicia sesión para ver y gestionar tus listas';

  @override
  String get spotListsHubCouldNotLoad =>
      'No se pudieron cargar las listas. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get spotListsHubAddedByYou => 'Añadidos por ti';

  @override
  String publicProfileAddedByUser(String name) {
    return 'Añadidos por $name';
  }

  @override
  String get spotListsHubRatedByYou => 'Valorados por ti';

  @override
  String publicProfileRatedByUser(String name) {
    return 'Valorados por $name';
  }

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationPushOpen => 'Abrir';

  @override
  String get notificationsSubtitle =>
      'Spots nuevos cerca, sesiones planificadas, check-ins y otras novedades para ti';

  @override
  String get notificationsEmptyTitle => 'Por aquí está tranquilo';

  @override
  String get notificationsEmptyBody =>
      'Cuando alguien añada un spot cerca, planee una sesión donde entrenas o haga check-in cerca, lo verás aquí.';

  @override
  String get notificationsLoadError =>
      'No pudimos cargar tus notificaciones. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get notificationsRetry => 'Reintentar';

  @override
  String get notificationsOpenFailedSnackbar =>
      'No se pudo abrir esta notificación. Inténtalo más tarde.';

  @override
  String get notificationsMarkAllRead => 'Marcar todas como leídas';

  @override
  String get notificationsMarkAllReadFailed =>
      'No se pudieron marcar todas como leídas. Inténtalo de nuevo.';

  @override
  String get notificationsMarkAsReadFailed =>
      'No se pudo marcar como leída. Inténtalo de nuevo.';

  @override
  String get notificationsMarkAsUnreadFailed =>
      'No se pudo marcar como no leída. Inténtalo de nuevo.';

  @override
  String get notificationsMarkAsUnreadHint =>
      'Mantén pulsado para marcar como no leída';

  @override
  String get notificationsMarkAsReadHint =>
      'Mantén pulsado para marcar como leída';

  @override
  String get notificationsShowAll => 'Mostrar todas';

  @override
  String get notificationsUnreadOnly => 'Solo no leídas';

  @override
  String get notificationsEmptyFilteredTitle => 'Estás al día';

  @override
  String get notificationsEmptyFilteredBody =>
      'No hay notificaciones sin leer ahora mismo.';

  @override
  String get notificationsPushPromptEmptyHelper =>
      'Entérate de spots y check-ins cercanos aunque no estés en la app.';

  @override
  String get notificationsPushPromptListTitle =>
      'Recibe alertas en este navegador';

  @override
  String get notificationsPushPromptListTitleDevice =>
      'Recibe alertas en este dispositivo';

  @override
  String get notificationsPushPromptListBody =>
      'Entérate de la actividad cercana aunque no estés en la app.';

  @override
  String get notificationsPushPromptTurnOnEmpty =>
      'Activar alertas en este navegador';

  @override
  String get notificationsPushPromptTurnOnEmptyDevice =>
      'Activar alertas en este dispositivo';

  @override
  String get notificationsPushPromptTurnOn => 'Activar';

  @override
  String get notificationsPushPromptNotNow => 'Ahora no';

  @override
  String get notificationsPushPromptBlockedTitle =>
      'Las notificaciones push están bloqueadas en este navegador';

  @override
  String get notificationsPushPromptBlockedTitleDevice =>
      'Las notificaciones push están bloqueadas en este dispositivo';

  @override
  String get notificationsPushPromptBlockedBody =>
      'Permite las notificaciones de Parkour·Spot en la configuración del navegador para recibir alertas cuando no estés en la app.';

  @override
  String get notificationsPushPromptBlockedBodyDevice =>
      'Permite las notificaciones de Parkour·Spot en los ajustes del dispositivo para recibir alertas cuando no estés en la app.';

  @override
  String get notificationsPushPromptEnabledSnackbar =>
      'Las alertas están activadas en este navegador.';

  @override
  String get notificationsPushPromptEnabledSnackbarDevice =>
      'Las alertas están activadas en este dispositivo.';

  @override
  String get notificationsTimeUnknown => 'Recientemente';

  @override
  String notificationsOpenSemantic(String title) {
    return 'Abrir notificación: $title';
  }

  @override
  String get notificationsActorSomeone => 'Alguien';

  @override
  String get notificationsSpotUntitled => 'Spot sin título';

  @override
  String get notificationsEventUntitled => 'Evento sin título';

  @override
  String get notificationsListUntitled => 'Lista sin título';

  @override
  String notificationSpotListInviteTitle(String actorName, String listName) {
    return '$actorName te invitó a $listName';
  }

  @override
  String get notificationSpotListInviteBody =>
      'Acepta para obtener acceso, o rechaza para descartar la invitación.';

  @override
  String get notificationSpotListInviteBodyAccepted =>
      'Aceptaste esta invitación. Toca para abrir la lista.';

  @override
  String get notificationSpotListInviteBodyDeclined =>
      'Rechazaste esta invitación.';

  @override
  String get notificationSpotListInviteBodyRevoked =>
      'Esta invitación ya no está disponible.';

  @override
  String get notificationSpotListInviteStatusAccepted => 'Aceptada';

  @override
  String get notificationSpotListInviteStatusDeclined => 'Rechazada';

  @override
  String get notificationSpotListInviteStatusClosed => 'Cerrada';

  @override
  String notificationSpotListInviteAcceptedTitle(String actorName) {
    return '$actorName aceptó tu invitación';
  }

  @override
  String notificationSpotListInviteAcceptedBody(String listName) {
    return 'Ya pueden acceder a $listName.';
  }

  @override
  String notificationNearbyNewSpotTitle(String spotName) {
    return 'Nuevo spot cerca: $spotName';
  }

  @override
  String notificationNearbyNewSpotBody(String actorName) {
    return '$actorName ha añadido un nuevo spot de parkour cerca de uno de tus lugares guardados.';
  }

  @override
  String notificationNearbyCheckInTitle(String actorName, String spotName) {
    return '$actorName está entrenando ahora en $spotName';
  }

  @override
  String get notificationNearbyCheckInBody =>
      'Acaba de hacer check-in en este spot.';

  @override
  String notificationNearbyTrainingPlanTitle(
    String actorName,
    String spotName,
  ) {
    return '$actorName ha planeado una sesión en $spotName';
  }

  @override
  String get notificationNearbyTrainingPlanBody =>
      'Han compartido una sesión planificada pública cerca de uno de tus lugares guardados.';

  @override
  String notificationTrainingPlanCheckInReminderTitle(String spotName) {
    return 'Hora de hacer check-in en $spotName';
  }

  @override
  String get notificationTrainingPlanCheckInReminderBody =>
      'Tu sesión planificada ya ha empezado. Toca para hacer check-in.';

  @override
  String notificationNearbyNewEventTitle(String eventName) {
    return 'Evento nuevo cerca: $eventName';
  }

  @override
  String get notificationNearbyNewEventBody =>
      'Se añadió un evento cerca de uno de tus lugares guardados.';

  @override
  String get profileModeratorSectionTitle => 'Moderador';

  @override
  String get profileModeratorToolsTitle => 'Herramientas de moderación';

  @override
  String get profileModeratorToolsSubtitle =>
      'Revisar y resolver informes de spots';

  @override
  String get profileAdminSectionTitle => 'Administrador';

  @override
  String get profileAdminToolsTitle => 'Herramientas de administración';

  @override
  String get profileAdminToolsSubtitle =>
      'Gestionar fuentes y tareas administrativas';

  @override
  String get profileSignOut => 'Cerrar sesión';

  @override
  String get profileSignOutMessage => '¿Seguro que quieres cerrar sesión?';

  @override
  String get profileCancel => 'Cancelar';

  @override
  String get profileLocationAlertsTitle => 'Alertas de ubicación';

  @override
  String get profileNotificationSettingsTitle =>
      'Configuración de notificaciones';

  @override
  String get profileNotificationSettingsThisDeviceGroupTitle =>
      'Este dispositivo';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelper =>
      'Las alertas se quedan en este navegador. Los demás dispositivos con sesión iniciada conservan su propia configuración.';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelperDevice =>
      'Las alertas se quedan en este dispositivo. Los demás dispositivos con sesión iniciada conservan su propia configuración.';

  @override
  String get profileNotificationSettingsEveryDeviceGroupTitle =>
      'En todos los dispositivos';

  @override
  String get profileNotificationSettingsEveryDeviceGroupHelper =>
      'Estas se aplican donde hayas iniciado sesión.';

  @override
  String get profilePushNotificationsThisDeviceTitle => 'Notificaciones push';

  @override
  String get profilePushNotificationsUnsupported =>
      'Las notificaciones push no son compatibles con este navegador.';

  @override
  String get profilePushNotificationsUnsupportedDevice =>
      'Las notificaciones push no son compatibles con este dispositivo.';

  @override
  String get profilePushNotificationsLoading =>
      'Comprobando el estado de las notificaciones push en este dispositivo…';

  @override
  String get profilePushNotificationsPermissionDenied =>
      'El permiso push está bloqueado en la configuración del navegador para este sitio.';

  @override
  String get profilePushNotificationsPermissionDeniedDevice =>
      'El permiso push está bloqueado en los ajustes del dispositivo para esta app.';

  @override
  String get profilePushNotificationsPermissionNotDetermined =>
      'Actívalo para solicitar permiso y suscribir este navegador.';

  @override
  String get profilePushNotificationsPermissionNotDeterminedDevice =>
      'Actívalo para solicitar permiso y suscribir este dispositivo.';

  @override
  String get profilePushNotificationsEnabled =>
      'Este navegador está suscrito y puede recibir alertas push.';

  @override
  String get profilePushNotificationsEnabledDevice =>
      'Este dispositivo está suscrito y puede recibir alertas push.';

  @override
  String get profilePushNotificationsPermissionGrantedButOff =>
      'El permiso está concedido, pero este navegador no está suscrito actualmente.';

  @override
  String get profilePushNotificationsPermissionGrantedButOffDevice =>
      'El permiso está concedido, pero este dispositivo no está suscrito actualmente.';

  @override
  String get profilePushNotificationsUnknown =>
      'El estado push no está disponible ahora. Inténtalo de nuevo en breve.';

  @override
  String get profilePushNotificationsError =>
      'No pudimos actualizar las notificaciones push en este navegador. Inténtalo de nuevo.';

  @override
  String get profilePushNotificationsErrorDevice =>
      'No pudimos actualizar las notificaciones push en este dispositivo. Inténtalo de nuevo.';

  @override
  String get profilePushNotificationsDisableTitle =>
      '¿Desactivar las notificaciones push?';

  @override
  String get profilePushNotificationsDisableMessage =>
      'Dejarás de recibir banners en este navegador. Las notificaciones en la app seguirán apareciendo.';

  @override
  String get profilePushNotificationsDisableMessageDevice =>
      'Dejarás de recibir banners en este dispositivo. Las notificaciones en la app seguirán apareciendo.';

  @override
  String get profilePushNotificationsDisableConfirm => 'Desactivar';

  @override
  String get profileLocationAlertsDescription =>
      'Controla qué ubicaciones se usan para alertas cercanas, como check-ins, spots nuevos, sesiones planificadas y eventos.';

  @override
  String get profileLocationAlertsShareLastKnownTitle =>
      'Última ubicación conocida';

  @override
  String get profileLocationAlertsShareLastKnownSubtitle =>
      'Si está activado, esta ubicación se guarda en la nube para las alertas cercanas.';

  @override
  String get profileLocationAlertsShareLastKnownOnSubtitle =>
      'Desactívalo para dejar de guardar esta ubicación.';

  @override
  String profileLocationAlertsLastKnownActiveSubtitle(String details) {
    return '$details. Desactívalo para dejar de guardar esta ubicación.';
  }

  @override
  String get profileLocationAlertsLastKnownLabel => 'Última ubicación conocida';

  @override
  String get profileLocationAlertsNotifyNewSpotsTitle =>
      'Avisarme sobre spots nuevos cerca';

  @override
  String get profileLocationAlertsNotifyNewSpotsSubtitle =>
      'Recibe una notificación cuando alguien añade un spot dentro del radio de alerta de un lugar guardado activo o de tu última ubicación conocida.';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsTitle =>
      'Avisarme sobre check-ins cercanos';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsSubtitle =>
      'Recibe una notificación cuando alguien haga check-in en un spot dentro del radio de alerta de un lugar guardado activo o de tu última ubicación conocida.';

  @override
  String get profileLocationAlertsNotifyTrainingPlansTitle =>
      'Avisarme sobre sesiones planificadas cerca';

  @override
  String get profileLocationAlertsNotifyTrainingPlansSubtitle =>
      'Recibe una notificación cuando alguien comparta una sesión planificada pública en un spot dentro del radio de alerta de un lugar guardado activo o de tu última ubicación conocida.';

  @override
  String get profileLocationAlertsNotifyEventsTitle =>
      'Avisarme sobre eventos cercanos';

  @override
  String get profileLocationAlertsNotifyEventsSubtitle =>
      'Recibe una notificación cuando se añada un evento dentro del radio de alerta de un lugar guardado activo o de tu última ubicación conocida.';

  @override
  String get profileTrainingPlanCheckInReminderTitle =>
      'Recordarme hacer check-in en las sesiones planificadas';

  @override
  String get profileTrainingPlanCheckInReminderSubtitle =>
      'Recibe un recordatorio cuando tu sesión planificada haya empezado y aún no hayas hecho check-in en ese spot.';

  @override
  String get profileNotificationSettingsEmailGroupTitle => 'Correo';

  @override
  String profileNotificationSettingsEmailGroupHelper(String email) {
    return 'Se envía a $email.';
  }

  @override
  String get profileEmailNewsletterTitle => 'Correos informativos';

  @override
  String get profileEmailNewsletterSubtitle =>
      'De vez en cuando, como tu resumen del año. Sin spam, y puedes dejarlos cuando quieras.';

  @override
  String get profileLocationAlertsSavedLocationsTitle =>
      'Mis lugares de interés';

  @override
  String get profileLocationAlertsAddLocationButton => 'Añadir';

  @override
  String get profileLocationAlertsNoLocationsEnabledWarning =>
      'No recibirás notificaciones basadas en la ubicación hasta que actives la última ubicación conocida o al menos un lugar guardado.';

  @override
  String get profileLocationAlertsEmptyState =>
      'Aún no hay lugares guardados. Añade sitios como Casa o Trabajo.';

  @override
  String get profileLocationAlertsDefaultLabel => 'Lugar guardado';

  @override
  String get profileLocationAlertsDisableTooltip => 'Desactivar';

  @override
  String get profileLocationAlertsEnableTooltip => 'Activar';

  @override
  String get profileLocationAlertsEditTooltip => 'Editar';

  @override
  String get profileLocationAlertsDeleteTooltip => 'Eliminar';

  @override
  String get profileLocationAlertsDeleteTitle => '¿Eliminar lugar guardado?';

  @override
  String profileLocationAlertsDeleteMessage(String label) {
    return '¿Seguro que quieres eliminar $label?';
  }

  @override
  String get profileLocationAlertsDeleteConfirmButton => 'Eliminar';

  @override
  String get profileLocationAlertsDialogAddTitle => 'Añadir lugar';

  @override
  String get profileLocationAlertsDialogEditTitle => 'Editar lugar';

  @override
  String get profileLocationAlertsDialogEditLastKnownTitle =>
      'Editar última ubicación conocida';

  @override
  String get profileLocationAlertsLabelFieldLabel => 'Etiqueta';

  @override
  String get profileLocationAlertsLabelFieldPlaceholder => 'Casa';

  @override
  String get profileLocationAlertsEnabledLabel => 'Activado';

  @override
  String get profileLocationAlertsRadiusFieldLabel => 'Radio de alerta';

  @override
  String profileLocationAlertsRadiusOption(int km) {
    return '$km km';
  }

  @override
  String get profileLocationAlertsLabelRequired => 'Introduce una etiqueta';

  @override
  String get profileLocationAlertsLocationRequired =>
      'Elige una ubicación en el mapa';

  @override
  String get profileLocationAlertsSaveButton => 'Guardar';

  @override
  String get profileAboutIntro =>
      'Parkour·Spot es una aplicación comunitaria para descubrir y compartir spots de parkour y freerunning en todo el mundo. Queremos que sea fácil encontrar buenos lugares para entrenar.';

  @override
  String get profileAboutSite => 'Más sobre Parkour·Spot';

  @override
  String get profileCouldNotOpenLink => 'No se pudo abrir el enlace';

  @override
  String get profileViewSourceCode => 'Ver código fuente';

  @override
  String get profileContactUs => 'Contacto';

  @override
  String get entityNotFoundShrineRip => 'RIP';

  @override
  String get entityNotFoundShrineName => 'Vauxhall Maze';

  @override
  String get entityNotFoundShrineMeta => 'Londres · demolido en 2015';

  @override
  String get entityNotFoundShrineAlt =>
      'Cornisas y muros de hormigón del antiguo spot Vauxhall Maze en Londres, demolido en 2015.';

  @override
  String get entityNotFoundLede =>
      'Ese enlace no está en Parkour·Spot—o nunca lo estuvo. Sigue explorando desde aquí.';

  @override
  String get entityNotFoundContactPrefix => 'Si esto parece un error, ';

  @override
  String get entityNotFoundContactLink => 'contáctanos';

  @override
  String get entityNotFoundEventShrineRip => 'RIP';

  @override
  String get entityNotFoundEventShrineName => '4 The Love of Movement';

  @override
  String get entityNotFoundEventShrineMeta => '4TLOM · última edición 2023';

  @override
  String get entityNotFoundEventShrineAlt =>
      'Miniatura de 4 The Love of Movement, un evento de parkour organizado por última vez en 2023.';

  @override
  String get profileReportIssue => 'Informar de un problema';

  @override
  String get profileInstallBannerTitle => 'Instala la app Parkour·Spot';

  @override
  String get profileInstallBannerSubtitle => 'Obtén la experiencia completa';

  @override
  String get profileInstallDialogTitle => 'Instalar Parkour·Spot';

  @override
  String profileInstallIntro(String device, String browser) {
    return 'Para instalar Parkour·Spot en tu $device, abre esta página en $browser y sigue estos pasos:';
  }

  @override
  String get profileInstallDeviceIphone => 'iPhone';

  @override
  String get profileInstallDeviceAndroid => 'dispositivo Android';

  @override
  String get profileInstallIosStep1 =>
      'Toca el botón Compartir en la parte inferior de la pantalla';

  @override
  String get profileInstallIosStep2 =>
      'Desplázate y toca «Añadir a la pantalla de inicio»';

  @override
  String get profileInstallIosStep3 =>
      'Toca «Añadir» en la esquina superior derecha';

  @override
  String get profileInstallIosStep4 =>
      '¡La app aparecerá en tu pantalla de inicio!';

  @override
  String get profileInstallAndroidStep1 =>
      'Toca el menú Más (⋯) arriba a la derecha';

  @override
  String get profileInstallAndroidStep2 =>
      'Toca «Añadir a la pantalla de inicio»';

  @override
  String get profileInstallAndroidStep3 => 'Toca «Instalar aplicación»';

  @override
  String get profileInstallAndroidStep4 =>
      '¡La app aparecerá en tu pantalla de inicio!';

  @override
  String get profileInstallGotIt => 'Entendido';

  @override
  String get exploreMetaDefaultTitle => 'Parkour·Spot';

  @override
  String get exploreMetaDefaultDescription =>
      'Descubre, mapea y comparte los mejores spots de parkour en todo el mundo con fotos de la comunidad, valoraciones y consejos locales para tu próximo entrenamiento.';

  @override
  String exploreMetaTitleCityCountry(String city, String country) {
    return 'Mejores spots de parkour en $city, $country';
  }

  @override
  String exploreMetaDescriptionCityCountry(String city, String country) {
    return 'Descubre los mejores spots de parkour en $city, $country. Encuentra lugares para entrenar, comparte tus favoritos y conecta con la comunidad.';
  }

  @override
  String exploreMetaTitleCountry(String country) {
    return 'Mejores spots de parkour en $country';
  }

  @override
  String exploreMetaDescriptionCountry(String country) {
    return 'Descubre los mejores spots de parkour en $country. Encuentra lugares para entrenar, comparte tus favoritos y conecta con la comunidad.';
  }

  @override
  String get exploreAddSpotTitle => 'Añadir nuevo spot';

  @override
  String get exploreAddSpotSubtitle =>
      'Comparte tus spots de parkour favoritos con la comunidad';

  @override
  String get exploreSignInToAddSpot =>
      'Inicia sesión para añadir spots y eventos';

  @override
  String get exploreSignInToAddSubtitle =>
      'Contribuye con nuevos spots o envía propuestas de eventos para revisión de moderadores.';

  @override
  String get addHubHeading => '¿Qué quieres añadir?';

  @override
  String get addHubSubtitle =>
      'Comparte lo que sabes en el mapa de la comunidad.';

  @override
  String get addHubSpotTitle => 'Añadir nuevo spot';

  @override
  String get addHubSpotDescription =>
      'Marca un pin, añade fotos y pon un nuevo spot de entrenamiento en el mapa.';

  @override
  String get addHubSpotPublishBadge => 'En el mapa al instante';

  @override
  String get addHubSpotButton => 'Añadir nuevo spot';

  @override
  String get addHubEventTitle => 'Añadir nuevo evento';

  @override
  String get addHubEventDescription =>
      'Propón un jam, quedada o sesión para que otros lo encuentren.';

  @override
  String get addHubEventModerationBadge => 'Revisado por moderadores';

  @override
  String get addHubEventButton => 'Añadir nuevo evento';

  @override
  String get addHubSignInTitle => 'Inicia sesión para contribuir';

  @override
  String get addHubSignInSubtitle =>
      'Cuenta gratuita. Añade spots al mapa o propón eventos para la comunidad.';

  @override
  String get exploreLoadingProfile => 'Cargando tu perfil…';

  @override
  String get exploreSearchHint => 'Buscar ubicación o spot…';

  @override
  String get explorePickerTitleLocation => 'Elegir ubicación';

  @override
  String get explorePickerTitleSpots => 'Elegir spot';

  @override
  String get explorePickerTitleEvents => 'Elegir evento';

  @override
  String get explorePickerTitleSpotsAndEvents => 'Elegir spot o evento';

  @override
  String get explorePickerTitleEventWhere => 'Elegir ubicación o spots';

  @override
  String get explorePickerSearchHintEvents => 'Buscar ubicación o evento…';

  @override
  String get explorePickerSearchHintLocation => 'Buscar ubicación…';

  @override
  String get explorePickerConfirmSelect => 'Seleccionar';

  @override
  String get explorePickerConfirmAdd => 'Añadir';

  @override
  String get explorePickerReplaceSpotsTitle => '¿Usar esta ubicación?';

  @override
  String explorePickerReplaceSpotsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esto sustituye $count spots seleccionados.',
      one: 'Esto sustituye el spot seleccionado.',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerKeepSpots => 'Conservar spots';

  @override
  String get explorePickerUseLocation => 'Usar ubicación';

  @override
  String get explorePickerReplaceLocationBody =>
      'Esto sustituye la ubicación exacta.';

  @override
  String get explorePickerKeepLocation => 'Conservar ubicación';

  @override
  String get explorePickerUseSpotInstead => 'Añadir spot';

  @override
  String get explorePickerEventWhereHint =>
      'Elige una ubicación exacta, o uno o varios spots.';

  @override
  String explorePickerEventWhereReplacesListHint(String name) {
    return 'Si eliges una ubicación o spots, se sustituirá $name.';
  }

  @override
  String explorePickerEventWhereListLinked(String name) {
    return 'Lista vinculada: $name';
  }

  @override
  String get explorePickerEventWhereNone => 'Aún no hay nada seleccionado.';

  @override
  String get explorePickerEventWherePin => 'Ubicación exacta definida.';

  @override
  String explorePickerEventWhereSpots(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots seleccionados',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerMultiSpotsHint =>
      'Toca spots en el mapa para añadirlos. Confirma cuando termines.';

  @override
  String explorePickerMultiSpotsSummary(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots seleccionados',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerConfirmDone => 'Listo';

  @override
  String get explorePickerAlreadyAdded => 'Añadido';

  @override
  String explorePickerDone(int count) {
    return 'Listo ($count)';
  }

  @override
  String get explorePickerLoading => 'Cargando mapa…';

  @override
  String get exploreFilterBy => 'Filtrar spots por';

  @override
  String get exploreFilterHasImages => 'Con fotos';

  @override
  String get exploreFilterAmenities => 'Atributos';

  @override
  String get exploreFilterSources => 'Fuentes';

  @override
  String get exploreSpotPhotosTitle => 'Fotos';

  @override
  String get exploreSpotAccessTitle => 'Acceso';

  @override
  String get exploreSpotFacilitiesTitle => 'Instalaciones';

  @override
  String get exploreFacilitiesMatchAllHint =>
      'Debe tener todas las seleccionadas';

  @override
  String get exploreAttributesMatchAnyHint => 'Coincide con cualquiera';

  @override
  String get exploreGoodForSegment => 'Ideal para';

  @override
  String get exploreSpotFeaturesSegment => 'Características';

  @override
  String get exploreSpotSourceLabel => 'Fuente del spot';

  @override
  String get exploreSourcesLoadError => 'No se pudieron cargar las fuentes';

  @override
  String get exploreAllSources => 'Todas las fuentes';

  @override
  String get exploreParkourSpotNative => 'Parkour·Spot (nativo)';

  @override
  String get exploreAllFolders => 'Todas las carpetas';

  @override
  String exploreLocationError(String error) {
    return 'Error al obtener la ubicación: $error';
  }

  @override
  String get exploreCloseTooltip => 'Cerrar';

  @override
  String get exploreClearSearchTooltip => 'Borrar';

  @override
  String get exploreFiltersTooltip => 'Filtros';

  @override
  String get exploreFindingLocation => 'Buscando ubicación…';

  @override
  String get exploreAddSpotHereTitle => '¿Añadir un spot en esta ubicación?';

  @override
  String exploreMapRankedTotalBar(int total) {
    return '$total spots';
  }

  @override
  String exploreMapSpotsFoundLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots encontrados',
      one: '1 spot encontrado',
    );
    return '$_temp0';
  }

  @override
  String exploreMapBestShownParenthetical(int count) {
    return ' ($count mejores mostrados)';
  }

  @override
  String get spotCardUpcomingEventBadge => 'Evento';

  @override
  String get exploreNoSpotsSearch => 'No se encontraron spots';

  @override
  String get exploreNoSpotsArea => 'No hay spots en esta zona';

  @override
  String get exploreNoSpotsFiltersHint =>
      'Los filtros pueden estar ocultando spots. Bórralos para ver más.';

  @override
  String get exploreNoSpotsMapHint => 'Mueve el mapa para explorar otras zonas';

  @override
  String get exploreNoSpotsAddSuggestion =>
      '¿Falta un spot que esperabas? Añádelo para la comunidad.';

  @override
  String get exploreRefreshMapTooltip => 'Actualizar spots en la vista actual';

  @override
  String get exploreSwitchToMap => 'Ver mapa';

  @override
  String get exploreSwitchToSatellite => 'Ver satélite';

  @override
  String get exploreLocationPermissionDenied => 'Permiso de ubicación denegado';

  @override
  String get exploreCenterOnMyLocation => 'Centrar en mi ubicación';

  @override
  String get mapResetOrientation =>
      'Orientar el mapa al norte y quitar la inclinación';

  @override
  String get exploreFiltersDialogTitle => 'Filtros';

  @override
  String get exploreClearFilters => 'Borrar';

  @override
  String get exploreClearFiltersAction => 'Borrar filtros';

  @override
  String get exploreDoneFilters => 'Listo';

  @override
  String exploreDoneFiltersWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listo · $count spots',
      one: 'Listo · 1 spot',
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
      other: '$count actividades',
      one: '1 actividad',
    );
    return '$_temp0';
  }

  @override
  String get exploreCommunityLoadingLabel => 'actividades';

  @override
  String get exploreNoCommunityArea => 'Sin actividad reciente en esta zona';

  @override
  String get exploreNoCommunityAreaHint =>
      'Haz check-in, planifica una sesión o añade un spot para empezar';

  @override
  String get exploreNoEventsAddSuggestion =>
      '¿Falta un evento que esperabas? Añádelo para la comunidad.';

  @override
  String get communityStreamFilterAll => 'Todo';

  @override
  String get communityStreamFilterEvents => 'Eventos';

  @override
  String get communityStreamFilterSessions => 'Sesiones';

  @override
  String get communityStreamFilterContributions => 'Aportaciones';

  @override
  String get communityStreamFilterTooltip => 'Filtrar actividades';

  @override
  String get communityStreamFilterEmptyEvents =>
      'No hay eventos recientes en esta zona';

  @override
  String get communityStreamFilterEmptySessions =>
      'No hay sesiones recientes en esta zona';

  @override
  String get communityStreamFilterEmptyContributions =>
      'No hay aportaciones recientes en esta zona';

  @override
  String get communityStreamFilterEmptyHint =>
      'Prueba otro filtro o mueve el mapa';

  @override
  String get communityStreamLoadFailed =>
      'No se pudo cargar la actividad de la comunidad';

  @override
  String get communityStreamRetry => 'Reintentar';

  @override
  String communityStreamShowEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count actividades anteriores',
      one: 'Mostrar 1 actividad anterior',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowEarlierGeneric =>
      'Mostrar actividades anteriores';

  @override
  String communityStreamShowMoreUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count más próximos',
      one: 'Mostrar 1 más próximo',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowMoreUpcomingGeneric => 'Mostrar más próximos';

  @override
  String communityStreamPastHistoryLimit(int days) {
    return 'Solo se muestra la actividad de los últimos $days días';
  }

  @override
  String get communityStreamNowDivider => 'ahora';

  @override
  String get communityStreamJumpToNow => 'Ir a ahora';

  @override
  String get communityStreamAnonymousActor => 'Alguien';

  @override
  String get communityStreamSpotFallback => 'Spot';

  @override
  String communityStreamSpotAdded(String name) {
    return '$name ha añadido este nuevo spot';
  }

  @override
  String communityStreamPhotoAdded(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos nuevas',
      one: 'una foto nueva',
    );
    return '$name ha añadido $_temp0 a este spot';
  }

  @override
  String communityStreamCheckedIn(String name) {
    return '$name ha hecho check-in en este spot';
  }

  @override
  String communityStreamCheckedInUntil(String until) {
    return 'Aquí hasta $until';
  }

  @override
  String communityStreamPlanningToTrain(String name) {
    return '$name planea una sesión en este spot';
  }

  @override
  String communityStreamSpotRated(String name) {
    return '$name valoró este spot';
  }

  @override
  String get communityStreamEventHappeningNow =>
      'Este evento está ocurriendo ahora';

  @override
  String get communityStreamEventUpcoming => 'Este evento se acerca';

  @override
  String get communityStreamEventPast => 'Este evento ha terminado';

  @override
  String communityStreamEventGoing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas van a ir',
      one: '1 persona va a ir',
      zero: 'Nadie ha confirmado asistencia todavía',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas asistieron',
      one: '1 persona asistió',
      zero: 'Nadie marcó que asistió',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interesados',
      one: '1 interesado',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventWereInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estuvieron interesados',
      one: '1 estuvo interesado',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamJustNow => 'ahora mismo';

  @override
  String communityStreamMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count min',
      one: 'hace 1 min',
    );
    return '$_temp0';
  }

  @override
  String communityStreamHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count horas',
      one: 'hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count min',
      one: 'en 1 min',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count horas',
      one: 'en 1 hora',
    );
    return '$_temp0';
  }

  @override
  String get explorePwaBannerInstall => 'Instalar';

  @override
  String get addSpotPickImagesFailed =>
      'No se pudieron elegir las imágenes. Inténtalo de nuevo.';

  @override
  String get addSpotTakePhotoFailed =>
      'No se pudo hacer la foto. Inténtalo de nuevo.';

  @override
  String get addSpotNeedPhoto => 'Sube al menos una foto del spot';

  @override
  String get addSpotNeedLocation =>
      'Espera a que se determine la ubicación o elige un punto en el mapa';

  @override
  String addSpotCreateError(String error) {
    return 'Error al crear el spot: $error';
  }

  @override
  String get addSpotNameLabel => 'Nombre del spot *';

  @override
  String get addSpotNameRequired => 'Introduce un nombre para el spot';

  @override
  String get addSpotDescriptionLabel => 'Descripción';

  @override
  String get addSpotDescriptionRequired => 'Introduce una descripción';

  @override
  String get addSpotDescriptionMinLength =>
      'La descripción debe tener al menos 10 caracteres';

  @override
  String get addSpotCreating => 'Añadiendo spot…';

  @override
  String get addSpotCreateButton => 'Añadir spot';

  @override
  String get addSpotLocationSectionTitle => 'Elige la ubicación del spot';

  @override
  String get addSpotGettingLocation => 'Obteniendo tu ubicación…';

  @override
  String get addSpotLocationNotAvailable => 'Ubicación no disponible';

  @override
  String get addSpotPickLocationHint => 'Elegir ubicación';

  @override
  String get addSpotImagesSectionTitle => 'Elige imágenes del spot';

  @override
  String get addSpotGalleryButton => 'Galería';

  @override
  String get addSpotCameraButton => 'Cámara';

  @override
  String get addSpotGoodForTitle => 'Ideal para';

  @override
  String get addSpotGoodForSubtitle =>
      '¿Qué habilidades de parkour se pueden practicar aquí?';

  @override
  String get addSpotFeaturesTitle => 'Características del spot';

  @override
  String get addSpotFeaturesSubtitle =>
      '¿Qué características físicas tiene este spot?';

  @override
  String get addSpotAccessTitle => 'Acceso al spot';

  @override
  String get addSpotAccessSubtitle =>
      '¿Cuál es el nivel de acceso a este spot?';

  @override
  String get addSpotFacilitiesFormTitle => 'Instalaciones del spot';

  @override
  String get addSpotFacilitiesSubtitle => '¿Qué servicios hay en este spot?';

  @override
  String get addSpotLongPressHintSkill =>
      'Mantén pulsada una habilidad para más información';

  @override
  String get addSpotLongPressHintFeature =>
      'Mantén pulsada una característica para más información';

  @override
  String get addSpotLongPressHintFacility =>
      'Mantén pulsada una instalación para más información';

  @override
  String get addSpotPickLocationAppBarTitle => 'Elegir ubicación';

  @override
  String get addSpotTipLongPressMobile =>
      'Consejo: también puedes añadir spots desde el mapa Explorar manteniendo pulsado un lugar.';

  @override
  String get addSpotTipRightClickDesktop =>
      'Consejo: también puedes añadir spots desde el mapa Explorar haciendo clic derecho en un lugar.';

  @override
  String get addEventTipLongPressMobile =>
      'Consejo: también puedes añadir eventos desde el mapa Explorar manteniendo pulsado un lugar.';

  @override
  String get addEventTipRightClickDesktop =>
      'Consejo: también puedes añadir eventos desde el mapa Explorar haciendo clic derecho en un lugar.';

  @override
  String get addSpotUseThisLocation => 'Usar esta ubicación';

  @override
  String get addSpotDirectionsTooltip => 'Indicaciones';

  @override
  String get addSpotGettingAddress => 'Obteniendo dirección…';

  @override
  String get addEventTitle => 'Añadir nuevo evento';

  @override
  String get addEventTitleLabel => 'Título del evento *';

  @override
  String get addEventTitleRequired => 'El título es obligatorio.';

  @override
  String get addEventTitleTooLong => 'El título es demasiado largo.';

  @override
  String get addEventDescriptionLabel => 'Descripción';

  @override
  String get addEventDescriptionTooLong => 'La descripción es demasiado larga.';

  @override
  String get addEventWebsiteLabel => 'URL del sitio web';

  @override
  String get addEventWebsiteHint => 'https://example.com';

  @override
  String get addEventPhotosSectionTitle => 'Elige imágenes del evento';

  @override
  String get addEventAllDay => 'Evento de todo el día';

  @override
  String get addEventTimezoneLabel => 'Zona horaria';

  @override
  String get addEventStartLabel => 'Inicio';

  @override
  String get addEventEndLabel => 'Fin';

  @override
  String get addEventEndNotSet => 'Sin definir';

  @override
  String get addEventClearEndTooltip => 'Borrar fin';

  @override
  String get addEventSchedulePickStartDate => 'Elige la fecha de inicio';

  @override
  String get addEventSchedulePickStartTime => 'Elige la hora de inicio';

  @override
  String get addEventSchedulePickEndDateOptional => 'Elige la fecha de fin';

  @override
  String get addEventSchedulePickEndTimeOptional => 'Elige la hora de fin';

  @override
  String get addEventScheduleSkipEnd => 'Omitir';

  @override
  String get addEventScheduleLabel => 'Fechas';

  @override
  String get addEventLinkingSectionTitle => 'Vinculación';

  @override
  String get addEventWhereSectionTitle => 'Elige la ubicación del evento';

  @override
  String get addEventWhenSectionTitle => 'Elige el horario del evento';

  @override
  String get addEventAddressNeedsResolve =>
      'Pulsa el icono de búsqueda junto a la dirección para confirmarla, o elige una ubicación en el mapa.';

  @override
  String get addEventLinkSpotButton => 'Vincular spot';

  @override
  String addEventLinkedSpotLabel(String name) {
    return 'Spot: $name';
  }

  @override
  String addEventLinkedSpotListLabel(String name) {
    return 'Lista de spots: $name';
  }

  @override
  String get addEventLocationNotSet => 'Ubicación no definida';

  @override
  String get addEventExactLocationSet => 'Ubicación en el mapa definida';

  @override
  String get addEventLocationSectionTitle => 'Ubicación';

  @override
  String get addEventLocationSectionHint =>
      'Elige una opción: uno o varios spots, una o varias listas de spots, o una ubicación en el mapa.';

  @override
  String get addEventWhereModeLocation => 'Ubicación en el mapa';

  @override
  String get addEventWhereModeSpots => 'Spots';

  @override
  String get addEventWhereModeLists => 'Listas de spots';

  @override
  String get addEventChooseOnMapHint => 'Elegir en el mapa';

  @override
  String get addEventChooseSpotsHint => 'Elegir spots';

  @override
  String get addEventChooseListsHint => 'Elegir listas de spots';

  @override
  String get addEventSpotsNotSet => 'No hay spots vinculados';

  @override
  String get addEventListsNotSet => 'No hay lista de spots vinculada';

  @override
  String get addEventLinkListButton => 'Añadir lista de spots';

  @override
  String get addEventAddAnotherListButton => 'Añadir otra lista';

  @override
  String get addEventWhereSwitchTitle => '¿Cambiar el tipo de ubicación?';

  @override
  String get addEventWhereSwitchConfirm => 'Cambiar';

  @override
  String get addEventWhereSwitchClearsSpots =>
      'Se eliminarán tus spots vinculados.';

  @override
  String get addEventWhereSwitchClearsLists =>
      'Se eliminarán tus listas de spots vinculadas.';

  @override
  String get addEventWhereSwitchClearsLocation =>
      'Se eliminará tu ubicación en el mapa.';

  @override
  String get addEventWhereReplacedSpots =>
      'La ubicación exacta sustituyó los spots vinculados.';

  @override
  String get addEventWhereReplacedLocation =>
      'Los spots vinculados sustituyeron la ubicación exacta.';

  @override
  String get addEventWhereReplacedWithList =>
      'La lista de spots sustituyó la ubicación anterior.';

  @override
  String addEventWhereReplacedListWithLocation(String name) {
    return 'La ubicación exacta sustituyó $name.';
  }

  @override
  String addEventWhereReplacedListWithSpots(String name) {
    return 'Los spots vinculados sustituyeron $name.';
  }

  @override
  String get addEventAddressLabel => 'Dirección exacta';

  @override
  String get addEventAddressHint => 'Calle, número, ciudad';

  @override
  String get addEventUseAddressButton => 'Usar dirección';

  @override
  String get addEventPickLocationButton => 'Elegir en el mapa';

  @override
  String get addEventClearAddressTooltip => 'Borrar dirección';

  @override
  String get addEventAddressRequiredToResolve =>
      'Introduce una dirección para buscarla.';

  @override
  String get addEventAddressNotFound =>
      'No se pudieron encontrar coordenadas para esta dirección.';

  @override
  String get addEventPickLocationHint => 'Elige una ubicación en el mapa.';

  @override
  String get addEventClearLocationTooltip => 'Borrar ubicación';

  @override
  String get addEventPickLocationTooltip => 'Elegir ubicación';

  @override
  String addEventApproxCoordinates(String latitude, String longitude) {
    return 'Aprox. $latitude, $longitude';
  }

  @override
  String get addEventSubmitting => 'Enviando…';

  @override
  String get addEventSubmitButton => 'Enviar para revisión';

  @override
  String get addEventWebsiteInvalid =>
      'La URL del sitio web debe ser una URL http(s) válida.';

  @override
  String get addEventEndBeforeStart =>
      'La hora de fin no puede ser anterior a la de inicio.';

  @override
  String get addEventNeedLocationOrLink => 'La ubicación es obligatoria.';

  @override
  String addEventMaxPhotos(int count) {
    return 'Se permiten como máximo $count fotos.';
  }

  @override
  String get addEventUploadPhotosFailed =>
      'No se pudieron subir las fotos. Inténtalo de nuevo.';

  @override
  String get addEventSubmitFailed =>
      'No se pudo enviar la propuesta de evento.';

  @override
  String get addEventSubmitSuccess => 'Evento enviado a la cola de moderación.';

  @override
  String get noImagesYet => 'Aún no hay imágenes';

  @override
  String get spotCardNoDescription => 'Aún sin descripción';

  @override
  String get spotCardPartOfPrefix => 'Parte de ';

  @override
  String get spotCardRemoveFromListTooltip => 'Quitar de la lista';

  @override
  String get spotCardCopiedToClipboard => '¡Spot copiado al portapapeles!';

  @override
  String spotCardShareFailed(String error) {
    return 'No se pudo compartir el spot: $error';
  }

  @override
  String get spotCardRemovedFromSource => 'Eliminado de la fuente';

  @override
  String get spotCheckInUnnamedPerson => 'Esta persona';

  @override
  String spotCheckInTooltipPublic(String name, String time) {
    return '$name está aquí ahora hasta las $time';
  }

  @override
  String spotCheckInTooltipPrivate(String time) {
    return 'Estás aquí ahora hasta las $time — solo tú ves este check-in';
  }

  @override
  String spotTrainingPlanTooltipPublic(String name, String timeRange) {
    return '$name planea una sesión aquí $timeRange';
  }

  @override
  String spotTrainingPlanTooltipPrivate(String timeRange) {
    return 'Planeas una sesión aquí $timeRange — solo tú ves esta sesión';
  }

  @override
  String spotTrainingPlanTooltipPublicUntil(String name, String untilTime) {
    return '$name planea una sesión aquí hasta $untilTime';
  }

  @override
  String spotTrainingPlanTooltipPrivateUntil(String untilTime) {
    return 'Planeas una sesión aquí hasta $untilTime — solo tú ves esta sesión';
  }

  @override
  String get spotDetailRouteErrorLoading => 'Error al cargar el spot';

  @override
  String get spotDetailRouteTryAgainLater => 'Inténtalo de nuevo más tarde';

  @override
  String get spotDetailRouteNotFound => 'Spot no encontrado';

  @override
  String get spotDetailRouteGoToExplore => 'Ir a Explorar';

  @override
  String get spotDetailCheckInVerifyFailed =>
      'No se pudieron verificar tus check-ins';

  @override
  String get spotDetailCheckInEndPreviousFailed =>
      'No se pudo terminar el check-in anterior';

  @override
  String get spotDetailCheckInSuccess => 'Has hecho check-in';

  @override
  String get spotDetailCheckInFailed => 'Check-in fallido';

  @override
  String get spotDetailCheckInRemoved => 'Check-in eliminado';

  @override
  String get spotDetailCheckInDeleteFailed => 'No se pudo eliminar el check-in';

  @override
  String get spotDetailCheckInUpdated => 'Check-in actualizado';

  @override
  String get spotDetailCheckInUpdateFailed =>
      'No se pudo actualizar el check-in';

  @override
  String get spotDetailCheckInFabTooltipSignIn =>
      'Inicia sesión para hacer check-in';

  @override
  String get spotDetailCheckInFabTooltipEdit => 'Editar check-in';

  @override
  String get spotDetailCheckInFabTooltipCheckIn => 'Check-in';

  @override
  String spotDetailSpotCreatedOnDateBy(String date) {
    return 'Spot creado $date por ';
  }

  @override
  String get spotDetailSpotCreatedBy => 'Spot creado por ';

  @override
  String get spotDetailUnknownSource => 'Fuente desconocida';

  @override
  String spotDetailSpotImportedOnDateFrom(String date) {
    return 'Spot importado $date desde ';
  }

  @override
  String get spotDetailSpotImportedFrom => 'Spot importado desde ';

  @override
  String get spotDetailFromFolder => ' de la carpeta ';

  @override
  String get spotDetailImprovedByAfterComma => ', mejorado por ';

  @override
  String get spotDetailImprovedByAfterAnd => ' y mejorado por ';

  @override
  String get spotDetailListJoinAnd => ' y ';

  @override
  String get spotDetailListJoinComma => ', ';

  @override
  String spotDetailLastUpdatedAfterCommaAnd(String date) {
    return ', y actualizado por última vez $date.';
  }

  @override
  String spotDetailLastUpdatedAfterAnd(String date) {
    return ' y actualizado por última vez $date.';
  }

  @override
  String get spotDetailDateToday => 'hoy';

  @override
  String get spotDetailDateYesterday => 'ayer';

  @override
  String get communityDateTomorrow => 'mañana';

  @override
  String communityActivityTrainSameDay(
    String startTime,
    String endTime,
    String day,
  ) {
    return 'De $startTime a $endTime $day';
  }

  @override
  String communityActivityTrainSpan(
    String startTime,
    String startDay,
    String endTime,
    String endDay,
  ) {
    return 'De $startTime $startDay a $endTime $endDay';
  }

  @override
  String get communityShareSpotFallbackName => 'este spot';

  @override
  String communityShareCheckInNarrative(String spotName, String untilPhrase) {
    return 'Estoy entrenando en $spotName hasta alrededor de $untilPhrase';
  }

  @override
  String communityShareTrainingPlanNarrative(
    String spotName,
    String relativeDay,
    String startTime,
  ) {
    return 'Planeo una sesión en $spotName $relativeDay desde las $startTime';
  }

  @override
  String get communityActivityShareCopiedToClipboard =>
      '¡Mensaje copiado al portapapeles!';

  @override
  String communityActivityShareFailed(String error) {
    return 'No se pudo compartir: $error';
  }

  @override
  String spotDetailDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count semanas',
      one: 'Hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count meses',
      one: 'Hace 1 mes',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count años',
      one: 'Hace 1 año',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count días',
      one: 'en 1 día',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count semanas',
      one: 'en 1 semana',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count meses',
      one: 'en 1 mes',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count años',
      one: 'en 1 año',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCopySpotFailed(String error) {
    return 'No se pudo copiar el spot: $error';
  }

  @override
  String get spotDetailAddressCopiedToClipboard =>
      '¡Dirección copiada al portapapeles!';

  @override
  String get nameCopiedToClipboard => '¡Nombre copiado al portapapeles!';

  @override
  String get copyToClipboardHint => 'Copiar';

  @override
  String spotDetailCopyAddressFailed(String error) {
    return 'No se pudo copiar la dirección: $error';
  }

  @override
  String spotDetailOpenMapsFailed(String error) {
    return 'No se pudo abrir la app de mapas: $error';
  }

  @override
  String get spotDetailMoreActionsTooltip => 'Más acciones';

  @override
  String get spotDetailMenuLogin => 'Iniciar sesión';

  @override
  String get spotDetailMenuLoginSubtitle => 'Inicia sesión para continuar';

  @override
  String get spotDetailMenuFlagDuplicate => 'Marcar como duplicado';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleYes =>
      'Este spot es un duplicado';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleNo =>
      'Ya marcado como duplicado';

  @override
  String get spotDetailMenuSuggestPhoto => 'Sugerir foto';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleYes =>
      'Enviar fotos para este spot';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleNo =>
      'No se pueden sugerir fotos en duplicados';

  @override
  String get spotDetailMenuSuggestEdit => 'Sugerir edición';

  @override
  String get spotDetailMenuSuggestEditSubtitleYes =>
      'Proponer cambios en este spot';

  @override
  String get spotDetailMenuSuggestEditSubtitleNo =>
      'No se pueden sugerir ediciones en duplicados';

  @override
  String get spotDetailMenuReportSpot => 'Reportar spot';

  @override
  String get spotDetailMenuReportSpotSubtitle => 'Ayúdanos a revisar este spot';

  @override
  String get spotDetailMenuEditSpot => 'Editar spot';

  @override
  String get spotDetailMenuEditSpotSubtitleNative =>
      'Crea primero un spot nativo';

  @override
  String get spotDetailMenuEditSpotSubtitleMod => 'Solo moderadores';

  @override
  String get spotDetailMenuMarkDuplicate => 'Marcar como duplicado';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleDup =>
      'Ya marcado como duplicado';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleMod => 'Solo moderadores';

  @override
  String get spotDetailMenuRemoveDuplicateStatus => 'Quitar duplicado';

  @override
  String get spotDetailMenuRemoveDuplicateSubtitle =>
      'Restaurar listado original';

  @override
  String get spotDetailMenuCreateNative => 'Crear spot nativo';

  @override
  String get spotDetailMenuCreateNativeSubtitle => 'Copiar de fuente externa';

  @override
  String get spotDetailMenuCreateEvent => 'Crear evento';

  @override
  String get spotDetailMenuCreateEventSubtitle => 'En este spot';

  @override
  String get spotDetailMenuHideSpot => 'Ocultar spot';

  @override
  String get spotDetailMenuHideSpotSubtitle => 'Ocultar del público';

  @override
  String get spotDetailMenuUnhideSpot => 'Mostrar spot';

  @override
  String get spotDetailMenuUnhideSpotSubtitle => 'Mostrar en la app';

  @override
  String get spotDetailMenuDeleteSpot => 'Eliminar spot';

  @override
  String get spotDetailMenuDeleteSubtitleAdmin => 'Solo administradores';

  @override
  String get spotDetailMenuTriggerResize => 'Activar redimensionado de imagen';

  @override
  String get spotDetailMenuTriggerResizeSubtitle =>
      'Volver a crear versiones redimensionadas';

  @override
  String get spotDetailMenuImageUrls => 'Resumen de URL de imágenes';

  @override
  String get spotDetailMenuImageUrlsSubtitle =>
      'Original, redimensionada y URL de API';

  @override
  String adminImageUrlsDialogTitle(String entityLabel) {
    return 'URL de imágenes — $entityLabel';
  }

  @override
  String get adminImageUrlsEmpty => 'No hay imágenes que mostrar.';

  @override
  String adminImageUrlsImageIndex(int index, int total) {
    return 'Imagen $index de $total';
  }

  @override
  String get adminImageUrlsLabelFirestore => 'Firestore (original)';

  @override
  String get adminImageUrlsLabel1200x1200 => '1200×1200 esperado';

  @override
  String get adminImageUrlsLabel1200x630 => '1200×630 esperado';

  @override
  String get adminImageUrlsLabelActualDownload =>
      'URL de descarga redimensionada';

  @override
  String get adminImageUrlsLabelSpotsApi => 'URL API Spots';

  @override
  String get adminImageUrlsStatusExists => 'Existe';

  @override
  String get adminImageUrlsStatusMissing => 'Falta';

  @override
  String get adminImageUrlsStatusNotApplicable =>
      'No es una imagen redimensionable de Firebase Storage.';

  @override
  String get adminImageUrlsPreviewOriginal => 'Original';

  @override
  String get adminImageUrlsPreview1200 => '1200×1200';

  @override
  String get adminImageUrlsPreview630 => '1200×630';

  @override
  String get adminImageUrlsCopyRow => 'Copiar URL';

  @override
  String get adminImageUrlsCopyAll => 'Copiar todo';

  @override
  String get adminImageUrlsCopiedToClipboard => 'Copiado al portapapeles';

  @override
  String get adminImageUrlsApiFootnote =>
      'La API de spots devuelve la URL de API aunque falte el archivo redimensionado; los clientes pueden recibir 404 hasta que termine el resize.';

  @override
  String get adminImageUrlsEventApiFootnote =>
      'No hay API de eventos. La URL API Spots usa la misma transformación 1200×1200 que imageUrls de spots.';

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
      'Los spots de fuentes externas no se pueden editar. Crea primero un spot nativo con «Marcar como duplicado» → «Crear spot nativo».';

  @override
  String get spotDetailOk => 'OK';

  @override
  String get spotDetailUnableEditNow => 'No se puede editar este spot ahora.';

  @override
  String get spotDetailOnlyAdminsDelete =>
      'Solo los administradores pueden eliminar spots.';

  @override
  String get spotDetailResizeAllHaveVersions =>
      'Todas las imágenes ya tienen versiones redimensionadas';

  @override
  String spotDetailResizeSummary(
    int triggered,
    int verified,
    String failedPart,
  ) {
    return 'Redimensionar: $triggered iniciados, $verified verificados$failedPart';
  }

  @override
  String spotDetailResizeFailedPart(int failed) {
    return ', $failed fallidos';
  }

  @override
  String spotDetailResizeTriggerFailed(String error) {
    return 'No se pudo iniciar el redimensionado: $error';
  }

  @override
  String get spotDetailUnableFlagDuplicate =>
      'No se puede marcar este spot como duplicado ahora.';

  @override
  String get spotDetailThanksDuplicateReport =>
      '¡Gracias! Tu reporte de duplicado se ha enviado.';

  @override
  String get spotDetailUnableSuggestPhotos =>
      'No se pueden sugerir fotos para este spot ahora.';

  @override
  String get spotDetailCannotSuggestPhotosDuplicate =>
      'No se pueden sugerir fotos en spots duplicados.';

  @override
  String get spotDetailThanksPhotoSuggestion =>
      '¡Gracias! Tu sugerencia de foto se ha enviado para revisión.';

  @override
  String get spotDetailUnableSuggestEdits =>
      'No se pueden sugerir ediciones para este spot ahora.';

  @override
  String get spotDetailCannotSuggestEditsDuplicate =>
      'No se pueden sugerir ediciones en spots duplicados.';

  @override
  String get spotDetailThanksEditSuggestion =>
      '¡Gracias! Tu sugerencia de edición se ha enviado para revisión.';

  @override
  String get spotDetailUnableReportNow =>
      'No se puede reportar este spot ahora.';

  @override
  String get spotDetailThanksReportSubmitted =>
      '¡Gracias! Tu reporte se ha enviado.';

  @override
  String get spotDetailUnableAddToList =>
      'No se puede añadir este spot a una lista ahora.';

  @override
  String get spotDetailNoSpotListsAccess =>
      'No tienes acceso a las listas de spots.';

  @override
  String get spotDetailListCreatedAndAdded => '¡Lista creada y spot añadido!';

  @override
  String get spotDetailSpotAddedToList => '¡Spot añadido a la lista!';

  @override
  String get spotDetailEditReportTooltip => 'Editar y reportar';

  @override
  String get spotDetailShareTooltip => 'Compartir';

  @override
  String get spotDetailQuickActionSave => 'Guardar';

  @override
  String get spotDetailQuickActionEdit => 'Editar';

  @override
  String get spotDetailQuickActionShare => 'Compartir';

  @override
  String get spotDetailQuickActionRate => 'Valorar';

  @override
  String get spotDetailRatingTooltip =>
      'Valoración de la comunidad y tus estrellas';

  @override
  String get spotDetailPresenceHereNow => 'Aquí ahora';

  @override
  String get spotDetailCommunitySectionTitle => 'Comunidad';

  @override
  String get spotDetailCommunitySectionSubtitle =>
      'Haz check-in o planifica una sesión para que otros sepan cuándo estás aquí.';

  @override
  String get spotDetailCommunityNobodyHere =>
      'Nadie ha hecho check-in aún. Haz check-in para que otros sepan que estás aquí.';

  @override
  String get spotDetailCommunityNobodyHereShort => 'Nadie por aquí aún.';

  @override
  String get spotDetailCommunityNobodySocialShort =>
      'Nadie aquí ni con plan aún.';

  @override
  String get spotDetailCommunityActivityLoadError =>
      'No se pudo cargar la actividad.';

  @override
  String get spotDetailCommunityActivityEmpty => 'Nada que mostrar ahora.';

  @override
  String get spotDetailCommunityViewAll => 'Ver todos';

  @override
  String get spotDetailCommunityCheckInButton => 'Check-in';

  @override
  String get spotDetailCommunityEditCheckInButton => 'Editar check-in';

  @override
  String get spotDetailCommunitySignInToCheckInButton =>
      'Inicia sesión para hacer check-in';

  @override
  String get spotDetailCommunityPlanningVisitButton => 'Planear una sesión';

  @override
  String get spotDetailCommunityPlanningVisitTooltip =>
      'Indica cuándo entrenarás aquí.';

  @override
  String get spotDetailCommunityCheckInButtonTooltip =>
      'Muestra a otros que estás aquí ahora.';

  @override
  String get spotDetailCommunityEditCheckInButtonTooltip =>
      'Actualizar tu check-in.';

  @override
  String get spotDetailCommunitySignInToCheckInButtonTooltip =>
      'Inicia sesión para hacer check-in.';

  @override
  String get spotDetailCommunityPlanningToTrain => 'Sesiones planificadas';

  @override
  String get spotDetailCommunityRecentlyTrained => 'Entrenaron hace poco';

  @override
  String get spotDetailCommunityRecentTrainersTooltip =>
      'Personas que hicieron check-in aquí en los últimos 90 días';

  @override
  String spotDetailCommunityTrainingVolumeBoth(
    int peopleCount,
    int checkInCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount personas',
      one: '1 persona',
    );
    return '$_temp0 entrenaron aquí $checkInCount veces en los últimos 90 días';
  }

  @override
  String spotDetailCommunityTrainingVolumePeople(int peopleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount personas entrenaron aquí en los últimos 90 días',
      one: '1 persona entrenó aquí en los últimos 90 días',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCommunityRecentLastTrained(String when) {
    return 'Último entrenamiento $when';
  }

  @override
  String get spotDetailCommunityNobodyPlanningShort =>
      'Aún no hay sesiones planificadas.';

  @override
  String get spotDetailCommunitySignInToPlanButton =>
      'Inicia sesión para planear una sesión';

  @override
  String get spotDetailCommunityEditTrainingPlanButton => 'Editar sesión';

  @override
  String get spotCheckInDialogTitle => 'Check-in';

  @override
  String get spotCheckInDialogTitleEdit => 'Editar check-in';

  @override
  String get spotCheckInDialogIntroNew =>
      'Indica que estás entrenando aquí y más o menos hasta cuándo.';

  @override
  String get spotCheckInDialogIntroEdit =>
      'Cambia llegada y salida, quién puede ver el check-in y tu nota.';

  @override
  String get spotCheckInDialogSharePublic => 'Compartir en público';

  @override
  String get spotCheckInDialogShareSub =>
      'Aparece en este spot hasta esa hora, y sigue en Actividades después.';

  @override
  String get spotCheckInDialogLabelArrived => 'Llegada';

  @override
  String get spotCheckInDialogLabelHereUntil => 'Aquí hasta';

  @override
  String get spotCheckInDialogLabelUntil => 'Hasta';

  @override
  String get spotCheckInDialogStillHere => 'Sigo aquí';

  @override
  String get spotCheckInDialogEndNow => 'Terminar ahora';

  @override
  String get spotCheckInDialogCancel => 'Cancelar';

  @override
  String get spotCheckInDialogSave => 'Guardar';

  @override
  String get spotCheckInDialogDelete => 'Eliminar';

  @override
  String get spotCheckInDialogConfirmDeleteTitle => '¿Eliminar check-in?';

  @override
  String get spotCheckInDialogConfirmDeleteBody =>
      'Quita esta visita de tu historial. No quita el spot de tu lista de lugares visitados.';

  @override
  String get spotCheckInDialogExtendBannerText =>
      'Tienes un check-in reciente caducado aquí.';

  @override
  String get spotCheckInDialogExtendInstead => 'Ampliar ese check-in';

  @override
  String spotCheckInDialogActiveElsewhereAtNamed(String spotName) {
    return 'Ahora estás en check-in en $spotName. Hacer check-in aquí terminará ese check-in.';
  }

  @override
  String get spotCheckInDialogActiveElsewhereUnnamed =>
      'Estás en check-in en otro spot. Hacer check-in aquí terminará ese check-in.';

  @override
  String get spotCheckInDialogActiveElsewhereMultiple =>
      'Tienes check-ins activos en otros spots. Hacer check-in aquí terminará esos check-ins.';

  @override
  String get spotCheckInDialogNudgeEarlier => '15 minutos antes';

  @override
  String get spotCheckInDialogNudgeLater => '15 minutos después';

  @override
  String get spotCheckInDialogTrainingPlanConversionBanner =>
      'Al guardar, tu sesión planificada se sustituye por este check-in. Tu hora de fin planificada aparece abajo.';

  @override
  String get spotDetailSessionNoteLabel => 'Nota (opcional)';

  @override
  String get spotDetailSessionNoteHint => 'p. ej. habilidades o ejercicios';

  @override
  String get spotTrainingPlanDialogTitle => 'Planear una sesión aquí';

  @override
  String get spotTrainingPlanDialogTitleEdit => 'Editar sesión';

  @override
  String get spotTrainingPlanDialogCheckInCtaBody =>
      '¿Ya estás aquí? Haz check-in para que otros sepan que has llegado.';

  @override
  String get spotTrainingPlanDialogCheckInCtaBodyEarly =>
      '¿Ya llegaste? Haz check-in para que otros lo sepan.';

  @override
  String get spotTrainingPlanDialogCheckInCtaButton => 'Check-in';

  @override
  String get spotTrainingPlanDialogBody => 'Elige inicio y fin.';

  @override
  String get spotTrainingPlanDialogSharePublic => 'Compartir en público';

  @override
  String get spotTrainingPlanDialogShareSub =>
      'Se ve en este spot y en Actividades.';

  @override
  String get spotTrainingPlanDialogStartLabel => 'Empieza';

  @override
  String get spotTrainingPlanDialogEndLabel => 'Termina';

  @override
  String get spotTrainingPlanDialogSave => 'Guardar';

  @override
  String get spotTrainingPlanDialogCancel => 'Cancelar';

  @override
  String get spotTrainingPlanDialogDelete => 'Quitar sesión';

  @override
  String get spotTrainingPlanDialogDeleteTitle => '¿Quitar esta sesión?';

  @override
  String get spotTrainingPlanDialogDeleteBody =>
      'Puedes planear una sesión nueva cuando quieras.';

  @override
  String get spotTrainingPlanValidationOrder =>
      'La hora de fin debe ser posterior al inicio.';

  @override
  String get spotTrainingPlanValidationMinDuration => 'Mínimo 15 minutos.';

  @override
  String get spotTrainingPlanValidationMaxDuration => 'Como máximo 12 horas.';

  @override
  String get spotTrainingPlanValidationStartTooFar =>
      'El inicio no puede ser más de 30 días adelante.';

  @override
  String get spotTrainingPlanValidationEndNotFuture =>
      'La hora de fin debe estar en el futuro.';

  @override
  String get spotTrainingPlanValidationInvalid => 'Rango de tiempo no válido.';

  @override
  String get spotDetailTrainingPlanSaved => 'Sesión planificada guardada';

  @override
  String get spotDetailTrainingPlanUpdated => 'Sesión planificada actualizada';

  @override
  String get spotDetailTrainingPlanFailed =>
      'No se pudo guardar la sesión planificada';

  @override
  String get spotDetailTrainingPlanRemoved => 'Sesión planificada eliminada';

  @override
  String get spotDetailTrainingPlanDeleteFailed =>
      'No se pudo eliminar la sesión planificada';

  @override
  String get spotTrainingPlanListDialogTitle => 'Sesiones planificadas';

  @override
  String get spotTrainingPlanListDialogSubtitle =>
      'Personas con sesión pública en este spot.';

  @override
  String get spotTrainingPlanListDialogClose => 'Cerrar';

  @override
  String get spotTrainingPlanListEmpty => 'Aún no hay sesiones públicas.';

  @override
  String get spotTrainingPlanListLoadError =>
      'No se pudieron cargar las sesiones planificadas';

  @override
  String get spotTrainingPlanEditMine => 'Editar sesión';

  @override
  String get spotTrainingPlanJoin => 'Unirse';

  @override
  String get spotTrainingPlanOnlyYou => 'Solo tú';

  @override
  String get spotTrainingPlanUnnamedPerson => 'Alguien';

  @override
  String spotTrainingPlanTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get spotDetailHiddenBanner =>
      'Este spot está oculto al público. Probablemente ya no existe o no cumple nuestras normas. No aparecerá en búsquedas ni en el mapa.';

  @override
  String spotDetailSourceRemovedBanner(String source) {
    return 'Este spot ya no figura en $source. Los datos pueden estar desactualizados: comprueba antes de ir.';
  }

  @override
  String get spotDetailSourceRemovedUnknownSource => 'su fuente original';

  @override
  String get spotDetailSectionFeatures => 'Características';

  @override
  String get spotDetailSectionAccess => 'Acceso';

  @override
  String get spotDetailSectionFacilities => 'Instalaciones';

  @override
  String spotDetailJumpflixFetchFailed(String error) {
    return 'Error al obtener Jumpflix: $error';
  }

  @override
  String get spotDetailBrandYoutube => 'YouTube';

  @override
  String get spotDetailBrandJumpflix => 'Jumpflix';

  @override
  String get spotDetailBrandAsSeenIn => 'Como en';

  @override
  String get spotDetailLoading => 'Cargando…';

  @override
  String get spotDetailLoadingYourRating => 'Cargando tu valoración…';

  @override
  String get spotDetailRateThisSpot => 'Valora este spot';

  @override
  String get spotDetailHeaderNoRatingsYet => 'Sin valoraciones aún';

  @override
  String get spotDetailCouldNotLoadProfile => 'No se pudo cargar tu perfil.';

  @override
  String get spotDetailRefreshPageToRate => 'Actualiza la página para valorar.';

  @override
  String get spotDetailSignInToRateTitle =>
      'Inicia sesión para valorar este spot';

  @override
  String get spotDetailSignInToRateSubtitle =>
      'Inicia sesión para dejar una valoración.';

  @override
  String get spotDetailSignInButton => 'Iniciar sesión';

  @override
  String get spotDetailCreateAccountButton => 'Crear cuenta';

  @override
  String get spotDetailMapSwitchToMap => 'Ver mapa';

  @override
  String get spotDetailMapSwitchToSatellite => 'Ver satélite';

  @override
  String get spotDetailMapLocateOnMap => 'Ver en el mapa';

  @override
  String get spotDetailDuplicateOf => 'Duplicado de';

  @override
  String get spotDetailOriginalSpotFallback => 'Spot original';

  @override
  String get spotDetailAlsoBasedOn => 'También basado en';

  @override
  String get imageSectionViewPhoto => 'Ver foto';

  @override
  String spotDetailGalleryPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get spotDetailSaveMenuTooltip => 'Guardar spot';

  @override
  String get spotDetailSaveMenuSignInTitle =>
      'Inicia sesión para guardar spots';

  @override
  String get spotDetailSaveMenuSignInBody =>
      'Añade este spot a «Quiero visitar», «Ya estuve» o tus listas. Inicia sesión o crea una cuenta gratuita.';

  @override
  String get spotDetailSaveMenuLogInOrCreate => 'Iniciar sesión o crear cuenta';

  @override
  String get spotDetailSaveTooltipUpdating => 'Actualizando…';

  @override
  String get spotDetailSaveTooltipWantToVisit => 'Guardado: Quiero visitar';

  @override
  String get spotDetailSaveTooltipBeenHere => 'Guardado: Ya estuve';

  @override
  String get spotDetailSaveTooltipGeneric => 'Guardar spot';

  @override
  String get spotDetailRemovedFromWantToVisit => 'Quitado de Quiero visitar';

  @override
  String get spotDetailFailedToRemove => 'No se pudo quitar';

  @override
  String get spotDetailAddedToWantToVisit => 'Añadido a Quiero visitar';

  @override
  String get spotDetailFailedToAdd => 'No se pudo añadir';

  @override
  String get spotDetailRemovedFromBeenHere => 'Quitado de Ya estuve';

  @override
  String get spotDetailAddedToBeenHere => 'Añadido a Ya estuve';

  @override
  String get spotDetailWantToVisit => 'Quiero visitar';

  @override
  String get spotDetailBeenHere => 'Ya estuve';

  @override
  String get spotDetailViewFullListTooltip => 'Ver lista completa';

  @override
  String get spotDetailAddToCustomList => 'Añadir a una lista';

  @override
  String get spotDetailListNameEmpty =>
      'El nombre de la lista no puede estar vacío';

  @override
  String get spotDetailFailedAddToListGeneric =>
      'No se pudo añadir el spot a la lista';

  @override
  String get spotDetailFailedCreateList => 'No se pudo crear la lista';

  @override
  String get spotDetailFailedAddToSomeLists =>
      'No se pudo añadir el spot a algunas listas';

  @override
  String spotDetailAddToListTitle(String name) {
    return 'Añadir a $name';
  }

  @override
  String get spotDetailSelectSections => 'Elige una sección';

  @override
  String spotDetailSectionEntryCount(int count) {
    return 'Sección ($count spots)';
  }

  @override
  String get spotDetailAddToNewSection => 'Añadir a nueva sección';

  @override
  String get spotDetailSectionNameOptional => 'Nombre de sección (opcional)';

  @override
  String get spotDetailNoteOptional => 'Nota (opcional)';

  @override
  String get spotDetailSkip => 'Omitir';

  @override
  String get spotDetailAdd => 'Añadir';

  @override
  String get spotDetailAddToListDialogTitle => 'Añadir a la lista';

  @override
  String get spotDetailAlreadyInLists => 'Ya está en estas listas:';

  @override
  String get spotDetailNoListsYet =>
      'Aún no tienes listas. ¡Crea una para empezar!';

  @override
  String get spotDetailSelectListsPrompt => 'Elige una lista';

  @override
  String get spotDetailCreateNewList => 'Crear lista nueva';

  @override
  String get spotDetailListNameLabel => 'Nombre de la lista';

  @override
  String get spotDetailListNameHint => 'p. ej., Mis spots favoritos';

  @override
  String get spotDetailListDescriptionLabel => 'Descripción';

  @override
  String get spotDetailListDescriptionHint =>
      'Añade una descripción para esta lista';

  @override
  String get spotDetailVisibilityLabel => 'Visibilidad';

  @override
  String get spotDetailCreateAndAdd => 'Crear y añadir';

  @override
  String get spotDetailReportDuplicateTitle => 'Reportar spot duplicado';

  @override
  String get spotDetailReportDuplicateIntro =>
      'Selecciona el spot del que es duplicado.';

  @override
  String get spotDetailEmailInvalid =>
      'Introduce un correo electrónico válido.';

  @override
  String get spotDetailEmailRequired => 'Introduce un correo electrónico.';

  @override
  String get spotDetailSubmitReport => 'Enviar reporte';

  @override
  String get spotDetailReportThisSpotTitle => 'Reportar este spot';

  @override
  String spotDetailReportIntro(String name) {
    return 'Cuéntanos qué falla con $name. Los moderadores revisarán tu reporte pronto.';
  }

  @override
  String get spotDetailReportWhatWrong => '¿Qué ocurre?';

  @override
  String get spotDetailReportCategoryLabel => 'Selecciona una categoría';

  @override
  String get spotDetailReportCategoryHint => 'Elige una categoría de reporte';

  @override
  String get spotDetailReportDescribeIssue => 'Describe el problema';

  @override
  String get spotDetailReportDescribeIssueHint =>
      'Dinos qué no coincide con la realidad';

  @override
  String get spotDetailReportAdditionalDetails => 'Detalles adicionales';

  @override
  String get spotDetailReportAdditionalDetailsHint =>
      '¿Algo más que debamos saber?';

  @override
  String get spotDetailReportEmailLabel => 'Correo electrónico';

  @override
  String get spotDetailReportEmailHelper =>
      'Solo te contactaremos por este reporte.';

  @override
  String spotDetailReportReachOutAt(String email) {
    return 'Si hace falta más información, te escribiremos a $email.';
  }

  @override
  String get spotDetailReportReachOutAccount =>
      'Si hace falta más información, usaremos el correo de tu cuenta.';

  @override
  String get spotDetailReportCategoryOtherDescribe =>
      'Describe el problema al elegir «Otro».';

  @override
  String get spotDetailReportCategoryRequired => 'Selecciona una categoría.';

  @override
  String get spotDetailReportSendFailed =>
      'No se pudo enviar el reporte. Inténtalo de nuevo.';

  @override
  String get spotDetailReportCategoryClosed => 'Spot cerrado o eliminado';

  @override
  String get spotDetailReportCategoryInaccurate =>
      'La ubicación o los datos parecen incorrectos';

  @override
  String get spotDetailReportCategoryUnsafe => 'Condiciones inseguras';

  @override
  String get spotDetailReportCategoryNotASpot => 'No es un spot';

  @override
  String get spotDetailReportCategoryOther => 'Otro';

  @override
  String get spotDetailReportCategoryClosedDesc =>
      'El spot se cerró, demolió o eliminó de forma permanente y ya no es accesible. Da más detalles abajo.';

  @override
  String get spotDetailReportCategoryInaccurateDesc =>
      'Algo en este spot parece erróneo: el pin, el nombre, la descripción o la dirección pueden estar mal. Úsalo cuando no sepas cuál es la información correcta. Describe abajo qué parece incorrecto. Si sabes qué cambiar, usa «Sugerir edición» en el menú del spot.';

  @override
  String get spotDetailReportCategoryUnsafeDesc =>
      'El spot se ha vuelto peligroso por estructura, entorno u otros riesgos. Explica abajo qué es inseguro.';

  @override
  String get spotDetailReportCategoryNotASpotDesc =>
      'Solo para casos objetivos: spam, ubicaciones inválidas (p. ej. mar abierto), viviendas privadas, ciudades enteras u entradas claramente inválidas. Para opiniones sobre calidad, usa la valoración. Explica abajo por qué no es un spot.';

  @override
  String get spotDetailReportCategoryOtherDesc =>
      'Cualquier otro problema no cubierto arriba. Descríbelo en el campo de abajo.';

  @override
  String get spotDetailMarkDuplicateTitle => 'Marcar como duplicado';

  @override
  String get spotDetailMarkDuplicateBody =>
      '¿Seguro que quieres marcar este spot como duplicado? Se puede deshacer después.';

  @override
  String get spotDetailMarkDuplicateAddToOriginal =>
      'Elige qué añadir al spot original:';

  @override
  String get spotDetailMarkDuplicatePhotos => 'Fotos';

  @override
  String get spotDetailMarkDuplicateYoutube => 'Enlaces de YouTube';

  @override
  String get spotDetailMarkDuplicateOverwrite =>
      'Elige qué sobrescribir en el spot original (si aplica):';

  @override
  String get spotDetailMarkDuplicateName => 'Nombre';

  @override
  String get spotDetailMarkDuplicateDescription => 'Descripción';

  @override
  String get spotDetailMarkDuplicateLocation => 'Ubicación';

  @override
  String get spotDetailMarkDuplicateSpotAttributes => 'Atributos del spot';

  @override
  String get spotDetailConfirm => 'Confirmar';

  @override
  String get spotDetailPickImagesFailed =>
      'No se pudieron elegir imágenes. Inténtalo de nuevo.';

  @override
  String get spotDetailSelectAtLeastOnePhoto => 'Selecciona al menos una foto';

  @override
  String get spotDetailSuggestPhotosTitle => 'Sugerir fotos';

  @override
  String get spotDetailSuggestPhotosIntro =>
      'Envía fotos para añadir a este spot. Los moderadores las revisarán antes de publicarlas.';

  @override
  String get spotDetailSelectPhotos => 'Seleccionar fotos';

  @override
  String get spotDetailPickPhotos => 'Elegir fotos';

  @override
  String get spotDetailAdditionalDetailsOptional =>
      'Detalles adicionales (opcional)';

  @override
  String get spotDetailAdditionalDetailsHint =>
      'Añade más información sobre estas fotos…';

  @override
  String get spotDetailSuggestPhotosEmailHelper =>
      'Solo te contactaremos por esta sugerencia.';

  @override
  String get spotDetailSuggestPhotosSubmitFailed =>
      'No se pudo enviar la sugerencia de fotos. Inténtalo de nuevo.';

  @override
  String spotDetailSuggestPhotosSubmitError(String error) {
    return 'Error al enviar sugerencia de fotos: $error';
  }

  @override
  String get spotDetailSuggestEditTitle => 'Sugerir edición';

  @override
  String get spotDetailSuggestEditIntro =>
      'Propón cambios en este spot. Los moderadores revisarán tus sugerencias.';

  @override
  String get spotDetailSuggestEditSuggestChange =>
      'Sugiere al menos un cambio.';

  @override
  String get spotDetailSuggestEditSubmitFailed =>
      'No se pudo enviar la sugerencia de edición. Inténtalo de nuevo.';

  @override
  String spotDetailSuggestEditSubmitError(String error) {
    return 'Error al enviar sugerencia de edición: $error';
  }

  @override
  String get spotDetailGeocoding => 'Geocodificando…';

  @override
  String get spotDetailChangeLocationPicked => 'Cambiar ubicación (elegida)';

  @override
  String get spotDetailPickLocationOnMap => 'Elegir otra ubicación en el mapa';

  @override
  String get spotDetailFieldTitle => 'Título';

  @override
  String get spotDetailFieldTitleHint => 'Título del spot';

  @override
  String get spotDetailFieldDescription => 'Descripción';

  @override
  String get spotDetailFieldDescriptionHint => 'Descripción del spot';

  @override
  String get spotDetailFieldSpotAttributes => 'Atributos del spot';

  @override
  String get spotDetailSuggestEditEmailHelper =>
      'Solo te contactaremos por esta sugerencia.';

  @override
  String get spotDetailSuggestEditYoutubeHint =>
      'Sugiere uno o más vídeos de YouTube para este spot. Introduce IDs o URLs (p. ej., dQw4w9WgXcQ o https://www.youtube.com/watch?v=dQw4w9WgXcQ). Arrastra para reordenar.';

  @override
  String get spotDetailMustBeLoggedInToRate =>
      'Debes iniciar sesión para valorar spots';

  @override
  String spotDetailRatingSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Valoración de $count estrellas enviada!',
      one: '¡Valoración de 1 estrella enviada!',
    );
    return '$_temp0';
  }

  @override
  String get spotDetailRatingSubmitFailed =>
      'No se pudo enviar la valoración. Inténtalo de nuevo.';

  @override
  String get spotDetailRatingCleared => 'Valoración eliminada';

  @override
  String get spotDetailRatingClearFailed =>
      'No se pudo eliminar la valoración. Inténtalo de nuevo.';

  @override
  String get spotDetailRatingPublicDisclosure =>
      'Las valoraciones son públicas en este spot y pueden aparecer cerca.';

  @override
  String get spotDetailClearRating => 'Eliminar valoración';

  @override
  String get spotDetailCurrentRatings => 'Quién valoró';

  @override
  String get spotDetailRemoveRaterRating => 'Eliminar valoración';

  @override
  String get spotDetailRemoveRaterRatingTitle => '¿Eliminar esta valoración?';

  @override
  String spotDetailRemoveRaterRatingMessage(String name, String score) {
    return 'Se eliminará la valoración de $name ($score ★) de este spot y se actualizará la valoración media. No se puede deshacer.';
  }

  @override
  String get spotDetailRemoveRaterRatingConfirm => 'Eliminar';

  @override
  String get spotDetailRemoveRaterRatingCancel => 'Cancelar';

  @override
  String get communityAdminRemoveCheckIn => 'Eliminar check-in';

  @override
  String get communityAdminRemoveCheckInTitle => '¿Eliminar este check-in?';

  @override
  String communityAdminRemoveCheckInMessage(String name) {
    return 'Se eliminará el check-in de $name de este spot. No se puede deshacer.';
  }

  @override
  String get communityAdminRemoveTrainingPlan => 'Eliminar sesión planificada';

  @override
  String get communityAdminRemoveTrainingPlanTitle =>
      '¿Eliminar esta sesión planificada?';

  @override
  String communityAdminRemoveTrainingPlanMessage(String name) {
    return 'Se eliminará la sesión planificada de $name de este spot. No se puede deshacer.';
  }

  @override
  String get communityAdminRemoveConfirm => 'Eliminar';

  @override
  String get communityAdminRemoveCancel => 'Cancelar';

  @override
  String get communityAdminRemoveRecentTrainer =>
      'Eliminar check-ins recientes';

  @override
  String get communityAdminRemoveRecentTrainerTitle =>
      '¿Eliminar los check-ins recientes?';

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
          'Se eliminarán los $count check-ins de $name en este spot de los últimos $days días. No se puede deshacer.',
      one:
          'Se eliminará el check-in de $name en este spot de los últimos $days días. No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String communityAdminRemoveRecentTrainerDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins eliminados',
      one: 'Check-in eliminado',
    );
    return '$_temp0';
  }

  @override
  String get communityAdminRemoveRecentTrainerNothing =>
      'No quedan check-ins públicos por eliminar';

  @override
  String get eventInterestAdminRemove => 'Quitar de la lista';

  @override
  String get eventInterestAdminRemoveTitle => '¿Quitar a esta persona?';

  @override
  String eventInterestAdminRemoveMessage(String name, String status) {
    return 'Se quitará a $name ($status) de la lista de este evento. No se puede deshacer.';
  }

  @override
  String get eventInterestAdminRemoved => 'Quitado de la lista';

  @override
  String get eventInterestAdminRemoveFailed => 'No se pudo quitar de la lista';

  @override
  String spotDetailRatingSubmitError(String error) {
    return 'Error al enviar la valoración: $error';
  }

  @override
  String get spotDetailNotExternalSource =>
      'Este spot no proviene de una fuente externa.';

  @override
  String get spotDetailMustBeLoggedInCreateNative =>
      'Debes iniciar sesión para crear un spot nativo.';

  @override
  String get spotDetailCreateNativeDialogTitle => 'Crear spot nativo';

  @override
  String get spotDetailCreateNativeDialogBody =>
      'Se creará un spot nativo basado en este y el actual se marcará como su duplicado. Se copiarán todos los datos (nombre, descripción, ubicación, fotos, enlaces de YouTube y atributos).\n\nNota: los administradores pueden eliminar spots y enlaces de duplicado si hace falta.';

  @override
  String get spotDetailCreateButton => 'Crear';

  @override
  String get spotDetailUnableCreateNativeNow =>
      'No se puede crear un spot nativo ahora.';

  @override
  String get spotDetailFailedCreateNativeSpot =>
      'No se pudo crear el spot nativo';

  @override
  String get spotDetailNativeCreatedDuplicateMarked =>
      'Spot nativo creado y el actual marcado como duplicado.';

  @override
  String get spotDetailFailedMarkDuplicateGeneric =>
      'No se pudo marcar como duplicado';

  @override
  String spotDetailErrorCreatingNativeSpot(String error) {
    return 'Error al crear spot nativo: $error';
  }

  @override
  String get spotDetailUnableMarkDuplicateNow =>
      'No se puede marcar este spot como duplicado ahora.';

  @override
  String get spotDetailAlreadyMarkedDuplicate =>
      'Este spot ya está marcado como duplicado.';

  @override
  String get spotDetailSpotMarkedDuplicateSuccess =>
      'Spot marcado como duplicado.';

  @override
  String spotDetailErrorMarkingDuplicateSpot(String error) {
    return 'Error al marcar como duplicado: $error';
  }

  @override
  String get spotDetailModeratorsOnlyHideUnhide =>
      'Solo moderadores pueden ocultar o mostrar spots.';

  @override
  String get spotDetailHideSpotTitle => 'Ocultar spot';

  @override
  String get spotDetailUnhideSpotTitle => 'Mostrar spot';

  @override
  String get spotDetailHideSpotMessage =>
      'El spot dejará de verse públicamente. No aparecerá en búsquedas ni en el mapa, pero los datos se conservan y pueden mostrarse después.';

  @override
  String get spotDetailUnhideSpotMessage =>
      'El spot volverá a ser público y aparecerá en búsquedas y en el mapa.';

  @override
  String get spotDetailActionHide => 'Ocultar';

  @override
  String get spotDetailActionUnhide => 'Mostrar';

  @override
  String get spotDetailUnableHideUnhideNow =>
      'No se puede ocultar o mostrar este spot ahora.';

  @override
  String get spotDetailSpotHiddenSuccess => 'Spot ocultado.';

  @override
  String get spotDetailSpotUnhiddenSuccess => 'Spot visible de nuevo.';

  @override
  String get spotDetailFailedHideSpot => 'No se pudo ocultar el spot';

  @override
  String get spotDetailFailedUnhideSpot => 'No se pudo mostrar el spot';

  @override
  String spotDetailErrorHidingSpot(String error) {
    return 'Error al ocultar el spot: $error';
  }

  @override
  String spotDetailErrorUnhidingSpot(String error) {
    return 'Error al mostrar el spot: $error';
  }

  @override
  String get spotDetailNotMarkedAsDuplicate =>
      'Este spot no está marcado como duplicado.';

  @override
  String get spotDetailModeratorsOnlyRemoveDuplicateStatus =>
      'Solo moderadores pueden quitar el estado de duplicado.';

  @override
  String get spotDetailRemoveDuplicateDialogBody =>
      'Se quitará el estado de duplicado; el spot ya no se considerará duplicado.\n\n¿Continuar?';

  @override
  String get spotDetailRemoveButton => 'Quitar';

  @override
  String get spotDetailUnableRemoveDuplicateStatusNow =>
      'No se puede quitar el estado de duplicado ahora.';

  @override
  String get spotDetailDuplicateStatusRemovedSuccess =>
      'Estado de duplicado eliminado.';

  @override
  String get spotDetailFailedRemoveDuplicateStatusGeneric =>
      'No se pudo quitar el estado de duplicado';

  @override
  String spotDetailErrorRemovingDuplicateStatus(String error) {
    return 'Error al quitar el estado de duplicado: $error';
  }

  @override
  String get spotDetailCheckingLinkedData => 'Comprobando datos vinculados…';

  @override
  String get spotDetailDeleteSpotDialogTitle => 'Eliminar spot';

  @override
  String get spotDetailDeleteSpotConfirmMessage =>
      '¿Seguro que quieres eliminar este spot? No se puede deshacer.';

  @override
  String get spotDetailLinkedDataHeading => 'Este spot tiene datos vinculados:';

  @override
  String spotDetailLinkedRatingsLine(int count) {
    return '• Valoraciones: $count';
  }

  @override
  String spotDetailLinkedReportsLine(int count) {
    return '• Reportes de spot abiertos: $count';
  }

  @override
  String spotDetailLinkedDuplicatesLine(int count) {
    return '• Spots duplicados: $count';
  }

  @override
  String spotDetailLinkedCheckInsLine(int count) {
    return '• Check-ins: $count';
  }

  @override
  String spotDetailLinkedTrainingPlansLine(int count) {
    return '• Sesiones planificadas: $count';
  }

  @override
  String spotDetailLinkedSpotListsLine(int count) {
    return '• Listas de spots: $count';
  }

  @override
  String spotDetailLinkedEventsLine(int count) {
    return '• Eventos: $count';
  }

  @override
  String spotDetailLinkedVisitedLine(int count) {
    return '• Marcado como «Ya estuve»: $count';
  }

  @override
  String spotDetailLinkedWantToVisitLine(int count) {
    return '• Marcado como «Quiero visitar»: $count';
  }

  @override
  String get spotDetailResolveLinksBeforeDelete =>
      'Resuelve estos vínculos antes de eliminar el spot.';

  @override
  String get spotDetailDeleteCheckFailed =>
      'No se pudo comprobar qué está vinculado a este spot, así que ahora no se puede eliminar. Cierra esto e inténtalo de nuevo.';

  @override
  String get spotDetailDeleteReportsHeading => 'Reportes sobre este spot';

  @override
  String get spotDetailDeleteDoneReportsDontBlock =>
      'Los reportes terminados no impiden eliminarlo.';

  @override
  String get spotDetailDeleteReportStatusNew => 'Nuevo';

  @override
  String get spotDetailDeleteReportStatusReviewing => 'En revisión';

  @override
  String get spotDetailDeleteReportStatusDone => 'Terminado';

  @override
  String get spotDetailDeleteReportCategoryDuplicate => 'Spot duplicado';

  @override
  String get spotDetailDeleteReportCategoryPhotos => 'Sugerencia de fotos';

  @override
  String get spotDetailDeleteReportCategoryEdit => 'Sugerencia de cambios';

  @override
  String spotDetailDeleteReportNamesThisOriginal(String spotName) {
    return 'Reporta $spotName como duplicado de este spot';
  }

  @override
  String get spotDetailDeleteOpenReportQueue => 'Abrir la cola de reportes';

  @override
  String get spotDetailSpotDeletedSuccess => 'Spot eliminado.';

  @override
  String get spotDetailFailedDeleteSpot => 'No se pudo eliminar el spot';

  @override
  String spotDetailErrorDeletingSpot(String error) {
    return 'Error al eliminar el spot: $error';
  }

  @override
  String get spotDetailFlagDuplicateDialogTitle => 'Marcar como duplicado';

  @override
  String get spotDetailFlagDuplicateIntro =>
      'Este spot parece un duplicado de otro. Selecciona el spot original abajo.';

  @override
  String get spotDetailFlagDuplicateWhichQuestion =>
      '¿De qué spot es duplicado?';

  @override
  String get spotDetailDuplicateSearchHint =>
      'Pega la URL del spot o escribe el ID';

  @override
  String get spotDetailSearch => 'Buscar';

  @override
  String get spotDetailNearbySpotsWithin50m => 'Spots cercanos (en ~50 m)';

  @override
  String get spotDetailFoundSpot => 'Spot encontrado';

  @override
  String spotDetailSpotIdLabel(String id) {
    return 'ID del spot: $id';
  }

  @override
  String get spotDetailRemoveSelectionTooltip => 'Quitar selección';

  @override
  String get spotDetailImageFailedToLoad => 'No se pudo cargar la imagen';

  @override
  String get spotDetailClose => 'Cerrar';

  @override
  String spotDetailExpandMoreCount(int count) {
    return '$count más';
  }

  @override
  String get spotDetailSubmit => 'Enviar';

  @override
  String get spotDetailDuplicateReportSelectRequired =>
      'Selecciona el spot del que es duplicado.';

  @override
  String get spotDetailDuplicateSearchEmpty => 'Introduce un ID o URL de spot';

  @override
  String get spotDetailDuplicateInvalidUrl => 'ID o URL de spot no válidos';

  @override
  String get spotDetailDuplicateCannotSelectSelf =>
      'Un spot no puede ser duplicado de sí mismo';

  @override
  String get spotDetailDuplicateSpotNotFound => 'Spot no encontrado';

  @override
  String spotDetailDuplicateFailedLoadSpot(String error) {
    return 'No se pudo cargar el spot: $error';
  }

  @override
  String get sourceDetailsLoadingSource => 'Cargando fuente...';

  @override
  String get sourceDetailsErrorTitle => 'Error';

  @override
  String get sourceDetailsNotFound => 'Fuente no encontrada';

  @override
  String get sourceDetailsTotalSpots => 'Spots totales';

  @override
  String get sourceDetailsFolders => 'Carpetas';

  @override
  String get sourceDetailsGoToSource => 'Ir a la fuente';

  @override
  String get sourceDetailsAdded => 'Añadido';

  @override
  String get sourceDetailsLastImported => 'Última importación';

  @override
  String sourceDetailsRelativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count horas',
      one: 'Hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count minutos',
      one: 'Hace 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get sourceDetailsRelativeJustNow => 'Justo ahora';

  @override
  String get eventSourceDetailsLoadingSource => 'Cargando fuente de eventos...';

  @override
  String get eventSourceDetailsTotalEvents => 'Eventos totales';

  @override
  String exploreEventCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return '$_temp0';
  }

  @override
  String spotTrackingSignInToViewList(String listName) {
    return 'Inicia sesión para ver tu lista «$listName»';
  }

  @override
  String spotTrackingNoSpotsInList(String listName) {
    return 'No hay spots en $listName';
  }

  @override
  String get spotTrackingAddedEmptyHint =>
      'Los spots que añades al mapa aparecen aquí';

  @override
  String get spotTrackingAddedVisibilityUpdateFailed =>
      'No se pudo actualizar la visibilidad de la lista';

  @override
  String get spotTrackingBuiltInListVisibilityUpdateFailed =>
      'No se pudo actualizar la visibilidad de la lista';

  @override
  String get spotTrackingRatedEmptyHint =>
      'Los spots que valoras aparecen aquí';

  @override
  String get spotTrackingAddedListPublicVisibilityHelp =>
      'Visible en tu perfil. También figuras como creador en cada spot.';

  @override
  String get spotTrackingAddedListPrivateVisibilityHelp =>
      'Solo tú ves esta lista. Sigues figurando como creador en cada spot.';

  @override
  String get spotTrackingRatedListPublicVisibilityHelp =>
      'Visible en tu perfil. Tus valoraciones también aparecen en cada spot.';

  @override
  String get spotTrackingRatedListPrivateVisibilityHelp =>
      'Solo tú ves esta lista. Tus valoraciones siguen en cada spot.';

  @override
  String get spotListSaveTooltipSaveList => 'Guardar lista';

  @override
  String get spotListSaveTooltipSavedList => 'Lista guardada';

  @override
  String get spotListSaveSignInTitle => 'Inicia sesión para guardar listas';

  @override
  String get spotListSaveSignInBody =>
      'Guarda la lista de spots de otra persona en tus listas para poder abrirla de nuevo más tarde.';

  @override
  String get spotListSaveSavedToProfile => 'Lista guardada en tus listas';

  @override
  String get spotListSaveCouldNotSaveList => 'No se pudo guardar la lista';

  @override
  String get spotListSaveRemovedFromSavedLists => 'Quitada de listas guardadas';

  @override
  String get spotListSaveCouldNotRemoveList => 'No se pudo quitar la lista';

  @override
  String get spotListSaveActionSaveList => 'Guardar lista';

  @override
  String get spotListSaveActionRemoveFromSaved => 'Quitar de guardadas';

  @override
  String get spotListSaveActionViewSavedLists => 'Ver listas guardadas';

  @override
  String get spotListDetailListNotFoundOrNotAccessible =>
      'Lista no encontrada o no accesible';

  @override
  String get spotListDetailDeleteListTitle => 'Eliminar lista';

  @override
  String spotListDetailDeleteListConfirmation(String name) {
    return '¿Seguro que quieres eliminar \"$name\"? Esta acción no se puede deshacer.';
  }

  @override
  String get spotListDetailDeleteAction => 'Eliminar';

  @override
  String get spotListDetailListDeleted => 'Lista eliminada';

  @override
  String get spotListDetailFailedToDeleteList => 'No se pudo eliminar la lista';

  @override
  String get spotListDetailNoSpotsInThisList => 'No hay spots en esta lista';

  @override
  String get spotListDetailEditListTitle => 'Editar lista';

  @override
  String get spotListEditNameLabel => 'Nombre de la lista *';

  @override
  String get spotListDetailMoreInfoLinkLabel => 'Enlace con más información';

  @override
  String get spotListDetailMoreInfoLinkHint => 'https://…';

  @override
  String get spotListDetailMoreInfoLinkHelper =>
      'Una página en la web con más información sobre esta lista';

  @override
  String get spotListDetailMoreInfoLinkValidationError =>
      'El enlace de más información debe ser una URL válida (http o https), p. ej. example.com o https://example.com/pagina';

  @override
  String get spotListDetailSave => 'Guardar';

  @override
  String get spotListDetailListUpdated => 'Lista actualizada';

  @override
  String get spotListDetailFailedToUpdateList =>
      'No se pudo actualizar la lista';

  @override
  String get spotListDetailVisibilityPublicList => 'Lista pública';

  @override
  String get spotListDetailVisibilityUnlistedList => 'Lista no listada';

  @override
  String get spotListDetailVisibilityPrivateList => 'Lista privada';

  @override
  String get spotListDetailCouldNotOpenProfile => 'No se pudo abrir el perfil';

  @override
  String spotListDetailCreatedPart(String visibility, int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility con $_temp0, creada $date';
  }

  @override
  String get spotListDetailCreatedBySuffix => ' por ';

  @override
  String spotListDetailLastUpdatedPart(String date) {
    return ', y actualizada por última vez $date.';
  }

  @override
  String get spotListDetailMoreInformationOn => 'Más información en ';

  @override
  String get detailExternalLinkCaption => 'Más información';

  @override
  String detailExternalLinkOpenSemantics(String host) {
    return 'Abrir $host';
  }

  @override
  String get spotListDetailCopiedToClipboard =>
      '¡Lista copiada al portapapeles!';

  @override
  String spotListDetailCopyFailed(String error) {
    return 'No se pudo copiar la lista: $error';
  }

  @override
  String get spotListDetailHighlightListOnMap => 'Resaltar lista en el mapa';

  @override
  String get spotListDetailEditListTooltip => 'Editar lista';

  @override
  String get spotListDetailMenuEditList => 'Editar lista';

  @override
  String get spotListDetailMenuManageAccess => 'Gestionar acceso';

  @override
  String get spotListsHubSharedWithMe => 'Compartido conmigo';

  @override
  String spotListsHubSharedPending(String role) {
    return 'Invitación pendiente · $role';
  }

  @override
  String spotListsHubSharedAccepted(String role) {
    return 'Compartido · $role';
  }

  @override
  String get spotListAccessTitle => 'Acceso';

  @override
  String get spotListAccessSubtitle =>
      'Invita a personas por nombre de usuario, id de usuario o URL de perfil.';

  @override
  String get spotListAccessInviteeLabel =>
      'Nombre de usuario, id o URL de perfil';

  @override
  String get spotListAccessInviteeHint =>
      'trainer o https://parkour.spot/user/…';

  @override
  String get spotListAccessInviteeRequired =>
      'Introduce un nombre de usuario, id o URL de perfil';

  @override
  String get spotListAccessRoleEdit => 'Puede editar';

  @override
  String get spotListAccessRoleView => 'Solo ver';

  @override
  String get spotListAccessSendInvite => 'Enviar invitación';

  @override
  String get spotListAccessPeopleTitle => 'Personas con acceso';

  @override
  String get spotListAccessNobodyYet => 'Nadie más tiene acceso todavía';

  @override
  String get spotListAccessStatusPending => 'Pendiente';

  @override
  String get spotListAccessStatusAccepted => 'Aceptada';

  @override
  String get spotListAccessCancelInvite => 'Cancelar invitación';

  @override
  String get spotListAccessRemoveAccess => 'Quitar acceso';

  @override
  String get spotListAccessInviteSent => 'Invitación enviada';

  @override
  String get spotListAccessInviteFailed => 'No se pudo enviar la invitación';

  @override
  String get spotListAccessUpdateFailed => 'No se pudo actualizar el acceso';

  @override
  String get spotListAccessRemovedMember => 'Acceso eliminado';

  @override
  String get spotListAccessLeftList => 'Has salido de esta lista';

  @override
  String get spotListAccessAccept => 'Aceptar';

  @override
  String get spotListAccessDecline => 'Rechazar';

  @override
  String get spotListAccessLeave => 'Salir de la lista';

  @override
  String get spotListAccessAccepted => 'Invitación aceptada';

  @override
  String get spotListAccessDeclined => 'Invitación rechazada';

  @override
  String get spotListAccessNoAccess =>
      'No tienes acceso compartido a esta lista';

  @override
  String get spotListAccessYourPendingInvite =>
      'Tienes una invitación pendiente a esta lista';

  @override
  String spotListAccessYourAccess(String role) {
    return 'Tu acceso: $role';
  }

  @override
  String get featuredSpotListsSectionTitle => 'Listas de spots destacadas';

  @override
  String get spotListFeaturedBadge => 'Lista de spots destacada';

  @override
  String get spotListFeaturedBadgeShort => 'Destacada';

  @override
  String spotListSummaryMeta(String visibility, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility con $_temp0';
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
    return '$visibility con $_temp0 por $name';
  }

  @override
  String get spotListFeaturedTooltip =>
      'Destacada por el equipo de Parkour·Spot para que la comunidad la descubra.';

  @override
  String get spotListFeatureThisList => 'Destacar';

  @override
  String get spotListRemoveFromFeatured => 'Quitar destacado';

  @override
  String get spotListFeaturedUpdated => 'Estado de destacado actualizado';

  @override
  String get spotListFeaturedUpdateFailed =>
      'No se pudo actualizar el estado de destacado';

  @override
  String get spotListFeaturePublicOnlyHint =>
      'Solo las listas públicas se pueden destacar';

  @override
  String get spotOnFeaturedListsTitle => 'En listas destacadas';

  @override
  String get spotListEditDiscardTitle => '¿Descartar cambios?';

  @override
  String get spotListEditDiscardMessage =>
      'Tus ediciones de esta lista se perderán.';

  @override
  String get spotListEditDiscardAction => 'Descartar';

  @override
  String get spotListEditAddSection => 'Añadir sección';

  @override
  String get spotListEditAddSpots => 'Añadir spots';

  @override
  String get spotListEditAddSpotsTooltip => 'Añadir spots a esta sección';

  @override
  String get spotListEditAddSpotsToListTooltip => 'Añadir spots';

  @override
  String get spotListEditNoSpotsInList => 'Aún no hay spots en esta lista';

  @override
  String get spotListEditSectionTitleLabel => 'Título de la sección';

  @override
  String get spotListEditSectionTextLabel => 'Texto de la sección';

  @override
  String get spotListEditAddSectionTitle => 'Añadir título';

  @override
  String get spotListEditEditSectionTooltip => 'Editar sección';

  @override
  String get spotListEditDoneSectionTooltip => 'Listo';

  @override
  String get spotListEditNoSpotsInSection => 'No hay spots en esta sección';

  @override
  String get spotListEditEmptySectionsRemovedOnSave =>
      'Las secciones vacías se eliminarán al guardar';

  @override
  String get spotListEditRemoveSpotTitle => 'Quitar de la lista';

  @override
  String spotListEditRemoveSpotMessage(String name) {
    return '¿Quitar \"$name\" de esta lista?';
  }

  @override
  String get spotListEditRemoveSpotAction => 'Quitar';

  @override
  String get spotListEditRemoveSpotTooltip => 'Quitar de la lista';

  @override
  String get spotListEditAddNoteTooltip => 'Añadir nota';

  @override
  String get spotListEditEditNoteTooltip => 'Editar nota';

  @override
  String get spotListEditNoteLabel => 'Nota para este spot';

  @override
  String get spotListEditRemoveNoteTooltip => 'Quitar nota';

  @override
  String get spotListEditDoneNoteTooltip => 'Listo';

  @override
  String get spotListEditDeleteSectionTooltip => 'Eliminar sección';

  @override
  String get spotListEditDeleteSectionTitle => '¿Eliminar sección?';

  @override
  String get spotListEditDeleteSectionMessage =>
      'Los spots de esta sección se quitarán de la lista.';

  @override
  String get spotListEditDragHandleTooltip => 'Arrastra para reordenar';

  @override
  String get spotListEditVisibilityPublic => 'Pública';

  @override
  String get spotListEditVisibilityUnlisted => 'No listada';

  @override
  String get spotListEditVisibilityPrivate => 'Privada';

  @override
  String get spotListEditVisibilityPublicHelp =>
      'Aparece en tu perfil y es visible para todo el mundo';

  @override
  String get spotListEditVisibilityUnlistedHelp =>
      'Visible con un enlace directo, pero oculta en tu perfil';

  @override
  String get spotListEditVisibilityPrivateHelp =>
      'Solo visible para ti y las personas que invites';

  @override
  String get spotListDetailMenuDeleteList => 'Eliminar lista';

  @override
  String get spotListDetailPageTitle => 'Lista de spots';

  @override
  String get spotListDetailListNotFound => 'Lista no encontrada';

  @override
  String spotListDetailMetaDescriptionFallback(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots de parkour',
      one: '1 spot de parkour',
    );
    return 'Una lista curada de $_temp0 en Parkour·Spot';
  }

  @override
  String detailUpcomingEventLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Próximos eventos',
      one: 'Próximo evento',
    );
    return '$_temp0';
  }

  @override
  String detailUpcomingEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count más',
      one: '1 más',
    );
    return '$_temp0';
  }

  @override
  String get detailUpcomingEventsSheetTitle => 'Eventos';

  @override
  String detailPastEventLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eventos anteriores',
      one: 'Evento anterior',
    );
    return '$_temp0';
  }

  @override
  String detailPastEventsAndMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos anteriores',
      one: '1 evento anterior',
    );
    return '$_temp0';
  }

  @override
  String get detailLinkedEventHappeningLabel => 'En curso';

  @override
  String get detailLinkedEventPastLabel => 'Anterior';

  @override
  String get publicProfilePageTitle => 'Perfil';

  @override
  String get publicProfileShareProfileTooltip => 'Compartir perfil';

  @override
  String get publicProfileErrorLoadingProfile => 'Error al cargar el perfil';

  @override
  String get publicProfilePleaseTryAgainLater => 'Inténtalo de nuevo más tarde';

  @override
  String publicProfileMetaDescription(String name, String defaultDescription) {
    return 'Consulta los spots y listas de parkour de $name en Parkour·Spot — $defaultDescription';
  }

  @override
  String get publicProfileProfileNotFound => 'Perfil no encontrado';

  @override
  String get publicProfileNotFoundOrPrivate =>
      'Este perfil no existe o es privado.';

  @override
  String publicProfileMemberSince(String date) {
    return 'Miembro desde $date';
  }

  @override
  String get publicProfileEditProfileTooltip => 'Editar perfil';

  @override
  String get publicProfileSpotTracking => 'Seguimiento de spots';

  @override
  String get publicProfileNoSpotsYet => 'Aún no hay spots';

  @override
  String get publicProfileAddSpotsFromSpotDetailPages =>
      'Añade spots desde las páginas de detalle del spot';

  @override
  String get publicProfileBeenTo => 'Visitados';

  @override
  String get publicProfileMyCheckInsSubtitle =>
      'Tus sesiones planificadas próximas y tu historial de check-ins';

  @override
  String get myCheckInsSignInPrompt =>
      'Inicia sesión para ver tus check-ins y sesiones planificadas';

  @override
  String get myCheckInsLoadMore => 'Cargar más';

  @override
  String get myCheckInsEmptyTitle =>
      'Aún no hay check-ins ni sesiones planificadas';

  @override
  String get myCheckInsEmptyDescription =>
      'Abre un spot para hacer check-in o planear una sesión. Hasta la hora de fin que configures, otras personas pueden verte como «aquí ahora» en ese spot, salvo que lo mantengas privado.';

  @override
  String get myCheckInsIntro =>
      'Las sesiones planificadas muestran los horarios próximos que programaste en spots. Un check-in registra una visita: cuándo llegaste y hasta cuándo esperas quedarte. Las entradas públicas pueden mostrarte en un spot hasta la hora de fin; las privadas solo las ves tú.';

  @override
  String get myCheckInsUpcomingPlansTitle => 'Próximas sesiones';

  @override
  String get myCheckInsPastCheckInsTitle => 'Check-ins';

  @override
  String get myCheckInsNoCheckInsYet => 'Aún no hay check-ins registrados.';

  @override
  String get myCheckInsCheckInsLoadFailed =>
      'No se pudieron cargar los check-ins.';

  @override
  String get myCheckInsSpotFallback => 'Spot';

  @override
  String get myCheckInsPrivateOnlyYou => 'Privado — solo tú puedes ver esto';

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
  String get publicProfileYours => 'Tus listas de spots';

  @override
  String get publicProfileCreateYourFirstList => 'Crea tu primera lista';

  @override
  String get publicProfileSaved => 'Listas de spots guardadas';

  @override
  String get publicProfilePublicSpotLists => 'Listas públicas de spots';

  @override
  String get publicProfilePublicSpotListsEmpty =>
      'Las listas que hagas públicas aparecen aquí para quien visite tu perfil, igual que los spots que añadiste o valoraste si decides compartirlos.';

  @override
  String get publicProfileManageLists => 'Gestionar listas';

  @override
  String get publicProfileNoSavedListsYet => 'Aún no hay listas guardadas';

  @override
  String get publicProfileSaveListsHint =>
      'Guarda listas que encuentres en las páginas de listas de otros usuarios';

  @override
  String get publicProfileSavedListsUnavailable =>
      'Tus listas guardadas ya no están disponibles o fueron eliminadas.';

  @override
  String get publicProfileListCreatedSuccessfully =>
      'Lista creada correctamente';

  @override
  String get publicProfileChangeProfilePicture => 'Cambiar foto de perfil';

  @override
  String get publicProfileChooseFromGallery => 'Elegir de la galería';

  @override
  String get publicProfileTakePhoto => 'Tomar foto';

  @override
  String get publicProfileRemovePicture => 'Quitar foto';

  @override
  String publicProfileErrorPickingImage(String error) {
    return 'Error al elegir la imagen: $error';
  }

  @override
  String publicProfileErrorTakingPhoto(String error) {
    return 'Error al tomar la foto: $error';
  }

  @override
  String get publicProfileProcessingImage => 'Procesando imagen...';

  @override
  String get publicProfileReadingImage => 'Leyendo imagen...';

  @override
  String get publicProfileUploading => 'Subiendo...';

  @override
  String get publicProfileFinishing => 'Finalizando...';

  @override
  String get publicProfileUpdatingProfile => 'Actualizando perfil...';

  @override
  String get publicProfileProfilePictureUpdatedSuccessfully =>
      'Foto de perfil actualizada correctamente';

  @override
  String get publicProfileFailedToUpdateProfilePicture =>
      'No se pudo actualizar la foto de perfil';

  @override
  String publicProfileErrorUploadingProfilePicture(String error) {
    return 'Error al subir la foto de perfil: $error';
  }

  @override
  String get publicProfileRemoveProfilePicture => 'Quitar foto de perfil';

  @override
  String get publicProfileRemoveProfilePictureConfirmation =>
      '¿Seguro que quieres quitar tu foto de perfil?';

  @override
  String get publicProfileProfilePictureRemovedSuccessfully =>
      'Foto de perfil eliminada correctamente';

  @override
  String get publicProfileFailedToRemoveProfilePicture =>
      'No se pudo eliminar la foto de perfil';

  @override
  String publicProfileErrorRemovingProfilePicture(String error) {
    return 'Error al eliminar la foto de perfil: $error';
  }

  @override
  String get publicProfileProfileCopiedToClipboard =>
      '¡Perfil copiado al portapapeles!';

  @override
  String publicProfileFailedToCopyProfile(String error) {
    return 'No se pudo copiar el perfil: $error';
  }

  @override
  String get yearReviewPageTitle => 'Resumen del año';

  @override
  String get yearReviewCardLoading => 'Preparando la tarjeta…';

  @override
  String get yearReviewAboutTitle => 'Un mapa hecho por quienes entrenan';

  @override
  String yearReviewAboutBody(String name) {
    return 'Parkour·Spot es un mapa abierto y gratuito de spots de parkour de todo el mundo. Cada spot, foto y valoración viene de personas como $name. Añade los lugares donde entrenas para que otros también los encuentren.';
  }

  @override
  String get yearReviewAddSpot => 'Añadir un spot';

  @override
  String yearReviewOwnCardHint(String year) {
    return 'Añade algo antes del 31 de diciembre y tendrás tu propia tarjeta de $year.';
  }

  @override
  String get yearReviewIsThisYou => '¿Eres tú? Inicia sesión';

  @override
  String get yearReviewShareStory => 'Compartir en tu historia';

  @override
  String get yearReviewShareSquare => 'Compartir imagen cuadrada';

  @override
  String get yearReviewCopyLink => 'Copiar enlace';

  @override
  String get yearReviewLinkCopied => 'Enlace copiado';

  @override
  String get yearReviewImageSaved => 'Imagen guardada en tus descargas';

  @override
  String get yearReviewImageFailed =>
      'No se pudo cargar la imagen. Inténtalo de nuevo en un momento.';

  @override
  String get yearReviewOpenMap => 'Abrir el mapa';

  @override
  String yearReviewSeeProfile(String name) {
    return 'Ver el perfil de $name';
  }

  @override
  String yearReviewSpotsTitle(String year) {
    return 'Spots de $year';
  }

  @override
  String yearReviewMoreSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Y $count spots más',
      one: 'Y 1 spot más',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewSoFarNote =>
      'Estas cifras se actualizan hasta el 31 de diciembre. Añade un spot antes y saldrá en tu tarjeta.';

  @override
  String get yearReviewNotFoundTitle => 'No hay resumen del año';

  @override
  String yearReviewNotFoundBody(String year) {
    return 'Este perfil es privado o no tiene aportaciones de $year.';
  }

  @override
  String get yearReviewLoadError =>
      'No se pudo cargar este resumen del año. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get yearReviewRetry => 'Reintentar';

  @override
  String get yearReviewKindSpotAdded => 'Añadido';

  @override
  String get yearReviewKindPhotosAdded => 'Fotos añadidas';

  @override
  String get yearReviewKindSpotImproved => 'Mejorado';

  @override
  String get yearReviewKindCheckIn => 'Entrenó aquí';

  @override
  String get yearReviewKindRated => 'Valorado';

  @override
  String yearReviewBannerOwnTitle(String year) {
    return 'Tu $year en Parkour·Spot';
  }

  @override
  String get yearReviewBannerOwnBody =>
      'Mira los spots a los que diste forma este año y compártelos.';

  @override
  String yearReviewBannerOtherTitle(String name, String year) {
    return 'El $year de $name en Parkour·Spot';
  }

  @override
  String get yearReviewAboutBodyNoName =>
      'Parkour·Spot es un mapa abierto y gratuito de spots de parkour de todo el mundo. Cada spot, foto y valoración viene de gente que entrena, como quien hizo esta tarjeta. Añade los lugares donde entrenas para que otros también los encuentren.';

  @override
  String get yearReviewSeeProfileNoName => 'Ver el perfil';

  @override
  String get yearReviewShareThisCard => 'Compartir esta tarjeta';

  @override
  String yearReviewOwnThanks(String year) {
    return 'Gracias por dar forma al mapa en $year';
  }

  @override
  String get yearReviewOwnPrivateTitle => 'Tu año es privado';

  @override
  String yearReviewOwnPrivateBody(String year) {
    return 'Tu perfil es privado, así que tu $year no tiene página ni tarjeta públicas. Haz público tu perfil en Ajustes para tener una que puedas compartir.';
  }

  @override
  String get yearReviewOpenSettings => 'Abrir ajustes';

  @override
  String yearReviewCardImageLabel(String sentence) {
    return 'Resumen del año: $sentence';
  }

  @override
  String get profileContributionsTitle => 'Contribuciones';

  @override
  String get profileContributionsGroupMap => 'Construir el mapa';

  @override
  String get profileContributionsGroupPeople => 'Reunir a la gente';

  @override
  String get profileContributionsGroupGuide => 'Orientar a otros';

  @override
  String profileContributionsSpotsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots añadidos',
      one: 'spot añadido',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsSpotsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots mejorados',
      one: 'spot mejorado',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsPhotosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fotos añadidas',
      one: 'foto añadida',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'eventos creados',
      one: 'evento creado',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'eventos mejorados',
      one: 'evento mejorado',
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
      other: 'spots valorados',
      one: 'spot valorado',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'listas compartidas',
      one: 'lista compartida',
    );
    return '$_temp0';
  }

  @override
  String get profileContributionsEmptyTitle =>
      'Aquí aparecen tus contribuciones';

  @override
  String get profileContributionsEmptyBody =>
      'Añade un spot, comparte una foto o valora un spot donde entrenas. Todo lo que aportas ayuda a otros a encontrar buenos sitios para entrenar.';

  @override
  String get profileContributionsEmptyAction => 'Añadir un spot';

  @override
  String get publicProfileSettingsTitle => 'Ajustes del perfil';

  @override
  String get publicProfileEmailLabel => 'Correo electrónico';

  @override
  String get publicProfileEmailNotShownHint =>
      'Tu correo electrónico no se muestra públicamente.';

  @override
  String get publicProfileDisplayNameLabel => 'Nombre visible';

  @override
  String get publicProfileNoDisplayNameSet => 'Sin nombre visible';

  @override
  String get publicProfileEditAction => 'Editar';

  @override
  String get publicProfileDisplayNameHint => 'Introduce tu nombre';

  @override
  String publicProfileDisplayNameHelper(int max) {
    return 'Así se mostrará tu nombre a otras personas';
  }

  @override
  String publicProfileDisplayNameMaxLengthError(int max) {
    return 'El nombre visible debe tener como máximo 50 caracteres';
  }

  @override
  String get publicProfileDisplayNameUpdated => 'Nombre visible actualizado';

  @override
  String get publicProfileDisplayNameRemoved => 'Nombre visible eliminado';

  @override
  String get publicProfileDisplayNameUpdateFailed =>
      'No se pudo actualizar el nombre visible';

  @override
  String get publicProfileSaveAction => 'Guardar';

  @override
  String get publicProfileUsernameLabel => 'Nombre de usuario';

  @override
  String get publicProfileNoUsernameSet => 'Sin nombre de usuario';

  @override
  String get publicProfileUsernameHint => 'Introduce un nombre de usuario';

  @override
  String get publicProfileUsernameHelper =>
      'Único y usado en la URL de tu perfil';

  @override
  String get publicProfileUsernameEmpty =>
      'El nombre de usuario no puede estar vacío';

  @override
  String get publicProfileUsernameTaken =>
      'Ese nombre de usuario ya está en uso';

  @override
  String get publicProfileUsernameUpdated => 'Nombre de usuario actualizado';

  @override
  String get publicProfileUsernameUpdateFailed =>
      'No se pudo actualizar el nombre de usuario';

  @override
  String get publicProfileInstagramLabel => 'Instagram';

  @override
  String get publicProfileNoInstagramSet => 'Sin Instagram configurado';

  @override
  String get publicProfileAddAction => 'Añadir';

  @override
  String get publicProfileInstagramLinkLabel => 'Enlace de Instagram';

  @override
  String get publicProfileInstagramLinkHint =>
      'https://instagram.com/tuusuario';

  @override
  String get publicProfileInstagramLinkHelper =>
      'URL completa a tu perfil de Instagram';

  @override
  String get publicProfileInstagramInvalid =>
      'Introduce una URL de Instagram válida';

  @override
  String get publicProfileInstagramRemoved => 'Enlace de Instagram eliminado';

  @override
  String get publicProfileInstagramUpdated => 'Enlace de Instagram actualizado';

  @override
  String get publicProfileInstagramUpdateFailed =>
      'No se pudo actualizar el enlace de Instagram';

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
  String get publicProfilePrivacyTitle => 'Privacidad';

  @override
  String get publicProfilePrivacyPublicLabel => 'Perfil público';

  @override
  String get publicProfilePrivacyPrivateLabel => 'Perfil privado';

  @override
  String get publicProfilePrivacyPublicDescription =>
      'Cualquiera puede ver tu perfil y tus listas públicas.';

  @override
  String get publicProfilePrivacyPrivateDescription =>
      'Solo tú puedes ver tu perfil.';

  @override
  String get publicProfilePrivacyNowPublic => 'Tu perfil ahora es público';

  @override
  String get publicProfilePrivacyNowPrivate => 'Tu perfil ahora es privado';

  @override
  String get publicProfileFailedToUpdateProfilePrivacy =>
      'No se pudo actualizar la privacidad del perfil';

  @override
  String get eventDetailRouteErrorLoading => 'Error al cargar el evento';

  @override
  String get eventDetailRouteTryAgainLater => 'Inténtalo de nuevo más tarde';

  @override
  String get eventDetailRouteNotFound => 'Evento no encontrado';

  @override
  String get eventDetailRouteGoToExplore => 'Ir a Explorar';

  @override
  String get eventDetailStartsLabel => 'Empieza';

  @override
  String get eventDetailEndsLabel => 'Termina';

  @override
  String get eventDetailLocationLabel => 'Ubicación';

  @override
  String get eventDetailOpenInMaps => 'Abrir en mapas';

  @override
  String get eventDetailLinkedSpotsLabel => 'Spots vinculados';

  @override
  String get eventDetailNoLinkedSpots => 'No se encontraron spots vinculados.';

  @override
  String get eventDetailLinkedSpotListsLabel => 'Listas de spots vinculadas';

  @override
  String get eventDetailNoLinkedSpotLists =>
      'No se encontraron listas de spots vinculadas.';

  @override
  String get eventDetailEventSpotsLabel => 'Spots de este evento';

  @override
  String get eventDetailNoEventSpots =>
      'Lista de spots del evento no encontrada.';

  @override
  String get eventDetailEventSpotListViewAll => 'Ver lista de spots';

  @override
  String get eventDetailEventSpotListSeeOnMap => 'Ver en el mapa';

  @override
  String eventDetailEventSpotListMoreSpots(int count) {
    return '+ $count más';
  }

  @override
  String get eventDetailEventSpotLocationsLabel => 'Ubicaciones del evento';

  @override
  String get eventDetailNoEventSpotLocations =>
      'Spots del evento no encontrados.';

  @override
  String get eventDetailEventSpotViewDetails => 'Ver spot';

  @override
  String get adminEventEditTitle => 'Editar evento';

  @override
  String get adminEventEditSave => 'Guardar cambios';

  @override
  String get adminEventExternalSyncWarningTitle =>
      'Evento de calendario externo';

  @override
  String get adminEventExternalSyncWarningBody =>
      'La próxima sincronización puede sobrescribir el título, horario, descripción y ubicación desde el feed externo. Los spots y listas vinculados se gestionan aquí y no se borran al sincronizar.';

  @override
  String get adminEventLinkedSpotListsTitle => 'Listas de spots vinculadas';

  @override
  String get adminEventAddSpotList => 'Añadir lista';

  @override
  String get adminEventNoLinkedSpotLists => 'Aún no hay listas seleccionadas';

  @override
  String get adminSpotListSelectionTitle => 'Seleccionar lista de spots';

  @override
  String get adminSpotListSelectionInputLabel => 'ID de lista o URL';

  @override
  String get adminSpotListSelectionInputHint =>
      'id-lista o https://parkour.spot/list/…';

  @override
  String get adminSpotListSelectionLookup => 'Buscar';

  @override
  String get adminSpotListSelectionSelect => 'Seleccionar';

  @override
  String get adminSpotListSelectionInvalidInput =>
      'Introduce un ID de lista o una URL /list/…';

  @override
  String get adminSpotListSelectionNotFound =>
      'Lista no encontrada o no accesible';

  @override
  String get adminSpotListSelectionPrivateList =>
      'Las listas privadas no se pueden vincular a eventos';

  @override
  String get adminSpotListSelectionLoadFailed => 'No se pudo cargar la lista';

  @override
  String adminSpotListSelectionFoundSubtitle(String visibility, int count) {
    return '$visibility · $count spots';
  }

  @override
  String get spotListSelectionYourLists => 'Tus listas';

  @override
  String get spotListSelectionLookUpOther => 'O busca otra lista';

  @override
  String get spotListSelectionAlreadyLinked => 'Esta lista ya está vinculada';

  @override
  String get eventDetailAdminEditEvent => 'Editar evento';

  @override
  String get eventDetailMenuEditEventSubtitleNative =>
      'Crea primero un evento nativo';

  @override
  String get eventDetailMenuEditEventSubtitleMod => 'Solo moderador';

  @override
  String get eventDetailExternalSourceCannotEdit =>
      'Los eventos de fuentes externas no se pueden editar. Crea primero un evento nativo con «Marcar como duplicado» → «Crear evento nativo».';

  @override
  String get eventDetailSourceLabel => 'Fuente';

  @override
  String get eventDetailAdminMenuTooltip => 'Admin';

  @override
  String get eventDetailStaffMenuTooltip => 'Equipo';

  @override
  String get eventDetailMenuCreateNative => 'Crear evento nativo';

  @override
  String get eventDetailMenuCreateNativeSubtitle => 'Copiar de fuente externa';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleYes =>
      'Enviar fotos para este evento';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleNo =>
      'No disponible para duplicados';

  @override
  String get eventDetailMenuSuggestEditSubtitleYes =>
      'Proponer cambios en este evento';

  @override
  String get eventDetailMenuSuggestEditSubtitleNo =>
      'No disponible para duplicados';

  @override
  String get eventDetailMenuSuggestBlockedUnavailable => 'No disponible ahora';

  @override
  String get eventDetailCreateNativeDialogTitle => 'Crear evento nativo';

  @override
  String get eventDetailCreateNativeDialogBody =>
      'Esto creará un nuevo evento nativo basado en este evento y marcará el evento actual como duplicado. Se copiarán los datos del evento (título, descripción, horario, ubicación, imágenes, sitio web y spots vinculados) al nuevo evento nativo.';

  @override
  String get eventDetailNotExternalSource =>
      'Este evento no proviene de una fuente externa.';

  @override
  String get eventDetailMustBeLoggedInCreateNative =>
      'Debes iniciar sesión para crear un evento nativo.';

  @override
  String get eventDetailUnableCreateNativeNow =>
      'No se puede crear un evento nativo en este momento.';

  @override
  String get eventDetailFailedCreateNative =>
      'No se pudo crear el evento nativo';

  @override
  String get eventDetailNativeCreatedDuplicateMarked =>
      'Evento nativo creado y evento actual marcado como duplicado.';

  @override
  String get eventDetailMarkDuplicateNativeOnlyHint =>
      'Solo se pueden seleccionar eventos nativos. Si necesitas crear un evento nativo a partir de un evento externo, usa «Crear evento nativo» en el menú del evento.';

  @override
  String eventDetailEventCreatedOnDateBy(String date) {
    return 'Evento creado $date por ';
  }

  @override
  String get eventDetailEventCreatedBy => 'Evento creado por ';

  @override
  String eventDetailEventCreatedOnDate(String date) {
    return 'Evento creado $date';
  }

  @override
  String eventDetailEventImportedOnDateFrom(String date) {
    return 'Evento importado $date desde ';
  }

  @override
  String get eventDetailEventImportedFrom => 'Evento importado desde ';

  @override
  String get eventDetailOriginalEventFallback => 'Evento original';

  @override
  String get eventDetailDuplicateBannerTitle => 'Entrada duplicada';

  @override
  String get eventDetailDuplicateBannerBody =>
      'Esta entrada está marcada como duplicado. Abre el evento principal para ver los detalles canónicos.';

  @override
  String get eventDetailLinkedDuplicatesHeading => 'Entradas duplicadas';

  @override
  String get eventDetailMarkDuplicateStaffOnly =>
      'Solo el equipo puede gestionar duplicados de eventos.';

  @override
  String get eventDetailMenuHideEvent => 'Ocultar evento';

  @override
  String get eventDetailMenuHideEventSubtitle => 'Ocultar del público';

  @override
  String get eventDetailMenuUnhideEvent => 'Mostrar evento';

  @override
  String get eventDetailMenuUnhideEventSubtitle =>
      'Volver a mostrar al público';

  @override
  String get eventDetailHiddenBanner =>
      'Este evento está oculto al público. Probablemente ya no existe o no cumple nuestras normas. No aparecerá en búsquedas ni en el mapa.';

  @override
  String get eventDetailModeratorsOnlyHideUnhide =>
      'Solo los moderadores pueden ocultar o mostrar eventos.';

  @override
  String get eventDetailHideEventTitle => 'Ocultar evento';

  @override
  String get eventDetailUnhideEventTitle => 'Mostrar evento';

  @override
  String get eventDetailHideEventMessage =>
      'El evento dejará de verse públicamente. No aparecerá en búsquedas ni en el mapa, pero los datos se conservan y pueden mostrarse después.';

  @override
  String get eventDetailUnhideEventMessage =>
      'El evento volverá a ser público y aparecerá de nuevo en búsquedas y en el mapa.';

  @override
  String get eventDetailUnableHideUnhideNow =>
      'No se puede ocultar o mostrar este evento ahora.';

  @override
  String get eventDetailEventHiddenSuccess => 'Evento ocultado correctamente.';

  @override
  String get eventDetailEventUnhiddenSuccess =>
      'Evento mostrado correctamente.';

  @override
  String get eventDetailFailedHideEvent => 'No se pudo ocultar el evento';

  @override
  String get eventDetailFailedUnhideEvent => 'No se pudo mostrar el evento';

  @override
  String get eventDetailMarkDuplicatePickNativeTitle =>
      'Marcar como duplicado de un evento nativo';

  @override
  String get eventDetailMarkDuplicateSearchHint =>
      'Nombre del evento, URL o ID';

  @override
  String get eventDetailMarkDuplicateNotFoundOrInvalid =>
      'Elige un evento de la lista o introduce un ID válido o un enlace /event/….';

  @override
  String get eventDetailMarkDuplicateTargetNotNative =>
      'Ese evento no es un evento nativo de parkour.spot. Solo los eventos nativos pueden ser el original.';

  @override
  String get eventDetailMarkDuplicateTargetIsDuplicate =>
      'Ese evento ya está marcado como duplicado de otro evento.';

  @override
  String get eventDetailMarkDuplicateUseButton => 'Usar este evento';

  @override
  String get eventDetailMarkDuplicateSuggestionsHeader =>
      'Eventos cercanos en estas fechas';

  @override
  String get eventDetailMarkDuplicateNoSuggestions =>
      'No se encontraron eventos cercanos dentro de una semana de las fechas de este evento.';

  @override
  String get eventDetailDuplicatePickerNativeChip => 'Nativo';

  @override
  String get eventDetailMarkDuplicateSuggestionNotSelectable =>
      'No se puede seleccionar. Crea primero un evento nativo.';

  @override
  String eventDetailMarkDuplicateConfirmBody(String title) {
    return '¿Marcar este evento como duplicado de «$title»?';
  }

  @override
  String get eventDetailMarkDuplicateTitle => 'Marcar como duplicado';

  @override
  String eventDetailMarkDuplicateBody(String title) {
    return '¿Marcar este evento como duplicado de «$title»? Se puede deshacer después.';
  }

  @override
  String get eventDetailMarkDuplicateAddToOriginal =>
      'Elige qué añadir al evento original:';

  @override
  String get eventDetailMarkDuplicatePhotos => 'Fotos';

  @override
  String get eventDetailMarkDuplicateLinkedSpots => 'Spots vinculados';

  @override
  String get eventDetailMarkDuplicateOverwrite =>
      'Elige qué sobrescribir en el evento original (si aplica):';

  @override
  String get eventDetailMarkDuplicateEventTitle => 'Título';

  @override
  String get eventDetailMarkDuplicateDescription => 'Descripción';

  @override
  String get eventDetailMarkDuplicateLocation => 'Ubicación';

  @override
  String get eventDetailMarkDuplicateSchedule => 'Horario';

  @override
  String get eventDetailMarkDuplicateWebsite => 'Sitio web';

  @override
  String get eventDetailMarkDuplicateParkourScoreIds => 'ID de ParkourScore';

  @override
  String get eventDetailMarkDuplicateSuccess =>
      'Evento marcado como duplicado.';

  @override
  String get eventDuplicateChangesTitle => 'Duplicado actualizado';

  @override
  String eventDuplicateChangesBody(String title) {
    return 'Este duplicado cambió después de marcarse como tal. Selecciona valores para copiar a «$title». Aplicar selección copia esos y descarta los no seleccionados. Descartar todo borra todos los cambios sin copiar.';
  }

  @override
  String get eventDuplicateChangesReview => 'Revisar cambios';

  @override
  String get eventDuplicateChangesApply => 'Aplicar selección';

  @override
  String get eventDuplicateChangesDismiss => 'Descartar todo';

  @override
  String get eventDuplicateChangesApplySuccess =>
      'Evento original actualizado.';

  @override
  String get eventDuplicateChangesDismissSuccess =>
      'Cambios del duplicado descartados.';

  @override
  String get eventDuplicateChangesChip => 'Duplicado actualizado';

  @override
  String get eventDuplicateChangesQueueTitle => 'Actualizaciones de duplicados';

  @override
  String get eventDuplicateChangesQueueSubtitle =>
      'Revisa duplicados que cambiaron después de vincularse';

  @override
  String get eventDuplicateChangesQueueEmpty =>
      'No hay eventos duplicados con cambios pendientes';

  @override
  String get eventDuplicateChangesBannerTitle => 'Duplicado actualizado';

  @override
  String get eventDuplicateChangesBannerBody =>
      'Los campos cambiaron después de marcar este evento como duplicado.';

  @override
  String get eventDuplicateChangesMenuItem => 'Revisar cambios del duplicado';

  @override
  String get eventDuplicateChangesMenuSubtitle =>
      'Copia los campos seleccionados al original o descarta todo';

  @override
  String get eventDuplicateChangesFailed =>
      'No se pudieron actualizar los cambios del duplicado';

  @override
  String eventDuplicateChangesPhotosValue(int count) {
    return '$count fotos';
  }

  @override
  String eventDuplicateChangesParkourScoreIdsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ID de ParkourScore',
      one: '1 ID de ParkourScore',
    );
    return '$_temp0';
  }

  @override
  String eventDuplicateChangesLinkedSpotsValue(int count) {
    return '$count spots vinculados';
  }

  @override
  String get eventDuplicateChangesNoValue => '(vacío)';

  @override
  String get spotDuplicateChangesTitle => 'Duplicado actualizado';

  @override
  String spotDuplicateChangesBody(String name) {
    return 'Este duplicado cambió después de marcarse como tal. Selecciona valores para copiar a «$name». Aplicar selección copia esos y descarta los no seleccionados. Descartar todo borra todos los cambios sin copiar.';
  }

  @override
  String get spotDuplicateChangesReview => 'Revisar cambios';

  @override
  String get spotDuplicateChangesApply => 'Aplicar selección';

  @override
  String get spotDuplicateChangesDismiss => 'Descartar todo';

  @override
  String get spotDuplicateChangesApplySuccess => 'Spot original actualizado.';

  @override
  String get spotDuplicateChangesDismissSuccess =>
      'Cambios del duplicado descartados.';

  @override
  String get spotDuplicateChangesChip => 'Duplicado actualizado';

  @override
  String get spotDuplicateChangesQueueTitle => 'Actualizaciones de duplicados';

  @override
  String get spotDuplicateChangesQueueSubtitle =>
      'Revisa duplicados que cambiaron después de vincularse';

  @override
  String get spotDuplicateChangesQueueEmpty =>
      'No hay spots duplicados con cambios pendientes';

  @override
  String get spotDuplicateChangesBannerTitle => 'Duplicado actualizado';

  @override
  String get spotDuplicateChangesBannerBody =>
      'Los campos cambiaron después de marcar este spot como duplicado.';

  @override
  String get spotDuplicateChangesMenuItem => 'Revisar cambios del duplicado';

  @override
  String get spotDuplicateChangesMenuSubtitle =>
      'Copia los campos seleccionados al original o descarta todo';

  @override
  String get spotDuplicateChangesFailed =>
      'No se pudieron actualizar los cambios del duplicado';

  @override
  String spotDuplicateChangesPhotosValue(int count) {
    return '$count fotos';
  }

  @override
  String spotDuplicateChangesYoutubeValue(int count) {
    return '$count enlaces de YouTube';
  }

  @override
  String get spotDuplicateChangesNoValue => '(vacío)';

  @override
  String get duplicateChangesExternal => 'Actualizado en el duplicado';

  @override
  String get duplicateChangesNativeSpot => 'Actual en el original';

  @override
  String get duplicateChangesNativeEvent => 'Actual en el original';

  @override
  String get duplicateChangesSameAsPrevious =>
      'Igual que el anterior en el duplicado';

  @override
  String get duplicateChangesDiffersFromPrevious =>
      'Difiere del anterior en el duplicado';

  @override
  String get duplicateChangesPreviousUnavailable =>
      'Valor anterior del duplicado no disponible';

  @override
  String get duplicateChangesNativeSpotUnavailable =>
      'Spot original no disponible';

  @override
  String get duplicateChangesNativeEventUnavailable =>
      'Evento original no disponible';

  @override
  String get duplicateChangesContentsChanged => 'Contenido modificado';

  @override
  String get duplicateChangesAddress => 'Dirección';

  @override
  String get duplicateChangesCity => 'Ciudad';

  @override
  String get duplicateChangesCountry => 'País';

  @override
  String get duplicateChangesCoordinates => 'Coordenadas';

  @override
  String duplicateChangesPlaceSpot(String name) {
    return 'Spot: $name';
  }

  @override
  String duplicateChangesPlaceSpotList(String name) {
    return 'Lista de spots: $name';
  }

  @override
  String duplicateChangesPlaceMap(String location) {
    return 'Ubicación en el mapa: $location';
  }

  @override
  String get duplicateChangesAccess => 'Acceso';

  @override
  String get duplicateChangesFeatures => 'Características';

  @override
  String get duplicateChangesFacilities => 'Instalaciones';

  @override
  String get duplicateChangesGoodFor => 'Bueno para';

  @override
  String get duplicateChangesStart => 'Inicio';

  @override
  String get duplicateChangesEnd => 'Fin';

  @override
  String get duplicateChangesDateOnly => 'Solo fecha';

  @override
  String get duplicateChangesTimeZone => 'Zona horaria';

  @override
  String get duplicateChangesTimeZoneSource => 'Origen de la zona horaria';

  @override
  String get duplicateChangesYes => 'Sí';

  @override
  String get duplicateChangesNo => 'No';

  @override
  String get spotDuplicateChangesOpenSpot => 'Abrir página del spot';

  @override
  String get eventDetailRemoveDuplicateConfirmBody =>
      '¿Quitar el estado de duplicado de este evento? Dejará de apuntar a otro evento como original.';

  @override
  String get eventDetailRemoveDuplicateSuccess =>
      'Estado de duplicado eliminado.';

  @override
  String get eventDetailCopiedToClipboard => '¡Evento copiado al portapapeles!';

  @override
  String eventDetailShareFailed(String error) {
    return 'Error al compartir evento: $error';
  }

  @override
  String get eventDetailQuickActionSuggestPhoto => 'Sugerir foto';

  @override
  String get eventDetailQuickActionSuggestEdit => 'Sugerir edición';

  @override
  String get eventDetailUnableSuggestNow =>
      'No se pueden sugerir cambios para este evento en este momento.';

  @override
  String get eventDetailCannotSuggestForDuplicate =>
      'No se pueden sugerir cambios para eventos duplicados.';

  @override
  String get eventDetailCannotSuggestForExternal =>
      'No se pueden sugerir cambios para eventos de fuentes externas. Crea primero un evento nativo.';

  @override
  String get eventDetailThanksPhotoSuggestion =>
      '¡Gracias! Tu sugerencia de fotos se ha enviado para revisión.';

  @override
  String get eventDetailThanksEditSuggestion =>
      '¡Gracias! Tu sugerencia de edición se ha enviado para revisión.';

  @override
  String get eventDetailMenuFlagDuplicate => 'Marcar como duplicado';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleYes =>
      'Este evento es un duplicado';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleNo =>
      'Ya marcado como duplicado';

  @override
  String get eventDetailFlagDuplicateDialogTitle => 'Marcar como duplicado';

  @override
  String get eventDetailFlagDuplicateIntro =>
      'Este evento parece un duplicado de otro. Selecciona el evento original abajo.';

  @override
  String get eventDetailFlagDuplicateWhichQuestion =>
      '¿De qué evento es duplicado?';

  @override
  String get eventDetailFlagDuplicateSuggestionsHeader =>
      'Eventos cercanos en estas fechas';

  @override
  String get eventDetailThanksDuplicateSuggestion =>
      '¡Gracias! Tu sugerencia de duplicado se ha enviado para revisión.';

  @override
  String get eventDetailUnableFlagDuplicate =>
      'No se puede marcar este evento como duplicado ahora.';

  @override
  String get eventDetailDuplicateReportSelectRequired =>
      'Selecciona el evento original.';

  @override
  String get eventReportQueueDuplicateSuggestion => 'Sugerencia de duplicado';

  @override
  String get eventReportQueueApproveDuplicate => 'Aprobar enlace de duplicado';

  @override
  String get eventReportQueueOpenOriginalEvent =>
      'Abrir evento original sugerido';

  @override
  String get eventDuplicateApprovalExternalOriginalHint =>
      'El usuario sugirió un evento de una fuente externa. Elige el evento nativo de parkour.spot como original canónico.';

  @override
  String get eventDuplicateApprovalPickNativeTitle =>
      'Elige el evento nativo como original canónico.';

  @override
  String get eventDetailSuggestPhotosTitle => 'Sugerir fotos';

  @override
  String get eventDetailSuggestPhotosIntro =>
      'Sube fotos para este evento. Los moderadores revisarán tu sugerencia.';

  @override
  String get eventDetailSuggestPhotosPickRequired => 'Añade al menos una foto.';

  @override
  String get eventDetailSuggestPhotosSubmitFailed =>
      'No se pudo enviar la sugerencia de fotos. Inténtalo de nuevo.';

  @override
  String eventDetailSuggestPhotosSubmitError(String error) {
    return 'Error al enviar sugerencia de fotos: $error';
  }

  @override
  String get eventDetailSuggestEditTitle => 'Sugerir edición';

  @override
  String get eventDetailSuggestEditIntro =>
      'Propón actualizaciones para este evento. Los moderadores revisarán tu sugerencia.';

  @override
  String get eventDetailSuggestEditNoChanges => 'Sugiere al menos un cambio.';

  @override
  String get eventDetailSuggestEditSubmitFailed =>
      'No se pudo enviar la sugerencia de edición. Inténtalo de nuevo.';

  @override
  String eventDetailSuggestEditSubmitError(String error) {
    return 'Error al enviar sugerencia de edición: $error';
  }

  @override
  String get eventSuggestionApprovalTitle => 'Revisar sugerencia de evento';

  @override
  String get eventSuggestionCannotApproveExternalTitle =>
      'No se puede aprobar la sugerencia';

  @override
  String eventSuggestionCannotApproveExternalBody(String sourceName) {
    return 'El evento seleccionado proviene de una fuente externa ($sourceName). Las sugerencias solo pueden aprobarse para eventos nativos.\n\nPara aprobar esta sugerencia, crea primero un evento nativo desde el menú del evento.';
  }

  @override
  String get eventSuggestionCannotApproveDuplicateTitle =>
      'No se puede aprobar la sugerencia';

  @override
  String get eventSuggestionCannotApproveDuplicateBody =>
      'El evento seleccionado es un duplicado de otro evento. Las sugerencias solo pueden aprobarse para el evento original nativo.\n\nSelecciona el evento original abajo.';

  @override
  String get eventSuggestionTargetEventLabel => 'Evento objetivo';

  @override
  String eventSuggestionCurrentEventLabel(String title) {
    return 'Evento reportado: $title';
  }

  @override
  String eventSuggestionOriginalEventLabel(String title) {
    return 'Evento original: $title';
  }

  @override
  String eventSuggestionReportedEventDuplicateSubtitle(String title) {
    return 'El evento reportado (duplicado de $title)';
  }

  @override
  String eventSuggestionReportedEventExternalSubtitle(String sourceName) {
    return 'El evento reportado (de $sourceName)';
  }

  @override
  String get eventSuggestionReportedEventSubtitle => 'El evento reportado';

  @override
  String eventSuggestionOriginalEventExternalSubtitle(String sourceName) {
    return 'El evento original (de $sourceName)';
  }

  @override
  String get eventSuggestionOriginalEventRecommendedSubtitle =>
      'El evento original (recomendado)';

  @override
  String get eventSuggestionModeratorNotesLabel => 'Comentario (opcional)';

  @override
  String get eventSuggestionModeratorNotesHint =>
      'Documenta por qué aprobaste o rechazaste esta sugerencia…';

  @override
  String get eventSuggestionApproveButton => 'Aprobar sugerencia';

  @override
  String get eventSuggestionApprovalFailed =>
      'No se pudo aprobar esta sugerencia de evento.';

  @override
  String eventSuggestionApprovalSuccess(String eventId) {
    return 'Aprobada y aplicada al evento $eventId.';
  }

  @override
  String get eventSuggestionChangedFieldsTitle => 'Cambios sugeridos';

  @override
  String get eventSuggestionLocationRemoved => 'Eliminar ubicación';

  @override
  String eventSuggestionLinkedSpotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots vinculados',
      one: '1 spot vinculado',
      zero: 'Sin spots vinculados',
    );
    return '$_temp0';
  }

  @override
  String get locationReviewCurrentLabel => 'Actual';

  @override
  String get locationReviewSuggestedLabel => 'Sugerido';

  @override
  String get locationSuggestionReviewHint =>
      'Revisa la ubicación sugerida en el mapa de abajo.';

  @override
  String get editSpotYoutubeSectionTitle => 'Enlaces de YouTube';

  @override
  String get editSpotYoutubeAddTooltip => 'Añadir enlace de YouTube';

  @override
  String get editSpotYoutubeHint =>
      'Introduce IDs o URLs de YouTube (p. ej., dQw4w9WgXcQ o https://www.youtube.com/watch?v=dQw4w9WgXcQ). Arrastra para reordenar.';

  @override
  String get editSpotYoutubeEmpty =>
      'No hay enlaces de YouTube. Pulsa + para añadir uno.';

  @override
  String editSpotYoutubeLinkLabel(int index) {
    return 'Enlace de YouTube $index';
  }

  @override
  String get editSpotYoutubeLinkHint => 'Introduce el ID o la URL de YouTube';

  @override
  String get editSpotYoutubeRemoveTooltip => 'Quitar enlace de YouTube';

  @override
  String get editSpotYoutubeReorderTooltip => 'Reordenar enlace de YouTube';

  @override
  String get editSpotYoutubeThumbnailSemanticLabel => 'Miniatura de YouTube';

  @override
  String get editSuggestionYoutubeEffectHint =>
      'Al aceptar se añade el enlace de YouTube a este spot y la miniatura del vídeo a sus fotos.';

  @override
  String get editSuggestionYoutubeToAddHeading => 'Vídeos para añadir';

  @override
  String get editSuggestionYoutubeExistingHeading => 'Ya en este spot';

  @override
  String get editSuggestionYoutubeOutcomes =>
      'Añade enlace de vídeo y miniatura del spot';

  @override
  String get editSuggestionYoutubeOpenLink => 'Abrir en YouTube';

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
      'Para quienes empiezan juntos y terminan juntos';

  @override
  String get splashSloganLeaveSpotBetter =>
      'Para quienes dejan su spot mejor de lo que lo encontraron';

  @override
  String get splashSloganStrongToBeUseful =>
      'Para quienes son fuertes para ser útiles';

  @override
  String get splashSloganTrainToLast => 'Para quienes entrenan para durar';

  @override
  String get splashSloganStrongBodyStrongMind =>
      'Para quienes entrenan un cuerpo fuerte y una mente fuerte';

  @override
  String get splashSloganObstaclesIntoPaths =>
      'Para quienes convierten los obstáculos en caminos';

  @override
  String get legalPrivacyPolicy => 'Política de privacidad';

  @override
  String get legalPrivacyPolicyLink => 'política de privacidad';

  @override
  String legalSignInNotice(String terms, String policy) {
    return 'Al continuar, aceptas nuestros $terms y nuestra $policy.';
  }

  @override
  String get legalTermsOfUse => 'Términos de uso';

  @override
  String get legalTermsOfUseLink => 'términos de uso';

  @override
  String get settingsTermsOfUseSubtitle => 'Las reglas para usar Parkour·Spot';

  @override
  String get settingsPrivacyCardTitle => 'Términos, privacidad y tus datos';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'Qué recopilamos y quién puede verlo';

  @override
  String get settingsDeleteAccountTitle => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Eliminar tu cuenta y tus datos para siempre';

  @override
  String get parkourScoreCardUpcoming =>
      'Las puntuaciones estarán en directo en ParkourScore';

  @override
  String get parkourScoreCardLive =>
      'Ver las puntuaciones en directo en ParkourScore';

  @override
  String get parkourScoreCardFinished => 'Ver los resultados en ParkourScore';

  @override
  String get parkourScoreLiveLabel => 'En directo';

  @override
  String parkourScoreCompetitionLabel(int number) {
    return 'Competición $number';
  }

  @override
  String get supaTakeoverCardUpcoming =>
      'Los retos estarán en directo en SUPA Takeover';

  @override
  String supaTakeoverCardLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver los $count retos en directo en SUPA Takeover',
      one: 'Ver el reto en directo en SUPA Takeover',
      zero: 'Ver los retos en directo en SUPA Takeover',
    );
    return '$_temp0';
  }

  @override
  String supaTakeoverCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver los $count retos en SUPA Takeover',
      one: 'Ver el reto en SUPA Takeover',
      zero: 'Ver los retos en SUPA Takeover',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterResolveAction => 'Resolver';

  @override
  String get eventClusterTitle => 'Resolver duplicados';

  @override
  String get eventClusterEditTitle => 'Editar resultado';

  @override
  String get eventClusterUseEdits => 'Usar estos cambios';

  @override
  String get eventClusterCandidatesHeading => '¿El mismo evento?';

  @override
  String get eventClusterCandidatesHint =>
      'Los eventos marcados se convierten en uno. Las coincidencias probables ya están marcadas.';

  @override
  String get eventClusterOtherEventsHeading => 'Otros eventos en estas fechas';

  @override
  String get eventClusterNoCandidates =>
      'No se encontraron otros eventos en estas fechas. Aún puedes editar el resultado abajo.';

  @override
  String get eventClusterThisEvent => 'Este evento';

  @override
  String get eventClusterNativeBadge => 'Nativo';

  @override
  String get eventClusterHiddenBadge => 'Oculto';

  @override
  String get eventClusterPastBadge => 'Pasado';

  @override
  String get eventClusterReasonSameStart => 'Mismo inicio';

  @override
  String get eventClusterReasonOverlappingDates => 'Fechas superpuestas';

  @override
  String get eventClusterReasonSameSpot => 'Mismo spot';

  @override
  String get eventClusterReasonSameList => 'Misma lista de spots';

  @override
  String get eventClusterReasonSameWebsite => 'Mismo sitio web';

  @override
  String get eventClusterReasonSameParkourScore =>
      'Mismo evento de ParkourScore';

  @override
  String get eventClusterReasonSimilarTitle => 'Título similar';

  @override
  String eventClusterDistanceKm(String distance) {
    return 'a $distance km';
  }

  @override
  String eventClusterDistanceM(String distance) {
    return 'a $distance m';
  }

  @override
  String get eventClusterBaseHeading => 'Evento nativo que se conserva';

  @override
  String get eventClusterFieldsHeading => 'Elige qué conservar';

  @override
  String get eventClusterFieldsLocked =>
      'Editaste el resultado, así que estas opciones están bloqueadas. Descarta tus cambios para modificarlas.';

  @override
  String eventClusterAllAgree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los $count coinciden',
      two: 'Ambos coinciden',
      one: 'Solo un valor',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterNoPhotos => 'Ninguno de estos eventos tiene fotos';

  @override
  String eventClusterPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
      zero: 'Sin fotos',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots vinculados',
      one: '1 spot vinculado',
    );
    return '$_temp0';
  }

  @override
  String eventClusterWhereSpotsNamed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots más',
      one: '1 spot más',
    );
    return '$name y $_temp0';
  }

  @override
  String eventClusterWhereLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listas de spots',
      one: '1 lista de spots',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPreviewHeading => 'Resultado';

  @override
  String get eventClusterEdit => 'Editar';

  @override
  String get eventClusterDiscardEdits => 'Descartar cambios';

  @override
  String get eventClusterEditedBadge => 'Editado';

  @override
  String eventClusterPlanUpdate(String title) {
    return 'Actualiza el evento nativo «$title».';
  }

  @override
  String get eventClusterPlanCreate => 'Crea un nuevo evento nativo.';

  @override
  String eventClusterPlanDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos pasan a ser sus duplicados y quedan revisados.',
      one: '1 evento pasa a ser su duplicado y queda revisado.',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPlanReviewOnly =>
      'Marca este evento como revisado. No cambia nada más.';

  @override
  String get eventClusterNotifyYes => 'Se notificará a los usuarios cercanos.';

  @override
  String get eventClusterNotifyAlready =>
      'Los usuarios cercanos ya saben de este evento, así que no habrá nueva notificación.';

  @override
  String get eventClusterNotifyNone =>
      'Sin notificación: los eventos pasados u ocultos nunca se anuncian.';

  @override
  String get eventClusterApplyReviewed => 'Marcar como revisado';

  @override
  String get eventClusterApplyCreate => 'Crear evento nativo';

  @override
  String get eventClusterApplyUpdate => 'Actualizar evento nativo';

  @override
  String eventClusterApplyMerge(int count) {
    return 'Fusionar $count eventos';
  }

  @override
  String get eventClusterApplying => 'Guardando…';

  @override
  String eventClusterDoneCreated(String title) {
    return '«$title» creado';
  }

  @override
  String eventClusterDoneUpdated(String title) {
    return '«$title» actualizado';
  }

  @override
  String eventClusterDoneReviewed(String title) {
    return '«$title» marcado como revisado';
  }

  @override
  String get eventClusterStale =>
      'Estos eventos cambiaron desde que abriste la página. Se han recargado; revisa tus opciones e inténtalo de nuevo.';

  @override
  String get eventClusterLoadError =>
      'No se pudo cargar este evento. Vuelve e inténtalo de nuevo.';

  @override
  String get deleteAccountDialogTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountDialogDeleted =>
      'Eliminamos tu perfil, tus spots y listas guardados, check-ins, sesiones planificadas, ajustes y notificaciones.';

  @override
  String get deleteAccountDialogKept =>
      'Los spots, fotos, eventos, valoraciones y listas públicas que añadiste se quedan en el mapa, sin tu nombre.';

  @override
  String get deleteAccountDialogIrreversible => 'No se puede deshacer.';

  @override
  String get deleteAccountMoreInfo => 'Qué se elimina y qué se queda';

  @override
  String get deleteAccountPasswordPrompt =>
      'Introduce tu contraseña para confirmar.';

  @override
  String get deleteAccountPasswordLabel => 'Contraseña';

  @override
  String get deleteAccountGooglePrompt =>
      'Para confirmar, vuelve a iniciar sesión con Google.';

  @override
  String get deleteAccountApplePrompt =>
      'Para confirmar, vuelve a iniciar sesión con Apple. También quitamos Parkour·Spot de las apps que usan «Iniciar sesión con Apple» en tu Apple ID.';

  @override
  String get deleteAccountConfirmButton => 'Eliminar cuenta';

  @override
  String get deleteAccountCancel => 'Cancelar';

  @override
  String get deleteAccountWrongPassword =>
      'La contraseña no es correcta. Inténtalo de nuevo.';

  @override
  String get deleteAccountReauthFailed =>
      'No pudimos confirmar que eres tú. Inténtalo de nuevo.';

  @override
  String get deleteAccountAdminError =>
      'Las cuentas de administrador no se pueden eliminar aquí. Pide primero a otro administrador que te quite el rol.';

  @override
  String get deleteAccountRecentLoginError =>
      'Cierra sesión, vuelve a iniciarla e inténtalo otra vez.';

  @override
  String get deleteAccountFailed =>
      'No se pudo eliminar tu cuenta. Inténtalo de nuevo.';

  @override
  String get deleteAccountDeleting => 'Eliminando tu cuenta…';

  @override
  String get deleteAccountDone => 'Tu cuenta se ha eliminado.';

  @override
  String get loginWelcomeBack => '¡Hola de nuevo!';

  @override
  String get loginCreateAccountHeading => 'Crea tu cuenta';

  @override
  String get loginAccountExistsNotice =>
      'Ya tienes una cuenta con este correo. Inicia sesión abajo o continúa con Google si te registraste así.';

  @override
  String get loginNewsletterTitle =>
      'Envíame un correo de vez en cuando, como mi resumen del año';

  @override
  String get loginNewsletterSubtitle =>
      'Sin spam. Puedes cambiarlo cuando quieras en Ajustes.';

  @override
  String get loginContinueWithApple => 'Continuar con Apple';

  @override
  String get loginContinueWithGoogle => 'Continuar con Google';

  @override
  String get loginSigningIn => 'Iniciando sesión…';

  @override
  String get loginOr => 'O';

  @override
  String get loginDisplayNameLabel => 'Nombre visible';

  @override
  String get loginDisplayNameRequired => 'Introduce tu nombre visible';

  @override
  String get loginEmailLabel => 'Correo electrónico';

  @override
  String get loginEmailRequired => 'Introduce tu correo electrónico';

  @override
  String get loginEmailInvalid => 'Introduce un correo electrónico válido';

  @override
  String get loginPasswordLabel => 'Contraseña';

  @override
  String get loginPasswordRequired => 'Introduce tu contraseña';

  @override
  String loginPasswordTooShort(int minLength) {
    return 'La contraseña debe tener al menos $minLength caracteres';
  }

  @override
  String get loginPleaseWait => 'Espera…';

  @override
  String get loginLogInButton => 'Iniciar sesión';

  @override
  String get loginSignUpButton => 'Crear cuenta';

  @override
  String get loginSwitchToSignUp => '¿No tienes cuenta? Regístrate';

  @override
  String get loginSwitchToLogIn => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get loginForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get loginResetPasswordTitle => 'Restablecer contraseña';

  @override
  String get loginResetPasswordSent =>
      'Si la dirección existe, te hemos enviado un correo para restablecer la contraseña.';

  @override
  String get loginResetPasswordFailed =>
      'No se pudo enviar el correo. Inténtalo de nuevo.';

  @override
  String get loginCancel => 'Cancelar';

  @override
  String get loginSend => 'Enviar';

  @override
  String get loginSuccess => '¡Sesión iniciada!';

  @override
  String get loginGoogleSuccess => '¡Sesión iniciada con Google!';

  @override
  String get loginGoogleFailed =>
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get loginAppleSuccess => '¡Sesión iniciada con Apple!';

  @override
  String get loginAppleFailed =>
      'No se pudo iniciar sesión con Apple. Inténtalo de nuevo.';

  @override
  String get loginAppleAccountExists =>
      'Ya existe una cuenta con este correo. Inicia sesión con Google o con tu correo y contraseña.';

  @override
  String get loginNotVerifiedYet =>
      'Aún no está verificado. Haz clic en el enlace del correo que te enviamos y vuelve a intentarlo.';

  @override
  String get loginVerifyTitle => 'Revisa tu bandeja de entrada';

  @override
  String loginVerifyBody(String email) {
    return 'Para verificar tu dirección, haz clic en el enlace del correo que enviamos a $email. Luego vuelve aquí.';
  }

  @override
  String get loginVerifyWaiting =>
      'Continuaremos automáticamente cuando lo hayas verificado, o inicia sesión abajo. ¿No te ha llegado? Revisa la carpeta de spam.';

  @override
  String get loginVerifyResend => 'Reenviar correo';

  @override
  String loginVerifyResendCountdown(int seconds) {
    return 'Reenviar correo ($seconds s)';
  }

  @override
  String get loginVerifyUseDifferentEmail => 'Usar otro correo';

  @override
  String get loginVerifySuccess =>
      'Correo verificado. ¡Te damos la bienvenida a Parkour·Spot!';

  @override
  String get loginVerifyResendNeedsLogin =>
      'Primero inicia sesión abajo y luego podremos enviarte un enlace nuevo.';

  @override
  String loginVerifyResent(String email) {
    return 'Hemos enviado un enlace nuevo a $email.';
  }

  @override
  String get loginVerifyResendFailed =>
      'No se pudo enviar el correo. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get loginErrorWrongCredentials =>
      'El correo o la contraseña no son correctos.';

  @override
  String get loginErrorInvalidEmail =>
      'Ese correo no parece correcto. Revísalo e inténtalo de nuevo.';

  @override
  String get loginErrorWeakPassword => 'Elige una contraseña más segura.';

  @override
  String get loginErrorUserDisabled => 'Esta cuenta se ha desactivado.';

  @override
  String get loginErrorTooManyRequests =>
      'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get loginErrorNetwork =>
      'Sin conexión. Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get loginErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get loginShowPassword => 'Mostrar contraseña';

  @override
  String get loginHidePassword => 'Ocultar contraseña';

  @override
  String get deleteAccountShowPassword => 'Mostrar contraseña';

  @override
  String get deleteAccountHidePassword => 'Ocultar contraseña';

  @override
  String get draftsTitle => 'Borradores';

  @override
  String get draftsSignInPrompt => 'Inicia sesión para ver tus borradores';

  @override
  String get draftsEmptyTitle => 'No hay borradores';

  @override
  String get draftsEmptyDescription =>
      '¿Aún no puedes enviar un spot o un evento? Guárdalo como borrador y termínalo aquí más tarde. Solo tú ves tus borradores.';

  @override
  String get draftsLoadFailed => 'No se pudieron cargar tus borradores.';

  @override
  String get draftsUntitledEvent => 'Evento sin título';

  @override
  String get draftsUntitledSpot => 'Spot sin nombre';

  @override
  String draftsMissing(String items) {
    return 'Falta: $items';
  }

  @override
  String get draftsMissingTitle => 'título';

  @override
  String get draftsMissingName => 'nombre';

  @override
  String get draftsMissingDate => 'fecha';

  @override
  String get draftsMissingLocation => 'ubicación';

  @override
  String get draftsMissingPhoto => 'foto';

  @override
  String get draftsReady => 'Listo para enviar';

  @override
  String get draftsDatePassed => 'La fecha ya pasó';

  @override
  String draftsCreatedBy(String name) {
    return 'Añadido por $name';
  }

  @override
  String get draftsDeleteTooltip => 'Eliminar borrador';

  @override
  String get draftsDeleteTitle => '¿Eliminar este borrador?';

  @override
  String get draftsDeleteMessage =>
      'También se eliminan sus fotos. Esta acción no se puede deshacer.';

  @override
  String get draftsDeleteConfirm => 'Eliminar';

  @override
  String get draftsDeleteFailed =>
      'No se pudo eliminar el borrador. Inténtalo de nuevo.';

  @override
  String get draftEditTitle => 'Editar borrador';

  @override
  String get draftNotFound => 'Este borrador ya no existe.';

  @override
  String get draftLoadFailed => 'No se pudo abrir el borrador.';

  @override
  String get draftSaveButton => 'Guardar borrador';

  @override
  String get draftSaving => 'Guardando borrador…';

  @override
  String get draftSaved => 'Borrador guardado. Solo tú puedes verlo.';

  @override
  String get draftSavedOffline =>
      'Borrador guardado en este dispositivo. Se sincronizará cuando vuelvas a tener conexión.';

  @override
  String get draftSaveFailed =>
      'No se pudo guardar el borrador. Inténtalo de nuevo.';

  @override
  String get draftPhotosSaveFailed =>
      'El borrador está guardado, pero no todas sus fotos. Quédate en esta página e inténtalo de nuevo.';

  @override
  String get draftLeaveTitle => '¿Guardar como borrador?';

  @override
  String get draftLeaveMessage =>
      'Puedes terminarlo más tarde. Solo tú ves tus borradores.';

  @override
  String get draftLeaveKeepEditing => 'Seguir editando';

  @override
  String get draftLeaveDiscard => 'Descartar cambios';

  @override
  String get addEventDateRequired => 'Elige una fecha.';

  @override
  String draftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count borradores',
      one: '$count borrador',
    );
    return '$_temp0';
  }
}
