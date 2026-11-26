// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'Language';

  @override
  String get languageSubtitle => 'App language';

  @override
  String get languagePickerTitle => 'Choose your language';

  @override
  String get languagePickerSubtitle =>
      'Latache will use this for the app, and for the notifications and emails we send you.';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSubtitle => 'Choose how Latache looks on this phone.';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get appearanceFollowsPhone =>
      'Latache switches with your phone\'s light or dark setting.';

  @override
  String get appearanceStays =>
      'Latache stays this way whatever your phone is set to.';

  @override
  String get themeSwitchToDark => 'Switch to dark mode';

  @override
  String get themeSwitchToLight => 'Switch to light mode';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navMessages => 'Messages';

  @override
  String get navWallet => 'Wallet';

  @override
  String get navProfile => 'Profile';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionClose => 'Close';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionApprove => 'Approve';

  @override
  String get actionDecline => 'Decline';

  @override
  String get actionAccept => 'Accept';

  @override
  String get profileAccount => 'Account';

  @override
  String get profilePreferences => 'Preferences';

  @override
  String get profileSupport => 'Support';

  @override
  String get profilePersonalInformation => 'Personal Information';

  @override
  String get profilePersonalInformationSubtitle => 'Update your details';

  @override
  String get profileSavedAddresses => 'Saved Addresses';

  @override
  String get profileSavedTaskers => 'Favourite Taskers';

  @override
  String get profilePaymentMethods => 'Payment Methods';

  @override
  String get profilePrivacy => 'Privacy & Security';

  @override
  String get profilePrivacySubtitle => 'Password, 2FA';

  @override
  String get profileRateApp => 'Rate the App';

  @override
  String get profileRateAppSubtitle => 'Share your feedback';

  @override
  String get profileHelp => 'Help & Support';

  @override
  String get profileHelpSubtitle =>
      'Contact support, your requests and disputes';

  @override
  String get profileLogOut => 'Log Out';

  @override
  String get profileLogOutConfirm => 'Log out of Latache?';

  @override
  String get bookingStatusPending => 'Pending';

  @override
  String get bookingStatusPaymentDue => 'Payment Due';

  @override
  String get bookingStatusBooked => 'Booked';

  @override
  String get bookingStatusOnTheWay => 'On the Way';

  @override
  String get bookingStatusArrived => 'Arrived';

  @override
  String get bookingStatusInProgress => 'In Progress';

  @override
  String get bookingStatusAwaitingApproval => 'Awaiting Approval';

  @override
  String get bookingStatusCompleted => 'Completed';

  @override
  String get bookingStatusCancelled => 'Cancelled';

  @override
  String get bookingStatusDisputed => 'Disputed';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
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
  String get homeWhatService => 'What service do you need?';

  @override
  String get homeServiceCategories => 'Service Categories';

  @override
  String get homeFeaturedTaskers => 'Featured Taskers';

  @override
  String get homeTopRated => 'Top rated around you this week';

  @override
  String get homeViewAll => 'View All';

  @override
  String get homeFindTasker => 'Find a Tasker';

  @override
  String get homePickTrade => 'Pick a trade to see who is nearby';

  @override
  String get homeSavedTaskers => 'Favourite Taskers';

  @override
  String get homeYourSavedTaskers => 'Favourite Taskers';

  @override
  String get homeNoReviews => 'No reviews yet — be the first to hire.';

  @override
  String get homeViewProfile => 'View Profile';

  @override
  String get homeBookNow => 'Book Now';

  @override
  String get homeBookAgain => 'Book Again';

  @override
  String get homeApplyFilters => 'Apply Filters';

  @override
  String get homeDistance => 'Distance';

  @override
  String get homeHourlyRate => 'Hourly Rate';

  @override
  String get homeExperience => 'Experience';

  @override
  String get homeJobsDone => 'Jobs Done';

  @override
  String get homeSearchAddress => 'Search street, area or city';

  @override
  String get homeAddressHint =>
      'Start typing an address, or use your current location.';

  @override
  String get homeSelectDateTime => 'Schedule Your Task';

  @override
  String get homeDateTime => 'Date & Time';

  @override
  String get homeDate => 'Date';

  @override
  String get homeTime => 'Time';

  @override
  String get homeFlexible => 'Flexible';

  @override
  String get homeToday => 'Today';

  @override
  String get homePhotosOfJob => 'Photos of the job';

  @override
  String get homeAddPhotos => 'Add photos of the job';

  @override
  String get homeRemovePhoto => 'Remove photo';

  @override
  String get homeContinueToPayment => 'Continue Booking';

  @override
  String get bookingVenueTitle => 'Where is the job?';

  @override
  String get bookingVenueLabel => 'Venue address';

  @override
  String get bookingVenueHint => 'Street, building, area';

  @override
  String get bookingVenueNote =>
      'Filled in from your service location. Change it if the job is somewhere else.';

  @override
  String get bookingSuiteLabel => 'Apartment / Suite';

  @override
  String get bookingSuiteHint => 'Apt 4B, floor 2 (optional)';

  @override
  String get errEnterVenueAddress => 'Enter the address where the job is';

  @override
  String get homeCostEstimate => 'Review Your Booking';

  @override
  String get homeService => 'Service';

  @override
  String get homeServiceTotal => 'Service Total';

  @override
  String get homePlatformFee => 'Platform Fee';

  @override
  String get homeServiceSurcharge => 'Service Surcharge';

  @override
  String get homeTip => 'Tip';

  @override
  String get homeDonation => 'Donation';

  @override
  String get homeTotalCost => 'Total Cost';

  @override
  String get homeEstimatedTime => 'Estimated Time';

  @override
  String get homeLocation => 'Location';

  @override
  String get homeTasker => 'Tasker';

  @override
  String get homeTaskerProfile => 'Tasker Profile';

  @override
  String get homeTaskDetails => 'Task details';

  @override
  String get homeTrackTask => 'Track Task';

  @override
  String get homeViewInTasks => 'View in Tasks';

  @override
  String get homeBackToTasks => 'Back to Tasks';

  @override
  String get homeMessageTasker => 'Message Tasker';

  @override
  String get homeChoosePayment => 'Choose payment';

  @override
  String get homeCash => 'Cash';

  @override
  String get homeCashSubtitle =>
      'Pay your tasker in person when the job is done';

  @override
  String get tasksBooked => 'Booked Tasks';

  @override
  String get tasksHistory => 'History';

  @override
  String get tasksReviews => 'Reviews';

  @override
  String get tasksNoBooked => 'You have no booked tasks yet.';

  @override
  String get tasksNoPast => 'No past tasks yet.';

  @override
  String get tasksNoReviews => 'You have not left any reviews yet.';

  @override
  String get tasksShowMore => 'Show more tasks';

  @override
  String get tasksPreviouslyHired => 'Previously Hired';

  @override
  String get tasksPreviouslyHiredSubtitle =>
      'Taskers you have worked with in the past';

  @override
  String get tasksTotalBookings => 'Active Bookings';

  @override
  String get tasksAvgRating => 'Ratings You Gave';

  @override
  String get profileAvgRating => 'Avg. Rating';

  @override
  String get tasksCompletionRate => 'Completion Rate';

  @override
  String get tasksStatActiveHint => 'Open right now';

  @override
  String get tasksStatRatingHint => 'Your average for taskers';

  @override
  String get tasksStatCompletionHint => 'Finished, not cancelled';

  @override
  String get tasksJobDay => 'Job day';

  @override
  String get tasksRequested => 'Requested';

  @override
  String get tasksSendReminder => 'Send Reminder';

  @override
  String get tasksStartChat => 'Start Chat';

  @override
  String get tasksEdit => 'Edit';

  @override
  String get tasksView => 'View';

  @override
  String get msgTitle => 'Messages';

  @override
  String get msgEmpty => 'No messages yet — say hello.';

  @override
  String get msgSend => 'Send';

  @override
  String get msgHint => 'Share a message';

  @override
  String get msgSendPhotos => 'Send photos';

  @override
  String get msgAddMorePhotos => 'Add more photos';

  @override
  String get walletTitle => 'My Wallet';

  @override
  String get walletLatache => 'Latache Wallet';

  @override
  String get walletAddFunds => 'Add funds';

  @override
  String get walletAmount => 'Amount';

  @override
  String get walletRecentTransactions => 'Recent Transactions';

  @override
  String get walletMoneyIn => 'Money In';

  @override
  String get walletMoneyOut => 'Money Out';

  @override
  String get walletPaymentMethods => 'Payment Methods';

  @override
  String get walletAddPaymentMethod => 'Add Payment Method';

  @override
  String get walletAddCard => 'Add New Credit/Debit Card';

  @override
  String get walletNoCards => 'No cards saved yet.';

  @override
  String get walletNoCardsHint => 'No cards yet — add one to pay faster.';

  @override
  String get walletBookingStatus => 'Booking status';

  @override
  String get walletBookingTotal => 'Booking total';

  @override
  String get walletPaymentReference => 'Payment reference';

  @override
  String get walletDirection => 'Direction';

  @override
  String get supportTitle => 'Help & Support';

  @override
  String get supportHowCanWeHelp => 'How can we help?';

  @override
  String get supportContact => 'Contact support';

  @override
  String get supportYourRequests => 'Your requests';

  @override
  String get supportYourDisputes => 'Your disputes';

  @override
  String get supportDisputesSubtitle => 'Problems you reported with a job';

  @override
  String get supportNoRequests => 'No support requests yet.';

  @override
  String get supportSubject => 'Subject';

  @override
  String get supportTellUsMore => 'Tell us more';

  @override
  String get supportWhatIsItAbout => 'What is it about?';

  @override
  String get supportScreenshots => 'Screenshots';

  @override
  String get supportSendToSupport => 'Send to support';

  @override
  String get supportWriteToSupport => 'Write to support';

  @override
  String get supportCloseRequest => 'Close this request?';

  @override
  String get supportReopen => 'Still need help? Reopen';

  @override
  String get supportSendRating => 'Send rating';

  @override
  String get taskJobDetails => 'Job details';

  @override
  String get taskPayment => 'Payment';

  @override
  String get taskRate => 'Rate';

  @override
  String get taskPlatformFee => 'Platform fee';

  @override
  String get taskServiceCharge => 'Service charge';

  @override
  String get taskDiscount => 'Discount';

  @override
  String get taskAddTime => 'Add time';

  @override
  String get taskAddTimeWhenUp =>
      'You can add time once the booked time is up.';

  @override
  String get uiTaskTimerTag => 'TASK TIMER';

  @override
  String get uiTaskNotes => 'Task notes';

  @override
  String get uiFileComplaint => 'File a complaint';

  @override
  String get uiElapsedTime => 'Elapsed Time';

  @override
  String get uiWorkUnderway => 'Work is underway.';

  @override
  String get uiTimerStoppedLine => 'The timer has stopped.';

  @override
  String get activeTimerOpen => 'Open your task timer';

  @override
  String get activeTimerRunning => 'Timer running';

  @override
  String get activeTimerPaused => 'Timer paused';

  @override
  String get activeTimerOver => 'Over the booked time';

  @override
  String activeTimersCount(int count) {
    return '$count timers running';
  }

  @override
  String get activeTimersHide => 'Hide';

  @override
  String get scheduleMoreDates => 'More dates';

  @override
  String get scheduleNoSlotsDay => 'No slots';

  @override
  String get customSheetTitle => 'Request a custom time';

  @override
  String customSheetNote(String name) {
    return 'Pick any day and time. $name will accept or decline it.';
  }

  @override
  String get customSheetDate => 'Date';

  @override
  String get customSheetTime => 'Time';

  @override
  String get customSheetConfirm => 'Request this time';

  @override
  String get uiChooseATime => 'Choose a time';

  @override
  String scheduleSlotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots',
      one: '1 slot',
    );
    return '$_temp0';
  }

  @override
  String get taskAddMoreTime => 'Add more time';

  @override
  String get taskReschedule => 'Reschedule';

  @override
  String get taskMessageYourTasker => 'Message your Tasker';

  @override
  String get taskRequestNewTime => 'Request new time';

  @override
  String get taskNewCode => 'New code';

  @override
  String get taskCopyCode => 'Copy code';

  @override
  String get taskCodeCopied => 'Code copied';

  @override
  String get taskGetCompletionCode => 'Get completion code';

  @override
  String get taskApproveComplete => 'Approve & complete';

  @override
  String get taskJobComplete => 'Job complete';

  @override
  String get taskUnderReview => 'This booking is under review';

  @override
  String get taskTopUpWallet => 'Top up wallet';

  @override
  String get taskTryPaymentAgain => 'Try the payment again';

  @override
  String get taskReviewHint => 'What went well? Anything to improve?';

  @override
  String get authLogin => 'Login';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authEmail => 'Email Address';

  @override
  String get authPassword => 'Password';

  @override
  String get authNewPassword => 'New Password';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authConfirmNewPassword => 'Confirm New Password';

  @override
  String get authResetPassword => 'Reset Password';

  @override
  String get authSendResetCode => 'Send Reset Code';

  @override
  String get authVerifyContinue => 'Verify & Continue';

  @override
  String get authFirstName => 'First Name';

  @override
  String get authLastName => 'Last Name';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authContinueApple => 'Continue with Apple';

  @override
  String get callAccept => 'Accept';

  @override
  String get callDecline => 'Decline';

  @override
  String get callSpeaker => 'Speaker';

  @override
  String get callFlip => 'Flip';

  @override
  String get disputeTitle => 'Dispute';

  @override
  String get disputeReportProblem => 'Report a problem';

  @override
  String get disputeWhatWentWrong => 'What went wrong?';

  @override
  String get disputeTellUs => 'Tell us what happened';

  @override
  String get disputePhotos => 'Photos';

  @override
  String get disputeAddPhotos => 'Add photos';

  @override
  String get disputeAddEvidence => 'Add evidence';

  @override
  String get disputeEvidenceHint => 'Photos that show support what happened.';

  @override
  String get disputeSubmitReport => 'Submit report';

  @override
  String get disputeWhatYouReported => 'What you reported';

  @override
  String get disputeUpdates => 'Updates & comments';

  @override
  String get disputeAddComment => 'Add a comment';

  @override
  String get disputeNeedsEvidence => 'Support needs more evidence';

  @override
  String get disputeAppeal => 'Appeal decision';

  @override
  String get disputeSendAppeal => 'Send appeal';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileSaveChanges => 'Save Changes';

  @override
  String get profileYourName => 'Your name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileDateOfBirth => 'Date of Birth';

  @override
  String get profileAccountType => 'Account Type';

  @override
  String get profileTasksDone => 'Tasks Done';

  @override
  String get profileAddAddress => 'Add New Address';

  @override
  String get profileNoAddresses => 'No saved addresses yet.';

  @override
  String get profileLogOutQuestion => 'Log out?';

  @override
  String get profileLogOutBody =>
      'You will need to sign in again to book a tasker.';

  @override
  String get utilsPhoneNumber => 'Phone Number';

  @override
  String get utilsSearchCountry => 'Search country or code';

  @override
  String get utilsTakePhoto => 'Take photo';

  @override
  String get uiBack => 'Back';

  @override
  String get uiRetry => 'Retry';

  @override
  String get uiTryAgain => 'Try Again';

  @override
  String get uiChange => 'Change';

  @override
  String get serviceChooseTitle => 'Choose a service location';

  @override
  String get serviceNoSavedAddresses =>
      'You have no saved addresses yet. Search or pick a place on the map.';

  @override
  String get servicePickOnMap => 'Search or pick on the map';

  @override
  String get serviceDefaultTag => 'Default';

  @override
  String get uiRemove => 'Remove';

  @override
  String get uiUndo => 'Undo';

  @override
  String get uiKeep => 'Keep';

  @override
  String get uiShowMore => 'Show more';

  @override
  String get uiStatus => 'Status';

  @override
  String get uiType => 'Type';

  @override
  String get uiVerified => 'Verified';

  @override
  String get uiFilters => 'Filters';

  @override
  String get uiClearFilters => 'Clear filters';

  @override
  String get uiSelectCountry => 'Select country';

  @override
  String get uiNoInternet =>
      'No internet connection. Please check your network and try again.';

  @override
  String get uiServerSlow =>
      'The server took too long to respond. Please try again.';

  @override
  String get uiNoSession =>
      'The server did not return a session. Please try again.';

  @override
  String get uiSignIn => 'Sign in';

  @override
  String get uiWelcome => 'Welcome!';

  @override
  String get uiForgotPassword => 'Forgot Password?';

  @override
  String get uiNotAMember => 'Not a member? ';

  @override
  String get uiRegisterNow => 'Register now';

  @override
  String get uiAlreadyHaveAccount => 'Already have an account? ';

  @override
  String get uiCreateAnAccount => 'Create an Account';

  @override
  String get uiEnterDetails => 'Enter your details to get started';

  @override
  String get uiContinueAsGuest => 'Continue as guest';

  @override
  String get uiOrContinueWith => 'Or continue with';

  @override
  String get uiKeepBrowsing => 'Keep browsing';

  @override
  String get uiStaySignedIn => 'Stay Signed In';

  @override
  String get uiVerifyAccount => 'Verify Account';

  @override
  String get uiEnterCode => 'ENTER 6-DIGIT CODE';

  @override
  String get uiResendCode => 'Resend Code';

  @override
  String get uiUseDifferentEmail => 'Use a different email';

  @override
  String get uiBackToLogin => 'Back to Login';

  @override
  String get uiAvailableBalance => 'Available Balance';

  @override
  String get uiCurrentBalance => 'Current Balance';

  @override
  String get uiAddFunds => 'Add Funds';

  @override
  String get uiTransactions => 'Transactions';

  @override
  String get uiTransactionDetails => 'Transaction Details';

  @override
  String get uiTransactionId => 'Transaction ID';

  @override
  String get uiNoTransactions => 'Your transactions will appear here.';

  @override
  String get uiThisMonth => 'This month';

  @override
  String get uiPaidFor => 'Paid for';

  @override
  String get uiPayWith => 'Pay with';

  @override
  String get uiNewCard => 'New card';

  @override
  String get uiAddCard => 'Add a card';

  @override
  String get uiCreditDebitCard => 'Credit or Debit Card';

  @override
  String get uiCardHolder => 'CARD HOLDER';

  @override
  String get uiSavePaymentMethod => 'Save Payment Method';

  @override
  String get uiManagePaymentMethods => 'Manage payment methods';

  @override
  String get uiRemoveCard => 'Remove card?';

  @override
  String get uiWalletPayHint =>
      'Pay for your bookings straight from your wallet';

  @override
  String get uiBookingSummary => 'Booking Summary';

  @override
  String get uiCostBreakdown => 'Cost Breakdown';

  @override
  String get uiTotalAmount => 'Total Amount';

  @override
  String get uiTaskId => 'Task ID';

  @override
  String get uiPerHour => 'per hr';

  @override
  String get uiServiceLocation => 'Service location';

  @override
  String get uiCertifications => 'Certifications';

  @override
  String get uiJobsTogether => 'Jobs Together';

  @override
  String get uiShowMoreTaskers => 'Show more taskers';

  @override
  String get uiNoSavedTaskers => 'No favourite taskers yet';

  @override
  String get uiTrustedPeople => 'The people you trust, ready to book again';

  @override
  String get uiViewTask => 'View task';

  @override
  String get uiAboutToStart => 'About to start';

  @override
  String get uiApproveFinished => 'Approve the finished job';

  @override
  String get uiTimerStopped =>
      'The timer has stopped. Approve when you are happy with it.';

  @override
  String get uiTimerLoading => 'The timer shows here once it has loaded.';

  @override
  String get uiCheckWorkCode =>
      'Check the work, then share the completion code';

  @override
  String get uiNoMessages => 'No messages yet.';

  @override
  String get uiMessage => 'Message';

  @override
  String get uiVoiceCall => 'Voice call';

  @override
  String get uiVideoCall => 'Video call';

  @override
  String get uiAvailableToDiscuss => 'Available to discuss any details';

  @override
  String get uiCloseRequest => 'Close request';

  @override
  String get uiProblemSolved => 'My problem is solved — close request';

  @override
  String get uiCloseRequestHint =>
      'Do this once your problem is sorted. You can reopen it later.';

  @override
  String get uiSendScreenshots => 'Send screenshots or photos';

  @override
  String get uiAddScreenshots => 'Add screenshots or photos';

  @override
  String get uiUpToFive => 'Up to 5 at a time.';

  @override
  String get uiNoComments => 'No comments yet.';

  @override
  String get uiSendComment => 'Send comment';

  @override
  String get uiAppealDecision => 'Appeal the decision';

  @override
  String get uiWhyReview => 'Why should the decision be reviewed again?';

  @override
  String get uiWithdraw => 'Withdraw';

  @override
  String get uiWithdrawDispute => 'Withdraw dispute';

  @override
  String get uiWithdrawDisputeQ => 'Withdraw this dispute?';

  @override
  String get uiWithdrawRequest => 'Withdraw request';

  @override
  String get uiWithdrawRequestQ => 'Withdraw this request?';

  @override
  String get uiKeepIt => 'Keep it';

  @override
  String get uiContactSupportBooking => 'Contact support about this booking';

  @override
  String get uiMarkAllRead => 'Mark all as read';

  @override
  String get uiWhereHelp => 'Where do you need help?';

  @override
  String get uiLocationWhy => 'We use it to find the taskers closest to you';

  @override
  String get uiUseCurrentLocation => 'Use my current location';

  @override
  String get uiFastestWay => 'Fastest way to see taskers near you';

  @override
  String get uiJustThisBooking => 'Just for this booking';

  @override
  String get uiRenameAddress => 'Rename address';

  @override
  String get uiAddNew => '+ Add New';

  @override
  String get uiLatacheMember => 'Latache Member';

  @override
  String get uiNoSlotsThatDay => 'Nothing free on this day — try another date.';

  @override
  String get uiSavedTaskersHint =>
      'Tap the heart on a tasker you like and they will wait here, ready to book again without searching.';

  @override
  String get uiNothingHereYet =>
      'Nothing to show here yet. Pull down to try again.';

  @override
  String get uiNoTaskersMatch =>
      'No taskers match these filters. Try widening the distance or the price.';

  @override
  String get uiRatingsNote =>
      'Ratings are filtered on the results this app already has, so the count can be lower than the total.';

  @override
  String get uiNoConversations =>
      'No conversations yet. Message a tasker from their profile or a booking and it will show up here.';

  @override
  String get uiResetEmailHint =>
      'Enter the email on your account and we will send you a 6-digit code to reset it.';

  @override
  String get uiGuestHint =>
      'You can keep browsing services and taskers without an account. Booking, messages and your wallet need one.';

  @override
  String get uiDescribeProblem =>
      'Describe the problem — what was agreed, and what actually happened.';

  @override
  String get uiWithdrawDisputeHint =>
      'Support stops looking into it, and the payment hold on the booking is released.';

  @override
  String get uiPrivacyPlaceholder =>
      'Password changes and two-factor authentication will live here.';

  @override
  String get uiAddressesHint =>
      'We use your saved addresses to help taskers find your location quickly. You can set a default address for a faster booking experience.';

  @override
  String get uiSupportIntro =>
      'Message Latache support about anything — a booking, a payment, or your account.';

  @override
  String get uiSupportFormIntro =>
      'Tell us what is wrong and a Latache support agent will reply here. You will get a notification.';

  @override
  String get uiCardsHint =>
      'Tap a card to remove it, or press and hold to make it your primary card at checkout.';

  @override
  String get uiPaymentSecurityNote =>
      'Your payment information is processed securely. We do not store full card details on our servers to ensure your privacy and safety.';

  @override
  String get uiPendingNote =>
      'Pending means the payment is still being confirmed. Your balance updates as soon as it is.';

  @override
  String get uiFailedPaymentNote =>
      'This did not go through, and no money moved. Keep the payment reference above if you contact support.';

  @override
  String get uiStripeFormNote =>
      'You will enter the card on Stripe’s secure form. Latache never sees the number.';

  @override
  String get uiChargedViaStripe =>
      'Charged to this card through Stripe. Your bank may ask you to approve it.';

  @override
  String get uiWalletTooLow =>
      'Your wallet balance is too low for this booking. Top up your wallet or choose another way to pay.';

  @override
  String get uiNoJobsPullDown =>
      'No jobs to show — pull down on the Tasks tab to refresh.';

  @override
  String get uiDurationReviewNote =>
      'The job ran past the time you authorised. Nothing is charged until you approve the extra time.';

  @override
  String get uiPaidFromWalletNote =>
      'Paid from your Latache wallet when the tasker accepts; any extra time at the end';

  @override
  String get uiChargedToCardNote =>
      'Charged to your card when the tasker accepts; any extra time at the end';

  @override
  String get uiAddressSearchOff =>
      'Address search is not configured in this build.\nYou can still use your current location.';

  @override
  String get uiPerHourShort => '/hour';

  @override
  String get uiForgotPasswordLower => 'Forgot password?';

  @override
  String get uiNoOtherTimes => 'No other times that day.';

  @override
  String get uiPayUnsavedCard => 'Pay with a card that is not saved';

  @override
  String get uiKeepAppOpen => 'Please keep the app open.';

  @override
  String get uiCouldNotLoadBooking =>
      'Could not load the booking this paid for.';

  @override
  String get uiAddressSearchOffShort =>
      'Address search is not configured in this build';

  @override
  String get uiAddressLabelHint => 'Home, Office, Mum’s place…';

  @override
  String get uiJobDescriptionHint =>
      'e.g. The kitchen tap drips and the cabinet under the sink is damp. Parking is on the street.';

  @override
  String get uiCodeSentTo => 'Enter the 6-digit code we sent to';

  @override
  String uiMinimumCallout(String duration) {
    return 'This tasker bills a minimum call-out, so the estimate covers $duration.';
  }

  @override
  String uiReviewHelps(String name) {
    return 'Your review helps other customers choose, and helps $name grow.';
  }

  @override
  String uiSupportRespondBy(String time) {
    return 'Support aims to respond by $time.';
  }

  @override
  String uiReportHoldsPayment(String name) {
    return 'Latache support reviews every report. $name’s payment for this job is held until it is resolved.';
  }

  @override
  String uiFollowOnMap(String day) {
    return 'You can follow them on the map once they set off on $day.';
  }

  @override
  String uiPayOrCash(String name) {
    return 'Pay the estimate to confirm the booking, or choose cash to pay $name in person when the job is done. $name can set off once it is confirmed.';
  }

  @override
  String get valEnterEmail => 'Please enter your email';

  @override
  String get valValidEmail => 'Please enter a valid email address';

  @override
  String get valEnterPassword => 'Please enter your password';

  @override
  String get valEnterAPassword => 'Please enter a password';

  @override
  String get valPasswordMin8 => 'Password must be at least 8 characters';

  @override
  String get valUseAtLeast8 => 'Use at least 8 characters';

  @override
  String get valIncludeLetterNumberSpecial =>
      'Include a letter, a number and a special character';

  @override
  String get valEnterNewPassword => 'Please enter a new password';

  @override
  String get valConfirmPassword => 'Please confirm your password';

  @override
  String get valPasswordsMismatch => 'Passwords do not match';

  @override
  String get valFullCode => 'Please enter the full 6-digit code';

  @override
  String get valEnterFirstName => 'Please enter your first name';

  @override
  String get valEnterLastName => 'Please enter your last name';

  @override
  String get valEnterPhone => 'Please enter your phone number';

  @override
  String get valPhoneTooShort => 'Phone number looks too short';

  @override
  String get errInvalidPhoneNumber =>
      'Enter a valid phone number for the selected country.';

  @override
  String get valAcceptTerms => 'Please accept the Terms and Conditions';

  @override
  String get uiTermsAndConditions => 'Terms and Conditions';

  @override
  String get uiPrivacyPolicy => 'Privacy Policy';

  @override
  String get uiIAgreeToThe => 'I agree to the ';

  @override
  String get uiAndHaveReviewedThe => ' and have reviewed the ';

  @override
  String uiWillOpenHere(String what) {
    return '$what will open here';
  }

  @override
  String get uiNewCodeOnWay => 'A new code is on its way';

  @override
  String uiResendCodeIn(String timer) {
    return 'Resend code in $timer';
  }

  @override
  String get uiAccountVerified => 'Account verified successfully';

  @override
  String get uiCouldNotStartBrowsing =>
      'Could not start browsing. Please check your connection.';

  @override
  String uiAcceptedPayToConfirm(String name) {
    return '$name accepted — pay to confirm';
  }

  @override
  String uiAcceptedYourRequest(String name) {
    return '$name accepted your request';
  }

  @override
  String get uiRequestWithdrawnToast => 'Request withdrawn';

  @override
  String get uiCouldNotWithdrawRequest => 'Could not withdraw the request';

  @override
  String get uiRequestWithdrawn => 'Request Withdrawn';

  @override
  String get uiRequestSent => 'Request Sent';

  @override
  String get uiRequestSentBang => 'Request Sent!';

  @override
  String get uiPaymentDue => 'Payment Due';

  @override
  String get uiAcceptedPaymentDue => 'Accepted — Payment Due';

  @override
  String get uiBookingConfirmedTitle => 'Booking Confirmed';

  @override
  String get uiBookingConfirmedBang => 'Booking Confirmed!';

  @override
  String uiSlotBackToCalendar(String name) {
    return 'The slot has gone back to $name’s calendar';
  }

  @override
  String uiHasYourRequest(String name) {
    return 'Waiting for $name to accept. You won’t be charged until then.';
  }

  @override
  String uiAcceptedChoosePay(String name) {
    return '$name accepted. Choose how to pay — card, wallet or cash — to confirm the booking.';
  }

  @override
  String uiAcceptedTaskBooked(String name) {
    return '$name accepted — your task is booked';
  }

  @override
  String uiMessageName(String name) {
    return 'Message $name';
  }

  @override
  String uiBookingDetailsSentToChat(String name) {
    return 'Your booking details were sent to $name in chat.';
  }

  @override
  String uiNothingMatchesQuery(String query) {
    return 'Nothing matches “$query”';
  }

  @override
  String uiShowingTaskersNear(String place) {
    return 'Showing taskers near $place';
  }

  @override
  String get uiSeeYourTasks => 'see your tasks';

  @override
  String get uiMessageYourTaskers => 'message your taskers';

  @override
  String get uiUseYourWallet => 'use your wallet';

  @override
  String get uiSeeYourProfile => 'see your profile';

  @override
  String get uiFindingTaskersNearYou => 'Finding taskers near you…';

  @override
  String get uiNoTaskersInAreaYet => 'No taskers are working in this area yet.';

  @override
  String get uiWelcomeToLatache => 'Welcome to Latache';

  @override
  String uiWelcomeBackName(String name) {
    return 'Welcome back, $name';
  }

  @override
  String uiJobsCount(int count) {
    return '$count jobs';
  }

  @override
  String uiKmAway(String km) {
    return '$km km';
  }

  @override
  String uiTasksDoneCount(int count) {
    return '$count tasks done';
  }

  @override
  String uiUpToPhotosPerRequest(int count) {
    return 'Up to $count photos per request';
  }

  @override
  String uiShowWhatNeedsDoing(String name, int room) {
    return 'Show $name what needs doing — up to $room more.';
  }

  @override
  String get uiWordCamera => 'camera';

  @override
  String get uiWordPhotos => 'photos';

  @override
  String get uiChoosePhotos => 'Choose photos';

  @override
  String uiCouldNotOpenWhat(String what) {
    return 'Latache could not open your $what. Check its access in Settings.';
  }

  @override
  String get uiCouldNotOpenPhotos =>
      'Latache could not open your photos. Check its access in Settings.';

  @override
  String get uiSwitchToNormalForDay => 'Switch to Normal to pick another day.';

  @override
  String uiNoPublishedTimes(String name) {
    return '$name has not published any times yet.';
  }

  @override
  String get uiPickDateToSeeTimes =>
      'Pick a date to see the times that are free.';

  @override
  String uiTimesShownIn(String zone) {
    return 'Times shown in $zone';
  }

  @override
  String uiTellWhatJobInvolves(String name) {
    return 'Tell $name what the job involves. Photos help them see it before they arrive.';
  }

  @override
  String get uiServiceLocationTitle => 'Service Location';

  @override
  String get uiTaskDetailsLabel => 'Task Details';

  @override
  String get uiSelectDate => 'Available Date';

  @override
  String get uiSelectTime => 'Available Time';

  @override
  String get uiChooseAnAddress => 'Choose an address';

  @override
  String get uiPhotoDidNotUpload => 'Photo did not upload. Retry';

  @override
  String get uiPhotoUploading => 'Photo uploading';

  @override
  String get uiPhotoAdded => 'Photo added';

  @override
  String get uiRemoveFromSavedTaskers => 'Remove from favourite taskers';

  @override
  String get uiSaveTasker => 'Save tasker';

  @override
  String get uiRemovedFromSaved => 'Removed from your favourite taskers';

  @override
  String uiNameRemovedFromSaved(String name) {
    return '$name removed from favourites';
  }

  @override
  String get uiKeepForNextTime => 'The one you keep for next time';

  @override
  String get uiBookPeopleYouTrust => 'Book the people you trust again';

  @override
  String get uiSeeAll => 'See All';

  @override
  String uiSeeAllCount(int total) {
    return 'See All ($total)';
  }

  @override
  String get uiSendRequest => 'Send Booking Request';

  @override
  String uiSendRequestWith(String label) {
    return 'Send Booking Request · $label';
  }

  @override
  String get uiNoPaymentNow => 'No payment now. ';

  @override
  String uiOnceAcceptsChoosePay(String name) {
    return 'Once $name accepts, you choose card, wallet or cash and pay to confirm the booking.';
  }

  @override
  String get uiYourTaskerLower => 'your tasker';

  @override
  String get uiYourTasker => 'Your tasker';

  @override
  String get uiAnyTimeThatDay => 'Any time that day';

  @override
  String uiFromTime(String time) {
    return 'From $time';
  }

  @override
  String get uiEarliestStart => 'Earliest start';

  @override
  String get uiLatestFinish => 'Latest finish';

  @override
  String get uiTaskCategory => 'Task Category';

  @override
  String get uiDistanceRadius => 'Distance Radius';

  @override
  String get uiAllTaskers => 'All Taskers';

  @override
  String get uiAvailableTaskers => 'Available Taskers';

  @override
  String get uiMoreFilters => 'More Filters';

  @override
  String get uiOnRequest => 'On request';

  @override
  String get uiWorksIn => 'Works in';

  @override
  String get uiWorkPhotos => 'Work Photos';

  @override
  String uiUpToPhotosPerMessage(int count) {
    return 'Up to $count photos per message';
  }

  @override
  String uiShowTheJob(int room) {
    return 'Show the job — up to $room more.';
  }

  @override
  String uiShowNameTheJob(String name, int room) {
    return 'Show $name the job — up to $room more.';
  }

  @override
  String get uiOnlineStatus => 'Online';

  @override
  String uiLastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String uiNotAvailableYet(String what) {
    return '$what is not available yet';
  }

  @override
  String get uiNotSent => 'Not sent';

  @override
  String get uiNotSentTapRetry => 'Not sent · Tap to retry';

  @override
  String get uiTypeAMessage => 'Type a message…';

  @override
  String get uiAddACaption => 'Add a caption…';

  @override
  String uiRemovePhotoNumber(int index) {
    return 'Remove photo $index';
  }

  @override
  String get uiBookingChat => 'Booking chat';

  @override
  String get uiConversationOptions => 'Conversation options';

  @override
  String uiShowWhatWentWrong(int room) {
    return 'Show what went wrong — up to $room more.';
  }

  @override
  String get uiProblemNotReported =>
      'The problem could not be reported. Please try again.';

  @override
  String uiAtLeastChars(int count) {
    return 'At least $count characters';
  }

  @override
  String uiProposedResolution(String type) {
    return 'Proposed resolution: $type';
  }

  @override
  String uiDecisionLabel(String type) {
    return 'Decision: $type';
  }

  @override
  String uiRefundOf(String amount) {
    return 'Refund of $amount';
  }

  @override
  String uiPleaseRespondBy(String time) {
    return 'Please respond by $time.';
  }

  @override
  String get uiYouAcceptedResolution => 'You accepted this resolution.';

  @override
  String get uiYouDeclinedResolution => 'You declined this resolution.';

  @override
  String get uiYourRatingOfHandling => 'Your rating of how this was handled';

  @override
  String get uiHowDidWeHandle => 'How did we handle this?';

  @override
  String get notifCategoryAll => 'All';

  @override
  String get notifCategoryPayments => 'Payments';

  @override
  String get notifCategorySystem => 'System';

  @override
  String get uiNothingToCatchUp => 'Nothing to catch up on yet.';

  @override
  String uiNothingHereUnder(String category) {
    return 'Nothing here under $category.';
  }

  @override
  String get uiChangeProfilePhoto => 'Change Profile Photo';

  @override
  String get uiSelectDateOfBirth => 'Select your date of birth';

  @override
  String get uiFullName => 'Full Name';

  @override
  String get uiEmailAddress => 'Email Address';

  @override
  String get uiEmailCannotChange => 'Your email address can\'t be changed.';

  @override
  String get uiPhoneNumber => 'Phone Number';

  @override
  String get uiBio => 'Bio';

  @override
  String get uiBioHint => 'Tell us a little about yourself';

  @override
  String get uiYourFavouriteTaskers => 'Your favourite taskers';

  @override
  String get uiTapHeartToSave => 'Tap the heart on a tasker to save them';

  @override
  String get uiStoreReviewPrompt =>
      'The store review prompt will open from here.';

  @override
  String get uiUploadingPhoto => 'Uploading photo…';

  @override
  String uiUpToMore(int room) {
    return 'Up to $room more.';
  }

  @override
  String get uiRequestNotSent =>
      'Your request could not be sent. Please try again.';

  @override
  String uiAboutYourBooking(String label) {
    return 'About your booking: $label';
  }

  @override
  String get uiWhatHappenedHint => 'What happened, and what you expected.';

  @override
  String get uiSupportWaitingReply => 'Support is waiting for your reply.';

  @override
  String get uiRequestFinished => 'This request is finished.';

  @override
  String uiAgentIsOnIt(String name) {
    return '$name from Latache support is on it.';
  }

  @override
  String get uiAgentWillReplySoon =>
      'An agent will reply soon. You will get a notification.';

  @override
  String get uiLatacheSupport => 'Latache support';

  @override
  String uiNameSupport(String name) {
    return '$name · Support';
  }

  @override
  String get uiYourRatingOfHelp => 'Your rating of this help';

  @override
  String get uiHowDidSupportDo => 'How did support do?';

  @override
  String uiWhatCopied(String what) {
    return '$what copied';
  }

  @override
  String uiCopyWhat(String what) {
    return 'Copy $what';
  }

  @override
  String get uiIntoYourWallet => 'Into your wallet';

  @override
  String get uiOutOfYourWallet => 'Out of your wallet';

  @override
  String get uiViewAll => 'View All';

  @override
  String get uiPreparingPayment => 'Preparing your payment…';

  @override
  String get uiConfirmingPayment => 'Confirming your payment…';

  @override
  String uiChargingCard(String card) {
    return 'Charging $card…';
  }

  @override
  String get uiUpdatingBalance => 'Updating your balance…';

  @override
  String get uiSavedCards => 'Saved cards';

  @override
  String get uiContinueToCardDetails => 'Continue to card details';

  @override
  String uiPayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String uiAddingToWallet(String amount, String status) {
    return 'Adding $amount to your wallet. $status';
  }

  @override
  String get uiCardholderName => 'Cardholder Name';

  @override
  String get uiCardDetails => 'Card Details';

  @override
  String get uiYourCards => 'Your Cards';

  @override
  String get disputeCatPoorQuality => 'Poor quality work';

  @override
  String get disputeCatMissedAppointment => 'Tasker didn’t show up';

  @override
  String get disputeCatOvercharged => 'I was overcharged';

  @override
  String get disputeCatUnprofessional => 'Unprofessional behaviour';

  @override
  String get disputeCatMisbehaved => 'Misconduct';

  @override
  String get disputeCatSafety => 'Safety concern';

  @override
  String get disputeCatScopeChange => 'Job was different from agreed';

  @override
  String get disputeCatPayment => 'Payment problem';

  @override
  String get disputeCatOther => 'Something else';

  @override
  String uiRateName(String name) {
    return 'Rate $name';
  }

  @override
  String get uiYourReview => 'Your review';

  @override
  String get uiHowWasTheJob =>
      'How was the job? Your review helps others choose.';

  @override
  String get uiWriteAReview => 'Write a review';

  @override
  String get uiEditReview => 'Edit review';

  @override
  String uiDisputeLabel(String category) {
    return 'Dispute: $category';
  }

  @override
  String get uiSupportLookingInto =>
      'Support is looking into this. Tap to follow it.';

  @override
  String get uiTapToSeeResolved => 'Tap to see how it was resolved.';

  @override
  String get uiTaskDetailsTitle => 'Task details';

  @override
  String uiSuggestedNewTime(String name) {
    return '$name suggested a new time';
  }

  @override
  String uiWaitingToAccept(String name) {
    return 'Waiting for $name to accept';
  }

  @override
  String uiNothingChargedNow(String name) {
    return 'Nothing is charged now. Once $name accepts, you choose how to pay — card, wallet or cash. You can message them while you wait.';
  }

  @override
  String uiAcceptedChooseHowToPay(String name) {
    return '$name accepted — choose how to pay';
  }

  @override
  String uiEstimateCoversExtra(String duration) {
    return 'The estimate covers $duration; any extra time is billed at the end.';
  }

  @override
  String uiChooseByOrCancelled(String time) {
    return 'Choose by $time, or the booking is cancelled and you are not charged.';
  }

  @override
  String uiNameIsBooked(String name) {
    return '$name is booked';
  }

  @override
  String uiNameFinishedJob(String name) {
    return '$name finished the job';
  }

  @override
  String get uiCheckAndApprove =>
      'Check the work and approve it to complete the task.';

  @override
  String uiCheckAndApproveBy(String time) {
    return 'Check the work and approve it. It is approved automatically on $time if you do nothing.';
  }

  @override
  String get uiYouCancelledBooking => 'You cancelled this booking';

  @override
  String uiNameCancelledBooking(String name) {
    return '$name cancelled this booking';
  }

  @override
  String get uiCancelledPaymentLate =>
      'Cancelled — payment was not completed in time';

  @override
  String get uiRequestExpired => 'This request expired';

  @override
  String get uiBookingWasCancelled => 'This booking was cancelled';

  @override
  String uiNameHasArrived(String name) {
    return '$name has arrived';
  }

  @override
  String uiNameIsOnTheWay(String name) {
    return '$name is on the way';
  }

  @override
  String get uiLivePositionSoon =>
      'Their live position shows here as soon as it comes in.';

  @override
  String uiWaitingArrivalPhoto(String name) {
    return 'Waiting for $name’s arrival photo';
  }

  @override
  String get uiShareStartCode => 'Share the start code';

  @override
  String uiPhotographsFrontDoor(String name) {
    return '$name photographs your front door first. Then you can create the code that starts their timer.';
  }

  @override
  String uiCheckPhotoGiveCode(String name) {
    return 'Check the photo is your door, then give $name the code. The timer starts only when they enter it.';
  }

  @override
  String uiFrontDoorAt(String time) {
    return 'Front door · $time';
  }

  @override
  String get uiShowNewStartCode => 'Show a new start code';

  @override
  String get uiGetStartCode => 'Get start code';

  @override
  String uiStartsTimerWhenWork(String name) {
    return '$name starts the timer when work begins.';
  }

  @override
  String uiTimerStoppedGiveCode(String name) {
    return 'The timer has stopped. When you are happy, give $name the code to complete the job — that is when the final charge is made.';
  }

  @override
  String uiFinishedWorkAt(String time) {
    return 'Finished work · $time';
  }

  @override
  String get uiApproveExtraTime => 'Approve extra time';

  @override
  String uiApproveAndPay(String amount) {
    return 'Approve & pay $amount';
  }

  @override
  String get uiTopUpWallet => 'Top up wallet';

  @override
  String get uiAddACard => 'Add a card';

  @override
  String get uiConfirmPayment => 'Confirm payment';

  @override
  String get uiRetryPayment => 'Retry payment';

  @override
  String uiPaidThanks(String total) {
    return 'Paid $total. Thanks for booking with Latache.';
  }

  @override
  String uiPayInCash(String name, String total) {
    return 'Pay $name $total in cash.';
  }

  @override
  String uiPaidInCash(String total) {
    return 'Paid $total in cash.';
  }

  @override
  String uiPaymentProcessing(String total) {
    return 'Your payment of $total is processing.';
  }

  @override
  String get uiBankNeedsConfirm =>
      'Your bank needs you to confirm the payment.';

  @override
  String get uiPaymentDidNotGoThrough => 'The payment did not go through.';

  @override
  String get uiPaymentOnHoldDispute =>
      'Payment is on hold while the dispute is reviewed.';

  @override
  String uiReasonStillToPay(String reason, String total) {
    return '$reason. $total is still to pay.';
  }

  @override
  String uiWalletDoesNotCover(String total) {
    return 'Your wallet does not cover $total. Top it up to finish paying.';
  }

  @override
  String uiNoCardSaved(String total) {
    return 'There is no card saved to charge $total to. Add one to finish paying.';
  }

  @override
  String get uiRefunded => 'Refunded.';

  @override
  String get uiPartlyRefunded => 'Partly refunded.';

  @override
  String get uiFinalChargePreparing => 'The final charge is being prepared.';

  @override
  String uiRequestSentTo(String name) {
    return 'Request sent to $name';
  }

  @override
  String uiAcceptedPaymentDueName(String name) {
    return '$name accepted — payment due';
  }

  @override
  String uiNameIsWorking(String name) {
    return '$name is working';
  }

  @override
  String get uiReadyForApproval => 'Ready for your approval';

  @override
  String get uiJobCompleteShort => 'Job complete';

  @override
  String get uiUnderReviewShort => 'Under review';

  @override
  String uiCallName(String name) {
    return 'Call $name';
  }

  @override
  String get uiPaidWord => 'Paid';

  @override
  String get uiActionNeeded => 'Action needed';

  @override
  String get uiPendingWord => 'Pending';

  @override
  String get uiTax => 'Tax';

  @override
  String get uiTaxIncluded => 'Tax (included)';

  @override
  String get uiTotalCharged => 'Total charged';

  @override
  String get uiEstimatedTotal => 'Estimated total';

  @override
  String get uiPaidInCashToTasker => 'Paid in cash to your tasker';

  @override
  String get uiChoosePayOnAccept =>
      'You choose how to pay once the tasker accepts';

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
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String uiOverAuthorisedApproving(
    String extra,
    String authorised,
    String charge,
  ) {
    return '$extra over the $authorised you authorised. Approving charges $charge.';
  }

  @override
  String uiOverAuthorised(String over) {
    return '$over over the time you authorised.';
  }

  @override
  String uiOverAuthorisedAbout(String over, String cost) {
    return '$over over the time you authorised — about $cost more, plus fees and tax.';
  }

  @override
  String uiNeedsMoreTime(String name, String duration) {
    return '$name needs $duration more';
  }

  @override
  String get uiApprovingAddsTime =>
      'Approving adds the time to what you are billed for at the end.';

  @override
  String uiApprovingAboutCost(String cost) {
    return 'That is about $cost more, added to your final bill. You are billed for the time actually worked.';
  }

  @override
  String uiLetsKeepWorking(String name) {
    return 'Lets $name keep working past the time you booked. Nothing is charged now — you pay only for the time actually worked.';
  }

  @override
  String uiRatePerHour(String rate) {
    return 'Rate: $rate/hr';
  }

  @override
  String uiAddMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count minutes',
      one: 'Add 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get uiReasonPlansChanged => 'My plans changed';

  @override
  String get uiReasonWrongTime => 'I booked the wrong time';

  @override
  String get uiReasonFoundSomeoneElse => 'I found someone else';

  @override
  String get uiReasonNoLongerNeeded => 'The job is no longer needed';

  @override
  String get uiWithdrawThisRequestQ => 'Withdraw this request?';

  @override
  String get uiCancelThisBookingQ => 'Cancel this booking?';

  @override
  String uiToldStraightAway(String name) {
    return '$name is told straight away, and the slot goes back to their calendar.';
  }

  @override
  String get uiCancelBooking => 'Cancel booking';

  @override
  String get uiKeepRequest => 'Keep request';

  @override
  String get uiKeepBooking => 'Keep booking';

  @override
  String uiCouldNotLoadCalendar(String name) {
    return 'Could not load $name’s calendar';
  }

  @override
  String uiPickAnotherSlot(String name) {
    return 'Pick another open slot. $name confirms the new time before it is booked.';
  }

  @override
  String uiStarsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get uiRatingPoor => 'Poor';

  @override
  String get uiRatingCouldBeBetter => 'Could be better';

  @override
  String get uiRatingGood => 'Good';

  @override
  String get uiRatingGreat => 'Great';

  @override
  String get uiRatingExcellent => 'Excellent';

  @override
  String uiHowDidNameDo(String name) {
    return 'How did $name do?';
  }

  @override
  String get uiSubmitReview => 'Submit review';

  @override
  String get uiUpdateReview => 'Update review';

  @override
  String get uiStepRequested => 'Requested';

  @override
  String get uiStepAccepted => 'Accepted';

  @override
  String get uiStepOnTheWay => 'On the way';

  @override
  String get uiStepArrived => 'Arrived';

  @override
  String get uiStepWorking => 'Working';

  @override
  String get uiStepDone => 'Done';

  @override
  String uiPastAuthorised(String authorised) {
    return 'Past the $authorised you authorised. Extra time needs your approval before it is charged.';
  }

  @override
  String uiMinutesAuthorised(String authorised) {
    return '$authorised authorised';
  }

  @override
  String get uiTimerRunning => 'Running';

  @override
  String get uiTimerPaused => 'Paused';

  @override
  String get uiTimerStoppedWord => 'Stopped';

  @override
  String get uiTimerNotStarted => 'Not started';

  @override
  String get uiCodeExpired => 'This code has expired';

  @override
  String uiReadCodeTo(String name) {
    return 'Read this code to $name';
  }

  @override
  String uiExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get uiConfirmPayInCash => 'Confirm — pay in cash';

  @override
  String get uiPayNow => 'Pay now';

  @override
  String get uiLatacheWallet => 'Latache Wallet';

  @override
  String get uiCashWord => 'Cash';

  @override
  String get uiPayTaskerInPerson =>
      'Pay your tasker in person when the job is done';

  @override
  String uiBookNameAgain(String name) {
    return 'Book $name Again';
  }

  @override
  String get uiOneJobBooked => 'The one job you have booked with them';

  @override
  String get uiEveryJobBooked => 'Every job you have booked with them';

  @override
  String get uiBookATasker => 'book a tasker';

  @override
  String uiHiredOnceLast(String date) {
    return 'Hired once · last on $date';
  }

  @override
  String uiHiredTimesLast(int times, String date) {
    return 'Hired $times times · last on $date';
  }

  @override
  String uiEditingBookingHere(String service, String name) {
    return 'Editing the $service booking with $name will happen here.';
  }

  @override
  String uiTrackName(String name) {
    return 'Track $name';
  }

  @override
  String uiTrackingOpensOnAccept(String name) {
    return 'Tracking opens once $name accepts.';
  }

  @override
  String chatLockedNoBooking(String name) {
    return 'You can message $name while you have an active booking together.';
  }

  @override
  String chatLockedPending(String name) {
    return 'Messaging opens once $name accepts and the booking is confirmed.';
  }

  @override
  String chatLockedEnded(String name) {
    return 'This booking has ended. You can message $name again during your next booking with them.';
  }

  @override
  String uiChatTrackingOpenOnAccept(String name) {
    return 'Messages and tracking open once $name accepts.';
  }

  @override
  String uiUpcomingTasksPosition(int index, int total) {
    return 'Upcoming tasks, $index of $total';
  }

  @override
  String uiWithName(String name) {
    return 'With $name';
  }

  @override
  String uiCompletedOnDate(String date) {
    return 'Completed on $date';
  }

  @override
  String uiRatePerHourShortValue(String rate) {
    return '$rate/hr';
  }

  @override
  String get uiMute => 'Mute';

  @override
  String get uiUnmute => 'Unmute';

  @override
  String get uiCameraOn => 'Camera';

  @override
  String get uiCameraOff => 'Camera off';

  @override
  String get uiEndCall => 'End';

  @override
  String uiNameAccepts(String name) {
    return '$name accepts';
  }

  @override
  String get uiTrailToday => 'Here’s what’s happening on your trail today';

  @override
  String get uiAbout => 'About';

  @override
  String get uiSkills => 'Skills';

  @override
  String get uiAvailability => 'Availability';

  @override
  String get uiRatings => 'Ratings';

  @override
  String get uiEnterSixDigitCode => 'ENTER 6-DIGIT CODE';

  @override
  String get uiNewPasswordLabel => 'NEW PASSWORD';

  @override
  String get uiGroupNew => 'New';

  @override
  String get uiGroupEarlier => 'Earlier';

  @override
  String uiDurationBooked(String duration) {
    return '$duration booked';
  }

  @override
  String uiMinAdded(int minutes) {
    return '(+$minutes min added)';
  }

  @override
  String get errConnectionDropped => 'The connection dropped';

  @override
  String get errCallsNeedConnection =>
      'Calls need a live connection. Check your internet and try again.';

  @override
  String get errCallNotStarted => 'The call could not be started.';

  @override
  String get errAllowCameraMic =>
      'Allow camera and microphone access for Latache in Settings to make video calls.';

  @override
  String get errAllowMic =>
      'Allow microphone access for Latache in Settings to make calls.';

  @override
  String get errCallEnded => 'This call has ended.';

  @override
  String get errCallNotConnect => 'The call could not connect.';

  @override
  String get errPhotoNotUploaded => 'A photo could not be uploaded';

  @override
  String get errCouldNotLoadTimes => 'Could not load available times';

  @override
  String get errChooseLocationFirst => 'Choose where you need the tasker first';

  @override
  String get errPickDateTimeFirst => 'Pick a date and a time slot first';

  @override
  String get errPhotoDidNotUploadRetry =>
      'A photo did not upload — tap it to retry, or remove it';

  @override
  String get errCouldNotPrice =>
      'We could not price this booking. Please try again.';

  @override
  String get errCouldNotRefreshPrice => 'Could not refresh the price';

  @override
  String get errCouldNotSendRequest => 'Could not send your request';

  @override
  String get uiSetYourLocation => 'Set your location';

  @override
  String get errCouldNotLoadCategories => 'Could not load service categories';

  @override
  String get errCouldNotLoadTaskersNearby => 'Could not load taskers near you';

  @override
  String get errCouldNotLoadMoreTaskers => 'Could not load more taskers';

  @override
  String get errCouldNotRefreshSaved =>
      'Could not refresh your favourite taskers';

  @override
  String get errCouldNotLoadMoreSaved =>
      'Could not load more favourite taskers';

  @override
  String get errCouldNotSaveTasker => 'Could not save this tasker';

  @override
  String get errCouldNotRemoveTasker => 'Could not remove this tasker';

  @override
  String get errCouldNotLoadTasker => 'Could not load this tasker';

  @override
  String get errCouldNotLoadReviews => 'Could not load reviews';

  @override
  String get errAddressSearchNotConfigured =>
      'Address search is not configured in this build';

  @override
  String get errCouldNotSearchAddress => 'Could not search for that address';

  @override
  String get errCouldNotOpenAddress => 'Could not open that address';

  @override
  String get errCouldNotReadLocation => 'Could not read your current location';

  @override
  String get errCouldNotLoadMessages => 'Could not load your messages';

  @override
  String get errCouldNotLoadMoreMessages => 'Could not load more messages';

  @override
  String get errCouldNotLoadConversation => 'Could not load this conversation';

  @override
  String get errCouldNotLoadOlderMessages => 'Could not load older messages';

  @override
  String get errCouldNotSendMessage => 'Could not send that message';

  @override
  String errCouldNotSendPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Could not send those photos',
      one: 'Could not send that photo',
    );
    return '$_temp0';
  }

  @override
  String get okResetCodeOnWay =>
      'If an eligible account exists, a reset code is on its way.';

  @override
  String get okPasswordReset => 'Your password has been reset. Please sign in.';

  @override
  String get errNoSession =>
      'The server did not return a session. Please try again.';

  @override
  String get okAccountCreated => 'Account created successfully';

  @override
  String get errDisputeNotLoaded => 'This dispute could not be loaded.';

  @override
  String get errCouldNotSendComment => 'Could not send your comment';

  @override
  String get errCouldNotWithdrawDispute => 'Could not withdraw the dispute';

  @override
  String get errCouldNotSendAnswer => 'Could not send your answer';

  @override
  String get errCouldNotSendAppeal => 'Could not send the appeal';

  @override
  String get errCouldNotAddPhotos => 'Could not add your photos';

  @override
  String get errCouldNotSaveRating => 'Could not save your rating';

  @override
  String get okThanksForFeedback => 'Thanks for your feedback';

  @override
  String get errNameEmpty => 'Your name cannot be empty';

  @override
  String get errCouldNotSaveProfile => 'Could not save your profile';

  @override
  String get okProfilePhotoUpdated => 'Profile photo updated';

  @override
  String get errCouldNotUpdatePhoto => 'Could not update your photo';

  @override
  String get errCouldNotLoadAddresses => 'Could not load your saved addresses';

  @override
  String get errCouldNotSetDefaultAddress =>
      'Could not set that as your default address';

  @override
  String get errNoAddressToSave => 'That place has no address to save';

  @override
  String get errCouldNotSaveAddress => 'Could not save that address';

  @override
  String get errCouldNotRenameAddress => 'Could not rename that address';

  @override
  String get errCouldNotRemoveAddress => 'Could not remove that address';

  @override
  String get errCouldNotLoadNotifications =>
      'Could not load your notifications';

  @override
  String get errCouldNotLoadMoreNotifications =>
      'Could not load more notifications';

  @override
  String get errCouldNotMarkRead => 'Could not mark that as read';

  @override
  String get errCouldNotMarkAllRead => 'Could not mark them all as read';

  @override
  String get errCouldNotSignOut => 'Could not sign you out';

  @override
  String get errRequestNotLoaded => 'This request could not be loaded.';

  @override
  String get errMessageNotSent => 'Your message was not sent';

  @override
  String get errCouldNotCloseRequest => 'Could not close this request';

  @override
  String get errCouldNotReopenRequest => 'Could not reopen this request';

  @override
  String get errSupportRequestsNotLoaded =>
      'Your support requests could not be loaded.';

  @override
  String get errCouldNotLoadWallet => 'Could not load your wallet';

  @override
  String get errCouldNotLoadTransactions => 'Could not load your transactions';

  @override
  String get errEnterAmount => 'Enter an amount to add';

  @override
  String get errCouldNotAddFunds => 'Could not add funds';

  @override
  String get errCouldNotChangePrimaryCard =>
      'Could not change your primary card';

  @override
  String get errCouldNotRemoveCard => 'Could not remove that card';

  @override
  String get errFillCardDetails => 'Fill in the card details first';

  @override
  String get errCouldNotSaveCard => 'Could not save that card';

  @override
  String get errTaskNotLoaded => 'This task could not be loaded.';

  @override
  String get errWalletBalanceTooLow =>
      'Your wallet balance is too low for this booking. Top up your wallet or choose another way to pay.';

  @override
  String get errPaymentNotCompleted => 'The payment could not be completed';

  @override
  String get errCouldNotCreateStartCode => 'Could not create a start code';

  @override
  String get errCouldNotCreateCompletionCode =>
      'Could not create a completion code';

  @override
  String get errCouldNotApproveTask => 'Could not approve the task';

  @override
  String get okTaskApproved => 'Task approved — thank you!';

  @override
  String get errCouldNotAddTime => 'Could not add time';

  @override
  String get errCouldNotAnswerRequest => 'Could not answer the request';

  @override
  String get okExtraTimeDeclined => 'Extra time declined';

  @override
  String get errCouldNotApproveExtraTime => 'Could not approve the extra time';

  @override
  String get okExtraTimeApproved => 'Extra time approved';

  @override
  String get errPaymentNotRetried => 'The payment could not be retried';

  @override
  String get errCouldNotCancelBooking => 'Could not cancel this booking';

  @override
  String get errCouldNotMoveBooking => 'Could not move this booking';

  @override
  String get okNewTimeSent => 'New time sent for confirmation';

  @override
  String get errCouldNotAnswerProposal => 'Could not answer the proposal';

  @override
  String get okNewTimeAccepted => 'New time accepted';

  @override
  String get errCouldNotSaveReview => 'Could not save your review';

  @override
  String get okThanksForReview => 'Thanks for your review';

  @override
  String get errCouldNotLoadTasks => 'Could not load your tasks';

  @override
  String get errCouldNotLoadMoreTasks => 'Could not load more tasks';

  @override
  String get errReminderCooldown =>
      'You already sent a reminder recently. Please try again in a little while.';

  @override
  String get errCouldNotSendReminder => 'Could not send the reminder';

  @override
  String okReminderSentTo(String name) {
    return 'Reminder sent to $name';
  }

  @override
  String get errCouldNotUpdateReview => 'Could not update your review';

  @override
  String get errCouldNotVerifyAccount =>
      'We could not verify your account. Please try again.';

  @override
  String get errCouldNotResendCode =>
      'We could not send a new code. Please try again.';

  @override
  String get errTooManyAttempts =>
      'Too many attempts. Please wait a minute and try again.';

  @override
  String get errUnexpectedResponse => 'Unexpected response from the server.';

  @override
  String get errResetCodeNotSent =>
      'We could not send the reset code. Please try again.';

  @override
  String get errPasswordNotReset =>
      'We could not reset your password. Please try again.';

  @override
  String get errTurnOnLocation =>
      'Turn on location services to use your current location';

  @override
  String get errLocationDenied => 'Location permission was denied';

  @override
  String get errLocationBlocked =>
      'Location is blocked for Latache. Enable it in Settings to continue.';

  @override
  String get errEnterAmountDot => 'Enter an amount to add.';

  @override
  String get errGuestSessionFailed => 'Could not start a guest session.';

  @override
  String get errPaymentNotCompletedDot => 'The payment could not be completed.';

  @override
  String get errCardDeclinedTryAnotherOrAdd =>
      'Your card was declined. Try another card or add a new one.';

  @override
  String get errCardDeclinedTryAnother =>
      'Your card was declined. Try another card.';

  @override
  String get errCardNotSaved => 'The card could not be saved.';

  @override
  String get errBookingNotFound => 'That booking could not be found.';

  @override
  String get errCouldNotStartAddingCard =>
      'We could not start adding a card. Please try again.';

  @override
  String get errPickDateTimeToPrice =>
      'Pick a date and a time before we can price this booking.';

  @override
  String get errCouldNotPriceTrySlot =>
      'We could not price this booking. Please try another slot.';

  @override
  String get errPickDateTimeToSend =>
      'Pick a date and a time before sending this request.';

  @override
  String get errBookingNotCreated =>
      'The booking was not created. Please try again.';

  @override
  String get errCouldNotCreateAccount =>
      'We could not create your account. Please try again.';

  @override
  String get errCouldNotLoadAccount => 'We could not load your account.';

  @override
  String get errNothingToSave => 'Nothing to save.';

  @override
  String get errCouldNotSaveProfileDot => 'We could not save your profile.';

  @override
  String get errCouldNotSignIn => 'We could not sign you in. Please try again.';

  @override
  String get errAddressNeedsStreet => 'An address needs a street line.';

  @override
  String get errWriteSomething => 'Write something to send.';

  @override
  String get errFileEmpty => 'That file is empty.';

  @override
  String get errPhotoTooLarge => 'That photo is too large. Try a smaller one.';

  @override
  String get errFileTypeUnsupported =>
      'That kind of file is not supported. Try a JPG or PNG.';

  @override
  String get errPhotoNotUploadedDot => 'The photo could not be uploaded.';

  @override
  String get errSomethingWentWrong => 'Something went wrong';

  @override
  String get errSomethingWentWrongTryAgain =>
      'Something went wrong. Please try again.';

  @override
  String get errServerTookTooLong =>
      'The server took too long to respond. Please try again.';

  @override
  String get errNoInternet =>
      'No internet connection. Please check your network and try again.';

  @override
  String get errNoDataFetched => 'No Data Fetched from Server.';

  @override
  String get errSocketConnecting =>
      'Error connecting with the server. Please check your connection.';

  @override
  String get errServerTimeout => 'The server took too much time to respond';

  @override
  String uiSignInTo(String reason) {
    return 'Sign in to $reason';
  }

  @override
  String get uiRingChannelDescription => 'Rings when your tasker calls you';

  @override
  String get uiProfilePhoto => 'Profile photo';

  @override
  String get uiTaskersSeeItOnBookings =>
      'Taskers see it on your bookings and messages.';

  @override
  String get uiChooseFromLibrary => 'Choose from library';

  @override
  String get privacyTitle => 'Keep your account safe';

  @override
  String get privacySubtitle =>
      'Change your password and see where you are signed in.';

  @override
  String get privacyPasswordGroup => 'Password';

  @override
  String get privacyDevicesGroup => 'Where you’re signed in';

  @override
  String get privacyCurrentPassword => 'Current password';

  @override
  String get privacyChangePassword => 'Change password';

  @override
  String get privacySignedOutNote =>
      'For your security you will be signed out of every device after changing it.';

  @override
  String get privacyUnknownDevice => 'Unknown device';

  @override
  String privacyLastActive(String when) {
    return 'Last active $when';
  }

  @override
  String get privacySignOutDevice => 'Sign out';

  @override
  String get privacySignOutDeviceQ => 'Sign this device out?';

  @override
  String get privacySignOutDeviceBody =>
      'It will need the password to get back in. If this is the device you are using now, you will be signed out here too.';

  @override
  String get privacySignOutAll => 'Sign out of all devices';

  @override
  String get privacySignOutAllQ => 'Sign out everywhere?';

  @override
  String get privacySignOutAllBody =>
      'Every device, including this one, will be signed out and will need your password to get back in.';

  @override
  String get okPasswordChanged => 'Password changed. Please sign in again.';

  @override
  String get okDeviceSignedOut => 'Device signed out';

  @override
  String get errCouldNotLoadSessions => 'Could not load your devices';

  @override
  String get errCouldNotSignOutDevice => 'Could not sign that device out';

  @override
  String get errCouldNotSignOutAll => 'Could not sign out of all devices';

  @override
  String get errCurrentPasswordWrong => 'Your current password is not right';

  @override
  String get errCouldNotChangePassword => 'Could not change your password';

  @override
  String get errSamePassword =>
      'Choose a password different from your current one';

  @override
  String get rateAppUnavailable =>
      'Rating opens once Latache is on the store. Thank you for wanting to!';

  @override
  String get rateAppCouldNotOpen => 'Could not open the store';

  @override
  String get paymentHistoryTitle => 'Payment history';

  @override
  String get paymentHistoryEmpty => 'No payments yet.';

  @override
  String get paymentHistoryLoadMore => 'Show more';

  @override
  String get paymentStatusProcessing => 'Processing';

  @override
  String get errCouldNotLoadPaymentHistory =>
      'Could not load your payment history';

  @override
  String get callHistoryTitle => 'Calls';

  @override
  String get callOutgoingVoice => 'Outgoing voice call';

  @override
  String get callOutgoingVideo => 'Outgoing video call';

  @override
  String get referralTitle => 'Invite friends';

  @override
  String get referralRowSubtitle => 'Share your code and earn rewards';

  @override
  String get referralHeroTitle => 'Give a discount, get a reward';

  @override
  String referralFriendGets(String percent) {
    return 'Friends get $percent% off their first booking.';
  }

  @override
  String referralYouGet(String bonus, String minimum) {
    return 'You earn $bonus once their first paid booking of at least $minimum is complete.';
  }

  @override
  String get referralYourCode => 'Your code';

  @override
  String get referralCopy => 'Copy';

  @override
  String get referralCopied => 'Code copied';

  @override
  String get referralShare => 'Share';

  @override
  String referralShareText(String code) {
    return 'Join me on Latache and get a discount on your first booking. Use my code $code when you sign up.';
  }

  @override
  String get referralStatInvited => 'Invited';

  @override
  String get referralStatJoined => 'Joined';

  @override
  String get referralStatEarned => 'Earned';

  @override
  String get referralHaveCode => 'Have a friend’s code?';

  @override
  String get referralHaveCodeBody =>
      'Enter it before your first paid booking to get your discount. You can only use one.';

  @override
  String get referralCodeHint => 'Enter code';

  @override
  String get referralApply => 'Apply code';

  @override
  String referralInvitedBy(String name) {
    return 'You were invited by $name.';
  }

  @override
  String get referralInvitedByFriend => 'You were invited by a friend.';

  @override
  String get referralInvitesGroup => 'Friends you invited';

  @override
  String get referralRewardsGroup => 'Rewards';

  @override
  String get referralLeaderboardGroup => 'Top inviters';

  @override
  String get referralNoInvites =>
      'No one has used your code yet. Share it to get started.';

  @override
  String get referralDisabled =>
      'The referral program is not running right now. Check back soon.';

  @override
  String get referralFriend => 'A friend';

  @override
  String get referralYou => 'You';

  @override
  String referralReferralsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count successful invites',
      one: '1 successful invite',
    );
    return '$_temp0';
  }

  @override
  String referralClearsOn(String date) {
    return 'Available $date';
  }

  @override
  String get referralStatusClaimed => 'Signed up';

  @override
  String get referralStatusQualified => 'Booked';

  @override
  String get referralStatusRewarded => 'Rewarded';

  @override
  String get referralStatusExpired => 'Expired';

  @override
  String get referralStatusRevoked => 'Cancelled';

  @override
  String get referralRewardPending => 'Pending';

  @override
  String get referralRewardSettled => 'Paid';

  @override
  String get referralRewardReversed => 'Reversed';

  @override
  String get referralRewardCancelled => 'Cancelled';

  @override
  String get referralRewardCredit => 'Referral reward';

  @override
  String get referralRewardDiscount => 'Referral discount';

  @override
  String get errCouldNotLoadReferrals => 'Could not load your referrals';

  @override
  String get errReferralCodeShort => 'That code is too short';

  @override
  String get errReferralCodeNotFound => 'We could not find that code';

  @override
  String get errCouldNotClaimReferral => 'Could not use that code';

  @override
  String get okReferralClaimed => 'Code applied';

  @override
  String get customTimeAsk => 'Need a different time? Ask for one';

  @override
  String get customTimeCantFind => 'Can\'t find a time that works?';

  @override
  String get customTimeRequest => 'Request a custom time';

  @override
  String customTimeRequested(String time) {
    return '$time requested';
  }

  @override
  String customTimeNeedsAccept(String name) {
    return 'This is not on $name’s calendar, so $name will need to accept it.';
  }

  @override
  String get customTimeChange => 'Change';

  @override
  String get errPickFutureTime => 'Pick a time that has not passed yet';

  @override
  String get txStatusCompleted => 'Completed';

  @override
  String get txStatusPending => 'Pending';

  @override
  String get txStatusFailed => 'Failed';

  @override
  String get txKindTopUp => 'Wallet top-up';

  @override
  String get txKindBookingPayment => 'Booking payment';

  @override
  String get txKindRefund => 'Refund';

  @override
  String get txKindWithdrawal => 'Withdrawal';

  @override
  String get txKindTip => 'Tip';

  @override
  String get txKindMoneyIn => 'Money in';

  @override
  String get txKindMoneyOut => 'Money out';

  @override
  String get txKindOther => 'Transaction';

  @override
  String get disputeResFullRefund => 'Full refund';

  @override
  String get disputeResPartialRefund => 'Partial refund';

  @override
  String get disputeResNoRefund => 'No refund';

  @override
  String get disputeResWarning => 'Warning issued';

  @override
  String get disputeStatusOpen => 'Open';

  @override
  String get disputeStatusUnderReview => 'Under review';

  @override
  String get disputeStatusEscalated => 'Escalated';

  @override
  String get disputeStatusResolved => 'Resolved';

  @override
  String get disputeStatusClosed => 'Closed';

  @override
  String get disputeStatusWithdrawn => 'Withdrawn';

  @override
  String get supportCatBooking => 'A booking';

  @override
  String get supportCatPayment => 'Payments & wallet';

  @override
  String get supportCatAccount => 'My account';

  @override
  String get supportCatProfile => 'My profile';

  @override
  String get supportCatTechnical => 'App not working';

  @override
  String get supportCatOther => 'Something else';

  @override
  String get supportStatusOpen => 'Open';

  @override
  String get supportStatusWaiting => 'Needs your reply';

  @override
  String get supportStatusInProgress => 'In progress';

  @override
  String get supportStatusEscalated => 'Escalated';

  @override
  String get supportStatusResolved => 'Resolved';

  @override
  String get supportStatusClosed => 'Closed';

  @override
  String get sortNearest => 'Nearest';

  @override
  String get sortLowestPrice => 'Lowest Price';

  @override
  String get sortHighestPrice => 'Highest Price';

  @override
  String get sortTopRated => 'Top Rated';

  @override
  String get sortMostBooked => 'Most Booked';

  @override
  String get filterEliteOnly => 'Elite Only';

  @override
  String get uiSavedMethod => 'Saved method';

  @override
  String get uiDefaultMethod => 'Default method';

  @override
  String uiMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get reminderBadgeAwaiting => 'Awaiting Confirmation';

  @override
  String get reminderBadgeNext => 'Next Task Reminder';

  @override
  String get reminderBadgeOnTheWay => 'On the Way';

  @override
  String get reminderBadgeArrived => 'Tasker Arrived';

  @override
  String get reminderBadgeReadyForReview => 'Ready for Review';

  @override
  String get reminderBadgeInProgress => 'Task in Progress';

  @override
  String reminderOnTheJob(String name) {
    return '$name is on the job';
  }

  @override
  String reminderArrivingSoon(String name) {
    return '$name is arriving soon!';
  }

  @override
  String reminderComingTomorrow(String name) {
    return '$name is coming tomorrow';
  }

  @override
  String reminderConfirmed(String name) {
    return '$name is confirmed';
  }

  @override
  String reminderBodyAwaiting(
    String service,
    String when,
    String time,
    String name,
  ) {
    return 'Your ${service}request for $when at $time has been sent. We\'ll let you know as soon as $name accepts.';
  }

  @override
  String reminderBodyEnRoute(String service, String time) {
    return 'Follow them live on the map for your ${service}task at $time.';
  }

  @override
  String get reminderBodyArrived =>
      'Open the task to check their arrival and share the start code.';

  @override
  String reminderBodyAwaitingApproval(String service) {
    return 'Check the finished ${service}task and approve it to complete.';
  }

  @override
  String reminderBodyInProgress(String service, String time) {
    return 'Your ${service}task started at $time.';
  }

  @override
  String reminderBodyConfirmed(String service, String when, String time) {
    return 'Your ${service}task is scheduled for $when at $time.';
  }

  @override
  String get uiToday => 'today';

  @override
  String get uiTomorrow => 'tomorrow';

  @override
  String get callIncomingVideo => 'Incoming video call';

  @override
  String get callIncomingVoice => 'Incoming voice call';

  @override
  String get callRinging => 'Ringing…';

  @override
  String get callConnected => 'Connected';

  @override
  String get callConnecting => 'Connecting…';

  @override
  String get callNoAnswer => 'No answer';

  @override
  String get okCallDeclined => 'Call declined';

  @override
  String get okMissedCall => 'Missed call';

  @override
  String get okCallCancelled => 'Call cancelled';

  @override
  String get okCallEnded => 'Call ended';

  @override
  String get errCallFailed => 'Call failed';

  @override
  String errCallNeedsBooking(String name) {
    return 'You can call $name once you have a booking with them.';
  }

  @override
  String get errCallsUnavailableNow => 'Calls are not available right now.';

  @override
  String errCallNeedsAcceptance(String name) {
    return 'You can call $name once they accept the booking.';
  }

  @override
  String get errCallsOnlyWhileBooked =>
      'Calls are only available while the job is booked or under way.';

  @override
  String get errCallsUnavailableForBooking =>
      'Calls are not available for this booking right now.';

  @override
  String get uiCurrentLocation => 'Current location';

  @override
  String get okDisputeWithdrawn => 'Dispute withdrawn';

  @override
  String get okResolutionAccepted => 'Resolution accepted';

  @override
  String get okResolutionDeclined => 'Resolution declined';

  @override
  String get okAppealSent => 'Appeal sent';

  @override
  String get okEvidenceAdded => 'Evidence added';

  @override
  String get okProfileUpdated => 'Profile updated';

  @override
  String get okAllCaughtUp => 'All caught up';

  @override
  String get okRequestClosed => 'Request closed';

  @override
  String get okRequestReopened => 'Request reopened';

  @override
  String get uiNoCardAdded => 'No card added';

  @override
  String get okCardSaved => 'Card saved';

  @override
  String get okPaymentComplete => 'Payment complete';

  @override
  String get okBookingCancelled => 'Booking cancelled';

  @override
  String get okProposalDeclined => 'Proposal declined';

  @override
  String get okReviewUpdated => 'Review updated';

  @override
  String get uiSignInToBookTasker => 'book a tasker';

  @override
  String get uiSignInToSaveTaskers => 'save taskers';

  @override
  String get uiAndTryAgain => 'and try again.';

  @override
  String get uiCouldNotLoadSavedTaskers =>
      'We couldn\'t load your favourite taskers.\nCheck your connection and try again.';

  @override
  String get uiAnyPrice => 'Any';

  @override
  String uiWillNoLongerSeeIt(String name) {
    return '$name will no longer see it, and the slot goes back to their calendar.';
  }

  @override
  String get uiPricePerHour => 'Price per hour';

  @override
  String get uiPickADate => 'Pick a date';

  @override
  String get uiChooseADay => 'Choose a day';

  @override
  String get uiYourInbox => 'your inbox';

  @override
  String get uiTheirCalendar => 'their calendar.';

  @override
  String get uiAddToWallet => 'Add to wallet';

  @override
  String get uiIncomingCalls => 'Incoming calls';

  @override
  String get uiIncomingCall => 'Incoming call';

  @override
  String uiSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favourites',
      one: '1 favourite',
    );
    return '$_temp0';
  }

  @override
  String get uiAvailableWord => 'Available';

  @override
  String uiFiltersCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get manualRowTitle => 'User Guide';

  @override
  String get manualRowSubtitle => 'How to use Latache, step by step';

  @override
  String get manualTitle => 'User Guide';

  @override
  String get manualSubtitle =>
      'Everything you need to book and manage tasks with Latache.';

  @override
  String get manualTipLabel => 'Tip';

  @override
  String get manualHelpTitle => 'Still need help?';

  @override
  String get manualHelpBody =>
      'Our support team is happy to help with anything this guide does not cover.';

  @override
  String get manualHelpAction => 'Contact support';

  @override
  String get manualS1Title => 'Create your account';

  @override
  String get manualS1Summary => 'Sign up, verify your email and sign in.';

  @override
  String get manualS1Steps =>
      'Tap Sign Up and enter your name, email, phone number and a password.\nWe email you a 6-digit code. Enter it on the verification screen to confirm your account.\nSign in with your email and password. If you forget the password, tap Forgot Password and follow the code we email you.\nYou can browse taskers as a guest, but you need an account to book, save taskers or send messages.';

  @override
  String get manualS1Tip =>
      'Cannot find the code? Check your spam folder, or tap Resend Code.';

  @override
  String get manualS2Title => 'Find the right tasker';

  @override
  String get manualS2Summary =>
      'Browse trades, compare taskers and save your favourites.';

  @override
  String get manualS2Steps =>
      'On the Home tab, pick a trade such as Electrician or Plumbing, or type what you need in the search box.\nThe list shows each tasker\'s rating, distance and hourly price. Sort by Nearest or Top Rated, show Elite taskers only, or open the filter button for price and more.\nTap View Profile to read about the tasker, see their skills, photos of past work and reviews from other customers. Tap a work photo to see it full screen.\nTap the heart to add a tasker to your favourites. Your favourite taskers appear on the Home tab and under Profile, Favourite Taskers.';

  @override
  String get manualS2Tip =>
      'Elite taskers carry a gold badge for a proven track record on Latache.';

  @override
  String get manualS3Title => 'Set your location';

  @override
  String get manualS3Summary => 'Taskers near you are shown first.';

  @override
  String get manualS3Steps =>
      'Latache uses your service location to show taskers near you and to tell the tasker where to go. Every booking goes to it.\nTo book at another address, add it under Profile, Saved Addresses. A new address becomes your service location.\nManage your addresses there too.';

  @override
  String get manualS3Tip =>
      'Check the address before you send a request: the tasker travels to exactly this place.';

  @override
  String get manualS4Title => 'Book a task';

  @override
  String get manualS4Summary =>
      'A few short steps from choosing a time to sending your request.';

  @override
  String get manualS4Steps =>
      'Tap Book Now on a tasker you like.\nSelect Date and Time: pick a date and tap one of the tasker\'s time slots. If no slot suits you, tap Need a different time? and ask for your own. The tasker has to agree to it.\nTask Details: describe the job and add up to 5 photos. Both are optional, but they help the tasker prepare.\nCost Estimate: review your booking summary and the price breakdown, then tap Send Request.\nNothing is charged when you send the request.';

  @override
  String get manualS5Title => 'After you send a request';

  @override
  String get manualS5Summary => 'The tasker accepts, then you pay to confirm.';

  @override
  String get manualS5Steps =>
      'Your request goes to the tasker, and the Request Sent screen shows where it stands. While you wait you can message the tasker or withdraw the request.\nWhen the tasker accepts, you get a notification and the booking moves to Payment Due.\nChoose how to pay: your Latache wallet, a saved card, or cash to the tasker in person. Paying confirms the booking.\nIf you do not pay in time, the booking is cancelled and you are not charged.';

  @override
  String get manualS5Tip =>
      'Keep notifications on so you know the moment a tasker replies.';

  @override
  String get manualS6Title => 'On the day of the job';

  @override
  String get manualS6Summary =>
      'Follow your tasker, start the timer and approve the work.';

  @override
  String get manualS6Steps =>
      'Open the task from the Tasks tab to see its live status, including when the tasker is on the way and when they have arrived.\nOn arrival the tasker photographs your front door. Check the photo, then create the start code and give it to them. The timer starts only when they enter it.\nNeed more time? Tap Add Time. If the job runs past what you authorised, you approve the extra time before it is charged.\nWhen the work is done the timer stops. Check the result, approve it and give the tasker the completion code. The final charge is made at that point.';

  @override
  String get manualS6Tip =>
      'Only share a code when you are happy: the codes start and end the paid time.';

  @override
  String get manualS7Title => 'Payments and wallet';

  @override
  String get manualS7Summary => 'Pay with your wallet, a card or cash.';

  @override
  String get manualS7Steps =>
      'The Wallet tab shows your balance, the money in and out this month and your recent transactions.\nTap Add Funds, enter an amount and pay by card to top up your wallet.\nSave cards under Payment Methods. Your primary card is offered first.\nEvery payment and refund is listed in Payment History, with its status and amount.\nPrices and balances are shown in the local currency.';

  @override
  String get manualS7Tip =>
      'Paying from the wallet is the quickest way to confirm a booking.';

  @override
  String get manualS8Title => 'Manage your tasks';

  @override
  String get manualS8Summary => 'Everything about your bookings, in one tab.';

  @override
  String get manualS8Steps =>
      'The Tasks tab opens with your figures: active bookings, the ratings you have given and your completion rate.\nYour next task appears as a card, and you can swipe through several. From it you can message the tasker, track the task or send a reminder.\nUse Booked Tasks, History and Reviews to switch between upcoming jobs, past jobs and the reviews you have written.\nOpen any task to see its details, ask for a new time with Reschedule, or cancel it.';

  @override
  String get manualS8Tip =>
      'A reminder can be sent to the tasker once every 15 minutes.';

  @override
  String get manualS9Title => 'Messages and calls';

  @override
  String get manualS9Summary =>
      'Talk to your tasker before, during and after the job.';

  @override
  String get manualS9Steps =>
      'The Messages tab lists your conversations. A number shows how many messages you have not read yet.\nIn a chat you can send text and photos. You can see when the tasker is online or was last seen, and when they are typing.\nTap the phone icon in a chat to call the tasker inside the app.\nCalls made for a booking are listed on its task screen under Call History.';

  @override
  String get manualS9Tip =>
      'Your booking details are sent to the chat automatically when you send a request.';

  @override
  String get manualS10Title => 'Rate and review';

  @override
  String get manualS10Summary => 'Your feedback helps other customers choose.';

  @override
  String get manualS10Steps =>
      'When a job is complete, rate your tasker from one to five stars and write a comment.\nYou can edit a review from Tasks, Reviews, for as long as editing is allowed.\nThe ratings on a tasker\'s profile come from real customers. Your own rating and review count are on your Profile.';

  @override
  String get manualS10Tip =>
      'Specific comments, such as what went well, help the most.';

  @override
  String get manualS11Title => 'If something goes wrong';

  @override
  String get manualS11Summary => 'Report a problem and get help.';

  @override
  String get manualS11Steps =>
      'On a task, tap Report a Problem, describe what happened and attach photos. Support reviews it, and the payment for that booking is held while they do.\nYou can withdraw a dispute at any time. The hold on the payment is then released.\nFor anything else, go to Profile, Help and Support to start a request and follow the replies.\nRefunds are listed in Payment History.';

  @override
  String get manualS11Tip =>
      'Add photos and details early: it helps support decide faster.';

  @override
  String get manualS12Title => 'Your profile and settings';

  @override
  String get manualS12Summary => 'Make Latache work your way.';

  @override
  String get manualS12Steps =>
      'Personal Information: change your name, phone number and photo.\nSaved Addresses and Favourite Taskers: keep the places and people you use most.\nLanguage: choose English, Arabic (Al-Fuṣḥā), Moroccan Darija, French or Spanish. Notifications and emails follow your choice too.\nPrivacy and Security: change your password, see the devices that are signed in and sign out of one or all of them.\nInvite Friends: share your referral code and earn rewards when friends join.\nRate the App and Log Out are at the bottom of the Profile tab.';

  @override
  String get manualS12Tip =>
      'After changing your password you are signed out on every device.';

  @override
  String get manualS13Title => 'Quick answers';

  @override
  String get manualS13Summary => 'The questions customers ask most.';

  @override
  String get manualS13Steps =>
      'Am I charged when I send a request? || No. You only pay after the tasker accepts, and you choose how.\nWhat if the tasker does not reply? || Message them from the Request Sent screen, send a reminder from the Tasks tab, or withdraw the request and book someone else.\nCan I change the time? || Yes. Open the task and tap Reschedule to ask for a new time.\nHow do I add money to my wallet? || Wallet tab, Add Funds, then enter an amount and pay by card.\nWhere do I find my past jobs? || Tasks tab, History.\nHow do I change the app language? || Profile, Language.';

  @override
  String get manualS13Tip =>
      'Still stuck? Contact support from Profile, Help and Support.';

  @override
  String uiMapAway(String distance) {
    return '$distance away';
  }

  @override
  String get uiMapAtAddress => 'At your address';

  @override
  String get uiMapRecenter => 'Show both locations';

  @override
  String get uiMapExpand => 'Expand map';

  @override
  String get uiMapMinimize => 'Minimize map';

  @override
  String get pwdStrengthTitle => 'Password strength';

  @override
  String get pwdStrengthWeak => 'Weak';

  @override
  String get pwdStrengthMedium => 'Medium';

  @override
  String get pwdStrengthStrong => 'Strong';

  @override
  String get pwdRuleLength => '8 Chars';

  @override
  String get pwdRuleLetter => 'Aa';

  @override
  String get pwdRuleNumber => '123';

  @override
  String get pwdRuleSpecial => '@#\$';

  @override
  String get valPasswordRules =>
      'Use at least 8 characters with a letter, a number and a special character.';

  @override
  String get supportLiveChatTitle => 'Live chat';

  @override
  String get supportLiveChatSubtitle => 'Talk to our support team in real time';

  @override
  String get supportLiveChatStart => 'Start chat';

  @override
  String get supportLiveChatContinue => 'Continue chat';

  @override
  String get supportLiveChatUnavailable =>
      'Live chat is not available right now. Send us a request instead.';

  @override
  String get supportLiveChatPrompt => 'How can we help?';

  @override
  String get supportLiveChatHint => 'Write your first message…';

  @override
  String get supportLiveChatSubject => 'Live chat';

  @override
  String get supportAgentTyping => 'Support is typing…';

  @override
  String get errLiveChatNotStarted =>
      'We could not start the chat. Please try again.';

  @override
  String disputeReportedOn(String date) {
    return 'Reported $date';
  }

  @override
  String disputeDecidedOn(String date) {
    return 'Decided on $date';
  }

  @override
  String disputeEvidenceDue(String date) {
    return 'Due $date';
  }

  @override
  String get disputeRefundPending => 'Refund in progress';

  @override
  String get disputeRefundSent => 'Refund sent';

  @override
  String get disputeRefundFailed =>
      'The refund did not go through. Support will follow up.';

  @override
  String get disputeRefundTransferred => 'Refund paid by transfer';

  @override
  String get disputeFilterAll => 'All';

  @override
  String get disputeFilterActive => 'Active';

  @override
  String get disputeFilterClosed => 'Closed';

  @override
  String get disputeNoneActive => 'No active disputes.';

  @override
  String get disputeNoneClosed => 'No closed disputes yet.';

  @override
  String get disputeRatingCommentHint => 'Tell us more (optional)';

  @override
  String get homeNearbyTaskers => 'Nearby Taskers';

  @override
  String get homeNearbyClosest => 'Closest to you first';

  @override
  String get homeNearbyTopRated => 'Highest rated near you';

  @override
  String get homeNearbyElite => 'Elite taskers near you';

  @override
  String get homeNoNearbyTaskers => 'No taskers near you yet.';

  @override
  String get homeNoNearbyElite => 'No Elite taskers near you yet.';

  @override
  String uiFavouriteTaskerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favourite taskers',
      one: '1 favourite tasker',
    );
    return '$_temp0';
  }

  @override
  String get homeDraftTitle => 'Continue your booking';

  @override
  String get homeDraftResume => 'Resume';

  @override
  String get homeDraftDiscard => 'Discard draft';

  @override
  String get homeDraftNoTime => 'Pick a date and time';

  @override
  String get locationMapCurrent => 'Your current location';

  @override
  String get locationMapSelected => 'Selected location';

  @override
  String get locationMapConfirm => 'Confirm location';

  @override
  String get locationMapRecenter => 'Recenter map';

  @override
  String get locationMapZoomIn => 'Zoom in';

  @override
  String get locationMapZoomOut => 'Zoom out';

  @override
  String get locationMapPinned => 'Pinned location';

  @override
  String get locationMapDragHint => 'Move the map to place the pin';

  @override
  String get locationMapFinding => 'Finding the address…';

  @override
  String get locationMapSaved => 'Saved address';

  @override
  String get uiEditAddress => 'Edit address';

  @override
  String get uiAddressLocationLabel => 'Location';

  @override
  String get uiChangeOnMap => 'Change on map';

  @override
  String get errCouldNotUpdateAddress => 'Could not update the address';

  @override
  String get uiServicesOffered => 'Services';

  @override
  String get uiExperienceUnderYear => 'Under 1 yr experience';

  @override
  String uiExperienceYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yrs experience',
      one: '1 yr experience',
    );
    return '$_temp0';
  }

  @override
  String get callPillMissedVoice => 'Missed voice call';

  @override
  String get callPillMissedVideo => 'Missed video call';

  @override
  String get callPillNoAnswerVoice => 'Voice call not answered';

  @override
  String get callPillNoAnswerVideo => 'Video call not answered';

  @override
  String get callPillCancelledVoice => 'Voice call cancelled';

  @override
  String get callPillCancelledVideo => 'Video call cancelled';

  @override
  String get callPillDeclinedVoice => 'Voice call declined';

  @override
  String get callPillDeclinedVideo => 'Video call declined';

  @override
  String get cancelReasonHeading => 'Reason';

  @override
  String get cancelReasonOther => 'Other';

  @override
  String get cancelReasonHint => 'Write your own reason…';

  @override
  String get cancelReasonTooShort => 'Please say a little more';

  @override
  String get reqCardTitle => 'New booking request';

  @override
  String get reqCardService => 'Service';

  @override
  String get reqCardWhen => 'When';

  @override
  String get reqCardWhere => 'Where';

  @override
  String get reqCardEstimate => 'Estimate';

  @override
  String get reqCardPayment => 'Payment';

  @override
  String get reqCardFinalPrice => 'The final price is set when the job is done';

  @override
  String get reqCardDetails => 'Task details';

  @override
  String get reqCardPhotosAttached => 'Photos of the job are attached.';

  @override
  String reqCardPhotosOnRequest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos of the job are on the booking request.',
      one: '1 photo of the job is on the booking request.',
    );
    return '$_temp0';
  }

  @override
  String get errCouldNotOpenLink => 'Could not open the link';

  @override
  String get rateThisTasker => 'Rate this tasker';

  @override
  String get rateGiveReview => 'Give a review';

  @override
  String get rateTapEachHint => 'Tap the stars to rate each one';

  @override
  String get rateAspectService => 'Service';

  @override
  String get rateAspectCommunication => 'Communication';

  @override
  String get rateAspectBehaviour => 'Behaviour';

  @override
  String get rateAspectRate => 'Rate';

  @override
  String get myReviewsTitle => 'My reviews';

  @override
  String get myReviewsRowSubtitle =>
      'What taskers said about you, and your reviews';

  @override
  String get myReviewsAboutMe => 'About me';

  @override
  String get myReviewsIWrote => 'I wrote';

  @override
  String get myReviewsEmptyAboutMe =>
      'Reviews from taskers appear here after completed tasks.';

  @override
  String get myReviewsEmptyWritten =>
      'Reviews you write about taskers appear here.';

  @override
  String myReviewsNoneWithStars(int stars) {
    return 'No reviews with $stars stars. Tap the same row again to see them all.';
  }

  @override
  String myReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get myReviewsYouReviewed => 'You reviewed';

  @override
  String get myReviewsViewTask => 'View task';

  @override
  String get myReviewsEdit => 'Edit review';

  @override
  String get myReviewsDelete => 'Delete review';

  @override
  String get myReviewsDeleteTitle => 'Delete this review?';

  @override
  String get myReviewsDeleteBody => 'Your review will be removed for good.';

  @override
  String get myReviewsSomeone => 'A tasker';

  @override
  String get okReviewDeleted => 'Review deleted';

  @override
  String get errCouldNotDeleteReview => 'Could not delete your review';

  @override
  String get myReviewsEditShort => 'Edit';

  @override
  String get myReviewsDeleteShort => 'Delete';

  @override
  String get privacyThisDevice => 'This device';

  @override
  String get activityPaymentTitle => 'Payment received';

  @override
  String get activityPaymentNote => 'Payment successfully recorded';

  @override
  String get activityCashSelectedTitle => 'Cash payment chosen';

  @override
  String get activityCashSelectedNote => 'You\'ll pay the tasker on site';

  @override
  String get activityCashReceivedTitle => 'Cash received';

  @override
  String get activityCashReceivedNote =>
      'The tasker confirmed your cash payment';

  @override
  String get activityRefundTitle => 'Refund';

  @override
  String get activityRefundNote => 'Refund status recorded by the platform';

  @override
  String get activityHeadingTitle => 'Tasker on the way';

  @override
  String get activityHeadingNote => 'Your tasker is heading to you';

  @override
  String get activityArrivedTitle => 'Tasker arrived';

  @override
  String get activityArrivedNote => 'Your tasker has checked in';

  @override
  String get activityStartedTitle => 'Job started';

  @override
  String get activityStartedNote => 'The work is now in progress';

  @override
  String get activityCompletedTitle => 'Job completed';

  @override
  String get activityCompletedNote => 'The job has been marked complete';

  @override
  String get activityReviewTitle => 'Review received';

  @override
  String get activityReviewNote => 'A rating was left for this job';

  @override
  String get activityDisputeTitle => 'Dispute opened';

  @override
  String get activityDisputeNote => 'A dispute has been submitted';

  @override
  String get activityDisputeResolvedTitle => 'Dispute resolved';

  @override
  String get activityDisputeResolvedNote => 'The dispute has been closed';

  @override
  String get activityInvoiceTitle => 'Invoice ready';

  @override
  String get activityInvoiceNote => 'Your invoice is available';

  @override
  String get activityReceiptTitle => 'Payment receipt ready';

  @override
  String get activityReceiptNote => 'Your payment receipt is available';

  @override
  String get activityReceiptExplain =>
      'This is your payment receipt. The final invoice follows once the job is completed.';

  @override
  String get activityArrivalProofTitle => 'Arrival photo';

  @override
  String get activityArrivalProofNote =>
      'Shared by your tasker when they arrived';

  @override
  String get activityCompletionProofTitle => 'Completion proof';

  @override
  String get activityCompletionProofNote =>
      'Shared by your tasker when they finished';

  @override
  String get activityOtherTitle => 'Booking update';

  @override
  String get activityOtherNote => 'Recorded by Latache';

  @override
  String get activityRefundAmount => 'Refund amount';

  @override
  String get activityRefundedAmount => 'Refunded amount';

  @override
  String get activityRefundProcessing => 'Refund processing';

  @override
  String get activityRefundCompleted => 'Refund completed';

  @override
  String get activityTotalPaid => 'Total paid';

  @override
  String get activityViewPdf => 'View PDF';

  @override
  String get activityRateTasker => 'Rate your tasker';

  @override
  String get activityEditRating => 'Edit your rating';

  @override
  String get activityRatingSaved => 'Thanks for your rating';

  @override
  String get activityRatingFailed =>
      'Could not save your rating. Please try again.';

  @override
  String get activityRowService => 'Service';

  @override
  String get activityRowWhen => 'When';

  @override
  String get activityRowMethod => 'Method';

  @override
  String get activityRowServiceAmount => 'Service amount';

  @override
  String get activityRowPlatformFee => 'Platform fee';

  @override
  String get activityRowTotal => 'Total';

  @override
  String get activityRowRefunded => 'Refunded';

  @override
  String get activityRowInvoice => 'Invoice';

  @override
  String get activityRowReceipt => 'Receipt';

  @override
  String get invoiceDocTitle => 'Invoice';

  @override
  String get invoiceReceiptTitle => 'Payment receipt';

  @override
  String get invoiceOpenFailed =>
      'We couldn\'t open this document. Please try again.';

  @override
  String get authReferralAsk => 'Have a referral code?';

  @override
  String get authReferralLabel => 'Referral code (optional)';

  @override
  String get authReferralHint => 'Code from a friend who invited you';

  @override
  String get authReferralLength => 'Referral codes have 8 to 20 characters';

  @override
  String get authReferralApplied => 'Referral code applied';

  @override
  String get authReferralRejected => 'Your referral code couldn\'t be used';

  @override
  String get taskOvertimeLater =>
      'If the job needs longer, the tasker keeps working. You\'ll approve any extra time at the end.';

  @override
  String taskOvertimeRunning(String time) {
    return 'Running over: +$time';
  }

  @override
  String get taskOvertimeApproveAtEnd =>
      'You\'ll approve the extra time when the job is finished.';

  @override
  String get cancelQuoteLateTitle => 'Late cancellation fee applies';

  @override
  String get cancelQuotePaid => 'You paid';

  @override
  String get cancelQuoteFee => 'Late cancellation fee';

  @override
  String get cancelQuoteRefund => 'You get back';

  @override
  String get cancelQuoteFreeTitle => 'Free cancellation';

  @override
  String cancelQuoteFreeBody(String amount) {
    return 'You\'ll get back the full $amount.';
  }

  @override
  String cancelQuoteFreeUntil(String when) {
    return 'Free to cancel until $when';
  }

  @override
  String get withdrawTitle => 'Withdraw to bank';

  @override
  String get withdrawAvailable => 'Available to withdraw';

  @override
  String get withdrawAmount => 'Amount';

  @override
  String get withdrawMax => 'Max';

  @override
  String get withdrawAmountMin => 'Enter at least 1.00';

  @override
  String withdrawAmountTooHigh(String amount) {
    return 'You can withdraw up to $amount';
  }

  @override
  String get withdrawHolder => 'Account holder name';

  @override
  String get withdrawHolderHint => 'As it appears on your bank account';

  @override
  String get withdrawHolderMissing => 'Enter the account holder\'s name';

  @override
  String get withdrawIban => 'IBAN or RIB';

  @override
  String get withdrawIbanHelp => 'A Moroccan RIB has 24 digits.';

  @override
  String get withdrawIbanInvalid => 'Check the IBAN or RIB';

  @override
  String get withdrawBank => 'Bank name (optional)';

  @override
  String get withdrawBankHint => 'e.g. Attijariwafa Bank';

  @override
  String get withdrawReviewNote =>
      'The amount is set aside straight away. Latache reviews the request, then sends the bank transfer.';

  @override
  String get withdrawSubmit => 'Request withdrawal';

  @override
  String get withdrawSent =>
      'Withdrawal requested. We\'ll let you know when it\'s sent.';

  @override
  String get withdrawUnavailable =>
      'Withdrawals to a bank aren\'t available yet. Please contact support if you need your balance back.';

  @override
  String get withdrawHistory => 'Your withdrawals';

  @override
  String get withdrawNone => 'No withdrawals yet.';

  @override
  String get withdrawStatusPaid => 'Sent';

  @override
  String get withdrawStatusProcessing => 'Processing';

  @override
  String get withdrawStatusReview => 'In review';

  @override
  String get withdrawStatusRejected => 'Rejected';

  @override
  String get withdrawStatusFailed => 'Failed';

  @override
  String get withdrawStatusCancelled => 'Cancelled';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get invoicesEmpty =>
      'Your invoices and receipts will appear here once you\'ve paid for a job.';

  @override
  String get invoicesLoadFailed => 'We couldn\'t load your invoices.';

  @override
  String get invoiceKindInvoice => 'Invoice';

  @override
  String get invoiceKindReceipt => 'Payment receipt';

  @override
  String get invoiceKindCreditNote => 'Credit note (refund)';

  @override
  String get invoiceKindLateCancellation => 'Late cancellation';

  @override
  String get invoiceKindDeposit => 'Deposit receipt';

  @override
  String get invoiceVoided => 'Voided';

  @override
  String get walletQuickWithdraw => 'Withdraw';

  @override
  String get walletQuickHistory => 'History';
}
