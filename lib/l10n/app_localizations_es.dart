// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageName => 'Idioma';

  @override
  String get languageSubtitle => 'Idioma de la aplicación';

  @override
  String get languagePickerTitle => 'Elige tu idioma';

  @override
  String get languagePickerSubtitle =>
      'Latache lo usará en la aplicación y en las notificaciones y correos que te enviemos.';

  @override
  String get appearanceTitle => 'Apariencia';

  @override
  String get appearanceSubtitle => 'Elige cómo se ve Latache en este teléfono.';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Oscuro';

  @override
  String get appearanceFollowsPhone =>
      'Latache cambia con el modo claro u oscuro de tu teléfono.';

  @override
  String get appearanceStays =>
      'Latache se queda así, sea cual sea el ajuste de tu teléfono.';

  @override
  String get themeSwitchToDark => 'Cambiar al modo oscuro';

  @override
  String get themeSwitchToLight => 'Cambiar al modo claro';

  @override
  String get navHome => 'Inicio';

  @override
  String get navTasks => 'Tareas';

  @override
  String get navMessages => 'Mensajes';

  @override
  String get navWallet => 'Cartera';

  @override
  String get navProfile => 'Perfil';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get actionContinue => 'Continuar';

  @override
  String get actionApprove => 'Aprobar';

  @override
  String get actionDecline => 'Rechazar';

  @override
  String get actionAccept => 'Aceptar';

  @override
  String get profileAccount => 'Cuenta';

  @override
  String get profilePreferences => 'Preferencias';

  @override
  String get profileSupport => 'Asistencia';

  @override
  String get profilePersonalInformation => 'Información personal';

  @override
  String get profilePersonalInformationSubtitle => 'Actualiza tus datos';

  @override
  String get profileSavedAddresses => 'Direcciones guardadas';

  @override
  String get profileSavedTaskers => 'Profesionales favoritos';

  @override
  String get profilePaymentMethods => 'Métodos de pago';

  @override
  String get profilePrivacy => 'Privacidad y seguridad';

  @override
  String get profilePrivacySubtitle => 'Contraseña, verificación en dos pasos';

  @override
  String get profileRateApp => 'Valorar la aplicación';

  @override
  String get profileRateAppSubtitle => 'Cuéntanos tu opinión';

  @override
  String get profileHelp => 'Ayuda y asistencia';

  @override
  String get profileHelpSubtitle =>
      'Contacta con asistencia, tus solicitudes y reclamaciones';

  @override
  String get profileLogOut => 'Cerrar sesión';

  @override
  String get profileLogOutConfirm => '¿Cerrar sesión en Latache?';

  @override
  String get bookingStatusPending => 'Pendiente';

  @override
  String get bookingStatusPaymentDue => 'Pago pendiente';

  @override
  String get bookingStatusBooked => 'Reservado';

  @override
  String get bookingStatusOnTheWay => 'En camino';

  @override
  String get bookingStatusArrived => 'Ha llegado';

  @override
  String get bookingStatusInProgress => 'En curso';

  @override
  String get bookingStatusAwaitingApproval => 'Pendiente de aprobación';

  @override
  String get bookingStatusCompleted => 'Completado';

  @override
  String get bookingStatusCancelled => 'Cancelado';

  @override
  String get bookingStatusDisputed => 'En disputa';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatService => '¿Qué servicio necesitas?';

  @override
  String get homeServiceCategories => 'Categorías de servicios';

  @override
  String get homeFeaturedTaskers => 'Profesionales destacados';

  @override
  String get homeTopRated => 'Los mejor valorados cerca de ti esta semana';

  @override
  String get homeViewAll => 'Ver todo';

  @override
  String get homeFindTasker => 'Buscar un profesional';

  @override
  String get homePickTrade => 'Elige un oficio para ver quién está cerca';

  @override
  String get homeSavedTaskers => 'Profesionales favoritos';

  @override
  String get homeYourSavedTaskers => 'Profesionales favoritos';

  @override
  String get homeNoReviews => 'Aún no hay reseñas: sé el primero en contratar.';

  @override
  String get homeViewProfile => 'Ver perfil';

  @override
  String get homeBookNow => 'Reservar';

  @override
  String get homeBookAgain => 'Reservar de nuevo';

  @override
  String get homeApplyFilters => 'Aplicar filtros';

  @override
  String get homeDistance => 'Distancia';

  @override
  String get homeHourlyRate => 'Tarifa por hora';

  @override
  String get homeExperience => 'Experiencia';

  @override
  String get homeJobsDone => 'Trabajos realizados';

  @override
  String get homeSearchAddress => 'Busca calle, zona o ciudad';

  @override
  String get homeAddressHint =>
      'Empieza a escribir una dirección o usa tu ubicación actual.';

  @override
  String get homeSelectDateTime => 'Programa tu tarea';

  @override
  String get homeDateTime => 'Fecha y hora';

  @override
  String get homeDate => 'Fecha';

  @override
  String get homeTime => 'Hora';

  @override
  String get homeFlexible => 'Flexible';

  @override
  String get homeToday => 'Hoy';

  @override
  String get homePhotosOfJob => 'Fotos del trabajo';

  @override
  String get homeAddPhotos => 'Añadir fotos del trabajo';

  @override
  String get homeRemovePhoto => 'Quitar foto';

  @override
  String get homeContinueToPayment => 'Continuar con la reserva';

  @override
  String get bookingVenueTitle => '¿Dónde es el trabajo?';

  @override
  String get bookingVenueLabel => 'Dirección del lugar';

  @override
  String get bookingVenueHint => 'Calle, edificio, zona';

  @override
  String get bookingVenueNote =>
      'Rellenada con tu ubicación del servicio. Cámbiala si el trabajo es en otro sitio.';

  @override
  String get bookingSuiteLabel => 'Apartamento / Piso';

  @override
  String get bookingSuiteHint => 'Apto. 4B, piso 2 (opcional)';

  @override
  String get errEnterVenueAddress => 'Escribe la dirección donde es el trabajo';

  @override
  String get homeCostEstimate => 'Revisa tu reserva';

  @override
  String get homeService => 'Servicio';

  @override
  String get homeServiceTotal => 'Total del servicio';

  @override
  String get homePlatformFee => 'Comisión de la plataforma';

  @override
  String get homeServiceSurcharge => 'Recargo del servicio';

  @override
  String get homeTip => 'Propina';

  @override
  String get homeDonation => 'Donación';

  @override
  String get homeTotalCost => 'Coste total';

  @override
  String get homeEstimatedTime => 'Tiempo estimado';

  @override
  String get homeLocation => 'Ubicación';

  @override
  String get homeTasker => 'Profesional';

  @override
  String get homeTaskerProfile => 'Perfil del profesional';

  @override
  String get homeTaskDetails => 'Detalles de la tarea';

  @override
  String get homeTrackTask => 'Seguir la tarea';

  @override
  String get homeViewInTasks => 'Ver en tareas';

  @override
  String get homeBackToTasks => 'Volver a tareas';

  @override
  String get homeMessageTasker => 'Enviar mensaje';

  @override
  String get homeChoosePayment => 'Elegir pago';

  @override
  String get homeCash => 'Efectivo';

  @override
  String get homeCashSubtitle =>
      'Paga a tu profesional en persona cuando termine el trabajo';

  @override
  String get tasksBooked => 'Tareas reservadas';

  @override
  String get tasksHistory => 'Historial';

  @override
  String get tasksReviews => 'Reseñas';

  @override
  String get tasksNoBooked => 'Aún no tienes tareas reservadas.';

  @override
  String get tasksNoPast => 'Aún no hay tareas pasadas.';

  @override
  String get tasksNoReviews => 'Aún no has dejado ninguna reseña.';

  @override
  String get tasksShowMore => 'Mostrar más tareas';

  @override
  String get tasksPreviouslyHired => 'Contratados anteriormente';

  @override
  String get tasksPreviouslyHiredSubtitle =>
      'Profesionales con los que ya has trabajado';

  @override
  String get tasksTotalBookings => 'Reservas activas';

  @override
  String get tasksAvgRating => 'Valoraciones que diste';

  @override
  String get profileAvgRating => 'Valoración media';

  @override
  String get tasksCompletionRate => 'Tasa de finalización';

  @override
  String get tasksStatActiveHint => 'Abiertas ahora';

  @override
  String get tasksStatRatingHint => 'Tu media para los profesionales';

  @override
  String get tasksStatCompletionHint => 'Terminadas, no canceladas';

  @override
  String get tasksJobDay => 'Día del trabajo';

  @override
  String get tasksRequested => 'Solicitado';

  @override
  String get tasksSendReminder => 'Enviar recordatorio';

  @override
  String get tasksStartChat => 'Iniciar chat';

  @override
  String get tasksEdit => 'Editar';

  @override
  String get tasksView => 'Ver';

  @override
  String get msgTitle => 'Mensajes';

  @override
  String get msgEmpty => 'Aún no hay mensajes: saluda.';

  @override
  String get msgSend => 'Enviar';

  @override
  String get msgHint => 'Escribe un mensaje';

  @override
  String get msgSendPhotos => 'Enviar fotos';

  @override
  String get msgAddMorePhotos => 'Añadir más fotos';

  @override
  String get walletTitle => 'Mi cartera';

  @override
  String get walletLatache => 'Cartera Latache';

  @override
  String get walletAddFunds => 'Añadir fondos';

  @override
  String get walletAmount => 'Importe';

  @override
  String get walletRecentTransactions => 'Transacciones recientes';

  @override
  String get walletMoneyIn => 'Ingresos';

  @override
  String get walletMoneyOut => 'Gastos';

  @override
  String get walletPaymentMethods => 'Métodos de pago';

  @override
  String get walletAddPaymentMethod => 'Añadir método de pago';

  @override
  String get walletAddCard => 'Añadir nueva tarjeta';

  @override
  String get walletNoCards => 'Aún no hay tarjetas guardadas.';

  @override
  String get walletNoCardsHint =>
      'Sin tarjetas: añade una para pagar más rápido.';

  @override
  String get walletBookingStatus => 'Estado de la reserva';

  @override
  String get walletBookingTotal => 'Total de la reserva';

  @override
  String get walletPaymentReference => 'Referencia de pago';

  @override
  String get walletDirection => 'Tipo';

  @override
  String get supportTitle => 'Ayuda y asistencia';

  @override
  String get supportHowCanWeHelp => '¿Cómo podemos ayudarte?';

  @override
  String get supportContact => 'Contactar con asistencia';

  @override
  String get supportYourRequests => 'Tus solicitudes';

  @override
  String get supportYourDisputes => 'Tus reclamaciones';

  @override
  String get supportDisputesSubtitle =>
      'Problemas que has reportado sobre un trabajo';

  @override
  String get supportNoRequests => 'Aún no hay solicitudes de asistencia.';

  @override
  String get supportSubject => 'Asunto';

  @override
  String get supportTellUsMore => 'Cuéntanos más';

  @override
  String get supportWhatIsItAbout => '¿Sobre qué es?';

  @override
  String get supportScreenshots => 'Capturas de pantalla';

  @override
  String get supportSendToSupport => 'Enviar a asistencia';

  @override
  String get supportWriteToSupport => 'Escribe a asistencia';

  @override
  String get supportCloseRequest => '¿Cerrar esta solicitud?';

  @override
  String get supportReopen => '¿Sigues necesitando ayuda? Reabrir';

  @override
  String get supportSendRating => 'Enviar valoración';

  @override
  String get taskJobDetails => 'Detalles del trabajo';

  @override
  String get taskPayment => 'Pago';

  @override
  String get taskRate => 'Tarifa';

  @override
  String get taskPlatformFee => 'Comisión de la plataforma';

  @override
  String get taskServiceCharge => 'Cargo por servicio';

  @override
  String get taskDiscount => 'Descuento';

  @override
  String get taskAddTime => 'Añadir tiempo';

  @override
  String get taskAddTimeWhenUp =>
      'Podrás añadir tiempo cuando se acabe el tiempo reservado.';

  @override
  String get uiTaskTimerTag => 'TEMPORIZADOR';

  @override
  String get uiTaskNotes => 'Notas de la tarea';

  @override
  String get uiFileComplaint => 'Presentar una queja';

  @override
  String get uiElapsedTime => 'Tiempo transcurrido';

  @override
  String get uiWorkUnderway => 'El trabajo está en curso.';

  @override
  String get uiTimerStoppedLine => 'El temporizador se ha detenido.';

  @override
  String get activeTimerOpen => 'Abrir el temporizador de la tarea';

  @override
  String get activeTimerRunning => 'Temporizador en marcha';

  @override
  String get activeTimerPaused => 'Temporizador en pausa';

  @override
  String get activeTimerOver => 'Tiempo reservado superado';

  @override
  String activeTimersCount(int count) {
    return '$count temporizadores en marcha';
  }

  @override
  String get activeTimersHide => 'Ocultar';

  @override
  String get scheduleMoreDates => 'Más fechas';

  @override
  String get scheduleNoSlotsDay => 'Sin horarios';

  @override
  String get customSheetTitle => 'Solicitar una hora personalizada';

  @override
  String customSheetNote(String name) {
    return 'Elige cualquier día y hora. $name la aceptará o la rechazará.';
  }

  @override
  String get customSheetDate => 'Fecha';

  @override
  String get customSheetTime => 'Hora';

  @override
  String get customSheetConfirm => 'Solicitar esta hora';

  @override
  String get uiChooseATime => 'Elegir una hora';

  @override
  String scheduleSlotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horarios',
      one: '1 horario',
    );
    return '$_temp0';
  }

  @override
  String get taskAddMoreTime => 'Añadir más tiempo';

  @override
  String get taskReschedule => 'Reprogramar';

  @override
  String get taskMessageYourTasker => 'Escribe a tu profesional';

  @override
  String get taskRequestNewTime => 'Solicitar otro horario';

  @override
  String get taskNewCode => 'Nuevo código';

  @override
  String get taskCopyCode => 'Copiar código';

  @override
  String get taskCodeCopied => 'Código copiado';

  @override
  String get taskGetCompletionCode => 'Obtener código de finalización';

  @override
  String get taskApproveComplete => 'Aprobar y completar';

  @override
  String get taskJobComplete => 'Trabajo completado';

  @override
  String get taskUnderReview => 'Esta reserva está en revisión';

  @override
  String get taskTopUpWallet => 'Recargar cartera';

  @override
  String get taskTryPaymentAgain => 'Reintentar el pago';

  @override
  String get taskReviewHint => '¿Qué salió bien? ¿Qué se puede mejorar?';

  @override
  String get authLogin => 'Iniciar sesión';

  @override
  String get authCreateAccount => 'Crear cuenta';

  @override
  String get authEmail => 'Correo electrónico';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authNewPassword => 'Nueva contraseña';

  @override
  String get authConfirmPassword => 'Confirmar contraseña';

  @override
  String get authConfirmNewPassword => 'Confirmar nueva contraseña';

  @override
  String get authResetPassword => 'Restablecer contraseña';

  @override
  String get authSendResetCode => 'Enviar código';

  @override
  String get authVerifyContinue => 'Verificar y continuar';

  @override
  String get authFirstName => 'Nombre';

  @override
  String get authLastName => 'Apellidos';

  @override
  String get authContinueGoogle => 'Continuar con Google';

  @override
  String get authContinueApple => 'Continuar con Apple';

  @override
  String get callAccept => 'Aceptar';

  @override
  String get callDecline => 'Rechazar';

  @override
  String get callSpeaker => 'Altavoz';

  @override
  String get callFlip => 'Cambiar';

  @override
  String get disputeTitle => 'Reclamación';

  @override
  String get disputeReportProblem => 'Reportar un problema';

  @override
  String get disputeWhatWentWrong => '¿Qué ha pasado?';

  @override
  String get disputeTellUs => 'Cuéntanos qué pasó';

  @override
  String get disputePhotos => 'Fotos';

  @override
  String get disputeAddPhotos => 'Añadir fotos';

  @override
  String get disputeAddEvidence => 'Añadir pruebas';

  @override
  String get disputeEvidenceHint =>
      'Fotos que muestren a asistencia lo que pasó.';

  @override
  String get disputeSubmitReport => 'Enviar informe';

  @override
  String get disputeWhatYouReported => 'Lo que has reportado';

  @override
  String get disputeUpdates => 'Actualizaciones y comentarios';

  @override
  String get disputeAddComment => 'Añadir un comentario';

  @override
  String get disputeNeedsEvidence => 'Asistencia necesita más pruebas';

  @override
  String get disputeAppeal => 'Apelar la decisión';

  @override
  String get disputeSendAppeal => 'Enviar apelación';

  @override
  String get profileNotifications => 'Notificaciones';

  @override
  String get profileSaveChanges => 'Guardar cambios';

  @override
  String get profileYourName => 'Tu nombre';

  @override
  String get profileEmail => 'Correo';

  @override
  String get profilePhone => 'Teléfono';

  @override
  String get profileDateOfBirth => 'Fecha de nacimiento';

  @override
  String get profileAccountType => 'Tipo de cuenta';

  @override
  String get profileTasksDone => 'Tareas realizadas';

  @override
  String get profileAddAddress => 'Añadir dirección';

  @override
  String get profileNoAddresses => 'Aún no hay direcciones guardadas.';

  @override
  String get profileLogOutQuestion => '¿Cerrar sesión?';

  @override
  String get profileLogOutBody =>
      'Tendrás que iniciar sesión de nuevo para reservar.';

  @override
  String get utilsPhoneNumber => 'Número de teléfono';

  @override
  String get utilsSearchCountry => 'Buscar país o código';

  @override
  String get utilsTakePhoto => 'Hacer foto';

  @override
  String get uiBack => 'Atrás';

  @override
  String get uiRetry => 'Reintentar';

  @override
  String get uiTryAgain => 'Intentar de nuevo';

  @override
  String get uiChange => 'Cambiar';

  @override
  String get serviceChooseTitle => 'Elige la ubicación del servicio';

  @override
  String get serviceNoSavedAddresses =>
      'Aún no tienes direcciones guardadas. Busca o elige un lugar en el mapa.';

  @override
  String get servicePickOnMap => 'Buscar o elegir en el mapa';

  @override
  String get serviceDefaultTag => 'Predeterminada';

  @override
  String get uiRemove => 'Quitar';

  @override
  String get uiUndo => 'Deshacer';

  @override
  String get uiKeep => 'Mantener';

  @override
  String get uiShowMore => 'Mostrar más';

  @override
  String get uiStatus => 'Estado';

  @override
  String get uiType => 'Tipo';

  @override
  String get uiVerified => 'Verificado';

  @override
  String get uiFilters => 'Filtros';

  @override
  String get uiClearFilters => 'Borrar filtros';

  @override
  String get uiSelectCountry => 'Elegir país';

  @override
  String get uiNoInternet =>
      'Sin conexión a Internet. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get uiServerSlow =>
      'El servidor tardó demasiado en responder. Inténtalo de nuevo.';

  @override
  String get uiNoSession =>
      'El servidor no devolvió una sesión. Inténtalo de nuevo.';

  @override
  String get uiSignIn => 'Iniciar sesión';

  @override
  String get uiWelcome => '¡Bienvenido!';

  @override
  String get uiForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get uiNotAMember => '¿No tienes cuenta? ';

  @override
  String get uiRegisterNow => 'Regístrate';

  @override
  String get uiAlreadyHaveAccount => '¿Ya tienes cuenta? ';

  @override
  String get uiCreateAnAccount => 'Crear una cuenta';

  @override
  String get uiEnterDetails => 'Introduce tus datos para empezar';

  @override
  String get uiContinueAsGuest => 'Continuar como invitado';

  @override
  String get uiOrContinueWith => 'O continuar con';

  @override
  String get uiKeepBrowsing => 'Seguir explorando';

  @override
  String get uiStaySignedIn => 'Mantener sesión iniciada';

  @override
  String get uiVerifyAccount => 'Verificar cuenta';

  @override
  String get uiEnterCode => 'INTRODUCE EL CÓDIGO DE 6 DÍGITOS';

  @override
  String get uiResendCode => 'Reenviar código';

  @override
  String get uiUseDifferentEmail => 'Usar otro correo';

  @override
  String get uiBackToLogin => 'Volver al inicio de sesión';

  @override
  String get uiAvailableBalance => 'Saldo disponible';

  @override
  String get uiCurrentBalance => 'Saldo actual';

  @override
  String get uiAddFunds => 'Añadir fondos';

  @override
  String get uiTransactions => 'Transacciones';

  @override
  String get uiTransactionDetails => 'Detalles de la transacción';

  @override
  String get uiTransactionId => 'ID de transacción';

  @override
  String get uiNoTransactions => 'Tus transacciones aparecerán aquí.';

  @override
  String get uiThisMonth => 'Este mes';

  @override
  String get uiPaidFor => 'Pagado por';

  @override
  String get uiPayWith => 'Pagar con';

  @override
  String get uiNewCard => 'Nueva tarjeta';

  @override
  String get uiAddCard => 'Añadir tarjeta';

  @override
  String get uiCreditDebitCard => 'Tarjeta de crédito o débito';

  @override
  String get uiCardHolder => 'TITULAR DE LA TARJETA';

  @override
  String get uiSavePaymentMethod => 'Guardar método de pago';

  @override
  String get uiManagePaymentMethods => 'Gestionar métodos de pago';

  @override
  String get uiRemoveCard => '¿Quitar la tarjeta?';

  @override
  String get uiWalletPayHint =>
      'Paga tus reservas directamente desde tu cartera';

  @override
  String get uiBookingSummary => 'Resumen de la reserva';

  @override
  String get uiCostBreakdown => 'Desglose de costes';

  @override
  String get uiTotalAmount => 'Importe total';

  @override
  String get uiTaskId => 'ID de la tarea';

  @override
  String get uiPerHour => 'por hora';

  @override
  String get uiServiceLocation => 'Ubicación del servicio';

  @override
  String get uiCertifications => 'Certificaciones';

  @override
  String get uiJobsTogether => 'Trabajos juntos';

  @override
  String get uiShowMoreTaskers => 'Mostrar más profesionales';

  @override
  String get uiNoSavedTaskers => 'Aún no hay profesionales favoritos';

  @override
  String get uiTrustedPeople =>
      'Las personas en las que confías, listas para reservar';

  @override
  String get uiViewTask => 'Ver tarea';

  @override
  String get uiAboutToStart => 'A punto de empezar';

  @override
  String get uiApproveFinished => 'Aprobar el trabajo terminado';

  @override
  String get uiTimerStopped =>
      'El temporizador se ha detenido. Aprueba cuando estés conforme.';

  @override
  String get uiTimerLoading => 'El temporizador aparecerá aquí cuando cargue.';

  @override
  String get uiCheckWorkCode =>
      'Revisa el trabajo y comparte el código de finalización';

  @override
  String get uiNoMessages => 'Aún no hay mensajes.';

  @override
  String get uiMessage => 'Mensaje';

  @override
  String get uiVoiceCall => 'Llamada de voz';

  @override
  String get uiVideoCall => 'Videollamada';

  @override
  String get uiAvailableToDiscuss => 'Disponible para hablar de los detalles';

  @override
  String get uiCloseRequest => 'Cerrar solicitud';

  @override
  String get uiProblemSolved => 'Mi problema está resuelto: cerrar solicitud';

  @override
  String get uiCloseRequestHint =>
      'Hazlo cuando tu problema esté resuelto. Puedes reabrirla después.';

  @override
  String get uiSendScreenshots => 'Enviar capturas o fotos';

  @override
  String get uiAddScreenshots => 'Añadir capturas o fotos';

  @override
  String get uiUpToFive => 'Hasta 5 a la vez.';

  @override
  String get uiNoComments => 'Aún no hay comentarios.';

  @override
  String get uiSendComment => 'Enviar comentario';

  @override
  String get uiAppealDecision => 'Apelar la decisión';

  @override
  String get uiWhyReview => '¿Por qué debería revisarse la decisión?';

  @override
  String get uiWithdraw => 'Retirar';

  @override
  String get uiWithdrawDispute => 'Retirar reclamación';

  @override
  String get uiWithdrawDisputeQ => '¿Retirar esta reclamación?';

  @override
  String get uiWithdrawRequest => 'Retirar solicitud';

  @override
  String get uiWithdrawRequestQ => '¿Retirar esta solicitud?';

  @override
  String get uiKeepIt => 'Mantenerla';

  @override
  String get uiContactSupportBooking =>
      'Contactar con asistencia sobre esta reserva';

  @override
  String get uiMarkAllRead => 'Marcar todo como leído';

  @override
  String get uiWhereHelp => '¿Dónde necesitas ayuda?';

  @override
  String get uiLocationWhy =>
      'Lo usamos para encontrar a los profesionales más cercanos';

  @override
  String get uiUseCurrentLocation => 'Usar mi ubicación actual';

  @override
  String get uiFastestWay =>
      'La forma más rápida de ver profesionales cerca de ti';

  @override
  String get uiJustThisBooking => 'Solo para esta reserva';

  @override
  String get uiRenameAddress => 'Renombrar dirección';

  @override
  String get uiAddNew => '+ Añadir';

  @override
  String get uiLatacheMember => 'Miembro de Latache';

  @override
  String get uiNoSlotsThatDay => 'No hay huecos ese día: prueba otra fecha.';

  @override
  String get uiSavedTaskersHint =>
      'Toca el corazón de un profesional que te guste y se quedará aquí, listo para reservar sin buscar.';

  @override
  String get uiNothingHereYet =>
      'Aún no hay nada que mostrar. Desliza hacia abajo para reintentar.';

  @override
  String get uiNoTaskersMatch =>
      'Ningún profesional coincide con estos filtros. Prueba a ampliar la distancia o el precio.';

  @override
  String get uiRatingsNote =>
      'Las valoraciones se filtran sobre los resultados ya cargados, por lo que el número puede ser menor que el total.';

  @override
  String get uiNoConversations =>
      'Aún no hay conversaciones. Escribe a un profesional desde su perfil o una reserva y aparecerá aquí.';

  @override
  String get uiResetEmailHint =>
      'Introduce el correo de tu cuenta y te enviaremos un código de 6 dígitos.';

  @override
  String get uiGuestHint =>
      'Puedes seguir explorando servicios y profesionales sin cuenta. Reservar, los mensajes y la cartera requieren una.';

  @override
  String get uiDescribeProblem =>
      'Describe el problema: lo acordado y lo que pasó en realidad.';

  @override
  String get uiWithdrawDisputeHint =>
      'Asistencia dejará de revisarlo y se liberará la retención del pago.';

  @override
  String get uiPrivacyPlaceholder =>
      'Aquí estarán los cambios de contraseña y la verificación en dos pasos.';

  @override
  String get uiAddressesHint =>
      'Usamos tus direcciones guardadas para que los profesionales te encuentren rápido. Puedes definir una dirección predeterminada.';

  @override
  String get uiSupportIntro =>
      'Escribe a asistencia de Latache sobre cualquier cosa: una reserva, un pago o tu cuenta.';

  @override
  String get uiSupportFormIntro =>
      'Cuéntanos qué pasa y un agente de Latache te responderá aquí. Recibirás una notificación.';

  @override
  String get uiCardsHint =>
      'Toca una tarjeta para quitarla, o mantén pulsado para hacerla tu tarjeta principal.';

  @override
  String get uiPaymentSecurityNote =>
      'Tu información de pago se procesa de forma segura. No guardamos los datos completos de la tarjeta en nuestros servidores.';

  @override
  String get uiPendingNote =>
      'Pendiente significa que el pago aún se está confirmando. Tu saldo se actualizará en cuanto lo esté.';

  @override
  String get uiFailedPaymentNote =>
      'No se completó y no se movió dinero. Guarda la referencia de pago si contactas con asistencia.';

  @override
  String get uiStripeFormNote =>
      'Introducirás la tarjeta en el formulario seguro de Stripe. Latache nunca ve el número.';

  @override
  String get uiChargedViaStripe =>
      'Se cobra a esta tarjeta mediante Stripe. Tu banco puede pedirte que lo apruebes.';

  @override
  String get uiWalletTooLow =>
      'El saldo de tu cartera es insuficiente. Recárgala o elige otro método de pago.';

  @override
  String get uiNoJobsPullDown =>
      'No hay trabajos que mostrar: desliza hacia abajo en Tareas para actualizar.';

  @override
  String get uiDurationReviewNote =>
      'El trabajo superó el tiempo autorizado. No se cobra nada hasta que apruebes el tiempo extra.';

  @override
  String get uiPaidFromWalletNote =>
      'Se paga desde tu cartera Latache cuando el profesional acepta; el tiempo extra al final';

  @override
  String get uiChargedToCardNote =>
      'Se cobra a tu tarjeta cuando el profesional acepta; el tiempo extra al final';

  @override
  String get uiAddressSearchOff =>
      'La búsqueda de direcciones no está configurada en esta versión.\nAún puedes usar tu ubicación actual.';

  @override
  String get uiPerHourShort => '/hora';

  @override
  String get uiForgotPasswordLower => '¿Olvidaste tu contraseña?';

  @override
  String get uiNoOtherTimes => 'No hay otros horarios ese día.';

  @override
  String get uiPayUnsavedCard => 'Pagar con una tarjeta no guardada';

  @override
  String get uiKeepAppOpen => 'Mantén la aplicación abierta.';

  @override
  String get uiCouldNotLoadBooking =>
      'No se pudo cargar la reserva de este pago.';

  @override
  String get uiAddressSearchOffShort =>
      'La búsqueda de direcciones no está configurada en esta versión';

  @override
  String get uiAddressLabelHint => 'Casa, Oficina, Casa de mamá…';

  @override
  String get uiJobDescriptionHint =>
      'p. ej. El grifo de la cocina gotea y el mueble bajo el fregadero está húmedo. Aparcamiento en la calle.';

  @override
  String get uiCodeSentTo => 'Introduce el código de 6 dígitos que enviamos a';

  @override
  String uiMinimumCallout(String duration) {
    return 'Este profesional cobra un desplazamiento mínimo, así que la estimación cubre $duration.';
  }

  @override
  String uiReviewHelps(String name) {
    return 'Tu reseña ayuda a otros clientes a elegir y ayuda a $name a crecer.';
  }

  @override
  String uiSupportRespondBy(String time) {
    return 'Asistencia intentará responder antes de $time.';
  }

  @override
  String uiReportHoldsPayment(String name) {
    return 'Asistencia de Latache revisa cada informe. El pago de $name por este trabajo queda retenido hasta que se resuelva.';
  }

  @override
  String uiFollowOnMap(String day) {
    return 'Podrás seguirle en el mapa en cuanto salga el $day.';
  }

  @override
  String uiPayOrCash(String name) {
    return 'Paga la estimación para confirmar la reserva, o elige efectivo para pagar a $name en persona cuando termine el trabajo. $name podrá salir en cuanto se confirme.';
  }

  @override
  String get valEnterEmail => 'Introduce tu correo electrónico';

  @override
  String get valValidEmail => 'Introduce una dirección de correo válida';

  @override
  String get valEnterPassword => 'Introduce tu contraseña';

  @override
  String get valEnterAPassword => 'Introduce una contraseña';

  @override
  String get valPasswordMin8 =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get valUseAtLeast8 => 'Usa al menos 8 caracteres';

  @override
  String get valIncludeLetterNumberSpecial =>
      'Incluye una letra, un número y un carácter especial';

  @override
  String get valEnterNewPassword => 'Introduce una contraseña nueva';

  @override
  String get valConfirmPassword => 'Confirma tu contraseña';

  @override
  String get valPasswordsMismatch => 'Las contraseñas no coinciden';

  @override
  String get valFullCode => 'Introduce el código completo de 6 dígitos';

  @override
  String get valEnterFirstName => 'Introduce tu nombre';

  @override
  String get valEnterLastName => 'Introduce tus apellidos';

  @override
  String get valEnterPhone => 'Introduce tu número de teléfono';

  @override
  String get valPhoneTooShort => 'El número de teléfono parece demasiado corto';

  @override
  String get errInvalidPhoneNumber =>
      'Introduce un número de teléfono válido para el país seleccionado.';

  @override
  String get valAcceptTerms => 'Acepta los términos y condiciones';

  @override
  String get uiTermsAndConditions => 'Términos y condiciones';

  @override
  String get uiPrivacyPolicy => 'Política de privacidad';

  @override
  String get uiIAgreeToThe => 'Acepto los ';

  @override
  String get uiAndHaveReviewedThe => ' y he revisado la ';

  @override
  String uiWillOpenHere(String what) {
    return '$what se abrirá aquí';
  }

  @override
  String get uiNewCodeOnWay => 'Un código nuevo está en camino';

  @override
  String uiResendCodeIn(String timer) {
    return 'Reenviar el código en $timer';
  }

  @override
  String get uiAccountVerified => 'Cuenta verificada correctamente';

  @override
  String get uiCouldNotStartBrowsing =>
      'No se pudo empezar a navegar. Comprueba tu conexión.';

  @override
  String uiAcceptedPayToConfirm(String name) {
    return '$name ha aceptado: paga para confirmar';
  }

  @override
  String uiAcceptedYourRequest(String name) {
    return '$name ha aceptado tu solicitud';
  }

  @override
  String get uiRequestWithdrawnToast => 'Solicitud retirada';

  @override
  String get uiCouldNotWithdrawRequest => 'No se pudo retirar la solicitud';

  @override
  String get uiRequestWithdrawn => 'Solicitud retirada';

  @override
  String get uiRequestSent => 'Solicitud enviada';

  @override
  String get uiRequestSentBang => '¡Solicitud enviada!';

  @override
  String get uiPaymentDue => 'Pago pendiente';

  @override
  String get uiAcceptedPaymentDue => 'Aceptada — pago pendiente';

  @override
  String get uiBookingConfirmedTitle => 'Reserva confirmada';

  @override
  String get uiBookingConfirmedBang => '¡Reserva confirmada!';

  @override
  String uiSlotBackToCalendar(String name) {
    return 'El hueco ha vuelto al calendario de $name';
  }

  @override
  String uiHasYourRequest(String name) {
    return 'Esperando a que $name acepte. No se te cobrará nada hasta entonces.';
  }

  @override
  String uiAcceptedChoosePay(String name) {
    return '$name ha aceptado. Elige cómo pagar — tarjeta, monedero o efectivo — para confirmar la reserva.';
  }

  @override
  String uiAcceptedTaskBooked(String name) {
    return '$name ha aceptado: tu tarea está reservada';
  }

  @override
  String uiMessageName(String name) {
    return 'Escribir a $name';
  }

  @override
  String uiBookingDetailsSentToChat(String name) {
    return 'Los detalles de tu reserva se enviaron a $name en el chat.';
  }

  @override
  String uiNothingMatchesQuery(String query) {
    return 'Nada coincide con «$query»';
  }

  @override
  String uiShowingTaskersNear(String place) {
    return 'Profesionales cerca de $place';
  }

  @override
  String get uiSeeYourTasks => 'ver tus tareas';

  @override
  String get uiMessageYourTaskers => 'escribir a tus profesionales';

  @override
  String get uiUseYourWallet => 'usar tu monedero';

  @override
  String get uiSeeYourProfile => 'ver tu perfil';

  @override
  String get uiFindingTaskersNearYou => 'Buscando profesionales cerca de ti…';

  @override
  String get uiNoTaskersInAreaYet =>
      'Todavía no hay profesionales trabajando en esta zona.';

  @override
  String get uiWelcomeToLatache => 'Bienvenido a Latache';

  @override
  String uiWelcomeBackName(String name) {
    return 'Bienvenido de nuevo, $name';
  }

  @override
  String uiJobsCount(int count) {
    return '$count trabajos';
  }

  @override
  String uiKmAway(String km) {
    return '$km km';
  }

  @override
  String uiTasksDoneCount(int count) {
    return '$count tareas hechas';
  }

  @override
  String uiUpToPhotosPerRequest(int count) {
    return 'Hasta $count fotos por solicitud';
  }

  @override
  String uiShowWhatNeedsDoing(String name, int room) {
    return 'Muestra a $name lo que hay que hacer: hasta $room más.';
  }

  @override
  String get uiWordCamera => 'cámara';

  @override
  String get uiWordPhotos => 'fotos';

  @override
  String get uiChoosePhotos => 'Elegir fotos';

  @override
  String uiCouldNotOpenWhat(String what) {
    return 'Latache no pudo abrir tu $what. Comprueba el permiso en Ajustes.';
  }

  @override
  String get uiCouldNotOpenPhotos =>
      'Latache no pudo abrir tus fotos. Comprueba el permiso en Ajustes.';

  @override
  String get uiSwitchToNormalForDay => 'Cambia a Normal para elegir otro día.';

  @override
  String uiNoPublishedTimes(String name) {
    return '$name aún no ha publicado horarios.';
  }

  @override
  String get uiPickDateToSeeTimes =>
      'Elige una fecha para ver los horarios libres.';

  @override
  String uiTimesShownIn(String zone) {
    return 'Horarios en $zone';
  }

  @override
  String uiTellWhatJobInvolves(String name) {
    return 'Cuéntale a $name en qué consiste el trabajo. Las fotos le ayudan a verlo antes de llegar.';
  }

  @override
  String get uiServiceLocationTitle => 'Lugar del servicio';

  @override
  String get uiTaskDetailsLabel => 'Detalles de la tarea';

  @override
  String get uiSelectDate => 'Fecha disponible';

  @override
  String get uiSelectTime => 'Hora disponible';

  @override
  String get uiChooseAnAddress => 'Elige una dirección';

  @override
  String get uiPhotoDidNotUpload => 'La foto no se subió. Reintentar';

  @override
  String get uiPhotoUploading => 'Subiendo la foto';

  @override
  String get uiPhotoAdded => 'Foto añadida';

  @override
  String get uiRemoveFromSavedTaskers => 'Quitar de profesionales favoritos';

  @override
  String get uiSaveTasker => 'Guardar profesional';

  @override
  String get uiRemovedFromSaved => 'Quitado de tus profesionales favoritos';

  @override
  String uiNameRemovedFromSaved(String name) {
    return '$name quitado de favoritos';
  }

  @override
  String get uiKeepForNextTime => 'El que guardas para la próxima vez';

  @override
  String get uiBookPeopleYouTrust => 'Reserva otra vez con quien confías';

  @override
  String get uiSeeAll => 'Ver todo';

  @override
  String uiSeeAllCount(int total) {
    return 'Ver todo ($total)';
  }

  @override
  String get uiSendRequest => 'Enviar solicitud de reserva';

  @override
  String uiSendRequestWith(String label) {
    return 'Enviar solicitud de reserva · $label';
  }

  @override
  String get uiNoPaymentNow => 'Sin pago ahora. ';

  @override
  String uiOnceAcceptsChoosePay(String name) {
    return 'Cuando $name acepte, eliges tarjeta, monedero o efectivo y pagas para confirmar la reserva.';
  }

  @override
  String get uiYourTaskerLower => 'tu profesional';

  @override
  String get uiYourTasker => 'Tu profesional';

  @override
  String get uiAnyTimeThatDay => 'Cualquier hora ese día';

  @override
  String uiFromTime(String time) {
    return 'Desde las $time';
  }

  @override
  String get uiEarliestStart => 'Inicio más temprano';

  @override
  String get uiLatestFinish => 'Fin más tardío';

  @override
  String get uiTaskCategory => 'Categoría de tarea';

  @override
  String get uiDistanceRadius => 'Radio de distancia';

  @override
  String get uiAllTaskers => 'Todos los profesionales';

  @override
  String get uiAvailableTaskers => 'Profesionales disponibles';

  @override
  String get uiMoreFilters => 'Más filtros';

  @override
  String get uiOnRequest => 'A petición';

  @override
  String get uiWorksIn => 'Trabaja en';

  @override
  String get uiWorkPhotos => 'Fotos de trabajos';

  @override
  String uiUpToPhotosPerMessage(int count) {
    return 'Hasta $count fotos por mensaje';
  }

  @override
  String uiShowTheJob(int room) {
    return 'Muestra el trabajo: hasta $room más.';
  }

  @override
  String uiShowNameTheJob(String name, int room) {
    return 'Muestra el trabajo a $name: hasta $room más.';
  }

  @override
  String get uiOnlineStatus => 'En línea';

  @override
  String uiLastSeen(String time) {
    return 'Visto $time';
  }

  @override
  String uiNotAvailableYet(String what) {
    return '$what aún no está disponible';
  }

  @override
  String get uiNotSent => 'No enviado';

  @override
  String get uiNotSentTapRetry => 'No enviado · Toca para reintentar';

  @override
  String get uiTypeAMessage => 'Escribe un mensaje…';

  @override
  String get uiAddACaption => 'Añade un pie de foto…';

  @override
  String uiRemovePhotoNumber(int index) {
    return 'Quitar la foto $index';
  }

  @override
  String get uiBookingChat => 'Chat de la reserva';

  @override
  String get uiConversationOptions => 'Opciones de conversación';

  @override
  String uiShowWhatWentWrong(int room) {
    return 'Muestra qué salió mal: hasta $room más.';
  }

  @override
  String get uiProblemNotReported =>
      'No se pudo informar del problema. Inténtalo de nuevo.';

  @override
  String uiAtLeastChars(int count) {
    return 'Al menos $count caracteres';
  }

  @override
  String uiProposedResolution(String type) {
    return 'Resolución propuesta: $type';
  }

  @override
  String uiDecisionLabel(String type) {
    return 'Decisión: $type';
  }

  @override
  String uiRefundOf(String amount) {
    return 'Reembolso de $amount';
  }

  @override
  String uiPleaseRespondBy(String time) {
    return 'Responde antes de $time.';
  }

  @override
  String get uiYouAcceptedResolution => 'Aceptaste esta resolución.';

  @override
  String get uiYouDeclinedResolution => 'Rechazaste esta resolución.';

  @override
  String get uiYourRatingOfHandling => 'Tu valoración de cómo se gestionó';

  @override
  String get uiHowDidWeHandle => '¿Cómo lo gestionamos?';

  @override
  String get notifCategoryAll => 'Todo';

  @override
  String get notifCategoryPayments => 'Pagos';

  @override
  String get notifCategorySystem => 'Sistema';

  @override
  String get uiNothingToCatchUp => 'Nada nuevo todavía.';

  @override
  String uiNothingHereUnder(String category) {
    return 'Nada aquí en $category.';
  }

  @override
  String get uiChangeProfilePhoto => 'Cambiar foto de perfil';

  @override
  String get uiSelectDateOfBirth => 'Elige tu fecha de nacimiento';

  @override
  String get uiFullName => 'Nombre completo';

  @override
  String get uiEmailAddress => 'Correo electrónico';

  @override
  String get uiEmailCannotChange =>
      'Tu correo electrónico no se puede cambiar.';

  @override
  String get uiPhoneNumber => 'Número de teléfono';

  @override
  String get uiBio => 'Biografía';

  @override
  String get uiBioHint => 'Cuéntanos un poco sobre ti';

  @override
  String get uiYourFavouriteTaskers => 'Tus profesionales favoritos';

  @override
  String get uiTapHeartToSave =>
      'Toca el corazón de un profesional para guardarlo';

  @override
  String get uiStoreReviewPrompt =>
      'La ventana de valoración de la tienda se abrirá aquí.';

  @override
  String get uiUploadingPhoto => 'Subiendo la foto…';

  @override
  String uiUpToMore(int room) {
    return 'Hasta $room más.';
  }

  @override
  String get uiRequestNotSent =>
      'No se pudo enviar tu solicitud. Inténtalo de nuevo.';

  @override
  String uiAboutYourBooking(String label) {
    return 'Sobre tu reserva: $label';
  }

  @override
  String get uiWhatHappenedHint => 'Qué pasó y qué esperabas.';

  @override
  String get uiSupportWaitingReply => 'Asistencia espera tu respuesta.';

  @override
  String get uiRequestFinished => 'Esta solicitud está terminada.';

  @override
  String uiAgentIsOnIt(String name) {
    return '$name, de asistencia de Latache, se está ocupando.';
  }

  @override
  String get uiAgentWillReplySoon =>
      'Un agente responderá pronto. Recibirás una notificación.';

  @override
  String get uiLatacheSupport => 'Asistencia de Latache';

  @override
  String uiNameSupport(String name) {
    return '$name · Asistencia';
  }

  @override
  String get uiYourRatingOfHelp => 'Tu valoración de esta ayuda';

  @override
  String get uiHowDidSupportDo => '¿Qué tal lo hizo asistencia?';

  @override
  String uiWhatCopied(String what) {
    return '$what copiado';
  }

  @override
  String uiCopyWhat(String what) {
    return 'Copiar $what';
  }

  @override
  String get uiIntoYourWallet => 'A tu monedero';

  @override
  String get uiOutOfYourWallet => 'De tu monedero';

  @override
  String get uiViewAll => 'Ver todo';

  @override
  String get uiPreparingPayment => 'Preparando tu pago…';

  @override
  String get uiConfirmingPayment => 'Confirmando tu pago…';

  @override
  String uiChargingCard(String card) {
    return 'Cobrando a $card…';
  }

  @override
  String get uiUpdatingBalance => 'Actualizando tu saldo…';

  @override
  String get uiSavedCards => 'Tarjetas guardadas';

  @override
  String get uiContinueToCardDetails => 'Continuar a los datos de la tarjeta';

  @override
  String uiPayAmount(String amount) {
    return 'Pagar $amount';
  }

  @override
  String uiAddingToWallet(String amount, String status) {
    return 'Añadiendo $amount a tu monedero. $status';
  }

  @override
  String get uiCardholderName => 'Nombre del titular';

  @override
  String get uiCardDetails => 'Datos de la tarjeta';

  @override
  String get uiYourCards => 'Tus tarjetas';

  @override
  String get disputeCatPoorQuality => 'Trabajo de mala calidad';

  @override
  String get disputeCatMissedAppointment => 'El profesional no se presentó';

  @override
  String get disputeCatOvercharged => 'Me cobraron de más';

  @override
  String get disputeCatUnprofessional => 'Comportamiento poco profesional';

  @override
  String get disputeCatMisbehaved => 'Mala conducta';

  @override
  String get disputeCatSafety => 'Problema de seguridad';

  @override
  String get disputeCatScopeChange => 'El trabajo no fue el acordado';

  @override
  String get disputeCatPayment => 'Problema de pago';

  @override
  String get disputeCatOther => 'Otra cosa';

  @override
  String uiRateName(String name) {
    return 'Valorar a $name';
  }

  @override
  String get uiYourReview => 'Tu reseña';

  @override
  String get uiHowWasTheJob =>
      '¿Cómo fue el trabajo? Tu reseña ayuda a otros a elegir.';

  @override
  String get uiWriteAReview => 'Escribir una reseña';

  @override
  String get uiEditReview => 'Editar la reseña';

  @override
  String uiDisputeLabel(String category) {
    return 'Disputa: $category';
  }

  @override
  String get uiSupportLookingInto =>
      'Asistencia lo está revisando. Toca para seguirlo.';

  @override
  String get uiTapToSeeResolved => 'Toca para ver cómo se resolvió.';

  @override
  String get uiTaskDetailsTitle => 'Detalles de la tarea';

  @override
  String uiSuggestedNewTime(String name) {
    return '$name propuso un horario nuevo';
  }

  @override
  String uiWaitingToAccept(String name) {
    return 'Esperando que $name acepte';
  }

  @override
  String uiNothingChargedNow(String name) {
    return 'No se cobra nada ahora. Cuando $name acepte, eliges cómo pagar: tarjeta, monedero o efectivo. Puedes escribirle mientras esperas.';
  }

  @override
  String uiAcceptedChooseHowToPay(String name) {
    return '$name ha aceptado: elige cómo pagar';
  }

  @override
  String uiEstimateCoversExtra(String duration) {
    return 'La estimación cubre $duration; el tiempo extra se cobra al final.';
  }

  @override
  String uiChooseByOrCancelled(String time) {
    return 'Elige antes de $time o la reserva se cancela y no se te cobra nada.';
  }

  @override
  String uiNameIsBooked(String name) {
    return '$name está reservado';
  }

  @override
  String uiNameFinishedJob(String name) {
    return '$name terminó el trabajo';
  }

  @override
  String get uiCheckAndApprove =>
      'Revisa el trabajo y apruébalo para completar la tarea.';

  @override
  String uiCheckAndApproveBy(String time) {
    return 'Revisa el trabajo y apruébalo. Se aprueba automáticamente el $time si no haces nada.';
  }

  @override
  String get uiYouCancelledBooking => 'Cancelaste esta reserva';

  @override
  String uiNameCancelledBooking(String name) {
    return '$name canceló esta reserva';
  }

  @override
  String get uiCancelledPaymentLate =>
      'Cancelada: el pago no se completó a tiempo';

  @override
  String get uiRequestExpired => 'Esta solicitud ha caducado';

  @override
  String get uiBookingWasCancelled => 'Esta reserva se canceló';

  @override
  String uiNameHasArrived(String name) {
    return '$name ha llegado';
  }

  @override
  String uiNameIsOnTheWay(String name) {
    return '$name está en camino';
  }

  @override
  String get uiLivePositionSoon =>
      'Su posición en directo aparecerá aquí en cuanto llegue.';

  @override
  String uiWaitingArrivalPhoto(String name) {
    return 'Esperando la foto de llegada de $name';
  }

  @override
  String get uiShareStartCode => 'Comparte el código de inicio';

  @override
  String uiPhotographsFrontDoor(String name) {
    return '$name fotografía tu puerta primero. Después podrás crear el código que inicia su cronómetro.';
  }

  @override
  String uiCheckPhotoGiveCode(String name) {
    return 'Comprueba que la foto es tu puerta y dale el código a $name. El cronómetro empieza solo cuando lo introduce.';
  }

  @override
  String uiFrontDoorAt(String time) {
    return 'Puerta · $time';
  }

  @override
  String get uiShowNewStartCode => 'Mostrar un código de inicio nuevo';

  @override
  String get uiGetStartCode => 'Obtener el código de inicio';

  @override
  String uiStartsTimerWhenWork(String name) {
    return '$name inicia el cronómetro cuando empieza el trabajo.';
  }

  @override
  String uiTimerStoppedGiveCode(String name) {
    return 'El cronómetro se ha detenido. Cuando estés conforme, dale a $name el código para completar el trabajo: ahí se hace el cobro final.';
  }

  @override
  String uiFinishedWorkAt(String time) {
    return 'Trabajo terminado · $time';
  }

  @override
  String get uiApproveExtraTime => 'Aprobar el tiempo extra';

  @override
  String uiApproveAndPay(String amount) {
    return 'Aprobar y pagar $amount';
  }

  @override
  String get uiTopUpWallet => 'Recargar el monedero';

  @override
  String get uiAddACard => 'Añadir una tarjeta';

  @override
  String get uiConfirmPayment => 'Confirmar el pago';

  @override
  String get uiRetryPayment => 'Reintentar el pago';

  @override
  String uiPaidThanks(String total) {
    return '$total pagado. Gracias por reservar con Latache.';
  }

  @override
  String uiPayInCash(String name, String total) {
    return 'Paga $total a $name en efectivo.';
  }

  @override
  String uiPaidInCash(String total) {
    return '$total pagado en efectivo.';
  }

  @override
  String uiPaymentProcessing(String total) {
    return 'Tu pago de $total se está procesando.';
  }

  @override
  String get uiBankNeedsConfirm => 'Tu banco necesita que confirmes el pago.';

  @override
  String get uiPaymentDidNotGoThrough => 'El pago no se completó.';

  @override
  String get uiPaymentOnHoldDispute =>
      'El pago está retenido mientras se revisa la disputa.';

  @override
  String uiReasonStillToPay(String reason, String total) {
    return '$reason. Quedan $total por pagar.';
  }

  @override
  String uiWalletDoesNotCover(String total) {
    return 'Tu monedero no cubre $total. Recárgalo para terminar de pagar.';
  }

  @override
  String uiNoCardSaved(String total) {
    return 'No hay ninguna tarjeta guardada para cobrar $total. Añade una para terminar de pagar.';
  }

  @override
  String get uiRefunded => 'Reembolsado.';

  @override
  String get uiPartlyRefunded => 'Parcialmente reembolsado.';

  @override
  String get uiFinalChargePreparing => 'Se está preparando el cobro final.';

  @override
  String uiRequestSentTo(String name) {
    return 'Solicitud enviada a $name';
  }

  @override
  String uiAcceptedPaymentDueName(String name) {
    return '$name ha aceptado: pago pendiente';
  }

  @override
  String uiNameIsWorking(String name) {
    return '$name está trabajando';
  }

  @override
  String get uiReadyForApproval => 'Listo para tu aprobación';

  @override
  String get uiJobCompleteShort => 'Trabajo completado';

  @override
  String get uiUnderReviewShort => 'En revisión';

  @override
  String uiCallName(String name) {
    return 'Llamar a $name';
  }

  @override
  String get uiPaidWord => 'Pagado';

  @override
  String get uiActionNeeded => 'Acción necesaria';

  @override
  String get uiPendingWord => 'Pendiente';

  @override
  String get uiTax => 'Impuesto';

  @override
  String get uiTaxIncluded => 'Impuesto (incluido)';

  @override
  String get uiTotalCharged => 'Total cobrado';

  @override
  String get uiEstimatedTotal => 'Total estimado';

  @override
  String get uiPaidInCashToTasker => 'Pagado en efectivo a tu profesional';

  @override
  String get uiChoosePayOnAccept =>
      'Eliges cómo pagar cuando el profesional acepte';

  @override
  String uiMinutesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String uiHoursWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String uiOverAuthorisedApproving(
    String extra,
    String authorised,
    String charge,
  ) {
    return '$extra más de los $authorised que autorizaste. Aprobar cobra $charge.';
  }

  @override
  String uiOverAuthorised(String over) {
    return '$over más del tiempo que autorizaste.';
  }

  @override
  String uiOverAuthorisedAbout(String over, String cost) {
    return '$over más del tiempo que autorizaste: unos $cost adicionales, más comisiones e impuestos.';
  }

  @override
  String uiNeedsMoreTime(String name, String duration) {
    return '$name necesita $duration más';
  }

  @override
  String get uiApprovingAddsTime =>
      'Aprobar añade ese tiempo a lo que se te cobrará al final.';

  @override
  String uiApprovingAboutCost(String cost) {
    return 'Son unos $cost más, añadidos a tu factura final. Se te cobra el tiempo realmente trabajado.';
  }

  @override
  String uiLetsKeepWorking(String name) {
    return 'Permite que $name siga trabajando más allá del tiempo reservado. No se cobra nada ahora: solo pagas el tiempo realmente trabajado.';
  }

  @override
  String uiRatePerHour(String rate) {
    return 'Tarifa: $rate/h';
  }

  @override
  String uiAddMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count minutos',
      one: 'Añadir 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get uiReasonPlansChanged => 'Mis planes cambiaron';

  @override
  String get uiReasonWrongTime => 'Reservé la hora equivocada';

  @override
  String get uiReasonFoundSomeoneElse => 'Encontré a otra persona';

  @override
  String get uiReasonNoLongerNeeded => 'Ya no necesito el trabajo';

  @override
  String get uiWithdrawThisRequestQ => '¿Retirar esta solicitud?';

  @override
  String get uiCancelThisBookingQ => '¿Cancelar esta reserva?';

  @override
  String uiToldStraightAway(String name) {
    return 'Se avisa a $name de inmediato y el hueco vuelve a su calendario.';
  }

  @override
  String get uiCancelBooking => 'Cancelar la reserva';

  @override
  String get uiKeepRequest => 'Mantener la solicitud';

  @override
  String get uiKeepBooking => 'Mantener la reserva';

  @override
  String uiCouldNotLoadCalendar(String name) {
    return 'No se pudo cargar el calendario de $name';
  }

  @override
  String uiPickAnotherSlot(String name) {
    return 'Elige otro hueco libre. $name confirma el nuevo horario antes de reservarlo.';
  }

  @override
  String uiStarsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrellas',
      one: '1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get uiRatingPoor => 'Malo';

  @override
  String get uiRatingCouldBeBetter => 'Podría ser mejor';

  @override
  String get uiRatingGood => 'Bien';

  @override
  String get uiRatingGreat => 'Muy bien';

  @override
  String get uiRatingExcellent => 'Excelente';

  @override
  String uiHowDidNameDo(String name) {
    return '¿Qué tal lo hizo $name?';
  }

  @override
  String get uiSubmitReview => 'Enviar la reseña';

  @override
  String get uiUpdateReview => 'Actualizar la reseña';

  @override
  String get uiStepRequested => 'Solicitado';

  @override
  String get uiStepAccepted => 'Aceptado';

  @override
  String get uiStepOnTheWay => 'En camino';

  @override
  String get uiStepArrived => 'Ha llegado';

  @override
  String get uiStepWorking => 'Trabajando';

  @override
  String get uiStepDone => 'Hecho';

  @override
  String uiPastAuthorised(String authorised) {
    return 'Ha superado los $authorised que autorizaste. El tiempo extra necesita tu aprobación antes de cobrarse.';
  }

  @override
  String uiMinutesAuthorised(String authorised) {
    return '$authorised autorizados';
  }

  @override
  String get uiTimerRunning => 'En marcha';

  @override
  String get uiTimerPaused => 'En pausa';

  @override
  String get uiTimerStoppedWord => 'Detenido';

  @override
  String get uiTimerNotStarted => 'Sin empezar';

  @override
  String get uiCodeExpired => 'Este código ha caducado';

  @override
  String uiReadCodeTo(String name) {
    return 'Lee este código a $name';
  }

  @override
  String uiExpiresIn(String time) {
    return 'Caduca en $time';
  }

  @override
  String get uiConfirmPayInCash => 'Confirmar: pagar en efectivo';

  @override
  String get uiPayNow => 'Pagar ahora';

  @override
  String get uiLatacheWallet => 'Monedero Latache';

  @override
  String get uiCashWord => 'Efectivo';

  @override
  String get uiPayTaskerInPerson =>
      'Paga a tu profesional en persona cuando acabe el trabajo';

  @override
  String uiBookNameAgain(String name) {
    return 'Reservar a $name otra vez';
  }

  @override
  String get uiOneJobBooked => 'El único trabajo que has reservado con él';

  @override
  String get uiEveryJobBooked => 'Todos los trabajos que has reservado con él';

  @override
  String get uiBookATasker => 'reservar un profesional';

  @override
  String uiHiredOnceLast(String date) {
    return 'Contratado una vez · la última el $date';
  }

  @override
  String uiHiredTimesLast(int times, String date) {
    return 'Contratado $times veces · la última el $date';
  }

  @override
  String uiEditingBookingHere(String service, String name) {
    return 'La edición de la reserva de $service con $name se hará aquí.';
  }

  @override
  String uiTrackName(String name) {
    return 'Seguir a $name';
  }

  @override
  String uiTrackingOpensOnAccept(String name) {
    return 'El seguimiento se abre cuando $name acepte.';
  }

  @override
  String chatLockedNoBooking(String name) {
    return 'Podrás escribir a $name mientras tengáis una reserva activa.';
  }

  @override
  String chatLockedPending(String name) {
    return 'Los mensajes se abren cuando $name acepte y la reserva esté confirmada.';
  }

  @override
  String chatLockedEnded(String name) {
    return 'Esta reserva ha terminado. Podrás escribir a $name en tu próxima reserva.';
  }

  @override
  String uiChatTrackingOpenOnAccept(String name) {
    return 'Los mensajes y el seguimiento se abren cuando $name acepte.';
  }

  @override
  String uiUpcomingTasksPosition(int index, int total) {
    return 'Tareas próximas, $index de $total';
  }

  @override
  String uiWithName(String name) {
    return 'Con $name';
  }

  @override
  String uiCompletedOnDate(String date) {
    return 'Completado el $date';
  }

  @override
  String uiRatePerHourShortValue(String rate) {
    return '$rate/h';
  }

  @override
  String get uiMute => 'Silenciar';

  @override
  String get uiUnmute => 'Activar el sonido';

  @override
  String get uiCameraOn => 'Cámara';

  @override
  String get uiCameraOff => 'Cámara apagada';

  @override
  String get uiEndCall => 'Finalizar';

  @override
  String uiNameAccepts(String name) {
    return '$name acepta';
  }

  @override
  String get uiTrailToday => 'Esto es lo que pasa en tu día hoy';

  @override
  String get uiAbout => 'Acerca de';

  @override
  String get uiSkills => 'Habilidades';

  @override
  String get uiAvailability => 'Disponibilidad';

  @override
  String get uiRatings => 'Valoraciones';

  @override
  String get uiEnterSixDigitCode => 'INTRODUCE EL CÓDIGO DE 6 DÍGITOS';

  @override
  String get uiNewPasswordLabel => 'CONTRASEÑA NUEVA';

  @override
  String get uiGroupNew => 'Nuevo';

  @override
  String get uiGroupEarlier => 'Anteriores';

  @override
  String uiDurationBooked(String duration) {
    return '$duration reservadas';
  }

  @override
  String uiMinAdded(int minutes) {
    return '(+$minutes min añadidos)';
  }

  @override
  String get errConnectionDropped => 'Se perdió la conexión';

  @override
  String get errCallsNeedConnection =>
      'Las llamadas necesitan conexión activa. Comprueba tu internet e inténtalo de nuevo.';

  @override
  String get errCallNotStarted => 'No se pudo iniciar la llamada.';

  @override
  String get errAllowCameraMic =>
      'Permite el acceso a la cámara y el micrófono para Latache en Ajustes para hacer videollamadas.';

  @override
  String get errAllowMic =>
      'Permite el acceso al micrófono para Latache en Ajustes para hacer llamadas.';

  @override
  String get errCallEnded => 'Esta llamada ha terminado.';

  @override
  String get errCallNotConnect => 'La llamada no se pudo conectar.';

  @override
  String get errPhotoNotUploaded => 'Una foto no se pudo subir';

  @override
  String get errCouldNotLoadTimes =>
      'No se pudieron cargar los horarios disponibles';

  @override
  String get errChooseLocationFirst =>
      'Elige primero dónde necesitas al profesional';

  @override
  String get errPickDateTimeFirst => 'Elige primero una fecha y una hora';

  @override
  String get errPhotoDidNotUploadRetry =>
      'Una foto no se subió: tócala para reintentar o quítala';

  @override
  String get errCouldNotPrice =>
      'No pudimos calcular el precio de esta reserva. Inténtalo de nuevo.';

  @override
  String get errCouldNotRefreshPrice => 'No se pudo actualizar el precio';

  @override
  String get errCouldNotSendRequest => 'No se pudo enviar tu solicitud';

  @override
  String get uiSetYourLocation => 'Define tu ubicación';

  @override
  String get errCouldNotLoadCategories =>
      'No se pudieron cargar las categorías de servicios';

  @override
  String get errCouldNotLoadTaskersNearby =>
      'No se pudieron cargar los profesionales cerca de ti';

  @override
  String get errCouldNotLoadMoreTaskers =>
      'No se pudieron cargar más profesionales';

  @override
  String get errCouldNotRefreshSaved =>
      'No se pudieron actualizar tus profesionales favoritos';

  @override
  String get errCouldNotLoadMoreSaved =>
      'No se pudieron cargar más profesionales favoritos';

  @override
  String get errCouldNotSaveTasker => 'No se pudo guardar este profesional';

  @override
  String get errCouldNotRemoveTasker => 'No se pudo quitar este profesional';

  @override
  String get errCouldNotLoadTasker => 'No se pudo cargar este profesional';

  @override
  String get errCouldNotLoadReviews => 'No se pudieron cargar las reseñas';

  @override
  String get errAddressSearchNotConfigured =>
      'La búsqueda de direcciones no está configurada en esta versión';

  @override
  String get errCouldNotSearchAddress => 'No se pudo buscar esa dirección';

  @override
  String get errCouldNotOpenAddress => 'No se pudo abrir esa dirección';

  @override
  String get errCouldNotReadLocation => 'No se pudo leer tu ubicación actual';

  @override
  String get errCouldNotLoadMessages => 'No se pudieron cargar tus mensajes';

  @override
  String get errCouldNotLoadMoreMessages =>
      'No se pudieron cargar más mensajes';

  @override
  String get errCouldNotLoadConversation =>
      'No se pudo cargar esta conversación';

  @override
  String get errCouldNotLoadOlderMessages =>
      'No se pudieron cargar los mensajes anteriores';

  @override
  String get errCouldNotSendMessage => 'No se pudo enviar ese mensaje';

  @override
  String errCouldNotSendPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron enviar esas fotos',
      one: 'No se pudo enviar esa foto',
    );
    return '$_temp0';
  }

  @override
  String get okResetCodeOnWay =>
      'Si existe una cuenta válida, el código de restablecimiento está en camino.';

  @override
  String get okPasswordReset =>
      'Tu contraseña se ha restablecido. Inicia sesión.';

  @override
  String get errNoSession =>
      'El servidor no devolvió una sesión. Inténtalo de nuevo.';

  @override
  String get okAccountCreated => 'Cuenta creada correctamente';

  @override
  String get errDisputeNotLoaded => 'No se pudo cargar esta disputa.';

  @override
  String get errCouldNotSendComment => 'No se pudo enviar tu comentario';

  @override
  String get errCouldNotWithdrawDispute => 'No se pudo retirar la disputa';

  @override
  String get errCouldNotSendAnswer => 'No se pudo enviar tu respuesta';

  @override
  String get errCouldNotSendAppeal => 'No se pudo enviar la apelación';

  @override
  String get errCouldNotAddPhotos => 'No se pudieron añadir tus fotos';

  @override
  String get errCouldNotSaveRating => 'No se pudo guardar tu valoración';

  @override
  String get okThanksForFeedback => 'Gracias por tus comentarios';

  @override
  String get errNameEmpty => 'Tu nombre no puede estar vacío';

  @override
  String get errCouldNotSaveProfile => 'No se pudo guardar tu perfil';

  @override
  String get okProfilePhotoUpdated => 'Foto de perfil actualizada';

  @override
  String get errCouldNotUpdatePhoto => 'No se pudo actualizar tu foto';

  @override
  String get errCouldNotLoadAddresses =>
      'No se pudieron cargar tus direcciones guardadas';

  @override
  String get errCouldNotSetDefaultAddress =>
      'No se pudo establecer como tu dirección predeterminada';

  @override
  String get errNoAddressToSave => 'Ese lugar no tiene dirección que guardar';

  @override
  String get errCouldNotSaveAddress => 'No se pudo guardar esa dirección';

  @override
  String get errCouldNotRenameAddress => 'No se pudo renombrar esa dirección';

  @override
  String get errCouldNotRemoveAddress => 'No se pudo eliminar esa dirección';

  @override
  String get errCouldNotLoadNotifications =>
      'No se pudieron cargar tus notificaciones';

  @override
  String get errCouldNotLoadMoreNotifications =>
      'No se pudieron cargar más notificaciones';

  @override
  String get errCouldNotMarkRead => 'No se pudo marcar como leído';

  @override
  String get errCouldNotMarkAllRead =>
      'No se pudieron marcar todas como leídas';

  @override
  String get errCouldNotSignOut => 'No se pudo cerrar tu sesión';

  @override
  String get errRequestNotLoaded => 'No se pudo cargar esta solicitud.';

  @override
  String get errMessageNotSent => 'Tu mensaje no se envió';

  @override
  String get errCouldNotCloseRequest => 'No se pudo cerrar esta solicitud';

  @override
  String get errCouldNotReopenRequest => 'No se pudo reabrir esta solicitud';

  @override
  String get errSupportRequestsNotLoaded =>
      'No se pudieron cargar tus solicitudes de asistencia.';

  @override
  String get errCouldNotLoadWallet => 'No se pudo cargar tu monedero';

  @override
  String get errCouldNotLoadTransactions =>
      'No se pudieron cargar tus transacciones';

  @override
  String get errEnterAmount => 'Introduce un importe para añadir';

  @override
  String get errCouldNotAddFunds => 'No se pudieron añadir fondos';

  @override
  String get errCouldNotChangePrimaryCard =>
      'No se pudo cambiar tu tarjeta principal';

  @override
  String get errCouldNotRemoveCard => 'No se pudo eliminar esa tarjeta';

  @override
  String get errFillCardDetails => 'Rellena primero los datos de la tarjeta';

  @override
  String get errCouldNotSaveCard => 'No se pudo guardar esa tarjeta';

  @override
  String get errTaskNotLoaded => 'No se pudo cargar esta tarea.';

  @override
  String get errWalletBalanceTooLow =>
      'El saldo de tu monedero es insuficiente para esta reserva. Recárgalo o elige otra forma de pago.';

  @override
  String get errPaymentNotCompleted => 'No se pudo completar el pago';

  @override
  String get errCouldNotCreateStartCode =>
      'No se pudo crear un código de inicio';

  @override
  String get errCouldNotCreateCompletionCode =>
      'No se pudo crear un código de finalización';

  @override
  String get errCouldNotApproveTask => 'No se pudo aprobar la tarea';

  @override
  String get okTaskApproved => 'Tarea aprobada: ¡gracias!';

  @override
  String get errCouldNotAddTime => 'No se pudo añadir tiempo';

  @override
  String get errCouldNotAnswerRequest => 'No se pudo responder a la solicitud';

  @override
  String get okExtraTimeDeclined => 'Tiempo extra rechazado';

  @override
  String get errCouldNotApproveExtraTime =>
      'No se pudo aprobar el tiempo extra';

  @override
  String get okExtraTimeApproved => 'Tiempo extra aprobado';

  @override
  String get errPaymentNotRetried => 'No se pudo reintentar el pago';

  @override
  String get errCouldNotCancelBooking => 'No se pudo cancelar esta reserva';

  @override
  String get errCouldNotMoveBooking => 'No se pudo mover esta reserva';

  @override
  String get okNewTimeSent => 'Nuevo horario enviado para confirmación';

  @override
  String get errCouldNotAnswerProposal => 'No se pudo responder a la propuesta';

  @override
  String get okNewTimeAccepted => 'Nuevo horario aceptado';

  @override
  String get errCouldNotSaveReview => 'No se pudo guardar tu reseña';

  @override
  String get okThanksForReview => 'Gracias por tu reseña';

  @override
  String get errCouldNotLoadTasks => 'No se pudieron cargar tus tareas';

  @override
  String get errCouldNotLoadMoreTasks => 'No se pudieron cargar más tareas';

  @override
  String get errReminderCooldown =>
      'Ya enviaste un recordatorio hace poco. Inténtalo de nuevo en un rato.';

  @override
  String get errCouldNotSendReminder => 'No se pudo enviar el recordatorio';

  @override
  String okReminderSentTo(String name) {
    return 'Recordatorio enviado a $name';
  }

  @override
  String get errCouldNotUpdateReview => 'No se pudo actualizar tu reseña';

  @override
  String get errCouldNotVerifyAccount =>
      'No pudimos verificar tu cuenta. Inténtalo de nuevo.';

  @override
  String get errCouldNotResendCode =>
      'No pudimos enviar un código nuevo. Inténtalo de nuevo.';

  @override
  String get errTooManyAttempts =>
      'Demasiados intentos. Espera un minuto e inténtalo de nuevo.';

  @override
  String get errUnexpectedResponse => 'Respuesta inesperada del servidor.';

  @override
  String get errResetCodeNotSent =>
      'No pudimos enviar el código de restablecimiento. Inténtalo de nuevo.';

  @override
  String get errPasswordNotReset =>
      'No pudimos restablecer tu contraseña. Inténtalo de nuevo.';

  @override
  String get errTurnOnLocation =>
      'Activa los servicios de ubicación para usar tu ubicación actual';

  @override
  String get errLocationDenied => 'Se denegó el permiso de ubicación';

  @override
  String get errLocationBlocked =>
      'La ubicación está bloqueada para Latache. Actívala en Ajustes para continuar.';

  @override
  String get errEnterAmountDot => 'Introduce un importe para añadir.';

  @override
  String get errGuestSessionFailed =>
      'No se pudo iniciar una sesión de invitado.';

  @override
  String get errPaymentNotCompletedDot => 'No se pudo completar el pago.';

  @override
  String get errCardDeclinedTryAnotherOrAdd =>
      'Tu tarjeta fue rechazada. Prueba otra tarjeta o añade una nueva.';

  @override
  String get errCardDeclinedTryAnother =>
      'Tu tarjeta fue rechazada. Prueba otra tarjeta.';

  @override
  String get errCardNotSaved => 'No se pudo guardar la tarjeta.';

  @override
  String get errBookingNotFound => 'No se encontró esa reserva.';

  @override
  String get errCouldNotStartAddingCard =>
      'No pudimos empezar a añadir una tarjeta. Inténtalo de nuevo.';

  @override
  String get errPickDateTimeToPrice =>
      'Elige una fecha y una hora antes de que podamos calcular el precio de esta reserva.';

  @override
  String get errCouldNotPriceTrySlot =>
      'No pudimos calcular el precio de esta reserva. Prueba otro horario.';

  @override
  String get errPickDateTimeToSend =>
      'Elige una fecha y una hora antes de enviar esta solicitud.';

  @override
  String get errBookingNotCreated =>
      'La reserva no se creó. Inténtalo de nuevo.';

  @override
  String get errCouldNotCreateAccount =>
      'No pudimos crear tu cuenta. Inténtalo de nuevo.';

  @override
  String get errCouldNotLoadAccount => 'No pudimos cargar tu cuenta.';

  @override
  String get errNothingToSave => 'Nada que guardar.';

  @override
  String get errCouldNotSaveProfileDot => 'No pudimos guardar tu perfil.';

  @override
  String get errCouldNotSignIn =>
      'No pudimos iniciar tu sesión. Inténtalo de nuevo.';

  @override
  String get errAddressNeedsStreet => 'Una dirección necesita una calle.';

  @override
  String get errWriteSomething => 'Escribe algo para enviar.';

  @override
  String get errFileEmpty => 'Ese archivo está vacío.';

  @override
  String get errPhotoTooLarge =>
      'Esa foto es demasiado grande. Prueba con una más pequeña.';

  @override
  String get errFileTypeUnsupported =>
      'Ese tipo de archivo no es compatible. Prueba con un JPG o PNG.';

  @override
  String get errPhotoNotUploadedDot => 'No se pudo subir la foto.';

  @override
  String get errSomethingWentWrong => 'Algo ha ido mal';

  @override
  String get errSomethingWentWrongTryAgain =>
      'Algo ha ido mal. Inténtalo de nuevo.';

  @override
  String get errServerTookTooLong =>
      'El servidor tardó demasiado en responder. Inténtalo de nuevo.';

  @override
  String get errNoInternet =>
      'Sin conexión a internet. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get errNoDataFetched => 'No se recibieron datos del servidor.';

  @override
  String get errSocketConnecting =>
      'Error al conectar con el servidor. Comprueba tu conexión.';

  @override
  String get errServerTimeout => 'El servidor tardó demasiado en responder';

  @override
  String uiSignInTo(String reason) {
    return 'Inicia sesión para $reason';
  }

  @override
  String get uiRingChannelDescription => 'Suena cuando tu profesional te llama';

  @override
  String get uiProfilePhoto => 'Foto de perfil';

  @override
  String get uiTaskersSeeItOnBookings =>
      'Los profesionales la ven en tus reservas y mensajes.';

  @override
  String get uiChooseFromLibrary => 'Elegir de la galería';

  @override
  String get privacyTitle => 'Mantén tu cuenta segura';

  @override
  String get privacySubtitle =>
      'Cambia tu contraseña y mira dónde has iniciado sesión.';

  @override
  String get privacyPasswordGroup => 'Contraseña';

  @override
  String get privacyDevicesGroup => 'Dónde has iniciado sesión';

  @override
  String get privacyCurrentPassword => 'Contraseña actual';

  @override
  String get privacyChangePassword => 'Cambiar contraseña';

  @override
  String get privacySignedOutNote =>
      'Por tu seguridad, se cerrará tu sesión en todos los dispositivos tras el cambio.';

  @override
  String get privacyUnknownDevice => 'Dispositivo desconocido';

  @override
  String privacyLastActive(String when) {
    return 'Última actividad $when';
  }

  @override
  String get privacySignOutDevice => 'Cerrar sesión';

  @override
  String get privacySignOutDeviceQ => '¿Cerrar la sesión de este dispositivo?';

  @override
  String get privacySignOutDeviceBody =>
      'Necesitará la contraseña para volver a entrar. Si es el dispositivo que usas ahora, también se cerrará tu sesión aquí.';

  @override
  String get privacySignOutAll => 'Cerrar sesión en todos los dispositivos';

  @override
  String get privacySignOutAllQ => '¿Cerrar sesión en todas partes?';

  @override
  String get privacySignOutAllBody =>
      'Se cerrará la sesión en todos los dispositivos, incluido este, y necesitarán tu contraseña para volver a entrar.';

  @override
  String get okPasswordChanged =>
      'Contraseña cambiada. Inicia sesión de nuevo.';

  @override
  String get okDeviceSignedOut => 'Sesión del dispositivo cerrada';

  @override
  String get errCouldNotLoadSessions =>
      'No se pudieron cargar tus dispositivos';

  @override
  String get errCouldNotSignOutDevice =>
      'No se pudo cerrar la sesión de ese dispositivo';

  @override
  String get errCouldNotSignOutAll =>
      'No se pudo cerrar la sesión en todos los dispositivos';

  @override
  String get errCurrentPasswordWrong => 'Tu contraseña actual no es correcta';

  @override
  String get errCouldNotChangePassword => 'No se pudo cambiar tu contraseña';

  @override
  String get errSamePassword => 'Elige una contraseña distinta de la actual';

  @override
  String get rateAppUnavailable =>
      'Podrás valorar la app cuando Latache esté en la tienda. ¡Gracias por querer hacerlo!';

  @override
  String get rateAppCouldNotOpen => 'No se pudo abrir la tienda';

  @override
  String get paymentHistoryTitle => 'Historial de pagos';

  @override
  String get paymentHistoryEmpty => 'Aún no hay pagos.';

  @override
  String get paymentHistoryLoadMore => 'Ver más';

  @override
  String get paymentStatusProcessing => 'Procesando';

  @override
  String get errCouldNotLoadPaymentHistory =>
      'No se pudo cargar tu historial de pagos';

  @override
  String get callHistoryTitle => 'Llamadas';

  @override
  String get callOutgoingVoice => 'Llamada de voz saliente';

  @override
  String get callOutgoingVideo => 'Videollamada saliente';

  @override
  String get referralTitle => 'Invita a tus amigos';

  @override
  String get referralRowSubtitle => 'Comparte tu código y gana recompensas';

  @override
  String get referralHeroTitle => 'Da un descuento, recibe una recompensa';

  @override
  String referralFriendGets(String percent) {
    return 'Tus amigos tienen un $percent % de descuento en su primera reserva.';
  }

  @override
  String referralYouGet(String bonus, String minimum) {
    return 'Ganas $bonus cuando se complete su primera reserva pagada de al menos $minimum.';
  }

  @override
  String get referralYourCode => 'Tu código';

  @override
  String get referralCopy => 'Copiar';

  @override
  String get referralCopied => 'Código copiado';

  @override
  String get referralShare => 'Compartir';

  @override
  String referralShareText(String code) {
    return 'Únete a mí en Latache y consigue un descuento en tu primera reserva. Usa mi código $code al registrarte.';
  }

  @override
  String get referralStatInvited => 'Invitados';

  @override
  String get referralStatJoined => 'Registrados';

  @override
  String get referralStatEarned => 'Ganado';

  @override
  String get referralHaveCode => '¿Tienes el código de un amigo?';

  @override
  String get referralHaveCodeBody =>
      'Introdúcelo antes de tu primera reserva pagada para obtener tu descuento. Solo puedes usar uno.';

  @override
  String get referralCodeHint => 'Introduce el código';

  @override
  String get referralApply => 'Aplicar código';

  @override
  String referralInvitedBy(String name) {
    return 'Te invitó $name.';
  }

  @override
  String get referralInvitedByFriend => 'Te invitó un amigo.';

  @override
  String get referralInvitesGroup => 'Amigos que invitaste';

  @override
  String get referralRewardsGroup => 'Recompensas';

  @override
  String get referralLeaderboardGroup => 'Quienes más invitan';

  @override
  String get referralNoInvites =>
      'Nadie ha usado tu código todavía. Compártelo para empezar.';

  @override
  String get referralDisabled =>
      'El programa de referidos no está activo ahora mismo. Vuelve pronto.';

  @override
  String get referralFriend => 'Un amigo';

  @override
  String get referralYou => 'Tú';

  @override
  String referralReferralsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitaciones logradas',
      one: '1 invitación lograda',
    );
    return '$_temp0';
  }

  @override
  String referralClearsOn(String date) {
    return 'Disponible el $date';
  }

  @override
  String get referralStatusClaimed => 'Registrado';

  @override
  String get referralStatusQualified => 'Reservó';

  @override
  String get referralStatusRewarded => 'Recompensado';

  @override
  String get referralStatusExpired => 'Caducado';

  @override
  String get referralStatusRevoked => 'Cancelado';

  @override
  String get referralRewardPending => 'Pendiente';

  @override
  String get referralRewardSettled => 'Pagada';

  @override
  String get referralRewardReversed => 'Revertida';

  @override
  String get referralRewardCancelled => 'Cancelada';

  @override
  String get referralRewardCredit => 'Recompensa por referido';

  @override
  String get referralRewardDiscount => 'Descuento por referido';

  @override
  String get errCouldNotLoadReferrals => 'No se pudieron cargar tus referidos';

  @override
  String get errReferralCodeShort => 'Ese código es demasiado corto';

  @override
  String get errReferralCodeNotFound => 'No encontramos ese código';

  @override
  String get errCouldNotClaimReferral => 'No se pudo usar ese código';

  @override
  String get okReferralClaimed => 'Código aplicado';

  @override
  String get customTimeAsk => '¿Necesitas otra hora? Pídela';

  @override
  String get customTimeCantFind => '¿No encuentras una hora que funcione?';

  @override
  String get customTimeRequest => 'Solicitar una hora personalizada';

  @override
  String customTimeRequested(String time) {
    return '$time solicitada';
  }

  @override
  String customTimeNeedsAccept(String name) {
    return 'Esa hora no está en el calendario de $name, así que tendrá que aceptarla.';
  }

  @override
  String get customTimeChange => 'Cambiar';

  @override
  String get errPickFutureTime => 'Elige una hora que no haya pasado ya';

  @override
  String get txStatusCompleted => 'Completada';

  @override
  String get txStatusPending => 'Pendiente';

  @override
  String get txStatusFailed => 'Fallida';

  @override
  String get txKindTopUp => 'Recarga del monedero';

  @override
  String get txKindBookingPayment => 'Pago de reserva';

  @override
  String get txKindRefund => 'Reembolso';

  @override
  String get txKindWithdrawal => 'Retirada';

  @override
  String get txKindTip => 'Propina';

  @override
  String get txKindMoneyIn => 'Entrada de dinero';

  @override
  String get txKindMoneyOut => 'Salida de dinero';

  @override
  String get txKindOther => 'Transacción';

  @override
  String get disputeResFullRefund => 'Reembolso total';

  @override
  String get disputeResPartialRefund => 'Reembolso parcial';

  @override
  String get disputeResNoRefund => 'Sin reembolso';

  @override
  String get disputeResWarning => 'Aviso emitido';

  @override
  String get disputeStatusOpen => 'Abierta';

  @override
  String get disputeStatusUnderReview => 'En revisión';

  @override
  String get disputeStatusEscalated => 'Escalada';

  @override
  String get disputeStatusResolved => 'Resuelta';

  @override
  String get disputeStatusClosed => 'Cerrada';

  @override
  String get disputeStatusWithdrawn => 'Retirada';

  @override
  String get supportCatBooking => 'Una reserva';

  @override
  String get supportCatPayment => 'Pagos y monedero';

  @override
  String get supportCatAccount => 'Mi cuenta';

  @override
  String get supportCatProfile => 'Mi perfil';

  @override
  String get supportCatTechnical => 'La app no funciona';

  @override
  String get supportCatOther => 'Otra cosa';

  @override
  String get supportStatusOpen => 'Abierta';

  @override
  String get supportStatusWaiting => 'Necesita tu respuesta';

  @override
  String get supportStatusInProgress => 'En curso';

  @override
  String get supportStatusEscalated => 'Escalada';

  @override
  String get supportStatusResolved => 'Resuelta';

  @override
  String get supportStatusClosed => 'Cerrada';

  @override
  String get sortNearest => 'Más cercano';

  @override
  String get sortLowestPrice => 'Precio más bajo';

  @override
  String get sortHighestPrice => 'Precio más alto';

  @override
  String get sortTopRated => 'Mejor valorados';

  @override
  String get sortMostBooked => 'Más reservados';

  @override
  String get filterEliteOnly => 'Solo élite';

  @override
  String get uiSavedMethod => 'Método guardado';

  @override
  String get uiDefaultMethod => 'Método predeterminado';

  @override
  String uiMemberSince(String date) {
    return 'Miembro desde $date';
  }

  @override
  String get reminderBadgeAwaiting => 'Esperando confirmación';

  @override
  String get reminderBadgeNext => 'Recordatorio de la próxima tarea';

  @override
  String get reminderBadgeOnTheWay => 'En camino';

  @override
  String get reminderBadgeArrived => 'Profesional ha llegado';

  @override
  String get reminderBadgeReadyForReview => 'Listo para revisar';

  @override
  String get reminderBadgeInProgress => 'Tarea en curso';

  @override
  String reminderOnTheJob(String name) {
    return '$name está trabajando';
  }

  @override
  String reminderArrivingSoon(String name) {
    return '¡$name llega pronto!';
  }

  @override
  String reminderComingTomorrow(String name) {
    return '$name viene mañana';
  }

  @override
  String reminderConfirmed(String name) {
    return '$name está confirmado';
  }

  @override
  String reminderBodyAwaiting(
    String service,
    String when,
    String time,
    String name,
  ) {
    return 'Tu solicitud de ${service}para $when a las $time se ha enviado. Te avisaremos en cuanto $name acepte.';
  }

  @override
  String reminderBodyEnRoute(String service, String time) {
    return 'Síguelo en directo en el mapa para tu tarea de ${service}a las $time.';
  }

  @override
  String get reminderBodyArrived =>
      'Abre la tarea para comprobar su llegada y compartir el código de inicio.';

  @override
  String reminderBodyAwaitingApproval(String service) {
    return 'Revisa la tarea de ${service}terminada y apruébala para completarla.';
  }

  @override
  String reminderBodyInProgress(String service, String time) {
    return 'Tu tarea de ${service}empezó a las $time.';
  }

  @override
  String reminderBodyConfirmed(String service, String when, String time) {
    return 'Tu tarea de ${service}está programada para $when a las $time.';
  }

  @override
  String get uiToday => 'hoy';

  @override
  String get uiTomorrow => 'mañana';

  @override
  String get callIncomingVideo => 'Videollamada entrante';

  @override
  String get callIncomingVoice => 'Llamada de voz entrante';

  @override
  String get callRinging => 'Llamando…';

  @override
  String get callConnected => 'Conectado';

  @override
  String get callConnecting => 'Conectando…';

  @override
  String get callNoAnswer => 'Sin respuesta';

  @override
  String get okCallDeclined => 'Llamada rechazada';

  @override
  String get okMissedCall => 'Llamada perdida';

  @override
  String get okCallCancelled => 'Llamada cancelada';

  @override
  String get okCallEnded => 'Llamada finalizada';

  @override
  String get errCallFailed => 'Llamada fallida';

  @override
  String errCallNeedsBooking(String name) {
    return 'Podrás llamar a $name cuando tengas una reserva con él.';
  }

  @override
  String get errCallsUnavailableNow =>
      'Las llamadas no están disponibles ahora mismo.';

  @override
  String errCallNeedsAcceptance(String name) {
    return 'Podrás llamar a $name cuando acepte la reserva.';
  }

  @override
  String get errCallsOnlyWhileBooked =>
      'Las llamadas solo están disponibles mientras el trabajo está reservado o en curso.';

  @override
  String get errCallsUnavailableForBooking =>
      'Las llamadas no están disponibles para esta reserva ahora mismo.';

  @override
  String get uiCurrentLocation => 'Ubicación actual';

  @override
  String get okDisputeWithdrawn => 'Disputa retirada';

  @override
  String get okResolutionAccepted => 'Resolución aceptada';

  @override
  String get okResolutionDeclined => 'Resolución rechazada';

  @override
  String get okAppealSent => 'Apelación enviada';

  @override
  String get okEvidenceAdded => 'Pruebas añadidas';

  @override
  String get okProfileUpdated => 'Perfil actualizado';

  @override
  String get okAllCaughtUp => 'Todo al día';

  @override
  String get okRequestClosed => 'Solicitud cerrada';

  @override
  String get okRequestReopened => 'Solicitud reabierta';

  @override
  String get uiNoCardAdded => 'Ninguna tarjeta añadida';

  @override
  String get okCardSaved => 'Tarjeta guardada';

  @override
  String get okPaymentComplete => 'Pago completado';

  @override
  String get okBookingCancelled => 'Reserva cancelada';

  @override
  String get okProposalDeclined => 'Propuesta rechazada';

  @override
  String get okReviewUpdated => 'Reseña actualizada';

  @override
  String get uiSignInToBookTasker => 'reservar un profesional';

  @override
  String get uiSignInToSaveTaskers => 'guardar profesionales';

  @override
  String get uiAndTryAgain => 'e inténtalo de nuevo.';

  @override
  String get uiCouldNotLoadSavedTaskers =>
      'No pudimos cargar tus profesionales favoritos.\nComprueba tu conexión e inténtalo de nuevo.';

  @override
  String get uiAnyPrice => 'Cualquiera';

  @override
  String uiWillNoLongerSeeIt(String name) {
    return '$name ya no lo verá y el hueco vuelve a su calendario.';
  }

  @override
  String get uiPricePerHour => 'Precio por hora';

  @override
  String get uiPickADate => 'Elegir una fecha';

  @override
  String get uiChooseADay => 'Elegir un día';

  @override
  String get uiYourInbox => 'tu bandeja de entrada';

  @override
  String get uiTheirCalendar => 'su calendario.';

  @override
  String get uiAddToWallet => 'Añadir al monedero';

  @override
  String get uiIncomingCalls => 'Llamadas entrantes';

  @override
  String get uiIncomingCall => 'Llamada entrante';

  @override
  String uiSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favoritos',
      one: '1 favorito',
    );
    return '$_temp0';
  }

  @override
  String get uiAvailableWord => 'Disponible';

  @override
  String uiFiltersCount(int count) {
    return 'Filtros ($count)';
  }

  @override
  String get manualRowTitle => 'Guía de uso';

  @override
  String get manualRowSubtitle => 'Cómo usar Latache, paso a paso';

  @override
  String get manualTitle => 'Guía de uso';

  @override
  String get manualSubtitle =>
      'Todo lo que necesitas para reservar y gestionar tareas con Latache.';

  @override
  String get manualTipLabel => 'Consejo';

  @override
  String get manualHelpTitle => '¿Necesitas más ayuda?';

  @override
  String get manualHelpBody =>
      'Nuestro equipo de asistencia te ayuda con todo lo que esta guía no cubre.';

  @override
  String get manualHelpAction => 'Contactar con asistencia';

  @override
  String get manualS1Title => 'Crea tu cuenta';

  @override
  String get manualS1Summary =>
      'Regístrate, verifica tu correo e inicia sesión.';

  @override
  String get manualS1Steps =>
      'Toca Registrarse e introduce tu nombre, correo, teléfono y una contraseña.\nTe enviamos un código de 6 dígitos por correo. Introdúcelo en la pantalla de verificación para confirmar tu cuenta.\nInicia sesión con tu correo y contraseña. Si olvidas la contraseña, toca ¿Olvidaste tu contraseña? y sigue el código que te enviamos.\nPuedes ver a los profesionales como invitado, pero necesitas una cuenta para reservar, guardar profesionales o enviar mensajes.';

  @override
  String get manualS1Tip =>
      '¿No encuentras el código? Mira en la carpeta de spam o toca Reenviar código.';

  @override
  String get manualS2Title => 'Encuentra al profesional adecuado';

  @override
  String get manualS2Summary =>
      'Explora oficios, compara y guarda tus favoritos.';

  @override
  String get manualS2Steps =>
      'En la pestaña Inicio, elige un oficio como Electricista o Fontanería, o escribe lo que necesitas en el buscador.\nLa lista muestra la valoración, la distancia y el precio por hora de cada profesional. Ordena por Más cercano o Mejor valorado, muestra solo profesionales Elite o abre el botón de filtros para precio y más.\nToca Ver perfil para leer sobre el profesional, ver sus habilidades, fotos de trabajos anteriores y reseñas de otros clientes. Toca una foto para verla a pantalla completa.\nToca el corazón para guardar a un profesional. Tus favoritos aparecen en la pestaña Inicio y en Perfil, Profesionales favoritos.';

  @override
  String get manualS2Tip =>
      'Los profesionales Elite llevan una insignia dorada por su trayectoria demostrada en Latache.';

  @override
  String get manualS3Title => 'Define tu ubicación';

  @override
  String get manualS3Summary => 'Los profesionales cercanos aparecen primero.';

  @override
  String get manualS3Steps =>
      'Latache usa tu lugar de servicio para mostrar profesionales cercanos y decirle al profesional adónde ir. Todas las reservas van a ese lugar.\nPara reservar en otra dirección, añádela en Perfil, Direcciones guardadas. Una dirección nueva pasa a ser tu lugar de servicio.\nAhí también gestionas tus direcciones.';

  @override
  String get manualS3Tip =>
      'Revisa la dirección antes de enviar la solicitud: el profesional irá exactamente a ese lugar.';

  @override
  String get manualS4Title => 'Reserva una tarea';

  @override
  String get manualS4Summary =>
      'Unos pocos pasos, desde elegir la hora hasta enviar tu solicitud.';

  @override
  String get manualS4Steps =>
      'Toca Reservar en el profesional que te guste.\nSelecciona fecha y hora: escoge una fecha y toca uno de los horarios del profesional. Si ninguno te conviene, toca ¿Necesitas otro horario? y propón el tuyo. El profesional tiene que aceptarlo.\nDetalles de la tarea: describe el trabajo y añade hasta 5 fotos. Es opcional, pero ayuda al profesional a prepararse.\nEstimación del coste: revisa el resumen y el desglose del precio y toca Enviar solicitud.\nNo se cobra nada al enviar la solicitud.';

  @override
  String get manualS5Title => 'Después de enviar la solicitud';

  @override
  String get manualS5Summary =>
      'El profesional acepta y tú pagas para confirmar.';

  @override
  String get manualS5Steps =>
      'Tu solicitud llega al profesional y la pantalla Solicitud enviada muestra cómo va. Mientras esperas puedes escribirle o retirar la solicitud.\nCuando el profesional acepta, recibes una notificación y la reserva pasa a Pago pendiente.\nElige cómo pagar: tu cartera de Latache, una tarjeta guardada o efectivo al profesional en persona. Al pagar, la reserva queda confirmada.\nSi no pagas a tiempo, la reserva se cancela y no se te cobra.';

  @override
  String get manualS5Tip =>
      'Deja las notificaciones activadas para saber en cuanto responda el profesional.';

  @override
  String get manualS6Title => 'El día del trabajo';

  @override
  String get manualS6Summary =>
      'Sigue al profesional, inicia el cronómetro y aprueba el trabajo.';

  @override
  String get manualS6Steps =>
      'Abre la tarea desde la pestaña Tareas para ver su estado en directo, incluido cuándo el profesional va de camino y cuándo ha llegado.\nAl llegar, el profesional fotografía tu puerta. Comprueba la foto, crea el código de inicio y dáselo. El cronómetro solo arranca cuando lo introduce.\n¿Necesitas más tiempo? Toca Añadir tiempo. Si el trabajo supera lo que autorizaste, apruebas el tiempo extra antes de que se cobre.\nCuando termina el trabajo, el cronómetro se detiene. Revisa el resultado, apruébalo y dale al profesional el código de finalización. El cobro final se hace en ese momento.';

  @override
  String get manualS6Tip =>
      'Da un código solo si estás conforme: los códigos inician y cierran el tiempo facturado.';

  @override
  String get manualS7Title => 'Pagos y cartera';

  @override
  String get manualS7Summary => 'Paga con tu cartera, una tarjeta o efectivo.';

  @override
  String get manualS7Steps =>
      'La pestaña Cartera muestra tu saldo, el dinero que entra y sale este mes y tus últimas transacciones.\nToca Añadir fondos, introduce un importe y paga con tarjeta para recargar tu cartera.\nGuarda tus tarjetas en Métodos de pago. Tu tarjeta principal se ofrece primero.\nCada pago y reembolso aparece en el Historial de pagos, con su estado e importe.\nLos precios y saldos se muestran en la moneda local.';

  @override
  String get manualS7Tip =>
      'Pagar con el cartera es la forma más rápida de confirmar una reserva.';

  @override
  String get manualS8Title => 'Gestiona tus tareas';

  @override
  String get manualS8Summary => 'Todo sobre tus reservas, en una pestaña.';

  @override
  String get manualS8Steps =>
      'La pestaña Tareas se abre con tus cifras: reservas activas, las valoraciones que has dado y tu tasa de finalización.\nTu próxima tarea aparece como una tarjeta, y puedes deslizar entre varias. Desde ahí puedes escribir al profesional, seguir la tarea o enviar un recordatorio.\nUsa Tareas reservadas, Historial y Reseñas para pasar de los trabajos próximos a los pasados y a las reseñas que has escrito.\nAbre cualquier tarea para ver sus detalles, pedir otra hora con Reprogramar o cancelarla.';

  @override
  String get manualS8Tip =>
      'Se puede enviar un recordatorio al profesional una vez cada 15 minutos.';

  @override
  String get manualS9Title => 'Mensajes y llamadas';

  @override
  String get manualS9Summary =>
      'Habla con el profesional antes, durante y después del trabajo.';

  @override
  String get manualS9Steps =>
      'La pestaña Mensajes lista tus conversaciones. Un número indica cuántos mensajes no has leído.\nEn un chat puedes enviar texto y fotos. Ves cuándo el profesional está en línea o su última conexión, y cuándo está escribiendo.\nToca el icono del teléfono en un chat para llamar al profesional dentro de la app.\nLas llamadas de una reserva aparecen en la pantalla de la tarea, en Historial de llamadas.';

  @override
  String get manualS9Tip =>
      'Los detalles de tu reserva se envían al chat automáticamente al enviar la solicitud.';

  @override
  String get manualS10Title => 'Valora y opina';

  @override
  String get manualS10Summary => 'Tu opinión ayuda a otros clientes a elegir.';

  @override
  String get manualS10Steps =>
      'Cuando termina un trabajo, valora al profesional de una a cinco estrellas y escribe un comentario.\nPuedes editar una reseña desde Tareas, Reseñas, mientras se permita editarla.\nLas valoraciones del perfil de un profesional vienen de clientes reales. Tu propia valoración y el número de reseñas están en tu Perfil.';

  @override
  String get manualS10Tip =>
      'Los comentarios concretos, como qué salió bien, son los más útiles.';

  @override
  String get manualS11Title => 'Si algo sale mal';

  @override
  String get manualS11Summary => 'Informa de un problema y recibe ayuda.';

  @override
  String get manualS11Steps =>
      'En una tarea, toca Informar de un problema, cuenta lo ocurrido y adjunta fotos. Asistencia lo revisa y, mientras tanto, el pago de esa reserva queda retenido.\nPuedes retirar una disputa en cualquier momento. La retención del pago se libera entonces.\nPara cualquier otra cosa, ve a Perfil, Ayuda y asistencia para abrir una solicitud y seguir las respuestas.\nLos reembolsos aparecen en el Historial de pagos.';

  @override
  String get manualS11Tip =>
      'Añade fotos y detalles pronto: ayuda a que asistencia decida antes.';

  @override
  String get manualS12Title => 'Tu perfil y ajustes';

  @override
  String get manualS12Summary => 'Haz que Latache funcione a tu manera.';

  @override
  String get manualS12Steps =>
      'Información personal: cambia tu nombre, teléfono y foto.\nDirecciones guardadas y Profesionales favoritos: guarda los lugares y personas que más usas.\nIdioma: elige inglés, árabe (Al-Fuṣḥā), darija marroquí, francés o español. Las notificaciones y los correos también siguen tu elección.\nPrivacidad y seguridad: cambia tu contraseña, mira los dispositivos conectados y cierra sesión en uno o en todos.\nInvita a tus amigos: comparte tu código de invitación y gana recompensas cuando se unan tus amigos.\nValorar la aplicación y Cerrar sesión están al final de la pestaña Perfil.';

  @override
  String get manualS12Tip =>
      'Al cambiar la contraseña se cierra la sesión en todos tus dispositivos.';

  @override
  String get manualS13Title => 'Respuestas rápidas';

  @override
  String get manualS13Summary =>
      'Las preguntas más habituales de los clientes.';

  @override
  String get manualS13Steps =>
      '¿Se me cobra al enviar una solicitud? || No. Solo pagas cuando el profesional acepta, y tú eliges cómo.\n¿Y si el profesional no responde? || Escríbele desde la pantalla Solicitud enviada, envía un recordatorio desde la pestaña Tareas o retira la solicitud y reserva a otra persona.\n¿Puedo cambiar la hora? || Sí. Abre la tarea y toca Reprogramar para pedir otra hora.\n¿Cómo añado dinero al cartera? || Pestaña Cartera, Añadir fondos, introduce un importe y paga con tarjeta.\n¿Dónde veo mis trabajos pasados? || Pestaña Tareas, Historial.\n¿Cómo cambio el idioma de la app? || Perfil, Idioma.';

  @override
  String get manualS13Tip =>
      '¿Sigues atascado? Contacta con asistencia desde Perfil, Ayuda y asistencia.';

  @override
  String uiMapAway(String distance) {
    return 'a $distance';
  }

  @override
  String get uiMapAtAddress => 'En tu dirección';

  @override
  String get uiMapRecenter => 'Ver ambas ubicaciones';

  @override
  String get uiMapExpand => 'Ampliar el mapa';

  @override
  String get uiMapMinimize => 'Reducir el mapa';

  @override
  String get pwdStrengthTitle => 'Seguridad de la contraseña';

  @override
  String get pwdStrengthWeak => 'Débil';

  @override
  String get pwdStrengthMedium => 'Media';

  @override
  String get pwdStrengthStrong => 'Fuerte';

  @override
  String get pwdRuleLength => '8 car.';

  @override
  String get pwdRuleLetter => 'Aa';

  @override
  String get pwdRuleNumber => '123';

  @override
  String get pwdRuleSpecial => '@#\$';

  @override
  String get valPasswordRules =>
      'Usa al menos 8 caracteres con una letra, un número y un carácter especial.';

  @override
  String get supportLiveChatTitle => 'Chat en directo';

  @override
  String get supportLiveChatSubtitle =>
      'Habla con nuestro equipo de asistencia en tiempo real';

  @override
  String get supportLiveChatStart => 'Iniciar chat';

  @override
  String get supportLiveChatContinue => 'Continuar chat';

  @override
  String get supportLiveChatUnavailable =>
      'El chat en directo no está disponible ahora. Envíanos una solicitud.';

  @override
  String get supportLiveChatPrompt => '¿Cómo podemos ayudarte?';

  @override
  String get supportLiveChatHint => 'Escribe tu primer mensaje…';

  @override
  String get supportLiveChatSubject => 'Chat en directo';

  @override
  String get supportAgentTyping => 'Asistencia está escribiendo…';

  @override
  String get errLiveChatNotStarted =>
      'No pudimos iniciar el chat. Inténtalo de nuevo.';

  @override
  String disputeReportedOn(String date) {
    return 'Reportado el $date';
  }

  @override
  String disputeDecidedOn(String date) {
    return 'Decidido el $date';
  }

  @override
  String disputeEvidenceDue(String date) {
    return 'Plazo: $date';
  }

  @override
  String get disputeRefundPending => 'Reembolso en curso';

  @override
  String get disputeRefundSent => 'Reembolso enviado';

  @override
  String get disputeRefundFailed =>
      'El reembolso no se completó. Asistencia se pondrá en contacto contigo.';

  @override
  String get disputeRefundTransferred => 'Reembolso pagado por transferencia';

  @override
  String get disputeFilterAll => 'Todas';

  @override
  String get disputeFilterActive => 'Activas';

  @override
  String get disputeFilterClosed => 'Cerradas';

  @override
  String get disputeNoneActive => 'No hay reclamaciones activas.';

  @override
  String get disputeNoneClosed => 'Aún no hay reclamaciones cerradas.';

  @override
  String get disputeRatingCommentHint => 'Cuéntanos más (opcional)';

  @override
  String get homeNearbyTaskers => 'Profesionales cercanos';

  @override
  String get homeNearbyClosest => 'Los más cercanos primero';

  @override
  String get homeNearbyTopRated => 'Los mejor valorados cerca de ti';

  @override
  String get homeNearbyElite => 'Profesionales Elite cerca de ti';

  @override
  String get homeNoNearbyTaskers => 'Aún no hay profesionales cerca de ti.';

  @override
  String get homeNoNearbyElite => 'Aún no hay profesionales Elite cerca de ti.';

  @override
  String uiFavouriteTaskerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profesionales favoritos',
      one: '1 profesional favorito',
    );
    return '$_temp0';
  }

  @override
  String get homeDraftTitle => 'Continúa tu reserva';

  @override
  String get homeDraftResume => 'Continuar';

  @override
  String get homeDraftDiscard => 'Descartar borrador';

  @override
  String get homeDraftNoTime => 'Elige fecha y hora';

  @override
  String get locationMapCurrent => 'Tu ubicación actual';

  @override
  String get locationMapSelected => 'Ubicación seleccionada';

  @override
  String get locationMapConfirm => 'Confirmar ubicación';

  @override
  String get locationMapRecenter => 'Centrar mapa';

  @override
  String get locationMapZoomIn => 'Acercar';

  @override
  String get locationMapZoomOut => 'Alejar';

  @override
  String get locationMapPinned => 'Ubicación marcada';

  @override
  String get locationMapDragHint => 'Mueve el mapa para colocar el marcador';

  @override
  String get locationMapFinding => 'Buscando la dirección…';

  @override
  String get locationMapSaved => 'Dirección guardada';

  @override
  String get uiEditAddress => 'Editar dirección';

  @override
  String get uiAddressLocationLabel => 'Ubicación';

  @override
  String get uiChangeOnMap => 'Cambiar en el mapa';

  @override
  String get errCouldNotUpdateAddress => 'No se pudo actualizar la dirección';

  @override
  String get uiServicesOffered => 'Servicios';

  @override
  String get uiExperienceUnderYear => 'Menos de 1 año de experiencia';

  @override
  String uiExperienceYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años de experiencia',
      one: '1 año de experiencia',
    );
    return '$_temp0';
  }

  @override
  String get callPillMissedVoice => 'Llamada de voz perdida';

  @override
  String get callPillMissedVideo => 'Videollamada perdida';

  @override
  String get callPillNoAnswerVoice => 'Llamada de voz sin respuesta';

  @override
  String get callPillNoAnswerVideo => 'Videollamada sin respuesta';

  @override
  String get callPillCancelledVoice => 'Llamada de voz cancelada';

  @override
  String get callPillCancelledVideo => 'Videollamada cancelada';

  @override
  String get callPillDeclinedVoice => 'Llamada de voz rechazada';

  @override
  String get callPillDeclinedVideo => 'Videollamada rechazada';

  @override
  String get cancelReasonHeading => 'Motivo';

  @override
  String get cancelReasonOther => 'Otro';

  @override
  String get cancelReasonHint => 'Escribe tu propio motivo…';

  @override
  String get cancelReasonTooShort => 'Cuéntanos un poco más';

  @override
  String get reqCardTitle => 'Nueva solicitud de reserva';

  @override
  String get reqCardService => 'Servicio';

  @override
  String get reqCardWhen => 'Cuándo';

  @override
  String get reqCardWhere => 'Dónde';

  @override
  String get reqCardEstimate => 'Estimación';

  @override
  String get reqCardPayment => 'Pago';

  @override
  String get reqCardFinalPrice =>
      'El precio final se fija al terminar el trabajo';

  @override
  String get reqCardDetails => 'Detalles de la tarea';

  @override
  String get reqCardPhotosAttached => 'Se adjuntan fotos del trabajo.';

  @override
  String reqCardPhotosOnRequest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos del trabajo están en la solicitud de reserva.',
      one: '1 foto del trabajo está en la solicitud de reserva.',
    );
    return '$_temp0';
  }

  @override
  String get errCouldNotOpenLink => 'No se pudo abrir el enlace';

  @override
  String get rateThisTasker => 'Valora a este profesional';

  @override
  String get rateGiveReview => 'Deja una reseña';

  @override
  String get rateTapEachHint => 'Toca las estrellas para valorar cada uno';

  @override
  String get rateAspectService => 'Servicio';

  @override
  String get rateAspectCommunication => 'Comunicación';

  @override
  String get rateAspectBehaviour => 'Comportamiento';

  @override
  String get rateAspectRate => 'Tarifa';

  @override
  String get myReviewsTitle => 'Mis reseñas';

  @override
  String get myReviewsRowSubtitle =>
      'Lo que dicen los profesionales de ti, y tus reseñas';

  @override
  String get myReviewsAboutMe => 'Sobre mí';

  @override
  String get myReviewsIWrote => 'Escritas por mí';

  @override
  String get myReviewsEmptyAboutMe =>
      'Las reseñas de los profesionales aparecen aquí tras las tareas completadas.';

  @override
  String get myReviewsEmptyWritten =>
      'Las reseñas que escribes sobre los profesionales aparecen aquí.';

  @override
  String myReviewsNoneWithStars(int stars) {
    return 'No hay reseñas de $stars estrellas. Toca la fila otra vez para verlas todas.';
  }

  @override
  String myReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reseñas',
      one: '1 reseña',
    );
    return '$_temp0';
  }

  @override
  String get myReviewsYouReviewed => 'Valoraste a';

  @override
  String get myReviewsViewTask => 'Ver tarea';

  @override
  String get myReviewsEdit => 'Editar reseña';

  @override
  String get myReviewsDelete => 'Eliminar reseña';

  @override
  String get myReviewsDeleteTitle => '¿Eliminar esta reseña?';

  @override
  String get myReviewsDeleteBody => 'Tu reseña se eliminará para siempre.';

  @override
  String get myReviewsSomeone => 'Un profesional';

  @override
  String get okReviewDeleted => 'Reseña eliminada';

  @override
  String get errCouldNotDeleteReview => 'No se pudo eliminar tu reseña';

  @override
  String get myReviewsEditShort => 'Editar';

  @override
  String get myReviewsDeleteShort => 'Eliminar';

  @override
  String get privacyThisDevice => 'Este dispositivo';

  @override
  String get activityPaymentTitle => 'Pago recibido';

  @override
  String get activityPaymentNote => 'Pago registrado correctamente';

  @override
  String get activityCashSelectedTitle => 'Pago en efectivo elegido';

  @override
  String get activityCashSelectedNote => 'Pagarás al profesional en el lugar';

  @override
  String get activityCashReceivedTitle => 'Efectivo recibido';

  @override
  String get activityCashReceivedNote =>
      'El profesional confirmó tu pago en efectivo';

  @override
  String get activityRefundTitle => 'Reembolso';

  @override
  String get activityRefundNote =>
      'Estado del reembolso registrado por la plataforma';

  @override
  String get activityHeadingTitle => 'Profesional en camino';

  @override
  String get activityHeadingNote => 'Tu profesional va hacia ti';

  @override
  String get activityArrivedTitle => 'El profesional llegó';

  @override
  String get activityArrivedNote => 'Tu profesional ha llegado';

  @override
  String get activityStartedTitle => 'Trabajo iniciado';

  @override
  String get activityStartedNote => 'El trabajo está en curso';

  @override
  String get activityCompletedTitle => 'Trabajo completado';

  @override
  String get activityCompletedNote => 'El trabajo se marcó como completado';

  @override
  String get activityReviewTitle => 'Reseña recibida';

  @override
  String get activityReviewNote => 'Se dejó una valoración para este trabajo';

  @override
  String get activityDisputeTitle => 'Disputa abierta';

  @override
  String get activityDisputeNote => 'Se ha presentado una disputa';

  @override
  String get activityDisputeResolvedTitle => 'Disputa resuelta';

  @override
  String get activityDisputeResolvedNote => 'La disputa se ha cerrado';

  @override
  String get activityInvoiceTitle => 'Factura lista';

  @override
  String get activityInvoiceNote => 'Tu factura está disponible';

  @override
  String get activityReceiptTitle => 'Recibo de pago listo';

  @override
  String get activityReceiptNote => 'Tu recibo de pago está disponible';

  @override
  String get activityReceiptExplain =>
      'Este es tu recibo de pago. La factura final llegará cuando se complete el trabajo.';

  @override
  String get activityArrivalProofTitle => 'Foto de llegada';

  @override
  String get activityArrivalProofNote =>
      'Compartida por tu profesional al llegar';

  @override
  String get activityCompletionProofTitle => 'Prueba de finalización';

  @override
  String get activityCompletionProofNote =>
      'Compartida por tu profesional al terminar';

  @override
  String get activityOtherTitle => 'Actualización de la reserva';

  @override
  String get activityOtherNote => 'Registrado por Latache';

  @override
  String get activityRefundAmount => 'Importe del reembolso';

  @override
  String get activityRefundedAmount => 'Importe reembolsado';

  @override
  String get activityRefundProcessing => 'Reembolso en proceso';

  @override
  String get activityRefundCompleted => 'Reembolso completado';

  @override
  String get activityTotalPaid => 'Total pagado';

  @override
  String get activityViewPdf => 'Ver PDF';

  @override
  String get activityRateTasker => 'Valora a tu profesional';

  @override
  String get activityEditRating => 'Editar tu valoración';

  @override
  String get activityRatingSaved => 'Gracias por tu valoración';

  @override
  String get activityRatingFailed =>
      'No se pudo guardar tu valoración. Inténtalo de nuevo.';

  @override
  String get activityRowService => 'Servicio';

  @override
  String get activityRowWhen => 'Cuándo';

  @override
  String get activityRowMethod => 'Método';

  @override
  String get activityRowServiceAmount => 'Importe del servicio';

  @override
  String get activityRowPlatformFee => 'Tarifa de la plataforma';

  @override
  String get activityRowTotal => 'Total';

  @override
  String get activityRowRefunded => 'Reembolsado';

  @override
  String get activityRowInvoice => 'Factura';

  @override
  String get activityRowReceipt => 'Recibo';

  @override
  String get invoiceDocTitle => 'Factura';

  @override
  String get invoiceReceiptTitle => 'Recibo de pago';

  @override
  String get invoiceOpenFailed =>
      'No pudimos abrir este documento. Inténtalo de nuevo.';

  @override
  String get authReferralAsk => '¿Tienes un código de referido?';

  @override
  String get authReferralLabel => 'Código de referido (opcional)';

  @override
  String get authReferralHint => 'Código de un amigo que te invitó';

  @override
  String get authReferralLength =>
      'Los códigos de referido tienen de 8 a 20 caracteres';

  @override
  String get authReferralApplied => 'Código de referido aplicado';

  @override
  String get authReferralRejected => 'No se pudo usar tu código de referido';

  @override
  String get taskOvertimeLater =>
      'Si el trabajo necesita más tiempo, el profesional sigue trabajando. Aprobarás el tiempo extra al final.';

  @override
  String taskOvertimeRunning(String time) {
    return 'Tiempo extra: +$time';
  }

  @override
  String get taskOvertimeApproveAtEnd =>
      'Aprobarás el tiempo extra cuando termine el trabajo.';

  @override
  String get cancelQuoteLateTitle =>
      'Se aplica una tarifa por cancelación tardía';

  @override
  String get cancelQuotePaid => 'Pagaste';

  @override
  String get cancelQuoteFee => 'Tarifa por cancelación tardía';

  @override
  String get cancelQuoteRefund => 'Recibes';

  @override
  String get cancelQuoteFreeTitle => 'Cancelación gratuita';

  @override
  String cancelQuoteFreeBody(String amount) {
    return 'Recuperarás los $amount completos.';
  }

  @override
  String cancelQuoteFreeUntil(String when) {
    return 'Cancelación gratuita hasta $when';
  }

  @override
  String get withdrawTitle => 'Retirar al banco';

  @override
  String get withdrawAvailable => 'Disponible para retirar';

  @override
  String get withdrawAmount => 'Importe';

  @override
  String get withdrawMax => 'Máx.';

  @override
  String get withdrawAmountMin => 'Introduce al menos 1,00';

  @override
  String withdrawAmountTooHigh(String amount) {
    return 'Puedes retirar hasta $amount';
  }

  @override
  String get withdrawHolder => 'Titular de la cuenta';

  @override
  String get withdrawHolderHint => 'Tal como aparece en tu cuenta';

  @override
  String get withdrawHolderMissing => 'Introduce el nombre del titular';

  @override
  String get withdrawIban => 'IBAN o RIB';

  @override
  String get withdrawIbanHelp => 'Un RIB marroquí tiene 24 dígitos.';

  @override
  String get withdrawIbanInvalid => 'Revisa el IBAN o RIB';

  @override
  String get withdrawBank => 'Nombre del banco (opcional)';

  @override
  String get withdrawBankHint => 'p. ej. Attijariwafa Bank';

  @override
  String get withdrawReviewNote =>
      'El importe se reserva al instante. Latache revisa la solicitud y luego hace la transferencia.';

  @override
  String get withdrawSubmit => 'Solicitar retiro';

  @override
  String get withdrawSent =>
      'Retiro solicitado. Te avisaremos cuando se envíe.';

  @override
  String get withdrawUnavailable =>
      'Los retiros al banco aún no están disponibles. Contacta con soporte si necesitas tu saldo.';

  @override
  String get withdrawHistory => 'Tus retiros';

  @override
  String get withdrawNone => 'Aún no hay retiros.';

  @override
  String get withdrawStatusPaid => 'Enviado';

  @override
  String get withdrawStatusProcessing => 'En proceso';

  @override
  String get withdrawStatusReview => 'En revisión';

  @override
  String get withdrawStatusRejected => 'Rechazado';

  @override
  String get withdrawStatusFailed => 'Fallido';

  @override
  String get withdrawStatusCancelled => 'Cancelado';

  @override
  String get invoicesTitle => 'Facturas';

  @override
  String get invoicesEmpty =>
      'Tus facturas y recibos aparecerán aquí cuando pagues un trabajo.';

  @override
  String get invoicesLoadFailed => 'No pudimos cargar tus facturas.';

  @override
  String get invoiceKindInvoice => 'Factura';

  @override
  String get invoiceKindReceipt => 'Recibo de pago';

  @override
  String get invoiceKindCreditNote => 'Nota de crédito (reembolso)';

  @override
  String get invoiceKindLateCancellation => 'Cancelación tardía';

  @override
  String get invoiceKindDeposit => 'Recibo de depósito';

  @override
  String get invoiceVoided => 'Anulada';

  @override
  String get walletQuickWithdraw => 'Retirar';

  @override
  String get walletQuickHistory => 'Historial';
}
