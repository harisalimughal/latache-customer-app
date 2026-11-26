import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('ar', 'MA'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// The Profile row that opens the language picker
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageName;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageSubtitle;

  /// No description provided for @languagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languagePickerTitle;

  /// No description provided for @languagePickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Latache will use this for the app, and for the notifications and emails we send you.'**
  String get languagePickerSubtitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how Latache looks on this phone.'**
  String get appearanceSubtitle;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @appearanceFollowsPhone.
  ///
  /// In en, this message translates to:
  /// **'Latache switches with your phone\'s light or dark setting.'**
  String get appearanceFollowsPhone;

  /// No description provided for @appearanceStays.
  ///
  /// In en, this message translates to:
  /// **'Latache stays this way whatever your phone is set to.'**
  String get appearanceStays;

  /// No description provided for @themeSwitchToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get themeSwitchToDark;

  /// No description provided for @themeSwitchToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get themeSwitchToLight;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get navWallet;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get actionApprove;

  /// No description provided for @actionDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get actionDecline;

  /// No description provided for @actionAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get actionAccept;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferences;

  /// No description provided for @profileSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupport;

  /// No description provided for @profilePersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get profilePersonalInformation;

  /// No description provided for @profilePersonalInformationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your details'**
  String get profilePersonalInformationSubtitle;

  /// No description provided for @profileSavedAddresses.
  ///
  /// In en, this message translates to:
  /// **'Saved Addresses'**
  String get profileSavedAddresses;

  /// No description provided for @profileSavedTaskers.
  ///
  /// In en, this message translates to:
  /// **'Favourite Taskers'**
  String get profileSavedTaskers;

  /// No description provided for @profilePaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get profilePaymentMethods;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get profilePrivacy;

  /// No description provided for @profilePrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Password, 2FA'**
  String get profilePrivacySubtitle;

  /// No description provided for @profileRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get profileRateApp;

  /// No description provided for @profileRateAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback'**
  String get profileRateAppSubtitle;

  /// No description provided for @profileHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get profileHelp;

  /// No description provided for @profileHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact support, your requests and disputes'**
  String get profileHelpSubtitle;

  /// No description provided for @profileLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogOut;

  /// No description provided for @profileLogOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out of Latache?'**
  String get profileLogOutConfirm;

  /// No description provided for @bookingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get bookingStatusPending;

  /// No description provided for @bookingStatusPaymentDue.
  ///
  /// In en, this message translates to:
  /// **'Payment Due'**
  String get bookingStatusPaymentDue;

  /// No description provided for @bookingStatusBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get bookingStatusBooked;

  /// No description provided for @bookingStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get bookingStatusOnTheWay;

  /// No description provided for @bookingStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get bookingStatusArrived;

  /// No description provided for @bookingStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get bookingStatusInProgress;

  /// No description provided for @bookingStatusAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Approval'**
  String get bookingStatusAwaitingApproval;

  /// No description provided for @bookingStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get bookingStatusCompleted;

  /// No description provided for @bookingStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get bookingStatusCancelled;

  /// No description provided for @bookingStatusDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get bookingStatusDisputed;

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String durationHours(int count);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String durationMinutes(int count);

  /// No description provided for @homeWhatService.
  ///
  /// In en, this message translates to:
  /// **'What service do you need?'**
  String get homeWhatService;

  /// No description provided for @homeServiceCategories.
  ///
  /// In en, this message translates to:
  /// **'Service Categories'**
  String get homeServiceCategories;

  /// No description provided for @homeFeaturedTaskers.
  ///
  /// In en, this message translates to:
  /// **'Featured Taskers'**
  String get homeFeaturedTaskers;

  /// No description provided for @homeTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated around you this week'**
  String get homeTopRated;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get homeViewAll;

  /// No description provided for @homeFindTasker.
  ///
  /// In en, this message translates to:
  /// **'Find a Tasker'**
  String get homeFindTasker;

  /// No description provided for @homePickTrade.
  ///
  /// In en, this message translates to:
  /// **'Pick a trade to see who is nearby'**
  String get homePickTrade;

  /// No description provided for @homeSavedTaskers.
  ///
  /// In en, this message translates to:
  /// **'Favourite Taskers'**
  String get homeSavedTaskers;

  /// No description provided for @homeYourSavedTaskers.
  ///
  /// In en, this message translates to:
  /// **'Favourite Taskers'**
  String get homeYourSavedTaskers;

  /// No description provided for @homeNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet — be the first to hire.'**
  String get homeNoReviews;

  /// No description provided for @homeViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get homeViewProfile;

  /// No description provided for @homeBookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get homeBookNow;

  /// No description provided for @homeBookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book Again'**
  String get homeBookAgain;

  /// No description provided for @homeApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get homeApplyFilters;

  /// No description provided for @homeDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get homeDistance;

  /// No description provided for @homeHourlyRate.
  ///
  /// In en, this message translates to:
  /// **'Hourly Rate'**
  String get homeHourlyRate;

  /// No description provided for @homeExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get homeExperience;

  /// No description provided for @homeJobsDone.
  ///
  /// In en, this message translates to:
  /// **'Jobs Done'**
  String get homeJobsDone;

  /// No description provided for @homeSearchAddress.
  ///
  /// In en, this message translates to:
  /// **'Search street, area or city'**
  String get homeSearchAddress;

  /// No description provided for @homeAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing an address, or use your current location.'**
  String get homeAddressHint;

  /// No description provided for @homeSelectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Schedule Your Task'**
  String get homeSelectDateTime;

  /// No description provided for @homeDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get homeDateTime;

  /// No description provided for @homeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get homeDate;

  /// No description provided for @homeTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get homeTime;

  /// No description provided for @homeFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get homeFlexible;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homePhotosOfJob.
  ///
  /// In en, this message translates to:
  /// **'Photos of the job'**
  String get homePhotosOfJob;

  /// No description provided for @homeAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos of the job'**
  String get homeAddPhotos;

  /// No description provided for @homeRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get homeRemovePhoto;

  /// No description provided for @homeContinueToPayment.
  ///
  /// In en, this message translates to:
  /// **'Continue Booking'**
  String get homeContinueToPayment;

  /// No description provided for @bookingVenueTitle.
  ///
  /// In en, this message translates to:
  /// **'Where is the job?'**
  String get bookingVenueTitle;

  /// No description provided for @bookingVenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Venue address'**
  String get bookingVenueLabel;

  /// No description provided for @bookingVenueHint.
  ///
  /// In en, this message translates to:
  /// **'Street, building, area'**
  String get bookingVenueHint;

  /// No description provided for @bookingVenueNote.
  ///
  /// In en, this message translates to:
  /// **'Filled in from your service location. Change it if the job is somewhere else.'**
  String get bookingVenueNote;

  /// No description provided for @bookingSuiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Apartment / Suite'**
  String get bookingSuiteLabel;

  /// No description provided for @bookingSuiteHint.
  ///
  /// In en, this message translates to:
  /// **'Apt 4B, floor 2 (optional)'**
  String get bookingSuiteHint;

  /// No description provided for @errEnterVenueAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter the address where the job is'**
  String get errEnterVenueAddress;

  /// No description provided for @homeCostEstimate.
  ///
  /// In en, this message translates to:
  /// **'Review Your Booking'**
  String get homeCostEstimate;

  /// No description provided for @homeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get homeService;

  /// No description provided for @homeServiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Service Total'**
  String get homeServiceTotal;

  /// No description provided for @homePlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform Fee'**
  String get homePlatformFee;

  /// No description provided for @homeServiceSurcharge.
  ///
  /// In en, this message translates to:
  /// **'Service Surcharge'**
  String get homeServiceSurcharge;

  /// No description provided for @homeTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get homeTip;

  /// No description provided for @homeDonation.
  ///
  /// In en, this message translates to:
  /// **'Donation'**
  String get homeDonation;

  /// No description provided for @homeTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get homeTotalCost;

  /// No description provided for @homeEstimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated Time'**
  String get homeEstimatedTime;

  /// No description provided for @homeLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get homeLocation;

  /// No description provided for @homeTasker.
  ///
  /// In en, this message translates to:
  /// **'Tasker'**
  String get homeTasker;

  /// No description provided for @homeTaskerProfile.
  ///
  /// In en, this message translates to:
  /// **'Tasker Profile'**
  String get homeTaskerProfile;

  /// No description provided for @homeTaskDetails.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get homeTaskDetails;

  /// No description provided for @homeTrackTask.
  ///
  /// In en, this message translates to:
  /// **'Track Task'**
  String get homeTrackTask;

  /// No description provided for @homeViewInTasks.
  ///
  /// In en, this message translates to:
  /// **'View in Tasks'**
  String get homeViewInTasks;

  /// No description provided for @homeBackToTasks.
  ///
  /// In en, this message translates to:
  /// **'Back to Tasks'**
  String get homeBackToTasks;

  /// No description provided for @homeMessageTasker.
  ///
  /// In en, this message translates to:
  /// **'Message Tasker'**
  String get homeMessageTasker;

  /// No description provided for @homeChoosePayment.
  ///
  /// In en, this message translates to:
  /// **'Choose payment'**
  String get homeChoosePayment;

  /// No description provided for @homeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get homeCash;

  /// No description provided for @homeCashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay your tasker in person when the job is done'**
  String get homeCashSubtitle;

  /// No description provided for @tasksBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked Tasks'**
  String get tasksBooked;

  /// No description provided for @tasksHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tasksHistory;

  /// No description provided for @tasksReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get tasksReviews;

  /// No description provided for @tasksNoBooked.
  ///
  /// In en, this message translates to:
  /// **'You have no booked tasks yet.'**
  String get tasksNoBooked;

  /// No description provided for @tasksNoPast.
  ///
  /// In en, this message translates to:
  /// **'No past tasks yet.'**
  String get tasksNoPast;

  /// No description provided for @tasksNoReviews.
  ///
  /// In en, this message translates to:
  /// **'You have not left any reviews yet.'**
  String get tasksNoReviews;

  /// No description provided for @tasksShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more tasks'**
  String get tasksShowMore;

  /// No description provided for @tasksPreviouslyHired.
  ///
  /// In en, this message translates to:
  /// **'Previously Hired'**
  String get tasksPreviouslyHired;

  /// No description provided for @tasksPreviouslyHiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Taskers you have worked with in the past'**
  String get tasksPreviouslyHiredSubtitle;

  /// No description provided for @tasksTotalBookings.
  ///
  /// In en, this message translates to:
  /// **'Active Bookings'**
  String get tasksTotalBookings;

  /// No description provided for @tasksAvgRating.
  ///
  /// In en, this message translates to:
  /// **'Ratings You Gave'**
  String get tasksAvgRating;

  /// No description provided for @profileAvgRating.
  ///
  /// In en, this message translates to:
  /// **'Avg. Rating'**
  String get profileAvgRating;

  /// No description provided for @tasksCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get tasksCompletionRate;

  /// No description provided for @tasksStatActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Open right now'**
  String get tasksStatActiveHint;

  /// No description provided for @tasksStatRatingHint.
  ///
  /// In en, this message translates to:
  /// **'Your average for taskers'**
  String get tasksStatRatingHint;

  /// No description provided for @tasksStatCompletionHint.
  ///
  /// In en, this message translates to:
  /// **'Finished, not cancelled'**
  String get tasksStatCompletionHint;

  /// No description provided for @tasksJobDay.
  ///
  /// In en, this message translates to:
  /// **'Job day'**
  String get tasksJobDay;

  /// No description provided for @tasksRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get tasksRequested;

  /// No description provided for @tasksSendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send Reminder'**
  String get tasksSendReminder;

  /// No description provided for @tasksStartChat.
  ///
  /// In en, this message translates to:
  /// **'Start Chat'**
  String get tasksStartChat;

  /// No description provided for @tasksEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tasksEdit;

  /// No description provided for @tasksView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get tasksView;

  /// No description provided for @msgTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get msgTitle;

  /// No description provided for @msgEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet — say hello.'**
  String get msgEmpty;

  /// No description provided for @msgSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get msgSend;

  /// No description provided for @msgHint.
  ///
  /// In en, this message translates to:
  /// **'Share a message'**
  String get msgHint;

  /// No description provided for @msgSendPhotos.
  ///
  /// In en, this message translates to:
  /// **'Send photos'**
  String get msgSendPhotos;

  /// No description provided for @msgAddMorePhotos.
  ///
  /// In en, this message translates to:
  /// **'Add more photos'**
  String get msgAddMorePhotos;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'My Wallet'**
  String get walletTitle;

  /// No description provided for @walletLatache.
  ///
  /// In en, this message translates to:
  /// **'Latache Wallet'**
  String get walletLatache;

  /// No description provided for @walletAddFunds.
  ///
  /// In en, this message translates to:
  /// **'Add funds'**
  String get walletAddFunds;

  /// No description provided for @walletAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get walletAmount;

  /// No description provided for @walletRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get walletRecentTransactions;

  /// No description provided for @walletMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money In'**
  String get walletMoneyIn;

  /// No description provided for @walletMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money Out'**
  String get walletMoneyOut;

  /// No description provided for @walletPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get walletPaymentMethods;

  /// No description provided for @walletAddPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Add Payment Method'**
  String get walletAddPaymentMethod;

  /// No description provided for @walletAddCard.
  ///
  /// In en, this message translates to:
  /// **'Add New Credit/Debit Card'**
  String get walletAddCard;

  /// No description provided for @walletNoCards.
  ///
  /// In en, this message translates to:
  /// **'No cards saved yet.'**
  String get walletNoCards;

  /// No description provided for @walletNoCardsHint.
  ///
  /// In en, this message translates to:
  /// **'No cards yet — add one to pay faster.'**
  String get walletNoCardsHint;

  /// No description provided for @walletBookingStatus.
  ///
  /// In en, this message translates to:
  /// **'Booking status'**
  String get walletBookingStatus;

  /// No description provided for @walletBookingTotal.
  ///
  /// In en, this message translates to:
  /// **'Booking total'**
  String get walletBookingTotal;

  /// No description provided for @walletPaymentReference.
  ///
  /// In en, this message translates to:
  /// **'Payment reference'**
  String get walletPaymentReference;

  /// No description provided for @walletDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get walletDirection;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get supportTitle;

  /// No description provided for @supportHowCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get supportHowCanWeHelp;

  /// No description provided for @supportContact.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get supportContact;

  /// No description provided for @supportYourRequests.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get supportYourRequests;

  /// No description provided for @supportYourDisputes.
  ///
  /// In en, this message translates to:
  /// **'Your disputes'**
  String get supportYourDisputes;

  /// No description provided for @supportDisputesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Problems you reported with a job'**
  String get supportDisputesSubtitle;

  /// No description provided for @supportNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No support requests yet.'**
  String get supportNoRequests;

  /// No description provided for @supportSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get supportSubject;

  /// No description provided for @supportTellUsMore.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get supportTellUsMore;

  /// No description provided for @supportWhatIsItAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get supportWhatIsItAbout;

  /// No description provided for @supportScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Screenshots'**
  String get supportScreenshots;

  /// No description provided for @supportSendToSupport.
  ///
  /// In en, this message translates to:
  /// **'Send to support'**
  String get supportSendToSupport;

  /// No description provided for @supportWriteToSupport.
  ///
  /// In en, this message translates to:
  /// **'Write to support'**
  String get supportWriteToSupport;

  /// No description provided for @supportCloseRequest.
  ///
  /// In en, this message translates to:
  /// **'Close this request?'**
  String get supportCloseRequest;

  /// No description provided for @supportReopen.
  ///
  /// In en, this message translates to:
  /// **'Still need help? Reopen'**
  String get supportReopen;

  /// No description provided for @supportSendRating.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get supportSendRating;

  /// No description provided for @taskJobDetails.
  ///
  /// In en, this message translates to:
  /// **'Job details'**
  String get taskJobDetails;

  /// No description provided for @taskPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get taskPayment;

  /// No description provided for @taskRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get taskRate;

  /// No description provided for @taskPlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get taskPlatformFee;

  /// No description provided for @taskServiceCharge.
  ///
  /// In en, this message translates to:
  /// **'Service charge'**
  String get taskServiceCharge;

  /// No description provided for @taskDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get taskDiscount;

  /// No description provided for @taskAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get taskAddTime;

  /// No description provided for @taskAddTimeWhenUp.
  ///
  /// In en, this message translates to:
  /// **'You can add time once the booked time is up.'**
  String get taskAddTimeWhenUp;

  /// No description provided for @uiTaskTimerTag.
  ///
  /// In en, this message translates to:
  /// **'TASK TIMER'**
  String get uiTaskTimerTag;

  /// No description provided for @uiTaskNotes.
  ///
  /// In en, this message translates to:
  /// **'Task notes'**
  String get uiTaskNotes;

  /// No description provided for @uiFileComplaint.
  ///
  /// In en, this message translates to:
  /// **'File a complaint'**
  String get uiFileComplaint;

  /// No description provided for @uiElapsedTime.
  ///
  /// In en, this message translates to:
  /// **'Elapsed Time'**
  String get uiElapsedTime;

  /// No description provided for @uiWorkUnderway.
  ///
  /// In en, this message translates to:
  /// **'Work is underway.'**
  String get uiWorkUnderway;

  /// No description provided for @uiTimerStoppedLine.
  ///
  /// In en, this message translates to:
  /// **'The timer has stopped.'**
  String get uiTimerStoppedLine;

  /// No description provided for @activeTimerOpen.
  ///
  /// In en, this message translates to:
  /// **'Open your task timer'**
  String get activeTimerOpen;

  /// No description provided for @activeTimerRunning.
  ///
  /// In en, this message translates to:
  /// **'Timer running'**
  String get activeTimerRunning;

  /// No description provided for @activeTimerPaused.
  ///
  /// In en, this message translates to:
  /// **'Timer paused'**
  String get activeTimerPaused;

  /// No description provided for @activeTimerOver.
  ///
  /// In en, this message translates to:
  /// **'Over the booked time'**
  String get activeTimerOver;

  /// No description provided for @activeTimersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} timers running'**
  String activeTimersCount(int count);

  /// No description provided for @activeTimersHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get activeTimersHide;

  /// No description provided for @scheduleMoreDates.
  ///
  /// In en, this message translates to:
  /// **'More dates'**
  String get scheduleMoreDates;

  /// No description provided for @scheduleNoSlotsDay.
  ///
  /// In en, this message translates to:
  /// **'No slots'**
  String get scheduleNoSlotsDay;

  /// No description provided for @customSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a custom time'**
  String get customSheetTitle;

  /// No description provided for @customSheetNote.
  ///
  /// In en, this message translates to:
  /// **'Pick any day and time. {name} will accept or decline it.'**
  String customSheetNote(String name);

  /// No description provided for @customSheetDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get customSheetDate;

  /// No description provided for @customSheetTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get customSheetTime;

  /// No description provided for @customSheetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Request this time'**
  String get customSheetConfirm;

  /// No description provided for @uiChooseATime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get uiChooseATime;

  /// No description provided for @scheduleSlotsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 slot} other{{count} slots}}'**
  String scheduleSlotsCount(int count);

  /// No description provided for @taskAddMoreTime.
  ///
  /// In en, this message translates to:
  /// **'Add more time'**
  String get taskAddMoreTime;

  /// No description provided for @taskReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get taskReschedule;

  /// No description provided for @taskMessageYourTasker.
  ///
  /// In en, this message translates to:
  /// **'Message your Tasker'**
  String get taskMessageYourTasker;

  /// No description provided for @taskRequestNewTime.
  ///
  /// In en, this message translates to:
  /// **'Request new time'**
  String get taskRequestNewTime;

  /// No description provided for @taskNewCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get taskNewCode;

  /// No description provided for @taskCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get taskCopyCode;

  /// No description provided for @taskCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get taskCodeCopied;

  /// No description provided for @taskGetCompletionCode.
  ///
  /// In en, this message translates to:
  /// **'Get completion code'**
  String get taskGetCompletionCode;

  /// No description provided for @taskApproveComplete.
  ///
  /// In en, this message translates to:
  /// **'Approve & complete'**
  String get taskApproveComplete;

  /// No description provided for @taskJobComplete.
  ///
  /// In en, this message translates to:
  /// **'Job complete'**
  String get taskJobComplete;

  /// No description provided for @taskUnderReview.
  ///
  /// In en, this message translates to:
  /// **'This booking is under review'**
  String get taskUnderReview;

  /// No description provided for @taskTopUpWallet.
  ///
  /// In en, this message translates to:
  /// **'Top up wallet'**
  String get taskTopUpWallet;

  /// No description provided for @taskTryPaymentAgain.
  ///
  /// In en, this message translates to:
  /// **'Try the payment again'**
  String get taskTryPaymentAgain;

  /// No description provided for @taskReviewHint.
  ///
  /// In en, this message translates to:
  /// **'What went well? Anything to improve?'**
  String get taskReviewHint;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get authNewPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get authConfirmNewPassword;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPassword;

  /// No description provided for @authSendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get authSendResetCode;

  /// No description provided for @authVerifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get authVerifyContinue;

  /// No description provided for @authFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get authFirstName;

  /// No description provided for @authLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get authLastName;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// No description provided for @authContinueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueApple;

  /// No description provided for @callAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get callAccept;

  /// No description provided for @callDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get callDecline;

  /// No description provided for @callSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get callSpeaker;

  /// No description provided for @callFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get callFlip;

  /// No description provided for @disputeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispute'**
  String get disputeTitle;

  /// No description provided for @disputeReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get disputeReportProblem;

  /// No description provided for @disputeWhatWentWrong.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get disputeWhatWentWrong;

  /// No description provided for @disputeTellUs.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened'**
  String get disputeTellUs;

  /// No description provided for @disputePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get disputePhotos;

  /// No description provided for @disputeAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get disputeAddPhotos;

  /// No description provided for @disputeAddEvidence.
  ///
  /// In en, this message translates to:
  /// **'Add evidence'**
  String get disputeAddEvidence;

  /// No description provided for @disputeEvidenceHint.
  ///
  /// In en, this message translates to:
  /// **'Photos that show support what happened.'**
  String get disputeEvidenceHint;

  /// No description provided for @disputeSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get disputeSubmitReport;

  /// No description provided for @disputeWhatYouReported.
  ///
  /// In en, this message translates to:
  /// **'What you reported'**
  String get disputeWhatYouReported;

  /// No description provided for @disputeUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates & comments'**
  String get disputeUpdates;

  /// No description provided for @disputeAddComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get disputeAddComment;

  /// No description provided for @disputeNeedsEvidence.
  ///
  /// In en, this message translates to:
  /// **'Support needs more evidence'**
  String get disputeNeedsEvidence;

  /// No description provided for @disputeAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal decision'**
  String get disputeAppeal;

  /// No description provided for @disputeSendAppeal.
  ///
  /// In en, this message translates to:
  /// **'Send appeal'**
  String get disputeSendAppeal;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileSaveChanges;

  /// No description provided for @profileYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileYourName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get profileDateOfBirth;

  /// No description provided for @profileAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get profileAccountType;

  /// No description provided for @profileTasksDone.
  ///
  /// In en, this message translates to:
  /// **'Tasks Done'**
  String get profileTasksDone;

  /// No description provided for @profileAddAddress.
  ///
  /// In en, this message translates to:
  /// **'Add New Address'**
  String get profileAddAddress;

  /// No description provided for @profileNoAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet.'**
  String get profileNoAddresses;

  /// No description provided for @profileLogOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogOutQuestion;

  /// No description provided for @profileLogOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to book a tasker.'**
  String get profileLogOutBody;

  /// No description provided for @utilsPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get utilsPhoneNumber;

  /// No description provided for @utilsSearchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country or code'**
  String get utilsSearchCountry;

  /// No description provided for @utilsTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get utilsTakePhoto;

  /// No description provided for @uiBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get uiBack;

  /// No description provided for @uiRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get uiRetry;

  /// No description provided for @uiTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get uiTryAgain;

  /// No description provided for @uiChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get uiChange;

  /// No description provided for @serviceChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a service location'**
  String get serviceChooseTitle;

  /// No description provided for @serviceNoSavedAddresses.
  ///
  /// In en, this message translates to:
  /// **'You have no saved addresses yet. Search or pick a place on the map.'**
  String get serviceNoSavedAddresses;

  /// No description provided for @servicePickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Search or pick on the map'**
  String get servicePickOnMap;

  /// No description provided for @serviceDefaultTag.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get serviceDefaultTag;

  /// No description provided for @uiRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get uiRemove;

  /// No description provided for @uiUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get uiUndo;

  /// No description provided for @uiKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get uiKeep;

  /// No description provided for @uiShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get uiShowMore;

  /// No description provided for @uiStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get uiStatus;

  /// No description provided for @uiType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get uiType;

  /// No description provided for @uiVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get uiVerified;

  /// No description provided for @uiFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get uiFilters;

  /// No description provided for @uiClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get uiClearFilters;

  /// No description provided for @uiSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get uiSelectCountry;

  /// No description provided for @uiNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network and try again.'**
  String get uiNoInternet;

  /// No description provided for @uiServerSlow.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond. Please try again.'**
  String get uiServerSlow;

  /// No description provided for @uiNoSession.
  ///
  /// In en, this message translates to:
  /// **'The server did not return a session. Please try again.'**
  String get uiNoSession;

  /// No description provided for @uiSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get uiSignIn;

  /// No description provided for @uiWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get uiWelcome;

  /// No description provided for @uiForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get uiForgotPassword;

  /// No description provided for @uiNotAMember.
  ///
  /// In en, this message translates to:
  /// **'Not a member? '**
  String get uiNotAMember;

  /// No description provided for @uiRegisterNow.
  ///
  /// In en, this message translates to:
  /// **'Register now'**
  String get uiRegisterNow;

  /// No description provided for @uiAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get uiAlreadyHaveAccount;

  /// No description provided for @uiCreateAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get uiCreateAnAccount;

  /// No description provided for @uiEnterDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to get started'**
  String get uiEnterDetails;

  /// No description provided for @uiContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get uiContinueAsGuest;

  /// No description provided for @uiOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get uiOrContinueWith;

  /// No description provided for @uiKeepBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Keep browsing'**
  String get uiKeepBrowsing;

  /// No description provided for @uiStaySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay Signed In'**
  String get uiStaySignedIn;

  /// No description provided for @uiVerifyAccount.
  ///
  /// In en, this message translates to:
  /// **'Verify Account'**
  String get uiVerifyAccount;

  /// No description provided for @uiEnterCode.
  ///
  /// In en, this message translates to:
  /// **'ENTER 6-DIGIT CODE'**
  String get uiEnterCode;

  /// No description provided for @uiResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get uiResendCode;

  /// No description provided for @uiUseDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get uiUseDifferentEmail;

  /// No description provided for @uiBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get uiBackToLogin;

  /// No description provided for @uiAvailableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available Balance'**
  String get uiAvailableBalance;

  /// No description provided for @uiCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get uiCurrentBalance;

  /// No description provided for @uiAddFunds.
  ///
  /// In en, this message translates to:
  /// **'Add Funds'**
  String get uiAddFunds;

  /// No description provided for @uiTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get uiTransactions;

  /// No description provided for @uiTransactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get uiTransactionDetails;

  /// No description provided for @uiTransactionId.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get uiTransactionId;

  /// No description provided for @uiNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'Your transactions will appear here.'**
  String get uiNoTransactions;

  /// No description provided for @uiThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get uiThisMonth;

  /// No description provided for @uiPaidFor.
  ///
  /// In en, this message translates to:
  /// **'Paid for'**
  String get uiPaidFor;

  /// No description provided for @uiPayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get uiPayWith;

  /// No description provided for @uiNewCard.
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get uiNewCard;

  /// No description provided for @uiAddCard.
  ///
  /// In en, this message translates to:
  /// **'Add a card'**
  String get uiAddCard;

  /// No description provided for @uiCreditDebitCard.
  ///
  /// In en, this message translates to:
  /// **'Credit or Debit Card'**
  String get uiCreditDebitCard;

  /// No description provided for @uiCardHolder.
  ///
  /// In en, this message translates to:
  /// **'CARD HOLDER'**
  String get uiCardHolder;

  /// No description provided for @uiSavePaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Save Payment Method'**
  String get uiSavePaymentMethod;

  /// No description provided for @uiManagePaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Manage payment methods'**
  String get uiManagePaymentMethods;

  /// No description provided for @uiRemoveCard.
  ///
  /// In en, this message translates to:
  /// **'Remove card?'**
  String get uiRemoveCard;

  /// No description provided for @uiWalletPayHint.
  ///
  /// In en, this message translates to:
  /// **'Pay for your bookings straight from your wallet'**
  String get uiWalletPayHint;

  /// No description provided for @uiBookingSummary.
  ///
  /// In en, this message translates to:
  /// **'Booking Summary'**
  String get uiBookingSummary;

  /// No description provided for @uiCostBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Cost Breakdown'**
  String get uiCostBreakdown;

  /// No description provided for @uiTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get uiTotalAmount;

  /// No description provided for @uiTaskId.
  ///
  /// In en, this message translates to:
  /// **'Task ID'**
  String get uiTaskId;

  /// No description provided for @uiPerHour.
  ///
  /// In en, this message translates to:
  /// **'per hr'**
  String get uiPerHour;

  /// No description provided for @uiServiceLocation.
  ///
  /// In en, this message translates to:
  /// **'Service location'**
  String get uiServiceLocation;

  /// No description provided for @uiCertifications.
  ///
  /// In en, this message translates to:
  /// **'Certifications'**
  String get uiCertifications;

  /// No description provided for @uiJobsTogether.
  ///
  /// In en, this message translates to:
  /// **'Jobs Together'**
  String get uiJobsTogether;

  /// No description provided for @uiShowMoreTaskers.
  ///
  /// In en, this message translates to:
  /// **'Show more taskers'**
  String get uiShowMoreTaskers;

  /// No description provided for @uiNoSavedTaskers.
  ///
  /// In en, this message translates to:
  /// **'No favourite taskers yet'**
  String get uiNoSavedTaskers;

  /// No description provided for @uiTrustedPeople.
  ///
  /// In en, this message translates to:
  /// **'The people you trust, ready to book again'**
  String get uiTrustedPeople;

  /// No description provided for @uiViewTask.
  ///
  /// In en, this message translates to:
  /// **'View task'**
  String get uiViewTask;

  /// No description provided for @uiAboutToStart.
  ///
  /// In en, this message translates to:
  /// **'About to start'**
  String get uiAboutToStart;

  /// No description provided for @uiApproveFinished.
  ///
  /// In en, this message translates to:
  /// **'Approve the finished job'**
  String get uiApproveFinished;

  /// No description provided for @uiTimerStopped.
  ///
  /// In en, this message translates to:
  /// **'The timer has stopped. Approve when you are happy with it.'**
  String get uiTimerStopped;

  /// No description provided for @uiTimerLoading.
  ///
  /// In en, this message translates to:
  /// **'The timer shows here once it has loaded.'**
  String get uiTimerLoading;

  /// No description provided for @uiCheckWorkCode.
  ///
  /// In en, this message translates to:
  /// **'Check the work, then share the completion code'**
  String get uiCheckWorkCode;

  /// No description provided for @uiNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get uiNoMessages;

  /// No description provided for @uiMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get uiMessage;

  /// No description provided for @uiVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'Voice call'**
  String get uiVoiceCall;

  /// No description provided for @uiVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get uiVideoCall;

  /// No description provided for @uiAvailableToDiscuss.
  ///
  /// In en, this message translates to:
  /// **'Available to discuss any details'**
  String get uiAvailableToDiscuss;

  /// No description provided for @uiCloseRequest.
  ///
  /// In en, this message translates to:
  /// **'Close request'**
  String get uiCloseRequest;

  /// No description provided for @uiProblemSolved.
  ///
  /// In en, this message translates to:
  /// **'My problem is solved — close request'**
  String get uiProblemSolved;

  /// No description provided for @uiCloseRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Do this once your problem is sorted. You can reopen it later.'**
  String get uiCloseRequestHint;

  /// No description provided for @uiSendScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Send screenshots or photos'**
  String get uiSendScreenshots;

  /// No description provided for @uiAddScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Add screenshots or photos'**
  String get uiAddScreenshots;

  /// No description provided for @uiUpToFive.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 at a time.'**
  String get uiUpToFive;

  /// No description provided for @uiNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get uiNoComments;

  /// No description provided for @uiSendComment.
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get uiSendComment;

  /// No description provided for @uiAppealDecision.
  ///
  /// In en, this message translates to:
  /// **'Appeal the decision'**
  String get uiAppealDecision;

  /// No description provided for @uiWhyReview.
  ///
  /// In en, this message translates to:
  /// **'Why should the decision be reviewed again?'**
  String get uiWhyReview;

  /// No description provided for @uiWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get uiWithdraw;

  /// No description provided for @uiWithdrawDispute.
  ///
  /// In en, this message translates to:
  /// **'Withdraw dispute'**
  String get uiWithdrawDispute;

  /// No description provided for @uiWithdrawDisputeQ.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this dispute?'**
  String get uiWithdrawDisputeQ;

  /// No description provided for @uiWithdrawRequest.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get uiWithdrawRequest;

  /// No description provided for @uiWithdrawRequestQ.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this request?'**
  String get uiWithdrawRequestQ;

  /// No description provided for @uiKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get uiKeepIt;

  /// No description provided for @uiContactSupportBooking.
  ///
  /// In en, this message translates to:
  /// **'Contact support about this booking'**
  String get uiContactSupportBooking;

  /// No description provided for @uiMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get uiMarkAllRead;

  /// No description provided for @uiWhereHelp.
  ///
  /// In en, this message translates to:
  /// **'Where do you need help?'**
  String get uiWhereHelp;

  /// No description provided for @uiLocationWhy.
  ///
  /// In en, this message translates to:
  /// **'We use it to find the taskers closest to you'**
  String get uiLocationWhy;

  /// No description provided for @uiUseCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get uiUseCurrentLocation;

  /// No description provided for @uiFastestWay.
  ///
  /// In en, this message translates to:
  /// **'Fastest way to see taskers near you'**
  String get uiFastestWay;

  /// No description provided for @uiJustThisBooking.
  ///
  /// In en, this message translates to:
  /// **'Just for this booking'**
  String get uiJustThisBooking;

  /// No description provided for @uiRenameAddress.
  ///
  /// In en, this message translates to:
  /// **'Rename address'**
  String get uiRenameAddress;

  /// No description provided for @uiAddNew.
  ///
  /// In en, this message translates to:
  /// **'+ Add New'**
  String get uiAddNew;

  /// No description provided for @uiLatacheMember.
  ///
  /// In en, this message translates to:
  /// **'Latache Member'**
  String get uiLatacheMember;

  /// No description provided for @uiNoSlotsThatDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing free on this day — try another date.'**
  String get uiNoSlotsThatDay;

  /// No description provided for @uiSavedTaskersHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a tasker you like and they will wait here, ready to book again without searching.'**
  String get uiSavedTaskersHint;

  /// No description provided for @uiNothingHereYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show here yet. Pull down to try again.'**
  String get uiNothingHereYet;

  /// No description provided for @uiNoTaskersMatch.
  ///
  /// In en, this message translates to:
  /// **'No taskers match these filters. Try widening the distance or the price.'**
  String get uiNoTaskersMatch;

  /// No description provided for @uiRatingsNote.
  ///
  /// In en, this message translates to:
  /// **'Ratings are filtered on the results this app already has, so the count can be lower than the total.'**
  String get uiRatingsNote;

  /// No description provided for @uiNoConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet. Message a tasker from their profile or a booking and it will show up here.'**
  String get uiNoConversations;

  /// No description provided for @uiResetEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the email on your account and we will send you a 6-digit code to reset it.'**
  String get uiResetEmailHint;

  /// No description provided for @uiGuestHint.
  ///
  /// In en, this message translates to:
  /// **'You can keep browsing services and taskers without an account. Booking, messages and your wallet need one.'**
  String get uiGuestHint;

  /// No description provided for @uiDescribeProblem.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem — what was agreed, and what actually happened.'**
  String get uiDescribeProblem;

  /// No description provided for @uiWithdrawDisputeHint.
  ///
  /// In en, this message translates to:
  /// **'Support stops looking into it, and the payment hold on the booking is released.'**
  String get uiWithdrawDisputeHint;

  /// No description provided for @uiPrivacyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Password changes and two-factor authentication will live here.'**
  String get uiPrivacyPlaceholder;

  /// No description provided for @uiAddressesHint.
  ///
  /// In en, this message translates to:
  /// **'We use your saved addresses to help taskers find your location quickly. You can set a default address for a faster booking experience.'**
  String get uiAddressesHint;

  /// No description provided for @uiSupportIntro.
  ///
  /// In en, this message translates to:
  /// **'Message Latache support about anything — a booking, a payment, or your account.'**
  String get uiSupportIntro;

  /// No description provided for @uiSupportFormIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is wrong and a Latache support agent will reply here. You will get a notification.'**
  String get uiSupportFormIntro;

  /// No description provided for @uiCardsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to remove it, or press and hold to make it your primary card at checkout.'**
  String get uiCardsHint;

  /// No description provided for @uiPaymentSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'Your payment information is processed securely. We do not store full card details on our servers to ensure your privacy and safety.'**
  String get uiPaymentSecurityNote;

  /// No description provided for @uiPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Pending means the payment is still being confirmed. Your balance updates as soon as it is.'**
  String get uiPendingNote;

  /// No description provided for @uiFailedPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'This did not go through, and no money moved. Keep the payment reference above if you contact support.'**
  String get uiFailedPaymentNote;

  /// No description provided for @uiStripeFormNote.
  ///
  /// In en, this message translates to:
  /// **'You will enter the card on Stripe’s secure form. Latache never sees the number.'**
  String get uiStripeFormNote;

  /// No description provided for @uiChargedViaStripe.
  ///
  /// In en, this message translates to:
  /// **'Charged to this card through Stripe. Your bank may ask you to approve it.'**
  String get uiChargedViaStripe;

  /// No description provided for @uiWalletTooLow.
  ///
  /// In en, this message translates to:
  /// **'Your wallet balance is too low for this booking. Top up your wallet or choose another way to pay.'**
  String get uiWalletTooLow;

  /// No description provided for @uiNoJobsPullDown.
  ///
  /// In en, this message translates to:
  /// **'No jobs to show — pull down on the Tasks tab to refresh.'**
  String get uiNoJobsPullDown;

  /// No description provided for @uiDurationReviewNote.
  ///
  /// In en, this message translates to:
  /// **'The job ran past the time you authorised. Nothing is charged until you approve the extra time.'**
  String get uiDurationReviewNote;

  /// No description provided for @uiPaidFromWalletNote.
  ///
  /// In en, this message translates to:
  /// **'Paid from your Latache wallet when the tasker accepts; any extra time at the end'**
  String get uiPaidFromWalletNote;

  /// No description provided for @uiChargedToCardNote.
  ///
  /// In en, this message translates to:
  /// **'Charged to your card when the tasker accepts; any extra time at the end'**
  String get uiChargedToCardNote;

  /// No description provided for @uiAddressSearchOff.
  ///
  /// In en, this message translates to:
  /// **'Address search is not configured in this build.\nYou can still use your current location.'**
  String get uiAddressSearchOff;

  /// No description provided for @uiPerHourShort.
  ///
  /// In en, this message translates to:
  /// **'/hour'**
  String get uiPerHourShort;

  /// No description provided for @uiForgotPasswordLower.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get uiForgotPasswordLower;

  /// No description provided for @uiNoOtherTimes.
  ///
  /// In en, this message translates to:
  /// **'No other times that day.'**
  String get uiNoOtherTimes;

  /// No description provided for @uiPayUnsavedCard.
  ///
  /// In en, this message translates to:
  /// **'Pay with a card that is not saved'**
  String get uiPayUnsavedCard;

  /// No description provided for @uiKeepAppOpen.
  ///
  /// In en, this message translates to:
  /// **'Please keep the app open.'**
  String get uiKeepAppOpen;

  /// No description provided for @uiCouldNotLoadBooking.
  ///
  /// In en, this message translates to:
  /// **'Could not load the booking this paid for.'**
  String get uiCouldNotLoadBooking;

  /// No description provided for @uiAddressSearchOffShort.
  ///
  /// In en, this message translates to:
  /// **'Address search is not configured in this build'**
  String get uiAddressSearchOffShort;

  /// No description provided for @uiAddressLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Home, Office, Mum’s place…'**
  String get uiAddressLabelHint;

  /// No description provided for @uiJobDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. The kitchen tap drips and the cabinet under the sink is damp. Parking is on the street.'**
  String get uiJobDescriptionHint;

  /// No description provided for @uiCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to'**
  String get uiCodeSentTo;

  /// No description provided for @uiMinimumCallout.
  ///
  /// In en, this message translates to:
  /// **'This tasker bills a minimum call-out, so the estimate covers {duration}.'**
  String uiMinimumCallout(String duration);

  /// No description provided for @uiReviewHelps.
  ///
  /// In en, this message translates to:
  /// **'Your review helps other customers choose, and helps {name} grow.'**
  String uiReviewHelps(String name);

  /// No description provided for @uiSupportRespondBy.
  ///
  /// In en, this message translates to:
  /// **'Support aims to respond by {time}.'**
  String uiSupportRespondBy(String time);

  /// No description provided for @uiReportHoldsPayment.
  ///
  /// In en, this message translates to:
  /// **'Latache support reviews every report. {name}’s payment for this job is held until it is resolved.'**
  String uiReportHoldsPayment(String name);

  /// No description provided for @uiFollowOnMap.
  ///
  /// In en, this message translates to:
  /// **'You can follow them on the map once they set off on {day}.'**
  String uiFollowOnMap(String day);

  /// No description provided for @uiPayOrCash.
  ///
  /// In en, this message translates to:
  /// **'Pay the estimate to confirm the booking, or choose cash to pay {name} in person when the job is done. {name} can set off once it is confirmed.'**
  String uiPayOrCash(String name);

  /// No description provided for @valEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get valEnterEmail;

  /// No description provided for @valValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get valValidEmail;

  /// No description provided for @valEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get valEnterPassword;

  /// No description provided for @valEnterAPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get valEnterAPassword;

  /// No description provided for @valPasswordMin8.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get valPasswordMin8;

  /// No description provided for @valUseAtLeast8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get valUseAtLeast8;

  /// No description provided for @valIncludeLetterNumberSpecial.
  ///
  /// In en, this message translates to:
  /// **'Include a letter, a number and a special character'**
  String get valIncludeLetterNumberSpecial;

  /// No description provided for @valEnterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get valEnterNewPassword;

  /// No description provided for @valConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get valConfirmPassword;

  /// No description provided for @valPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get valPasswordsMismatch;

  /// No description provided for @valFullCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the full 6-digit code'**
  String get valFullCode;

  /// No description provided for @valEnterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your first name'**
  String get valEnterFirstName;

  /// No description provided for @valEnterLastName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your last name'**
  String get valEnterLastName;

  /// No description provided for @valEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get valEnterPhone;

  /// No description provided for @valPhoneTooShort.
  ///
  /// In en, this message translates to:
  /// **'Phone number looks too short'**
  String get valPhoneTooShort;

  /// No description provided for @errInvalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number for the selected country.'**
  String get errInvalidPhoneNumber;

  /// No description provided for @valAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms and Conditions'**
  String get valAcceptTerms;

  /// No description provided for @uiTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get uiTermsAndConditions;

  /// No description provided for @uiPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get uiPrivacyPolicy;

  /// No description provided for @uiIAgreeToThe.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get uiIAgreeToThe;

  /// No description provided for @uiAndHaveReviewedThe.
  ///
  /// In en, this message translates to:
  /// **' and have reviewed the '**
  String get uiAndHaveReviewedThe;

  /// No description provided for @uiWillOpenHere.
  ///
  /// In en, this message translates to:
  /// **'{what} will open here'**
  String uiWillOpenHere(String what);

  /// No description provided for @uiNewCodeOnWay.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way'**
  String get uiNewCodeOnWay;

  /// No description provided for @uiResendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {timer}'**
  String uiResendCodeIn(String timer);

  /// No description provided for @uiAccountVerified.
  ///
  /// In en, this message translates to:
  /// **'Account verified successfully'**
  String get uiAccountVerified;

  /// No description provided for @uiCouldNotStartBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Could not start browsing. Please check your connection.'**
  String get uiCouldNotStartBrowsing;

  /// No description provided for @uiAcceptedPayToConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted — pay to confirm'**
  String uiAcceptedPayToConfirm(String name);

  /// No description provided for @uiAcceptedYourRequest.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your request'**
  String uiAcceptedYourRequest(String name);

  /// No description provided for @uiRequestWithdrawnToast.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn'**
  String get uiRequestWithdrawnToast;

  /// No description provided for @uiCouldNotWithdrawRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not withdraw the request'**
  String get uiCouldNotWithdrawRequest;

  /// No description provided for @uiRequestWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Request Withdrawn'**
  String get uiRequestWithdrawn;

  /// No description provided for @uiRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request Sent'**
  String get uiRequestSent;

  /// No description provided for @uiRequestSentBang.
  ///
  /// In en, this message translates to:
  /// **'Request Sent!'**
  String get uiRequestSentBang;

  /// No description provided for @uiPaymentDue.
  ///
  /// In en, this message translates to:
  /// **'Payment Due'**
  String get uiPaymentDue;

  /// No description provided for @uiAcceptedPaymentDue.
  ///
  /// In en, this message translates to:
  /// **'Accepted — Payment Due'**
  String get uiAcceptedPaymentDue;

  /// No description provided for @uiBookingConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmed'**
  String get uiBookingConfirmedTitle;

  /// No description provided for @uiBookingConfirmedBang.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmed!'**
  String get uiBookingConfirmedBang;

  /// No description provided for @uiSlotBackToCalendar.
  ///
  /// In en, this message translates to:
  /// **'The slot has gone back to {name}’s calendar'**
  String uiSlotBackToCalendar(String name);

  /// No description provided for @uiHasYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to accept. You won’t be charged until then.'**
  String uiHasYourRequest(String name);

  /// No description provided for @uiAcceptedChoosePay.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted. Choose how to pay — card, wallet or cash — to confirm the booking.'**
  String uiAcceptedChoosePay(String name);

  /// No description provided for @uiAcceptedTaskBooked.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted — your task is booked'**
  String uiAcceptedTaskBooked(String name);

  /// No description provided for @uiMessageName.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String uiMessageName(String name);

  /// No description provided for @uiBookingDetailsSentToChat.
  ///
  /// In en, this message translates to:
  /// **'Your booking details were sent to {name} in chat.'**
  String uiBookingDetailsSentToChat(String name);

  /// No description provided for @uiNothingMatchesQuery.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”'**
  String uiNothingMatchesQuery(String query);

  /// No description provided for @uiShowingTaskersNear.
  ///
  /// In en, this message translates to:
  /// **'Showing taskers near {place}'**
  String uiShowingTaskersNear(String place);

  /// No description provided for @uiSeeYourTasks.
  ///
  /// In en, this message translates to:
  /// **'see your tasks'**
  String get uiSeeYourTasks;

  /// No description provided for @uiMessageYourTaskers.
  ///
  /// In en, this message translates to:
  /// **'message your taskers'**
  String get uiMessageYourTaskers;

  /// No description provided for @uiUseYourWallet.
  ///
  /// In en, this message translates to:
  /// **'use your wallet'**
  String get uiUseYourWallet;

  /// No description provided for @uiSeeYourProfile.
  ///
  /// In en, this message translates to:
  /// **'see your profile'**
  String get uiSeeYourProfile;

  /// No description provided for @uiFindingTaskersNearYou.
  ///
  /// In en, this message translates to:
  /// **'Finding taskers near you…'**
  String get uiFindingTaskersNearYou;

  /// No description provided for @uiNoTaskersInAreaYet.
  ///
  /// In en, this message translates to:
  /// **'No taskers are working in this area yet.'**
  String get uiNoTaskersInAreaYet;

  /// No description provided for @uiWelcomeToLatache.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Latache'**
  String get uiWelcomeToLatache;

  /// No description provided for @uiWelcomeBackName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String uiWelcomeBackName(String name);

  /// No description provided for @uiJobsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} jobs'**
  String uiJobsCount(int count);

  /// No description provided for @uiKmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String uiKmAway(String km);

  /// No description provided for @uiTasksDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks done'**
  String uiTasksDoneCount(int count);

  /// No description provided for @uiUpToPhotosPerRequest.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} photos per request'**
  String uiUpToPhotosPerRequest(int count);

  /// No description provided for @uiShowWhatNeedsDoing.
  ///
  /// In en, this message translates to:
  /// **'Show {name} what needs doing — up to {room} more.'**
  String uiShowWhatNeedsDoing(String name, int room);

  /// No description provided for @uiWordCamera.
  ///
  /// In en, this message translates to:
  /// **'camera'**
  String get uiWordCamera;

  /// No description provided for @uiWordPhotos.
  ///
  /// In en, this message translates to:
  /// **'photos'**
  String get uiWordPhotos;

  /// No description provided for @uiChoosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get uiChoosePhotos;

  /// No description provided for @uiCouldNotOpenWhat.
  ///
  /// In en, this message translates to:
  /// **'Latache could not open your {what}. Check its access in Settings.'**
  String uiCouldNotOpenWhat(String what);

  /// No description provided for @uiCouldNotOpenPhotos.
  ///
  /// In en, this message translates to:
  /// **'Latache could not open your photos. Check its access in Settings.'**
  String get uiCouldNotOpenPhotos;

  /// No description provided for @uiSwitchToNormalForDay.
  ///
  /// In en, this message translates to:
  /// **'Switch to Normal to pick another day.'**
  String get uiSwitchToNormalForDay;

  /// No description provided for @uiNoPublishedTimes.
  ///
  /// In en, this message translates to:
  /// **'{name} has not published any times yet.'**
  String uiNoPublishedTimes(String name);

  /// No description provided for @uiPickDateToSeeTimes.
  ///
  /// In en, this message translates to:
  /// **'Pick a date to see the times that are free.'**
  String get uiPickDateToSeeTimes;

  /// No description provided for @uiTimesShownIn.
  ///
  /// In en, this message translates to:
  /// **'Times shown in {zone}'**
  String uiTimesShownIn(String zone);

  /// No description provided for @uiTellWhatJobInvolves.
  ///
  /// In en, this message translates to:
  /// **'Tell {name} what the job involves. Photos help them see it before they arrive.'**
  String uiTellWhatJobInvolves(String name);

  /// No description provided for @uiServiceLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Location'**
  String get uiServiceLocationTitle;

  /// No description provided for @uiTaskDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get uiTaskDetailsLabel;

  /// No description provided for @uiSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Available Date'**
  String get uiSelectDate;

  /// No description provided for @uiSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Available Time'**
  String get uiSelectTime;

  /// No description provided for @uiChooseAnAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose an address'**
  String get uiChooseAnAddress;

  /// No description provided for @uiPhotoDidNotUpload.
  ///
  /// In en, this message translates to:
  /// **'Photo did not upload. Retry'**
  String get uiPhotoDidNotUpload;

  /// No description provided for @uiPhotoUploading.
  ///
  /// In en, this message translates to:
  /// **'Photo uploading'**
  String get uiPhotoUploading;

  /// No description provided for @uiPhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get uiPhotoAdded;

  /// No description provided for @uiRemoveFromSavedTaskers.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourite taskers'**
  String get uiRemoveFromSavedTaskers;

  /// No description provided for @uiSaveTasker.
  ///
  /// In en, this message translates to:
  /// **'Save tasker'**
  String get uiSaveTasker;

  /// No description provided for @uiRemovedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from your favourite taskers'**
  String get uiRemovedFromSaved;

  /// No description provided for @uiNameRemovedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from favourites'**
  String uiNameRemovedFromSaved(String name);

  /// No description provided for @uiKeepForNextTime.
  ///
  /// In en, this message translates to:
  /// **'The one you keep for next time'**
  String get uiKeepForNextTime;

  /// No description provided for @uiBookPeopleYouTrust.
  ///
  /// In en, this message translates to:
  /// **'Book the people you trust again'**
  String get uiBookPeopleYouTrust;

  /// No description provided for @uiSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get uiSeeAll;

  /// No description provided for @uiSeeAllCount.
  ///
  /// In en, this message translates to:
  /// **'See All ({total})'**
  String uiSeeAllCount(int total);

  /// No description provided for @uiSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Booking Request'**
  String get uiSendRequest;

  /// No description provided for @uiSendRequestWith.
  ///
  /// In en, this message translates to:
  /// **'Send Booking Request · {label}'**
  String uiSendRequestWith(String label);

  /// No description provided for @uiNoPaymentNow.
  ///
  /// In en, this message translates to:
  /// **'No payment now. '**
  String get uiNoPaymentNow;

  /// No description provided for @uiOnceAcceptsChoosePay.
  ///
  /// In en, this message translates to:
  /// **'Once {name} accepts, you choose card, wallet or cash and pay to confirm the booking.'**
  String uiOnceAcceptsChoosePay(String name);

  /// No description provided for @uiYourTaskerLower.
  ///
  /// In en, this message translates to:
  /// **'your tasker'**
  String get uiYourTaskerLower;

  /// No description provided for @uiYourTasker.
  ///
  /// In en, this message translates to:
  /// **'Your tasker'**
  String get uiYourTasker;

  /// No description provided for @uiAnyTimeThatDay.
  ///
  /// In en, this message translates to:
  /// **'Any time that day'**
  String get uiAnyTimeThatDay;

  /// No description provided for @uiFromTime.
  ///
  /// In en, this message translates to:
  /// **'From {time}'**
  String uiFromTime(String time);

  /// No description provided for @uiEarliestStart.
  ///
  /// In en, this message translates to:
  /// **'Earliest start'**
  String get uiEarliestStart;

  /// No description provided for @uiLatestFinish.
  ///
  /// In en, this message translates to:
  /// **'Latest finish'**
  String get uiLatestFinish;

  /// No description provided for @uiTaskCategory.
  ///
  /// In en, this message translates to:
  /// **'Task Category'**
  String get uiTaskCategory;

  /// No description provided for @uiDistanceRadius.
  ///
  /// In en, this message translates to:
  /// **'Distance Radius'**
  String get uiDistanceRadius;

  /// No description provided for @uiAllTaskers.
  ///
  /// In en, this message translates to:
  /// **'All Taskers'**
  String get uiAllTaskers;

  /// No description provided for @uiAvailableTaskers.
  ///
  /// In en, this message translates to:
  /// **'Available Taskers'**
  String get uiAvailableTaskers;

  /// No description provided for @uiMoreFilters.
  ///
  /// In en, this message translates to:
  /// **'More Filters'**
  String get uiMoreFilters;

  /// No description provided for @uiOnRequest.
  ///
  /// In en, this message translates to:
  /// **'On request'**
  String get uiOnRequest;

  /// No description provided for @uiWorksIn.
  ///
  /// In en, this message translates to:
  /// **'Works in'**
  String get uiWorksIn;

  /// No description provided for @uiWorkPhotos.
  ///
  /// In en, this message translates to:
  /// **'Work Photos'**
  String get uiWorkPhotos;

  /// No description provided for @uiUpToPhotosPerMessage.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} photos per message'**
  String uiUpToPhotosPerMessage(int count);

  /// No description provided for @uiShowTheJob.
  ///
  /// In en, this message translates to:
  /// **'Show the job — up to {room} more.'**
  String uiShowTheJob(int room);

  /// No description provided for @uiShowNameTheJob.
  ///
  /// In en, this message translates to:
  /// **'Show {name} the job — up to {room} more.'**
  String uiShowNameTheJob(String name, int room);

  /// No description provided for @uiOnlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get uiOnlineStatus;

  /// No description provided for @uiLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String uiLastSeen(String time);

  /// No description provided for @uiNotAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'{what} is not available yet'**
  String uiNotAvailableYet(String what);

  /// No description provided for @uiNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get uiNotSent;

  /// No description provided for @uiNotSentTapRetry.
  ///
  /// In en, this message translates to:
  /// **'Not sent · Tap to retry'**
  String get uiNotSentTapRetry;

  /// No description provided for @uiTypeAMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get uiTypeAMessage;

  /// No description provided for @uiAddACaption.
  ///
  /// In en, this message translates to:
  /// **'Add a caption…'**
  String get uiAddACaption;

  /// No description provided for @uiRemovePhotoNumber.
  ///
  /// In en, this message translates to:
  /// **'Remove photo {index}'**
  String uiRemovePhotoNumber(int index);

  /// No description provided for @uiBookingChat.
  ///
  /// In en, this message translates to:
  /// **'Booking chat'**
  String get uiBookingChat;

  /// No description provided for @uiConversationOptions.
  ///
  /// In en, this message translates to:
  /// **'Conversation options'**
  String get uiConversationOptions;

  /// No description provided for @uiShowWhatWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Show what went wrong — up to {room} more.'**
  String uiShowWhatWentWrong(int room);

  /// No description provided for @uiProblemNotReported.
  ///
  /// In en, this message translates to:
  /// **'The problem could not be reported. Please try again.'**
  String get uiProblemNotReported;

  /// No description provided for @uiAtLeastChars.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String uiAtLeastChars(int count);

  /// No description provided for @uiProposedResolution.
  ///
  /// In en, this message translates to:
  /// **'Proposed resolution: {type}'**
  String uiProposedResolution(String type);

  /// No description provided for @uiDecisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Decision: {type}'**
  String uiDecisionLabel(String type);

  /// No description provided for @uiRefundOf.
  ///
  /// In en, this message translates to:
  /// **'Refund of {amount}'**
  String uiRefundOf(String amount);

  /// No description provided for @uiPleaseRespondBy.
  ///
  /// In en, this message translates to:
  /// **'Please respond by {time}.'**
  String uiPleaseRespondBy(String time);

  /// No description provided for @uiYouAcceptedResolution.
  ///
  /// In en, this message translates to:
  /// **'You accepted this resolution.'**
  String get uiYouAcceptedResolution;

  /// No description provided for @uiYouDeclinedResolution.
  ///
  /// In en, this message translates to:
  /// **'You declined this resolution.'**
  String get uiYouDeclinedResolution;

  /// No description provided for @uiYourRatingOfHandling.
  ///
  /// In en, this message translates to:
  /// **'Your rating of how this was handled'**
  String get uiYourRatingOfHandling;

  /// No description provided for @uiHowDidWeHandle.
  ///
  /// In en, this message translates to:
  /// **'How did we handle this?'**
  String get uiHowDidWeHandle;

  /// No description provided for @notifCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notifCategoryAll;

  /// No description provided for @notifCategoryPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get notifCategoryPayments;

  /// No description provided for @notifCategorySystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notifCategorySystem;

  /// No description provided for @uiNothingToCatchUp.
  ///
  /// In en, this message translates to:
  /// **'Nothing to catch up on yet.'**
  String get uiNothingToCatchUp;

  /// No description provided for @uiNothingHereUnder.
  ///
  /// In en, this message translates to:
  /// **'Nothing here under {category}.'**
  String uiNothingHereUnder(String category);

  /// No description provided for @uiChangeProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Profile Photo'**
  String get uiChangeProfilePhoto;

  /// No description provided for @uiSelectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Select your date of birth'**
  String get uiSelectDateOfBirth;

  /// No description provided for @uiFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get uiFullName;

  /// No description provided for @uiEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get uiEmailAddress;

  /// No description provided for @uiEmailCannotChange.
  ///
  /// In en, this message translates to:
  /// **'Your email address can\'t be changed.'**
  String get uiEmailCannotChange;

  /// No description provided for @uiPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get uiPhoneNumber;

  /// No description provided for @uiBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get uiBio;

  /// No description provided for @uiBioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about yourself'**
  String get uiBioHint;

  /// No description provided for @uiYourFavouriteTaskers.
  ///
  /// In en, this message translates to:
  /// **'Your favourite taskers'**
  String get uiYourFavouriteTaskers;

  /// No description provided for @uiTapHeartToSave.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a tasker to save them'**
  String get uiTapHeartToSave;

  /// No description provided for @uiStoreReviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'The store review prompt will open from here.'**
  String get uiStoreReviewPrompt;

  /// No description provided for @uiUploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo…'**
  String get uiUploadingPhoto;

  /// No description provided for @uiUpToMore.
  ///
  /// In en, this message translates to:
  /// **'Up to {room} more.'**
  String uiUpToMore(int room);

  /// No description provided for @uiRequestNotSent.
  ///
  /// In en, this message translates to:
  /// **'Your request could not be sent. Please try again.'**
  String get uiRequestNotSent;

  /// No description provided for @uiAboutYourBooking.
  ///
  /// In en, this message translates to:
  /// **'About your booking: {label}'**
  String uiAboutYourBooking(String label);

  /// No description provided for @uiWhatHappenedHint.
  ///
  /// In en, this message translates to:
  /// **'What happened, and what you expected.'**
  String get uiWhatHappenedHint;

  /// No description provided for @uiSupportWaitingReply.
  ///
  /// In en, this message translates to:
  /// **'Support is waiting for your reply.'**
  String get uiSupportWaitingReply;

  /// No description provided for @uiRequestFinished.
  ///
  /// In en, this message translates to:
  /// **'This request is finished.'**
  String get uiRequestFinished;

  /// No description provided for @uiAgentIsOnIt.
  ///
  /// In en, this message translates to:
  /// **'{name} from Latache support is on it.'**
  String uiAgentIsOnIt(String name);

  /// No description provided for @uiAgentWillReplySoon.
  ///
  /// In en, this message translates to:
  /// **'An agent will reply soon. You will get a notification.'**
  String get uiAgentWillReplySoon;

  /// No description provided for @uiLatacheSupport.
  ///
  /// In en, this message translates to:
  /// **'Latache support'**
  String get uiLatacheSupport;

  /// No description provided for @uiNameSupport.
  ///
  /// In en, this message translates to:
  /// **'{name} · Support'**
  String uiNameSupport(String name);

  /// No description provided for @uiYourRatingOfHelp.
  ///
  /// In en, this message translates to:
  /// **'Your rating of this help'**
  String get uiYourRatingOfHelp;

  /// No description provided for @uiHowDidSupportDo.
  ///
  /// In en, this message translates to:
  /// **'How did support do?'**
  String get uiHowDidSupportDo;

  /// No description provided for @uiWhatCopied.
  ///
  /// In en, this message translates to:
  /// **'{what} copied'**
  String uiWhatCopied(String what);

  /// No description provided for @uiCopyWhat.
  ///
  /// In en, this message translates to:
  /// **'Copy {what}'**
  String uiCopyWhat(String what);

  /// No description provided for @uiIntoYourWallet.
  ///
  /// In en, this message translates to:
  /// **'Into your wallet'**
  String get uiIntoYourWallet;

  /// No description provided for @uiOutOfYourWallet.
  ///
  /// In en, this message translates to:
  /// **'Out of your wallet'**
  String get uiOutOfYourWallet;

  /// No description provided for @uiViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get uiViewAll;

  /// No description provided for @uiPreparingPayment.
  ///
  /// In en, this message translates to:
  /// **'Preparing your payment…'**
  String get uiPreparingPayment;

  /// No description provided for @uiConfirmingPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment…'**
  String get uiConfirmingPayment;

  /// No description provided for @uiChargingCard.
  ///
  /// In en, this message translates to:
  /// **'Charging {card}…'**
  String uiChargingCard(String card);

  /// No description provided for @uiUpdatingBalance.
  ///
  /// In en, this message translates to:
  /// **'Updating your balance…'**
  String get uiUpdatingBalance;

  /// No description provided for @uiSavedCards.
  ///
  /// In en, this message translates to:
  /// **'Saved cards'**
  String get uiSavedCards;

  /// No description provided for @uiContinueToCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Continue to card details'**
  String get uiContinueToCardDetails;

  /// No description provided for @uiPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String uiPayAmount(String amount);

  /// No description provided for @uiAddingToWallet.
  ///
  /// In en, this message translates to:
  /// **'Adding {amount} to your wallet. {status}'**
  String uiAddingToWallet(String amount, String status);

  /// No description provided for @uiCardholderName.
  ///
  /// In en, this message translates to:
  /// **'Cardholder Name'**
  String get uiCardholderName;

  /// No description provided for @uiCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Card Details'**
  String get uiCardDetails;

  /// No description provided for @uiYourCards.
  ///
  /// In en, this message translates to:
  /// **'Your Cards'**
  String get uiYourCards;

  /// No description provided for @disputeCatPoorQuality.
  ///
  /// In en, this message translates to:
  /// **'Poor quality work'**
  String get disputeCatPoorQuality;

  /// No description provided for @disputeCatMissedAppointment.
  ///
  /// In en, this message translates to:
  /// **'Tasker didn’t show up'**
  String get disputeCatMissedAppointment;

  /// No description provided for @disputeCatOvercharged.
  ///
  /// In en, this message translates to:
  /// **'I was overcharged'**
  String get disputeCatOvercharged;

  /// No description provided for @disputeCatUnprofessional.
  ///
  /// In en, this message translates to:
  /// **'Unprofessional behaviour'**
  String get disputeCatUnprofessional;

  /// No description provided for @disputeCatMisbehaved.
  ///
  /// In en, this message translates to:
  /// **'Misconduct'**
  String get disputeCatMisbehaved;

  /// No description provided for @disputeCatSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety concern'**
  String get disputeCatSafety;

  /// No description provided for @disputeCatScopeChange.
  ///
  /// In en, this message translates to:
  /// **'Job was different from agreed'**
  String get disputeCatScopeChange;

  /// No description provided for @disputeCatPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment problem'**
  String get disputeCatPayment;

  /// No description provided for @disputeCatOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get disputeCatOther;

  /// No description provided for @uiRateName.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String uiRateName(String name);

  /// No description provided for @uiYourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get uiYourReview;

  /// No description provided for @uiHowWasTheJob.
  ///
  /// In en, this message translates to:
  /// **'How was the job? Your review helps others choose.'**
  String get uiHowWasTheJob;

  /// No description provided for @uiWriteAReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get uiWriteAReview;

  /// No description provided for @uiEditReview.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get uiEditReview;

  /// No description provided for @uiDisputeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dispute: {category}'**
  String uiDisputeLabel(String category);

  /// No description provided for @uiSupportLookingInto.
  ///
  /// In en, this message translates to:
  /// **'Support is looking into this. Tap to follow it.'**
  String get uiSupportLookingInto;

  /// No description provided for @uiTapToSeeResolved.
  ///
  /// In en, this message translates to:
  /// **'Tap to see how it was resolved.'**
  String get uiTapToSeeResolved;

  /// No description provided for @uiTaskDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get uiTaskDetailsTitle;

  /// No description provided for @uiSuggestedNewTime.
  ///
  /// In en, this message translates to:
  /// **'{name} suggested a new time'**
  String uiSuggestedNewTime(String name);

  /// No description provided for @uiWaitingToAccept.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to accept'**
  String uiWaitingToAccept(String name);

  /// No description provided for @uiNothingChargedNow.
  ///
  /// In en, this message translates to:
  /// **'Nothing is charged now. Once {name} accepts, you choose how to pay — card, wallet or cash. You can message them while you wait.'**
  String uiNothingChargedNow(String name);

  /// No description provided for @uiAcceptedChooseHowToPay.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted — choose how to pay'**
  String uiAcceptedChooseHowToPay(String name);

  /// No description provided for @uiEstimateCoversExtra.
  ///
  /// In en, this message translates to:
  /// **'The estimate covers {duration}; any extra time is billed at the end.'**
  String uiEstimateCoversExtra(String duration);

  /// No description provided for @uiChooseByOrCancelled.
  ///
  /// In en, this message translates to:
  /// **'Choose by {time}, or the booking is cancelled and you are not charged.'**
  String uiChooseByOrCancelled(String time);

  /// No description provided for @uiNameIsBooked.
  ///
  /// In en, this message translates to:
  /// **'{name} is booked'**
  String uiNameIsBooked(String name);

  /// No description provided for @uiNameFinishedJob.
  ///
  /// In en, this message translates to:
  /// **'{name} finished the job'**
  String uiNameFinishedJob(String name);

  /// No description provided for @uiCheckAndApprove.
  ///
  /// In en, this message translates to:
  /// **'Check the work and approve it to complete the task.'**
  String get uiCheckAndApprove;

  /// No description provided for @uiCheckAndApproveBy.
  ///
  /// In en, this message translates to:
  /// **'Check the work and approve it. It is approved automatically on {time} if you do nothing.'**
  String uiCheckAndApproveBy(String time);

  /// No description provided for @uiYouCancelledBooking.
  ///
  /// In en, this message translates to:
  /// **'You cancelled this booking'**
  String get uiYouCancelledBooking;

  /// No description provided for @uiNameCancelledBooking.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled this booking'**
  String uiNameCancelledBooking(String name);

  /// No description provided for @uiCancelledPaymentLate.
  ///
  /// In en, this message translates to:
  /// **'Cancelled — payment was not completed in time'**
  String get uiCancelledPaymentLate;

  /// No description provided for @uiRequestExpired.
  ///
  /// In en, this message translates to:
  /// **'This request expired'**
  String get uiRequestExpired;

  /// No description provided for @uiBookingWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'This booking was cancelled'**
  String get uiBookingWasCancelled;

  /// No description provided for @uiNameHasArrived.
  ///
  /// In en, this message translates to:
  /// **'{name} has arrived'**
  String uiNameHasArrived(String name);

  /// No description provided for @uiNameIsOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way'**
  String uiNameIsOnTheWay(String name);

  /// No description provided for @uiLivePositionSoon.
  ///
  /// In en, this message translates to:
  /// **'Their live position shows here as soon as it comes in.'**
  String get uiLivePositionSoon;

  /// No description provided for @uiWaitingArrivalPhoto.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}’s arrival photo'**
  String uiWaitingArrivalPhoto(String name);

  /// No description provided for @uiShareStartCode.
  ///
  /// In en, this message translates to:
  /// **'Share the start code'**
  String get uiShareStartCode;

  /// No description provided for @uiPhotographsFrontDoor.
  ///
  /// In en, this message translates to:
  /// **'{name} photographs your front door first. Then you can create the code that starts their timer.'**
  String uiPhotographsFrontDoor(String name);

  /// No description provided for @uiCheckPhotoGiveCode.
  ///
  /// In en, this message translates to:
  /// **'Check the photo is your door, then give {name} the code. The timer starts only when they enter it.'**
  String uiCheckPhotoGiveCode(String name);

  /// No description provided for @uiFrontDoorAt.
  ///
  /// In en, this message translates to:
  /// **'Front door · {time}'**
  String uiFrontDoorAt(String time);

  /// No description provided for @uiShowNewStartCode.
  ///
  /// In en, this message translates to:
  /// **'Show a new start code'**
  String get uiShowNewStartCode;

  /// No description provided for @uiGetStartCode.
  ///
  /// In en, this message translates to:
  /// **'Get start code'**
  String get uiGetStartCode;

  /// No description provided for @uiStartsTimerWhenWork.
  ///
  /// In en, this message translates to:
  /// **'{name} starts the timer when work begins.'**
  String uiStartsTimerWhenWork(String name);

  /// No description provided for @uiTimerStoppedGiveCode.
  ///
  /// In en, this message translates to:
  /// **'The timer has stopped. When you are happy, give {name} the code to complete the job — that is when the final charge is made.'**
  String uiTimerStoppedGiveCode(String name);

  /// No description provided for @uiFinishedWorkAt.
  ///
  /// In en, this message translates to:
  /// **'Finished work · {time}'**
  String uiFinishedWorkAt(String time);

  /// No description provided for @uiApproveExtraTime.
  ///
  /// In en, this message translates to:
  /// **'Approve extra time'**
  String get uiApproveExtraTime;

  /// No description provided for @uiApproveAndPay.
  ///
  /// In en, this message translates to:
  /// **'Approve & pay {amount}'**
  String uiApproveAndPay(String amount);

  /// No description provided for @uiTopUpWallet.
  ///
  /// In en, this message translates to:
  /// **'Top up wallet'**
  String get uiTopUpWallet;

  /// No description provided for @uiAddACard.
  ///
  /// In en, this message translates to:
  /// **'Add a card'**
  String get uiAddACard;

  /// No description provided for @uiConfirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get uiConfirmPayment;

  /// No description provided for @uiRetryPayment.
  ///
  /// In en, this message translates to:
  /// **'Retry payment'**
  String get uiRetryPayment;

  /// No description provided for @uiPaidThanks.
  ///
  /// In en, this message translates to:
  /// **'Paid {total}. Thanks for booking with Latache.'**
  String uiPaidThanks(String total);

  /// No description provided for @uiPayInCash.
  ///
  /// In en, this message translates to:
  /// **'Pay {name} {total} in cash.'**
  String uiPayInCash(String name, String total);

  /// No description provided for @uiPaidInCash.
  ///
  /// In en, this message translates to:
  /// **'Paid {total} in cash.'**
  String uiPaidInCash(String total);

  /// No description provided for @uiPaymentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Your payment of {total} is processing.'**
  String uiPaymentProcessing(String total);

  /// No description provided for @uiBankNeedsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your bank needs you to confirm the payment.'**
  String get uiBankNeedsConfirm;

  /// No description provided for @uiPaymentDidNotGoThrough.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through.'**
  String get uiPaymentDidNotGoThrough;

  /// No description provided for @uiPaymentOnHoldDispute.
  ///
  /// In en, this message translates to:
  /// **'Payment is on hold while the dispute is reviewed.'**
  String get uiPaymentOnHoldDispute;

  /// No description provided for @uiReasonStillToPay.
  ///
  /// In en, this message translates to:
  /// **'{reason}. {total} is still to pay.'**
  String uiReasonStillToPay(String reason, String total);

  /// No description provided for @uiWalletDoesNotCover.
  ///
  /// In en, this message translates to:
  /// **'Your wallet does not cover {total}. Top it up to finish paying.'**
  String uiWalletDoesNotCover(String total);

  /// No description provided for @uiNoCardSaved.
  ///
  /// In en, this message translates to:
  /// **'There is no card saved to charge {total} to. Add one to finish paying.'**
  String uiNoCardSaved(String total);

  /// No description provided for @uiRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded.'**
  String get uiRefunded;

  /// No description provided for @uiPartlyRefunded.
  ///
  /// In en, this message translates to:
  /// **'Partly refunded.'**
  String get uiPartlyRefunded;

  /// No description provided for @uiFinalChargePreparing.
  ///
  /// In en, this message translates to:
  /// **'The final charge is being prepared.'**
  String get uiFinalChargePreparing;

  /// No description provided for @uiRequestSentTo.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {name}'**
  String uiRequestSentTo(String name);

  /// No description provided for @uiAcceptedPaymentDueName.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted — payment due'**
  String uiAcceptedPaymentDueName(String name);

  /// No description provided for @uiNameIsWorking.
  ///
  /// In en, this message translates to:
  /// **'{name} is working'**
  String uiNameIsWorking(String name);

  /// No description provided for @uiReadyForApproval.
  ///
  /// In en, this message translates to:
  /// **'Ready for your approval'**
  String get uiReadyForApproval;

  /// No description provided for @uiJobCompleteShort.
  ///
  /// In en, this message translates to:
  /// **'Job complete'**
  String get uiJobCompleteShort;

  /// No description provided for @uiUnderReviewShort.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get uiUnderReviewShort;

  /// No description provided for @uiCallName.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String uiCallName(String name);

  /// No description provided for @uiPaidWord.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get uiPaidWord;

  /// No description provided for @uiActionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get uiActionNeeded;

  /// No description provided for @uiPendingWord.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get uiPendingWord;

  /// No description provided for @uiTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get uiTax;

  /// No description provided for @uiTaxIncluded.
  ///
  /// In en, this message translates to:
  /// **'Tax (included)'**
  String get uiTaxIncluded;

  /// No description provided for @uiTotalCharged.
  ///
  /// In en, this message translates to:
  /// **'Total charged'**
  String get uiTotalCharged;

  /// No description provided for @uiEstimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get uiEstimatedTotal;

  /// No description provided for @uiPaidInCashToTasker.
  ///
  /// In en, this message translates to:
  /// **'Paid in cash to your tasker'**
  String get uiPaidInCashToTasker;

  /// No description provided for @uiChoosePayOnAccept.
  ///
  /// In en, this message translates to:
  /// **'You choose how to pay once the tasker accepts'**
  String get uiChoosePayOnAccept;

  /// No description provided for @uiMinutesWord.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String uiMinutesWord(int count);

  /// No description provided for @uiHoursWord.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String uiHoursWord(int count);

  /// No description provided for @uiOverAuthorisedApproving.
  ///
  /// In en, this message translates to:
  /// **'{extra} over the {authorised} you authorised. Approving charges {charge}.'**
  String uiOverAuthorisedApproving(
    String extra,
    String authorised,
    String charge,
  );

  /// No description provided for @uiOverAuthorised.
  ///
  /// In en, this message translates to:
  /// **'{over} over the time you authorised.'**
  String uiOverAuthorised(String over);

  /// No description provided for @uiOverAuthorisedAbout.
  ///
  /// In en, this message translates to:
  /// **'{over} over the time you authorised — about {cost} more, plus fees and tax.'**
  String uiOverAuthorisedAbout(String over, String cost);

  /// No description provided for @uiNeedsMoreTime.
  ///
  /// In en, this message translates to:
  /// **'{name} needs {duration} more'**
  String uiNeedsMoreTime(String name, String duration);

  /// No description provided for @uiApprovingAddsTime.
  ///
  /// In en, this message translates to:
  /// **'Approving adds the time to what you are billed for at the end.'**
  String get uiApprovingAddsTime;

  /// No description provided for @uiApprovingAboutCost.
  ///
  /// In en, this message translates to:
  /// **'That is about {cost} more, added to your final bill. You are billed for the time actually worked.'**
  String uiApprovingAboutCost(String cost);

  /// No description provided for @uiLetsKeepWorking.
  ///
  /// In en, this message translates to:
  /// **'Lets {name} keep working past the time you booked. Nothing is charged now — you pay only for the time actually worked.'**
  String uiLetsKeepWorking(String name);

  /// No description provided for @uiRatePerHour.
  ///
  /// In en, this message translates to:
  /// **'Rate: {rate}/hr'**
  String uiRatePerHour(String rate);

  /// No description provided for @uiAddMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 minute} other{Add {count} minutes}}'**
  String uiAddMinutes(int count);

  /// No description provided for @uiReasonPlansChanged.
  ///
  /// In en, this message translates to:
  /// **'My plans changed'**
  String get uiReasonPlansChanged;

  /// No description provided for @uiReasonWrongTime.
  ///
  /// In en, this message translates to:
  /// **'I booked the wrong time'**
  String get uiReasonWrongTime;

  /// No description provided for @uiReasonFoundSomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'I found someone else'**
  String get uiReasonFoundSomeoneElse;

  /// No description provided for @uiReasonNoLongerNeeded.
  ///
  /// In en, this message translates to:
  /// **'The job is no longer needed'**
  String get uiReasonNoLongerNeeded;

  /// No description provided for @uiWithdrawThisRequestQ.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this request?'**
  String get uiWithdrawThisRequestQ;

  /// No description provided for @uiCancelThisBookingQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get uiCancelThisBookingQ;

  /// No description provided for @uiToldStraightAway.
  ///
  /// In en, this message translates to:
  /// **'{name} is told straight away, and the slot goes back to their calendar.'**
  String uiToldStraightAway(String name);

  /// No description provided for @uiCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get uiCancelBooking;

  /// No description provided for @uiKeepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get uiKeepRequest;

  /// No description provided for @uiKeepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get uiKeepBooking;

  /// No description provided for @uiCouldNotLoadCalendar.
  ///
  /// In en, this message translates to:
  /// **'Could not load {name}’s calendar'**
  String uiCouldNotLoadCalendar(String name);

  /// No description provided for @uiPickAnotherSlot.
  ///
  /// In en, this message translates to:
  /// **'Pick another open slot. {name} confirms the new time before it is booked.'**
  String uiPickAnotherSlot(String name);

  /// No description provided for @uiStarsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String uiStarsCount(int count);

  /// No description provided for @uiRatingPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get uiRatingPoor;

  /// No description provided for @uiRatingCouldBeBetter.
  ///
  /// In en, this message translates to:
  /// **'Could be better'**
  String get uiRatingCouldBeBetter;

  /// No description provided for @uiRatingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get uiRatingGood;

  /// No description provided for @uiRatingGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get uiRatingGreat;

  /// No description provided for @uiRatingExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get uiRatingExcellent;

  /// No description provided for @uiHowDidNameDo.
  ///
  /// In en, this message translates to:
  /// **'How did {name} do?'**
  String uiHowDidNameDo(String name);

  /// No description provided for @uiSubmitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get uiSubmitReview;

  /// No description provided for @uiUpdateReview.
  ///
  /// In en, this message translates to:
  /// **'Update review'**
  String get uiUpdateReview;

  /// No description provided for @uiStepRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get uiStepRequested;

  /// No description provided for @uiStepAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get uiStepAccepted;

  /// No description provided for @uiStepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get uiStepOnTheWay;

  /// No description provided for @uiStepArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get uiStepArrived;

  /// No description provided for @uiStepWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get uiStepWorking;

  /// No description provided for @uiStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get uiStepDone;

  /// No description provided for @uiPastAuthorised.
  ///
  /// In en, this message translates to:
  /// **'Past the {authorised} you authorised. Extra time needs your approval before it is charged.'**
  String uiPastAuthorised(String authorised);

  /// No description provided for @uiMinutesAuthorised.
  ///
  /// In en, this message translates to:
  /// **'{authorised} authorised'**
  String uiMinutesAuthorised(String authorised);

  /// No description provided for @uiTimerRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get uiTimerRunning;

  /// No description provided for @uiTimerPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get uiTimerPaused;

  /// No description provided for @uiTimerStoppedWord.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get uiTimerStoppedWord;

  /// No description provided for @uiTimerNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get uiTimerNotStarted;

  /// No description provided for @uiCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired'**
  String get uiCodeExpired;

  /// No description provided for @uiReadCodeTo.
  ///
  /// In en, this message translates to:
  /// **'Read this code to {name}'**
  String uiReadCodeTo(String name);

  /// No description provided for @uiExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String uiExpiresIn(String time);

  /// No description provided for @uiConfirmPayInCash.
  ///
  /// In en, this message translates to:
  /// **'Confirm — pay in cash'**
  String get uiConfirmPayInCash;

  /// No description provided for @uiPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get uiPayNow;

  /// No description provided for @uiLatacheWallet.
  ///
  /// In en, this message translates to:
  /// **'Latache Wallet'**
  String get uiLatacheWallet;

  /// No description provided for @uiCashWord.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get uiCashWord;

  /// No description provided for @uiPayTaskerInPerson.
  ///
  /// In en, this message translates to:
  /// **'Pay your tasker in person when the job is done'**
  String get uiPayTaskerInPerson;

  /// No description provided for @uiBookNameAgain.
  ///
  /// In en, this message translates to:
  /// **'Book {name} Again'**
  String uiBookNameAgain(String name);

  /// No description provided for @uiOneJobBooked.
  ///
  /// In en, this message translates to:
  /// **'The one job you have booked with them'**
  String get uiOneJobBooked;

  /// No description provided for @uiEveryJobBooked.
  ///
  /// In en, this message translates to:
  /// **'Every job you have booked with them'**
  String get uiEveryJobBooked;

  /// No description provided for @uiBookATasker.
  ///
  /// In en, this message translates to:
  /// **'book a tasker'**
  String get uiBookATasker;

  /// No description provided for @uiHiredOnceLast.
  ///
  /// In en, this message translates to:
  /// **'Hired once · last on {date}'**
  String uiHiredOnceLast(String date);

  /// No description provided for @uiHiredTimesLast.
  ///
  /// In en, this message translates to:
  /// **'Hired {times} times · last on {date}'**
  String uiHiredTimesLast(int times, String date);

  /// No description provided for @uiEditingBookingHere.
  ///
  /// In en, this message translates to:
  /// **'Editing the {service} booking with {name} will happen here.'**
  String uiEditingBookingHere(String service, String name);

  /// No description provided for @uiTrackName.
  ///
  /// In en, this message translates to:
  /// **'Track {name}'**
  String uiTrackName(String name);

  /// No description provided for @uiTrackingOpensOnAccept.
  ///
  /// In en, this message translates to:
  /// **'Tracking opens once {name} accepts.'**
  String uiTrackingOpensOnAccept(String name);

  /// No description provided for @chatLockedNoBooking.
  ///
  /// In en, this message translates to:
  /// **'You can message {name} while you have an active booking together.'**
  String chatLockedNoBooking(String name);

  /// No description provided for @chatLockedPending.
  ///
  /// In en, this message translates to:
  /// **'Messaging opens once {name} accepts and the booking is confirmed.'**
  String chatLockedPending(String name);

  /// No description provided for @chatLockedEnded.
  ///
  /// In en, this message translates to:
  /// **'This booking has ended. You can message {name} again during your next booking with them.'**
  String chatLockedEnded(String name);

  /// No description provided for @uiChatTrackingOpenOnAccept.
  ///
  /// In en, this message translates to:
  /// **'Messages and tracking open once {name} accepts.'**
  String uiChatTrackingOpenOnAccept(String name);

  /// No description provided for @uiUpcomingTasksPosition.
  ///
  /// In en, this message translates to:
  /// **'Upcoming tasks, {index} of {total}'**
  String uiUpcomingTasksPosition(int index, int total);

  /// No description provided for @uiWithName.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String uiWithName(String name);

  /// No description provided for @uiCompletedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Completed on {date}'**
  String uiCompletedOnDate(String date);

  /// No description provided for @uiRatePerHourShortValue.
  ///
  /// In en, this message translates to:
  /// **'{rate}/hr'**
  String uiRatePerHourShortValue(String rate);

  /// No description provided for @uiMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get uiMute;

  /// No description provided for @uiUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get uiUnmute;

  /// No description provided for @uiCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get uiCameraOn;

  /// No description provided for @uiCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Camera off'**
  String get uiCameraOff;

  /// No description provided for @uiEndCall.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get uiEndCall;

  /// No description provided for @uiNameAccepts.
  ///
  /// In en, this message translates to:
  /// **'{name} accepts'**
  String uiNameAccepts(String name);

  /// No description provided for @uiTrailToday.
  ///
  /// In en, this message translates to:
  /// **'Here’s what’s happening on your trail today'**
  String get uiTrailToday;

  /// No description provided for @uiAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get uiAbout;

  /// No description provided for @uiSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get uiSkills;

  /// No description provided for @uiAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get uiAvailability;

  /// No description provided for @uiRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get uiRatings;

  /// No description provided for @uiEnterSixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'ENTER 6-DIGIT CODE'**
  String get uiEnterSixDigitCode;

  /// No description provided for @uiNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'NEW PASSWORD'**
  String get uiNewPasswordLabel;

  /// No description provided for @uiGroupNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get uiGroupNew;

  /// No description provided for @uiGroupEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get uiGroupEarlier;

  /// No description provided for @uiDurationBooked.
  ///
  /// In en, this message translates to:
  /// **'{duration} booked'**
  String uiDurationBooked(String duration);

  /// No description provided for @uiMinAdded.
  ///
  /// In en, this message translates to:
  /// **'(+{minutes} min added)'**
  String uiMinAdded(int minutes);

  /// No description provided for @errConnectionDropped.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped'**
  String get errConnectionDropped;

  /// No description provided for @errCallsNeedConnection.
  ///
  /// In en, this message translates to:
  /// **'Calls need a live connection. Check your internet and try again.'**
  String get errCallsNeedConnection;

  /// No description provided for @errCallNotStarted.
  ///
  /// In en, this message translates to:
  /// **'The call could not be started.'**
  String get errCallNotStarted;

  /// No description provided for @errAllowCameraMic.
  ///
  /// In en, this message translates to:
  /// **'Allow camera and microphone access for Latache in Settings to make video calls.'**
  String get errAllowCameraMic;

  /// No description provided for @errAllowMic.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access for Latache in Settings to make calls.'**
  String get errAllowMic;

  /// No description provided for @errCallEnded.
  ///
  /// In en, this message translates to:
  /// **'This call has ended.'**
  String get errCallEnded;

  /// No description provided for @errCallNotConnect.
  ///
  /// In en, this message translates to:
  /// **'The call could not connect.'**
  String get errCallNotConnect;

  /// No description provided for @errPhotoNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'A photo could not be uploaded'**
  String get errPhotoNotUploaded;

  /// No description provided for @errCouldNotLoadTimes.
  ///
  /// In en, this message translates to:
  /// **'Could not load available times'**
  String get errCouldNotLoadTimes;

  /// No description provided for @errChooseLocationFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose where you need the tasker first'**
  String get errChooseLocationFirst;

  /// No description provided for @errPickDateTimeFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and a time slot first'**
  String get errPickDateTimeFirst;

  /// No description provided for @errPhotoDidNotUploadRetry.
  ///
  /// In en, this message translates to:
  /// **'A photo did not upload — tap it to retry, or remove it'**
  String get errPhotoDidNotUploadRetry;

  /// No description provided for @errCouldNotPrice.
  ///
  /// In en, this message translates to:
  /// **'We could not price this booking. Please try again.'**
  String get errCouldNotPrice;

  /// No description provided for @errCouldNotRefreshPrice.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh the price'**
  String get errCouldNotRefreshPrice;

  /// No description provided for @errCouldNotSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not send your request'**
  String get errCouldNotSendRequest;

  /// No description provided for @uiSetYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your location'**
  String get uiSetYourLocation;

  /// No description provided for @errCouldNotLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Could not load service categories'**
  String get errCouldNotLoadCategories;

  /// No description provided for @errCouldNotLoadTaskersNearby.
  ///
  /// In en, this message translates to:
  /// **'Could not load taskers near you'**
  String get errCouldNotLoadTaskersNearby;

  /// No description provided for @errCouldNotLoadMoreTaskers.
  ///
  /// In en, this message translates to:
  /// **'Could not load more taskers'**
  String get errCouldNotLoadMoreTaskers;

  /// No description provided for @errCouldNotRefreshSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh your favourite taskers'**
  String get errCouldNotRefreshSaved;

  /// No description provided for @errCouldNotLoadMoreSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not load more favourite taskers'**
  String get errCouldNotLoadMoreSaved;

  /// No description provided for @errCouldNotSaveTasker.
  ///
  /// In en, this message translates to:
  /// **'Could not save this tasker'**
  String get errCouldNotSaveTasker;

  /// No description provided for @errCouldNotRemoveTasker.
  ///
  /// In en, this message translates to:
  /// **'Could not remove this tasker'**
  String get errCouldNotRemoveTasker;

  /// No description provided for @errCouldNotLoadTasker.
  ///
  /// In en, this message translates to:
  /// **'Could not load this tasker'**
  String get errCouldNotLoadTasker;

  /// No description provided for @errCouldNotLoadReviews.
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews'**
  String get errCouldNotLoadReviews;

  /// No description provided for @errAddressSearchNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Address search is not configured in this build'**
  String get errAddressSearchNotConfigured;

  /// No description provided for @errCouldNotSearchAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not search for that address'**
  String get errCouldNotSearchAddress;

  /// No description provided for @errCouldNotOpenAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not open that address'**
  String get errCouldNotOpenAddress;

  /// No description provided for @errCouldNotReadLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not read your current location'**
  String get errCouldNotReadLocation;

  /// No description provided for @errCouldNotLoadMessages.
  ///
  /// In en, this message translates to:
  /// **'Could not load your messages'**
  String get errCouldNotLoadMessages;

  /// No description provided for @errCouldNotLoadMoreMessages.
  ///
  /// In en, this message translates to:
  /// **'Could not load more messages'**
  String get errCouldNotLoadMoreMessages;

  /// No description provided for @errCouldNotLoadConversation.
  ///
  /// In en, this message translates to:
  /// **'Could not load this conversation'**
  String get errCouldNotLoadConversation;

  /// No description provided for @errCouldNotLoadOlderMessages.
  ///
  /// In en, this message translates to:
  /// **'Could not load older messages'**
  String get errCouldNotLoadOlderMessages;

  /// No description provided for @errCouldNotSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not send that message'**
  String get errCouldNotSendMessage;

  /// No description provided for @errCouldNotSendPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Could not send that photo} other{Could not send those photos}}'**
  String errCouldNotSendPhotos(int count);

  /// No description provided for @okResetCodeOnWay.
  ///
  /// In en, this message translates to:
  /// **'If an eligible account exists, a reset code is on its way.'**
  String get okResetCodeOnWay;

  /// No description provided for @okPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset. Please sign in.'**
  String get okPasswordReset;

  /// No description provided for @errNoSession.
  ///
  /// In en, this message translates to:
  /// **'The server did not return a session. Please try again.'**
  String get errNoSession;

  /// No description provided for @okAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully'**
  String get okAccountCreated;

  /// No description provided for @errDisputeNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'This dispute could not be loaded.'**
  String get errDisputeNotLoaded;

  /// No description provided for @errCouldNotSendComment.
  ///
  /// In en, this message translates to:
  /// **'Could not send your comment'**
  String get errCouldNotSendComment;

  /// No description provided for @errCouldNotWithdrawDispute.
  ///
  /// In en, this message translates to:
  /// **'Could not withdraw the dispute'**
  String get errCouldNotWithdrawDispute;

  /// No description provided for @errCouldNotSendAnswer.
  ///
  /// In en, this message translates to:
  /// **'Could not send your answer'**
  String get errCouldNotSendAnswer;

  /// No description provided for @errCouldNotSendAppeal.
  ///
  /// In en, this message translates to:
  /// **'Could not send the appeal'**
  String get errCouldNotSendAppeal;

  /// No description provided for @errCouldNotAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Could not add your photos'**
  String get errCouldNotAddPhotos;

  /// No description provided for @errCouldNotSaveRating.
  ///
  /// In en, this message translates to:
  /// **'Could not save your rating'**
  String get errCouldNotSaveRating;

  /// No description provided for @okThanksForFeedback.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback'**
  String get okThanksForFeedback;

  /// No description provided for @errNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your name cannot be empty'**
  String get errNameEmpty;

  /// No description provided for @errCouldNotSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile'**
  String get errCouldNotSaveProfile;

  /// No description provided for @okProfilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get okProfilePhotoUpdated;

  /// No description provided for @errCouldNotUpdatePhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not update your photo'**
  String get errCouldNotUpdatePhoto;

  /// No description provided for @errCouldNotLoadAddresses.
  ///
  /// In en, this message translates to:
  /// **'Could not load your saved addresses'**
  String get errCouldNotLoadAddresses;

  /// No description provided for @errCouldNotSetDefaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not set that as your default address'**
  String get errCouldNotSetDefaultAddress;

  /// No description provided for @errNoAddressToSave.
  ///
  /// In en, this message translates to:
  /// **'That place has no address to save'**
  String get errNoAddressToSave;

  /// No description provided for @errCouldNotSaveAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not save that address'**
  String get errCouldNotSaveAddress;

  /// No description provided for @errCouldNotRenameAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not rename that address'**
  String get errCouldNotRenameAddress;

  /// No description provided for @errCouldNotRemoveAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not remove that address'**
  String get errCouldNotRemoveAddress;

  /// No description provided for @errCouldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load your notifications'**
  String get errCouldNotLoadNotifications;

  /// No description provided for @errCouldNotLoadMoreNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load more notifications'**
  String get errCouldNotLoadMoreNotifications;

  /// No description provided for @errCouldNotMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Could not mark that as read'**
  String get errCouldNotMarkRead;

  /// No description provided for @errCouldNotMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Could not mark them all as read'**
  String get errCouldNotMarkAllRead;

  /// No description provided for @errCouldNotSignOut.
  ///
  /// In en, this message translates to:
  /// **'Could not sign you out'**
  String get errCouldNotSignOut;

  /// No description provided for @errRequestNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'This request could not be loaded.'**
  String get errRequestNotLoaded;

  /// No description provided for @errMessageNotSent.
  ///
  /// In en, this message translates to:
  /// **'Your message was not sent'**
  String get errMessageNotSent;

  /// No description provided for @errCouldNotCloseRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not close this request'**
  String get errCouldNotCloseRequest;

  /// No description provided for @errCouldNotReopenRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not reopen this request'**
  String get errCouldNotReopenRequest;

  /// No description provided for @errSupportRequestsNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Your support requests could not be loaded.'**
  String get errSupportRequestsNotLoaded;

  /// No description provided for @errCouldNotLoadWallet.
  ///
  /// In en, this message translates to:
  /// **'Could not load your wallet'**
  String get errCouldNotLoadWallet;

  /// No description provided for @errCouldNotLoadTransactions.
  ///
  /// In en, this message translates to:
  /// **'Could not load your transactions'**
  String get errCouldNotLoadTransactions;

  /// No description provided for @errEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount to add'**
  String get errEnterAmount;

  /// No description provided for @errCouldNotAddFunds.
  ///
  /// In en, this message translates to:
  /// **'Could not add funds'**
  String get errCouldNotAddFunds;

  /// No description provided for @errCouldNotChangePrimaryCard.
  ///
  /// In en, this message translates to:
  /// **'Could not change your primary card'**
  String get errCouldNotChangePrimaryCard;

  /// No description provided for @errCouldNotRemoveCard.
  ///
  /// In en, this message translates to:
  /// **'Could not remove that card'**
  String get errCouldNotRemoveCard;

  /// No description provided for @errFillCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Fill in the card details first'**
  String get errFillCardDetails;

  /// No description provided for @errCouldNotSaveCard.
  ///
  /// In en, this message translates to:
  /// **'Could not save that card'**
  String get errCouldNotSaveCard;

  /// No description provided for @errTaskNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'This task could not be loaded.'**
  String get errTaskNotLoaded;

  /// No description provided for @errWalletBalanceTooLow.
  ///
  /// In en, this message translates to:
  /// **'Your wallet balance is too low for this booking. Top up your wallet or choose another way to pay.'**
  String get errWalletBalanceTooLow;

  /// No description provided for @errPaymentNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'The payment could not be completed'**
  String get errPaymentNotCompleted;

  /// No description provided for @errCouldNotCreateStartCode.
  ///
  /// In en, this message translates to:
  /// **'Could not create a start code'**
  String get errCouldNotCreateStartCode;

  /// No description provided for @errCouldNotCreateCompletionCode.
  ///
  /// In en, this message translates to:
  /// **'Could not create a completion code'**
  String get errCouldNotCreateCompletionCode;

  /// No description provided for @errCouldNotApproveTask.
  ///
  /// In en, this message translates to:
  /// **'Could not approve the task'**
  String get errCouldNotApproveTask;

  /// No description provided for @okTaskApproved.
  ///
  /// In en, this message translates to:
  /// **'Task approved — thank you!'**
  String get okTaskApproved;

  /// No description provided for @errCouldNotAddTime.
  ///
  /// In en, this message translates to:
  /// **'Could not add time'**
  String get errCouldNotAddTime;

  /// No description provided for @errCouldNotAnswerRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not answer the request'**
  String get errCouldNotAnswerRequest;

  /// No description provided for @okExtraTimeDeclined.
  ///
  /// In en, this message translates to:
  /// **'Extra time declined'**
  String get okExtraTimeDeclined;

  /// No description provided for @errCouldNotApproveExtraTime.
  ///
  /// In en, this message translates to:
  /// **'Could not approve the extra time'**
  String get errCouldNotApproveExtraTime;

  /// No description provided for @okExtraTimeApproved.
  ///
  /// In en, this message translates to:
  /// **'Extra time approved'**
  String get okExtraTimeApproved;

  /// No description provided for @errPaymentNotRetried.
  ///
  /// In en, this message translates to:
  /// **'The payment could not be retried'**
  String get errPaymentNotRetried;

  /// No description provided for @errCouldNotCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel this booking'**
  String get errCouldNotCancelBooking;

  /// No description provided for @errCouldNotMoveBooking.
  ///
  /// In en, this message translates to:
  /// **'Could not move this booking'**
  String get errCouldNotMoveBooking;

  /// No description provided for @okNewTimeSent.
  ///
  /// In en, this message translates to:
  /// **'New time sent for confirmation'**
  String get okNewTimeSent;

  /// No description provided for @errCouldNotAnswerProposal.
  ///
  /// In en, this message translates to:
  /// **'Could not answer the proposal'**
  String get errCouldNotAnswerProposal;

  /// No description provided for @okNewTimeAccepted.
  ///
  /// In en, this message translates to:
  /// **'New time accepted'**
  String get okNewTimeAccepted;

  /// No description provided for @errCouldNotSaveReview.
  ///
  /// In en, this message translates to:
  /// **'Could not save your review'**
  String get errCouldNotSaveReview;

  /// No description provided for @okThanksForReview.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your review'**
  String get okThanksForReview;

  /// No description provided for @errCouldNotLoadTasks.
  ///
  /// In en, this message translates to:
  /// **'Could not load your tasks'**
  String get errCouldNotLoadTasks;

  /// No description provided for @errCouldNotLoadMoreTasks.
  ///
  /// In en, this message translates to:
  /// **'Could not load more tasks'**
  String get errCouldNotLoadMoreTasks;

  /// No description provided for @errReminderCooldown.
  ///
  /// In en, this message translates to:
  /// **'You already sent a reminder recently. Please try again in a little while.'**
  String get errReminderCooldown;

  /// No description provided for @errCouldNotSendReminder.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reminder'**
  String get errCouldNotSendReminder;

  /// No description provided for @okReminderSentTo.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent to {name}'**
  String okReminderSentTo(String name);

  /// No description provided for @errCouldNotUpdateReview.
  ///
  /// In en, this message translates to:
  /// **'Could not update your review'**
  String get errCouldNotUpdateReview;

  /// No description provided for @errCouldNotVerifyAccount.
  ///
  /// In en, this message translates to:
  /// **'We could not verify your account. Please try again.'**
  String get errCouldNotVerifyAccount;

  /// No description provided for @errCouldNotResendCode.
  ///
  /// In en, this message translates to:
  /// **'We could not send a new code. Please try again.'**
  String get errCouldNotResendCode;

  /// No description provided for @errTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a minute and try again.'**
  String get errTooManyAttempts;

  /// No description provided for @errUnexpectedResponse.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from the server.'**
  String get errUnexpectedResponse;

  /// No description provided for @errResetCodeNotSent.
  ///
  /// In en, this message translates to:
  /// **'We could not send the reset code. Please try again.'**
  String get errResetCodeNotSent;

  /// No description provided for @errPasswordNotReset.
  ///
  /// In en, this message translates to:
  /// **'We could not reset your password. Please try again.'**
  String get errPasswordNotReset;

  /// No description provided for @errTurnOnLocation.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services to use your current location'**
  String get errTurnOnLocation;

  /// No description provided for @errLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied'**
  String get errLocationDenied;

  /// No description provided for @errLocationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for Latache. Enable it in Settings to continue.'**
  String get errLocationBlocked;

  /// No description provided for @errEnterAmountDot.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount to add.'**
  String get errEnterAmountDot;

  /// No description provided for @errGuestSessionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start a guest session.'**
  String get errGuestSessionFailed;

  /// No description provided for @errPaymentNotCompletedDot.
  ///
  /// In en, this message translates to:
  /// **'The payment could not be completed.'**
  String get errPaymentNotCompletedDot;

  /// No description provided for @errCardDeclinedTryAnotherOrAdd.
  ///
  /// In en, this message translates to:
  /// **'Your card was declined. Try another card or add a new one.'**
  String get errCardDeclinedTryAnotherOrAdd;

  /// No description provided for @errCardDeclinedTryAnother.
  ///
  /// In en, this message translates to:
  /// **'Your card was declined. Try another card.'**
  String get errCardDeclinedTryAnother;

  /// No description provided for @errCardNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The card could not be saved.'**
  String get errCardNotSaved;

  /// No description provided for @errBookingNotFound.
  ///
  /// In en, this message translates to:
  /// **'That booking could not be found.'**
  String get errBookingNotFound;

  /// No description provided for @errCouldNotStartAddingCard.
  ///
  /// In en, this message translates to:
  /// **'We could not start adding a card. Please try again.'**
  String get errCouldNotStartAddingCard;

  /// No description provided for @errPickDateTimeToPrice.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and a time before we can price this booking.'**
  String get errPickDateTimeToPrice;

  /// No description provided for @errCouldNotPriceTrySlot.
  ///
  /// In en, this message translates to:
  /// **'We could not price this booking. Please try another slot.'**
  String get errCouldNotPriceTrySlot;

  /// No description provided for @errPickDateTimeToSend.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and a time before sending this request.'**
  String get errPickDateTimeToSend;

  /// No description provided for @errBookingNotCreated.
  ///
  /// In en, this message translates to:
  /// **'The booking was not created. Please try again.'**
  String get errBookingNotCreated;

  /// No description provided for @errCouldNotCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'We could not create your account. Please try again.'**
  String get errCouldNotCreateAccount;

  /// No description provided for @errCouldNotLoadAccount.
  ///
  /// In en, this message translates to:
  /// **'We could not load your account.'**
  String get errCouldNotLoadAccount;

  /// No description provided for @errNothingToSave.
  ///
  /// In en, this message translates to:
  /// **'Nothing to save.'**
  String get errNothingToSave;

  /// No description provided for @errCouldNotSaveProfileDot.
  ///
  /// In en, this message translates to:
  /// **'We could not save your profile.'**
  String get errCouldNotSaveProfileDot;

  /// No description provided for @errCouldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'We could not sign you in. Please try again.'**
  String get errCouldNotSignIn;

  /// No description provided for @errAddressNeedsStreet.
  ///
  /// In en, this message translates to:
  /// **'An address needs a street line.'**
  String get errAddressNeedsStreet;

  /// No description provided for @errWriteSomething.
  ///
  /// In en, this message translates to:
  /// **'Write something to send.'**
  String get errWriteSomething;

  /// No description provided for @errFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'That file is empty.'**
  String get errFileEmpty;

  /// No description provided for @errPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That photo is too large. Try a smaller one.'**
  String get errPhotoTooLarge;

  /// No description provided for @errFileTypeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'That kind of file is not supported. Try a JPG or PNG.'**
  String get errFileTypeUnsupported;

  /// No description provided for @errPhotoNotUploadedDot.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be uploaded.'**
  String get errPhotoNotUploadedDot;

  /// No description provided for @errSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errSomethingWentWrong;

  /// No description provided for @errSomethingWentWrongTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errSomethingWentWrongTryAgain;

  /// No description provided for @errServerTookTooLong.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond. Please try again.'**
  String get errServerTookTooLong;

  /// No description provided for @errNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network and try again.'**
  String get errNoInternet;

  /// No description provided for @errNoDataFetched.
  ///
  /// In en, this message translates to:
  /// **'No Data Fetched from Server.'**
  String get errNoDataFetched;

  /// No description provided for @errSocketConnecting.
  ///
  /// In en, this message translates to:
  /// **'Error connecting with the server. Please check your connection.'**
  String get errSocketConnecting;

  /// No description provided for @errServerTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too much time to respond'**
  String get errServerTimeout;

  /// No description provided for @uiSignInTo.
  ///
  /// In en, this message translates to:
  /// **'Sign in to {reason}'**
  String uiSignInTo(String reason);

  /// No description provided for @uiRingChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Rings when your tasker calls you'**
  String get uiRingChannelDescription;

  /// No description provided for @uiProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get uiProfilePhoto;

  /// No description provided for @uiTaskersSeeItOnBookings.
  ///
  /// In en, this message translates to:
  /// **'Taskers see it on your bookings and messages.'**
  String get uiTaskersSeeItOnBookings;

  /// No description provided for @uiChooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get uiChooseFromLibrary;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your account safe'**
  String get privacyTitle;

  /// No description provided for @privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change your password and see where you are signed in.'**
  String get privacySubtitle;

  /// No description provided for @privacyPasswordGroup.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get privacyPasswordGroup;

  /// No description provided for @privacyDevicesGroup.
  ///
  /// In en, this message translates to:
  /// **'Where you’re signed in'**
  String get privacyDevicesGroup;

  /// No description provided for @privacyCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get privacyCurrentPassword;

  /// No description provided for @privacyChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get privacyChangePassword;

  /// No description provided for @privacySignedOutNote.
  ///
  /// In en, this message translates to:
  /// **'For your security you will be signed out of every device after changing it.'**
  String get privacySignedOutNote;

  /// No description provided for @privacyUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get privacyUnknownDevice;

  /// No description provided for @privacyLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active {when}'**
  String privacyLastActive(String when);

  /// No description provided for @privacySignOutDevice.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get privacySignOutDevice;

  /// No description provided for @privacySignOutDeviceQ.
  ///
  /// In en, this message translates to:
  /// **'Sign this device out?'**
  String get privacySignOutDeviceQ;

  /// No description provided for @privacySignOutDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'It will need the password to get back in. If this is the device you are using now, you will be signed out here too.'**
  String get privacySignOutDeviceBody;

  /// No description provided for @privacySignOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get privacySignOutAll;

  /// No description provided for @privacySignOutAllQ.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere?'**
  String get privacySignOutAllQ;

  /// No description provided for @privacySignOutAllBody.
  ///
  /// In en, this message translates to:
  /// **'Every device, including this one, will be signed out and will need your password to get back in.'**
  String get privacySignOutAllBody;

  /// No description provided for @okPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Please sign in again.'**
  String get okPasswordChanged;

  /// No description provided for @okDeviceSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Device signed out'**
  String get okDeviceSignedOut;

  /// No description provided for @errCouldNotLoadSessions.
  ///
  /// In en, this message translates to:
  /// **'Could not load your devices'**
  String get errCouldNotLoadSessions;

  /// No description provided for @errCouldNotSignOutDevice.
  ///
  /// In en, this message translates to:
  /// **'Could not sign that device out'**
  String get errCouldNotSignOutDevice;

  /// No description provided for @errCouldNotSignOutAll.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out of all devices'**
  String get errCouldNotSignOutAll;

  /// No description provided for @errCurrentPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'Your current password is not right'**
  String get errCurrentPasswordWrong;

  /// No description provided for @errCouldNotChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Could not change your password'**
  String get errCouldNotChangePassword;

  /// No description provided for @errSamePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from your current one'**
  String get errSamePassword;

  /// No description provided for @rateAppUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Rating opens once Latache is on the store. Thank you for wanting to!'**
  String get rateAppUnavailable;

  /// No description provided for @rateAppCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the store'**
  String get rateAppCouldNotOpen;

  /// No description provided for @paymentHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get paymentHistoryTitle;

  /// No description provided for @paymentHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get paymentHistoryEmpty;

  /// No description provided for @paymentHistoryLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get paymentHistoryLoadMore;

  /// No description provided for @paymentStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get paymentStatusProcessing;

  /// No description provided for @errCouldNotLoadPaymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load your payment history'**
  String get errCouldNotLoadPaymentHistory;

  /// No description provided for @callHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get callHistoryTitle;

  /// No description provided for @callOutgoingVoice.
  ///
  /// In en, this message translates to:
  /// **'Outgoing voice call'**
  String get callOutgoingVoice;

  /// No description provided for @callOutgoingVideo.
  ///
  /// In en, this message translates to:
  /// **'Outgoing video call'**
  String get callOutgoingVideo;

  /// No description provided for @referralTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get referralTitle;

  /// No description provided for @referralRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your code and earn rewards'**
  String get referralRowSubtitle;

  /// No description provided for @referralHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Give a discount, get a reward'**
  String get referralHeroTitle;

  /// No description provided for @referralFriendGets.
  ///
  /// In en, this message translates to:
  /// **'Friends get {percent}% off their first booking.'**
  String referralFriendGets(String percent);

  /// No description provided for @referralYouGet.
  ///
  /// In en, this message translates to:
  /// **'You earn {bonus} once their first paid booking of at least {minimum} is complete.'**
  String referralYouGet(String bonus, String minimum);

  /// No description provided for @referralYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get referralYourCode;

  /// No description provided for @referralCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get referralCopy;

  /// No description provided for @referralCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get referralCopied;

  /// No description provided for @referralShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get referralShare;

  /// No description provided for @referralShareText.
  ///
  /// In en, this message translates to:
  /// **'Join me on Latache and get a discount on your first booking. Use my code {code} when you sign up.'**
  String referralShareText(String code);

  /// No description provided for @referralStatInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get referralStatInvited;

  /// No description provided for @referralStatJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get referralStatJoined;

  /// No description provided for @referralStatEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get referralStatEarned;

  /// No description provided for @referralHaveCode.
  ///
  /// In en, this message translates to:
  /// **'Have a friend’s code?'**
  String get referralHaveCode;

  /// No description provided for @referralHaveCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Enter it before your first paid booking to get your discount. You can only use one.'**
  String get referralHaveCodeBody;

  /// No description provided for @referralCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get referralCodeHint;

  /// No description provided for @referralApply.
  ///
  /// In en, this message translates to:
  /// **'Apply code'**
  String get referralApply;

  /// No description provided for @referralInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'You were invited by {name}.'**
  String referralInvitedBy(String name);

  /// No description provided for @referralInvitedByFriend.
  ///
  /// In en, this message translates to:
  /// **'You were invited by a friend.'**
  String get referralInvitedByFriend;

  /// No description provided for @referralInvitesGroup.
  ///
  /// In en, this message translates to:
  /// **'Friends you invited'**
  String get referralInvitesGroup;

  /// No description provided for @referralRewardsGroup.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get referralRewardsGroup;

  /// No description provided for @referralLeaderboardGroup.
  ///
  /// In en, this message translates to:
  /// **'Top inviters'**
  String get referralLeaderboardGroup;

  /// No description provided for @referralNoInvites.
  ///
  /// In en, this message translates to:
  /// **'No one has used your code yet. Share it to get started.'**
  String get referralNoInvites;

  /// No description provided for @referralDisabled.
  ///
  /// In en, this message translates to:
  /// **'The referral program is not running right now. Check back soon.'**
  String get referralDisabled;

  /// No description provided for @referralFriend.
  ///
  /// In en, this message translates to:
  /// **'A friend'**
  String get referralFriend;

  /// No description provided for @referralYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get referralYou;

  /// No description provided for @referralReferralsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 successful invite} other{{count} successful invites}}'**
  String referralReferralsCount(int count);

  /// No description provided for @referralClearsOn.
  ///
  /// In en, this message translates to:
  /// **'Available {date}'**
  String referralClearsOn(String date);

  /// No description provided for @referralStatusClaimed.
  ///
  /// In en, this message translates to:
  /// **'Signed up'**
  String get referralStatusClaimed;

  /// No description provided for @referralStatusQualified.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get referralStatusQualified;

  /// No description provided for @referralStatusRewarded.
  ///
  /// In en, this message translates to:
  /// **'Rewarded'**
  String get referralStatusRewarded;

  /// No description provided for @referralStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get referralStatusExpired;

  /// No description provided for @referralStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get referralStatusRevoked;

  /// No description provided for @referralRewardPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get referralRewardPending;

  /// No description provided for @referralRewardSettled.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get referralRewardSettled;

  /// No description provided for @referralRewardReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get referralRewardReversed;

  /// No description provided for @referralRewardCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get referralRewardCancelled;

  /// No description provided for @referralRewardCredit.
  ///
  /// In en, this message translates to:
  /// **'Referral reward'**
  String get referralRewardCredit;

  /// No description provided for @referralRewardDiscount.
  ///
  /// In en, this message translates to:
  /// **'Referral discount'**
  String get referralRewardDiscount;

  /// No description provided for @errCouldNotLoadReferrals.
  ///
  /// In en, this message translates to:
  /// **'Could not load your referrals'**
  String get errCouldNotLoadReferrals;

  /// No description provided for @errReferralCodeShort.
  ///
  /// In en, this message translates to:
  /// **'That code is too short'**
  String get errReferralCodeShort;

  /// No description provided for @errReferralCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find that code'**
  String get errReferralCodeNotFound;

  /// No description provided for @errCouldNotClaimReferral.
  ///
  /// In en, this message translates to:
  /// **'Could not use that code'**
  String get errCouldNotClaimReferral;

  /// No description provided for @okReferralClaimed.
  ///
  /// In en, this message translates to:
  /// **'Code applied'**
  String get okReferralClaimed;

  /// No description provided for @customTimeAsk.
  ///
  /// In en, this message translates to:
  /// **'Need a different time? Ask for one'**
  String get customTimeAsk;

  /// No description provided for @customTimeCantFind.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find a time that works?'**
  String get customTimeCantFind;

  /// No description provided for @customTimeRequest.
  ///
  /// In en, this message translates to:
  /// **'Request a custom time'**
  String get customTimeRequest;

  /// No description provided for @customTimeRequested.
  ///
  /// In en, this message translates to:
  /// **'{time} requested'**
  String customTimeRequested(String time);

  /// No description provided for @customTimeNeedsAccept.
  ///
  /// In en, this message translates to:
  /// **'This is not on {name}’s calendar, so {name} will need to accept it.'**
  String customTimeNeedsAccept(String name);

  /// No description provided for @customTimeChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get customTimeChange;

  /// No description provided for @errPickFutureTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time that has not passed yet'**
  String get errPickFutureTime;

  /// No description provided for @txStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get txStatusCompleted;

  /// No description provided for @txStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get txStatusPending;

  /// No description provided for @txStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get txStatusFailed;

  /// No description provided for @txKindTopUp.
  ///
  /// In en, this message translates to:
  /// **'Wallet top-up'**
  String get txKindTopUp;

  /// No description provided for @txKindBookingPayment.
  ///
  /// In en, this message translates to:
  /// **'Booking payment'**
  String get txKindBookingPayment;

  /// No description provided for @txKindRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get txKindRefund;

  /// No description provided for @txKindWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get txKindWithdrawal;

  /// No description provided for @txKindTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get txKindTip;

  /// No description provided for @txKindMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get txKindMoneyIn;

  /// No description provided for @txKindMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get txKindMoneyOut;

  /// No description provided for @txKindOther.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get txKindOther;

  /// No description provided for @disputeResFullRefund.
  ///
  /// In en, this message translates to:
  /// **'Full refund'**
  String get disputeResFullRefund;

  /// No description provided for @disputeResPartialRefund.
  ///
  /// In en, this message translates to:
  /// **'Partial refund'**
  String get disputeResPartialRefund;

  /// No description provided for @disputeResNoRefund.
  ///
  /// In en, this message translates to:
  /// **'No refund'**
  String get disputeResNoRefund;

  /// No description provided for @disputeResWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning issued'**
  String get disputeResWarning;

  /// No description provided for @disputeStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get disputeStatusOpen;

  /// No description provided for @disputeStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get disputeStatusUnderReview;

  /// No description provided for @disputeStatusEscalated.
  ///
  /// In en, this message translates to:
  /// **'Escalated'**
  String get disputeStatusEscalated;

  /// No description provided for @disputeStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get disputeStatusResolved;

  /// No description provided for @disputeStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get disputeStatusClosed;

  /// No description provided for @disputeStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get disputeStatusWithdrawn;

  /// No description provided for @supportCatBooking.
  ///
  /// In en, this message translates to:
  /// **'A booking'**
  String get supportCatBooking;

  /// No description provided for @supportCatPayment.
  ///
  /// In en, this message translates to:
  /// **'Payments & wallet'**
  String get supportCatPayment;

  /// No description provided for @supportCatAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get supportCatAccount;

  /// No description provided for @supportCatProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get supportCatProfile;

  /// No description provided for @supportCatTechnical.
  ///
  /// In en, this message translates to:
  /// **'App not working'**
  String get supportCatTechnical;

  /// No description provided for @supportCatOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get supportCatOther;

  /// No description provided for @supportStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get supportStatusOpen;

  /// No description provided for @supportStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Needs your reply'**
  String get supportStatusWaiting;

  /// No description provided for @supportStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get supportStatusInProgress;

  /// No description provided for @supportStatusEscalated.
  ///
  /// In en, this message translates to:
  /// **'Escalated'**
  String get supportStatusEscalated;

  /// No description provided for @supportStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get supportStatusResolved;

  /// No description provided for @supportStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get supportStatusClosed;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get sortNearest;

  /// No description provided for @sortLowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest Price'**
  String get sortLowestPrice;

  /// No description provided for @sortHighestPrice.
  ///
  /// In en, this message translates to:
  /// **'Highest Price'**
  String get sortHighestPrice;

  /// No description provided for @sortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get sortTopRated;

  /// No description provided for @sortMostBooked.
  ///
  /// In en, this message translates to:
  /// **'Most Booked'**
  String get sortMostBooked;

  /// No description provided for @filterEliteOnly.
  ///
  /// In en, this message translates to:
  /// **'Elite Only'**
  String get filterEliteOnly;

  /// No description provided for @uiSavedMethod.
  ///
  /// In en, this message translates to:
  /// **'Saved method'**
  String get uiSavedMethod;

  /// No description provided for @uiDefaultMethod.
  ///
  /// In en, this message translates to:
  /// **'Default method'**
  String get uiDefaultMethod;

  /// No description provided for @uiMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String uiMemberSince(String date);

  /// No description provided for @reminderBadgeAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Confirmation'**
  String get reminderBadgeAwaiting;

  /// No description provided for @reminderBadgeNext.
  ///
  /// In en, this message translates to:
  /// **'Next Task Reminder'**
  String get reminderBadgeNext;

  /// No description provided for @reminderBadgeOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get reminderBadgeOnTheWay;

  /// No description provided for @reminderBadgeArrived.
  ///
  /// In en, this message translates to:
  /// **'Tasker Arrived'**
  String get reminderBadgeArrived;

  /// No description provided for @reminderBadgeReadyForReview.
  ///
  /// In en, this message translates to:
  /// **'Ready for Review'**
  String get reminderBadgeReadyForReview;

  /// No description provided for @reminderBadgeInProgress.
  ///
  /// In en, this message translates to:
  /// **'Task in Progress'**
  String get reminderBadgeInProgress;

  /// No description provided for @reminderOnTheJob.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the job'**
  String reminderOnTheJob(String name);

  /// No description provided for @reminderArrivingSoon.
  ///
  /// In en, this message translates to:
  /// **'{name} is arriving soon!'**
  String reminderArrivingSoon(String name);

  /// No description provided for @reminderComingTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{name} is coming tomorrow'**
  String reminderComingTomorrow(String name);

  /// No description provided for @reminderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{name} is confirmed'**
  String reminderConfirmed(String name);

  /// No description provided for @reminderBodyAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Your {service}request for {when} at {time} has been sent. We\'ll let you know as soon as {name} accepts.'**
  String reminderBodyAwaiting(
    String service,
    String when,
    String time,
    String name,
  );

  /// No description provided for @reminderBodyEnRoute.
  ///
  /// In en, this message translates to:
  /// **'Follow them live on the map for your {service}task at {time}.'**
  String reminderBodyEnRoute(String service, String time);

  /// No description provided for @reminderBodyArrived.
  ///
  /// In en, this message translates to:
  /// **'Open the task to check their arrival and share the start code.'**
  String get reminderBodyArrived;

  /// No description provided for @reminderBodyAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Check the finished {service}task and approve it to complete.'**
  String reminderBodyAwaitingApproval(String service);

  /// No description provided for @reminderBodyInProgress.
  ///
  /// In en, this message translates to:
  /// **'Your {service}task started at {time}.'**
  String reminderBodyInProgress(String service, String time);

  /// No description provided for @reminderBodyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your {service}task is scheduled for {when} at {time}.'**
  String reminderBodyConfirmed(String service, String when, String time);

  /// No description provided for @uiToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get uiToday;

  /// No description provided for @uiTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get uiTomorrow;

  /// No description provided for @callIncomingVideo.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call'**
  String get callIncomingVideo;

  /// No description provided for @callIncomingVoice.
  ///
  /// In en, this message translates to:
  /// **'Incoming voice call'**
  String get callIncomingVoice;

  /// No description provided for @callRinging.
  ///
  /// In en, this message translates to:
  /// **'Ringing…'**
  String get callRinging;

  /// No description provided for @callConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get callConnected;

  /// No description provided for @callConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get callConnecting;

  /// No description provided for @callNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get callNoAnswer;

  /// No description provided for @okCallDeclined.
  ///
  /// In en, this message translates to:
  /// **'Call declined'**
  String get okCallDeclined;

  /// No description provided for @okMissedCall.
  ///
  /// In en, this message translates to:
  /// **'Missed call'**
  String get okMissedCall;

  /// No description provided for @okCallCancelled.
  ///
  /// In en, this message translates to:
  /// **'Call cancelled'**
  String get okCallCancelled;

  /// No description provided for @okCallEnded.
  ///
  /// In en, this message translates to:
  /// **'Call ended'**
  String get okCallEnded;

  /// No description provided for @errCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Call failed'**
  String get errCallFailed;

  /// No description provided for @errCallNeedsBooking.
  ///
  /// In en, this message translates to:
  /// **'You can call {name} once you have a booking with them.'**
  String errCallNeedsBooking(String name);

  /// No description provided for @errCallsUnavailableNow.
  ///
  /// In en, this message translates to:
  /// **'Calls are not available right now.'**
  String get errCallsUnavailableNow;

  /// No description provided for @errCallNeedsAcceptance.
  ///
  /// In en, this message translates to:
  /// **'You can call {name} once they accept the booking.'**
  String errCallNeedsAcceptance(String name);

  /// No description provided for @errCallsOnlyWhileBooked.
  ///
  /// In en, this message translates to:
  /// **'Calls are only available while the job is booked or under way.'**
  String get errCallsOnlyWhileBooked;

  /// No description provided for @errCallsUnavailableForBooking.
  ///
  /// In en, this message translates to:
  /// **'Calls are not available for this booking right now.'**
  String get errCallsUnavailableForBooking;

  /// No description provided for @uiCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get uiCurrentLocation;

  /// No description provided for @okDisputeWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Dispute withdrawn'**
  String get okDisputeWithdrawn;

  /// No description provided for @okResolutionAccepted.
  ///
  /// In en, this message translates to:
  /// **'Resolution accepted'**
  String get okResolutionAccepted;

  /// No description provided for @okResolutionDeclined.
  ///
  /// In en, this message translates to:
  /// **'Resolution declined'**
  String get okResolutionDeclined;

  /// No description provided for @okAppealSent.
  ///
  /// In en, this message translates to:
  /// **'Appeal sent'**
  String get okAppealSent;

  /// No description provided for @okEvidenceAdded.
  ///
  /// In en, this message translates to:
  /// **'Evidence added'**
  String get okEvidenceAdded;

  /// No description provided for @okProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get okProfileUpdated;

  /// No description provided for @okAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get okAllCaughtUp;

  /// No description provided for @okRequestClosed.
  ///
  /// In en, this message translates to:
  /// **'Request closed'**
  String get okRequestClosed;

  /// No description provided for @okRequestReopened.
  ///
  /// In en, this message translates to:
  /// **'Request reopened'**
  String get okRequestReopened;

  /// No description provided for @uiNoCardAdded.
  ///
  /// In en, this message translates to:
  /// **'No card added'**
  String get uiNoCardAdded;

  /// No description provided for @okCardSaved.
  ///
  /// In en, this message translates to:
  /// **'Card saved'**
  String get okCardSaved;

  /// No description provided for @okPaymentComplete.
  ///
  /// In en, this message translates to:
  /// **'Payment complete'**
  String get okPaymentComplete;

  /// No description provided for @okBookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get okBookingCancelled;

  /// No description provided for @okProposalDeclined.
  ///
  /// In en, this message translates to:
  /// **'Proposal declined'**
  String get okProposalDeclined;

  /// No description provided for @okReviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Review updated'**
  String get okReviewUpdated;

  /// No description provided for @uiSignInToBookTasker.
  ///
  /// In en, this message translates to:
  /// **'book a tasker'**
  String get uiSignInToBookTasker;

  /// No description provided for @uiSignInToSaveTaskers.
  ///
  /// In en, this message translates to:
  /// **'save taskers'**
  String get uiSignInToSaveTaskers;

  /// No description provided for @uiAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'and try again.'**
  String get uiAndTryAgain;

  /// No description provided for @uiCouldNotLoadSavedTaskers.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your favourite taskers.\nCheck your connection and try again.'**
  String get uiCouldNotLoadSavedTaskers;

  /// No description provided for @uiAnyPrice.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get uiAnyPrice;

  /// No description provided for @uiWillNoLongerSeeIt.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer see it, and the slot goes back to their calendar.'**
  String uiWillNoLongerSeeIt(String name);

  /// No description provided for @uiPricePerHour.
  ///
  /// In en, this message translates to:
  /// **'Price per hour'**
  String get uiPricePerHour;

  /// No description provided for @uiPickADate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get uiPickADate;

  /// No description provided for @uiChooseADay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get uiChooseADay;

  /// No description provided for @uiYourInbox.
  ///
  /// In en, this message translates to:
  /// **'your inbox'**
  String get uiYourInbox;

  /// No description provided for @uiTheirCalendar.
  ///
  /// In en, this message translates to:
  /// **'their calendar.'**
  String get uiTheirCalendar;

  /// No description provided for @uiAddToWallet.
  ///
  /// In en, this message translates to:
  /// **'Add to wallet'**
  String get uiAddToWallet;

  /// No description provided for @uiIncomingCalls.
  ///
  /// In en, this message translates to:
  /// **'Incoming calls'**
  String get uiIncomingCalls;

  /// No description provided for @uiIncomingCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get uiIncomingCall;

  /// No description provided for @uiSavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 favourite} other{{count} favourites}}'**
  String uiSavedCount(int count);

  /// No description provided for @uiAvailableWord.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get uiAvailableWord;

  /// No description provided for @uiFiltersCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String uiFiltersCount(int count);

  /// No description provided for @manualRowTitle.
  ///
  /// In en, this message translates to:
  /// **'User Guide'**
  String get manualRowTitle;

  /// No description provided for @manualRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How to use Latache, step by step'**
  String get manualRowSubtitle;

  /// No description provided for @manualTitle.
  ///
  /// In en, this message translates to:
  /// **'User Guide'**
  String get manualTitle;

  /// No description provided for @manualSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything you need to book and manage tasks with Latache.'**
  String get manualSubtitle;

  /// No description provided for @manualTipLabel.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get manualTipLabel;

  /// No description provided for @manualHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Still need help?'**
  String get manualHelpTitle;

  /// No description provided for @manualHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Our support team is happy to help with anything this guide does not cover.'**
  String get manualHelpBody;

  /// No description provided for @manualHelpAction.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get manualHelpAction;

  /// No description provided for @manualS1Title.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get manualS1Title;

  /// No description provided for @manualS1Summary.
  ///
  /// In en, this message translates to:
  /// **'Sign up, verify your email and sign in.'**
  String get manualS1Summary;

  /// No description provided for @manualS1Steps.
  ///
  /// In en, this message translates to:
  /// **'Tap Sign Up and enter your name, email, phone number and a password.\nWe email you a 6-digit code. Enter it on the verification screen to confirm your account.\nSign in with your email and password. If you forget the password, tap Forgot Password and follow the code we email you.\nYou can browse taskers as a guest, but you need an account to book, save taskers or send messages.'**
  String get manualS1Steps;

  /// No description provided for @manualS1Tip.
  ///
  /// In en, this message translates to:
  /// **'Cannot find the code? Check your spam folder, or tap Resend Code.'**
  String get manualS1Tip;

  /// No description provided for @manualS2Title.
  ///
  /// In en, this message translates to:
  /// **'Find the right tasker'**
  String get manualS2Title;

  /// No description provided for @manualS2Summary.
  ///
  /// In en, this message translates to:
  /// **'Browse trades, compare taskers and save your favourites.'**
  String get manualS2Summary;

  /// No description provided for @manualS2Steps.
  ///
  /// In en, this message translates to:
  /// **'On the Home tab, pick a trade such as Electrician or Plumbing, or type what you need in the search box.\nThe list shows each tasker\'s rating, distance and hourly price. Sort by Nearest or Top Rated, show Elite taskers only, or open the filter button for price and more.\nTap View Profile to read about the tasker, see their skills, photos of past work and reviews from other customers. Tap a work photo to see it full screen.\nTap the heart to add a tasker to your favourites. Your favourite taskers appear on the Home tab and under Profile, Favourite Taskers.'**
  String get manualS2Steps;

  /// No description provided for @manualS2Tip.
  ///
  /// In en, this message translates to:
  /// **'Elite taskers carry a gold badge for a proven track record on Latache.'**
  String get manualS2Tip;

  /// No description provided for @manualS3Title.
  ///
  /// In en, this message translates to:
  /// **'Set your location'**
  String get manualS3Title;

  /// No description provided for @manualS3Summary.
  ///
  /// In en, this message translates to:
  /// **'Taskers near you are shown first.'**
  String get manualS3Summary;

  /// No description provided for @manualS3Steps.
  ///
  /// In en, this message translates to:
  /// **'Latache uses your service location to show taskers near you and to tell the tasker where to go. Every booking goes to it.\nTo book at another address, add it under Profile, Saved Addresses. A new address becomes your service location.\nManage your addresses there too.'**
  String get manualS3Steps;

  /// No description provided for @manualS3Tip.
  ///
  /// In en, this message translates to:
  /// **'Check the address before you send a request: the tasker travels to exactly this place.'**
  String get manualS3Tip;

  /// No description provided for @manualS4Title.
  ///
  /// In en, this message translates to:
  /// **'Book a task'**
  String get manualS4Title;

  /// No description provided for @manualS4Summary.
  ///
  /// In en, this message translates to:
  /// **'A few short steps from choosing a time to sending your request.'**
  String get manualS4Summary;

  /// No description provided for @manualS4Steps.
  ///
  /// In en, this message translates to:
  /// **'Tap Book Now on a tasker you like.\nSelect Date and Time: pick a date and tap one of the tasker\'s time slots. If no slot suits you, tap Need a different time? and ask for your own. The tasker has to agree to it.\nTask Details: describe the job and add up to 5 photos. Both are optional, but they help the tasker prepare.\nCost Estimate: review your booking summary and the price breakdown, then tap Send Request.\nNothing is charged when you send the request.'**
  String get manualS4Steps;

  /// No description provided for @manualS5Title.
  ///
  /// In en, this message translates to:
  /// **'After you send a request'**
  String get manualS5Title;

  /// No description provided for @manualS5Summary.
  ///
  /// In en, this message translates to:
  /// **'The tasker accepts, then you pay to confirm.'**
  String get manualS5Summary;

  /// No description provided for @manualS5Steps.
  ///
  /// In en, this message translates to:
  /// **'Your request goes to the tasker, and the Request Sent screen shows where it stands. While you wait you can message the tasker or withdraw the request.\nWhen the tasker accepts, you get a notification and the booking moves to Payment Due.\nChoose how to pay: your Latache wallet, a saved card, or cash to the tasker in person. Paying confirms the booking.\nIf you do not pay in time, the booking is cancelled and you are not charged.'**
  String get manualS5Steps;

  /// No description provided for @manualS5Tip.
  ///
  /// In en, this message translates to:
  /// **'Keep notifications on so you know the moment a tasker replies.'**
  String get manualS5Tip;

  /// No description provided for @manualS6Title.
  ///
  /// In en, this message translates to:
  /// **'On the day of the job'**
  String get manualS6Title;

  /// No description provided for @manualS6Summary.
  ///
  /// In en, this message translates to:
  /// **'Follow your tasker, start the timer and approve the work.'**
  String get manualS6Summary;

  /// No description provided for @manualS6Steps.
  ///
  /// In en, this message translates to:
  /// **'Open the task from the Tasks tab to see its live status, including when the tasker is on the way and when they have arrived.\nOn arrival the tasker photographs your front door. Check the photo, then create the start code and give it to them. The timer starts only when they enter it.\nNeed more time? Tap Add Time. If the job runs past what you authorised, you approve the extra time before it is charged.\nWhen the work is done the timer stops. Check the result, approve it and give the tasker the completion code. The final charge is made at that point.'**
  String get manualS6Steps;

  /// No description provided for @manualS6Tip.
  ///
  /// In en, this message translates to:
  /// **'Only share a code when you are happy: the codes start and end the paid time.'**
  String get manualS6Tip;

  /// No description provided for @manualS7Title.
  ///
  /// In en, this message translates to:
  /// **'Payments and wallet'**
  String get manualS7Title;

  /// No description provided for @manualS7Summary.
  ///
  /// In en, this message translates to:
  /// **'Pay with your wallet, a card or cash.'**
  String get manualS7Summary;

  /// No description provided for @manualS7Steps.
  ///
  /// In en, this message translates to:
  /// **'The Wallet tab shows your balance, the money in and out this month and your recent transactions.\nTap Add Funds, enter an amount and pay by card to top up your wallet.\nSave cards under Payment Methods. Your primary card is offered first.\nEvery payment and refund is listed in Payment History, with its status and amount.\nPrices and balances are shown in the local currency.'**
  String get manualS7Steps;

  /// No description provided for @manualS7Tip.
  ///
  /// In en, this message translates to:
  /// **'Paying from the wallet is the quickest way to confirm a booking.'**
  String get manualS7Tip;

  /// No description provided for @manualS8Title.
  ///
  /// In en, this message translates to:
  /// **'Manage your tasks'**
  String get manualS8Title;

  /// No description provided for @manualS8Summary.
  ///
  /// In en, this message translates to:
  /// **'Everything about your bookings, in one tab.'**
  String get manualS8Summary;

  /// No description provided for @manualS8Steps.
  ///
  /// In en, this message translates to:
  /// **'The Tasks tab opens with your figures: active bookings, the ratings you have given and your completion rate.\nYour next task appears as a card, and you can swipe through several. From it you can message the tasker, track the task or send a reminder.\nUse Booked Tasks, History and Reviews to switch between upcoming jobs, past jobs and the reviews you have written.\nOpen any task to see its details, ask for a new time with Reschedule, or cancel it.'**
  String get manualS8Steps;

  /// No description provided for @manualS8Tip.
  ///
  /// In en, this message translates to:
  /// **'A reminder can be sent to the tasker once every 15 minutes.'**
  String get manualS8Tip;

  /// No description provided for @manualS9Title.
  ///
  /// In en, this message translates to:
  /// **'Messages and calls'**
  String get manualS9Title;

  /// No description provided for @manualS9Summary.
  ///
  /// In en, this message translates to:
  /// **'Talk to your tasker before, during and after the job.'**
  String get manualS9Summary;

  /// No description provided for @manualS9Steps.
  ///
  /// In en, this message translates to:
  /// **'The Messages tab lists your conversations. A number shows how many messages you have not read yet.\nIn a chat you can send text and photos. You can see when the tasker is online or was last seen, and when they are typing.\nTap the phone icon in a chat to call the tasker inside the app.\nCalls made for a booking are listed on its task screen under Call History.'**
  String get manualS9Steps;

  /// No description provided for @manualS9Tip.
  ///
  /// In en, this message translates to:
  /// **'Your booking details are sent to the chat automatically when you send a request.'**
  String get manualS9Tip;

  /// No description provided for @manualS10Title.
  ///
  /// In en, this message translates to:
  /// **'Rate and review'**
  String get manualS10Title;

  /// No description provided for @manualS10Summary.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps other customers choose.'**
  String get manualS10Summary;

  /// No description provided for @manualS10Steps.
  ///
  /// In en, this message translates to:
  /// **'When a job is complete, rate your tasker from one to five stars and write a comment.\nYou can edit a review from Tasks, Reviews, for as long as editing is allowed.\nThe ratings on a tasker\'s profile come from real customers. Your own rating and review count are on your Profile.'**
  String get manualS10Steps;

  /// No description provided for @manualS10Tip.
  ///
  /// In en, this message translates to:
  /// **'Specific comments, such as what went well, help the most.'**
  String get manualS10Tip;

  /// No description provided for @manualS11Title.
  ///
  /// In en, this message translates to:
  /// **'If something goes wrong'**
  String get manualS11Title;

  /// No description provided for @manualS11Summary.
  ///
  /// In en, this message translates to:
  /// **'Report a problem and get help.'**
  String get manualS11Summary;

  /// No description provided for @manualS11Steps.
  ///
  /// In en, this message translates to:
  /// **'On a task, tap Report a Problem, describe what happened and attach photos. Support reviews it, and the payment for that booking is held while they do.\nYou can withdraw a dispute at any time. The hold on the payment is then released.\nFor anything else, go to Profile, Help and Support to start a request and follow the replies.\nRefunds are listed in Payment History.'**
  String get manualS11Steps;

  /// No description provided for @manualS11Tip.
  ///
  /// In en, this message translates to:
  /// **'Add photos and details early: it helps support decide faster.'**
  String get manualS11Tip;

  /// No description provided for @manualS12Title.
  ///
  /// In en, this message translates to:
  /// **'Your profile and settings'**
  String get manualS12Title;

  /// No description provided for @manualS12Summary.
  ///
  /// In en, this message translates to:
  /// **'Make Latache work your way.'**
  String get manualS12Summary;

  /// No description provided for @manualS12Steps.
  ///
  /// In en, this message translates to:
  /// **'Personal Information: change your name, phone number and photo.\nSaved Addresses and Favourite Taskers: keep the places and people you use most.\nLanguage: choose English, Arabic (Al-Fuṣḥā), Moroccan Darija, French or Spanish. Notifications and emails follow your choice too.\nPrivacy and Security: change your password, see the devices that are signed in and sign out of one or all of them.\nInvite Friends: share your referral code and earn rewards when friends join.\nRate the App and Log Out are at the bottom of the Profile tab.'**
  String get manualS12Steps;

  /// No description provided for @manualS12Tip.
  ///
  /// In en, this message translates to:
  /// **'After changing your password you are signed out on every device.'**
  String get manualS12Tip;

  /// No description provided for @manualS13Title.
  ///
  /// In en, this message translates to:
  /// **'Quick answers'**
  String get manualS13Title;

  /// No description provided for @manualS13Summary.
  ///
  /// In en, this message translates to:
  /// **'The questions customers ask most.'**
  String get manualS13Summary;

  /// No description provided for @manualS13Steps.
  ///
  /// In en, this message translates to:
  /// **'Am I charged when I send a request? || No. You only pay after the tasker accepts, and you choose how.\nWhat if the tasker does not reply? || Message them from the Request Sent screen, send a reminder from the Tasks tab, or withdraw the request and book someone else.\nCan I change the time? || Yes. Open the task and tap Reschedule to ask for a new time.\nHow do I add money to my wallet? || Wallet tab, Add Funds, then enter an amount and pay by card.\nWhere do I find my past jobs? || Tasks tab, History.\nHow do I change the app language? || Profile, Language.'**
  String get manualS13Steps;

  /// No description provided for @manualS13Tip.
  ///
  /// In en, this message translates to:
  /// **'Still stuck? Contact support from Profile, Help and Support.'**
  String get manualS13Tip;

  /// No description provided for @uiMapAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String uiMapAway(String distance);

  /// No description provided for @uiMapAtAddress.
  ///
  /// In en, this message translates to:
  /// **'At your address'**
  String get uiMapAtAddress;

  /// No description provided for @uiMapRecenter.
  ///
  /// In en, this message translates to:
  /// **'Show both locations'**
  String get uiMapRecenter;

  /// No description provided for @uiMapExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand map'**
  String get uiMapExpand;

  /// No description provided for @uiMapMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize map'**
  String get uiMapMinimize;

  /// No description provided for @pwdStrengthTitle.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get pwdStrengthTitle;

  /// No description provided for @pwdStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get pwdStrengthWeak;

  /// No description provided for @pwdStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get pwdStrengthMedium;

  /// No description provided for @pwdStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get pwdStrengthStrong;

  /// No description provided for @pwdRuleLength.
  ///
  /// In en, this message translates to:
  /// **'8 Chars'**
  String get pwdRuleLength;

  /// No description provided for @pwdRuleLetter.
  ///
  /// In en, this message translates to:
  /// **'Aa'**
  String get pwdRuleLetter;

  /// No description provided for @pwdRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'123'**
  String get pwdRuleNumber;

  /// No description provided for @pwdRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'@#\$'**
  String get pwdRuleSpecial;

  /// No description provided for @valPasswordRules.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with a letter, a number and a special character.'**
  String get valPasswordRules;

  /// No description provided for @supportLiveChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Live chat'**
  String get supportLiveChatTitle;

  /// No description provided for @supportLiveChatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to our support team in real time'**
  String get supportLiveChatSubtitle;

  /// No description provided for @supportLiveChatStart.
  ///
  /// In en, this message translates to:
  /// **'Start chat'**
  String get supportLiveChatStart;

  /// No description provided for @supportLiveChatContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue chat'**
  String get supportLiveChatContinue;

  /// No description provided for @supportLiveChatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live chat is not available right now. Send us a request instead.'**
  String get supportLiveChatUnavailable;

  /// No description provided for @supportLiveChatPrompt.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get supportLiveChatPrompt;

  /// No description provided for @supportLiveChatHint.
  ///
  /// In en, this message translates to:
  /// **'Write your first message…'**
  String get supportLiveChatHint;

  /// No description provided for @supportLiveChatSubject.
  ///
  /// In en, this message translates to:
  /// **'Live chat'**
  String get supportLiveChatSubject;

  /// No description provided for @supportAgentTyping.
  ///
  /// In en, this message translates to:
  /// **'Support is typing…'**
  String get supportAgentTyping;

  /// No description provided for @errLiveChatNotStarted.
  ///
  /// In en, this message translates to:
  /// **'We could not start the chat. Please try again.'**
  String get errLiveChatNotStarted;

  /// No description provided for @disputeReportedOn.
  ///
  /// In en, this message translates to:
  /// **'Reported {date}'**
  String disputeReportedOn(String date);

  /// No description provided for @disputeDecidedOn.
  ///
  /// In en, this message translates to:
  /// **'Decided on {date}'**
  String disputeDecidedOn(String date);

  /// No description provided for @disputeEvidenceDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String disputeEvidenceDue(String date);

  /// No description provided for @disputeRefundPending.
  ///
  /// In en, this message translates to:
  /// **'Refund in progress'**
  String get disputeRefundPending;

  /// No description provided for @disputeRefundSent.
  ///
  /// In en, this message translates to:
  /// **'Refund sent'**
  String get disputeRefundSent;

  /// No description provided for @disputeRefundFailed.
  ///
  /// In en, this message translates to:
  /// **'The refund did not go through. Support will follow up.'**
  String get disputeRefundFailed;

  /// No description provided for @disputeRefundTransferred.
  ///
  /// In en, this message translates to:
  /// **'Refund paid by transfer'**
  String get disputeRefundTransferred;

  /// No description provided for @disputeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get disputeFilterAll;

  /// No description provided for @disputeFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get disputeFilterActive;

  /// No description provided for @disputeFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get disputeFilterClosed;

  /// No description provided for @disputeNoneActive.
  ///
  /// In en, this message translates to:
  /// **'No active disputes.'**
  String get disputeNoneActive;

  /// No description provided for @disputeNoneClosed.
  ///
  /// In en, this message translates to:
  /// **'No closed disputes yet.'**
  String get disputeNoneClosed;

  /// No description provided for @disputeRatingCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us more (optional)'**
  String get disputeRatingCommentHint;

  /// No description provided for @homeNearbyTaskers.
  ///
  /// In en, this message translates to:
  /// **'Nearby Taskers'**
  String get homeNearbyTaskers;

  /// No description provided for @homeNearbyClosest.
  ///
  /// In en, this message translates to:
  /// **'Closest to you first'**
  String get homeNearbyClosest;

  /// No description provided for @homeNearbyTopRated.
  ///
  /// In en, this message translates to:
  /// **'Highest rated near you'**
  String get homeNearbyTopRated;

  /// No description provided for @homeNearbyElite.
  ///
  /// In en, this message translates to:
  /// **'Elite taskers near you'**
  String get homeNearbyElite;

  /// No description provided for @homeNoNearbyTaskers.
  ///
  /// In en, this message translates to:
  /// **'No taskers near you yet.'**
  String get homeNoNearbyTaskers;

  /// No description provided for @homeNoNearbyElite.
  ///
  /// In en, this message translates to:
  /// **'No Elite taskers near you yet.'**
  String get homeNoNearbyElite;

  /// No description provided for @uiFavouriteTaskerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 favourite tasker} other{{count} favourite taskers}}'**
  String uiFavouriteTaskerCount(int count);

  /// No description provided for @homeDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your booking'**
  String get homeDraftTitle;

  /// No description provided for @homeDraftResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get homeDraftResume;

  /// No description provided for @homeDraftDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get homeDraftDiscard;

  /// No description provided for @homeDraftNoTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get homeDraftNoTime;

  /// No description provided for @locationMapCurrent.
  ///
  /// In en, this message translates to:
  /// **'Your current location'**
  String get locationMapCurrent;

  /// No description provided for @locationMapSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected location'**
  String get locationMapSelected;

  /// No description provided for @locationMapConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get locationMapConfirm;

  /// No description provided for @locationMapRecenter.
  ///
  /// In en, this message translates to:
  /// **'Recenter map'**
  String get locationMapRecenter;

  /// No description provided for @locationMapZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get locationMapZoomIn;

  /// No description provided for @locationMapZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get locationMapZoomOut;

  /// No description provided for @locationMapPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned location'**
  String get locationMapPinned;

  /// No description provided for @locationMapDragHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map to place the pin'**
  String get locationMapDragHint;

  /// No description provided for @locationMapFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding the address…'**
  String get locationMapFinding;

  /// No description provided for @locationMapSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved address'**
  String get locationMapSaved;

  /// No description provided for @uiEditAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get uiEditAddress;

  /// No description provided for @uiAddressLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get uiAddressLocationLabel;

  /// No description provided for @uiChangeOnMap.
  ///
  /// In en, this message translates to:
  /// **'Change on map'**
  String get uiChangeOnMap;

  /// No description provided for @errCouldNotUpdateAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not update the address'**
  String get errCouldNotUpdateAddress;

  /// No description provided for @uiServicesOffered.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get uiServicesOffered;

  /// No description provided for @uiExperienceUnderYear.
  ///
  /// In en, this message translates to:
  /// **'Under 1 yr experience'**
  String get uiExperienceUnderYear;

  /// No description provided for @uiExperienceYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 yr experience} other{{count} yrs experience}}'**
  String uiExperienceYears(int count);

  /// No description provided for @callPillMissedVoice.
  ///
  /// In en, this message translates to:
  /// **'Missed voice call'**
  String get callPillMissedVoice;

  /// No description provided for @callPillMissedVideo.
  ///
  /// In en, this message translates to:
  /// **'Missed video call'**
  String get callPillMissedVideo;

  /// No description provided for @callPillNoAnswerVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice call not answered'**
  String get callPillNoAnswerVoice;

  /// No description provided for @callPillNoAnswerVideo.
  ///
  /// In en, this message translates to:
  /// **'Video call not answered'**
  String get callPillNoAnswerVideo;

  /// No description provided for @callPillCancelledVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice call cancelled'**
  String get callPillCancelledVoice;

  /// No description provided for @callPillCancelledVideo.
  ///
  /// In en, this message translates to:
  /// **'Video call cancelled'**
  String get callPillCancelledVideo;

  /// No description provided for @callPillDeclinedVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice call declined'**
  String get callPillDeclinedVoice;

  /// No description provided for @callPillDeclinedVideo.
  ///
  /// In en, this message translates to:
  /// **'Video call declined'**
  String get callPillDeclinedVideo;

  /// No description provided for @cancelReasonHeading.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get cancelReasonHeading;

  /// No description provided for @cancelReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cancelReasonOther;

  /// No description provided for @cancelReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Write your own reason…'**
  String get cancelReasonHint;

  /// No description provided for @cancelReasonTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please say a little more'**
  String get cancelReasonTooShort;

  /// No description provided for @reqCardTitle.
  ///
  /// In en, this message translates to:
  /// **'New booking request'**
  String get reqCardTitle;

  /// No description provided for @reqCardService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get reqCardService;

  /// No description provided for @reqCardWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get reqCardWhen;

  /// No description provided for @reqCardWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get reqCardWhere;

  /// No description provided for @reqCardEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get reqCardEstimate;

  /// No description provided for @reqCardPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get reqCardPayment;

  /// No description provided for @reqCardFinalPrice.
  ///
  /// In en, this message translates to:
  /// **'The final price is set when the job is done'**
  String get reqCardFinalPrice;

  /// No description provided for @reqCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get reqCardDetails;

  /// No description provided for @reqCardPhotosAttached.
  ///
  /// In en, this message translates to:
  /// **'Photos of the job are attached.'**
  String get reqCardPhotosAttached;

  /// No description provided for @reqCardPhotosOnRequest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo of the job is on the booking request.} other{{count} photos of the job are on the booking request.}}'**
  String reqCardPhotosOnRequest(int count);

  /// No description provided for @errCouldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get errCouldNotOpenLink;

  /// No description provided for @rateThisTasker.
  ///
  /// In en, this message translates to:
  /// **'Rate this tasker'**
  String get rateThisTasker;

  /// No description provided for @rateGiveReview.
  ///
  /// In en, this message translates to:
  /// **'Give a review'**
  String get rateGiveReview;

  /// No description provided for @rateTapEachHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars to rate each one'**
  String get rateTapEachHint;

  /// No description provided for @rateAspectService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get rateAspectService;

  /// No description provided for @rateAspectCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get rateAspectCommunication;

  /// No description provided for @rateAspectBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get rateAspectBehaviour;

  /// No description provided for @rateAspectRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rateAspectRate;

  /// No description provided for @myReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'My reviews'**
  String get myReviewsTitle;

  /// No description provided for @myReviewsRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What taskers said about you, and your reviews'**
  String get myReviewsRowSubtitle;

  /// No description provided for @myReviewsAboutMe.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get myReviewsAboutMe;

  /// No description provided for @myReviewsIWrote.
  ///
  /// In en, this message translates to:
  /// **'I wrote'**
  String get myReviewsIWrote;

  /// No description provided for @myReviewsEmptyAboutMe.
  ///
  /// In en, this message translates to:
  /// **'Reviews from taskers appear here after completed tasks.'**
  String get myReviewsEmptyAboutMe;

  /// No description provided for @myReviewsEmptyWritten.
  ///
  /// In en, this message translates to:
  /// **'Reviews you write about taskers appear here.'**
  String get myReviewsEmptyWritten;

  /// No description provided for @myReviewsNoneWithStars.
  ///
  /// In en, this message translates to:
  /// **'No reviews with {stars} stars. Tap the same row again to see them all.'**
  String myReviewsNoneWithStars(int stars);

  /// No description provided for @myReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String myReviewsCount(int count);

  /// No description provided for @myReviewsYouReviewed.
  ///
  /// In en, this message translates to:
  /// **'You reviewed'**
  String get myReviewsYouReviewed;

  /// No description provided for @myReviewsViewTask.
  ///
  /// In en, this message translates to:
  /// **'View task'**
  String get myReviewsViewTask;

  /// No description provided for @myReviewsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get myReviewsEdit;

  /// No description provided for @myReviewsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get myReviewsDelete;

  /// No description provided for @myReviewsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this review?'**
  String get myReviewsDeleteTitle;

  /// No description provided for @myReviewsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your review will be removed for good.'**
  String get myReviewsDeleteBody;

  /// No description provided for @myReviewsSomeone.
  ///
  /// In en, this message translates to:
  /// **'A tasker'**
  String get myReviewsSomeone;

  /// No description provided for @okReviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Review deleted'**
  String get okReviewDeleted;

  /// No description provided for @errCouldNotDeleteReview.
  ///
  /// In en, this message translates to:
  /// **'Could not delete your review'**
  String get errCouldNotDeleteReview;

  /// No description provided for @myReviewsEditShort.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get myReviewsEditShort;

  /// No description provided for @myReviewsDeleteShort.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get myReviewsDeleteShort;

  /// No description provided for @privacyThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get privacyThisDevice;

  /// No description provided for @activityPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get activityPaymentTitle;

  /// No description provided for @activityPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'Payment successfully recorded'**
  String get activityPaymentNote;

  /// No description provided for @activityCashSelectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash payment chosen'**
  String get activityCashSelectedTitle;

  /// No description provided for @activityCashSelectedNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll pay the tasker on site'**
  String get activityCashSelectedNote;

  /// No description provided for @activityCashReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get activityCashReceivedTitle;

  /// No description provided for @activityCashReceivedNote.
  ///
  /// In en, this message translates to:
  /// **'The tasker confirmed your cash payment'**
  String get activityCashReceivedNote;

  /// No description provided for @activityRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get activityRefundTitle;

  /// No description provided for @activityRefundNote.
  ///
  /// In en, this message translates to:
  /// **'Refund status recorded by the platform'**
  String get activityRefundNote;

  /// No description provided for @activityHeadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasker on the way'**
  String get activityHeadingTitle;

  /// No description provided for @activityHeadingNote.
  ///
  /// In en, this message translates to:
  /// **'Your tasker is heading to you'**
  String get activityHeadingNote;

  /// No description provided for @activityArrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasker arrived'**
  String get activityArrivedTitle;

  /// No description provided for @activityArrivedNote.
  ///
  /// In en, this message translates to:
  /// **'Your tasker has checked in'**
  String get activityArrivedNote;

  /// No description provided for @activityStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Job started'**
  String get activityStartedTitle;

  /// No description provided for @activityStartedNote.
  ///
  /// In en, this message translates to:
  /// **'The work is now in progress'**
  String get activityStartedNote;

  /// No description provided for @activityCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Job completed'**
  String get activityCompletedTitle;

  /// No description provided for @activityCompletedNote.
  ///
  /// In en, this message translates to:
  /// **'The job has been marked complete'**
  String get activityCompletedNote;

  /// No description provided for @activityReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review received'**
  String get activityReviewTitle;

  /// No description provided for @activityReviewNote.
  ///
  /// In en, this message translates to:
  /// **'A rating was left for this job'**
  String get activityReviewNote;

  /// No description provided for @activityDisputeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispute opened'**
  String get activityDisputeTitle;

  /// No description provided for @activityDisputeNote.
  ///
  /// In en, this message translates to:
  /// **'A dispute has been submitted'**
  String get activityDisputeNote;

  /// No description provided for @activityDisputeResolvedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispute resolved'**
  String get activityDisputeResolvedTitle;

  /// No description provided for @activityDisputeResolvedNote.
  ///
  /// In en, this message translates to:
  /// **'The dispute has been closed'**
  String get activityDisputeResolvedNote;

  /// No description provided for @activityInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice ready'**
  String get activityInvoiceTitle;

  /// No description provided for @activityInvoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Your invoice is available'**
  String get activityInvoiceNote;

  /// No description provided for @activityReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt ready'**
  String get activityReceiptTitle;

  /// No description provided for @activityReceiptNote.
  ///
  /// In en, this message translates to:
  /// **'Your payment receipt is available'**
  String get activityReceiptNote;

  /// No description provided for @activityReceiptExplain.
  ///
  /// In en, this message translates to:
  /// **'This is your payment receipt. The final invoice follows once the job is completed.'**
  String get activityReceiptExplain;

  /// No description provided for @activityArrivalProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Arrival photo'**
  String get activityArrivalProofTitle;

  /// No description provided for @activityArrivalProofNote.
  ///
  /// In en, this message translates to:
  /// **'Shared by your tasker when they arrived'**
  String get activityArrivalProofNote;

  /// No description provided for @activityCompletionProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Completion proof'**
  String get activityCompletionProofTitle;

  /// No description provided for @activityCompletionProofNote.
  ///
  /// In en, this message translates to:
  /// **'Shared by your tasker when they finished'**
  String get activityCompletionProofNote;

  /// No description provided for @activityOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking update'**
  String get activityOtherTitle;

  /// No description provided for @activityOtherNote.
  ///
  /// In en, this message translates to:
  /// **'Recorded by Latache'**
  String get activityOtherNote;

  /// No description provided for @activityRefundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund amount'**
  String get activityRefundAmount;

  /// No description provided for @activityRefundedAmount.
  ///
  /// In en, this message translates to:
  /// **'Refunded amount'**
  String get activityRefundedAmount;

  /// No description provided for @activityRefundProcessing.
  ///
  /// In en, this message translates to:
  /// **'Refund processing'**
  String get activityRefundProcessing;

  /// No description provided for @activityRefundCompleted.
  ///
  /// In en, this message translates to:
  /// **'Refund completed'**
  String get activityRefundCompleted;

  /// No description provided for @activityTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get activityTotalPaid;

  /// No description provided for @activityViewPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get activityViewPdf;

  /// No description provided for @activityRateTasker.
  ///
  /// In en, this message translates to:
  /// **'Rate your tasker'**
  String get activityRateTasker;

  /// No description provided for @activityEditRating.
  ///
  /// In en, this message translates to:
  /// **'Edit your rating'**
  String get activityEditRating;

  /// No description provided for @activityRatingSaved.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your rating'**
  String get activityRatingSaved;

  /// No description provided for @activityRatingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your rating. Please try again.'**
  String get activityRatingFailed;

  /// No description provided for @activityRowService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get activityRowService;

  /// No description provided for @activityRowWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get activityRowWhen;

  /// No description provided for @activityRowMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get activityRowMethod;

  /// No description provided for @activityRowServiceAmount.
  ///
  /// In en, this message translates to:
  /// **'Service amount'**
  String get activityRowServiceAmount;

  /// No description provided for @activityRowPlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get activityRowPlatformFee;

  /// No description provided for @activityRowTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get activityRowTotal;

  /// No description provided for @activityRowRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get activityRowRefunded;

  /// No description provided for @activityRowInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get activityRowInvoice;

  /// No description provided for @activityRowReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get activityRowReceipt;

  /// No description provided for @invoiceDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceDocTitle;

  /// No description provided for @invoiceReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get invoiceReceiptTitle;

  /// No description provided for @invoiceOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open this document. Please try again.'**
  String get invoiceOpenFailed;

  /// No description provided for @authReferralAsk.
  ///
  /// In en, this message translates to:
  /// **'Have a referral code?'**
  String get authReferralAsk;

  /// No description provided for @authReferralLabel.
  ///
  /// In en, this message translates to:
  /// **'Referral code (optional)'**
  String get authReferralLabel;

  /// No description provided for @authReferralHint.
  ///
  /// In en, this message translates to:
  /// **'Code from a friend who invited you'**
  String get authReferralHint;

  /// No description provided for @authReferralLength.
  ///
  /// In en, this message translates to:
  /// **'Referral codes have 8 to 20 characters'**
  String get authReferralLength;

  /// No description provided for @authReferralApplied.
  ///
  /// In en, this message translates to:
  /// **'Referral code applied'**
  String get authReferralApplied;

  /// No description provided for @authReferralRejected.
  ///
  /// In en, this message translates to:
  /// **'Your referral code couldn\'t be used'**
  String get authReferralRejected;

  /// No description provided for @taskOvertimeLater.
  ///
  /// In en, this message translates to:
  /// **'If the job needs longer, the tasker keeps working. You\'ll approve any extra time at the end.'**
  String get taskOvertimeLater;

  /// No description provided for @taskOvertimeRunning.
  ///
  /// In en, this message translates to:
  /// **'Running over: +{time}'**
  String taskOvertimeRunning(String time);

  /// No description provided for @taskOvertimeApproveAtEnd.
  ///
  /// In en, this message translates to:
  /// **'You\'ll approve the extra time when the job is finished.'**
  String get taskOvertimeApproveAtEnd;

  /// No description provided for @cancelQuoteLateTitle.
  ///
  /// In en, this message translates to:
  /// **'Late cancellation fee applies'**
  String get cancelQuoteLateTitle;

  /// No description provided for @cancelQuotePaid.
  ///
  /// In en, this message translates to:
  /// **'You paid'**
  String get cancelQuotePaid;

  /// No description provided for @cancelQuoteFee.
  ///
  /// In en, this message translates to:
  /// **'Late cancellation fee'**
  String get cancelQuoteFee;

  /// No description provided for @cancelQuoteRefund.
  ///
  /// In en, this message translates to:
  /// **'You get back'**
  String get cancelQuoteRefund;

  /// No description provided for @cancelQuoteFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation'**
  String get cancelQuoteFreeTitle;

  /// No description provided for @cancelQuoteFreeBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get back the full {amount}.'**
  String cancelQuoteFreeBody(String amount);

  /// No description provided for @cancelQuoteFreeUntil.
  ///
  /// In en, this message translates to:
  /// **'Free to cancel until {when}'**
  String cancelQuoteFreeUntil(String when);

  /// No description provided for @withdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw to bank'**
  String get withdrawTitle;

  /// No description provided for @withdrawAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available to withdraw'**
  String get withdrawAvailable;

  /// No description provided for @withdrawAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get withdrawAmount;

  /// No description provided for @withdrawMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get withdrawMax;

  /// No description provided for @withdrawAmountMin.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1.00'**
  String get withdrawAmountMin;

  /// No description provided for @withdrawAmountTooHigh.
  ///
  /// In en, this message translates to:
  /// **'You can withdraw up to {amount}'**
  String withdrawAmountTooHigh(String amount);

  /// No description provided for @withdrawHolder.
  ///
  /// In en, this message translates to:
  /// **'Account holder name'**
  String get withdrawHolder;

  /// No description provided for @withdrawHolderHint.
  ///
  /// In en, this message translates to:
  /// **'As it appears on your bank account'**
  String get withdrawHolderHint;

  /// No description provided for @withdrawHolderMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the account holder\'s name'**
  String get withdrawHolderMissing;

  /// No description provided for @withdrawIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN or RIB'**
  String get withdrawIban;

  /// No description provided for @withdrawIbanHelp.
  ///
  /// In en, this message translates to:
  /// **'A Moroccan RIB has 24 digits.'**
  String get withdrawIbanHelp;

  /// No description provided for @withdrawIbanInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the IBAN or RIB'**
  String get withdrawIbanInvalid;

  /// No description provided for @withdrawBank.
  ///
  /// In en, this message translates to:
  /// **'Bank name (optional)'**
  String get withdrawBank;

  /// No description provided for @withdrawBankHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Attijariwafa Bank'**
  String get withdrawBankHint;

  /// No description provided for @withdrawReviewNote.
  ///
  /// In en, this message translates to:
  /// **'The amount is set aside straight away. Latache reviews the request, then sends the bank transfer.'**
  String get withdrawReviewNote;

  /// No description provided for @withdrawSubmit.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawal'**
  String get withdrawSubmit;

  /// No description provided for @withdrawSent.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal requested. We\'ll let you know when it\'s sent.'**
  String get withdrawSent;

  /// No description provided for @withdrawUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Withdrawals to a bank aren\'t available yet. Please contact support if you need your balance back.'**
  String get withdrawUnavailable;

  /// No description provided for @withdrawHistory.
  ///
  /// In en, this message translates to:
  /// **'Your withdrawals'**
  String get withdrawHistory;

  /// No description provided for @withdrawNone.
  ///
  /// In en, this message translates to:
  /// **'No withdrawals yet.'**
  String get withdrawNone;

  /// No description provided for @withdrawStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get withdrawStatusPaid;

  /// No description provided for @withdrawStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get withdrawStatusProcessing;

  /// No description provided for @withdrawStatusReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get withdrawStatusReview;

  /// No description provided for @withdrawStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get withdrawStatusRejected;

  /// No description provided for @withdrawStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get withdrawStatusFailed;

  /// No description provided for @withdrawStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get withdrawStatusCancelled;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @invoicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your invoices and receipts will appear here once you\'ve paid for a job.'**
  String get invoicesEmpty;

  /// No description provided for @invoicesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your invoices.'**
  String get invoicesLoadFailed;

  /// No description provided for @invoiceKindInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceKindInvoice;

  /// No description provided for @invoiceKindReceipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get invoiceKindReceipt;

  /// No description provided for @invoiceKindCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note (refund)'**
  String get invoiceKindCreditNote;

  /// No description provided for @invoiceKindLateCancellation.
  ///
  /// In en, this message translates to:
  /// **'Late cancellation'**
  String get invoiceKindLateCancellation;

  /// No description provided for @invoiceKindDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit receipt'**
  String get invoiceKindDeposit;

  /// No description provided for @invoiceVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get invoiceVoided;

  /// No description provided for @walletQuickWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get walletQuickWithdraw;

  /// No description provided for @walletQuickHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get walletQuickHistory;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'ar':
      {
        switch (locale.countryCode) {
          case 'MA':
            return AppLocalizationsArMa();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
