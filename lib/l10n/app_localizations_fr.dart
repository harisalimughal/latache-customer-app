// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageName => 'Langue';

  @override
  String get languageSubtitle => 'Langue de l\'application';

  @override
  String get languagePickerTitle => 'Choisissez votre langue';

  @override
  String get languagePickerSubtitle =>
      'Latache l\'utilisera pour l\'application, ainsi que pour les notifications et les e-mails que nous vous envoyons.';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get appearanceSubtitle =>
      'Choisissez l\'apparence de Latache sur ce téléphone.';

  @override
  String get appearanceSystem => 'Système';

  @override
  String get appearanceLight => 'Clair';

  @override
  String get appearanceDark => 'Sombre';

  @override
  String get appearanceFollowsPhone =>
      'Latache suit le mode clair ou sombre de votre téléphone.';

  @override
  String get appearanceStays =>
      'Latache reste ainsi, quel que soit le réglage de votre téléphone.';

  @override
  String get themeSwitchToDark => 'Passer en mode sombre';

  @override
  String get themeSwitchToLight => 'Passer en mode clair';

  @override
  String get navHome => 'Accueil';

  @override
  String get navTasks => 'Tâches';

  @override
  String get navMessages => 'Messages';

  @override
  String get navWallet => 'Portefeuille';

  @override
  String get navProfile => 'Profil';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionClose => 'Fermer';

  @override
  String get actionContinue => 'Continuer';

  @override
  String get actionApprove => 'Approuver';

  @override
  String get actionDecline => 'Refuser';

  @override
  String get actionAccept => 'Accepter';

  @override
  String get profileAccount => 'Compte';

  @override
  String get profilePreferences => 'Préférences';

  @override
  String get profileSupport => 'Assistance';

  @override
  String get profilePersonalInformation => 'Informations personnelles';

  @override
  String get profilePersonalInformationSubtitle =>
      'Mettre à jour vos informations';

  @override
  String get profileSavedAddresses => 'Adresses enregistrées';

  @override
  String get profileSavedTaskers => 'Prestataires favoris';

  @override
  String get profilePaymentMethods => 'Moyens de paiement';

  @override
  String get profilePrivacy => 'Confidentialité et sécurité';

  @override
  String get profilePrivacySubtitle => 'Mot de passe, double authentification';

  @override
  String get profileRateApp => 'Noter l\'application';

  @override
  String get profileRateAppSubtitle => 'Donnez-nous votre avis';

  @override
  String get profileHelp => 'Aide et assistance';

  @override
  String get profileHelpSubtitle =>
      'Contacter l\'assistance, vos demandes et litiges';

  @override
  String get profileLogOut => 'Déconnexion';

  @override
  String get profileLogOutConfirm => 'Se déconnecter de Latache ?';

  @override
  String get bookingStatusPending => 'En attente';

  @override
  String get bookingStatusPaymentDue => 'Paiement requis';

  @override
  String get bookingStatusBooked => 'Réservé';

  @override
  String get bookingStatusOnTheWay => 'En route';

  @override
  String get bookingStatusArrived => 'Arrivé';

  @override
  String get bookingStatusInProgress => 'En cours';

  @override
  String get bookingStatusAwaitingApproval => 'En attente de validation';

  @override
  String get bookingStatusCompleted => 'Terminé';

  @override
  String get bookingStatusCancelled => 'Annulé';

  @override
  String get bookingStatusDisputed => 'En litige';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatService => 'De quel service avez-vous besoin ?';

  @override
  String get homeServiceCategories => 'Catégories de services';

  @override
  String get homeFeaturedTaskers => 'Prestataires en vedette';

  @override
  String get homeTopRated => 'Les mieux notés près de chez vous cette semaine';

  @override
  String get homeViewAll => 'Tout voir';

  @override
  String get homeFindTasker => 'Trouver un prestataire';

  @override
  String get homePickTrade =>
      'Choisissez un métier pour voir qui est à proximité';

  @override
  String get homeSavedTaskers => 'Prestataires favoris';

  @override
  String get homeYourSavedTaskers => 'Prestataires favoris';

  @override
  String get homeNoReviews =>
      'Pas encore d\'avis — soyez le premier à réserver.';

  @override
  String get homeViewProfile => 'Voir le profil';

  @override
  String get homeBookNow => 'Réserver';

  @override
  String get homeBookAgain => 'Réserver à nouveau';

  @override
  String get homeApplyFilters => 'Appliquer les filtres';

  @override
  String get homeDistance => 'Distance';

  @override
  String get homeHourlyRate => 'Tarif horaire';

  @override
  String get homeExperience => 'Expérience';

  @override
  String get homeJobsDone => 'Missions réalisées';

  @override
  String get homeSearchAddress =>
      'Rechercher une rue, un quartier ou une ville';

  @override
  String get homeAddressHint =>
      'Commencez à saisir une adresse ou utilisez votre position actuelle.';

  @override
  String get homeSelectDateTime => 'Planifiez votre tâche';

  @override
  String get homeDateTime => 'Date et heure';

  @override
  String get homeDate => 'Date';

  @override
  String get homeTime => 'Heure';

  @override
  String get homeFlexible => 'Flexible';

  @override
  String get homeToday => 'Aujourd\'hui';

  @override
  String get homePhotosOfJob => 'Photos de la mission';

  @override
  String get homeAddPhotos => 'Ajouter des photos de la mission';

  @override
  String get homeRemovePhoto => 'Supprimer la photo';

  @override
  String get homeContinueToPayment => 'Continuer la réservation';

  @override
  String get bookingVenueTitle => 'Où a lieu la tâche ?';

  @override
  String get bookingVenueLabel => 'Adresse du lieu';

  @override
  String get bookingVenueHint => 'Rue, immeuble, quartier';

  @override
  String get bookingVenueNote =>
      'Remplie depuis votre lieu de prestation. Modifiez-la si la tâche a lieu ailleurs.';

  @override
  String get bookingSuiteLabel => 'Appartement / Étage';

  @override
  String get bookingSuiteHint => 'Appt 4B, 2e étage (facultatif)';

  @override
  String get errEnterVenueAddress => 'Saisissez l\'adresse où a lieu la tâche';

  @override
  String get homeCostEstimate => 'Vérifiez votre réservation';

  @override
  String get homeService => 'Service';

  @override
  String get homeServiceTotal => 'Total du service';

  @override
  String get homePlatformFee => 'Frais de plateforme';

  @override
  String get homeServiceSurcharge => 'Supplément de service';

  @override
  String get homeTip => 'Pourboire';

  @override
  String get homeDonation => 'Don';

  @override
  String get homeTotalCost => 'Coût total';

  @override
  String get homeEstimatedTime => 'Durée estimée';

  @override
  String get homeLocation => 'Lieu';

  @override
  String get homeTasker => 'Prestataire';

  @override
  String get homeTaskerProfile => 'Profil du prestataire';

  @override
  String get homeTaskDetails => 'Détails de la mission';

  @override
  String get homeTrackTask => 'Suivre la mission';

  @override
  String get homeViewInTasks => 'Voir dans les tâches';

  @override
  String get homeBackToTasks => 'Retour aux tâches';

  @override
  String get homeMessageTasker => 'Contacter le prestataire';

  @override
  String get homeChoosePayment => 'Choisir le paiement';

  @override
  String get homeCash => 'Espèces';

  @override
  String get homeCashSubtitle =>
      'Payez votre prestataire en personne une fois la mission terminée';

  @override
  String get tasksBooked => 'Tâches réservées';

  @override
  String get tasksHistory => 'Historique';

  @override
  String get tasksReviews => 'Avis';

  @override
  String get tasksNoBooked => 'Vous n\'avez pas encore de tâche réservée.';

  @override
  String get tasksNoPast => 'Aucune tâche passée pour le moment.';

  @override
  String get tasksNoReviews => 'Vous n\'avez pas encore laissé d\'avis.';

  @override
  String get tasksShowMore => 'Afficher plus de tâches';

  @override
  String get tasksPreviouslyHired => 'Déjà engagés';

  @override
  String get tasksPreviouslyHiredSubtitle =>
      'Prestataires avec qui vous avez déjà travaillé';

  @override
  String get tasksTotalBookings => 'Réservations actives';

  @override
  String get tasksAvgRating => 'Vos notes données';

  @override
  String get profileAvgRating => 'Note moyenne';

  @override
  String get tasksCompletionRate => 'Taux de réalisation';

  @override
  String get tasksStatActiveHint => 'En cours actuellement';

  @override
  String get tasksStatRatingHint => 'Votre moyenne pour les prestataires';

  @override
  String get tasksStatCompletionHint => 'Terminées, non annulées';

  @override
  String get tasksJobDay => 'Jour de la mission';

  @override
  String get tasksRequested => 'Demandé';

  @override
  String get tasksSendReminder => 'Envoyer un rappel';

  @override
  String get tasksStartChat => 'Démarrer la discussion';

  @override
  String get tasksEdit => 'Modifier';

  @override
  String get tasksView => 'Voir';

  @override
  String get msgTitle => 'Messages';

  @override
  String get msgEmpty => 'Pas encore de messages — dites bonjour.';

  @override
  String get msgSend => 'Envoyer';

  @override
  String get msgHint => 'Écrire un message';

  @override
  String get msgSendPhotos => 'Envoyer des photos';

  @override
  String get msgAddMorePhotos => 'Ajouter d\'autres photos';

  @override
  String get walletTitle => 'Mon portefeuille';

  @override
  String get walletLatache => 'Portefeuille Latache';

  @override
  String get walletAddFunds => 'Ajouter des fonds';

  @override
  String get walletAmount => 'Montant';

  @override
  String get walletRecentTransactions => 'Transactions récentes';

  @override
  String get walletMoneyIn => 'Entrées';

  @override
  String get walletMoneyOut => 'Sorties';

  @override
  String get walletPaymentMethods => 'Moyens de paiement';

  @override
  String get walletAddPaymentMethod => 'Ajouter un moyen de paiement';

  @override
  String get walletAddCard => 'Ajouter une nouvelle carte';

  @override
  String get walletNoCards => 'Aucune carte enregistrée.';

  @override
  String get walletNoCardsHint =>
      'Aucune carte — ajoutez-en une pour payer plus vite.';

  @override
  String get walletBookingStatus => 'Statut de la réservation';

  @override
  String get walletBookingTotal => 'Total de la réservation';

  @override
  String get walletPaymentReference => 'Référence de paiement';

  @override
  String get walletDirection => 'Sens';

  @override
  String get supportTitle => 'Aide et assistance';

  @override
  String get supportHowCanWeHelp => 'Comment pouvons-nous vous aider ?';

  @override
  String get supportContact => 'Contacter l\'assistance';

  @override
  String get supportYourRequests => 'Vos demandes';

  @override
  String get supportYourDisputes => 'Vos litiges';

  @override
  String get supportDisputesSubtitle =>
      'Problèmes que vous avez signalés sur une mission';

  @override
  String get supportNoRequests =>
      'Aucune demande d\'assistance pour le moment.';

  @override
  String get supportSubject => 'Objet';

  @override
  String get supportTellUsMore => 'Dites-nous en plus';

  @override
  String get supportWhatIsItAbout => 'De quoi s\'agit-il ?';

  @override
  String get supportScreenshots => 'Captures d\'écran';

  @override
  String get supportSendToSupport => 'Envoyer à l\'assistance';

  @override
  String get supportWriteToSupport => 'Écrire à l\'assistance';

  @override
  String get supportCloseRequest => 'Fermer cette demande ?';

  @override
  String get supportReopen => 'Besoin d\'aide ? Rouvrir';

  @override
  String get supportSendRating => 'Envoyer la note';

  @override
  String get taskJobDetails => 'Détails de la mission';

  @override
  String get taskPayment => 'Paiement';

  @override
  String get taskRate => 'Tarif';

  @override
  String get taskPlatformFee => 'Frais de plateforme';

  @override
  String get taskServiceCharge => 'Frais de service';

  @override
  String get taskDiscount => 'Remise';

  @override
  String get taskAddTime => 'Ajouter du temps';

  @override
  String get taskAddTimeWhenUp =>
      'Vous pourrez ajouter du temps une fois le temps réservé écoulé.';

  @override
  String get uiTaskTimerTag => 'MINUTEUR';

  @override
  String get uiTaskNotes => 'Notes de la tâche';

  @override
  String get uiFileComplaint => 'Déposer une réclamation';

  @override
  String get uiElapsedTime => 'Temps écoulé';

  @override
  String get uiWorkUnderway => 'Le travail est en cours.';

  @override
  String get uiTimerStoppedLine => 'Le minuteur est arrêté.';

  @override
  String get activeTimerOpen => 'Ouvrir le minuteur de la tâche';

  @override
  String get activeTimerRunning => 'Minuteur en cours';

  @override
  String get activeTimerPaused => 'Minuteur en pause';

  @override
  String get activeTimerOver => 'Temps réservé dépassé';

  @override
  String activeTimersCount(int count) {
    return '$count minuteurs en cours';
  }

  @override
  String get activeTimersHide => 'Masquer';

  @override
  String get scheduleMoreDates => 'Plus de dates';

  @override
  String get scheduleNoSlotsDay => 'Aucun créneau';

  @override
  String get customSheetTitle => 'Demander un horaire personnalisé';

  @override
  String customSheetNote(String name) {
    return 'Choisissez n\'importe quel jour et horaire. $name l\'acceptera ou le refusera.';
  }

  @override
  String get customSheetDate => 'Date';

  @override
  String get customSheetTime => 'Heure';

  @override
  String get customSheetConfirm => 'Demander cet horaire';

  @override
  String get uiChooseATime => 'Choisir une heure';

  @override
  String scheduleSlotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count créneaux',
      one: '1 créneau',
    );
    return '$_temp0';
  }

  @override
  String get taskAddMoreTime => 'Ajouter plus de temps';

  @override
  String get taskReschedule => 'Reprogrammer';

  @override
  String get taskMessageYourTasker => 'Écrivez à votre prestataire';

  @override
  String get taskRequestNewTime => 'Demander un autre horaire';

  @override
  String get taskNewCode => 'Nouveau code';

  @override
  String get taskCopyCode => 'Copier le code';

  @override
  String get taskCodeCopied => 'Code copié';

  @override
  String get taskGetCompletionCode => 'Obtenir le code de fin';

  @override
  String get taskApproveComplete => 'Approuver et terminer';

  @override
  String get taskJobComplete => 'Mission terminée';

  @override
  String get taskUnderReview => 'Cette réservation est en cours d\'examen';

  @override
  String get taskTopUpWallet => 'Recharger le portefeuille';

  @override
  String get taskTryPaymentAgain => 'Réessayer le paiement';

  @override
  String get taskReviewHint =>
      'Qu\'est-ce qui s\'est bien passé ? Que peut-on améliorer ?';

  @override
  String get authLogin => 'Connexion';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authEmail => 'Adresse e-mail';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authNewPassword => 'Nouveau mot de passe';

  @override
  String get authConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get authConfirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get authResetPassword => 'Réinitialiser le mot de passe';

  @override
  String get authSendResetCode => 'Envoyer le code';

  @override
  String get authVerifyContinue => 'Vérifier et continuer';

  @override
  String get authFirstName => 'Prénom';

  @override
  String get authLastName => 'Nom';

  @override
  String get authContinueGoogle => 'Continuer avec Google';

  @override
  String get authContinueApple => 'Continuer avec Apple';

  @override
  String get callAccept => 'Accepter';

  @override
  String get callDecline => 'Refuser';

  @override
  String get callSpeaker => 'Haut-parleur';

  @override
  String get callFlip => 'Retourner';

  @override
  String get disputeTitle => 'Litige';

  @override
  String get disputeReportProblem => 'Signaler un problème';

  @override
  String get disputeWhatWentWrong => 'Que s\'est-il passé ?';

  @override
  String get disputeTellUs => 'Dites-nous ce qui s\'est passé';

  @override
  String get disputePhotos => 'Photos';

  @override
  String get disputeAddPhotos => 'Ajouter des photos';

  @override
  String get disputeAddEvidence => 'Ajouter des preuves';

  @override
  String get disputeEvidenceHint =>
      'Des photos qui montrent à l\'assistance ce qui s\'est passé.';

  @override
  String get disputeSubmitReport => 'Envoyer le signalement';

  @override
  String get disputeWhatYouReported => 'Ce que vous avez signalé';

  @override
  String get disputeUpdates => 'Mises à jour et commentaires';

  @override
  String get disputeAddComment => 'Ajouter un commentaire';

  @override
  String get disputeNeedsEvidence =>
      'L\'assistance a besoin de plus de preuves';

  @override
  String get disputeAppeal => 'Faire appel';

  @override
  String get disputeSendAppeal => 'Envoyer l\'appel';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileSaveChanges => 'Enregistrer';

  @override
  String get profileYourName => 'Votre nom';

  @override
  String get profileEmail => 'E-mail';

  @override
  String get profilePhone => 'Téléphone';

  @override
  String get profileDateOfBirth => 'Date de naissance';

  @override
  String get profileAccountType => 'Type de compte';

  @override
  String get profileTasksDone => 'Tâches réalisées';

  @override
  String get profileAddAddress => 'Ajouter une adresse';

  @override
  String get profileNoAddresses => 'Aucune adresse enregistrée.';

  @override
  String get profileLogOutQuestion => 'Se déconnecter ?';

  @override
  String get profileLogOutBody =>
      'Vous devrez vous reconnecter pour réserver un prestataire.';

  @override
  String get utilsPhoneNumber => 'Numéro de téléphone';

  @override
  String get utilsSearchCountry => 'Rechercher un pays ou un indicatif';

  @override
  String get utilsTakePhoto => 'Prendre une photo';

  @override
  String get uiBack => 'Retour';

  @override
  String get uiRetry => 'Réessayer';

  @override
  String get uiTryAgain => 'Réessayer';

  @override
  String get uiChange => 'Modifier';

  @override
  String get serviceChooseTitle => 'Choisir un lieu de prestation';

  @override
  String get serviceNoSavedAddresses =>
      'Vous n\'avez pas encore d\'adresse enregistrée. Cherchez ou choisissez un lieu sur la carte.';

  @override
  String get servicePickOnMap => 'Rechercher ou choisir sur la carte';

  @override
  String get serviceDefaultTag => 'Par défaut';

  @override
  String get uiRemove => 'Supprimer';

  @override
  String get uiUndo => 'Annuler';

  @override
  String get uiKeep => 'Garder';

  @override
  String get uiShowMore => 'Afficher plus';

  @override
  String get uiStatus => 'Statut';

  @override
  String get uiType => 'Type';

  @override
  String get uiVerified => 'Vérifié';

  @override
  String get uiFilters => 'Filtres';

  @override
  String get uiClearFilters => 'Effacer les filtres';

  @override
  String get uiSelectCountry => 'Choisir le pays';

  @override
  String get uiNoInternet =>
      'Pas de connexion Internet. Vérifiez votre réseau et réessayez.';

  @override
  String get uiServerSlow =>
      'Le serveur a mis trop de temps à répondre. Réessayez.';

  @override
  String get uiNoSession =>
      'Le serveur n\'a pas renvoyé de session. Réessayez.';

  @override
  String get uiSignIn => 'Se connecter';

  @override
  String get uiWelcome => 'Bienvenue !';

  @override
  String get uiForgotPassword => 'Mot de passe oublié ?';

  @override
  String get uiNotAMember => 'Pas encore membre ? ';

  @override
  String get uiRegisterNow => 'S\'inscrire';

  @override
  String get uiAlreadyHaveAccount => 'Vous avez déjà un compte ? ';

  @override
  String get uiCreateAnAccount => 'Créer un compte';

  @override
  String get uiEnterDetails => 'Saisissez vos informations pour commencer';

  @override
  String get uiContinueAsGuest => 'Continuer en tant qu\'invité';

  @override
  String get uiOrContinueWith => 'Ou continuer avec';

  @override
  String get uiKeepBrowsing => 'Continuer à naviguer';

  @override
  String get uiStaySignedIn => 'Rester connecté';

  @override
  String get uiVerifyAccount => 'Vérifier le compte';

  @override
  String get uiEnterCode => 'SAISISSEZ LE CODE À 6 CHIFFRES';

  @override
  String get uiResendCode => 'Renvoyer le code';

  @override
  String get uiUseDifferentEmail => 'Utiliser une autre adresse e-mail';

  @override
  String get uiBackToLogin => 'Retour à la connexion';

  @override
  String get uiAvailableBalance => 'Solde disponible';

  @override
  String get uiCurrentBalance => 'Solde actuel';

  @override
  String get uiAddFunds => 'Ajouter des fonds';

  @override
  String get uiTransactions => 'Transactions';

  @override
  String get uiTransactionDetails => 'Détails de la transaction';

  @override
  String get uiTransactionId => 'ID de transaction';

  @override
  String get uiNoTransactions => 'Vos transactions apparaîtront ici.';

  @override
  String get uiThisMonth => 'Ce mois-ci';

  @override
  String get uiPaidFor => 'Payé pour';

  @override
  String get uiPayWith => 'Payer avec';

  @override
  String get uiNewCard => 'Nouvelle carte';

  @override
  String get uiAddCard => 'Ajouter une carte';

  @override
  String get uiCreditDebitCard => 'Carte bancaire';

  @override
  String get uiCardHolder => 'TITULAIRE DE LA CARTE';

  @override
  String get uiSavePaymentMethod => 'Enregistrer le moyen de paiement';

  @override
  String get uiManagePaymentMethods => 'Gérer les moyens de paiement';

  @override
  String get uiRemoveCard => 'Supprimer la carte ?';

  @override
  String get uiWalletPayHint =>
      'Payez vos réservations directement depuis votre portefeuille';

  @override
  String get uiBookingSummary => 'Récapitulatif de la réservation';

  @override
  String get uiCostBreakdown => 'Détail des coûts';

  @override
  String get uiTotalAmount => 'Montant total';

  @override
  String get uiTaskId => 'ID de la mission';

  @override
  String get uiPerHour => 'par heure';

  @override
  String get uiServiceLocation => 'Lieu de la prestation';

  @override
  String get uiCertifications => 'Certifications';

  @override
  String get uiJobsTogether => 'Missions ensemble';

  @override
  String get uiShowMoreTaskers => 'Afficher plus de prestataires';

  @override
  String get uiNoSavedTaskers => 'Aucun prestataire favori';

  @override
  String get uiTrustedPeople =>
      'Les personnes de confiance, prêtes à être réservées';

  @override
  String get uiViewTask => 'Voir la mission';

  @override
  String get uiAboutToStart => 'Sur le point de commencer';

  @override
  String get uiApproveFinished => 'Approuver la mission terminée';

  @override
  String get uiTimerStopped =>
      'Le minuteur est arrêté. Approuvez quand vous êtes satisfait.';

  @override
  String get uiTimerLoading => 'Le minuteur s\'affichera ici une fois chargé.';

  @override
  String get uiCheckWorkCode =>
      'Vérifiez le travail, puis partagez le code de fin';

  @override
  String get uiNoMessages => 'Pas encore de messages.';

  @override
  String get uiMessage => 'Message';

  @override
  String get uiVoiceCall => 'Appel vocal';

  @override
  String get uiVideoCall => 'Appel vidéo';

  @override
  String get uiAvailableToDiscuss => 'Disponible pour discuter des détails';

  @override
  String get uiCloseRequest => 'Fermer la demande';

  @override
  String get uiProblemSolved => 'Mon problème est résolu — fermer la demande';

  @override
  String get uiCloseRequestHint =>
      'Faites-le une fois votre problème résolu. Vous pourrez la rouvrir.';

  @override
  String get uiSendScreenshots => 'Envoyer des captures ou des photos';

  @override
  String get uiAddScreenshots => 'Ajouter des captures ou des photos';

  @override
  String get uiUpToFive => 'Jusqu\'à 5 à la fois.';

  @override
  String get uiNoComments => 'Aucun commentaire pour le moment.';

  @override
  String get uiSendComment => 'Envoyer le commentaire';

  @override
  String get uiAppealDecision => 'Faire appel de la décision';

  @override
  String get uiWhyReview => 'Pourquoi la décision doit-elle être réexaminée ?';

  @override
  String get uiWithdraw => 'Retirer';

  @override
  String get uiWithdrawDispute => 'Retirer le litige';

  @override
  String get uiWithdrawDisputeQ => 'Retirer ce litige ?';

  @override
  String get uiWithdrawRequest => 'Retirer la demande';

  @override
  String get uiWithdrawRequestQ => 'Retirer cette demande ?';

  @override
  String get uiKeepIt => 'Le garder';

  @override
  String get uiContactSupportBooking =>
      'Contacter l\'assistance à propos de cette réservation';

  @override
  String get uiMarkAllRead => 'Tout marquer comme lu';

  @override
  String get uiWhereHelp => 'Où avez-vous besoin d\'aide ?';

  @override
  String get uiLocationWhy =>
      'Nous l\'utilisons pour trouver les prestataires les plus proches';

  @override
  String get uiUseCurrentLocation => 'Utiliser ma position actuelle';

  @override
  String get uiFastestWay =>
      'Le moyen le plus rapide de voir les prestataires près de vous';

  @override
  String get uiJustThisBooking => 'Uniquement pour cette réservation';

  @override
  String get uiRenameAddress => 'Renommer l\'adresse';

  @override
  String get uiAddNew => '+ Ajouter';

  @override
  String get uiLatacheMember => 'Membre Latache';

  @override
  String get uiNoSlotsThatDay =>
      'Aucune disponibilité ce jour-là — essayez une autre date.';

  @override
  String get uiSavedTaskersHint =>
      'Appuyez sur le cœur d\'un prestataire qui vous plaît : il vous attendra ici, prêt à être réservé sans recherche.';

  @override
  String get uiNothingHereYet =>
      'Rien à afficher pour le moment. Tirez vers le bas pour réessayer.';

  @override
  String get uiNoTaskersMatch =>
      'Aucun prestataire ne correspond à ces filtres. Élargissez la distance ou le prix.';

  @override
  String get uiRatingsNote =>
      'Les notes sont filtrées sur les résultats déjà chargés, le nombre peut donc être inférieur au total.';

  @override
  String get uiNoConversations =>
      'Aucune conversation. Écrivez à un prestataire depuis son profil ou une réservation et elle apparaîtra ici.';

  @override
  String get uiResetEmailHint =>
      'Saisissez l\'e-mail de votre compte et nous vous enverrons un code à 6 chiffres.';

  @override
  String get uiGuestHint =>
      'Vous pouvez continuer à parcourir les services et les prestataires sans compte. La réservation, les messages et le portefeuille en nécessitent un.';

  @override
  String get uiDescribeProblem =>
      'Décrivez le problème — ce qui était convenu et ce qui s\'est réellement passé.';

  @override
  String get uiWithdrawDisputeHint =>
      'L\'assistance cesse son examen et le blocage du paiement est levé.';

  @override
  String get uiPrivacyPlaceholder =>
      'Les changements de mot de passe et la double authentification seront ici.';

  @override
  String get uiAddressesHint =>
      'Nous utilisons vos adresses enregistrées pour aider les prestataires à vous trouver rapidement. Vous pouvez définir une adresse par défaut.';

  @override
  String get uiSupportIntro =>
      'Écrivez à l\'assistance Latache pour tout — une réservation, un paiement ou votre compte.';

  @override
  String get uiSupportFormIntro =>
      'Dites-nous ce qui ne va pas et un agent Latache vous répondra ici. Vous recevrez une notification.';

  @override
  String get uiCardsHint =>
      'Appuyez sur une carte pour la supprimer, ou maintenez pour en faire votre carte principale.';

  @override
  String get uiPaymentSecurityNote =>
      'Vos informations de paiement sont traitées en toute sécurité. Nous ne conservons pas les détails complets de la carte.';

  @override
  String get uiPendingNote =>
      'En attente signifie que le paiement est en cours de confirmation. Votre solde sera mis à jour.';

  @override
  String get uiFailedPaymentNote =>
      'Cela n\'a pas abouti et aucun montant n\'a été débité. Conservez la référence ci-dessus si vous contactez l\'assistance.';

  @override
  String get uiStripeFormNote =>
      'Vous saisirez la carte sur le formulaire sécurisé de Stripe. Latache ne voit jamais le numéro.';

  @override
  String get uiChargedViaStripe =>
      'Débité sur cette carte via Stripe. Votre banque peut vous demander de valider.';

  @override
  String get uiWalletTooLow =>
      'Le solde de votre portefeuille est insuffisant. Rechargez-le ou choisissez un autre moyen de paiement.';

  @override
  String get uiNoJobsPullDown =>
      'Aucune mission à afficher — tirez vers le bas dans l\'onglet Tâches.';

  @override
  String get uiDurationReviewNote =>
      'La mission a dépassé la durée autorisée. Rien n\'est débité tant que vous n\'approuvez pas.';

  @override
  String get uiPaidFromWalletNote =>
      'Payé depuis votre portefeuille Latache à l\'acceptation ; le temps supplémentaire à la fin';

  @override
  String get uiChargedToCardNote =>
      'Débité sur votre carte à l\'acceptation ; le temps supplémentaire à la fin';

  @override
  String get uiAddressSearchOff =>
      'La recherche d\'adresse n\'est pas configurée dans cette version.\nVous pouvez utiliser votre position actuelle.';

  @override
  String get uiPerHourShort => '/heure';

  @override
  String get uiForgotPasswordLower => 'Mot de passe oublié ?';

  @override
  String get uiNoOtherTimes => 'Aucun autre créneau ce jour-là.';

  @override
  String get uiPayUnsavedCard => 'Payer avec une carte non enregistrée';

  @override
  String get uiKeepAppOpen => 'Veuillez garder l\'application ouverte.';

  @override
  String get uiCouldNotLoadBooking =>
      'Impossible de charger la réservation correspondante.';

  @override
  String get uiAddressSearchOffShort =>
      'La recherche d\'adresse n\'est pas configurée dans cette version';

  @override
  String get uiAddressLabelHint => 'Maison, Bureau, Chez maman…';

  @override
  String get uiJobDescriptionHint =>
      'ex. Le robinet de la cuisine fuit et le meuble sous l\'évier est humide. Stationnement dans la rue.';

  @override
  String get uiCodeSentTo => 'Saisissez le code à 6 chiffres envoyé à';

  @override
  String uiMinimumCallout(String duration) {
    return 'Ce prestataire facture un déplacement minimum, l\'estimation couvre donc $duration.';
  }

  @override
  String uiReviewHelps(String name) {
    return 'Votre avis aide les autres clients à choisir et aide $name à se développer.';
  }

  @override
  String uiSupportRespondBy(String time) {
    return 'L\'assistance vise une réponse avant $time.';
  }

  @override
  String uiReportHoldsPayment(String name) {
    return 'L\'assistance Latache examine chaque signalement. Le paiement de $name pour cette mission est bloqué jusqu\'à résolution.';
  }

  @override
  String uiFollowOnMap(String day) {
    return 'Vous pourrez le suivre sur la carte dès son départ $day.';
  }

  @override
  String uiPayOrCash(String name) {
    return 'Payez l\'estimation pour confirmer la réservation, ou choisissez les espèces pour payer $name en personne une fois la mission terminée. $name pourra partir dès la confirmation.';
  }

  @override
  String get valEnterEmail => 'Veuillez saisir votre e-mail';

  @override
  String get valValidEmail => 'Veuillez saisir une adresse e-mail valide';

  @override
  String get valEnterPassword => 'Veuillez saisir votre mot de passe';

  @override
  String get valEnterAPassword => 'Veuillez saisir un mot de passe';

  @override
  String get valPasswordMin8 =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get valUseAtLeast8 => 'Utilisez au moins 8 caractères';

  @override
  String get valIncludeLetterNumberSpecial =>
      'Incluez une lettre, un chiffre et un caractère spécial';

  @override
  String get valEnterNewPassword => 'Veuillez saisir un nouveau mot de passe';

  @override
  String get valConfirmPassword => 'Veuillez confirmer votre mot de passe';

  @override
  String get valPasswordsMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get valFullCode => 'Veuillez saisir le code à 6 chiffres complet';

  @override
  String get valEnterFirstName => 'Veuillez saisir votre prénom';

  @override
  String get valEnterLastName => 'Veuillez saisir votre nom';

  @override
  String get valEnterPhone => 'Veuillez saisir votre numéro de téléphone';

  @override
  String get valPhoneTooShort => 'Le numéro de téléphone semble trop court';

  @override
  String get errInvalidPhoneNumber =>
      'Saisissez un numéro de téléphone valide pour le pays sélectionné.';

  @override
  String get valAcceptTerms => 'Veuillez accepter les conditions générales';

  @override
  String get uiTermsAndConditions => 'Conditions générales';

  @override
  String get uiPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get uiIAgreeToThe => 'J\'accepte les ';

  @override
  String get uiAndHaveReviewedThe => ' et j\'ai consulté la ';

  @override
  String uiWillOpenHere(String what) {
    return '$what s\'ouvrira ici';
  }

  @override
  String get uiNewCodeOnWay => 'Un nouveau code est en route';

  @override
  String uiResendCodeIn(String timer) {
    return 'Renvoyer le code dans $timer';
  }

  @override
  String get uiAccountVerified => 'Compte vérifié avec succès';

  @override
  String get uiCouldNotStartBrowsing =>
      'Impossible de commencer la navigation. Vérifiez votre connexion.';

  @override
  String uiAcceptedPayToConfirm(String name) {
    return '$name a accepté — payez pour confirmer';
  }

  @override
  String uiAcceptedYourRequest(String name) {
    return '$name a accepté votre demande';
  }

  @override
  String get uiRequestWithdrawnToast => 'Demande retirée';

  @override
  String get uiCouldNotWithdrawRequest => 'Impossible de retirer la demande';

  @override
  String get uiRequestWithdrawn => 'Demande retirée';

  @override
  String get uiRequestSent => 'Demande envoyée';

  @override
  String get uiRequestSentBang => 'Demande envoyée !';

  @override
  String get uiPaymentDue => 'Paiement à effectuer';

  @override
  String get uiAcceptedPaymentDue => 'Acceptée — paiement à effectuer';

  @override
  String get uiBookingConfirmedTitle => 'Réservation confirmée';

  @override
  String get uiBookingConfirmedBang => 'Réservation confirmée !';

  @override
  String uiSlotBackToCalendar(String name) {
    return 'Le créneau est revenu dans l\'agenda de $name';
  }

  @override
  String uiHasYourRequest(String name) {
    return 'En attente de l’acceptation de $name. Vous ne serez débité qu’après.';
  }

  @override
  String uiAcceptedChoosePay(String name) {
    return '$name a accepté. Choisissez le mode de paiement — carte, portefeuille ou espèces — pour confirmer la réservation.';
  }

  @override
  String uiAcceptedTaskBooked(String name) {
    return '$name a accepté — votre mission est réservée';
  }

  @override
  String uiMessageName(String name) {
    return 'Écrire à $name';
  }

  @override
  String uiBookingDetailsSentToChat(String name) {
    return 'Les détails de votre réservation ont été envoyés à $name dans le chat.';
  }

  @override
  String uiNothingMatchesQuery(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String uiShowingTaskersNear(String place) {
    return 'Prestataires près de $place';
  }

  @override
  String get uiSeeYourTasks => 'voir vos missions';

  @override
  String get uiMessageYourTaskers => 'écrire à vos prestataires';

  @override
  String get uiUseYourWallet => 'utiliser votre portefeuille';

  @override
  String get uiSeeYourProfile => 'voir votre profil';

  @override
  String get uiFindingTaskersNearYou =>
      'Recherche de prestataires près de vous…';

  @override
  String get uiNoTaskersInAreaYet =>
      'Aucun prestataire ne travaille encore dans cette zone.';

  @override
  String get uiWelcomeToLatache => 'Bienvenue sur Latache';

  @override
  String uiWelcomeBackName(String name) {
    return 'Bon retour, $name';
  }

  @override
  String uiJobsCount(int count) {
    return '$count missions';
  }

  @override
  String uiKmAway(String km) {
    return '$km km';
  }

  @override
  String uiTasksDoneCount(int count) {
    return '$count missions réalisées';
  }

  @override
  String uiUpToPhotosPerRequest(int count) {
    return 'Jusqu\'à $count photos par demande';
  }

  @override
  String uiShowWhatNeedsDoing(String name, int room) {
    return 'Montrez à $name ce qu\'il y a à faire — jusqu\'à $room de plus.';
  }

  @override
  String get uiWordCamera => 'appareil photo';

  @override
  String get uiWordPhotos => 'photos';

  @override
  String get uiChoosePhotos => 'Choisir des photos';

  @override
  String uiCouldNotOpenWhat(String what) {
    return 'Latache n\'a pas pu ouvrir votre $what. Vérifiez l\'autorisation dans les Réglages.';
  }

  @override
  String get uiCouldNotOpenPhotos =>
      'Latache n\'a pas pu ouvrir vos photos. Vérifiez l\'autorisation dans les Réglages.';

  @override
  String get uiSwitchToNormalForDay =>
      'Passez en Normal pour choisir un autre jour.';

  @override
  String uiNoPublishedTimes(String name) {
    return '$name n\'a pas encore publié d\'horaires.';
  }

  @override
  String get uiPickDateToSeeTimes =>
      'Choisissez une date pour voir les horaires libres.';

  @override
  String uiTimesShownIn(String zone) {
    return 'Horaires affichés en $zone';
  }

  @override
  String uiTellWhatJobInvolves(String name) {
    return 'Expliquez à $name ce qu\'implique la mission. Les photos l\'aident à la voir avant d\'arriver.';
  }

  @override
  String get uiServiceLocationTitle => 'Lieu du service';

  @override
  String get uiTaskDetailsLabel => 'Détails de la mission';

  @override
  String get uiSelectDate => 'Date disponible';

  @override
  String get uiSelectTime => 'Heure disponible';

  @override
  String get uiChooseAnAddress => 'Choisir une adresse';

  @override
  String get uiPhotoDidNotUpload => 'La photo n\'a pas été envoyée. Réessayer';

  @override
  String get uiPhotoUploading => 'Envoi de la photo';

  @override
  String get uiPhotoAdded => 'Photo ajoutée';

  @override
  String get uiRemoveFromSavedTaskers => 'Retirer des prestataires favoris';

  @override
  String get uiSaveTasker => 'Enregistrer le prestataire';

  @override
  String get uiRemovedFromSaved => 'Retiré de vos prestataires favoris';

  @override
  String uiNameRemovedFromSaved(String name) {
    return '$name retiré des favoris';
  }

  @override
  String get uiKeepForNextTime =>
      'Celui que vous gardez pour la prochaine fois';

  @override
  String get uiBookPeopleYouTrust =>
      'Réservez à nouveau ceux en qui vous avez confiance';

  @override
  String get uiSeeAll => 'Tout voir';

  @override
  String uiSeeAllCount(int total) {
    return 'Tout voir ($total)';
  }

  @override
  String get uiSendRequest => 'Envoyer la demande de réservation';

  @override
  String uiSendRequestWith(String label) {
    return 'Envoyer la demande de réservation · $label';
  }

  @override
  String get uiNoPaymentNow => 'Aucun paiement maintenant. ';

  @override
  String uiOnceAcceptsChoosePay(String name) {
    return 'Dès que $name accepte, vous choisissez carte, portefeuille ou espèces et payez pour confirmer la réservation.';
  }

  @override
  String get uiYourTaskerLower => 'votre prestataire';

  @override
  String get uiYourTasker => 'Votre prestataire';

  @override
  String get uiAnyTimeThatDay => 'N\'importe quand ce jour-là';

  @override
  String uiFromTime(String time) {
    return 'À partir de $time';
  }

  @override
  String get uiEarliestStart => 'Début au plus tôt';

  @override
  String get uiLatestFinish => 'Fin au plus tard';

  @override
  String get uiTaskCategory => 'Catégorie de mission';

  @override
  String get uiDistanceRadius => 'Rayon de distance';

  @override
  String get uiAllTaskers => 'Tous les prestataires';

  @override
  String get uiAvailableTaskers => 'Prestataires disponibles';

  @override
  String get uiMoreFilters => 'Plus de filtres';

  @override
  String get uiOnRequest => 'Sur demande';

  @override
  String get uiWorksIn => 'Travaille à';

  @override
  String get uiWorkPhotos => 'Photos de travaux';

  @override
  String uiUpToPhotosPerMessage(int count) {
    return 'Jusqu\'à $count photos par message';
  }

  @override
  String uiShowTheJob(int room) {
    return 'Montrez la mission — jusqu\'à $room de plus.';
  }

  @override
  String uiShowNameTheJob(String name, int room) {
    return 'Montrez la mission à $name — jusqu\'à $room de plus.';
  }

  @override
  String get uiOnlineStatus => 'En ligne';

  @override
  String uiLastSeen(String time) {
    return 'Vu $time';
  }

  @override
  String uiNotAvailableYet(String what) {
    return '$what n\'est pas encore disponible';
  }

  @override
  String get uiNotSent => 'Non envoyé';

  @override
  String get uiNotSentTapRetry => 'Non envoyé · Touchez pour réessayer';

  @override
  String get uiTypeAMessage => 'Écrivez un message…';

  @override
  String get uiAddACaption => 'Ajouter une légende…';

  @override
  String uiRemovePhotoNumber(int index) {
    return 'Retirer la photo $index';
  }

  @override
  String get uiBookingChat => 'Chat de réservation';

  @override
  String get uiConversationOptions => 'Options de conversation';

  @override
  String uiShowWhatWentWrong(int room) {
    return 'Montrez ce qui n\'a pas marché — jusqu\'à $room de plus.';
  }

  @override
  String get uiProblemNotReported =>
      'Le problème n\'a pas pu être signalé. Veuillez réessayer.';

  @override
  String uiAtLeastChars(int count) {
    return 'Au moins $count caractères';
  }

  @override
  String uiProposedResolution(String type) {
    return 'Résolution proposée : $type';
  }

  @override
  String uiDecisionLabel(String type) {
    return 'Décision : $type';
  }

  @override
  String uiRefundOf(String amount) {
    return 'Remboursement de $amount';
  }

  @override
  String uiPleaseRespondBy(String time) {
    return 'Merci de répondre avant $time.';
  }

  @override
  String get uiYouAcceptedResolution => 'Vous avez accepté cette résolution.';

  @override
  String get uiYouDeclinedResolution => 'Vous avez refusé cette résolution.';

  @override
  String get uiYourRatingOfHandling =>
      'Votre évaluation de la façon dont cela a été traité';

  @override
  String get uiHowDidWeHandle => 'Comment avons-nous géré cela ?';

  @override
  String get notifCategoryAll => 'Tout';

  @override
  String get notifCategoryPayments => 'Paiements';

  @override
  String get notifCategorySystem => 'Système';

  @override
  String get uiNothingToCatchUp => 'Rien de nouveau pour l\'instant.';

  @override
  String uiNothingHereUnder(String category) {
    return 'Rien ici sous $category.';
  }

  @override
  String get uiChangeProfilePhoto => 'Changer la photo de profil';

  @override
  String get uiSelectDateOfBirth => 'Choisissez votre date de naissance';

  @override
  String get uiFullName => 'Nom complet';

  @override
  String get uiEmailAddress => 'Adresse e-mail';

  @override
  String get uiEmailCannotChange =>
      'Votre adresse e-mail ne peut pas être modifiée.';

  @override
  String get uiPhoneNumber => 'Numéro de téléphone';

  @override
  String get uiBio => 'Bio';

  @override
  String get uiBioHint => 'Parlez un peu de vous';

  @override
  String get uiYourFavouriteTaskers => 'Vos prestataires favoris';

  @override
  String get uiTapHeartToSave =>
      'Touchez le cœur sur un prestataire pour l\'enregistrer';

  @override
  String get uiStoreReviewPrompt =>
      'L\'invitation à noter l\'app s\'ouvrira ici.';

  @override
  String get uiUploadingPhoto => 'Envoi de la photo…';

  @override
  String uiUpToMore(int room) {
    return 'Jusqu\'à $room de plus.';
  }

  @override
  String get uiRequestNotSent =>
      'Votre demande n\'a pas pu être envoyée. Veuillez réessayer.';

  @override
  String uiAboutYourBooking(String label) {
    return 'À propos de votre réservation : $label';
  }

  @override
  String get uiWhatHappenedHint =>
      'Ce qui s\'est passé, et ce que vous attendiez.';

  @override
  String get uiSupportWaitingReply => 'L\'assistance attend votre réponse.';

  @override
  String get uiRequestFinished => 'Cette demande est terminée.';

  @override
  String uiAgentIsOnIt(String name) {
    return '$name, de l\'assistance Latache, s\'en occupe.';
  }

  @override
  String get uiAgentWillReplySoon =>
      'Un agent répondra bientôt. Vous recevrez une notification.';

  @override
  String get uiLatacheSupport => 'Assistance Latache';

  @override
  String uiNameSupport(String name) {
    return '$name · Assistance';
  }

  @override
  String get uiYourRatingOfHelp => 'Votre évaluation de cette aide';

  @override
  String get uiHowDidSupportDo =>
      'Comment l\'assistance s\'en est-elle sortie ?';

  @override
  String uiWhatCopied(String what) {
    return '$what copié';
  }

  @override
  String uiCopyWhat(String what) {
    return 'Copier $what';
  }

  @override
  String get uiIntoYourWallet => 'Vers votre portefeuille';

  @override
  String get uiOutOfYourWallet => 'Depuis votre portefeuille';

  @override
  String get uiViewAll => 'Tout voir';

  @override
  String get uiPreparingPayment => 'Préparation de votre paiement…';

  @override
  String get uiConfirmingPayment => 'Confirmation de votre paiement…';

  @override
  String uiChargingCard(String card) {
    return 'Débit de $card…';
  }

  @override
  String get uiUpdatingBalance => 'Mise à jour de votre solde…';

  @override
  String get uiSavedCards => 'Cartes enregistrées';

  @override
  String get uiContinueToCardDetails =>
      'Continuer vers les détails de la carte';

  @override
  String uiPayAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String uiAddingToWallet(String amount, String status) {
    return 'Ajout de $amount à votre portefeuille. $status';
  }

  @override
  String get uiCardholderName => 'Nom du titulaire';

  @override
  String get uiCardDetails => 'Détails de la carte';

  @override
  String get uiYourCards => 'Vos cartes';

  @override
  String get disputeCatPoorQuality => 'Travail de mauvaise qualité';

  @override
  String get disputeCatMissedAppointment => 'Le prestataire n\'est pas venu';

  @override
  String get disputeCatOvercharged => 'J\'ai été surfacturé';

  @override
  String get disputeCatUnprofessional => 'Comportement non professionnel';

  @override
  String get disputeCatMisbehaved => 'Mauvaise conduite';

  @override
  String get disputeCatSafety => 'Problème de sécurité';

  @override
  String get disputeCatScopeChange =>
      'La mission différait de ce qui était convenu';

  @override
  String get disputeCatPayment => 'Problème de paiement';

  @override
  String get disputeCatOther => 'Autre chose';

  @override
  String uiRateName(String name) {
    return 'Évaluer $name';
  }

  @override
  String get uiYourReview => 'Votre avis';

  @override
  String get uiHowWasTheJob =>
      'Comment s\'est passée la mission ? Votre avis aide les autres à choisir.';

  @override
  String get uiWriteAReview => 'Écrire un avis';

  @override
  String get uiEditReview => 'Modifier l\'avis';

  @override
  String uiDisputeLabel(String category) {
    return 'Litige : $category';
  }

  @override
  String get uiSupportLookingInto =>
      'L\'assistance examine la situation. Touchez pour suivre.';

  @override
  String get uiTapToSeeResolved =>
      'Touchez pour voir comment cela a été résolu.';

  @override
  String get uiTaskDetailsTitle => 'Détails de la mission';

  @override
  String uiSuggestedNewTime(String name) {
    return '$name a proposé un nouvel horaire';
  }

  @override
  String uiWaitingToAccept(String name) {
    return 'En attente de l\'acceptation de $name';
  }

  @override
  String uiNothingChargedNow(String name) {
    return 'Rien n\'est débité maintenant. Dès que $name accepte, vous choisissez le mode de paiement — carte, portefeuille ou espèces. Vous pouvez lui écrire en attendant.';
  }

  @override
  String uiAcceptedChooseHowToPay(String name) {
    return '$name a accepté — choisissez le mode de paiement';
  }

  @override
  String uiEstimateCoversExtra(String duration) {
    return 'L\'estimation couvre $duration ; tout temps supplémentaire est facturé à la fin.';
  }

  @override
  String uiChooseByOrCancelled(String time) {
    return 'Choisissez avant $time, sinon la réservation est annulée et rien ne vous est débité.';
  }

  @override
  String uiNameIsBooked(String name) {
    return '$name est réservé';
  }

  @override
  String uiNameFinishedJob(String name) {
    return '$name a terminé la mission';
  }

  @override
  String get uiCheckAndApprove =>
      'Vérifiez le travail et validez-le pour terminer la mission.';

  @override
  String uiCheckAndApproveBy(String time) {
    return 'Vérifiez le travail et validez-le. Il est validé automatiquement le $time si vous ne faites rien.';
  }

  @override
  String get uiYouCancelledBooking => 'Vous avez annulé cette réservation';

  @override
  String uiNameCancelledBooking(String name) {
    return '$name a annulé cette réservation';
  }

  @override
  String get uiCancelledPaymentLate =>
      'Annulée — le paiement n\'a pas été effectué à temps';

  @override
  String get uiRequestExpired => 'Cette demande a expiré';

  @override
  String get uiBookingWasCancelled => 'Cette réservation a été annulée';

  @override
  String uiNameHasArrived(String name) {
    return '$name est arrivé';
  }

  @override
  String uiNameIsOnTheWay(String name) {
    return '$name est en route';
  }

  @override
  String get uiLivePositionSoon =>
      'Sa position en direct s\'affichera ici dès réception.';

  @override
  String uiWaitingArrivalPhoto(String name) {
    return 'En attente de la photo d\'arrivée de $name';
  }

  @override
  String get uiShareStartCode => 'Partager le code de démarrage';

  @override
  String uiPhotographsFrontDoor(String name) {
    return '$name photographie d\'abord votre porte d\'entrée. Vous pourrez ensuite créer le code qui lance son chrono.';
  }

  @override
  String uiCheckPhotoGiveCode(String name) {
    return 'Vérifiez que la photo est bien votre porte, puis donnez le code à $name. Le chrono ne démarre qu\'à la saisie.';
  }

  @override
  String uiFrontDoorAt(String time) {
    return 'Porte d\'entrée · $time';
  }

  @override
  String get uiShowNewStartCode => 'Afficher un nouveau code de démarrage';

  @override
  String get uiGetStartCode => 'Obtenir le code de démarrage';

  @override
  String uiStartsTimerWhenWork(String name) {
    return '$name lance le chrono au début du travail.';
  }

  @override
  String uiTimerStoppedGiveCode(String name) {
    return 'Le chrono est arrêté. Quand tout vous convient, donnez à $name le code de fin — c\'est à ce moment que le débit final a lieu.';
  }

  @override
  String uiFinishedWorkAt(String time) {
    return 'Travail terminé · $time';
  }

  @override
  String get uiApproveExtraTime => 'Valider le temps supplémentaire';

  @override
  String uiApproveAndPay(String amount) {
    return 'Valider et payer $amount';
  }

  @override
  String get uiTopUpWallet => 'Recharger le portefeuille';

  @override
  String get uiAddACard => 'Ajouter une carte';

  @override
  String get uiConfirmPayment => 'Confirmer le paiement';

  @override
  String get uiRetryPayment => 'Réessayer le paiement';

  @override
  String uiPaidThanks(String total) {
    return '$total payé. Merci d\'avoir réservé avec Latache.';
  }

  @override
  String uiPayInCash(String name, String total) {
    return 'Payez $total à $name en espèces.';
  }

  @override
  String uiPaidInCash(String total) {
    return '$total payé en espèces.';
  }

  @override
  String uiPaymentProcessing(String total) {
    return 'Votre paiement de $total est en cours de traitement.';
  }

  @override
  String get uiBankNeedsConfirm =>
      'Votre banque demande de confirmer le paiement.';

  @override
  String get uiPaymentDidNotGoThrough => 'Le paiement n\'a pas abouti.';

  @override
  String get uiPaymentOnHoldDispute =>
      'Le paiement est suspendu pendant l\'examen du litige.';

  @override
  String uiReasonStillToPay(String reason, String total) {
    return '$reason. $total reste à payer.';
  }

  @override
  String uiWalletDoesNotCover(String total) {
    return 'Votre portefeuille ne couvre pas $total. Rechargez-le pour terminer le paiement.';
  }

  @override
  String uiNoCardSaved(String total) {
    return 'Aucune carte enregistrée pour débiter $total. Ajoutez-en une pour terminer le paiement.';
  }

  @override
  String get uiRefunded => 'Remboursé.';

  @override
  String get uiPartlyRefunded => 'Partiellement remboursé.';

  @override
  String get uiFinalChargePreparing => 'Le débit final est en préparation.';

  @override
  String uiRequestSentTo(String name) {
    return 'Demande envoyée à $name';
  }

  @override
  String uiAcceptedPaymentDueName(String name) {
    return '$name a accepté — paiement à effectuer';
  }

  @override
  String uiNameIsWorking(String name) {
    return '$name travaille';
  }

  @override
  String get uiReadyForApproval => 'En attente de votre validation';

  @override
  String get uiJobCompleteShort => 'Mission terminée';

  @override
  String get uiUnderReviewShort => 'En cours d\'examen';

  @override
  String uiCallName(String name) {
    return 'Appeler $name';
  }

  @override
  String get uiPaidWord => 'Payé';

  @override
  String get uiActionNeeded => 'Action requise';

  @override
  String get uiPendingWord => 'En attente';

  @override
  String get uiTax => 'Taxe';

  @override
  String get uiTaxIncluded => 'Taxe (incluse)';

  @override
  String get uiTotalCharged => 'Total débité';

  @override
  String get uiEstimatedTotal => 'Total estimé';

  @override
  String get uiPaidInCashToTasker => 'Payé en espèces à votre prestataire';

  @override
  String get uiChoosePayOnAccept =>
      'Vous choisissez le mode de paiement dès que le prestataire accepte';

  @override
  String uiMinutesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String uiHoursWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String uiOverAuthorisedApproving(
    String extra,
    String authorised,
    String charge,
  ) {
    return '$extra au-delà des $authorised que vous avez autorisées. Valider débite $charge.';
  }

  @override
  String uiOverAuthorised(String over) {
    return '$over au-delà du temps que vous avez autorisé.';
  }

  @override
  String uiOverAuthorisedAbout(String over, String cost) {
    return '$over au-delà du temps que vous avez autorisé — environ $cost de plus, hors frais et taxes.';
  }

  @override
  String uiNeedsMoreTime(String name, String duration) {
    return '$name a besoin de $duration de plus';
  }

  @override
  String get uiApprovingAddsTime =>
      'Valider ajoute ce temps à ce qui vous sera facturé à la fin.';

  @override
  String uiApprovingAboutCost(String cost) {
    return 'Cela représente environ $cost de plus sur votre facture finale. Vous êtes facturé pour le temps réellement travaillé.';
  }

  @override
  String uiLetsKeepWorking(String name) {
    return 'Permet à $name de continuer au-delà du temps réservé. Rien n\'est débité maintenant — vous ne payez que le temps réellement travaillé.';
  }

  @override
  String uiRatePerHour(String rate) {
    return 'Tarif : $rate/h';
  }

  @override
  String uiAddMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count minutes',
      one: 'Ajouter 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get uiReasonPlansChanged => 'Mes plans ont changé';

  @override
  String get uiReasonWrongTime => 'J\'ai réservé le mauvais horaire';

  @override
  String get uiReasonFoundSomeoneElse => 'J\'ai trouvé quelqu\'un d\'autre';

  @override
  String get uiReasonNoLongerNeeded => 'La mission n\'est plus nécessaire';

  @override
  String get uiWithdrawThisRequestQ => 'Retirer cette demande ?';

  @override
  String get uiCancelThisBookingQ => 'Annuler cette réservation ?';

  @override
  String uiToldStraightAway(String name) {
    return '$name est averti immédiatement, et le créneau retourne dans son agenda.';
  }

  @override
  String get uiCancelBooking => 'Annuler la réservation';

  @override
  String get uiKeepRequest => 'Garder la demande';

  @override
  String get uiKeepBooking => 'Garder la réservation';

  @override
  String uiCouldNotLoadCalendar(String name) {
    return 'Impossible de charger l\'agenda de $name';
  }

  @override
  String uiPickAnotherSlot(String name) {
    return 'Choisissez un autre créneau libre. $name confirme le nouvel horaire avant qu\'il soit réservé.';
  }

  @override
  String uiStarsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étoiles',
      one: '1 étoile',
    );
    return '$_temp0';
  }

  @override
  String get uiRatingPoor => 'Médiocre';

  @override
  String get uiRatingCouldBeBetter => 'Peut mieux faire';

  @override
  String get uiRatingGood => 'Bien';

  @override
  String get uiRatingGreat => 'Très bien';

  @override
  String get uiRatingExcellent => 'Excellent';

  @override
  String uiHowDidNameDo(String name) {
    return 'Comment $name s\'en est-il sorti ?';
  }

  @override
  String get uiSubmitReview => 'Envoyer l\'avis';

  @override
  String get uiUpdateReview => 'Mettre à jour l\'avis';

  @override
  String get uiStepRequested => 'Demandé';

  @override
  String get uiStepAccepted => 'Accepté';

  @override
  String get uiStepOnTheWay => 'En route';

  @override
  String get uiStepArrived => 'Arrivé';

  @override
  String get uiStepWorking => 'En cours';

  @override
  String get uiStepDone => 'Terminé';

  @override
  String uiPastAuthorised(String authorised) {
    return 'Au-delà des $authorised que vous avez autorisées. Le temps supplémentaire nécessite votre validation avant d\'être facturé.';
  }

  @override
  String uiMinutesAuthorised(String authorised) {
    return '$authorised autorisées';
  }

  @override
  String get uiTimerRunning => 'En cours';

  @override
  String get uiTimerPaused => 'En pause';

  @override
  String get uiTimerStoppedWord => 'Arrêté';

  @override
  String get uiTimerNotStarted => 'Non démarré';

  @override
  String get uiCodeExpired => 'Ce code a expiré';

  @override
  String uiReadCodeTo(String name) {
    return 'Lisez ce code à $name';
  }

  @override
  String uiExpiresIn(String time) {
    return 'Expire dans $time';
  }

  @override
  String get uiConfirmPayInCash => 'Confirmer — payer en espèces';

  @override
  String get uiPayNow => 'Payer maintenant';

  @override
  String get uiLatacheWallet => 'Portefeuille Latache';

  @override
  String get uiCashWord => 'Espèces';

  @override
  String get uiPayTaskerInPerson =>
      'Payez votre prestataire en personne à la fin de la mission';

  @override
  String uiBookNameAgain(String name) {
    return 'Réserver $name à nouveau';
  }

  @override
  String get uiOneJobBooked =>
      'La seule mission que vous avez réservée avec lui';

  @override
  String get uiEveryJobBooked => 'Toutes les missions réservées avec lui';

  @override
  String get uiBookATasker => 'réserver un prestataire';

  @override
  String uiHiredOnceLast(String date) {
    return 'Engagé une fois · dernière le $date';
  }

  @override
  String uiHiredTimesLast(int times, String date) {
    return 'Engagé $times fois · dernière le $date';
  }

  @override
  String uiEditingBookingHere(String service, String name) {
    return 'La modification de la réservation $service avec $name se fera ici.';
  }

  @override
  String uiTrackName(String name) {
    return 'Suivre $name';
  }

  @override
  String uiTrackingOpensOnAccept(String name) {
    return 'Le suivi s\'ouvre dès que $name accepte.';
  }

  @override
  String chatLockedNoBooking(String name) {
    return 'Vous pourrez écrire à $name pendant une réservation active ensemble.';
  }

  @override
  String chatLockedPending(String name) {
    return 'La messagerie s\'ouvre quand $name accepte et que la réservation est confirmée.';
  }

  @override
  String chatLockedEnded(String name) {
    return 'Cette réservation est terminée. Vous pourrez écrire à $name lors de votre prochaine réservation.';
  }

  @override
  String uiChatTrackingOpenOnAccept(String name) {
    return 'Messages et suivi s\'ouvrent quand $name accepte.';
  }

  @override
  String uiUpcomingTasksPosition(int index, int total) {
    return 'Missions à venir, $index sur $total';
  }

  @override
  String uiWithName(String name) {
    return 'Avec $name';
  }

  @override
  String uiCompletedOnDate(String date) {
    return 'Terminé le $date';
  }

  @override
  String uiRatePerHourShortValue(String rate) {
    return '$rate/h';
  }

  @override
  String get uiMute => 'Couper le micro';

  @override
  String get uiUnmute => 'Activer le micro';

  @override
  String get uiCameraOn => 'Caméra';

  @override
  String get uiCameraOff => 'Caméra éteinte';

  @override
  String get uiEndCall => 'Terminer';

  @override
  String uiNameAccepts(String name) {
    return '$name accepte';
  }

  @override
  String get uiTrailToday =>
      'Voici ce qui se passe sur votre parcours aujourd\'hui';

  @override
  String get uiAbout => 'À propos';

  @override
  String get uiSkills => 'Compétences';

  @override
  String get uiAvailability => 'Disponibilité';

  @override
  String get uiRatings => 'Évaluations';

  @override
  String get uiEnterSixDigitCode => 'SAISISSEZ LE CODE À 6 CHIFFRES';

  @override
  String get uiNewPasswordLabel => 'NOUVEAU MOT DE PASSE';

  @override
  String get uiGroupNew => 'Nouveau';

  @override
  String get uiGroupEarlier => 'Plus tôt';

  @override
  String uiDurationBooked(String duration) {
    return '$duration réservées';
  }

  @override
  String uiMinAdded(int minutes) {
    return '(+$minutes min ajoutées)';
  }

  @override
  String get errConnectionDropped => 'La connexion a été perdue';

  @override
  String get errCallsNeedConnection =>
      'Les appels nécessitent une connexion active. Vérifiez votre connexion et réessayez.';

  @override
  String get errCallNotStarted => 'L\'appel n\'a pas pu être lancé.';

  @override
  String get errAllowCameraMic =>
      'Autorisez l\'accès à la caméra et au micro pour Latache dans les Réglages pour passer des appels vidéo.';

  @override
  String get errAllowMic =>
      'Autorisez l\'accès au micro pour Latache dans les Réglages pour passer des appels.';

  @override
  String get errCallEnded => 'Cet appel est terminé.';

  @override
  String get errCallNotConnect => 'L\'appel n\'a pas pu aboutir.';

  @override
  String get errPhotoNotUploaded => 'Une photo n\'a pas pu être envoyée';

  @override
  String get errCouldNotLoadTimes =>
      'Impossible de charger les horaires disponibles';

  @override
  String get errChooseLocationFirst =>
      'Choisissez d\'abord où vous avez besoin du prestataire';

  @override
  String get errPickDateTimeFirst =>
      'Choisissez d\'abord une date et un créneau';

  @override
  String get errPhotoDidNotUploadRetry =>
      'Une photo n\'a pas été envoyée — touchez-la pour réessayer, ou retirez-la';

  @override
  String get errCouldNotPrice =>
      'Nous n\'avons pas pu chiffrer cette réservation. Veuillez réessayer.';

  @override
  String get errCouldNotRefreshPrice => 'Impossible d\'actualiser le prix';

  @override
  String get errCouldNotSendRequest => 'Impossible d\'envoyer votre demande';

  @override
  String get uiSetYourLocation => 'Définir votre position';

  @override
  String get errCouldNotLoadCategories =>
      'Impossible de charger les catégories de services';

  @override
  String get errCouldNotLoadTaskersNearby =>
      'Impossible de charger les prestataires près de vous';

  @override
  String get errCouldNotLoadMoreTaskers =>
      'Impossible de charger plus de prestataires';

  @override
  String get errCouldNotRefreshSaved =>
      'Impossible d\'actualiser vos prestataires favoris';

  @override
  String get errCouldNotLoadMoreSaved =>
      'Impossible de charger plus de prestataires favoris';

  @override
  String get errCouldNotSaveTasker =>
      'Impossible d\'enregistrer ce prestataire';

  @override
  String get errCouldNotRemoveTasker => 'Impossible de retirer ce prestataire';

  @override
  String get errCouldNotLoadTasker => 'Impossible de charger ce prestataire';

  @override
  String get errCouldNotLoadReviews => 'Impossible de charger les avis';

  @override
  String get errAddressSearchNotConfigured =>
      'La recherche d\'adresse n\'est pas configurée dans cette version';

  @override
  String get errCouldNotSearchAddress =>
      'Impossible de rechercher cette adresse';

  @override
  String get errCouldNotOpenAddress => 'Impossible d\'ouvrir cette adresse';

  @override
  String get errCouldNotReadLocation =>
      'Impossible de lire votre position actuelle';

  @override
  String get errCouldNotLoadMessages => 'Impossible de charger vos messages';

  @override
  String get errCouldNotLoadMoreMessages =>
      'Impossible de charger plus de messages';

  @override
  String get errCouldNotLoadConversation =>
      'Impossible de charger cette conversation';

  @override
  String get errCouldNotLoadOlderMessages =>
      'Impossible de charger les messages plus anciens';

  @override
  String get errCouldNotSendMessage => 'Impossible d\'envoyer ce message';

  @override
  String errCouldNotSendPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossible d\'envoyer ces photos',
      one: 'Impossible d\'envoyer cette photo',
    );
    return '$_temp0';
  }

  @override
  String get okResetCodeOnWay =>
      'Si un compte éligible existe, un code de réinitialisation est en route.';

  @override
  String get okPasswordReset =>
      'Votre mot de passe a été réinitialisé. Veuillez vous connecter.';

  @override
  String get errNoSession =>
      'Le serveur n\'a pas renvoyé de session. Veuillez réessayer.';

  @override
  String get okAccountCreated => 'Compte créé avec succès';

  @override
  String get errDisputeNotLoaded => 'Ce litige n\'a pas pu être chargé.';

  @override
  String get errCouldNotSendComment =>
      'Impossible d\'envoyer votre commentaire';

  @override
  String get errCouldNotWithdrawDispute => 'Impossible de retirer le litige';

  @override
  String get errCouldNotSendAnswer => 'Impossible d\'envoyer votre réponse';

  @override
  String get errCouldNotSendAppeal => 'Impossible d\'envoyer le recours';

  @override
  String get errCouldNotAddPhotos => 'Impossible d\'ajouter vos photos';

  @override
  String get errCouldNotSaveRating =>
      'Impossible d\'enregistrer votre évaluation';

  @override
  String get okThanksForFeedback => 'Merci pour votre retour';

  @override
  String get errNameEmpty => 'Votre nom ne peut pas être vide';

  @override
  String get errCouldNotSaveProfile => 'Impossible d\'enregistrer votre profil';

  @override
  String get okProfilePhotoUpdated => 'Photo de profil mise à jour';

  @override
  String get errCouldNotUpdatePhoto =>
      'Impossible de mettre à jour votre photo';

  @override
  String get errCouldNotLoadAddresses =>
      'Impossible de charger vos adresses enregistrées';

  @override
  String get errCouldNotSetDefaultAddress =>
      'Impossible de définir cette adresse par défaut';

  @override
  String get errNoAddressToSave => 'Ce lieu n\'a pas d\'adresse à enregistrer';

  @override
  String get errCouldNotSaveAddress =>
      'Impossible d\'enregistrer cette adresse';

  @override
  String get errCouldNotRenameAddress => 'Impossible de renommer cette adresse';

  @override
  String get errCouldNotRemoveAddress =>
      'Impossible de supprimer cette adresse';

  @override
  String get errCouldNotLoadNotifications =>
      'Impossible de charger vos notifications';

  @override
  String get errCouldNotLoadMoreNotifications =>
      'Impossible de charger plus de notifications';

  @override
  String get errCouldNotMarkRead => 'Impossible de marquer comme lu';

  @override
  String get errCouldNotMarkAllRead => 'Impossible de tout marquer comme lu';

  @override
  String get errCouldNotSignOut => 'Impossible de vous déconnecter';

  @override
  String get errRequestNotLoaded => 'Cette demande n\'a pas pu être chargée.';

  @override
  String get errMessageNotSent => 'Votre message n\'a pas été envoyé';

  @override
  String get errCouldNotCloseRequest => 'Impossible de clôturer cette demande';

  @override
  String get errCouldNotReopenRequest => 'Impossible de rouvrir cette demande';

  @override
  String get errSupportRequestsNotLoaded =>
      'Vos demandes d\'assistance n\'ont pas pu être chargées.';

  @override
  String get errCouldNotLoadWallet =>
      'Impossible de charger votre portefeuille';

  @override
  String get errCouldNotLoadTransactions =>
      'Impossible de charger vos transactions';

  @override
  String get errEnterAmount => 'Saisissez un montant à ajouter';

  @override
  String get errCouldNotAddFunds => 'Impossible d\'ajouter des fonds';

  @override
  String get errCouldNotChangePrimaryCard =>
      'Impossible de changer votre carte principale';

  @override
  String get errCouldNotRemoveCard => 'Impossible de supprimer cette carte';

  @override
  String get errFillCardDetails =>
      'Remplissez d\'abord les détails de la carte';

  @override
  String get errCouldNotSaveCard => 'Impossible d\'enregistrer cette carte';

  @override
  String get errTaskNotLoaded => 'Cette mission n\'a pas pu être chargée.';

  @override
  String get errWalletBalanceTooLow =>
      'Le solde de votre portefeuille est insuffisant pour cette réservation. Rechargez-le ou choisissez un autre mode de paiement.';

  @override
  String get errPaymentNotCompleted => 'Le paiement n\'a pas pu être effectué';

  @override
  String get errCouldNotCreateStartCode =>
      'Impossible de créer un code de démarrage';

  @override
  String get errCouldNotCreateCompletionCode =>
      'Impossible de créer un code de fin';

  @override
  String get errCouldNotApproveTask => 'Impossible de valider la mission';

  @override
  String get okTaskApproved => 'Mission validée — merci !';

  @override
  String get errCouldNotAddTime => 'Impossible d\'ajouter du temps';

  @override
  String get errCouldNotAnswerRequest => 'Impossible de répondre à la demande';

  @override
  String get okExtraTimeDeclined => 'Temps supplémentaire refusé';

  @override
  String get errCouldNotApproveExtraTime =>
      'Impossible de valider le temps supplémentaire';

  @override
  String get okExtraTimeApproved => 'Temps supplémentaire validé';

  @override
  String get errPaymentNotRetried => 'Le paiement n\'a pas pu être relancé';

  @override
  String get errCouldNotCancelBooking =>
      'Impossible d\'annuler cette réservation';

  @override
  String get errCouldNotMoveBooking =>
      'Impossible de déplacer cette réservation';

  @override
  String get okNewTimeSent => 'Nouvel horaire envoyé pour confirmation';

  @override
  String get errCouldNotAnswerProposal =>
      'Impossible de répondre à la proposition';

  @override
  String get okNewTimeAccepted => 'Nouvel horaire accepté';

  @override
  String get errCouldNotSaveReview => 'Impossible d\'enregistrer votre avis';

  @override
  String get okThanksForReview => 'Merci pour votre avis';

  @override
  String get errCouldNotLoadTasks => 'Impossible de charger vos missions';

  @override
  String get errCouldNotLoadMoreTasks =>
      'Impossible de charger plus de missions';

  @override
  String get errReminderCooldown =>
      'Vous avez déjà envoyé un rappel récemment. Réessayez dans un moment.';

  @override
  String get errCouldNotSendReminder => 'Impossible d\'envoyer le rappel';

  @override
  String okReminderSentTo(String name) {
    return 'Rappel envoyé à $name';
  }

  @override
  String get errCouldNotUpdateReview =>
      'Impossible de mettre à jour votre avis';

  @override
  String get errCouldNotVerifyAccount =>
      'Nous n\'avons pas pu vérifier votre compte. Veuillez réessayer.';

  @override
  String get errCouldNotResendCode =>
      'Nous n\'avons pas pu envoyer un nouveau code. Veuillez réessayer.';

  @override
  String get errTooManyAttempts =>
      'Trop de tentatives. Patientez une minute puis réessayez.';

  @override
  String get errUnexpectedResponse => 'Réponse inattendue du serveur.';

  @override
  String get errResetCodeNotSent =>
      'Nous n\'avons pas pu envoyer le code de réinitialisation. Veuillez réessayer.';

  @override
  String get errPasswordNotReset =>
      'Nous n\'avons pas pu réinitialiser votre mot de passe. Veuillez réessayer.';

  @override
  String get errTurnOnLocation =>
      'Activez les services de localisation pour utiliser votre position actuelle';

  @override
  String get errLocationDenied =>
      'L\'autorisation de localisation a été refusée';

  @override
  String get errLocationBlocked =>
      'La localisation est bloquée pour Latache. Activez-la dans les Réglages pour continuer.';

  @override
  String get errEnterAmountDot => 'Saisissez un montant à ajouter.';

  @override
  String get errGuestSessionFailed =>
      'Impossible de démarrer une session invité.';

  @override
  String get errPaymentNotCompletedDot =>
      'Le paiement n\'a pas pu être effectué.';

  @override
  String get errCardDeclinedTryAnotherOrAdd =>
      'Votre carte a été refusée. Essayez une autre carte ou ajoutez-en une nouvelle.';

  @override
  String get errCardDeclinedTryAnother =>
      'Votre carte a été refusée. Essayez une autre carte.';

  @override
  String get errCardNotSaved => 'La carte n\'a pas pu être enregistrée.';

  @override
  String get errBookingNotFound => 'Cette réservation n\'a pas été trouvée.';

  @override
  String get errCouldNotStartAddingCard =>
      'Nous n\'avons pas pu lancer l\'ajout d\'une carte. Veuillez réessayer.';

  @override
  String get errPickDateTimeToPrice =>
      'Choisissez une date et une heure avant que nous puissions chiffrer cette réservation.';

  @override
  String get errCouldNotPriceTrySlot =>
      'Nous n\'avons pas pu chiffrer cette réservation. Essayez un autre créneau.';

  @override
  String get errPickDateTimeToSend =>
      'Choisissez une date et une heure avant d\'envoyer cette demande.';

  @override
  String get errBookingNotCreated =>
      'La réservation n\'a pas été créée. Veuillez réessayer.';

  @override
  String get errCouldNotCreateAccount =>
      'Nous n\'avons pas pu créer votre compte. Veuillez réessayer.';

  @override
  String get errCouldNotLoadAccount =>
      'Nous n\'avons pas pu charger votre compte.';

  @override
  String get errNothingToSave => 'Rien à enregistrer.';

  @override
  String get errCouldNotSaveProfileDot =>
      'Nous n\'avons pas pu enregistrer votre profil.';

  @override
  String get errCouldNotSignIn =>
      'Nous n\'avons pas pu vous connecter. Veuillez réessayer.';

  @override
  String get errAddressNeedsStreet => 'Une adresse doit comporter une rue.';

  @override
  String get errWriteSomething => 'Écrivez quelque chose à envoyer.';

  @override
  String get errFileEmpty => 'Ce fichier est vide.';

  @override
  String get errPhotoTooLarge =>
      'Cette photo est trop grande. Essayez-en une plus petite.';

  @override
  String get errFileTypeUnsupported =>
      'Ce type de fichier n\'est pas pris en charge. Essayez un JPG ou un PNG.';

  @override
  String get errPhotoNotUploadedDot => 'La photo n\'a pas pu être envoyée.';

  @override
  String get errSomethingWentWrong => 'Une erreur est survenue';

  @override
  String get errSomethingWentWrongTryAgain =>
      'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get errServerTookTooLong =>
      'Le serveur a mis trop de temps à répondre. Veuillez réessayer.';

  @override
  String get errNoInternet =>
      'Pas de connexion internet. Vérifiez votre réseau et réessayez.';

  @override
  String get errNoDataFetched => 'Aucune donnée reçue du serveur.';

  @override
  String get errSocketConnecting =>
      'Erreur de connexion au serveur. Veuillez vérifier votre connexion.';

  @override
  String get errServerTimeout => 'Le serveur a mis trop de temps à répondre';

  @override
  String uiSignInTo(String reason) {
    return 'Connectez-vous pour $reason';
  }

  @override
  String get uiRingChannelDescription =>
      'Sonne quand votre prestataire vous appelle';

  @override
  String get uiProfilePhoto => 'Photo de profil';

  @override
  String get uiTaskersSeeItOnBookings =>
      'Les prestataires la voient sur vos réservations et messages.';

  @override
  String get uiChooseFromLibrary => 'Choisir dans la galerie';

  @override
  String get privacyTitle => 'Gardez votre compte en sécurité';

  @override
  String get privacySubtitle =>
      'Changez votre mot de passe et voyez où vous êtes connecté.';

  @override
  String get privacyPasswordGroup => 'Mot de passe';

  @override
  String get privacyDevicesGroup => 'Où vous êtes connecté';

  @override
  String get privacyCurrentPassword => 'Mot de passe actuel';

  @override
  String get privacyChangePassword => 'Changer le mot de passe';

  @override
  String get privacySignedOutNote =>
      'Pour votre sécurité, vous serez déconnecté de tous vos appareils après le changement.';

  @override
  String get privacyUnknownDevice => 'Appareil inconnu';

  @override
  String privacyLastActive(String when) {
    return 'Dernière activité $when';
  }

  @override
  String get privacySignOutDevice => 'Déconnecter';

  @override
  String get privacySignOutDeviceQ => 'Déconnecter cet appareil ?';

  @override
  String get privacySignOutDeviceBody =>
      'Il aura besoin du mot de passe pour revenir. Si c\'est l\'appareil que vous utilisez maintenant, vous serez aussi déconnecté ici.';

  @override
  String get privacySignOutAll => 'Se déconnecter de tous les appareils';

  @override
  String get privacySignOutAllQ => 'Se déconnecter partout ?';

  @override
  String get privacySignOutAllBody =>
      'Tous les appareils, y compris celui-ci, seront déconnectés et auront besoin de votre mot de passe pour revenir.';

  @override
  String get okPasswordChanged =>
      'Mot de passe modifié. Veuillez vous reconnecter.';

  @override
  String get okDeviceSignedOut => 'Appareil déconnecté';

  @override
  String get errCouldNotLoadSessions => 'Impossible de charger vos appareils';

  @override
  String get errCouldNotSignOutDevice =>
      'Impossible de déconnecter cet appareil';

  @override
  String get errCouldNotSignOutAll =>
      'Impossible de se déconnecter de tous les appareils';

  @override
  String get errCurrentPasswordWrong =>
      'Votre mot de passe actuel n\'est pas correct';

  @override
  String get errCouldNotChangePassword =>
      'Impossible de changer votre mot de passe';

  @override
  String get errSamePassword =>
      'Choisissez un mot de passe différent de l\'actuel';

  @override
  String get rateAppUnavailable =>
      'La notation sera possible dès que Latache sera sur le store. Merci d\'y penser !';

  @override
  String get rateAppCouldNotOpen => 'Impossible d\'ouvrir le store';

  @override
  String get paymentHistoryTitle => 'Historique des paiements';

  @override
  String get paymentHistoryEmpty => 'Aucun paiement pour le moment.';

  @override
  String get paymentHistoryLoadMore => 'Voir plus';

  @override
  String get paymentStatusProcessing => 'En cours';

  @override
  String get errCouldNotLoadPaymentHistory =>
      'Impossible de charger votre historique de paiements';

  @override
  String get callHistoryTitle => 'Appels';

  @override
  String get callOutgoingVoice => 'Appel vocal sortant';

  @override
  String get callOutgoingVideo => 'Appel vidéo sortant';

  @override
  String get referralTitle => 'Inviter des amis';

  @override
  String get referralRowSubtitle =>
      'Partagez votre code et gagnez des récompenses';

  @override
  String get referralHeroTitle => 'Offrez une remise, recevez une récompense';

  @override
  String referralFriendGets(String percent) {
    return 'Vos amis ont $percent % de remise sur leur première réservation.';
  }

  @override
  String referralYouGet(String bonus, String minimum) {
    return 'Vous gagnez $bonus une fois leur première réservation payée d\'au moins $minimum terminée.';
  }

  @override
  String get referralYourCode => 'Votre code';

  @override
  String get referralCopy => 'Copier';

  @override
  String get referralCopied => 'Code copié';

  @override
  String get referralShare => 'Partager';

  @override
  String referralShareText(String code) {
    return 'Rejoins-moi sur Latache et profite d\'une remise sur ta première réservation. Utilise mon code $code à l\'inscription.';
  }

  @override
  String get referralStatInvited => 'Invités';

  @override
  String get referralStatJoined => 'Inscrits';

  @override
  String get referralStatEarned => 'Gagné';

  @override
  String get referralHaveCode => 'Vous avez le code d\'un ami ?';

  @override
  String get referralHaveCodeBody =>
      'Saisissez-le avant votre première réservation payée pour obtenir votre remise. Un seul code est possible.';

  @override
  String get referralCodeHint => 'Saisir le code';

  @override
  String get referralApply => 'Appliquer le code';

  @override
  String referralInvitedBy(String name) {
    return 'Vous avez été invité par $name.';
  }

  @override
  String get referralInvitedByFriend => 'Vous avez été invité par un ami.';

  @override
  String get referralInvitesGroup => 'Amis invités';

  @override
  String get referralRewardsGroup => 'Récompenses';

  @override
  String get referralLeaderboardGroup => 'Meilleurs parrains';

  @override
  String get referralNoInvites =>
      'Personne n\'a encore utilisé votre code. Partagez-le pour commencer.';

  @override
  String get referralDisabled =>
      'Le programme de parrainage n\'est pas actif pour le moment. Revenez bientôt.';

  @override
  String get referralFriend => 'Un ami';

  @override
  String get referralYou => 'Vous';

  @override
  String referralReferralsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations réussies',
      one: '1 invitation réussie',
    );
    return '$_temp0';
  }

  @override
  String referralClearsOn(String date) {
    return 'Disponible le $date';
  }

  @override
  String get referralStatusClaimed => 'Inscrit';

  @override
  String get referralStatusQualified => 'A réservé';

  @override
  String get referralStatusRewarded => 'Récompensé';

  @override
  String get referralStatusExpired => 'Expiré';

  @override
  String get referralStatusRevoked => 'Annulé';

  @override
  String get referralRewardPending => 'En attente';

  @override
  String get referralRewardSettled => 'Versée';

  @override
  String get referralRewardReversed => 'Annulée';

  @override
  String get referralRewardCancelled => 'Annulée';

  @override
  String get referralRewardCredit => 'Récompense de parrainage';

  @override
  String get referralRewardDiscount => 'Remise de parrainage';

  @override
  String get errCouldNotLoadReferrals =>
      'Impossible de charger vos parrainages';

  @override
  String get errReferralCodeShort => 'Ce code est trop court';

  @override
  String get errReferralCodeNotFound => 'Nous n\'avons pas trouvé ce code';

  @override
  String get errCouldNotClaimReferral => 'Impossible d\'utiliser ce code';

  @override
  String get okReferralClaimed => 'Code appliqué';

  @override
  String get customTimeAsk => 'Besoin d\'un autre horaire ? Demandez-en un';

  @override
  String get customTimeCantFind => 'Aucun horaire ne convient ?';

  @override
  String get customTimeRequest => 'Demander un horaire personnalisé';

  @override
  String customTimeRequested(String time) {
    return '$time demandé';
  }

  @override
  String customTimeNeedsAccept(String name) {
    return 'Cet horaire n\'est pas dans l\'agenda de $name, qui devra donc l\'accepter.';
  }

  @override
  String get customTimeChange => 'Modifier';

  @override
  String get errPickFutureTime =>
      'Choisissez un horaire qui n\'est pas déjà passé';

  @override
  String get txStatusCompleted => 'Terminée';

  @override
  String get txStatusPending => 'En attente';

  @override
  String get txStatusFailed => 'Échouée';

  @override
  String get txKindTopUp => 'Recharge du portefeuille';

  @override
  String get txKindBookingPayment => 'Paiement de réservation';

  @override
  String get txKindRefund => 'Remboursement';

  @override
  String get txKindWithdrawal => 'Retrait';

  @override
  String get txKindTip => 'Pourboire';

  @override
  String get txKindMoneyIn => 'Entrée d\'argent';

  @override
  String get txKindMoneyOut => 'Sortie d\'argent';

  @override
  String get txKindOther => 'Transaction';

  @override
  String get disputeResFullRefund => 'Remboursement intégral';

  @override
  String get disputeResPartialRefund => 'Remboursement partiel';

  @override
  String get disputeResNoRefund => 'Pas de remboursement';

  @override
  String get disputeResWarning => 'Avertissement émis';

  @override
  String get disputeStatusOpen => 'Ouvert';

  @override
  String get disputeStatusUnderReview => 'En cours d\'examen';

  @override
  String get disputeStatusEscalated => 'Escaladé';

  @override
  String get disputeStatusResolved => 'Résolu';

  @override
  String get disputeStatusClosed => 'Clôturé';

  @override
  String get disputeStatusWithdrawn => 'Retiré';

  @override
  String get supportCatBooking => 'Une réservation';

  @override
  String get supportCatPayment => 'Paiements et portefeuille';

  @override
  String get supportCatAccount => 'Mon compte';

  @override
  String get supportCatProfile => 'Mon profil';

  @override
  String get supportCatTechnical => 'L\'app ne fonctionne pas';

  @override
  String get supportCatOther => 'Autre chose';

  @override
  String get supportStatusOpen => 'Ouverte';

  @override
  String get supportStatusWaiting => 'Votre réponse est attendue';

  @override
  String get supportStatusInProgress => 'En cours';

  @override
  String get supportStatusEscalated => 'Escaladée';

  @override
  String get supportStatusResolved => 'Résolue';

  @override
  String get supportStatusClosed => 'Clôturée';

  @override
  String get sortNearest => 'Le plus proche';

  @override
  String get sortLowestPrice => 'Prix le plus bas';

  @override
  String get sortHighestPrice => 'Prix le plus élevé';

  @override
  String get sortTopRated => 'Les mieux notés';

  @override
  String get sortMostBooked => 'Les plus réservés';

  @override
  String get filterEliteOnly => 'Élite uniquement';

  @override
  String get uiSavedMethod => 'Moyen enregistré';

  @override
  String get uiDefaultMethod => 'Moyen par défaut';

  @override
  String uiMemberSince(String date) {
    return 'Membre depuis $date';
  }

  @override
  String get reminderBadgeAwaiting => 'En attente de confirmation';

  @override
  String get reminderBadgeNext => 'Rappel de la prochaine mission';

  @override
  String get reminderBadgeOnTheWay => 'En route';

  @override
  String get reminderBadgeArrived => 'Prestataire arrivé';

  @override
  String get reminderBadgeReadyForReview => 'Prêt à être vérifié';

  @override
  String get reminderBadgeInProgress => 'Mission en cours';

  @override
  String reminderOnTheJob(String name) {
    return '$name est au travail';
  }

  @override
  String reminderArrivingSoon(String name) {
    return '$name arrive bientôt !';
  }

  @override
  String reminderComingTomorrow(String name) {
    return '$name vient demain';
  }

  @override
  String reminderConfirmed(String name) {
    return '$name est confirmé';
  }

  @override
  String reminderBodyAwaiting(
    String service,
    String when,
    String time,
    String name,
  ) {
    return 'Votre demande ${service}pour $when à $time a été envoyée. Nous vous préviendrons dès que $name accepte.';
  }

  @override
  String reminderBodyEnRoute(String service, String time) {
    return 'Suivez-le en direct sur la carte pour votre mission $serviceà $time.';
  }

  @override
  String get reminderBodyArrived =>
      'Ouvrez la mission pour vérifier son arrivée et partager le code de démarrage.';

  @override
  String reminderBodyAwaitingApproval(String service) {
    return 'Vérifiez la mission ${service}terminée et validez-la pour la clôturer.';
  }

  @override
  String reminderBodyInProgress(String service, String time) {
    return 'Votre mission ${service}a commencé à $time.';
  }

  @override
  String reminderBodyConfirmed(String service, String when, String time) {
    return 'Votre mission ${service}est prévue pour $when à $time.';
  }

  @override
  String get uiToday => 'aujourd\'hui';

  @override
  String get uiTomorrow => 'demain';

  @override
  String get callIncomingVideo => 'Appel vidéo entrant';

  @override
  String get callIncomingVoice => 'Appel vocal entrant';

  @override
  String get callRinging => 'Sonnerie…';

  @override
  String get callConnected => 'Connecté';

  @override
  String get callConnecting => 'Connexion…';

  @override
  String get callNoAnswer => 'Pas de réponse';

  @override
  String get okCallDeclined => 'Appel refusé';

  @override
  String get okMissedCall => 'Appel manqué';

  @override
  String get okCallCancelled => 'Appel annulé';

  @override
  String get okCallEnded => 'Appel terminé';

  @override
  String get errCallFailed => 'Appel échoué';

  @override
  String errCallNeedsBooking(String name) {
    return 'Vous pourrez appeler $name dès que vous aurez une réservation avec lui.';
  }

  @override
  String get errCallsUnavailableNow =>
      'Les appels ne sont pas disponibles pour le moment.';

  @override
  String errCallNeedsAcceptance(String name) {
    return 'Vous pourrez appeler $name dès qu\'il acceptera la réservation.';
  }

  @override
  String get errCallsOnlyWhileBooked =>
      'Les appels ne sont disponibles que pendant qu\'une mission est réservée ou en cours.';

  @override
  String get errCallsUnavailableForBooking =>
      'Les appels ne sont pas disponibles pour cette réservation pour le moment.';

  @override
  String get uiCurrentLocation => 'Position actuelle';

  @override
  String get okDisputeWithdrawn => 'Litige retiré';

  @override
  String get okResolutionAccepted => 'Résolution acceptée';

  @override
  String get okResolutionDeclined => 'Résolution refusée';

  @override
  String get okAppealSent => 'Recours envoyé';

  @override
  String get okEvidenceAdded => 'Preuves ajoutées';

  @override
  String get okProfileUpdated => 'Profil mis à jour';

  @override
  String get okAllCaughtUp => 'Tout est à jour';

  @override
  String get okRequestClosed => 'Demande clôturée';

  @override
  String get okRequestReopened => 'Demande rouverte';

  @override
  String get uiNoCardAdded => 'Aucune carte ajoutée';

  @override
  String get okCardSaved => 'Carte enregistrée';

  @override
  String get okPaymentComplete => 'Paiement effectué';

  @override
  String get okBookingCancelled => 'Réservation annulée';

  @override
  String get okProposalDeclined => 'Proposition refusée';

  @override
  String get okReviewUpdated => 'Avis mis à jour';

  @override
  String get uiSignInToBookTasker => 'réserver un prestataire';

  @override
  String get uiSignInToSaveTaskers => 'enregistrer des prestataires';

  @override
  String get uiAndTryAgain => 'et réessayez.';

  @override
  String get uiCouldNotLoadSavedTaskers =>
      'Impossible de charger vos prestataires favoris.\nVérifiez votre connexion et réessayez.';

  @override
  String get uiAnyPrice => 'Tous';

  @override
  String uiWillNoLongerSeeIt(String name) {
    return '$name ne le verra plus, et le créneau retourne dans son agenda.';
  }

  @override
  String get uiPricePerHour => 'Prix par heure';

  @override
  String get uiPickADate => 'Choisir une date';

  @override
  String get uiChooseADay => 'Choisir un jour';

  @override
  String get uiYourInbox => 'votre boîte de réception';

  @override
  String get uiTheirCalendar => 'son agenda.';

  @override
  String get uiAddToWallet => 'Recharger le portefeuille';

  @override
  String get uiIncomingCalls => 'Appels entrants';

  @override
  String get uiIncomingCall => 'Appel entrant';

  @override
  String uiSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favoris',
      one: '1 favori',
    );
    return '$_temp0';
  }

  @override
  String get uiAvailableWord => 'Disponible';

  @override
  String uiFiltersCount(int count) {
    return 'Filtres ($count)';
  }

  @override
  String get manualRowTitle => 'Guide d\'utilisation';

  @override
  String get manualRowSubtitle => 'Utiliser Latache, pas à pas';

  @override
  String get manualTitle => 'Guide d\'utilisation';

  @override
  String get manualSubtitle =>
      'Tout ce qu\'il faut savoir pour réserver et gérer vos missions avec Latache.';

  @override
  String get manualTipLabel => 'Astuce';

  @override
  String get manualHelpTitle => 'Besoin d\'aide ?';

  @override
  String get manualHelpBody =>
      'Notre équipe d\'assistance vous aide pour tout ce que ce guide ne couvre pas.';

  @override
  String get manualHelpAction => 'Contacter l\'assistance';

  @override
  String get manualS1Title => 'Créer votre compte';

  @override
  String get manualS1Summary =>
      'Inscrivez-vous, vérifiez votre e-mail et connectez-vous.';

  @override
  String get manualS1Steps =>
      'Touchez Inscription et saisissez votre nom, votre e-mail, votre numéro de téléphone et un mot de passe.\nNous vous envoyons un code à 6 chiffres par e-mail. Saisissez-le sur l\'écran de vérification pour confirmer votre compte.\nConnectez-vous avec votre e-mail et votre mot de passe. En cas d\'oubli, touchez Mot de passe oublié et suivez le code reçu par e-mail.\nVous pouvez parcourir les prestataires en invité, mais il faut un compte pour réserver, enregistrer un prestataire ou envoyer un message.';

  @override
  String get manualS1Tip =>
      'Vous ne trouvez pas le code ? Regardez dans vos courriers indésirables, ou touchez Renvoyer le code.';

  @override
  String get manualS2Title => 'Trouver le bon prestataire';

  @override
  String get manualS2Summary =>
      'Parcourez les métiers, comparez et enregistrez vos favoris.';

  @override
  String get manualS2Steps =>
      'Dans l\'onglet Accueil, choisissez un métier comme Électricien ou Plomberie, ou tapez ce dont vous avez besoin dans la recherche.\nLa liste affiche la note, la distance et le tarif horaire de chaque prestataire. Triez par Le plus proche ou Les mieux notés, n\'affichez que les prestataires Elite, ou ouvrez le bouton de filtre pour le prix et plus encore.\nTouchez Voir le profil pour lire la présentation, découvrir les compétences, les photos de réalisations et les avis des autres clients. Touchez une photo pour l\'afficher en plein écran.\nTouchez le cœur pour enregistrer un prestataire. Vos favoris apparaissent dans l\'onglet Accueil et dans Profil, Prestataires favoris.';

  @override
  String get manualS2Tip =>
      'Les prestataires Elite portent un badge doré pour leur parcours éprouvé sur Latache.';

  @override
  String get manualS3Title => 'Définir votre lieu';

  @override
  String get manualS3Summary =>
      'Les prestataires proches de vous sont affichés en premier.';

  @override
  String get manualS3Steps =>
      'Latache utilise votre lieu de service pour afficher les prestataires proches et indiquer au prestataire où se rendre. Chaque réservation s\'y rattache.\nPour réserver à une autre adresse, ajoutez-la dans Profil, Adresses enregistrées. Une nouvelle adresse devient votre lieu de service.\nGérez aussi vos adresses à cet endroit.';

  @override
  String get manualS3Tip =>
      'Vérifiez l\'adresse avant d\'envoyer une demande : le prestataire se rend exactement à cet endroit.';

  @override
  String get manualS4Title => 'Réserver une mission';

  @override
  String get manualS4Summary =>
      'Quelques étapes, du choix de l\'heure à l\'envoi de votre demande.';

  @override
  String get manualS4Steps =>
      'Touchez Réserver chez un prestataire qui vous plaît.\nChoisir la date et l\'heure : choisissez une date puis un créneau du prestataire. Aucun créneau ne convient ? Touchez Besoin d\'un autre horaire ? et proposez le vôtre. Le prestataire doit l\'accepter.\nDétails de la mission : décrivez le travail et ajoutez jusqu\'à 5 photos. C\'est facultatif, mais cela aide le prestataire à se préparer.\nEstimation du coût : vérifiez le récapitulatif et le détail du prix, puis touchez Envoyer la demande.\nRien n\'est débité à l\'envoi de la demande.';

  @override
  String get manualS5Title => 'Après l\'envoi de la demande';

  @override
  String get manualS5Summary =>
      'Le prestataire accepte, puis vous payez pour confirmer.';

  @override
  String get manualS5Steps =>
      'Votre demande part chez le prestataire et l\'écran Demande envoyée indique où elle en est. En attendant, vous pouvez lui écrire ou retirer la demande.\nQuand le prestataire accepte, vous recevez une notification et la réservation passe à Paiement dû.\nChoisissez comment payer : votre portefeuille Latache, une carte enregistrée, ou des espèces remises au prestataire en main propre. Le paiement confirme la réservation.\nSi vous ne payez pas à temps, la réservation est annulée et vous n\'êtes pas débité.';

  @override
  String get manualS5Tip =>
      'Gardez les notifications activées pour savoir dès qu\'un prestataire répond.';

  @override
  String get manualS6Title => 'Le jour de la mission';

  @override
  String get manualS6Summary =>
      'Suivez le prestataire, lancez le chronomètre et validez le travail.';

  @override
  String get manualS6Steps =>
      'Ouvrez la mission depuis l\'onglet Tâches pour voir son statut en direct, y compris quand le prestataire est en route et quand il est arrivé.\nÀ son arrivée, le prestataire photographie votre porte d\'entrée. Vérifiez la photo, créez le code de démarrage et donnez-le lui. Le chronomètre ne démarre qu\'une fois le code saisi.\nBesoin de plus de temps ? Touchez Ajouter du temps. Si le travail dépasse ce que vous avez autorisé, vous validez le temps supplémentaire avant qu\'il soit facturé.\nQuand le travail est terminé, le chronomètre s\'arrête. Vérifiez le résultat, validez-le et donnez le code de fin au prestataire. Le débit final a lieu à ce moment-là.';

  @override
  String get manualS6Tip =>
      'Ne donnez un code que si vous êtes satisfait : les codes lancent et arrêtent le temps facturé.';

  @override
  String get manualS7Title => 'Paiements et portefeuille';

  @override
  String get manualS7Summary =>
      'Payez avec votre portefeuille, une carte ou des espèces.';

  @override
  String get manualS7Steps =>
      'L\'onglet Portefeuille affiche votre solde, les entrées et sorties du mois et vos dernières transactions.\nTouchez Ajouter des fonds, saisissez un montant et payez par carte pour recharger votre portefeuille.\nEnregistrez vos cartes dans Moyens de paiement. Votre carte principale est proposée en premier.\nChaque paiement et chaque remboursement figure dans l\'Historique des paiements, avec son statut et son montant.\nLes prix et les soldes s\'affichent dans la devise locale.';

  @override
  String get manualS7Tip =>
      'Payer avec le portefeuille est le moyen le plus rapide de confirmer une réservation.';

  @override
  String get manualS8Title => 'Gérer vos missions';

  @override
  String get manualS8Summary =>
      'Tout sur vos réservations, dans un seul onglet.';

  @override
  String get manualS8Steps =>
      'L\'onglet Tâches s\'ouvre sur vos chiffres : réservations actives, notes que vous avez données et taux de réalisation.\nVotre prochaine mission apparaît sous forme de carte, et vous pouvez en faire défiler plusieurs. Vous pouvez y écrire au prestataire, suivre la mission ou envoyer un rappel.\nUtilisez Tâches réservées, Historique et Avis pour passer des missions à venir aux missions passées et aux avis que vous avez écrits.\nOuvrez une mission pour voir ses détails, demander un nouvel horaire avec Reprogrammer, ou l\'annuler.';

  @override
  String get manualS8Tip =>
      'Un rappel peut être envoyé au prestataire une fois toutes les 15 minutes.';

  @override
  String get manualS9Title => 'Messages et appels';

  @override
  String get manualS9Summary =>
      'Échangez avec le prestataire avant, pendant et après la mission.';

  @override
  String get manualS9Steps =>
      'L\'onglet Messages liste vos conversations. Un chiffre indique le nombre de messages non lus.\nDans une conversation, vous pouvez envoyer du texte et des photos. Vous voyez quand le prestataire est en ligne ou sa dernière connexion, et quand il écrit.\nTouchez l\'icône du téléphone dans une conversation pour appeler le prestataire dans l\'application.\nLes appels passés pour une réservation sont listés sur l\'écran de la mission, dans Historique des appels.';

  @override
  String get manualS9Tip =>
      'Les détails de votre réservation sont envoyés automatiquement dans la conversation à l\'envoi de la demande.';

  @override
  String get manualS10Title => 'Noter et donner son avis';

  @override
  String get manualS10Summary =>
      'Votre avis aide les autres clients à choisir.';

  @override
  String get manualS10Steps =>
      'Une fois la mission terminée, notez votre prestataire de une à cinq étoiles et laissez un commentaire.\nVous pouvez modifier un avis depuis Tâches, Avis, tant que la modification est possible.\nLes notes affichées sur le profil d\'un prestataire viennent de vrais clients. Votre propre note et votre nombre d\'avis figurent sur votre Profil.';

  @override
  String get manualS10Tip =>
      'Les commentaires précis, comme ce qui s\'est bien passé, sont les plus utiles.';

  @override
  String get manualS11Title => 'En cas de problème';

  @override
  String get manualS11Summary => 'Signalez un problème et obtenez de l\'aide.';

  @override
  String get manualS11Steps =>
      'Dans une mission, touchez Signaler un problème, décrivez ce qui s\'est passé et joignez des photos. L\'assistance l\'examine, et le paiement de cette réservation est bloqué pendant ce temps.\nVous pouvez retirer un litige à tout moment. Le blocage du paiement est alors levé.\nPour tout le reste, allez dans Profil, Aide et assistance pour ouvrir une demande et suivre les réponses.\nLes remboursements figurent dans l\'Historique des paiements.';

  @override
  String get manualS11Tip =>
      'Ajoutez des photos et des détails tôt : l\'assistance décide plus vite.';

  @override
  String get manualS12Title => 'Votre profil et vos réglages';

  @override
  String get manualS12Summary => 'Faites de Latache votre application.';

  @override
  String get manualS12Steps =>
      'Informations personnelles : modifiez votre nom, votre numéro et votre photo.\nAdresses enregistrées et Prestataires favoris : gardez les lieux et les personnes que vous utilisez le plus.\nLangue : choisissez l\'anglais, l\'arabe (Al-Fuṣḥā), le darija marocain, le français ou l\'espagnol. Les notifications et les e-mails suivent aussi votre choix.\nConfidentialité et sécurité : changez votre mot de passe, voyez les appareils connectés et déconnectez-en un ou tous.\nInviter des amis : partagez votre code de parrainage et gagnez des récompenses quand vos amis s\'inscrivent.\nNoter l\'application et Déconnexion se trouvent en bas de l\'onglet Profil.';

  @override
  String get manualS12Tip =>
      'Après un changement de mot de passe, vous êtes déconnecté de tous vos appareils.';

  @override
  String get manualS13Title => 'Réponses rapides';

  @override
  String get manualS13Summary =>
      'Les questions les plus posées par les clients.';

  @override
  String get manualS13Steps =>
      'Suis-je débité à l\'envoi d\'une demande ? || Non. Vous ne payez qu\'après l\'acceptation du prestataire, et vous choisissez comment.\nQue faire si le prestataire ne répond pas ? || Écrivez-lui depuis l\'écran Demande envoyée, envoyez un rappel depuis l\'onglet Tâches, ou retirez la demande et réservez quelqu\'un d\'autre.\nPuis-je changer l\'horaire ? || Oui. Ouvrez la mission et touchez Reprogrammer pour demander un nouvel horaire.\nComment ajouter de l\'argent à mon portefeuille ? || Onglet Portefeuille, Ajouter des fonds, puis saisissez un montant et payez par carte.\nOù retrouver mes missions passées ? || Onglet Tâches, Historique.\nComment changer la langue de l\'application ? || Profil, Langue.';

  @override
  String get manualS13Tip =>
      'Toujours bloqué ? Contactez l\'assistance depuis Profil, Aide et assistance.';

  @override
  String uiMapAway(String distance) {
    return 'à $distance';
  }

  @override
  String get uiMapAtAddress => 'À votre adresse';

  @override
  String get uiMapRecenter => 'Afficher les deux positions';

  @override
  String get uiMapExpand => 'Agrandir la carte';

  @override
  String get uiMapMinimize => 'Réduire la carte';

  @override
  String get pwdStrengthTitle => 'Solidité du mot de passe';

  @override
  String get pwdStrengthWeak => 'Faible';

  @override
  String get pwdStrengthMedium => 'Moyen';

  @override
  String get pwdStrengthStrong => 'Fort';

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
      'Utilisez au moins 8 caractères avec une lettre, un chiffre et un caractère spécial.';

  @override
  String get supportLiveChatTitle => 'Chat en direct';

  @override
  String get supportLiveChatSubtitle =>
      'Échangez avec notre équipe d’assistance en temps réel';

  @override
  String get supportLiveChatStart => 'Démarrer le chat';

  @override
  String get supportLiveChatContinue => 'Reprendre le chat';

  @override
  String get supportLiveChatUnavailable =>
      'Le chat en direct n’est pas disponible pour le moment. Envoyez-nous plutôt une demande.';

  @override
  String get supportLiveChatPrompt => 'Comment pouvons-nous vous aider ?';

  @override
  String get supportLiveChatHint => 'Écrivez votre premier message…';

  @override
  String get supportLiveChatSubject => 'Chat en direct';

  @override
  String get supportAgentTyping => 'L’assistance écrit…';

  @override
  String get errLiveChatNotStarted =>
      'Impossible de démarrer le chat. Veuillez réessayer.';

  @override
  String disputeReportedOn(String date) {
    return 'Signalé le $date';
  }

  @override
  String disputeDecidedOn(String date) {
    return 'Décidé le $date';
  }

  @override
  String disputeEvidenceDue(String date) {
    return 'À fournir avant le $date';
  }

  @override
  String get disputeRefundPending => 'Remboursement en cours';

  @override
  String get disputeRefundSent => 'Remboursement envoyé';

  @override
  String get disputeRefundFailed =>
      'Le remboursement n\'a pas abouti. L\'assistance reviendra vers vous.';

  @override
  String get disputeRefundTransferred => 'Remboursement versé par virement';

  @override
  String get disputeFilterAll => 'Tous';

  @override
  String get disputeFilterActive => 'En cours';

  @override
  String get disputeFilterClosed => 'Clos';

  @override
  String get disputeNoneActive => 'Aucun litige en cours.';

  @override
  String get disputeNoneClosed => 'Aucun litige clos pour l\'instant.';

  @override
  String get disputeRatingCommentHint => 'Dites-nous en plus (facultatif)';

  @override
  String get homeNearbyTaskers => 'Prestataires à proximité';

  @override
  String get homeNearbyClosest => 'Les plus proches d\'abord';

  @override
  String get homeNearbyTopRated => 'Les mieux notés près de vous';

  @override
  String get homeNearbyElite => 'Prestataires Elite près de vous';

  @override
  String get homeNoNearbyTaskers =>
      'Aucun prestataire près de vous pour l\'instant.';

  @override
  String get homeNoNearbyElite =>
      'Aucun prestataire Elite près de vous pour l\'instant.';

  @override
  String uiFavouriteTaskerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prestataires favoris',
      one: '1 prestataire favori',
    );
    return '$_temp0';
  }

  @override
  String get homeDraftTitle => 'Reprendre votre réservation';

  @override
  String get homeDraftResume => 'Reprendre';

  @override
  String get homeDraftDiscard => 'Supprimer le brouillon';

  @override
  String get homeDraftNoTime => 'Choisissez une date et une heure';

  @override
  String get locationMapCurrent => 'Votre lieu actuel';

  @override
  String get locationMapSelected => 'Lieu sélectionné';

  @override
  String get locationMapConfirm => 'Confirmer le lieu';

  @override
  String get locationMapRecenter => 'Recentrer la carte';

  @override
  String get locationMapZoomIn => 'Zoom avant';

  @override
  String get locationMapZoomOut => 'Zoom arrière';

  @override
  String get locationMapPinned => 'Lieu épinglé';

  @override
  String get locationMapDragHint => 'Déplacez la carte pour placer l\'épingle';

  @override
  String get locationMapFinding => 'Recherche de l\'adresse…';

  @override
  String get locationMapSaved => 'Adresse enregistrée';

  @override
  String get uiEditAddress => 'Modifier l\'adresse';

  @override
  String get uiAddressLocationLabel => 'Emplacement';

  @override
  String get uiChangeOnMap => 'Changer sur la carte';

  @override
  String get errCouldNotUpdateAddress =>
      'Impossible de mettre à jour l\'adresse';

  @override
  String get uiServicesOffered => 'Services';

  @override
  String get uiExperienceUnderYear => 'Moins d\'un an d\'expérience';

  @override
  String uiExperienceYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans d\'expérience',
      one: '1 an d\'expérience',
    );
    return '$_temp0';
  }

  @override
  String get callPillMissedVoice => 'Appel vocal manqué';

  @override
  String get callPillMissedVideo => 'Appel vidéo manqué';

  @override
  String get callPillNoAnswerVoice => 'Appel vocal sans réponse';

  @override
  String get callPillNoAnswerVideo => 'Appel vidéo sans réponse';

  @override
  String get callPillCancelledVoice => 'Appel vocal annulé';

  @override
  String get callPillCancelledVideo => 'Appel vidéo annulé';

  @override
  String get callPillDeclinedVoice => 'Appel vocal refusé';

  @override
  String get callPillDeclinedVideo => 'Appel vidéo refusé';

  @override
  String get cancelReasonHeading => 'Motif';

  @override
  String get cancelReasonOther => 'Autre';

  @override
  String get cancelReasonHint => 'Écrivez votre propre motif…';

  @override
  String get cancelReasonTooShort => 'Merci d\'en dire un peu plus';

  @override
  String get reqCardTitle => 'Nouvelle demande de réservation';

  @override
  String get reqCardService => 'Service';

  @override
  String get reqCardWhen => 'Quand';

  @override
  String get reqCardWhere => 'Où';

  @override
  String get reqCardEstimate => 'Estimation';

  @override
  String get reqCardPayment => 'Paiement';

  @override
  String get reqCardFinalPrice => 'Le prix final est fixé à la fin du travail';

  @override
  String get reqCardDetails => 'Détails de la tâche';

  @override
  String get reqCardPhotosAttached => 'Des photos du travail sont jointes.';

  @override
  String reqCardPhotosOnRequest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos du travail figurent sur la demande de réservation.',
      one: '1 photo du travail figure sur la demande de réservation.',
    );
    return '$_temp0';
  }

  @override
  String get errCouldNotOpenLink => 'Impossible d\'ouvrir le lien';

  @override
  String get rateThisTasker => 'Évaluez ce prestataire';

  @override
  String get rateGiveReview => 'Laissez un avis';

  @override
  String get rateTapEachHint => 'Touchez les étoiles pour noter chaque point';

  @override
  String get rateAspectService => 'Service';

  @override
  String get rateAspectCommunication => 'Communication';

  @override
  String get rateAspectBehaviour => 'Comportement';

  @override
  String get rateAspectRate => 'Tarif';

  @override
  String get myReviewsTitle => 'Mes avis';

  @override
  String get myReviewsRowSubtitle =>
      'Ce que les prestataires disent de vous, et vos avis';

  @override
  String get myReviewsAboutMe => 'À mon sujet';

  @override
  String get myReviewsIWrote => 'Écrits par moi';

  @override
  String get myReviewsEmptyAboutMe =>
      'Les avis des prestataires apparaissent ici après les tâches terminées.';

  @override
  String get myReviewsEmptyWritten =>
      'Les avis que vous écrivez sur les prestataires apparaissent ici.';

  @override
  String myReviewsNoneWithStars(int stars) {
    return 'Aucun avis à $stars étoiles. Touchez à nouveau la ligne pour tout voir.';
  }

  @override
  String myReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String get myReviewsYouReviewed => 'Vous avez évalué';

  @override
  String get myReviewsViewTask => 'Voir la tâche';

  @override
  String get myReviewsEdit => 'Modifier l\'avis';

  @override
  String get myReviewsDelete => 'Supprimer l\'avis';

  @override
  String get myReviewsDeleteTitle => 'Supprimer cet avis ?';

  @override
  String get myReviewsDeleteBody => 'Votre avis sera supprimé définitivement.';

  @override
  String get myReviewsSomeone => 'Un prestataire';

  @override
  String get okReviewDeleted => 'Avis supprimé';

  @override
  String get errCouldNotDeleteReview => 'Impossible de supprimer votre avis';

  @override
  String get myReviewsEditShort => 'Modifier';

  @override
  String get myReviewsDeleteShort => 'Supprimer';

  @override
  String get privacyThisDevice => 'Cet appareil';

  @override
  String get activityPaymentTitle => 'Paiement reçu';

  @override
  String get activityPaymentNote => 'Paiement enregistré avec succès';

  @override
  String get activityCashSelectedTitle => 'Paiement en espèces choisi';

  @override
  String get activityCashSelectedNote =>
      'Vous paierez le prestataire sur place';

  @override
  String get activityCashReceivedTitle => 'Espèces reçues';

  @override
  String get activityCashReceivedNote =>
      'Le prestataire a confirmé votre paiement en espèces';

  @override
  String get activityRefundTitle => 'Remboursement';

  @override
  String get activityRefundNote =>
      'Statut du remboursement enregistré par la plateforme';

  @override
  String get activityHeadingTitle => 'Prestataire en route';

  @override
  String get activityHeadingNote => 'Votre prestataire se dirige vers vous';

  @override
  String get activityArrivedTitle => 'Prestataire arrivé';

  @override
  String get activityArrivedNote => 'Votre prestataire est arrivé';

  @override
  String get activityStartedTitle => 'Mission commencée';

  @override
  String get activityStartedNote => 'Le travail est en cours';

  @override
  String get activityCompletedTitle => 'Mission terminée';

  @override
  String get activityCompletedNote => 'La mission a été marquée comme terminée';

  @override
  String get activityReviewTitle => 'Avis reçu';

  @override
  String get activityReviewNote => 'Une note a été laissée pour cette mission';

  @override
  String get activityDisputeTitle => 'Litige ouvert';

  @override
  String get activityDisputeNote => 'Un litige a été soumis';

  @override
  String get activityDisputeResolvedTitle => 'Litige résolu';

  @override
  String get activityDisputeResolvedNote => 'Le litige a été clôturé';

  @override
  String get activityInvoiceTitle => 'Facture disponible';

  @override
  String get activityInvoiceNote => 'Votre facture est disponible';

  @override
  String get activityReceiptTitle => 'Reçu de paiement disponible';

  @override
  String get activityReceiptNote => 'Votre reçu de paiement est disponible';

  @override
  String get activityReceiptExplain =>
      'Ceci est votre reçu de paiement. La facture finale suivra une fois la mission terminée.';

  @override
  String get activityArrivalProofTitle => 'Photo d\'arrivée';

  @override
  String get activityArrivalProofNote =>
      'Partagée par votre prestataire à son arrivée';

  @override
  String get activityCompletionProofTitle => 'Preuve de fin de mission';

  @override
  String get activityCompletionProofNote =>
      'Partagée par votre prestataire à la fin';

  @override
  String get activityOtherTitle => 'Mise à jour de la réservation';

  @override
  String get activityOtherNote => 'Enregistré par Latache';

  @override
  String get activityRefundAmount => 'Montant du remboursement';

  @override
  String get activityRefundedAmount => 'Montant remboursé';

  @override
  String get activityRefundProcessing => 'Remboursement en cours';

  @override
  String get activityRefundCompleted => 'Remboursement effectué';

  @override
  String get activityTotalPaid => 'Total payé';

  @override
  String get activityViewPdf => 'Voir le PDF';

  @override
  String get activityRateTasker => 'Notez votre prestataire';

  @override
  String get activityEditRating => 'Modifier votre note';

  @override
  String get activityRatingSaved => 'Merci pour votre note';

  @override
  String get activityRatingFailed =>
      'Impossible d\'enregistrer votre note. Veuillez réessayer.';

  @override
  String get activityRowService => 'Service';

  @override
  String get activityRowWhen => 'Quand';

  @override
  String get activityRowMethod => 'Moyen';

  @override
  String get activityRowServiceAmount => 'Montant du service';

  @override
  String get activityRowPlatformFee => 'Frais de plateforme';

  @override
  String get activityRowTotal => 'Total';

  @override
  String get activityRowRefunded => 'Remboursé';

  @override
  String get activityRowInvoice => 'Facture';

  @override
  String get activityRowReceipt => 'Reçu';

  @override
  String get invoiceDocTitle => 'Facture';

  @override
  String get invoiceReceiptTitle => 'Reçu de paiement';

  @override
  String get invoiceOpenFailed =>
      'Impossible d\'ouvrir ce document. Veuillez réessayer.';

  @override
  String get authReferralAsk => 'Vous avez un code de parrainage ?';

  @override
  String get authReferralLabel => 'Code de parrainage (facultatif)';

  @override
  String get authReferralHint => 'Code d\'un ami qui vous a invité';

  @override
  String get authReferralLength =>
      'Les codes de parrainage comportent de 8 à 20 caractères';

  @override
  String get authReferralApplied => 'Code de parrainage appliqué';

  @override
  String get authReferralRejected =>
      'Votre code de parrainage n\'a pas pu être utilisé';

  @override
  String get taskOvertimeLater =>
      'Si la mission prend plus de temps, le prestataire continue. Vous approuverez le temps supplémentaire à la fin.';

  @override
  String taskOvertimeRunning(String time) {
    return 'Dépassement : +$time';
  }

  @override
  String get taskOvertimeApproveAtEnd =>
      'Vous approuverez le temps supplémentaire une fois la mission terminée.';

  @override
  String get cancelQuoteLateTitle =>
      'Des frais d\'annulation tardive s\'appliquent';

  @override
  String get cancelQuotePaid => 'Vous avez payé';

  @override
  String get cancelQuoteFee => 'Frais d\'annulation tardive';

  @override
  String get cancelQuoteRefund => 'Vous récupérez';

  @override
  String get cancelQuoteFreeTitle => 'Annulation gratuite';

  @override
  String cancelQuoteFreeBody(String amount) {
    return 'Vous récupérerez la totalité de $amount.';
  }

  @override
  String cancelQuoteFreeUntil(String when) {
    return 'Annulation gratuite jusqu\'au $when';
  }

  @override
  String get withdrawTitle => 'Retirer vers la banque';

  @override
  String get withdrawAvailable => 'Disponible au retrait';

  @override
  String get withdrawAmount => 'Montant';

  @override
  String get withdrawMax => 'Max';

  @override
  String get withdrawAmountMin => 'Saisissez au moins 1,00';

  @override
  String withdrawAmountTooHigh(String amount) {
    return 'Vous pouvez retirer jusqu\'à $amount';
  }

  @override
  String get withdrawHolder => 'Titulaire du compte';

  @override
  String get withdrawHolderHint => 'Tel qu\'il figure sur votre compte';

  @override
  String get withdrawHolderMissing => 'Saisissez le nom du titulaire';

  @override
  String get withdrawIban => 'IBAN ou RIB';

  @override
  String get withdrawIbanHelp => 'Un RIB marocain comporte 24 chiffres.';

  @override
  String get withdrawIbanInvalid => 'Vérifiez l\'IBAN ou le RIB';

  @override
  String get withdrawBank => 'Nom de la banque (facultatif)';

  @override
  String get withdrawBankHint => 'ex. Attijariwafa Bank';

  @override
  String get withdrawReviewNote =>
      'Le montant est réservé immédiatement. Latache examine la demande, puis effectue le virement.';

  @override
  String get withdrawSubmit => 'Demander le retrait';

  @override
  String get withdrawSent =>
      'Retrait demandé. Nous vous préviendrons de l\'envoi.';

  @override
  String get withdrawUnavailable =>
      'Les retraits vers une banque ne sont pas encore disponibles. Contactez le support si vous avez besoin de votre solde.';

  @override
  String get withdrawHistory => 'Vos retraits';

  @override
  String get withdrawNone => 'Aucun retrait pour le moment.';

  @override
  String get withdrawStatusPaid => 'Envoyé';

  @override
  String get withdrawStatusProcessing => 'En cours';

  @override
  String get withdrawStatusReview => 'En examen';

  @override
  String get withdrawStatusRejected => 'Refusé';

  @override
  String get withdrawStatusFailed => 'Échoué';

  @override
  String get withdrawStatusCancelled => 'Annulé';

  @override
  String get invoicesTitle => 'Factures';

  @override
  String get invoicesEmpty =>
      'Vos factures et reçus apparaîtront ici après le paiement d\'une mission.';

  @override
  String get invoicesLoadFailed => 'Impossible de charger vos factures.';

  @override
  String get invoiceKindInvoice => 'Facture';

  @override
  String get invoiceKindReceipt => 'Reçu de paiement';

  @override
  String get invoiceKindCreditNote => 'Avoir (remboursement)';

  @override
  String get invoiceKindLateCancellation => 'Annulation tardive';

  @override
  String get invoiceKindDeposit => 'Reçu de dépôt';

  @override
  String get invoiceVoided => 'Annulée';

  @override
  String get walletQuickWithdraw => 'Retirer';

  @override
  String get walletQuickHistory => 'Historique';
}
