// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get tabExplore => 'Explorar';

  @override
  String get tabAdd => 'Adicionar';

  @override
  String get tabAccount => 'Conta';

  @override
  String get profileSettingsTitle => 'Definições';

  @override
  String get profileSettingsSubtitle => 'Idioma e locais do seu interesse';

  @override
  String get profileSettingsLanguageLabel => 'Idioma';

  @override
  String get profileSettingsLanguageDescription =>
      'Escolha um idioma ou use o do dispositivo.';

  @override
  String get profileLanguageSystemDefault =>
      'Automático (inglês se não for compatível)';

  @override
  String get profileLoadErrorDefault => 'Não foi possível carregar o perfil.';

  @override
  String get profileRefreshPage => 'Atualizar página';

  @override
  String get profileRetry => 'Tentar novamente';

  @override
  String get profileSignInTitle => 'Inicie sessão para aceder à sua conta';

  @override
  String get profileSignInSubtitle =>
      'Inicie sessão para gerir os seus spots e avaliar locais.';

  @override
  String get profileSignInButton => 'Iniciar sessão';

  @override
  String get profileOrDivider => 'OU';

  @override
  String get profileCreateAccount => 'Criar uma conta';

  @override
  String get profileDefaultDisplayName => 'Utilizador';

  @override
  String get profileViewEditSubtitle => 'Ver e editar o seu perfil';

  @override
  String get accountSpotListsSubtitle =>
      'Quero visitar, já visitei, spots que adicionaste e listas que crias ou guardas';

  @override
  String get mySpotsTitle => 'Os meus spots';

  @override
  String get myActivitiesTitle => 'As minhas atividades';

  @override
  String get accountMyActivitiesSubtitle =>
      'Eventos a que vais, sessões planeadas e sincronização com o calendário';

  @override
  String get myActivitiesHubSignInPrompt =>
      'Inicia sessão para veres os teus eventos e sessões';

  @override
  String get mySessionsTitle => 'As minhas sessões';

  @override
  String get myEventsTitle => 'Os meus eventos';

  @override
  String get accountMyEventsSubtitle =>
      'Eventos a que vais ou em que tens interesse';

  @override
  String get eventInterestGoing => 'Vou';

  @override
  String get eventInterestInterested => 'Interessado';

  @override
  String get eventInterestAttended => 'Compareci';

  @override
  String eventInterestGoingLabel(int count) {
    return 'Vou ($count)';
  }

  @override
  String eventInterestInterestedLabel(int count) {
    return 'Interessado ($count)';
  }

  @override
  String eventInterestAttendedLabel(int count) {
    return 'Compareci ($count)';
  }

  @override
  String get eventInterestDisclaimer =>
      'Não é uma inscrição — as marcas são públicas neste evento.';

  @override
  String get eventInterestDisclaimerPast =>
      'Não é uma inscrição — só quem marcou que compareceu ou esteve interessado.';

  @override
  String get eventInterestPeopleTitle => 'Quem vem';

  @override
  String get eventInterestPeopleTitlePast => 'Quem esteve lá';

  @override
  String eventInterestPeopleSubtitle(int going, int interested) {
    return '$going vão · $interested interessados';
  }

  @override
  String eventInterestPeopleSubtitlePast(int going, int interested) {
    return '$going compareceram · $interested interessados';
  }

  @override
  String eventInterestPeopleStripLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas · ver quem vem',
      one: '1 pessoa · ver quem vem',
    );
    return '$_temp0';
  }

  @override
  String eventInterestPeopleStripLabelPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas · ver quem esteve lá',
      one: '1 pessoa · ver quem esteve lá',
    );
    return '$_temp0';
  }

  @override
  String get eventInterestPeopleViewAll => 'Ver todos';

  @override
  String get eventInterestPeopleEmpty => 'Ainda ninguém marcou interesse.';

  @override
  String get eventInterestPeopleLoadError =>
      'Não foi possível carregar quem marcou interesse.';

  @override
  String get eventInterestUpdateFailed =>
      'Não foi possível atualizar o teu interesse.';

  @override
  String get myEventsSignInPrompt =>
      'Inicia sessão para ver os eventos a que vais ou em que tens interesse';

  @override
  String get myEventsEmptyTitle => 'Ainda sem eventos';

  @override
  String get myEventsEmptyDescription =>
      'Abre um evento e toca em Vou ou Interessado. Isto não é uma inscrição — aparece só no evento e nesta lista.';

  @override
  String get myEventsUpcomingTitle => 'Próximos';

  @override
  String get myEventsPastTitle => 'Passados';

  @override
  String get myEventsLoadFailed => 'Não foi possível carregar os teus eventos.';

  @override
  String get myEventsCalendarTitle => 'Adicionar ao teu calendário';

  @override
  String get myEventsCalendarDescription =>
      'Subscreve com um link privado. Os eventos a que vais ou que te interessam, os check-ins e as sessões planeadas mantêm-se atualizados na tua app de calendário.';

  @override
  String get myEventsCalendarOpenMac => 'Adicionar ao Apple Calendar';

  @override
  String get myEventsCalendarOpenGoogle => 'Adicionar ao Google Calendar';

  @override
  String get myEventsCalendarOpenOutlook => 'Adicionar ao Outlook';

  @override
  String get myEventsCalendarCopyUrl => 'Copiar URL';

  @override
  String get myEventsCalendarMacUnavailable =>
      'Adicionar ao calendário Apple funciona num Mac ou iPhone. Usa aqui o Google Calendar, o Outlook ou Copiar URL.';

  @override
  String get myEventsCalendarRegenerate => 'Gerar novo link…';

  @override
  String get myEventsCalendarCopied => 'Link do calendário copiado';

  @override
  String get myEventsCalendarFailed =>
      'Não foi possível obter o teu link do calendário. Tenta novamente.';

  @override
  String get myEventsCalendarRegenerateTitle =>
      'Gerar novo link do calendário?';

  @override
  String get myEventsCalendarRegenerateBody =>
      'O teu link anterior deixa de funcionar. Os calendários já subscritos deixam de atualizar até adicionares o novo link.';

  @override
  String get myEventsCalendarRegenerateConfirm => 'Gerar novo link';

  @override
  String get spotListsHubSignInPrompt =>
      'Inicia sessão para ver e gerir as tuas listas';

  @override
  String get spotListsHubCouldNotLoad =>
      'Não foi possível carregar as listas. Verifica a ligação e tenta novamente.';

  @override
  String get spotListsHubAddedByYou => 'Adicionados por ti';

  @override
  String publicProfileAddedByUser(String name) {
    return 'Adicionados por $name';
  }

  @override
  String get spotListsHubRatedByYou => 'Avaliados por ti';

  @override
  String publicProfileRatedByUser(String name) {
    return 'Avaliados por $name';
  }

  @override
  String get notificationsTitle => 'Notificações';

  @override
  String get notificationPushOpen => 'Abrir';

  @override
  String get notificationsSubtitle =>
      'Novos spots por perto, sessões planeadas, check-ins e outras novidades para si';

  @override
  String get notificationsEmptyTitle => 'Ainda está calmo por aqui';

  @override
  String get notificationsEmptyBody =>
      'Quando alguém adicionar um spot por perto, planear uma sessão onde treinas ou fizer check-in por perto, verás aqui.';

  @override
  String get notificationsLoadError =>
      'Não foi possível carregar as tuas notificações. Verifica a ligação e tenta novamente.';

  @override
  String get notificationsRetry => 'Tentar novamente';

  @override
  String get notificationsOpenFailedSnackbar =>
      'Não foi possível abrir esta notificação. Tenta mais tarde.';

  @override
  String get notificationsMarkAllRead => 'Marcar todas como lidas';

  @override
  String get notificationsMarkAllReadFailed =>
      'Não foi possível marcar todas como lidas. Tenta novamente.';

  @override
  String get notificationsMarkAsReadFailed =>
      'Não foi possível marcar como lida. Tenta novamente.';

  @override
  String get notificationsMarkAsUnreadFailed =>
      'Não foi possível marcar como não lida. Tenta novamente.';

  @override
  String get notificationsMarkAsUnreadHint =>
      'Mantém premido para marcar como não lida';

  @override
  String get notificationsMarkAsReadHint =>
      'Mantém premido para marcar como lida';

  @override
  String get notificationsShowAll => 'Mostrar todas';

  @override
  String get notificationsUnreadOnly => 'Só não lidas';

  @override
  String get notificationsEmptyFilteredTitle => 'Estás em dia';

  @override
  String get notificationsEmptyFilteredBody =>
      'Não há notificações por ler neste momento.';

  @override
  String get notificationsPushPromptEmptyHelper =>
      'Fica a saber de spots e check-ins por perto mesmo quando não estás na app.';

  @override
  String get notificationsPushPromptListTitle =>
      'Receber alertas neste navegador';

  @override
  String get notificationsPushPromptListTitleDevice =>
      'Receber alertas neste dispositivo';

  @override
  String get notificationsPushPromptListBody =>
      'Fica a saber da atividade por perto mesmo quando não estás na app.';

  @override
  String get notificationsPushPromptTurnOnEmpty =>
      'Ativar alertas neste navegador';

  @override
  String get notificationsPushPromptTurnOnEmptyDevice =>
      'Ativar alertas neste dispositivo';

  @override
  String get notificationsPushPromptTurnOn => 'Ativar';

  @override
  String get notificationsPushPromptNotNow => 'Agora não';

  @override
  String get notificationsPushPromptBlockedTitle =>
      'As notificações push estão bloqueadas neste navegador';

  @override
  String get notificationsPushPromptBlockedTitleDevice =>
      'As notificações push estão bloqueadas neste dispositivo';

  @override
  String get notificationsPushPromptBlockedBody =>
      'Permite notificações para o Parkour·Spot nas definições do navegador para receberes alertas quando não estás na app.';

  @override
  String get notificationsPushPromptBlockedBodyDevice =>
      'Permite notificações para o Parkour·Spot nas definições do dispositivo para receberes alertas quando não estás na app.';

  @override
  String get notificationsPushPromptEnabledSnackbar =>
      'Os alertas estão ativos neste navegador.';

  @override
  String get notificationsPushPromptEnabledSnackbarDevice =>
      'Os alertas estão ativos neste dispositivo.';

  @override
  String get notificationsTimeUnknown => 'Recentemente';

  @override
  String notificationsOpenSemantic(String title) {
    return 'Abrir notificação: $title';
  }

  @override
  String get notificationsActorSomeone => 'Alguém';

  @override
  String get notificationsSpotUntitled => 'Spot sem nome';

  @override
  String get notificationsEventUntitled => 'Evento sem nome';

  @override
  String get notificationsListUntitled => 'Lista sem nome';

  @override
  String notificationSpotListInviteTitle(String actorName, String listName) {
    return '$actorName convidou-te para $listName';
  }

  @override
  String get notificationSpotListInviteBody =>
      'Aceita para obter acesso, ou recusa para dispensar o convite.';

  @override
  String get notificationSpotListInviteBodyAccepted =>
      'Aceitaste este convite. Toca para abrir a lista.';

  @override
  String get notificationSpotListInviteBodyDeclined =>
      'Recusaste este convite.';

  @override
  String get notificationSpotListInviteBodyRevoked =>
      'Este convite já não está disponível.';

  @override
  String get notificationSpotListInviteStatusAccepted => 'Aceite';

  @override
  String get notificationSpotListInviteStatusDeclined => 'Recusado';

  @override
  String get notificationSpotListInviteStatusClosed => 'Fechado';

  @override
  String notificationSpotListInviteAcceptedTitle(String actorName) {
    return '$actorName aceitou o teu convite';
  }

  @override
  String notificationSpotListInviteAcceptedBody(String listName) {
    return 'Já podem aceder a $listName.';
  }

  @override
  String notificationNearbyNewSpotTitle(String spotName) {
    return 'Novo spot por perto: $spotName';
  }

  @override
  String notificationNearbyNewSpotBody(String actorName) {
    return '$actorName adicionou um novo spot de parkour perto de um dos teus locais guardados.';
  }

  @override
  String notificationNearbyCheckInTitle(String actorName, String spotName) {
    return '$actorName está a treinar agora em $spotName';
  }

  @override
  String get notificationNearbyCheckInBody =>
      'Acabou de fazer check-in neste spot.';

  @override
  String notificationNearbyTrainingPlanTitle(
    String actorName,
    String spotName,
  ) {
    return '$actorName planeou uma sessão em $spotName';
  }

  @override
  String get notificationNearbyTrainingPlanBody =>
      'Partilharam uma sessão planeada pública perto de uma das suas localizações guardadas.';

  @override
  String notificationTrainingPlanCheckInReminderTitle(String spotName) {
    return 'Hora de fazer check-in em $spotName';
  }

  @override
  String get notificationTrainingPlanCheckInReminderBody =>
      'A tua sessão planeada já começou. Toca para fazer check-in.';

  @override
  String notificationNearbyNewEventTitle(String eventName) {
    return 'Novo evento nas proximidades: $eventName';
  }

  @override
  String get notificationNearbyNewEventBody =>
      'Foi adicionado um evento perto de uma das tuas localizações guardadas.';

  @override
  String get profileModeratorSectionTitle => 'Moderador';

  @override
  String get profileModeratorToolsTitle => 'Ferramentas de moderação';

  @override
  String get profileModeratorToolsSubtitle =>
      'Rever e resolver relatórios de spots';

  @override
  String get profileAdminSectionTitle => 'Administrador';

  @override
  String get profileAdminToolsTitle => 'Ferramentas de administração';

  @override
  String get profileAdminToolsSubtitle =>
      'Gerir fontes e tarefas administrativas';

  @override
  String get profileSignOut => 'Terminar sessão';

  @override
  String get profileSignOutMessage =>
      'Tem a certeza de que quer terminar a sessão?';

  @override
  String get profileCancel => 'Cancelar';

  @override
  String get profileLocationAlertsTitle => 'Alertas de localização';

  @override
  String get profileNotificationSettingsTitle => 'Definições de notificações';

  @override
  String get profileNotificationSettingsThisDeviceGroupTitle =>
      'Este dispositivo';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelper =>
      'Os alertas ficam neste navegador. Os outros dispositivos com sessão iniciada mantêm a própria definição.';

  @override
  String get profileNotificationSettingsThisDeviceGroupHelperDevice =>
      'Os alertas ficam neste dispositivo. Os outros dispositivos com sessão iniciada mantêm a própria definição.';

  @override
  String get profileNotificationSettingsEveryDeviceGroupTitle =>
      'Em todos os dispositivos';

  @override
  String get profileNotificationSettingsEveryDeviceGroupHelper =>
      'Estas aplicam-se onde tiveres sessão iniciada.';

  @override
  String get profilePushNotificationsThisDeviceTitle => 'Notificações push';

  @override
  String get profilePushNotificationsUnsupported =>
      'As notificações push não são suportadas neste navegador.';

  @override
  String get profilePushNotificationsUnsupportedDevice =>
      'As notificações push não são suportadas neste dispositivo.';

  @override
  String get profilePushNotificationsLoading =>
      'A verificar o estado das notificações push neste dispositivo…';

  @override
  String get profilePushNotificationsPermissionDenied =>
      'A permissão push está bloqueada nas definições do navegador para este site.';

  @override
  String get profilePushNotificationsPermissionDeniedDevice =>
      'A permissão push está bloqueada nas definições do dispositivo para esta app.';

  @override
  String get profilePushNotificationsPermissionNotDetermined =>
      'Ativa isto para pedir permissão e subscrever este navegador.';

  @override
  String get profilePushNotificationsPermissionNotDeterminedDevice =>
      'Ativa isto para pedir permissão e subscrever este dispositivo.';

  @override
  String get profilePushNotificationsEnabled =>
      'Este navegador está subscrito e pode receber alertas push.';

  @override
  String get profilePushNotificationsEnabledDevice =>
      'Este dispositivo está subscrito e pode receber alertas push.';

  @override
  String get profilePushNotificationsPermissionGrantedButOff =>
      'A permissão foi concedida, mas este navegador não está subscrito de momento.';

  @override
  String get profilePushNotificationsPermissionGrantedButOffDevice =>
      'A permissão foi concedida, mas este dispositivo não está subscrito de momento.';

  @override
  String get profilePushNotificationsUnknown =>
      'O estado push não está disponível agora. Tenta novamente em breve.';

  @override
  String get profilePushNotificationsError =>
      'Não foi possível atualizar as notificações push neste navegador. Tenta novamente.';

  @override
  String get profilePushNotificationsErrorDevice =>
      'Não foi possível atualizar as notificações push neste dispositivo. Tenta novamente.';

  @override
  String get profilePushNotificationsDisableTitle =>
      'Desativar notificações push?';

  @override
  String get profilePushNotificationsDisableMessage =>
      'Deixas de receber banners neste browser. As notificações na app continuam a aparecer.';

  @override
  String get profilePushNotificationsDisableMessageDevice =>
      'Deixas de receber banners neste dispositivo. As notificações na app continuam a aparecer.';

  @override
  String get profilePushNotificationsDisableConfirm => 'Desativar';

  @override
  String get profileLocationAlertsDescription =>
      'Controle que locais são usados para alertas nas proximidades, incluindo check-ins, novos spots, sessões planeadas e eventos.';

  @override
  String get profileLocationAlertsShareLastKnownTitle =>
      'Última localização conhecida';

  @override
  String get profileLocationAlertsShareLastKnownSubtitle =>
      'Quando isto está ligado, esta localização é guardada na nuvem para alertas nas proximidades.';

  @override
  String get profileLocationAlertsShareLastKnownOnSubtitle =>
      'Desligue para deixar de guardar esta localização.';

  @override
  String profileLocationAlertsLastKnownActiveSubtitle(String details) {
    return '$details. Desligue para deixar de guardar esta localização.';
  }

  @override
  String get profileLocationAlertsLastKnownLabel =>
      'Última localização conhecida';

  @override
  String get profileLocationAlertsNotifyNewSpotsTitle =>
      'Notificar sobre novos spots nas proximidades';

  @override
  String get profileLocationAlertsNotifyNewSpotsSubtitle =>
      'Receba uma notificação quando alguém adicionar um spot dentro do raio de alerta de um local guardado ativo ou da sua última localização conhecida.';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsTitle =>
      'Notificar sobre check-ins nas proximidades';

  @override
  String get profileLocationAlertsNotifyNearbyCheckInsSubtitle =>
      'Receba uma notificação quando alguém fizer check-in num spot dentro do raio de alerta de um local guardado ativo ou da sua última localização conhecida.';

  @override
  String get profileLocationAlertsNotifyTrainingPlansTitle =>
      'Notificar sobre sessões planeadas por perto';

  @override
  String get profileLocationAlertsNotifyTrainingPlansSubtitle =>
      'Receba uma notificação quando alguém partilhar uma sessão planeada pública num spot dentro do raio de alerta de um local guardado ativo ou da sua última localização conhecida.';

  @override
  String get profileLocationAlertsNotifyEventsTitle =>
      'Notificar sobre eventos nas proximidades';

  @override
  String get profileLocationAlertsNotifyEventsSubtitle =>
      'Receba uma notificação quando um evento for adicionado dentro do raio de alerta de um local guardado ativo ou da sua última localização conhecida.';

  @override
  String get profileTrainingPlanCheckInReminderTitle =>
      'Lembrar-me de fazer check-in nas sessões planeadas';

  @override
  String get profileTrainingPlanCheckInReminderSubtitle =>
      'Recebe um lembrete quando a tua sessão planeada já começou e ainda não fizeste check-in nesse spot.';

  @override
  String get profileNotificationSettingsEmailGroupTitle => 'E-mail';

  @override
  String profileNotificationSettingsEmailGroupHelper(String email) {
    return 'Enviado para $email.';
  }

  @override
  String get profileEmailNewsletterTitle => 'E-mails informativos';

  @override
  String get profileEmailNewsletterSubtitle =>
      'De vez em quando, como o resumo do teu ano. Sem spam, e podes parar a qualquer momento.';

  @override
  String get profileLocationAlertsSavedLocationsTitle =>
      'Os meus locais de interesse';

  @override
  String get profileLocationAlertsAddLocationButton => 'Adicionar';

  @override
  String get profileLocationAlertsNoLocationsEnabledWarning =>
      'Não receberá notificações baseadas na localização até ativar a última localização conhecida ou, pelo menos, um local guardado.';

  @override
  String get profileLocationAlertsEmptyState =>
      'Ainda não tem locais guardados. Adicione sítios como Casa ou Trabalho.';

  @override
  String get profileLocationAlertsDefaultLabel => 'Local guardado';

  @override
  String get profileLocationAlertsDisableTooltip => 'Desativar';

  @override
  String get profileLocationAlertsEnableTooltip => 'Ativar';

  @override
  String get profileLocationAlertsEditTooltip => 'Editar';

  @override
  String get profileLocationAlertsDeleteTooltip => 'Eliminar';

  @override
  String get profileLocationAlertsDeleteTitle => 'Eliminar local guardado?';

  @override
  String profileLocationAlertsDeleteMessage(String label) {
    return 'Tem a certeza de que quer eliminar $label?';
  }

  @override
  String get profileLocationAlertsDeleteConfirmButton => 'Eliminar';

  @override
  String get profileLocationAlertsDialogAddTitle => 'Adicionar local';

  @override
  String get profileLocationAlertsDialogEditTitle => 'Editar local';

  @override
  String get profileLocationAlertsDialogEditLastKnownTitle =>
      'Editar última localização conhecida';

  @override
  String get profileLocationAlertsLabelFieldLabel => 'Nome';

  @override
  String get profileLocationAlertsLabelFieldPlaceholder => 'Casa';

  @override
  String get profileLocationAlertsEnabledLabel => 'Ativo';

  @override
  String get profileLocationAlertsRadiusFieldLabel => 'Raio de alerta';

  @override
  String profileLocationAlertsRadiusOption(int km) {
    return '$km km';
  }

  @override
  String get profileLocationAlertsLabelRequired => 'Introduza um nome';

  @override
  String get profileLocationAlertsLocationRequired =>
      'Escolha uma localização no mapa';

  @override
  String get profileLocationAlertsSaveButton => 'Guardar';

  @override
  String get profileAboutIntro =>
      'Parkour·Spot é uma aplicação comunitária para descobrir e partilhar spots de parkour e freerunning em todo o mundo. Queremos tornar simples encontrar bons locais—onde quer que treines.';

  @override
  String get profileAboutSite => 'Mais sobre o Parkour·Spot';

  @override
  String get profileCouldNotOpenLink => 'Não foi possível abrir o link';

  @override
  String get profileViewSourceCode => 'Ver código-fonte';

  @override
  String get profileContactUs => 'Contacto';

  @override
  String get entityNotFoundShrineRip => 'RIP';

  @override
  String get entityNotFoundShrineName => 'Vauxhall Maze';

  @override
  String get entityNotFoundShrineMeta => 'Londres · demolido em 2015';

  @override
  String get entityNotFoundShrineAlt =>
      'Bordas e muros de betão do antigo spot Vauxhall Maze em Londres, demolido em 2015.';

  @override
  String get entityNotFoundLede =>
      'Essa ligação não está no Parkour·Spot—ou nunca esteve. Continua a explorar a partir daqui.';

  @override
  String get entityNotFoundContactPrefix => 'Se isto parecer errado, ';

  @override
  String get entityNotFoundContactLink => 'contacta-nos';

  @override
  String get entityNotFoundEventShrineRip => 'RIP';

  @override
  String get entityNotFoundEventShrineName => '4 The Love of Movement';

  @override
  String get entityNotFoundEventShrineMeta => '4TLOM · última edição 2023';

  @override
  String get entityNotFoundEventShrineAlt =>
      'Miniatura de 4 The Love of Movement, um evento de parkour organizado pela última vez em 2023.';

  @override
  String get profileReportIssue => 'Reportar um problema';

  @override
  String get profileInstallBannerTitle => 'Instalar a app Parkour·Spot';

  @override
  String get profileInstallBannerSubtitle =>
      'Experiência completa da aplicação';

  @override
  String get profileInstallDialogTitle => 'Instalar Parkour·Spot';

  @override
  String profileInstallIntro(String device, String browser) {
    return 'Para instalar o Parkour·Spot no seu $device, abra esta página no $browser e siga estes passos:';
  }

  @override
  String get profileInstallDeviceIphone => 'iPhone';

  @override
  String get profileInstallDeviceAndroid => 'dispositivo Android';

  @override
  String get profileInstallIosStep1 =>
      'Toque no botão Partilhar na parte inferior do ecrã';

  @override
  String get profileInstallIosStep2 =>
      'Desça e toque em «Adicionar ao ecrã principal»';

  @override
  String get profileInstallIosStep3 =>
      'Toque em «Adicionar» no canto superior direito';

  @override
  String get profileInstallIosStep4 => 'A app aparecerá no ecrã principal!';

  @override
  String get profileInstallAndroidStep1 =>
      'Toque no menu Mais (⋯) no canto superior direito';

  @override
  String get profileInstallAndroidStep2 =>
      'Toque em «Adicionar ao ecrã inicial»';

  @override
  String get profileInstallAndroidStep3 => 'Toque em «Instalar aplicação»';

  @override
  String get profileInstallAndroidStep4 => 'A app aparecerá no ecrã inicial!';

  @override
  String get profileInstallGotIt => 'Percebi';

  @override
  String get exploreMetaDefaultTitle => 'Parkour·Spot';

  @override
  String get exploreMetaDefaultDescription =>
      'Descobre, mapeia e partilha os melhores spots de parkour no mundo com fotos da comunidade, avaliações e dicas locais para o teu próximo treino.';

  @override
  String exploreMetaTitleCityCountry(String city, String country) {
    return 'Melhores spots de parkour em $city, $country';
  }

  @override
  String exploreMetaDescriptionCityCountry(String city, String country) {
    return 'Descobre os melhores spots de parkour em $city, $country. Encontra locais de treino, partilha os teus favoritos e conecta-te à comunidade.';
  }

  @override
  String exploreMetaTitleCountry(String country) {
    return 'Melhores spots de parkour em $country';
  }

  @override
  String exploreMetaDescriptionCountry(String country) {
    return 'Descobre os melhores spots de parkour em $country. Encontra locais de treino, partilha os teus favoritos e conecta-te à comunidade.';
  }

  @override
  String get exploreAddSpotTitle => 'Adicionar novo spot';

  @override
  String get exploreAddSpotSubtitle =>
      'Partilha os teus spots de parkour favoritos com a comunidade';

  @override
  String get exploreSignInToAddSpot =>
      'Inicia sessão para adicionar spots e eventos';

  @override
  String get exploreSignInToAddSubtitle =>
      'Contribui com novos spots ou submete propostas de eventos para revisão dos moderadores.';

  @override
  String get addHubHeading => 'O que queres adicionar?';

  @override
  String get addHubSubtitle => 'Partilha o que sabes no mapa da comunidade.';

  @override
  String get addHubSpotTitle => 'Adicionar novo spot';

  @override
  String get addHubSpotDescription =>
      'Coloca um pin, adiciona fotos e põe um novo spot de treino no mapa.';

  @override
  String get addHubSpotPublishBadge => 'No mapa de imediato';

  @override
  String get addHubSpotButton => 'Adicionar novo spot';

  @override
  String get addHubEventTitle => 'Adicionar novo evento';

  @override
  String get addHubEventDescription =>
      'Propõe um jam, encontro ou sessão para outros encontrarem.';

  @override
  String get addHubEventModerationBadge => 'Revisto pelos moderadores';

  @override
  String get addHubEventButton => 'Adicionar novo evento';

  @override
  String get addHubSignInTitle => 'Inicia sessão para contribuir';

  @override
  String get addHubSignInSubtitle =>
      'Conta gratuita. Adiciona spots ao mapa ou propõe eventos para a comunidade.';

  @override
  String get exploreLoadingProfile => 'A carregar o teu perfil…';

  @override
  String get exploreSearchHint => 'Pesquisar localização ou spot…';

  @override
  String get explorePickerTitleLocation => 'Escolher localização';

  @override
  String get explorePickerTitleSpots => 'Escolher spot';

  @override
  String get explorePickerTitleEvents => 'Escolher evento';

  @override
  String get explorePickerTitleSpotsAndEvents => 'Escolher spot ou evento';

  @override
  String get explorePickerTitleEventWhere => 'Escolher localização ou spots';

  @override
  String get explorePickerSearchHintEvents =>
      'Pesquisar localização ou evento…';

  @override
  String get explorePickerSearchHintLocation => 'Pesquisar localização…';

  @override
  String get explorePickerConfirmSelect => 'Selecionar';

  @override
  String get explorePickerConfirmAdd => 'Adicionar';

  @override
  String get explorePickerReplaceSpotsTitle => 'Usar esta localização?';

  @override
  String explorePickerReplaceSpotsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Isto substitui $count spots selecionados.',
      one: 'Isto substitui o spot selecionado.',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerKeepSpots => 'Manter spots';

  @override
  String get explorePickerUseLocation => 'Usar localização';

  @override
  String get explorePickerReplaceLocationBody =>
      'Isto substitui a localização exata.';

  @override
  String get explorePickerKeepLocation => 'Manter localização';

  @override
  String get explorePickerUseSpotInstead => 'Adicionar spot';

  @override
  String get explorePickerEventWhereHint =>
      'Escolhe uma localização exata, ou um ou mais spots.';

  @override
  String explorePickerEventWhereReplacesListHint(String name) {
    return 'Escolher uma localização ou spots substitui $name.';
  }

  @override
  String explorePickerEventWhereListLinked(String name) {
    return 'Lista associada: $name';
  }

  @override
  String get explorePickerEventWhereNone => 'Ainda nada selecionado.';

  @override
  String get explorePickerEventWherePin => 'Localização exata definida.';

  @override
  String explorePickerEventWhereSpots(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots selecionados',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerMultiSpotsHint =>
      'Toca nos spots no mapa para os adicionar. Confirma quando terminares.';

  @override
  String explorePickerMultiSpotsSummary(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots selecionados',
      one: '$name',
    );
    return '$_temp0';
  }

  @override
  String get explorePickerConfirmDone => 'Concluído';

  @override
  String get explorePickerAlreadyAdded => 'Adicionado';

  @override
  String explorePickerDone(int count) {
    return 'Concluído ($count)';
  }

  @override
  String get explorePickerLoading => 'A carregar mapa…';

  @override
  String get exploreFilterBy => 'Filtrar spots por';

  @override
  String get exploreFilterHasImages => 'Com fotos';

  @override
  String get exploreFilterAmenities => 'Atributos';

  @override
  String get exploreFilterSources => 'Fontes';

  @override
  String get exploreSpotPhotosTitle => 'Fotos';

  @override
  String get exploreSpotAccessTitle => 'Acesso';

  @override
  String get exploreSpotFacilitiesTitle => 'Instalações';

  @override
  String get exploreFacilitiesMatchAllHint => 'Deve ter todos os selecionados';

  @override
  String get exploreAttributesMatchAnyHint => 'Corresponde a qualquer um';

  @override
  String get exploreGoodForSegment => 'Bom para';

  @override
  String get exploreSpotFeaturesSegment => 'Características';

  @override
  String get exploreSpotSourceLabel => 'Fonte do spot';

  @override
  String get exploreSourcesLoadError => 'Falha ao carregar fontes';

  @override
  String get exploreAllSources => 'Todas as fontes';

  @override
  String get exploreParkourSpotNative => 'Parkour·Spot (nativo)';

  @override
  String get exploreAllFolders => 'Todas as pastas';

  @override
  String exploreLocationError(String error) {
    return 'Erro ao obter localização: $error';
  }

  @override
  String get exploreCloseTooltip => 'Fechar';

  @override
  String get exploreClearSearchTooltip => 'Limpar';

  @override
  String get exploreFiltersTooltip => 'Filtros';

  @override
  String get exploreFindingLocation => 'A localizar…';

  @override
  String get exploreAddSpotHereTitle => 'Adicionar spot neste local?';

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
    return ' ($count melhores mostrados)';
  }

  @override
  String get spotCardUpcomingEventBadge => 'Evento';

  @override
  String get exploreNoSpotsSearch => 'Nenhum spot encontrado';

  @override
  String get exploreNoSpotsArea => 'Nenhum spot nesta área';

  @override
  String get exploreNoSpotsFiltersHint =>
      'Os filtros podem estar a esconder spots. Limpa-os para ver mais.';

  @override
  String get exploreNoSpotsMapHint => 'Move o mapa para explorar outras áreas';

  @override
  String get exploreNoSpotsAddSuggestion =>
      'Falta um spot que esperavas? Adiciona-o para a comunidade.';

  @override
  String get exploreRefreshMapTooltip => 'Atualizar spots na vista atual';

  @override
  String get exploreSwitchToMap => 'Ver mapa';

  @override
  String get exploreSwitchToSatellite => 'Ver satélite';

  @override
  String get exploreLocationPermissionDenied =>
      'Permissão de localização recusada';

  @override
  String get exploreCenterOnMyLocation => 'Centrar na minha localização';

  @override
  String get mapResetOrientation =>
      'Orientar o mapa para norte e remover a inclinação';

  @override
  String get exploreFiltersDialogTitle => 'Filtros';

  @override
  String get exploreClearFilters => 'Limpar';

  @override
  String get exploreClearFiltersAction => 'Limpar filtros';

  @override
  String get exploreDoneFilters => 'Pronto';

  @override
  String exploreDoneFiltersWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pronto · $count spots',
      one: 'Pronto · 1 spot',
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
      other: '$count atividades',
      one: '1 atividade',
    );
    return '$_temp0';
  }

  @override
  String get exploreCommunityLoadingLabel => 'atividades';

  @override
  String get exploreNoCommunityArea => 'Sem atividade recente nesta zona';

  @override
  String get exploreNoCommunityAreaHint =>
      'Faz check-in, planeia uma sessão ou adiciona um spot para começar';

  @override
  String get exploreNoEventsAddSuggestion =>
      'Falta um evento que esperavas? Adiciona-o para a comunidade.';

  @override
  String get communityStreamFilterAll => 'Tudo';

  @override
  String get communityStreamFilterEvents => 'Eventos';

  @override
  String get communityStreamFilterSessions => 'Sessões';

  @override
  String get communityStreamFilterContributions => 'Contributos';

  @override
  String get communityStreamFilterTooltip => 'Filtrar atividades';

  @override
  String get communityStreamFilterEmptyEvents =>
      'Sem eventos recentes nesta zona';

  @override
  String get communityStreamFilterEmptySessions =>
      'Sem sessões recentes nesta zona';

  @override
  String get communityStreamFilterEmptyContributions =>
      'Sem contributos recentes nesta zona';

  @override
  String get communityStreamFilterEmptyHint =>
      'Tenta outro filtro ou move o mapa';

  @override
  String get communityStreamLoadFailed =>
      'Não foi possível carregar a atividade da comunidade';

  @override
  String get communityStreamRetry => 'Tentar novamente';

  @override
  String communityStreamShowEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count atividades anteriores',
      one: 'Mostrar 1 atividade anterior',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowEarlierGeneric =>
      'Mostrar atividades anteriores';

  @override
  String communityStreamShowMoreUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count mais próximos',
      one: 'Mostrar 1 mais próximo',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamShowMoreUpcomingGeneric => 'Mostrar mais próximos';

  @override
  String communityStreamPastHistoryLimit(int days) {
    return 'Só é mostrada a atividade dos últimos $days dias';
  }

  @override
  String get communityStreamNowDivider => 'agora';

  @override
  String get communityStreamJumpToNow => 'Ir para agora';

  @override
  String get communityStreamAnonymousActor => 'Alguém';

  @override
  String get communityStreamSpotFallback => 'Spot';

  @override
  String communityStreamSpotAdded(String name) {
    return '$name adicionou este novo spot';
  }

  @override
  String communityStreamPhotoAdded(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos novas',
      one: 'uma foto nova',
    );
    return '$name adicionou $_temp0 a este spot';
  }

  @override
  String communityStreamCheckedIn(String name) {
    return '$name fez check-in neste spot';
  }

  @override
  String communityStreamCheckedInUntil(String until) {
    return 'Aqui até $until';
  }

  @override
  String communityStreamPlanningToTrain(String name) {
    return '$name planeia uma sessão neste spot';
  }

  @override
  String communityStreamSpotRated(String name) {
    return '$name avaliou este spot';
  }

  @override
  String get communityStreamEventHappeningNow =>
      'Este evento está a acontecer agora';

  @override
  String get communityStreamEventUpcoming => 'Este evento está para breve';

  @override
  String get communityStreamEventPast => 'Este evento já terminou';

  @override
  String communityStreamEventGoing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas vão',
      one: '1 pessoa vai',
      zero: 'Ainda ninguém confirmou presença',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas estiveram presentes',
      one: '1 pessoa esteve presente',
      zero: 'Ninguém marcou que esteve presente',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interessados',
      one: '1 interessado',
    );
    return '$_temp0';
  }

  @override
  String communityStreamEventWereInterested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estiveram interessados',
      one: '1 esteve interessado',
    );
    return '$_temp0';
  }

  @override
  String get communityStreamJustNow => 'agora mesmo';

  @override
  String communityStreamMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count min',
      one: 'há 1 min',
    );
    return '$_temp0';
  }

  @override
  String communityStreamHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count horas',
      one: 'há 1 hora',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count min',
      one: 'em 1 min',
    );
    return '$_temp0';
  }

  @override
  String communityStreamInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count horas',
      one: 'em 1 hora',
    );
    return '$_temp0';
  }

  @override
  String get explorePwaBannerInstall => 'Instalar';

  @override
  String get addSpotPickImagesFailed =>
      'Não foi possível escolher as imagens. Tenta novamente.';

  @override
  String get addSpotTakePhotoFailed =>
      'Não foi possível tirar a foto. Tenta novamente.';

  @override
  String get addSpotNeedPhoto => 'Carrega pelo menos uma foto do spot';

  @override
  String get addSpotNeedLocation =>
      'Espera pela localização ou escolhe um ponto no mapa';

  @override
  String addSpotCreateError(String error) {
    return 'Erro ao criar o spot: $error';
  }

  @override
  String get addSpotNameLabel => 'Nome do spot *';

  @override
  String get addSpotNameRequired => 'Introduz um nome para o spot';

  @override
  String get addSpotDescriptionLabel => 'Descrição';

  @override
  String get addSpotDescriptionRequired => 'Introduz uma descrição';

  @override
  String get addSpotDescriptionMinLength =>
      'A descrição deve ter pelo menos 10 caracteres';

  @override
  String get addSpotCreating => 'A adicionar spot…';

  @override
  String get addSpotCreateButton => 'Adicionar spot';

  @override
  String get addSpotLocationSectionTitle => 'Escolher localização do spot';

  @override
  String get addSpotGettingLocation => 'A obter a tua localização…';

  @override
  String get addSpotLocationNotAvailable => 'Localização indisponível';

  @override
  String get addSpotPickLocationHint => 'Escolher localização';

  @override
  String get addSpotImagesSectionTitle => 'Escolher imagens do spot';

  @override
  String get addSpotGalleryButton => 'Galeria';

  @override
  String get addSpotCameraButton => 'Câmara';

  @override
  String get addSpotGoodForTitle => 'Bom para';

  @override
  String get addSpotGoodForSubtitle =>
      'Que competências de parkour se podem treinar aqui?';

  @override
  String get addSpotFeaturesTitle => 'Características do spot';

  @override
  String get addSpotFeaturesSubtitle =>
      'Que características físicas tem este spot?';

  @override
  String get addSpotAccessTitle => 'Acesso ao spot';

  @override
  String get addSpotAccessSubtitle => 'Qual é o nível de acesso a este spot?';

  @override
  String get addSpotFacilitiesFormTitle => 'Instalações do spot';

  @override
  String get addSpotFacilitiesSubtitle => 'Que comodidades existem neste spot?';

  @override
  String get addSpotLongPressHintSkill =>
      'Pressiona longamente numa competência para mais informações';

  @override
  String get addSpotLongPressHintFeature =>
      'Pressiona longamente numa característica para mais informações';

  @override
  String get addSpotLongPressHintFacility =>
      'Pressiona longamente numa instalação para mais informações';

  @override
  String get addSpotPickLocationAppBarTitle => 'Escolher localização';

  @override
  String get addSpotTipLongPressMobile =>
      'Dica: também podes adicionar spots a partir do mapa Explorar com toque longo num local.';

  @override
  String get addSpotTipRightClickDesktop =>
      'Dica: também podes adicionar spots a partir do mapa Explorar com clique direito num local.';

  @override
  String get addEventTipLongPressMobile =>
      'Dica: também podes adicionar eventos a partir do mapa Explorar com toque longo num local.';

  @override
  String get addEventTipRightClickDesktop =>
      'Dica: também podes adicionar eventos a partir do mapa Explorar com clique direito num local.';

  @override
  String get addSpotUseThisLocation => 'Usar esta localização';

  @override
  String get addSpotDirectionsTooltip => 'Direções';

  @override
  String get addSpotGettingAddress => 'A obter morada…';

  @override
  String get addEventTitle => 'Adicionar novo evento';

  @override
  String get addEventTitleLabel => 'Título do evento *';

  @override
  String get addEventTitleRequired => 'O título é obrigatório.';

  @override
  String get addEventTitleTooLong => 'O título é demasiado longo.';

  @override
  String get addEventDescriptionLabel => 'Descrição';

  @override
  String get addEventDescriptionTooLong => 'A descrição é demasiado longa.';

  @override
  String get addEventWebsiteLabel => 'URL do site';

  @override
  String get addEventWebsiteHint => 'https://example.com';

  @override
  String get addEventPhotosSectionTitle => 'Escolher imagens do evento';

  @override
  String get addEventAllDay => 'Evento de dia inteiro';

  @override
  String get addEventTimezoneLabel => 'Fuso horário';

  @override
  String get addEventStartLabel => 'Início';

  @override
  String get addEventEndLabel => 'Fim';

  @override
  String get addEventEndNotSet => 'Não definido';

  @override
  String get addEventClearEndTooltip => 'Limpar fim';

  @override
  String get addEventSchedulePickStartDate => 'Escolher data de início';

  @override
  String get addEventSchedulePickStartTime => 'Escolher hora de início';

  @override
  String get addEventSchedulePickEndDateOptional => 'Escolher data de fim';

  @override
  String get addEventSchedulePickEndTimeOptional => 'Escolher hora de fim';

  @override
  String get addEventScheduleSkipEnd => 'Ignorar';

  @override
  String get addEventScheduleLabel => 'Datas';

  @override
  String get addEventLinkingSectionTitle => 'Ligação';

  @override
  String get addEventWhereSectionTitle => 'Escolher localização do evento';

  @override
  String get addEventWhenSectionTitle => 'Escolher horário do evento';

  @override
  String get addEventAddressNeedsResolve =>
      'Toca no ícone de pesquisa ao lado da morada para confirmar, ou escolhe uma localização no mapa.';

  @override
  String get addEventLinkSpotButton => 'Associar spot';

  @override
  String addEventLinkedSpotLabel(String name) {
    return 'Spot: $name';
  }

  @override
  String addEventLinkedSpotListLabel(String name) {
    return 'Lista de spots: $name';
  }

  @override
  String get addEventLocationNotSet => 'Localização não definida';

  @override
  String get addEventExactLocationSet => 'Localização no mapa definida';

  @override
  String get addEventLocationSectionTitle => 'Localização';

  @override
  String get addEventLocationSectionHint =>
      'Escolhe uma opção: um ou mais spots, uma ou mais listas de spots, ou uma localização no mapa.';

  @override
  String get addEventWhereModeLocation => 'Localização no mapa';

  @override
  String get addEventWhereModeSpots => 'Spots';

  @override
  String get addEventWhereModeLists => 'Listas de spots';

  @override
  String get addEventChooseOnMapHint => 'Escolher no mapa';

  @override
  String get addEventChooseSpotsHint => 'Escolher spots';

  @override
  String get addEventChooseListsHint => 'Escolher listas de spots';

  @override
  String get addEventSpotsNotSet => 'Nenhum spot associado';

  @override
  String get addEventListsNotSet => 'Nenhuma lista de spots associada';

  @override
  String get addEventLinkListButton => 'Adicionar lista de spots';

  @override
  String get addEventAddAnotherListButton => 'Adicionar outra lista';

  @override
  String get addEventWhereSwitchTitle => 'Alterar o tipo de localização?';

  @override
  String get addEventWhereSwitchConfirm => 'Alterar';

  @override
  String get addEventWhereSwitchClearsSpots =>
      'Os teus spots associados serão removidos.';

  @override
  String get addEventWhereSwitchClearsLists =>
      'As tuas listas de spots associadas serão removidas.';

  @override
  String get addEventWhereSwitchClearsLocation =>
      'A tua localização no mapa será removida.';

  @override
  String get addEventWhereReplacedSpots =>
      'A localização exata substituiu os spots associados.';

  @override
  String get addEventWhereReplacedLocation =>
      'Os spots associados substituíram a localização exata.';

  @override
  String get addEventWhereReplacedWithList =>
      'A lista de spots substituiu a localização anterior.';

  @override
  String addEventWhereReplacedListWithLocation(String name) {
    return 'A localização exata substituiu $name.';
  }

  @override
  String addEventWhereReplacedListWithSpots(String name) {
    return 'Os spots associados substituíram $name.';
  }

  @override
  String get addEventAddressLabel => 'Endereço exato';

  @override
  String get addEventAddressHint => 'Rua, número, cidade';

  @override
  String get addEventUseAddressButton => 'Usar endereço';

  @override
  String get addEventPickLocationButton => 'Escolher no mapa';

  @override
  String get addEventClearAddressTooltip => 'Limpar endereço';

  @override
  String get addEventAddressRequiredToResolve =>
      'Introduz um endereço para procurar.';

  @override
  String get addEventAddressNotFound =>
      'Não foi possível encontrar coordenadas para este endereço.';

  @override
  String get addEventPickLocationHint => 'Escolhe uma localização no mapa.';

  @override
  String get addEventClearLocationTooltip => 'Limpar localização';

  @override
  String get addEventPickLocationTooltip => 'Escolher localização';

  @override
  String addEventApproxCoordinates(String latitude, String longitude) {
    return 'Aprox. $latitude, $longitude';
  }

  @override
  String get addEventSubmitting => 'A submeter…';

  @override
  String get addEventSubmitButton => 'Submeter para revisão';

  @override
  String get addEventWebsiteInvalid =>
      'O URL do site deve ser um URL http(s) válido.';

  @override
  String get addEventEndBeforeStart =>
      'A hora de fim não pode ser anterior à hora de início.';

  @override
  String get addEventNeedLocationOrLink => 'A localização é obrigatória.';

  @override
  String addEventMaxPhotos(int count) {
    return 'No máximo $count fotos permitidas.';
  }

  @override
  String get addEventUploadPhotosFailed =>
      'Não foi possível carregar as fotos. Tenta novamente.';

  @override
  String get addEventSubmitFailed =>
      'Não foi possível submeter a proposta de evento.';

  @override
  String get addEventSubmitSuccess => 'Evento submetido à fila de moderação.';

  @override
  String get noImagesYet => 'Ainda sem imagens';

  @override
  String get spotCardNoDescription => 'Ainda sem descrição';

  @override
  String get spotCardPartOfPrefix => 'Parte de ';

  @override
  String get spotCardRemoveFromListTooltip => 'Remover da lista';

  @override
  String get spotCardCopiedToClipboard =>
      'Spot copiado para a área de transferência!';

  @override
  String spotCardShareFailed(String error) {
    return 'Não foi possível partilhar o spot: $error';
  }

  @override
  String get spotCardRemovedFromSource => 'Removido da fonte';

  @override
  String get spotCheckInUnnamedPerson => 'Esta pessoa';

  @override
  String spotCheckInTooltipPublic(String name, String time) {
    return '$name está aqui agora até $time';
  }

  @override
  String spotCheckInTooltipPrivate(String time) {
    return 'Estás aqui agora até $time — só tu vês este check-in';
  }

  @override
  String spotTrainingPlanTooltipPublic(String name, String timeRange) {
    return '$name planeia uma sessão aqui $timeRange';
  }

  @override
  String spotTrainingPlanTooltipPrivate(String timeRange) {
    return 'Planeias uma sessão aqui $timeRange — só tu vês esta sessão';
  }

  @override
  String spotTrainingPlanTooltipPublicUntil(String name, String untilTime) {
    return '$name planeia uma sessão aqui até $untilTime';
  }

  @override
  String spotTrainingPlanTooltipPrivateUntil(String untilTime) {
    return 'Planeias uma sessão aqui até $untilTime — só tu vês esta sessão';
  }

  @override
  String get spotDetailRouteErrorLoading => 'Erro ao carregar o spot';

  @override
  String get spotDetailRouteTryAgainLater => 'Tenta novamente mais tarde';

  @override
  String get spotDetailRouteNotFound => 'Spot não encontrado';

  @override
  String get spotDetailRouteGoToExplore => 'Ir para Explorar';

  @override
  String get spotDetailCheckInVerifyFailed =>
      'Não foi possível verificar os teus check-ins';

  @override
  String get spotDetailCheckInEndPreviousFailed =>
      'Não foi possível terminar o check-in anterior';

  @override
  String get spotDetailCheckInSuccess => 'Fizeste check-in';

  @override
  String get spotDetailCheckInFailed => 'Check-in falhou';

  @override
  String get spotDetailCheckInRemoved => 'Check-in removido';

  @override
  String get spotDetailCheckInDeleteFailed =>
      'Não foi possível eliminar o check-in';

  @override
  String get spotDetailCheckInUpdated => 'Check-in atualizado';

  @override
  String get spotDetailCheckInUpdateFailed =>
      'Não foi possível atualizar o check-in';

  @override
  String get spotDetailCheckInFabTooltipSignIn =>
      'Inicia sessão para fazer check-in';

  @override
  String get spotDetailCheckInFabTooltipEdit => 'Editar check-in';

  @override
  String get spotDetailCheckInFabTooltipCheckIn => 'Check-in';

  @override
  String spotDetailSpotCreatedOnDateBy(String date) {
    return 'Spot criado $date por ';
  }

  @override
  String get spotDetailSpotCreatedBy => 'Spot criado por ';

  @override
  String get spotDetailUnknownSource => 'Fonte desconhecida';

  @override
  String spotDetailSpotImportedOnDateFrom(String date) {
    return 'Spot importado $date de ';
  }

  @override
  String get spotDetailSpotImportedFrom => 'Spot importado de ';

  @override
  String get spotDetailFromFolder => ' da pasta ';

  @override
  String get spotDetailImprovedByAfterComma => ', melhorado por ';

  @override
  String get spotDetailImprovedByAfterAnd => ' e melhorado por ';

  @override
  String get spotDetailListJoinAnd => ' e ';

  @override
  String get spotDetailListJoinComma => ', ';

  @override
  String spotDetailLastUpdatedAfterCommaAnd(String date) {
    return ', e atualizado pela última vez $date.';
  }

  @override
  String spotDetailLastUpdatedAfterAnd(String date) {
    return ' e atualizado pela última vez $date.';
  }

  @override
  String get spotDetailDateToday => 'hoje';

  @override
  String get spotDetailDateYesterday => 'ontem';

  @override
  String get communityDateTomorrow => 'amanhã';

  @override
  String communityActivityTrainSameDay(
    String startTime,
    String endTime,
    String day,
  ) {
    return 'Das $startTime às $endTime $day';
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
    return 'Estou a treinar em $spotName até cerca de $untilPhrase';
  }

  @override
  String communityShareTrainingPlanNarrative(
    String spotName,
    String relativeDay,
    String startTime,
  ) {
    return 'Planeio uma sessão em $spotName $relativeDay a partir das $startTime';
  }

  @override
  String get communityActivityShareCopiedToClipboard =>
      'Mensagem copiada para a área de transferência!';

  @override
  String communityActivityShareFailed(String error) {
    return 'Não foi possível partilhar: $error';
  }

  @override
  String spotDetailDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count dias',
      one: 'Há 1 dia',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count semanas',
      one: 'Há 1 semana',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count meses',
      one: 'Há 1 mês',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count anos',
      one: 'Há 1 ano',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count dias',
      one: 'em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count semanas',
      one: 'em 1 semana',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count meses',
      one: 'em 1 mês',
    );
    return '$_temp0';
  }

  @override
  String spotDetailDateInYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count anos',
      one: 'em 1 ano',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCopySpotFailed(String error) {
    return 'Não foi possível copiar o spot: $error';
  }

  @override
  String get spotDetailAddressCopiedToClipboard =>
      'Morada copiada para a área de transferência!';

  @override
  String get nameCopiedToClipboard =>
      'Nome copiado para a área de transferência!';

  @override
  String get copyToClipboardHint => 'Copiar';

  @override
  String spotDetailCopyAddressFailed(String error) {
    return 'Não foi possível copiar a morada: $error';
  }

  @override
  String spotDetailOpenMapsFailed(String error) {
    return 'Não foi possível abrir a app de mapas: $error';
  }

  @override
  String get spotDetailMoreActionsTooltip => 'Mais ações';

  @override
  String get spotDetailMenuLogin => 'Iniciar sessão';

  @override
  String get spotDetailMenuLoginSubtitle => 'Inicia sessão para continuar';

  @override
  String get spotDetailMenuFlagDuplicate => 'Marcar como duplicado';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleYes =>
      'Este spot é um duplicado';

  @override
  String get spotDetailMenuFlagDuplicateSubtitleNo =>
      'Já marcado como duplicado';

  @override
  String get spotDetailMenuSuggestPhoto => 'Sugerir foto';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleYes =>
      'Enviar fotos para este spot';

  @override
  String get spotDetailMenuSuggestPhotoSubtitleNo =>
      'Não é possível sugerir fotos em duplicados';

  @override
  String get spotDetailMenuSuggestEdit => 'Sugerir edição';

  @override
  String get spotDetailMenuSuggestEditSubtitleYes =>
      'Propor alterações a este spot';

  @override
  String get spotDetailMenuSuggestEditSubtitleNo =>
      'Não é possível sugerir edições em duplicados';

  @override
  String get spotDetailMenuReportSpot => 'Reportar spot';

  @override
  String get spotDetailMenuReportSpotSubtitle => 'Ajuda-nos a rever este spot';

  @override
  String get spotDetailMenuEditSpot => 'Editar spot';

  @override
  String get spotDetailMenuEditSpotSubtitleNative =>
      'Cria primeiro um spot nativo';

  @override
  String get spotDetailMenuEditSpotSubtitleMod => 'Apenas moderadores';

  @override
  String get spotDetailMenuMarkDuplicate => 'Marcar como duplicado';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleDup =>
      'Já marcado como duplicado';

  @override
  String get spotDetailMenuMarkDuplicateSubtitleMod => 'Apenas moderadores';

  @override
  String get spotDetailMenuRemoveDuplicateStatus => 'Remover duplicado';

  @override
  String get spotDetailMenuRemoveDuplicateSubtitle =>
      'Restaurar listagem original';

  @override
  String get spotDetailMenuCreateNative => 'Criar spot nativo';

  @override
  String get spotDetailMenuCreateNativeSubtitle => 'Copiar de fonte externa';

  @override
  String get spotDetailMenuCreateEvent => 'Criar evento';

  @override
  String get spotDetailMenuCreateEventSubtitle => 'Neste spot';

  @override
  String get spotDetailMenuHideSpot => 'Ocultar spot';

  @override
  String get spotDetailMenuHideSpotSubtitle => 'Ocultar do público';

  @override
  String get spotDetailMenuUnhideSpot => 'Mostrar spot';

  @override
  String get spotDetailMenuUnhideSpotSubtitle => 'Mostrar na app';

  @override
  String get spotDetailMenuDeleteSpot => 'Eliminar spot';

  @override
  String get spotDetailMenuDeleteSubtitleAdmin => 'Apenas administradores';

  @override
  String get spotDetailMenuTriggerResize => 'Redimensionar imagem';

  @override
  String get spotDetailMenuTriggerResizeSubtitle =>
      'Recriar versões redimensionadas';

  @override
  String get spotDetailMenuImageUrls => 'Visão geral de URLs de imagem';

  @override
  String get spotDetailMenuImageUrlsSubtitle =>
      'Original, redimensionada e URLs da API';

  @override
  String adminImageUrlsDialogTitle(String entityLabel) {
    return 'URLs de imagem — $entityLabel';
  }

  @override
  String get adminImageUrlsEmpty => 'Nenhuma imagem para mostrar.';

  @override
  String adminImageUrlsImageIndex(int index, int total) {
    return 'Imagem $index de $total';
  }

  @override
  String get adminImageUrlsLabelFirestore => 'Firestore (original)';

  @override
  String get adminImageUrlsLabel1200x1200 => '1200×1200 esperado';

  @override
  String get adminImageUrlsLabel1200x630 => '1200×630 esperado';

  @override
  String get adminImageUrlsLabelActualDownload =>
      'URL de download redimensionada';

  @override
  String get adminImageUrlsLabelSpotsApi => 'URL API Spots';

  @override
  String get adminImageUrlsStatusExists => 'Existe';

  @override
  String get adminImageUrlsStatusMissing => 'Em falta';

  @override
  String get adminImageUrlsStatusNotApplicable =>
      'Não é uma imagem redimensionável do Firebase Storage.';

  @override
  String get adminImageUrlsPreviewOriginal => 'Original';

  @override
  String get adminImageUrlsPreview1200 => '1200×1200';

  @override
  String get adminImageUrlsPreview630 => '1200×630';

  @override
  String get adminImageUrlsCopyRow => 'Copiar URL';

  @override
  String get adminImageUrlsCopyAll => 'Copiar tudo';

  @override
  String get adminImageUrlsCopiedToClipboard =>
      'Copiado para a área de transferência';

  @override
  String get adminImageUrlsApiFootnote =>
      'A API spots devolve a URL da API mesmo sem ficheiro redimensionado; os clientes podem receber 404 até o resize terminar.';

  @override
  String get adminImageUrlsEventApiFootnote =>
      'Não há API de eventos. A URL API Spots usa a mesma transformação 1200×1200 que imageUrls dos spots.';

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
      'Spots de fontes externas não podem ser editados. Cria primeiro um spot nativo com «Marcar como duplicado» → «Criar spot nativo».';

  @override
  String get spotDetailOk => 'OK';

  @override
  String get spotDetailUnableEditNow =>
      'Este spot não pode ser editado de momento.';

  @override
  String get spotDetailOnlyAdminsDelete =>
      'Apenas administradores podem eliminar spots.';

  @override
  String get spotDetailResizeAllHaveVersions =>
      'Todas as imagens já têm versões redimensionadas';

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
    return ', $failed falhados';
  }

  @override
  String spotDetailResizeTriggerFailed(String error) {
    return 'Não foi possível iniciar o redimensionamento: $error';
  }

  @override
  String get spotDetailUnableFlagDuplicate =>
      'Não é possível marcar este spot como duplicado de momento.';

  @override
  String get spotDetailThanksDuplicateReport =>
      'Obrigado! O teu relatório de duplicado foi enviado.';

  @override
  String get spotDetailUnableSuggestPhotos =>
      'Não é possível sugerir fotos para este spot de momento.';

  @override
  String get spotDetailCannotSuggestPhotosDuplicate =>
      'Não é possível sugerir fotos em spots duplicados.';

  @override
  String get spotDetailThanksPhotoSuggestion =>
      'Obrigado! A tua sugestão de fotos foi enviada para revisão.';

  @override
  String get spotDetailUnableSuggestEdits =>
      'Não é possível sugerir edições para este spot de momento.';

  @override
  String get spotDetailCannotSuggestEditsDuplicate =>
      'Não é possível sugerir edições em spots duplicados.';

  @override
  String get spotDetailThanksEditSuggestion =>
      'Obrigado! A tua sugestão de edição foi enviada para revisão.';

  @override
  String get spotDetailUnableReportNow =>
      'Não é possível reportar este spot de momento.';

  @override
  String get spotDetailThanksReportSubmitted =>
      'Obrigado! O teu relatório foi enviado.';

  @override
  String get spotDetailUnableAddToList =>
      'Não é possível adicionar este spot a uma lista de momento.';

  @override
  String get spotDetailNoSpotListsAccess =>
      'Não tens acesso às listas de spots.';

  @override
  String get spotDetailListCreatedAndAdded => 'Lista criada e spot adicionado!';

  @override
  String get spotDetailSpotAddedToList => 'Spot adicionado à lista!';

  @override
  String get spotDetailEditReportTooltip => 'Editar e reportar';

  @override
  String get spotDetailShareTooltip => 'Partilhar';

  @override
  String get spotDetailQuickActionSave => 'Guardar';

  @override
  String get spotDetailQuickActionEdit => 'Editar';

  @override
  String get spotDetailQuickActionShare => 'Partilhar';

  @override
  String get spotDetailQuickActionRate => 'Avaliar';

  @override
  String get spotDetailRatingTooltip =>
      'Classificação da comunidade e as tuas estrelas';

  @override
  String get spotDetailPresenceHereNow => 'Aqui agora';

  @override
  String get spotDetailCommunitySectionTitle => 'Comunidade';

  @override
  String get spotDetailCommunitySectionSubtitle =>
      'Faz check-in ou planeia uma sessão para que outros saibam quando estás aqui.';

  @override
  String get spotDetailCommunityNobodyHere =>
      'Ainda ninguém fez check-in. Faz check-in para mostrares que estás aqui.';

  @override
  String get spotDetailCommunityNobodyHereShort => 'Ainda ninguém aqui.';

  @override
  String get spotDetailCommunityNobodySocialShort =>
      'Ninguém aqui nem com plano ainda.';

  @override
  String get spotDetailCommunityActivityLoadError =>
      'Não foi possível carregar a atividade.';

  @override
  String get spotDetailCommunityActivityEmpty => 'Nada para mostrar agora.';

  @override
  String get spotDetailCommunityViewAll => 'Ver todos';

  @override
  String get spotDetailCommunityCheckInButton => 'Check-in';

  @override
  String get spotDetailCommunityEditCheckInButton => 'Editar check-in';

  @override
  String get spotDetailCommunitySignInToCheckInButton =>
      'Inicia sessão para fazer check-in';

  @override
  String get spotDetailCommunityPlanningVisitButton => 'Planear uma sessão';

  @override
  String get spotDetailCommunityPlanningVisitTooltip =>
      'Define quando vais treinar aqui.';

  @override
  String get spotDetailCommunityCheckInButtonTooltip =>
      'Mostra a outros que estás aqui agora.';

  @override
  String get spotDetailCommunityEditCheckInButtonTooltip =>
      'Atualizar o teu check-in.';

  @override
  String get spotDetailCommunitySignInToCheckInButtonTooltip =>
      'Inicia sessão para fazer check-in.';

  @override
  String get spotDetailCommunityPlanningToTrain => 'Sessões planeadas';

  @override
  String get spotDetailCommunityRecentlyTrained => 'Treinos recentes';

  @override
  String get spotDetailCommunityRecentTrainersTooltip =>
      'Pessoas que fizeram check-in aqui nos últimos 90 dias';

  @override
  String spotDetailCommunityTrainingVolumeBoth(
    int peopleCount,
    int checkInCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other:
          '$peopleCount pessoas treinaram aqui $checkInCount vezes nos últimos 90 dias',
      one: '1 pessoa treinou aqui $checkInCount vezes nos últimos 90 dias',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCommunityTrainingVolumePeople(int peopleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount pessoas treinaram aqui nos últimos 90 dias',
      one: '1 pessoa treinou aqui nos últimos 90 dias',
    );
    return '$_temp0';
  }

  @override
  String spotDetailCommunityRecentLastTrained(String when) {
    return 'Último treino $when';
  }

  @override
  String get spotDetailCommunityNobodyPlanningShort =>
      'Ainda sem sessões planeadas.';

  @override
  String get spotDetailCommunitySignInToPlanButton =>
      'Inicia sessão para planear uma sessão';

  @override
  String get spotDetailCommunityEditTrainingPlanButton => 'Editar sessão';

  @override
  String get spotCheckInDialogTitle => 'Check-in';

  @override
  String get spotCheckInDialogTitleEdit => 'Editar check-in';

  @override
  String get spotCheckInDialogIntroNew =>
      'Indica que estás a treinar aqui e mais ou menos até quando.';

  @override
  String get spotCheckInDialogIntroEdit =>
      'Altera chegada e fim, quem pode ver o check-in e a tua nota.';

  @override
  String get spotCheckInDialogSharePublic => 'Partilhar publicamente';

  @override
  String get spotCheckInDialogShareSub =>
      'Aparece neste spot até essa hora, e fica em Atividades depois.';

  @override
  String get spotCheckInDialogLabelArrived => 'Chegada';

  @override
  String get spotCheckInDialogLabelHereUntil => 'Aqui até';

  @override
  String get spotCheckInDialogLabelUntil => 'Até';

  @override
  String get spotCheckInDialogStillHere => 'Ainda aqui';

  @override
  String get spotCheckInDialogEndNow => 'Terminar agora';

  @override
  String get spotCheckInDialogCancel => 'Cancelar';

  @override
  String get spotCheckInDialogSave => 'Guardar';

  @override
  String get spotCheckInDialogDelete => 'Eliminar';

  @override
  String get spotCheckInDialogConfirmDeleteTitle => 'Eliminar check-in?';

  @override
  String get spotCheckInDialogConfirmDeleteBody =>
      'Remove esta visita do teu histórico. Não retira o spot da tua lista de sítios visitados.';

  @override
  String get spotCheckInDialogExtendBannerText =>
      'Tens um check-in recente expirado aqui.';

  @override
  String get spotCheckInDialogExtendInstead => 'Prolongar esse check-in';

  @override
  String spotCheckInDialogActiveElsewhereAtNamed(String spotName) {
    return 'Estás com check-in em $spotName. Fazer check-in aqui termina esse check-in.';
  }

  @override
  String get spotCheckInDialogActiveElsewhereUnnamed =>
      'Estás com check-in noutro spot. Fazer check-in aqui termina esse check-in.';

  @override
  String get spotCheckInDialogActiveElsewhereMultiple =>
      'Tens check-ins ativos noutros spots. Fazer check-in aqui termina esses check-ins.';

  @override
  String get spotCheckInDialogNudgeEarlier => '15 minutos antes';

  @override
  String get spotCheckInDialogNudgeLater => '15 minutos depois';

  @override
  String get spotCheckInDialogTrainingPlanConversionBanner =>
      'Ao guardar, a tua sessão planeada é substituída por este check-in. A hora de fim planeada fica pré-preenchida abaixo.';

  @override
  String get spotDetailSessionNoteLabel => 'Nota (opcional)';

  @override
  String get spotDetailSessionNoteHint => 'ex.: skills ou exercícios';

  @override
  String get spotTrainingPlanDialogTitle => 'Planear uma sessão aqui';

  @override
  String get spotTrainingPlanDialogTitleEdit => 'Editar sessão';

  @override
  String get spotTrainingPlanDialogCheckInCtaBody =>
      'Já estás aqui? Faz check-in para os outros saberem que chegaste.';

  @override
  String get spotTrainingPlanDialogCheckInCtaBodyEarly =>
      'Já chegaste? Faz check-in para os outros saberem.';

  @override
  String get spotTrainingPlanDialogCheckInCtaButton => 'Check-in';

  @override
  String get spotTrainingPlanDialogBody => 'Escolhe início e fim.';

  @override
  String get spotTrainingPlanDialogSharePublic => 'Partilhar publicamente';

  @override
  String get spotTrainingPlanDialogShareSub =>
      'Aparece neste spot e em Atividades.';

  @override
  String get spotTrainingPlanDialogStartLabel => 'Começa';

  @override
  String get spotTrainingPlanDialogEndLabel => 'Termina';

  @override
  String get spotTrainingPlanDialogSave => 'Guardar';

  @override
  String get spotTrainingPlanDialogCancel => 'Cancelar';

  @override
  String get spotTrainingPlanDialogDelete => 'Remover sessão';

  @override
  String get spotTrainingPlanDialogDeleteTitle => 'Remover esta sessão?';

  @override
  String get spotTrainingPlanDialogDeleteBody =>
      'Podes planear uma nova sessão a qualquer momento.';

  @override
  String get spotTrainingPlanValidationOrder =>
      'A hora de fim deve ser depois do início.';

  @override
  String get spotTrainingPlanValidationMinDuration => 'Mínimo 15 minutos.';

  @override
  String get spotTrainingPlanValidationMaxDuration => 'No máximo 12 horas.';

  @override
  String get spotTrainingPlanValidationStartTooFar =>
      'O início não pode ser daqui a mais de 30 dias.';

  @override
  String get spotTrainingPlanValidationEndNotFuture =>
      'A hora de fim deve estar no futuro.';

  @override
  String get spotTrainingPlanValidationInvalid =>
      'Intervalo de tempo inválido.';

  @override
  String get spotDetailTrainingPlanSaved => 'Sessão planeada guardada';

  @override
  String get spotDetailTrainingPlanUpdated => 'Sessão planeada atualizada';

  @override
  String get spotDetailTrainingPlanFailed =>
      'Não foi possível guardar a sessão planeada';

  @override
  String get spotDetailTrainingPlanRemoved => 'Sessão planeada removida';

  @override
  String get spotDetailTrainingPlanDeleteFailed =>
      'Não foi possível remover a sessão planeada';

  @override
  String get spotTrainingPlanListDialogTitle => 'Sessões planeadas';

  @override
  String get spotTrainingPlanListDialogSubtitle =>
      'Pessoas com sessão pública para este spot.';

  @override
  String get spotTrainingPlanListDialogClose => 'Fechar';

  @override
  String get spotTrainingPlanListEmpty => 'Ainda sem sessões públicas.';

  @override
  String get spotTrainingPlanListLoadError =>
      'Não foi possível carregar as sessões planeadas';

  @override
  String get spotTrainingPlanEditMine => 'Editar sessão';

  @override
  String get spotTrainingPlanJoin => 'Juntar-se';

  @override
  String get spotTrainingPlanOnlyYou => 'Só tu';

  @override
  String get spotTrainingPlanUnnamedPerson => 'Alguém';

  @override
  String spotTrainingPlanTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get spotDetailHiddenBanner =>
      'Este spot está oculto ao público. Provavelmente já não existe ou não cumpre as nossas regras. Não aparecerá nas pesquisas nem no mapa.';

  @override
  String spotDetailSourceRemovedBanner(String source) {
    return 'Este spot já não está listado em $source. Os dados podem estar desatualizados—confirma antes de visitares.';
  }

  @override
  String get spotDetailSourceRemovedUnknownSource => 'a fonte original';

  @override
  String get spotDetailSectionFeatures => 'Características';

  @override
  String get spotDetailSectionAccess => 'Acesso';

  @override
  String get spotDetailSectionFacilities => 'Instalações';

  @override
  String spotDetailJumpflixFetchFailed(String error) {
    return 'Falha ao obter Jumpflix: $error';
  }

  @override
  String get spotDetailBrandYoutube => 'YouTube';

  @override
  String get spotDetailBrandJumpflix => 'Jumpflix';

  @override
  String get spotDetailBrandAsSeenIn => 'Como em';

  @override
  String get spotDetailLoading => 'A carregar…';

  @override
  String get spotDetailLoadingYourRating => 'A carregar a tua avaliação…';

  @override
  String get spotDetailRateThisSpot => 'Avaliar este spot';

  @override
  String get spotDetailHeaderNoRatingsYet => 'Ainda sem avaliações';

  @override
  String get spotDetailCouldNotLoadProfile =>
      'Não foi possível carregar o teu perfil.';

  @override
  String get spotDetailRefreshPageToRate => 'Atualiza a página para avaliar.';

  @override
  String get spotDetailSignInToRateTitle =>
      'Inicia sessão para avaliar este spot';

  @override
  String get spotDetailSignInToRateSubtitle =>
      'Inicia sessão para deixar uma avaliação.';

  @override
  String get spotDetailSignInButton => 'Iniciar sessão';

  @override
  String get spotDetailCreateAccountButton => 'Criar conta';

  @override
  String get spotDetailMapSwitchToMap => 'Ver mapa';

  @override
  String get spotDetailMapSwitchToSatellite => 'Ver satélite';

  @override
  String get spotDetailMapLocateOnMap => 'Ver no mapa';

  @override
  String get spotDetailDuplicateOf => 'Duplicado de';

  @override
  String get spotDetailOriginalSpotFallback => 'Spot original';

  @override
  String get spotDetailAlsoBasedOn => 'Também baseado em';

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
      'Inicia sessão para guardar spots';

  @override
  String get spotDetailSaveMenuSignInBody =>
      'Adiciona este spot a «Quero visitar», «Já estive» ou às tuas listas. Inicia sessão ou cria uma conta gratuita.';

  @override
  String get spotDetailSaveMenuLogInOrCreate => 'Iniciar sessão ou criar conta';

  @override
  String get spotDetailSaveTooltipUpdating => 'A atualizar…';

  @override
  String get spotDetailSaveTooltipWantToVisit => 'Guardado: Quero visitar';

  @override
  String get spotDetailSaveTooltipBeenHere => 'Guardado: Já estive';

  @override
  String get spotDetailSaveTooltipGeneric => 'Guardar spot';

  @override
  String get spotDetailRemovedFromWantToVisit => 'Removido de Quero visitar';

  @override
  String get spotDetailFailedToRemove => 'Falha ao remover';

  @override
  String get spotDetailAddedToWantToVisit => 'Adicionado a Quero visitar';

  @override
  String get spotDetailFailedToAdd => 'Falha ao adicionar';

  @override
  String get spotDetailRemovedFromBeenHere => 'Removido de Já estive';

  @override
  String get spotDetailAddedToBeenHere => 'Adicionado a Já estive';

  @override
  String get spotDetailWantToVisit => 'Quero visitar';

  @override
  String get spotDetailBeenHere => 'Já estive';

  @override
  String get spotDetailViewFullListTooltip => 'Ver lista completa';

  @override
  String get spotDetailAddToCustomList => 'Adicionar a uma lista';

  @override
  String get spotDetailListNameEmpty => 'O nome da lista não pode estar vazio';

  @override
  String get spotDetailFailedAddToListGeneric =>
      'Não foi possível adicionar o spot à lista';

  @override
  String get spotDetailFailedCreateList => 'Não foi possível criar a lista';

  @override
  String get spotDetailFailedAddToSomeLists =>
      'Não foi possível adicionar o spot a algumas listas';

  @override
  String spotDetailAddToListTitle(String name) {
    return 'Adicionar a $name';
  }

  @override
  String get spotDetailSelectSections => 'Escolhe uma secção';

  @override
  String spotDetailSectionEntryCount(int count) {
    return 'Secção ($count spots)';
  }

  @override
  String get spotDetailAddToNewSection => 'Adicionar a nova secção';

  @override
  String get spotDetailSectionNameOptional => 'Nome da secção (opcional)';

  @override
  String get spotDetailNoteOptional => 'Nota (opcional)';

  @override
  String get spotDetailSkip => 'Ignorar';

  @override
  String get spotDetailAdd => 'Adicionar';

  @override
  String get spotDetailAddToListDialogTitle => 'Adicionar à lista';

  @override
  String get spotDetailAlreadyInLists => 'Já está nestas listas:';

  @override
  String get spotDetailNoListsYet =>
      'Ainda não tens listas. Cria uma para começar!';

  @override
  String get spotDetailSelectListsPrompt => 'Escolhe uma lista';

  @override
  String get spotDetailCreateNewList => 'Criar lista nova';

  @override
  String get spotDetailListNameLabel => 'Nome da lista';

  @override
  String get spotDetailListNameHint => 'ex.: Os meus spots favoritos';

  @override
  String get spotDetailListDescriptionLabel => 'Descrição';

  @override
  String get spotDetailListDescriptionHint =>
      'Adiciona uma descrição para esta lista';

  @override
  String get spotDetailVisibilityLabel => 'Visibilidade';

  @override
  String get spotDetailCreateAndAdd => 'Criar e adicionar';

  @override
  String get spotDetailReportDuplicateTitle => 'Reportar spot duplicado';

  @override
  String get spotDetailReportDuplicateIntro =>
      'Seleciona o spot do qual este é duplicado.';

  @override
  String get spotDetailEmailInvalid => 'Introduz um e-mail válido.';

  @override
  String get spotDetailEmailRequired => 'Introduz um e-mail.';

  @override
  String get spotDetailSubmitReport => 'Enviar relatório';

  @override
  String get spotDetailReportThisSpotTitle => 'Reportar este spot';

  @override
  String spotDetailReportIntro(String name) {
    return 'Diz-nos o que está errado com $name. Os moderadores vão rever o relatório.';
  }

  @override
  String get spotDetailReportWhatWrong => 'O que está a acontecer?';

  @override
  String get spotDetailReportCategoryLabel => 'Escolhe uma categoria';

  @override
  String get spotDetailReportCategoryHint =>
      'Escolhe uma categoria de relatório';

  @override
  String get spotDetailReportDescribeIssue => 'Descreve o problema';

  @override
  String get spotDetailReportDescribeIssueHint =>
      'Diz-nos o que não corresponde à realidade';

  @override
  String get spotDetailReportAdditionalDetails => 'Detalhes adicionais';

  @override
  String get spotDetailReportAdditionalDetailsHint =>
      'Mais alguma coisa que devamos saber?';

  @override
  String get spotDetailReportEmailLabel => 'E-mail';

  @override
  String get spotDetailReportEmailHelper =>
      'Só te contactamos sobre este relatório.';

  @override
  String spotDetailReportReachOutAt(String email) {
    return 'Se precisarmos de mais informações, contactamos-te em $email.';
  }

  @override
  String get spotDetailReportReachOutAccount =>
      'Se precisarmos de mais informações, usamos o e-mail da tua conta.';

  @override
  String get spotDetailReportCategoryOtherDescribe =>
      'Descreve o problema ao escolheres «Outro».';

  @override
  String get spotDetailReportCategoryRequired => 'Escolhe uma categoria.';

  @override
  String get spotDetailReportSendFailed =>
      'Não foi possível enviar o relatório. Tenta novamente.';

  @override
  String get spotDetailReportCategoryClosed => 'Spot fechado ou removido';

  @override
  String get spotDetailReportCategoryInaccurate =>
      'Localização ou dados parecem incorretos';

  @override
  String get spotDetailReportCategoryUnsafe => 'Condições inseguras';

  @override
  String get spotDetailReportCategoryNotASpot => 'Não é um spot';

  @override
  String get spotDetailReportCategoryOther => 'Outro';

  @override
  String get spotDetailReportCategoryClosedDesc =>
      'O spot foi fechado, demolido ou removido de forma permanente e já não é acessível. Dá mais detalhes abaixo.';

  @override
  String get spotDetailReportCategoryInaccurateDesc =>
      'Algo neste spot parece errado: o pin, o nome, a descrição ou a morada podem estar incorretos. Usa isto quando não sabes qual é a informação correta. Descreve abaixo o que parece incorreto. Se sabes o que alterar, usa «Sugerir edição» no menu do spot.';

  @override
  String get spotDetailReportCategoryUnsafeDesc =>
      'O spot tornou-se perigoso (estrutura, ambiente, etc.). Explica abaixo o que é inseguro.';

  @override
  String get spotDetailReportCategoryNotASpotDesc =>
      'Apenas para casos objetivos: spam, locais inválidos (ex. mar), residências privadas, cidades inteiras ou entradas claramente inválidas. Para opiniões sobre qualidade, usa a avaliação. Explica por que não é um spot.';

  @override
  String get spotDetailReportCategoryOtherDesc =>
      'Qualquer outro problema. Descreve no campo abaixo.';

  @override
  String get spotDetailMarkDuplicateTitle => 'Marcar como duplicado';

  @override
  String get spotDetailMarkDuplicateBody =>
      'Tens a certeza de que queres marcar este spot como duplicado? Podes reverter mais tarde.';

  @override
  String get spotDetailMarkDuplicateAddToOriginal =>
      'Escolhe o que adicionar ao spot original:';

  @override
  String get spotDetailMarkDuplicatePhotos => 'Fotos';

  @override
  String get spotDetailMarkDuplicateYoutube => 'Ligações do YouTube';

  @override
  String get spotDetailMarkDuplicateOverwrite =>
      'Escolhe o que substituir no spot original (se definido):';

  @override
  String get spotDetailMarkDuplicateName => 'Nome';

  @override
  String get spotDetailMarkDuplicateDescription => 'Descrição';

  @override
  String get spotDetailMarkDuplicateLocation => 'Localização';

  @override
  String get spotDetailMarkDuplicateSpotAttributes => 'Atributos do spot';

  @override
  String get spotDetailConfirm => 'Confirmar';

  @override
  String get spotDetailPickImagesFailed =>
      'Não foi possível escolher imagens. Tenta novamente.';

  @override
  String get spotDetailSelectAtLeastOnePhoto => 'Seleciona pelo menos uma foto';

  @override
  String get spotDetailSuggestPhotosTitle => 'Sugerir fotos';

  @override
  String get spotDetailSuggestPhotosIntro =>
      'Envia fotos para adicionar a este spot. Os moderadores revêem antes de publicar.';

  @override
  String get spotDetailSelectPhotos => 'Selecionar fotos';

  @override
  String get spotDetailPickPhotos => 'Escolher fotos';

  @override
  String get spotDetailAdditionalDetailsOptional =>
      'Detalhes adicionais (opcional)';

  @override
  String get spotDetailAdditionalDetailsHint =>
      'Mais informação sobre estas fotos…';

  @override
  String get spotDetailSuggestPhotosEmailHelper =>
      'Só te contactamos sobre esta sugestão.';

  @override
  String get spotDetailSuggestPhotosSubmitFailed =>
      'Não foi possível enviar a sugestão de fotos. Tenta novamente.';

  @override
  String spotDetailSuggestPhotosSubmitError(String error) {
    return 'Erro ao enviar sugestão de fotos: $error';
  }

  @override
  String get spotDetailSuggestEditTitle => 'Sugerir edição';

  @override
  String get spotDetailSuggestEditIntro =>
      'Propõe alterações a este spot. Os moderadores revêem as sugestões.';

  @override
  String get spotDetailSuggestEditSuggestChange =>
      'Sugere pelo menos uma alteração.';

  @override
  String get spotDetailSuggestEditSubmitFailed =>
      'Não foi possível enviar a sugestão de edição. Tenta novamente.';

  @override
  String spotDetailSuggestEditSubmitError(String error) {
    return 'Erro ao enviar sugestão de edição: $error';
  }

  @override
  String get spotDetailGeocoding => 'Geocodificação…';

  @override
  String get spotDetailChangeLocationPicked =>
      'Alterar localização (escolhida)';

  @override
  String get spotDetailPickLocationOnMap =>
      'Escolher outra localização no mapa';

  @override
  String get spotDetailFieldTitle => 'Título';

  @override
  String get spotDetailFieldTitleHint => 'Título do spot';

  @override
  String get spotDetailFieldDescription => 'Descrição';

  @override
  String get spotDetailFieldDescriptionHint => 'Descrição do spot';

  @override
  String get spotDetailFieldSpotAttributes => 'Atributos do spot';

  @override
  String get spotDetailSuggestEditEmailHelper =>
      'Só te contactamos sobre esta sugestão.';

  @override
  String get spotDetailSuggestEditYoutubeHint =>
      'Sugere um ou mais vídeos do YouTube para este spot. Introduz IDs ou URLs (p. ex., dQw4w9WgXcQ ou https://www.youtube.com/watch?v=dQw4w9WgXcQ). Arrasta para reordenar.';

  @override
  String get spotDetailMustBeLoggedInToRate =>
      'Tens de ter sessão iniciada para avaliar spots';

  @override
  String spotDetailRatingSubmitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Avaliação de $count estrelas enviada!',
      one: 'Avaliação de 1 estrela enviada!',
    );
    return '$_temp0';
  }

  @override
  String get spotDetailRatingSubmitFailed =>
      'Não foi possível enviar a avaliação. Tenta novamente.';

  @override
  String get spotDetailRatingCleared => 'Avaliação removida';

  @override
  String get spotDetailRatingClearFailed =>
      'Não foi possível remover a avaliação. Tenta novamente.';

  @override
  String get spotDetailRatingPublicDisclosure =>
      'As avaliações são públicas neste spot e podem aparecer por perto.';

  @override
  String get spotDetailClearRating => 'Remover avaliação';

  @override
  String get spotDetailCurrentRatings => 'Quem avaliou';

  @override
  String get spotDetailRemoveRaterRating => 'Remover avaliação';

  @override
  String get spotDetailRemoveRaterRatingTitle => 'Remover esta avaliação?';

  @override
  String spotDetailRemoveRaterRatingMessage(String name, String score) {
    return 'A avaliação de $name ($score ★) será removida deste spot e a avaliação média será atualizada. Não é possível anular.';
  }

  @override
  String get spotDetailRemoveRaterRatingConfirm => 'Remover';

  @override
  String get spotDetailRemoveRaterRatingCancel => 'Cancelar';

  @override
  String get communityAdminRemoveCheckIn => 'Remover check-in';

  @override
  String get communityAdminRemoveCheckInTitle => 'Remover este check-in?';

  @override
  String communityAdminRemoveCheckInMessage(String name) {
    return 'O check-in de $name será removido deste spot. Não é possível anular.';
  }

  @override
  String get communityAdminRemoveTrainingPlan => 'Remover sessão planeada';

  @override
  String get communityAdminRemoveTrainingPlanTitle =>
      'Remover esta sessão planeada?';

  @override
  String communityAdminRemoveTrainingPlanMessage(String name) {
    return 'A sessão planeada de $name será removida deste spot. Não é possível anular.';
  }

  @override
  String get communityAdminRemoveConfirm => 'Remover';

  @override
  String get communityAdminRemoveCancel => 'Cancelar';

  @override
  String get communityAdminRemoveRecentTrainer => 'Remover check-ins recentes';

  @override
  String get communityAdminRemoveRecentTrainerTitle =>
      'Remover os check-ins recentes?';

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
          'Os $count check-ins de $name neste spot dos últimos $days dias serão removidos. Não é possível anular.',
      one:
          'O check-in de $name neste spot dos últimos $days dias será removido. Não é possível anular.',
    );
    return '$_temp0';
  }

  @override
  String communityAdminRemoveRecentTrainerDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins removidos',
      one: 'Check-in removido',
    );
    return '$_temp0';
  }

  @override
  String get communityAdminRemoveRecentTrainerNothing =>
      'Não há mais check-ins públicos para remover';

  @override
  String get eventInterestAdminRemove => 'Remover da lista';

  @override
  String get eventInterestAdminRemoveTitle => 'Remover esta pessoa?';

  @override
  String eventInterestAdminRemoveMessage(String name, String status) {
    return '$name ($status) será removido(a) da lista deste evento. Não é possível anular.';
  }

  @override
  String get eventInterestAdminRemoved => 'Removido(a) da lista';

  @override
  String get eventInterestAdminRemoveFailed =>
      'Não foi possível remover da lista';

  @override
  String spotDetailRatingSubmitError(String error) {
    return 'Erro ao enviar avaliação: $error';
  }

  @override
  String get spotDetailNotExternalSource =>
      'Este spot não vem de uma fonte externa.';

  @override
  String get spotDetailMustBeLoggedInCreateNative =>
      'Tens de ter sessão iniciada para criar um spot nativo.';

  @override
  String get spotDetailCreateNativeDialogTitle => 'Criar spot nativo';

  @override
  String get spotDetailCreateNativeDialogBody =>
      'Será criado um spot nativo com base neste e o spot atual será marcado como duplicado. Todos os dados (nome, descrição, localização, fotos, ligações YouTube, atributos) serão copiados.\n\nNota: os administradores podem remover spots e ligações de duplicado se necessário.';

  @override
  String get spotDetailCreateButton => 'Criar';

  @override
  String get spotDetailUnableCreateNativeNow =>
      'Não é possível criar um spot nativo de momento.';

  @override
  String get spotDetailFailedCreateNativeSpot =>
      'Não foi possível criar o spot nativo';

  @override
  String get spotDetailNativeCreatedDuplicateMarked =>
      'Spot nativo criado e spot atual marcado como duplicado.';

  @override
  String get spotDetailFailedMarkDuplicateGeneric =>
      'Não foi possível marcar como duplicado';

  @override
  String spotDetailErrorCreatingNativeSpot(String error) {
    return 'Erro ao criar spot nativo: $error';
  }

  @override
  String get spotDetailUnableMarkDuplicateNow =>
      'Não é possível marcar este spot como duplicado de momento.';

  @override
  String get spotDetailAlreadyMarkedDuplicate =>
      'Este spot já está marcado como duplicado.';

  @override
  String get spotDetailSpotMarkedDuplicateSuccess =>
      'Spot marcado como duplicado.';

  @override
  String spotDetailErrorMarkingDuplicateSpot(String error) {
    return 'Erro ao marcar como duplicado: $error';
  }

  @override
  String get spotDetailModeratorsOnlyHideUnhide =>
      'Apenas moderadores podem ocultar ou mostrar spots.';

  @override
  String get spotDetailHideSpotTitle => 'Ocultar spot';

  @override
  String get spotDetailUnhideSpotTitle => 'Mostrar spot';

  @override
  String get spotDetailHideSpotMessage =>
      'O spot deixa de ser visível ao público. Não aparece nas pesquisas nem no mapa, mas os dados são guardados e podem ser mostrados depois.';

  @override
  String get spotDetailUnhideSpotMessage =>
      'O spot volta a ser público e aparece nas pesquisas e no mapa.';

  @override
  String get spotDetailActionHide => 'Ocultar';

  @override
  String get spotDetailActionUnhide => 'Mostrar';

  @override
  String get spotDetailUnableHideUnhideNow =>
      'Não é possível ocultar ou mostrar este spot de momento.';

  @override
  String get spotDetailSpotHiddenSuccess => 'Spot ocultado.';

  @override
  String get spotDetailSpotUnhiddenSuccess => 'Spot visível novamente.';

  @override
  String get spotDetailFailedHideSpot => 'Não foi possível ocultar o spot';

  @override
  String get spotDetailFailedUnhideSpot => 'Não foi possível mostrar o spot';

  @override
  String spotDetailErrorHidingSpot(String error) {
    return 'Erro ao ocultar: $error';
  }

  @override
  String spotDetailErrorUnhidingSpot(String error) {
    return 'Erro ao mostrar: $error';
  }

  @override
  String get spotDetailNotMarkedAsDuplicate =>
      'Este spot não está marcado como duplicado.';

  @override
  String get spotDetailModeratorsOnlyRemoveDuplicateStatus =>
      'Apenas moderadores podem remover o estado de duplicado.';

  @override
  String get spotDetailRemoveDuplicateDialogBody =>
      'O estado de duplicado será removido; o spot deixa de ser considerado duplicado.\n\nContinuar?';

  @override
  String get spotDetailRemoveButton => 'Remover';

  @override
  String get spotDetailUnableRemoveDuplicateStatusNow =>
      'Não é possível remover o estado de duplicado de momento.';

  @override
  String get spotDetailDuplicateStatusRemovedSuccess =>
      'Estado de duplicado removido.';

  @override
  String get spotDetailFailedRemoveDuplicateStatusGeneric =>
      'Não foi possível remover o estado de duplicado';

  @override
  String spotDetailErrorRemovingDuplicateStatus(String error) {
    return 'Erro ao remover estado de duplicado: $error';
  }

  @override
  String get spotDetailCheckingLinkedData => 'A verificar dados ligados…';

  @override
  String get spotDetailDeleteSpotDialogTitle => 'Eliminar spot';

  @override
  String get spotDetailDeleteSpotConfirmMessage =>
      'Tens a certeza de que queres eliminar este spot? Esta ação não pode ser anulada.';

  @override
  String get spotDetailLinkedDataHeading => 'Este spot tem dados ligados:';

  @override
  String spotDetailLinkedRatingsLine(int count) {
    return '• Avaliações: $count';
  }

  @override
  String spotDetailLinkedReportsLine(int count) {
    return '• Relatórios em aberto: $count';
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
    return '• Sessões planeadas: $count';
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
    return '• Marcado como «Já estive»: $count';
  }

  @override
  String spotDetailLinkedWantToVisitLine(int count) {
    return '• Marcado como «Quero visitar»: $count';
  }

  @override
  String get spotDetailResolveLinksBeforeDelete =>
      'Resolve estas ligações antes de eliminar o spot.';

  @override
  String get spotDetailDeleteCheckFailed =>
      'Não foi possível verificar o que está ligado a este spot, por isso não pode ser eliminado agora. Fecha isto e tenta novamente.';

  @override
  String get spotDetailDeleteReportsHeading => 'Relatórios sobre este spot';

  @override
  String get spotDetailDeleteDoneReportsDontBlock =>
      'Relatórios concluídos não impedem a eliminação.';

  @override
  String get spotDetailDeleteReportStatusNew => 'Novo';

  @override
  String get spotDetailDeleteReportStatusReviewing => 'Em revisão';

  @override
  String get spotDetailDeleteReportStatusDone => 'Concluído';

  @override
  String get spotDetailDeleteReportCategoryDuplicate => 'Spot duplicado';

  @override
  String get spotDetailDeleteReportCategoryPhotos => 'Sugestão de fotos';

  @override
  String get spotDetailDeleteReportCategoryEdit => 'Sugestão de alteração';

  @override
  String spotDetailDeleteReportNamesThisOriginal(String spotName) {
    return 'Reporta $spotName como duplicado deste spot';
  }

  @override
  String get spotDetailDeleteOpenReportQueue => 'Abrir a fila de relatórios';

  @override
  String get spotDetailSpotDeletedSuccess => 'Spot eliminado.';

  @override
  String get spotDetailFailedDeleteSpot => 'Não foi possível eliminar o spot';

  @override
  String spotDetailErrorDeletingSpot(String error) {
    return 'Erro ao eliminar o spot: $error';
  }

  @override
  String get spotDetailFlagDuplicateDialogTitle => 'Marcar como duplicado';

  @override
  String get spotDetailFlagDuplicateIntro =>
      'Este spot parece um duplicado de outro. Seleciona o spot original abaixo.';

  @override
  String get spotDetailFlagDuplicateWhichQuestion => 'De que spot é duplicado?';

  @override
  String get spotDetailDuplicateSearchHint =>
      'Cola o URL do spot ou introduz o ID';

  @override
  String get spotDetailSearch => 'Pesquisar';

  @override
  String get spotDetailNearbySpotsWithin50m =>
      'Spots próximos (num raio de ~50 m)';

  @override
  String get spotDetailFoundSpot => 'Spot encontrado';

  @override
  String spotDetailSpotIdLabel(String id) {
    return 'ID do spot: $id';
  }

  @override
  String get spotDetailRemoveSelectionTooltip => 'Remover seleção';

  @override
  String get spotDetailImageFailedToLoad =>
      'Não foi possível carregar a imagem';

  @override
  String get spotDetailClose => 'Fechar';

  @override
  String spotDetailExpandMoreCount(int count) {
    return 'mais $count';
  }

  @override
  String get spotDetailSubmit => 'Enviar';

  @override
  String get spotDetailDuplicateReportSelectRequired =>
      'Seleciona o spot do qual este é duplicado.';

  @override
  String get spotDetailDuplicateSearchEmpty => 'Introduz um ID ou URL do spot';

  @override
  String get spotDetailDuplicateInvalidUrl => 'ID ou URL do spot inválidos';

  @override
  String get spotDetailDuplicateCannotSelectSelf =>
      'Um spot não pode ser duplicado de si próprio';

  @override
  String get spotDetailDuplicateSpotNotFound => 'Spot não encontrado';

  @override
  String spotDetailDuplicateFailedLoadSpot(String error) {
    return 'Não foi possível carregar o spot: $error';
  }

  @override
  String get sourceDetailsLoadingSource => 'A carregar fonte...';

  @override
  String get sourceDetailsErrorTitle => 'Erro';

  @override
  String get sourceDetailsNotFound => 'Fonte não encontrada';

  @override
  String get sourceDetailsTotalSpots => 'Total de spots';

  @override
  String get sourceDetailsFolders => 'Pastas';

  @override
  String get sourceDetailsGoToSource => 'Ir para a fonte';

  @override
  String get sourceDetailsAdded => 'Adicionado';

  @override
  String get sourceDetailsLastImported => 'Última importação';

  @override
  String sourceDetailsRelativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count dias',
      one: 'Há 1 dia',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count horas',
      one: 'Há 1 hora',
    );
    return '$_temp0';
  }

  @override
  String sourceDetailsRelativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count minutos',
      one: 'Há 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get sourceDetailsRelativeJustNow => 'Agora mesmo';

  @override
  String get eventSourceDetailsLoadingSource =>
      'A carregar fonte de eventos...';

  @override
  String get eventSourceDetailsTotalEvents => 'Total de eventos';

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
    return 'Inicia sessão para ver a tua lista «$listName»';
  }

  @override
  String spotTrackingNoSpotsInList(String listName) {
    return 'Sem spots em $listName';
  }

  @override
  String get spotTrackingAddedEmptyHint =>
      'Os spots que adicionas ao mapa aparecem aqui';

  @override
  String get spotTrackingAddedVisibilityUpdateFailed =>
      'Não foi possível atualizar a visibilidade da lista';

  @override
  String get spotTrackingBuiltInListVisibilityUpdateFailed =>
      'Não foi possível atualizar a visibilidade da lista';

  @override
  String get spotTrackingRatedEmptyHint => 'Os spots que avalias aparecem aqui';

  @override
  String get spotTrackingAddedListPublicVisibilityHelp =>
      'Visível no teu perfil. Também és indicado como criador em cada spot.';

  @override
  String get spotTrackingAddedListPrivateVisibilityHelp =>
      'Só tu vês esta lista. Continuas a ser indicado como criador em cada spot.';

  @override
  String get spotTrackingRatedListPublicVisibilityHelp =>
      'Visível no teu perfil. As tuas avaliações também aparecem em cada spot.';

  @override
  String get spotTrackingRatedListPrivateVisibilityHelp =>
      'Só tu vês esta lista. As tuas avaliações continuam em cada spot.';

  @override
  String get spotListSaveTooltipSaveList => 'Guardar lista';

  @override
  String get spotListSaveTooltipSavedList => 'Lista guardada';

  @override
  String get spotListSaveSignInTitle => 'Inicia sessão para guardar listas';

  @override
  String get spotListSaveSignInBody =>
      'Guarda a lista de spots de outra pessoa nas tuas listas para poderes abri-la novamente mais tarde.';

  @override
  String get spotListSaveSavedToProfile => 'Lista guardada nas tuas listas';

  @override
  String get spotListSaveCouldNotSaveList => 'Não foi possível guardar a lista';

  @override
  String get spotListSaveRemovedFromSavedLists =>
      'Removida das listas guardadas';

  @override
  String get spotListSaveCouldNotRemoveList =>
      'Não foi possível remover a lista';

  @override
  String get spotListSaveActionSaveList => 'Guardar lista';

  @override
  String get spotListSaveActionRemoveFromSaved => 'Remover das guardadas';

  @override
  String get spotListSaveActionViewSavedLists => 'Ver listas guardadas';

  @override
  String get spotListDetailListNotFoundOrNotAccessible =>
      'Lista não encontrada ou sem acesso';

  @override
  String get spotListDetailDeleteListTitle => 'Eliminar lista';

  @override
  String spotListDetailDeleteListConfirmation(String name) {
    return 'Tens a certeza de que queres eliminar \"$name\"? Esta ação não pode ser anulada.';
  }

  @override
  String get spotListDetailDeleteAction => 'Eliminar';

  @override
  String get spotListDetailListDeleted => 'Lista eliminada';

  @override
  String get spotListDetailFailedToDeleteList =>
      'Não foi possível eliminar a lista';

  @override
  String get spotListDetailNoSpotsInThisList => 'Sem spots nesta lista';

  @override
  String get spotListDetailEditListTitle => 'Editar lista';

  @override
  String get spotListEditNameLabel => 'Nome da lista *';

  @override
  String get spotListDetailMoreInfoLinkLabel => 'Ligação com mais informação';

  @override
  String get spotListDetailMoreInfoLinkHint => 'https://…';

  @override
  String get spotListDetailMoreInfoLinkHelper =>
      'Uma página na web com mais informação sobre esta lista';

  @override
  String get spotListDetailMoreInfoLinkValidationError =>
      'A ligação com mais informação tem de ser um URL válido (http ou https), por exemplo example.com ou https://example.com/pagina';

  @override
  String get spotListDetailSave => 'Guardar';

  @override
  String get spotListDetailListUpdated => 'Lista atualizada';

  @override
  String get spotListDetailFailedToUpdateList =>
      'Não foi possível atualizar a lista';

  @override
  String get spotListDetailVisibilityPublicList => 'Lista pública';

  @override
  String get spotListDetailVisibilityUnlistedList => 'Lista não listada';

  @override
  String get spotListDetailVisibilityPrivateList => 'Lista privada';

  @override
  String get spotListDetailCouldNotOpenProfile =>
      'Não foi possível abrir o perfil';

  @override
  String spotListDetailCreatedPart(String visibility, int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility com $_temp0, criada $date';
  }

  @override
  String get spotListDetailCreatedBySuffix => ' por ';

  @override
  String spotListDetailLastUpdatedPart(String date) {
    return ', e atualizada pela última vez $date.';
  }

  @override
  String get spotListDetailMoreInformationOn => 'Mais informação em ';

  @override
  String get detailExternalLinkCaption => 'Mais informação';

  @override
  String detailExternalLinkOpenSemantics(String host) {
    return 'Abrir $host';
  }

  @override
  String get spotListDetailCopiedToClipboard =>
      'Lista copiada para a área de transferência!';

  @override
  String spotListDetailCopyFailed(String error) {
    return 'Não foi possível copiar a lista: $error';
  }

  @override
  String get spotListDetailHighlightListOnMap => 'Destacar lista no mapa';

  @override
  String get spotListDetailEditListTooltip => 'Editar lista';

  @override
  String get spotListDetailMenuEditList => 'Editar lista';

  @override
  String get spotListDetailMenuManageAccess => 'Gerir acesso';

  @override
  String get spotListsHubSharedWithMe => 'Partilhado comigo';

  @override
  String spotListsHubSharedPending(String role) {
    return 'Convite pendente · $role';
  }

  @override
  String spotListsHubSharedAccepted(String role) {
    return 'Partilhado · $role';
  }

  @override
  String get spotListAccessTitle => 'Acesso';

  @override
  String get spotListAccessSubtitle =>
      'Convida pessoas por nome de utilizador, id de utilizador ou URL de perfil.';

  @override
  String get spotListAccessInviteeLabel =>
      'Nome de utilizador, id ou URL de perfil';

  @override
  String get spotListAccessInviteeHint =>
      'trainer ou https://parkour.spot/user/…';

  @override
  String get spotListAccessInviteeRequired =>
      'Introduz um nome de utilizador, id ou URL de perfil';

  @override
  String get spotListAccessRoleEdit => 'Pode editar';

  @override
  String get spotListAccessRoleView => 'Só ver';

  @override
  String get spotListAccessSendInvite => 'Enviar convite';

  @override
  String get spotListAccessPeopleTitle => 'Pessoas com acesso';

  @override
  String get spotListAccessNobodyYet => 'Ninguém mais tem acesso ainda';

  @override
  String get spotListAccessStatusPending => 'Pendente';

  @override
  String get spotListAccessStatusAccepted => 'Aceite';

  @override
  String get spotListAccessCancelInvite => 'Cancelar convite';

  @override
  String get spotListAccessRemoveAccess => 'Remover acesso';

  @override
  String get spotListAccessInviteSent => 'Convite enviado';

  @override
  String get spotListAccessInviteFailed => 'Não foi possível enviar o convite';

  @override
  String get spotListAccessUpdateFailed =>
      'Não foi possível atualizar o acesso';

  @override
  String get spotListAccessRemovedMember => 'Acesso removido';

  @override
  String get spotListAccessLeftList => 'Saíste desta lista';

  @override
  String get spotListAccessAccept => 'Aceitar';

  @override
  String get spotListAccessDecline => 'Recusar';

  @override
  String get spotListAccessLeave => 'Sair da lista';

  @override
  String get spotListAccessAccepted => 'Convite aceite';

  @override
  String get spotListAccessDeclined => 'Convite recusado';

  @override
  String get spotListAccessNoAccess =>
      'Não tens acesso partilhado a esta lista';

  @override
  String get spotListAccessYourPendingInvite =>
      'Tens um convite pendente para esta lista';

  @override
  String spotListAccessYourAccess(String role) {
    return 'O teu acesso: $role';
  }

  @override
  String get featuredSpotListsSectionTitle => 'Listas de spots em destaque';

  @override
  String get spotListFeaturedBadge => 'Lista de spots em destaque';

  @override
  String get spotListFeaturedBadgeShort => 'Em destaque';

  @override
  String spotListSummaryMeta(String visibility, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '$count spot',
    );
    return '$visibility com $_temp0';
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
    return '$visibility com $_temp0 por $name';
  }

  @override
  String get spotListFeaturedTooltip =>
      'Destacada pela equipe Parkour·Spot para a comunidade descobrir.';

  @override
  String get spotListFeatureThisList => 'Destacar';

  @override
  String get spotListRemoveFromFeatured => 'Remover destaque';

  @override
  String get spotListFeaturedUpdated => 'Status de destaque atualizado';

  @override
  String get spotListFeaturedUpdateFailed =>
      'Não foi possível atualizar o status de destaque';

  @override
  String get spotListFeaturePublicOnlyHint =>
      'Só listas públicas podem ser destacadas';

  @override
  String get spotOnFeaturedListsTitle => 'Em listas em destaque';

  @override
  String get spotListEditDiscardTitle => 'Descartar alterações?';

  @override
  String get spotListEditDiscardMessage =>
      'As tuas edições desta lista serão perdidas.';

  @override
  String get spotListEditDiscardAction => 'Descartar';

  @override
  String get spotListEditAddSection => 'Adicionar secção';

  @override
  String get spotListEditAddSpots => 'Adicionar spots';

  @override
  String get spotListEditAddSpotsTooltip => 'Adicionar spots a esta secção';

  @override
  String get spotListEditAddSpotsToListTooltip => 'Adicionar spots';

  @override
  String get spotListEditNoSpotsInList => 'Ainda não há spots nesta lista';

  @override
  String get spotListEditSectionTitleLabel => 'Título da secção';

  @override
  String get spotListEditSectionTextLabel => 'Texto da secção';

  @override
  String get spotListEditAddSectionTitle => 'Adicionar título';

  @override
  String get spotListEditEditSectionTooltip => 'Editar secção';

  @override
  String get spotListEditDoneSectionTooltip => 'Concluído';

  @override
  String get spotListEditNoSpotsInSection => 'Nenhum spot nesta secção';

  @override
  String get spotListEditEmptySectionsRemovedOnSave =>
      'Secções vazias serão removidas ao guardar';

  @override
  String get spotListEditRemoveSpotTitle => 'Remover da lista';

  @override
  String spotListEditRemoveSpotMessage(String name) {
    return 'Remover \"$name\" desta lista?';
  }

  @override
  String get spotListEditRemoveSpotAction => 'Remover';

  @override
  String get spotListEditRemoveSpotTooltip => 'Remover da lista';

  @override
  String get spotListEditAddNoteTooltip => 'Adicionar nota';

  @override
  String get spotListEditEditNoteTooltip => 'Editar nota';

  @override
  String get spotListEditNoteLabel => 'Nota para este spot';

  @override
  String get spotListEditRemoveNoteTooltip => 'Remover nota';

  @override
  String get spotListEditDoneNoteTooltip => 'Concluído';

  @override
  String get spotListEditDeleteSectionTooltip => 'Eliminar secção';

  @override
  String get spotListEditDeleteSectionTitle => 'Eliminar secção?';

  @override
  String get spotListEditDeleteSectionMessage =>
      'Os spots desta secção serão removidos da lista.';

  @override
  String get spotListEditDragHandleTooltip => 'Arrasta para reordenar';

  @override
  String get spotListEditVisibilityPublic => 'Pública';

  @override
  String get spotListEditVisibilityUnlisted => 'Não listada';

  @override
  String get spotListEditVisibilityPrivate => 'Privada';

  @override
  String get spotListEditVisibilityPublicHelp =>
      'Aparece no teu perfil e é visível para toda a gente';

  @override
  String get spotListEditVisibilityUnlistedHelp =>
      'Visível com um link direto, mas oculta no teu perfil';

  @override
  String get spotListEditVisibilityPrivateHelp =>
      'Visível apenas para ti e para as pessoas que convidares';

  @override
  String get spotListDetailMenuDeleteList => 'Eliminar lista';

  @override
  String get spotListDetailPageTitle => 'Lista de spots';

  @override
  String get spotListDetailListNotFound => 'Lista não encontrada';

  @override
  String spotListDetailMetaDescriptionFallback(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots de parkour',
      one: '1 spot de parkour',
    );
    return 'Uma lista curada de $_temp0 no Parkour·Spot';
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
      other: '$count a mais',
      one: '1 a mais',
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
  String get detailLinkedEventHappeningLabel => 'Acontecendo agora';

  @override
  String get detailLinkedEventPastLabel => 'Anterior';

  @override
  String get publicProfilePageTitle => 'Perfil';

  @override
  String get publicProfileShareProfileTooltip => 'Partilhar perfil';

  @override
  String get publicProfileErrorLoadingProfile => 'Erro ao carregar perfil';

  @override
  String get publicProfilePleaseTryAgainLater => 'Tenta novamente mais tarde';

  @override
  String publicProfileMetaDescription(String name, String defaultDescription) {
    return 'Vê os spots e listas de parkour de $name no Parkour·Spot — $defaultDescription';
  }

  @override
  String get publicProfileProfileNotFound => 'Perfil não encontrado';

  @override
  String get publicProfileNotFoundOrPrivate =>
      'Este perfil não existe ou é privado.';

  @override
  String publicProfileMemberSince(String date) {
    return 'Membro desde $date';
  }

  @override
  String get publicProfileEditProfileTooltip => 'Editar perfil';

  @override
  String get publicProfileSpotTracking => 'Seguimento de spots';

  @override
  String get publicProfileNoSpotsYet => 'Ainda sem spots';

  @override
  String get publicProfileAddSpotsFromSpotDetailPages =>
      'Adiciona spots a partir das páginas de detalhe do spot';

  @override
  String get publicProfileBeenTo => 'Já visitados';

  @override
  String get publicProfileMyCheckInsSubtitle =>
      'As tuas sessões planeadas e o teu histórico de check-ins';

  @override
  String get myCheckInsSignInPrompt =>
      'Inicia sessão para ver os teus check-ins e sessões planeadas';

  @override
  String get myCheckInsLoadMore => 'Carregar mais';

  @override
  String get myCheckInsEmptyTitle =>
      'Ainda sem check-ins nem sessões planeadas';

  @override
  String get myCheckInsEmptyDescription =>
      'Abre um spot para fazer check-in ou planear uma sessão. Até à hora de fim que definires, outras pessoas podem ver-te como «aqui agora» nesse spot, a menos que mantenhas privado.';

  @override
  String get myCheckInsIntro =>
      'As sessões planeadas mostram os horários futuros que planeaste em spots. Um check-in regista uma visita — quando chegaste e até quando esperas ficar. As entradas públicas podem mostrar-te num spot até à hora final; as privadas só tu vês.';

  @override
  String get myCheckInsUpcomingPlansTitle => 'Próximas sessões';

  @override
  String get myCheckInsPastCheckInsTitle => 'Check-ins';

  @override
  String get myCheckInsNoCheckInsYet => 'Ainda sem check-ins registados.';

  @override
  String get myCheckInsCheckInsLoadFailed =>
      'Não foi possível carregar os check-ins.';

  @override
  String get myCheckInsSpotFallback => 'Spot';

  @override
  String get myCheckInsPrivateOnlyYou => 'Privado — só tu podes ver isto';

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
  String get publicProfileYours => 'As tuas listas de spots';

  @override
  String get publicProfileCreateYourFirstList => 'Cria a tua primeira lista';

  @override
  String get publicProfileSaved => 'Listas de spots guardadas';

  @override
  String get publicProfilePublicSpotLists => 'Listas públicas de spots';

  @override
  String get publicProfilePublicSpotListsEmpty =>
      'As listas que tornares públicas aparecem aqui para quem visitar o teu perfil, tal como os spots que adicionaste ou avaliaste, se os quiseres partilhar.';

  @override
  String get publicProfileManageLists => 'Gerir listas';

  @override
  String get publicProfileNoSavedListsYet => 'Ainda sem listas guardadas';

  @override
  String get publicProfileSaveListsHint =>
      'Guarda listas que encontrares nas páginas de listas de outros utilizadores';

  @override
  String get publicProfileSavedListsUnavailable =>
      'As tuas listas guardadas já não estão disponíveis ou foram removidas.';

  @override
  String get publicProfileListCreatedSuccessfully => 'Lista criada com sucesso';

  @override
  String get publicProfileChangeProfilePicture => 'Alterar foto de perfil';

  @override
  String get publicProfileChooseFromGallery => 'Escolher da galeria';

  @override
  String get publicProfileTakePhoto => 'Tirar foto';

  @override
  String get publicProfileRemovePicture => 'Remover foto';

  @override
  String publicProfileErrorPickingImage(String error) {
    return 'Erro ao escolher imagem: $error';
  }

  @override
  String publicProfileErrorTakingPhoto(String error) {
    return 'Erro ao tirar foto: $error';
  }

  @override
  String get publicProfileProcessingImage => 'A processar imagem...';

  @override
  String get publicProfileReadingImage => 'A ler imagem...';

  @override
  String get publicProfileUploading => 'A carregar...';

  @override
  String get publicProfileFinishing => 'A finalizar...';

  @override
  String get publicProfileUpdatingProfile => 'A atualizar perfil...';

  @override
  String get publicProfileProfilePictureUpdatedSuccessfully =>
      'Foto de perfil atualizada com sucesso';

  @override
  String get publicProfileFailedToUpdateProfilePicture =>
      'Não foi possível atualizar a foto de perfil';

  @override
  String publicProfileErrorUploadingProfilePicture(String error) {
    return 'Erro ao carregar foto de perfil: $error';
  }

  @override
  String get publicProfileRemoveProfilePicture => 'Remover foto de perfil';

  @override
  String get publicProfileRemoveProfilePictureConfirmation =>
      'Tens a certeza de que queres remover a tua foto de perfil?';

  @override
  String get publicProfileProfilePictureRemovedSuccessfully =>
      'Foto de perfil removida com sucesso';

  @override
  String get publicProfileFailedToRemoveProfilePicture =>
      'Não foi possível remover a foto de perfil';

  @override
  String publicProfileErrorRemovingProfilePicture(String error) {
    return 'Erro ao remover foto de perfil: $error';
  }

  @override
  String get publicProfileProfileCopiedToClipboard =>
      'Perfil copiado para a área de transferência!';

  @override
  String publicProfileFailedToCopyProfile(String error) {
    return 'Não foi possível copiar o perfil: $error';
  }

  @override
  String get yearReviewPageTitle => 'Resumo do ano';

  @override
  String get yearReviewCardLoading => 'A preparar o cartão…';

  @override
  String get yearReviewAboutTitle => 'Um mapa feito por quem treina';

  @override
  String yearReviewAboutBody(String name) {
    return 'O Parkour·Spot é um mapa aberto e gratuito de spots de parkour de todo o mundo. Cada spot, foto e avaliação vem de pessoas como $name. Adiciona os sítios onde treinas, para que outros também os encontrem.';
  }

  @override
  String get yearReviewAddSpot => 'Adicionar um spot';

  @override
  String yearReviewOwnCardHint(String year) {
    return 'Adiciona algo até 31 de dezembro e recebes o teu próprio cartão de $year.';
  }

  @override
  String get yearReviewIsThisYou => 'És tu? Inicia sessão';

  @override
  String get yearReviewShareStory => 'Partilhar na tua story';

  @override
  String get yearReviewShareSquare => 'Partilhar imagem quadrada';

  @override
  String get yearReviewCopyLink => 'Copiar ligação';

  @override
  String get yearReviewLinkCopied => 'Ligação copiada';

  @override
  String get yearReviewImageSaved => 'Imagem guardada nas tuas transferências';

  @override
  String get yearReviewImageFailed =>
      'Não foi possível carregar a imagem. Tenta novamente daqui a pouco.';

  @override
  String get yearReviewOpenMap => 'Abrir o mapa';

  @override
  String yearReviewSeeProfile(String name) {
    return 'Ver o perfil de $name';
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
      other: 'E mais $count spots',
      one: 'E mais 1 spot',
    );
    return '$_temp0';
  }

  @override
  String get yearReviewSoFarNote =>
      'Estes números são atualizados até 31 de dezembro. Adiciona um spot até lá e ele aparece no teu cartão.';

  @override
  String get yearReviewNotFoundTitle => 'Sem resumo do ano';

  @override
  String yearReviewNotFoundBody(String year) {
    return 'Este perfil é privado ou não tem contribuições de $year.';
  }

  @override
  String get yearReviewLoadError =>
      'Não foi possível carregar este resumo do ano. Verifica a tua ligação e tenta novamente.';

  @override
  String get yearReviewRetry => 'Tentar novamente';

  @override
  String get yearReviewKindSpotAdded => 'Adicionado';

  @override
  String get yearReviewKindPhotosAdded => 'Fotos adicionadas';

  @override
  String get yearReviewKindSpotImproved => 'Melhorado';

  @override
  String get yearReviewKindCheckIn => 'Treinou aqui';

  @override
  String get yearReviewKindRated => 'Avaliado';

  @override
  String yearReviewBannerOwnTitle(String year) {
    return 'O teu $year no Parkour·Spot';
  }

  @override
  String get yearReviewBannerOwnBody =>
      'Vê os spots a que deste forma este ano e partilha-os.';

  @override
  String yearReviewBannerOtherTitle(String name, String year) {
    return 'O $year de $name no Parkour·Spot';
  }

  @override
  String get yearReviewAboutBodyNoName =>
      'O Parkour·Spot é um mapa aberto e gratuito de spots de parkour de todo o mundo. Cada spot, foto e avaliação vem de pessoas que treinam, como quem fez este cartão. Adiciona os sítios onde treinas para que outros também os encontrem.';

  @override
  String get yearReviewSeeProfileNoName => 'Ver o perfil';

  @override
  String get yearReviewShareThisCard => 'Partilhar este cartão';

  @override
  String yearReviewOwnThanks(String year) {
    return 'Obrigado por dares forma ao mapa em $year';
  }

  @override
  String get yearReviewOwnPrivateTitle => 'O teu ano é privado';

  @override
  String yearReviewOwnPrivateBody(String year) {
    return 'O teu perfil é privado, por isso o teu $year não tem página nem cartão públicos. Torna o teu perfil público nas Definições para teres um que possas partilhar.';
  }

  @override
  String get yearReviewOpenSettings => 'Abrir definições';

  @override
  String yearReviewCardImageLabel(String sentence) {
    return 'Resumo do ano: $sentence';
  }

  @override
  String get profileContributionsTitle => 'Contribuições';

  @override
  String get profileContributionsGroupMap => 'Construir o mapa';

  @override
  String get profileContributionsGroupPeople => 'Juntar pessoas';

  @override
  String get profileContributionsGroupGuide => 'Orientar outros';

  @override
  String profileContributionsSpotsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots adicionados',
      one: 'spot adicionado',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsSpotsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'spots melhorados',
      one: 'spot melhorado',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsPhotosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fotos adicionadas',
      one: 'foto adicionada',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'eventos criados',
      one: 'evento criado',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsEventsImproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'eventos melhorados',
      one: 'evento melhorado',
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
      other: 'spots avaliados',
      one: 'spot avaliado',
    );
    return '$_temp0';
  }

  @override
  String profileContributionsLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'listas partilhadas',
      one: 'lista partilhada',
    );
    return '$_temp0';
  }

  @override
  String get profileContributionsEmptyTitle =>
      'As tuas contribuições aparecem aqui';

  @override
  String get profileContributionsEmptyBody =>
      'Adiciona um spot, partilha uma foto ou avalia um spot onde treinas. Tudo o que adicionas ajuda outros a encontrar bons sítios para treinar.';

  @override
  String get profileContributionsEmptyAction => 'Adicionar um spot';

  @override
  String get publicProfileSettingsTitle => 'Definições do perfil';

  @override
  String get publicProfileEmailLabel => 'E-mail';

  @override
  String get publicProfileEmailNotShownHint =>
      'O teu e-mail não é mostrado publicamente.';

  @override
  String get publicProfileDisplayNameLabel => 'Nome de exibição';

  @override
  String get publicProfileNoDisplayNameSet => 'Sem nome de exibição definido';

  @override
  String get publicProfileEditAction => 'Editar';

  @override
  String get publicProfileDisplayNameHint => 'Introduz o teu nome';

  @override
  String publicProfileDisplayNameHelper(int max) {
    return 'Como o teu nome é mostrado aos outros';
  }

  @override
  String publicProfileDisplayNameMaxLengthError(int max) {
    return 'O nome de exibição deve ter no máximo 50 caracteres';
  }

  @override
  String get publicProfileDisplayNameUpdated => 'Nome de exibição atualizado';

  @override
  String get publicProfileDisplayNameRemoved => 'Nome de exibição removido';

  @override
  String get publicProfileDisplayNameUpdateFailed =>
      'Não foi possível atualizar o nome de exibição';

  @override
  String get publicProfileSaveAction => 'Guardar';

  @override
  String get publicProfileUsernameLabel => 'Nome de utilizador';

  @override
  String get publicProfileNoUsernameSet => 'Sem nome de utilizador definido';

  @override
  String get publicProfileUsernameHint => 'Introduz um nome de utilizador';

  @override
  String get publicProfileUsernameHelper =>
      'Único e usado no URL do teu perfil';

  @override
  String get publicProfileUsernameEmpty =>
      'O nome de utilizador não pode estar vazio';

  @override
  String get publicProfileUsernameTaken =>
      'Esse nome de utilizador já está em uso';

  @override
  String get publicProfileUsernameUpdated => 'Nome de utilizador atualizado';

  @override
  String get publicProfileUsernameUpdateFailed =>
      'Não foi possível atualizar o nome de utilizador';

  @override
  String get publicProfileInstagramLabel => 'Instagram';

  @override
  String get publicProfileNoInstagramSet => 'Sem Instagram definido';

  @override
  String get publicProfileAddAction => 'Adicionar';

  @override
  String get publicProfileInstagramLinkLabel => 'Ligação do Instagram';

  @override
  String get publicProfileInstagramLinkHint => 'https://instagram.com/teunome';

  @override
  String get publicProfileInstagramLinkHelper =>
      'URL completo para o teu perfil de Instagram';

  @override
  String get publicProfileInstagramInvalid =>
      'Introduz um URL válido de Instagram';

  @override
  String get publicProfileInstagramRemoved => 'Ligação do Instagram removida';

  @override
  String get publicProfileInstagramUpdated => 'Ligação do Instagram atualizada';

  @override
  String get publicProfileInstagramUpdateFailed =>
      'Não foi possível atualizar a ligação do Instagram';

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
  String get publicProfilePrivacyTitle => 'Privacidade';

  @override
  String get publicProfilePrivacyPublicLabel => 'Perfil público';

  @override
  String get publicProfilePrivacyPrivateLabel => 'Perfil privado';

  @override
  String get publicProfilePrivacyPublicDescription =>
      'Qualquer pessoa pode ver o teu perfil e listas públicas.';

  @override
  String get publicProfilePrivacyPrivateDescription =>
      'Só tu podes ver o teu perfil.';

  @override
  String get publicProfilePrivacyNowPublic => 'O teu perfil é agora público';

  @override
  String get publicProfilePrivacyNowPrivate => 'O teu perfil é agora privado';

  @override
  String get publicProfileFailedToUpdateProfilePrivacy =>
      'Não foi possível atualizar a privacidade do perfil';

  @override
  String get eventDetailRouteErrorLoading => 'Erro ao carregar o evento';

  @override
  String get eventDetailRouteTryAgainLater => 'Tente novamente mais tarde';

  @override
  String get eventDetailRouteNotFound => 'Evento não encontrado';

  @override
  String get eventDetailRouteGoToExplore => 'Ir para Explorar';

  @override
  String get eventDetailStartsLabel => 'Início';

  @override
  String get eventDetailEndsLabel => 'Termina';

  @override
  String get eventDetailLocationLabel => 'Localização';

  @override
  String get eventDetailOpenInMaps => 'Abrir no mapa';

  @override
  String get eventDetailLinkedSpotsLabel => 'Spots ligados';

  @override
  String get eventDetailNoLinkedSpots => 'Nenhum spot ligado encontrado.';

  @override
  String get eventDetailLinkedSpotListsLabel => 'Listas de spots ligadas';

  @override
  String get eventDetailNoLinkedSpotLists =>
      'Nenhuma lista de spots ligada encontrada.';

  @override
  String get eventDetailEventSpotsLabel => 'Spots deste evento';

  @override
  String get eventDetailNoEventSpots =>
      'Lista de spots do evento não encontrada.';

  @override
  String get eventDetailEventSpotListViewAll => 'Ver lista de spots';

  @override
  String get eventDetailEventSpotListSeeOnMap => 'Ver no mapa';

  @override
  String eventDetailEventSpotListMoreSpots(int count) {
    return '+ $count mais';
  }

  @override
  String get eventDetailEventSpotLocationsLabel => 'Locais do evento';

  @override
  String get eventDetailNoEventSpotLocations =>
      'Spots do evento não encontrados.';

  @override
  String get eventDetailEventSpotViewDetails => 'Ver spot';

  @override
  String get adminEventEditTitle => 'Editar evento';

  @override
  String get adminEventEditSave => 'Guardar alterações';

  @override
  String get adminEventExternalSyncWarningTitle =>
      'Evento de calendário externo';

  @override
  String get adminEventExternalSyncWarningBody =>
      'A próxima sincronização pode substituir título, horário, descrição e local do feed externo. Spots e listas ligados são geridos aqui e não são apagados na sincronização.';

  @override
  String get adminEventLinkedSpotListsTitle => 'Listas de spots ligadas';

  @override
  String get adminEventAddSpotList => 'Adicionar lista';

  @override
  String get adminEventNoLinkedSpotLists => 'Ainda sem listas selecionadas';

  @override
  String get adminSpotListSelectionTitle => 'Selecionar lista de spots';

  @override
  String get adminSpotListSelectionInputLabel => 'ID da lista ou URL';

  @override
  String get adminSpotListSelectionInputHint =>
      'id-lista ou https://parkour.spot/list/…';

  @override
  String get adminSpotListSelectionLookup => 'Procurar';

  @override
  String get adminSpotListSelectionSelect => 'Selecionar';

  @override
  String get adminSpotListSelectionInvalidInput =>
      'Introduza um ID de lista ou URL /list/…';

  @override
  String get adminSpotListSelectionNotFound =>
      'Lista não encontrada ou inacessível';

  @override
  String get adminSpotListSelectionPrivateList =>
      'Listas privadas não podem ser ligadas a eventos';

  @override
  String get adminSpotListSelectionLoadFailed =>
      'Não foi possível carregar a lista';

  @override
  String adminSpotListSelectionFoundSubtitle(String visibility, int count) {
    return '$visibility · $count spots';
  }

  @override
  String get spotListSelectionYourLists => 'As tuas listas';

  @override
  String get spotListSelectionLookUpOther => 'Ou procura outra lista';

  @override
  String get spotListSelectionAlreadyLinked => 'Esta lista já está associada';

  @override
  String get eventDetailAdminEditEvent => 'Editar evento';

  @override
  String get eventDetailMenuEditEventSubtitleNative =>
      'Cria primeiro um evento nativo';

  @override
  String get eventDetailMenuEditEventSubtitleMod => 'Apenas moderador';

  @override
  String get eventDetailExternalSourceCannotEdit =>
      'Eventos de fontes externas não podem ser editados. Cria primeiro um evento nativo com «Marcar como duplicado» → «Criar evento nativo».';

  @override
  String get eventDetailSourceLabel => 'Fonte';

  @override
  String get eventDetailAdminMenuTooltip => 'Admin';

  @override
  String get eventDetailStaffMenuTooltip => 'Equipa';

  @override
  String get eventDetailMenuCreateNative => 'Criar evento nativo';

  @override
  String get eventDetailMenuCreateNativeSubtitle => 'Copiar de fonte externa';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleYes =>
      'Enviar fotos para este evento';

  @override
  String get eventDetailMenuSuggestPhotoSubtitleNo =>
      'Indisponível para duplicados';

  @override
  String get eventDetailMenuSuggestEditSubtitleYes =>
      'Propor alterações a este evento';

  @override
  String get eventDetailMenuSuggestEditSubtitleNo =>
      'Indisponível para duplicados';

  @override
  String get eventDetailMenuSuggestBlockedUnavailable => 'Indisponível agora';

  @override
  String get eventDetailCreateNativeDialogTitle => 'Criar evento nativo';

  @override
  String get eventDetailCreateNativeDialogBody =>
      'Isto criará um novo evento nativo com base neste evento e marcará o evento atual como duplicado. Os dados do evento (título, descrição, horário, localização, imagens, site e spots ligados) serão copiados para o novo evento nativo.';

  @override
  String get eventDetailNotExternalSource =>
      'Este evento não é de uma fonte externa.';

  @override
  String get eventDetailMustBeLoggedInCreateNative =>
      'Tem de iniciar sessão para criar um evento nativo.';

  @override
  String get eventDetailUnableCreateNativeNow =>
      'Não é possível criar um evento nativo agora.';

  @override
  String get eventDetailFailedCreateNative => 'Falha ao criar evento nativo';

  @override
  String get eventDetailNativeCreatedDuplicateMarked =>
      'Evento nativo criado e evento atual marcado como duplicado.';

  @override
  String get eventDetailMarkDuplicateNativeOnlyHint =>
      'Só eventos nativos podem ser selecionados. Para criar um evento nativo a partir de um evento externo, use \"Criar evento nativo\" no menu do evento.';

  @override
  String eventDetailEventCreatedOnDateBy(String date) {
    return 'Evento criado $date por ';
  }

  @override
  String get eventDetailEventCreatedBy => 'Evento criado por ';

  @override
  String eventDetailEventCreatedOnDate(String date) {
    return 'Evento criado $date';
  }

  @override
  String eventDetailEventImportedOnDateFrom(String date) {
    return 'Evento importado $date de ';
  }

  @override
  String get eventDetailEventImportedFrom => 'Evento importado de ';

  @override
  String get eventDetailOriginalEventFallback => 'Evento original';

  @override
  String get eventDetailDuplicateBannerTitle => 'Entrada duplicada';

  @override
  String get eventDetailDuplicateBannerBody =>
      'Esta entrada está marcada como duplicado. Abre o evento principal para ver os detalhes canónicos.';

  @override
  String get eventDetailLinkedDuplicatesHeading => 'Entradas duplicadas';

  @override
  String get eventDetailMarkDuplicateStaffOnly =>
      'Só a equipa pode gerir duplicados de eventos.';

  @override
  String get eventDetailMenuHideEvent => 'Ocultar evento';

  @override
  String get eventDetailMenuHideEventSubtitle => 'Ocultar do público';

  @override
  String get eventDetailMenuUnhideEvent => 'Mostrar evento';

  @override
  String get eventDetailMenuUnhideEventSubtitle =>
      'Voltar a mostrar ao público';

  @override
  String get eventDetailHiddenBanner =>
      'Este evento está oculto ao público. Provavelmente já não existe ou não cumpre as nossas regras. Não aparecerá nas pesquisas nem no mapa.';

  @override
  String get eventDetailModeratorsOnlyHideUnhide =>
      'Só moderadores podem ocultar ou mostrar eventos.';

  @override
  String get eventDetailHideEventTitle => 'Ocultar evento';

  @override
  String get eventDetailUnhideEventTitle => 'Mostrar evento';

  @override
  String get eventDetailHideEventMessage =>
      'O evento deixa de ser visível ao público. Não aparece nas pesquisas nem no mapa, mas os dados são guardados e podem ser mostrados depois.';

  @override
  String get eventDetailUnhideEventMessage =>
      'O evento volta a ser público e aparece novamente nas pesquisas e no mapa.';

  @override
  String get eventDetailUnableHideUnhideNow =>
      'Não é possível ocultar ou mostrar este evento agora.';

  @override
  String get eventDetailEventHiddenSuccess => 'Evento ocultado com sucesso.';

  @override
  String get eventDetailEventUnhiddenSuccess => 'Evento mostrado com sucesso.';

  @override
  String get eventDetailFailedHideEvent => 'Falha ao ocultar evento';

  @override
  String get eventDetailFailedUnhideEvent => 'Falha ao mostrar evento';

  @override
  String get eventDetailMarkDuplicatePickNativeTitle =>
      'Marcar como duplicado de evento nativo';

  @override
  String get eventDetailMarkDuplicateSearchHint => 'Nome do evento, URL ou ID';

  @override
  String get eventDetailMarkDuplicateNotFoundOrInvalid =>
      'Escolhe um evento da lista ou introduz um ID válido ou um link /event/….';

  @override
  String get eventDetailMarkDuplicateTargetNotNative =>
      'Esse evento não é um evento nativo parkour.spot. Só eventos nativos podem ser o original.';

  @override
  String get eventDetailMarkDuplicateTargetIsDuplicate =>
      'Esse evento já está marcado como duplicado de outro evento.';

  @override
  String get eventDetailMarkDuplicateUseButton => 'Usar este evento';

  @override
  String get eventDetailMarkDuplicateSuggestionsHeader =>
      'Eventos próximos nestas datas';

  @override
  String get eventDetailMarkDuplicateNoSuggestions =>
      'Nenhum evento próximo encontrado numa semana das datas deste evento.';

  @override
  String get eventDetailDuplicatePickerNativeChip => 'Nativo';

  @override
  String get eventDetailMarkDuplicateSuggestionNotSelectable =>
      'Não é possível selecionar. Cria primeiro um evento nativo.';

  @override
  String eventDetailMarkDuplicateConfirmBody(String title) {
    return 'Marcar este evento como duplicado de «$title»?';
  }

  @override
  String get eventDetailMarkDuplicateTitle => 'Marcar como duplicado';

  @override
  String eventDetailMarkDuplicateBody(String title) {
    return 'Marcar este evento como duplicado de «$title»? Podes reverter mais tarde.';
  }

  @override
  String get eventDetailMarkDuplicateAddToOriginal =>
      'Escolhe o que adicionar ao evento original:';

  @override
  String get eventDetailMarkDuplicatePhotos => 'Fotos';

  @override
  String get eventDetailMarkDuplicateLinkedSpots => 'Spots ligados';

  @override
  String get eventDetailMarkDuplicateOverwrite =>
      'Escolhe o que substituir no evento original (se definido):';

  @override
  String get eventDetailMarkDuplicateEventTitle => 'Título';

  @override
  String get eventDetailMarkDuplicateDescription => 'Descrição';

  @override
  String get eventDetailMarkDuplicateLocation => 'Localização';

  @override
  String get eventDetailMarkDuplicateSchedule => 'Horário';

  @override
  String get eventDetailMarkDuplicateWebsite => 'Website';

  @override
  String get eventDetailMarkDuplicateParkourScoreIds => 'IDs do ParkourScore';

  @override
  String get eventDetailMarkDuplicateSuccess =>
      'Evento marcado como duplicado.';

  @override
  String get eventDuplicateChangesTitle => 'Duplicado atualizado';

  @override
  String eventDuplicateChangesBody(String title) {
    return 'Este duplicado mudou depois de ser marcado como tal. Seleciona valores para copiar para «$title». Aplicar seleção copia esses e ignora os não selecionados. Ignorar tudo limpa todas as alterações sem copiar.';
  }

  @override
  String get eventDuplicateChangesReview => 'Rever alterações';

  @override
  String get eventDuplicateChangesApply => 'Aplicar seleção';

  @override
  String get eventDuplicateChangesDismiss => 'Ignorar tudo';

  @override
  String get eventDuplicateChangesApplySuccess => 'Evento original atualizado.';

  @override
  String get eventDuplicateChangesDismissSuccess =>
      'Alterações do duplicado ignoradas.';

  @override
  String get eventDuplicateChangesChip => 'Duplicado atualizado';

  @override
  String get eventDuplicateChangesQueueTitle => 'Atualizações de duplicados';

  @override
  String get eventDuplicateChangesQueueSubtitle =>
      'Rever duplicados que mudaram depois de serem ligados';

  @override
  String get eventDuplicateChangesQueueEmpty =>
      'Nenhum evento duplicado com alterações pendentes';

  @override
  String get eventDuplicateChangesBannerTitle => 'Duplicado atualizado';

  @override
  String get eventDuplicateChangesBannerBody =>
      'Os campos mudaram depois de este evento ter sido marcado como duplicado.';

  @override
  String get eventDuplicateChangesMenuItem => 'Rever alterações do duplicado';

  @override
  String get eventDuplicateChangesMenuSubtitle =>
      'Copiar campos selecionados para o original, ou ignorar tudo';

  @override
  String get eventDuplicateChangesFailed =>
      'Falha ao atualizar as alterações do duplicado';

  @override
  String eventDuplicateChangesPhotosValue(int count) {
    return '$count fotos';
  }

  @override
  String eventDuplicateChangesParkourScoreIdsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IDs do ParkourScore',
      one: '1 ID do ParkourScore',
    );
    return '$_temp0';
  }

  @override
  String eventDuplicateChangesLinkedSpotsValue(int count) {
    return '$count spots ligados';
  }

  @override
  String get eventDuplicateChangesNoValue => '(vazio)';

  @override
  String get spotDuplicateChangesTitle => 'Duplicado atualizado';

  @override
  String spotDuplicateChangesBody(String name) {
    return 'Este duplicado mudou depois de ser marcado como tal. Seleciona valores para copiar para «$name». Aplicar seleção copia esses e ignora os não selecionados. Ignorar tudo limpa todas as alterações sem copiar.';
  }

  @override
  String get spotDuplicateChangesReview => 'Rever alterações';

  @override
  String get spotDuplicateChangesApply => 'Aplicar seleção';

  @override
  String get spotDuplicateChangesDismiss => 'Ignorar tudo';

  @override
  String get spotDuplicateChangesApplySuccess => 'Spot original atualizado.';

  @override
  String get spotDuplicateChangesDismissSuccess =>
      'Alterações do duplicado ignoradas.';

  @override
  String get spotDuplicateChangesChip => 'Duplicado atualizado';

  @override
  String get spotDuplicateChangesQueueTitle => 'Atualizações de duplicados';

  @override
  String get spotDuplicateChangesQueueSubtitle =>
      'Rever duplicados que mudaram depois de serem ligados';

  @override
  String get spotDuplicateChangesQueueEmpty =>
      'Nenhum spot duplicado com alterações pendentes';

  @override
  String get spotDuplicateChangesBannerTitle => 'Duplicado atualizado';

  @override
  String get spotDuplicateChangesBannerBody =>
      'Os campos mudaram depois de este spot ter sido marcado como duplicado.';

  @override
  String get spotDuplicateChangesMenuItem => 'Rever alterações do duplicado';

  @override
  String get spotDuplicateChangesMenuSubtitle =>
      'Copiar campos selecionados para o original, ou ignorar tudo';

  @override
  String get spotDuplicateChangesFailed =>
      'Falha ao atualizar as alterações do duplicado';

  @override
  String spotDuplicateChangesPhotosValue(int count) {
    return '$count fotos';
  }

  @override
  String spotDuplicateChangesYoutubeValue(int count) {
    return '$count ligações YouTube';
  }

  @override
  String get spotDuplicateChangesNoValue => '(vazio)';

  @override
  String get duplicateChangesExternal => 'Atualizado no duplicado';

  @override
  String get duplicateChangesNativeSpot => 'Atual no original';

  @override
  String get duplicateChangesNativeEvent => 'Atual no original';

  @override
  String get duplicateChangesSameAsPrevious => 'Igual ao anterior no duplicado';

  @override
  String get duplicateChangesDiffersFromPrevious =>
      'Difere do anterior no duplicado';

  @override
  String get duplicateChangesPreviousUnavailable =>
      'Valor anterior do duplicado indisponível';

  @override
  String get duplicateChangesNativeSpotUnavailable =>
      'Spot original indisponível';

  @override
  String get duplicateChangesNativeEventUnavailable =>
      'Evento original indisponível';

  @override
  String get duplicateChangesContentsChanged => 'Conteúdo alterado';

  @override
  String get duplicateChangesAddress => 'Endereço';

  @override
  String get duplicateChangesCity => 'Cidade';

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
    return 'Localização no mapa: $location';
  }

  @override
  String get duplicateChangesAccess => 'Acesso';

  @override
  String get duplicateChangesFeatures => 'Características';

  @override
  String get duplicateChangesFacilities => 'Instalações';

  @override
  String get duplicateChangesGoodFor => 'Bom para';

  @override
  String get duplicateChangesStart => 'Início';

  @override
  String get duplicateChangesEnd => 'Fim';

  @override
  String get duplicateChangesDateOnly => 'Apenas data';

  @override
  String get duplicateChangesTimeZone => 'Fuso horário';

  @override
  String get duplicateChangesTimeZoneSource => 'Origem do fuso horário';

  @override
  String get duplicateChangesYes => 'Sim';

  @override
  String get duplicateChangesNo => 'Não';

  @override
  String get spotDuplicateChangesOpenSpot => 'Abrir página do spot';

  @override
  String get eventDetailRemoveDuplicateConfirmBody =>
      'Remover o estado de duplicado deste evento? Deixará de apontar para outro evento como original.';

  @override
  String get eventDetailRemoveDuplicateSuccess =>
      'Estado de duplicado removido.';

  @override
  String get eventDetailCopiedToClipboard =>
      'Evento copiado para a área de transferência!';

  @override
  String eventDetailShareFailed(String error) {
    return 'Falha ao partilhar evento: $error';
  }

  @override
  String get eventDetailQuickActionSuggestPhoto => 'Sugerir foto';

  @override
  String get eventDetailQuickActionSuggestEdit => 'Sugerir edição';

  @override
  String get eventDetailUnableSuggestNow =>
      'Não é possível sugerir alterações para este evento neste momento.';

  @override
  String get eventDetailCannotSuggestForDuplicate =>
      'Não é possível sugerir alterações para eventos duplicados.';

  @override
  String get eventDetailCannotSuggestForExternal =>
      'Não é possível sugerir alterações para eventos de fontes externas. Cria primeiro um evento nativo.';

  @override
  String get eventDetailThanksPhotoSuggestion =>
      'Obrigado! A tua sugestão de fotos foi enviada para revisão.';

  @override
  String get eventDetailThanksEditSuggestion =>
      'Obrigado! A tua sugestão de edição foi enviada para revisão.';

  @override
  String get eventDetailMenuFlagDuplicate => 'Marcar como duplicado';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleYes =>
      'Este evento é um duplicado';

  @override
  String get eventDetailMenuFlagDuplicateSubtitleNo =>
      'Já marcado como duplicado';

  @override
  String get eventDetailFlagDuplicateDialogTitle => 'Marcar como duplicado';

  @override
  String get eventDetailFlagDuplicateIntro =>
      'Este evento parece um duplicado de outro. Seleciona o evento original abaixo.';

  @override
  String get eventDetailFlagDuplicateWhichQuestion =>
      'De que evento é duplicado?';

  @override
  String get eventDetailFlagDuplicateSuggestionsHeader =>
      'Eventos próximos nestas datas';

  @override
  String get eventDetailThanksDuplicateSuggestion =>
      'Obrigado! A tua sugestão de duplicado foi enviada para revisão.';

  @override
  String get eventDetailUnableFlagDuplicate =>
      'Não é possível marcar este evento como duplicado de momento.';

  @override
  String get eventDetailDuplicateReportSelectRequired =>
      'Seleciona o evento original.';

  @override
  String get eventReportQueueDuplicateSuggestion => 'Sugestão de duplicado';

  @override
  String get eventReportQueueApproveDuplicate => 'Aprovar ligação de duplicado';

  @override
  String get eventReportQueueOpenOriginalEvent =>
      'Abrir evento original sugerido';

  @override
  String get eventDuplicateApprovalExternalOriginalHint =>
      'O utilizador sugeriu um evento de uma fonte externa. Escolhe o evento nativo parkour.spot como original canónico.';

  @override
  String get eventDuplicateApprovalPickNativeTitle =>
      'Escolhe o evento nativo como original canónico.';

  @override
  String get eventDetailSuggestPhotosTitle => 'Sugerir fotos';

  @override
  String get eventDetailSuggestPhotosIntro =>
      'Carrega fotos para este evento. Os moderadores vão rever a tua sugestão.';

  @override
  String get eventDetailSuggestPhotosPickRequired =>
      'Adiciona pelo menos uma foto.';

  @override
  String get eventDetailSuggestPhotosSubmitFailed =>
      'Não foi possível enviar a sugestão de fotos. Tenta novamente.';

  @override
  String eventDetailSuggestPhotosSubmitError(String error) {
    return 'Erro ao enviar sugestão de fotos: $error';
  }

  @override
  String get eventDetailSuggestEditTitle => 'Sugerir edição';

  @override
  String get eventDetailSuggestEditIntro =>
      'Propõe atualizações para este evento. Os moderadores vão rever a tua sugestão.';

  @override
  String get eventDetailSuggestEditNoChanges =>
      'Sugere pelo menos uma alteração.';

  @override
  String get eventDetailSuggestEditSubmitFailed =>
      'Não foi possível enviar a sugestão de edição. Tenta novamente.';

  @override
  String eventDetailSuggestEditSubmitError(String error) {
    return 'Erro ao enviar sugestão de edição: $error';
  }

  @override
  String get eventSuggestionApprovalTitle => 'Rever sugestão de evento';

  @override
  String get eventSuggestionCannotApproveExternalTitle =>
      'Não é possível aprovar a sugestão';

  @override
  String eventSuggestionCannotApproveExternalBody(String sourceName) {
    return 'O evento selecionado provém de uma fonte externa ($sourceName). As sugestões só podem ser aprovadas para eventos nativos.\n\nPara aprovar esta sugestão, cria primeiro um evento nativo a partir do menu do evento.';
  }

  @override
  String get eventSuggestionCannotApproveDuplicateTitle =>
      'Não é possível aprovar a sugestão';

  @override
  String get eventSuggestionCannotApproveDuplicateBody =>
      'O evento selecionado é um duplicado de outro evento. As sugestões só podem ser aprovadas para o evento original nativo.\n\nSeleciona o evento original abaixo.';

  @override
  String get eventSuggestionTargetEventLabel => 'Evento alvo';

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
    return 'O evento reportado (duplicado de $title)';
  }

  @override
  String eventSuggestionReportedEventExternalSubtitle(String sourceName) {
    return 'O evento reportado (de $sourceName)';
  }

  @override
  String get eventSuggestionReportedEventSubtitle => 'O evento reportado';

  @override
  String eventSuggestionOriginalEventExternalSubtitle(String sourceName) {
    return 'O evento original (de $sourceName)';
  }

  @override
  String get eventSuggestionOriginalEventRecommendedSubtitle =>
      'O evento original (recomendado)';

  @override
  String get eventSuggestionModeratorNotesLabel => 'Comentário (opcional)';

  @override
  String get eventSuggestionModeratorNotesHint =>
      'Documenta por que motivo aprovaste ou rejeitaste esta sugestão…';

  @override
  String get eventSuggestionApproveButton => 'Aprovar sugestão';

  @override
  String get eventSuggestionApprovalFailed =>
      'Não foi possível aprovar esta sugestão de evento.';

  @override
  String eventSuggestionApprovalSuccess(String eventId) {
    return 'Aprovada e aplicada ao evento $eventId.';
  }

  @override
  String get eventSuggestionChangedFieldsTitle => 'Alterações sugeridas';

  @override
  String get eventSuggestionLocationRemoved => 'Remover localização';

  @override
  String eventSuggestionLinkedSpotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots associados',
      one: '1 spot associado',
      zero: 'Sem spots associados',
    );
    return '$_temp0';
  }

  @override
  String get locationReviewCurrentLabel => 'Atual';

  @override
  String get locationReviewSuggestedLabel => 'Sugerido';

  @override
  String get locationSuggestionReviewHint =>
      'Reveja a localização sugerida no mapa abaixo.';

  @override
  String get editSpotYoutubeSectionTitle => 'Ligações YouTube';

  @override
  String get editSpotYoutubeAddTooltip => 'Adicionar ligação YouTube';

  @override
  String get editSpotYoutubeHint =>
      'Introduz IDs ou URLs de YouTube (p. ex. dQw4w9WgXcQ ou https://www.youtube.com/watch?v=dQw4w9WgXcQ). Arrasta para reordenar.';

  @override
  String get editSpotYoutubeEmpty =>
      'Sem ligações YouTube. Clica em + para adicionar uma.';

  @override
  String editSpotYoutubeLinkLabel(int index) {
    return 'Ligação YouTube $index';
  }

  @override
  String get editSpotYoutubeLinkHint => 'Introduz o ID ou URL do YouTube';

  @override
  String get editSpotYoutubeRemoveTooltip => 'Remover ligação YouTube';

  @override
  String get editSpotYoutubeReorderTooltip => 'Reordenar ligação YouTube';

  @override
  String get editSpotYoutubeThumbnailSemanticLabel => 'Miniatura do YouTube';

  @override
  String get editSuggestionYoutubeEffectHint =>
      'Ao aceitar, o link do YouTube é adicionado a este spot e a miniatura do vídeo às fotos.';

  @override
  String get editSuggestionYoutubeToAddHeading => 'Vídeos a adicionar';

  @override
  String get editSuggestionYoutubeExistingHeading => 'Já neste spot';

  @override
  String get editSuggestionYoutubeOutcomes =>
      'Adiciona link do vídeo e miniatura do spot';

  @override
  String get editSuggestionYoutubeOpenLink => 'Abrir no YouTube';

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
      'Para quem começa junto e termina junto';

  @override
  String get splashSloganLeaveSpotBetter =>
      'Para quem deixa o spot melhor do que o encontrou';

  @override
  String get splashSloganStrongToBeUseful => 'Para quem é forte para ser útil';

  @override
  String get splashSloganTrainToLast => 'Para quem treina para durar';

  @override
  String get splashSloganStrongBodyStrongMind =>
      'Para quem treina um corpo forte e uma mente forte';

  @override
  String get splashSloganObstaclesIntoPaths =>
      'Para quem transforma obstáculos em caminhos';

  @override
  String get legalPrivacyPolicy => 'Política de privacidade';

  @override
  String get legalPrivacyPolicyLink => 'política de privacidade';

  @override
  String legalSignInNotice(String terms, String policy) {
    return 'Ao continuar, aceitas os nossos $terms e a nossa $policy.';
  }

  @override
  String get legalTermsOfUse => 'Termos de utilização';

  @override
  String get legalTermsOfUseLink => 'termos de utilização';

  @override
  String get settingsTermsOfUseSubtitle => 'As regras para usar o Parkour·Spot';

  @override
  String get settingsPrivacyCardTitle => 'Termos, privacidade e os teus dados';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'O que recolhemos e quem o pode ver';

  @override
  String get settingsDeleteAccountTitle => 'Eliminar conta';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Eliminar a tua conta e os teus dados de vez';

  @override
  String get parkourScoreCardUpcoming =>
      'As pontuações vão estar ao vivo no ParkourScore';

  @override
  String get parkourScoreCardLive =>
      'Ver as pontuações ao vivo no ParkourScore';

  @override
  String get parkourScoreCardFinished => 'Ver os resultados no ParkourScore';

  @override
  String get parkourScoreLiveLabel => 'Ao vivo';

  @override
  String parkourScoreCompetitionLabel(int number) {
    return 'Competição $number';
  }

  @override
  String get supaTakeoverCardUpcoming =>
      'Os desafios vão estar ao vivo no SUPA Takeover';

  @override
  String supaTakeoverCardLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver os $count desafios ao vivo no SUPA Takeover',
      one: 'Ver o desafio ao vivo no SUPA Takeover',
      zero: 'Ver os desafios ao vivo no SUPA Takeover',
    );
    return '$_temp0';
  }

  @override
  String supaTakeoverCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver os $count desafios no SUPA Takeover',
      one: 'Ver o desafio no SUPA Takeover',
      zero: 'Ver os desafios no SUPA Takeover',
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
  String get eventClusterUseEdits => 'Usar estas alterações';

  @override
  String get eventClusterCandidatesHeading => 'O mesmo evento?';

  @override
  String get eventClusterCandidatesHint =>
      'Os eventos marcados passam a ser um só. As correspondências prováveis já estão marcadas.';

  @override
  String get eventClusterOtherEventsHeading => 'Outros eventos nestas datas';

  @override
  String get eventClusterNoCandidates =>
      'Nenhum outro evento encontrado nestas datas. Você ainda pode editar o resultado abaixo.';

  @override
  String get eventClusterThisEvent => 'Este evento';

  @override
  String get eventClusterNativeBadge => 'Nativo';

  @override
  String get eventClusterHiddenBadge => 'Oculto';

  @override
  String get eventClusterPastBadge => 'Passado';

  @override
  String get eventClusterReasonSameStart => 'Mesmo início';

  @override
  String get eventClusterReasonOverlappingDates => 'Datas sobrepostas';

  @override
  String get eventClusterReasonSameSpot => 'Mesmo spot';

  @override
  String get eventClusterReasonSameList => 'Mesma lista de spots';

  @override
  String get eventClusterReasonSameWebsite => 'Mesmo site';

  @override
  String get eventClusterReasonSameParkourScore => 'Mesmo evento ParkourScore';

  @override
  String get eventClusterReasonSimilarTitle => 'Título semelhante';

  @override
  String eventClusterDistanceKm(String distance) {
    return 'a $distance km';
  }

  @override
  String eventClusterDistanceM(String distance) {
    return 'a $distance m';
  }

  @override
  String get eventClusterBaseHeading => 'Evento nativo a manter';

  @override
  String get eventClusterFieldsHeading => 'Escolha o que manter';

  @override
  String get eventClusterFieldsLocked =>
      'Você editou o resultado, por isso estas escolhas estão bloqueadas. Descarte as edições para alterá-las.';

  @override
  String eventClusterAllAgree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os $count coincidem',
      two: 'Ambos coincidem',
      one: 'Apenas um valor',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterNoPhotos => 'Nenhum destes eventos tem fotos';

  @override
  String eventClusterPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
      zero: 'Sem fotos',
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
      other: 'mais $count spots',
      one: 'mais 1 spot',
    );
    return '$name e $_temp0';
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
  String get eventClusterDiscardEdits => 'Descartar edições';

  @override
  String get eventClusterEditedBadge => 'Editado';

  @override
  String eventClusterPlanUpdate(String title) {
    return 'Atualiza o evento nativo “$title”.';
  }

  @override
  String get eventClusterPlanCreate => 'Cria um novo evento nativo.';

  @override
  String eventClusterPlanDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos passam a ser seus duplicados e ficam revisados.',
      one: '1 evento passa a ser seu duplicado e fica revisado.',
    );
    return '$_temp0';
  }

  @override
  String get eventClusterPlanReviewOnly =>
      'Marca este evento como revisado. Nada mais muda.';

  @override
  String get eventClusterNotifyYes => 'Os usuários próximos serão notificados.';

  @override
  String get eventClusterNotifyAlready =>
      'Os usuários próximos já sabem deste evento, então não há nova notificação.';

  @override
  String get eventClusterNotifyNone =>
      'Sem notificação: eventos passados ou ocultos nunca são anunciados.';

  @override
  String get eventClusterApplyReviewed => 'Marcar como revisado';

  @override
  String get eventClusterApplyCreate => 'Criar evento nativo';

  @override
  String get eventClusterApplyUpdate => 'Atualizar evento nativo';

  @override
  String eventClusterApplyMerge(int count) {
    return 'Mesclar $count eventos';
  }

  @override
  String get eventClusterApplying => 'Salvando…';

  @override
  String eventClusterDoneCreated(String title) {
    return '“$title” criado';
  }

  @override
  String eventClusterDoneUpdated(String title) {
    return '“$title” atualizado';
  }

  @override
  String eventClusterDoneReviewed(String title) {
    return '“$title” marcado como revisado';
  }

  @override
  String get eventClusterStale =>
      'Estes eventos mudaram desde que você abriu a página. Eles foram recarregados; confira suas escolhas e tente de novo.';

  @override
  String get eventClusterLoadError =>
      'Não foi possível carregar este evento. Volte e tente de novo.';

  @override
  String get deleteAccountDialogTitle => 'Eliminar a tua conta?';

  @override
  String get deleteAccountDialogDeleted =>
      'Eliminamos o teu perfil, spots e listas guardados, check-ins, sessões planeadas, definições e notificações.';

  @override
  String get deleteAccountDialogKept =>
      'Os spots, fotos, eventos, avaliações e listas públicas que adicionaste ficam no mapa, sem o teu nome.';

  @override
  String get deleteAccountDialogIrreversible => 'Não é possível anular.';

  @override
  String get deleteAccountMoreInfo => 'O que é eliminado e o que fica';

  @override
  String get deleteAccountPasswordPrompt =>
      'Introduz a tua palavra-passe para confirmar.';

  @override
  String get deleteAccountPasswordLabel => 'Palavra-passe';

  @override
  String get deleteAccountGooglePrompt =>
      'Para confirmar, vais iniciar sessão com o Google outra vez.';

  @override
  String get deleteAccountApplePrompt =>
      'Para confirmar, vais iniciar sessão com a Apple outra vez. Também removemos o Parkour·Spot das apps que usam «Iniciar sessão com a Apple» no teu ID Apple.';

  @override
  String get deleteAccountConfirmButton => 'Eliminar conta';

  @override
  String get deleteAccountCancel => 'Cancelar';

  @override
  String get deleteAccountWrongPassword =>
      'A palavra-passe não está certa. Tenta outra vez.';

  @override
  String get deleteAccountReauthFailed =>
      'Não foi possível confirmar que és tu. Tenta outra vez.';

  @override
  String get deleteAccountAdminError =>
      'As contas de administrador não podem ser eliminadas aqui. Pede primeiro a outro administrador para te retirar esse papel.';

  @override
  String get deleteAccountRecentLoginError =>
      'Termina sessão, inicia sessão outra vez e tenta de novo.';

  @override
  String get deleteAccountFailed =>
      'Não foi possível eliminar a tua conta. Tenta outra vez.';

  @override
  String get deleteAccountDeleting => 'A eliminar a tua conta…';

  @override
  String get deleteAccountDone => 'A tua conta foi eliminada.';

  @override
  String get loginWelcomeBack => 'Olá de novo!';

  @override
  String get loginCreateAccountHeading => 'Cria a tua conta';

  @override
  String get loginAccountExistsNotice =>
      'Já tens uma conta com este e-mail. Inicia sessão abaixo ou continua com o Google, se te registaste assim.';

  @override
  String get loginNewsletterTitle =>
      'Envia-me um e-mail de vez em quando, como o meu resumo do ano';

  @override
  String get loginNewsletterSubtitle =>
      'Sem spam. Podes alterar isto a qualquer momento nas Definições.';

  @override
  String get loginContinueWithApple => 'Continuar com a Apple';

  @override
  String get loginContinueWithGoogle => 'Continuar com o Google';

  @override
  String get loginSigningIn => 'A iniciar sessão…';

  @override
  String get loginOr => 'OU';

  @override
  String get loginDisplayNameLabel => 'Nome de apresentação';

  @override
  String get loginDisplayNameRequired => 'Introduz o teu nome de apresentação';

  @override
  String get loginEmailLabel => 'E-mail';

  @override
  String get loginEmailRequired => 'Introduz o teu e-mail';

  @override
  String get loginEmailInvalid => 'Introduz um e-mail válido';

  @override
  String get loginPasswordLabel => 'Palavra-passe';

  @override
  String get loginPasswordRequired => 'Introduz a tua palavra-passe';

  @override
  String loginPasswordTooShort(int minLength) {
    return 'A palavra-passe tem de ter pelo menos $minLength caracteres';
  }

  @override
  String get loginPleaseWait => 'Aguarda…';

  @override
  String get loginLogInButton => 'Iniciar sessão';

  @override
  String get loginSignUpButton => 'Criar conta';

  @override
  String get loginSwitchToSignUp => 'Ainda não tens conta? Regista-te';

  @override
  String get loginSwitchToLogIn => 'Já tens conta? Inicia sessão';

  @override
  String get loginForgotPassword => 'Esqueceste-te da palavra-passe?';

  @override
  String get loginResetPasswordTitle => 'Repor palavra-passe';

  @override
  String get loginResetPasswordSent =>
      'Se o endereço existir, enviámos um e-mail para repor a palavra-passe.';

  @override
  String get loginResetPasswordFailed =>
      'Não foi possível enviar o e-mail. Tenta outra vez.';

  @override
  String get loginCancel => 'Cancelar';

  @override
  String get loginSend => 'Enviar';

  @override
  String get loginSuccess => 'Sessão iniciada!';

  @override
  String get loginGoogleSuccess => 'Sessão iniciada com o Google!';

  @override
  String get loginGoogleFailed =>
      'Não foi possível iniciar sessão com o Google. Tenta outra vez.';

  @override
  String get loginAppleSuccess => 'Sessão iniciada com a Apple!';

  @override
  String get loginAppleFailed =>
      'Não foi possível iniciar sessão com a Apple. Tenta outra vez.';

  @override
  String get loginAppleAccountExists =>
      'Já existe uma conta com este e-mail. Inicia sessão com o Google ou com o teu e-mail e palavra-passe.';

  @override
  String get loginNotVerifiedYet =>
      'Ainda não está verificado. Clica no link do e-mail que te enviámos e tenta outra vez.';

  @override
  String get loginVerifyTitle => 'Verifica a tua caixa de entrada';

  @override
  String loginVerifyBody(String email) {
    return 'Para verificar o teu endereço, clica no link do e-mail que enviámos para $email. Depois volta aqui.';
  }

  @override
  String get loginVerifyWaiting =>
      'Continuamos automaticamente assim que tiveres verificado, ou inicia sessão abaixo. Não recebeste o e-mail? Vê a pasta de spam.';

  @override
  String get loginVerifyResend => 'Reenviar e-mail';

  @override
  String loginVerifyResendCountdown(int seconds) {
    return 'Reenviar e-mail ($seconds s)';
  }

  @override
  String get loginVerifyUseDifferentEmail => 'Usar outro e-mail';

  @override
  String get loginVerifySuccess =>
      'E-mail verificado. Boas-vindas ao Parkour·Spot!';

  @override
  String get loginVerifyResendNeedsLogin =>
      'Inicia sessão abaixo primeiro e depois podemos enviar-te um novo link.';

  @override
  String loginVerifyResent(String email) {
    return 'Enviámos um novo link para $email.';
  }

  @override
  String get loginVerifyResendFailed =>
      'Não foi possível enviar o e-mail. Espera uns minutos e tenta outra vez.';

  @override
  String get loginErrorWrongCredentials =>
      'O e-mail ou a palavra-passe não estão certos.';

  @override
  String get loginErrorInvalidEmail =>
      'Esse e-mail não parece estar certo. Verifica-o e tenta outra vez.';

  @override
  String get loginErrorWeakPassword => 'Escolhe uma palavra-passe mais segura.';

  @override
  String get loginErrorUserDisabled => 'Esta conta foi desativada.';

  @override
  String get loginErrorTooManyRequests =>
      'Demasiadas tentativas. Espera uns minutos e tenta outra vez.';

  @override
  String get loginErrorNetwork =>
      'Sem ligação. Verifica a tua ligação à internet e tenta outra vez.';

  @override
  String get loginErrorGeneric => 'Algo correu mal. Tenta outra vez.';

  @override
  String get loginShowPassword => 'Mostrar palavra-passe';

  @override
  String get loginHidePassword => 'Ocultar palavra-passe';

  @override
  String get deleteAccountShowPassword => 'Mostrar palavra-passe';

  @override
  String get deleteAccountHidePassword => 'Ocultar palavra-passe';

  @override
  String get draftsTitle => 'Rascunhos';

  @override
  String get draftsSignInPrompt => 'Inicia sessão para ver os teus rascunhos';

  @override
  String get draftsEmptyTitle => 'Sem rascunhos';

  @override
  String get draftsEmptyDescription =>
      'Ainda não podes enviar um spot ou evento? Guarda-o como rascunho e termina-o aqui mais tarde. Só tu vês os teus rascunhos.';

  @override
  String get draftsLoadFailed => 'Não foi possível carregar os teus rascunhos.';

  @override
  String get draftsUntitledEvent => 'Evento sem título';

  @override
  String get draftsUntitledSpot => 'Spot sem nome';

  @override
  String draftsMissing(String items) {
    return 'Falta: $items';
  }

  @override
  String get draftsMissingTitle => 'título';

  @override
  String get draftsMissingName => 'nome';

  @override
  String get draftsMissingDate => 'data';

  @override
  String get draftsMissingLocation => 'localização';

  @override
  String get draftsMissingPhoto => 'foto';

  @override
  String get draftsReady => 'Pronto a enviar';

  @override
  String get draftsDatePassed => 'A data já passou';

  @override
  String draftsCreatedBy(String name) {
    return 'Adicionado por $name';
  }

  @override
  String get draftsDeleteTooltip => 'Eliminar rascunho';

  @override
  String get draftsDeleteTitle => 'Eliminar este rascunho?';

  @override
  String get draftsDeleteMessage =>
      'As fotos também são eliminadas. Esta ação não pode ser anulada.';

  @override
  String get draftsDeleteConfirm => 'Eliminar';

  @override
  String get draftsDeleteFailed =>
      'Não foi possível eliminar o rascunho. Tenta novamente.';

  @override
  String get draftEditTitle => 'Editar rascunho';

  @override
  String get draftNotFound => 'Este rascunho já não existe.';

  @override
  String get draftLoadFailed => 'Não foi possível abrir o rascunho.';

  @override
  String get draftSaveButton => 'Guardar rascunho';

  @override
  String get draftSaving => 'A guardar rascunho…';

  @override
  String get draftSaved => 'Rascunho guardado. Só tu o podes ver.';

  @override
  String get draftSavedOffline =>
      'Rascunho guardado neste dispositivo. Sincroniza quando voltares a ter ligação.';

  @override
  String get draftSaveFailed =>
      'Não foi possível guardar o rascunho. Tenta novamente.';

  @override
  String get draftPhotosSaveFailed =>
      'O rascunho está guardado, mas nem todas as fotos. Fica nesta página e tenta novamente.';

  @override
  String get draftLeaveTitle => 'Guardar como rascunho?';

  @override
  String get draftLeaveMessage =>
      'Podes terminá-lo mais tarde. Só tu vês os teus rascunhos.';

  @override
  String get draftLeaveKeepEditing => 'Continuar a editar';

  @override
  String get draftLeaveDiscard => 'Descartar alterações';

  @override
  String get addEventDateRequired => 'Escolhe uma data.';

  @override
  String draftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rascunhos',
      one: '$count rascunho',
    );
    return '$_temp0';
  }
}
