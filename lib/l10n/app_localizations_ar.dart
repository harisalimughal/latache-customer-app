// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get languageName => 'اللغة';

  @override
  String get languageSubtitle => 'لغة التطبيق';

  @override
  String get languagePickerTitle => 'اختر لغتك';

  @override
  String get languagePickerSubtitle =>
      'ستستخدم لاتاش هذه اللغة في التطبيق، وفي الإشعارات ورسائل البريد الإلكتروني التي نرسلها إليك.';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get appearanceSubtitle => 'اختر مظهر لاتاش على هذا الهاتف.';

  @override
  String get appearanceSystem => 'النظام';

  @override
  String get appearanceLight => 'فاتح';

  @override
  String get appearanceDark => 'داكن';

  @override
  String get appearanceFollowsPhone =>
      'يتبع لاتاش الوضع الفاتح أو الداكن في هاتفك.';

  @override
  String get appearanceStays => 'يبقى لاتاش هكذا مهما كان إعداد هاتفك.';

  @override
  String get themeSwitchToDark => 'التبديل إلى الوضع الداكن';

  @override
  String get themeSwitchToLight => 'التبديل إلى الوضع الفاتح';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTasks => 'المهام';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navWallet => 'المحفظة';

  @override
  String get navProfile => 'حسابي';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionApprove => 'موافقة';

  @override
  String get actionDecline => 'رفض';

  @override
  String get actionAccept => 'قبول';

  @override
  String get profileAccount => 'الحساب';

  @override
  String get profilePreferences => 'التفضيلات';

  @override
  String get profileSupport => 'الدعم';

  @override
  String get profilePersonalInformation => 'المعلومات الشخصية';

  @override
  String get profilePersonalInformationSubtitle => 'تحديث بياناتك';

  @override
  String get profileSavedAddresses => 'العناوين المحفوظة';

  @override
  String get profileSavedTaskers => 'المحترفون المفضلون';

  @override
  String get profilePaymentMethods => 'طرق الدفع';

  @override
  String get profilePrivacy => 'الخصوصية والأمان';

  @override
  String get profilePrivacySubtitle => 'كلمة المرور، التحقق بخطوتين';

  @override
  String get profileRateApp => 'قيّم التطبيق';

  @override
  String get profileRateAppSubtitle => 'شاركنا رأيك';

  @override
  String get profileHelp => 'المساعدة والدعم';

  @override
  String get profileHelpSubtitle => 'تواصل مع الدعم، طلباتك ونزاعاتك';

  @override
  String get profileLogOut => 'تسجيل الخروج';

  @override
  String get profileLogOutConfirm => 'هل تريد تسجيل الخروج من لاتاش؟';

  @override
  String get bookingStatusPending => 'قيد الانتظار';

  @override
  String get bookingStatusPaymentDue => 'بانتظار الدفع';

  @override
  String get bookingStatusBooked => 'محجوز';

  @override
  String get bookingStatusOnTheWay => 'في الطريق';

  @override
  String get bookingStatusArrived => 'وصل';

  @override
  String get bookingStatusInProgress => 'قيد التنفيذ';

  @override
  String get bookingStatusAwaitingApproval => 'بانتظار موافقتك';

  @override
  String get bookingStatusCompleted => 'مكتمل';

  @override
  String get bookingStatusCancelled => 'ملغى';

  @override
  String get bookingStatusDisputed => 'قيد المراجعة';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '$count ساعة',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '$count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatService => 'ما الخدمة التي تحتاجها؟';

  @override
  String get homeServiceCategories => 'فئات الخدمات';

  @override
  String get homeFeaturedTaskers => 'محترفون مميزون';

  @override
  String get homeTopRated => 'الأعلى تقييماً بالقرب منك هذا الأسبوع';

  @override
  String get homeViewAll => 'عرض الكل';

  @override
  String get homeFindTasker => 'ابحث عن محترف';

  @override
  String get homePickTrade => 'اختر مهنة لترى من يوجد بالقرب منك';

  @override
  String get homeSavedTaskers => 'المحترفون المفضلون';

  @override
  String get homeYourSavedTaskers => 'المحترفون المفضلون';

  @override
  String get homeNoReviews => 'لا توجد تقييمات بعد — كن أول من يوظّف.';

  @override
  String get homeViewProfile => 'عرض الملف';

  @override
  String get homeBookNow => 'احجز الآن';

  @override
  String get homeBookAgain => 'احجز مرة أخرى';

  @override
  String get homeApplyFilters => 'تطبيق عوامل التصفية';

  @override
  String get homeDistance => 'المسافة';

  @override
  String get homeHourlyRate => 'السعر بالساعة';

  @override
  String get homeExperience => 'الخبرة';

  @override
  String get homeJobsDone => 'المهام المنجزة';

  @override
  String get homeSearchAddress => 'ابحث عن شارع أو منطقة أو مدينة';

  @override
  String get homeAddressHint => 'ابدأ بكتابة عنوان، أو استخدم موقعك الحالي.';

  @override
  String get homeSelectDateTime => 'جدول مهمتك';

  @override
  String get homeDateTime => 'التاريخ والوقت';

  @override
  String get homeDate => 'التاريخ';

  @override
  String get homeTime => 'الوقت';

  @override
  String get homeFlexible => 'مرن';

  @override
  String get homeToday => 'اليوم';

  @override
  String get homePhotosOfJob => 'صور المهمة';

  @override
  String get homeAddPhotos => 'أضف صوراً للمهمة';

  @override
  String get homeRemovePhoto => 'إزالة الصورة';

  @override
  String get homeContinueToPayment => 'متابعة الحجز';

  @override
  String get bookingVenueTitle => 'أين ستتم المهمة؟';

  @override
  String get bookingVenueLabel => 'عنوان المكان';

  @override
  String get bookingVenueHint => 'الشارع، المبنى، الحي';

  @override
  String get bookingVenueNote =>
      'تمت تعبئته من موقع الخدمة. غيّره إذا كانت المهمة في مكان آخر.';

  @override
  String get bookingSuiteLabel => 'الشقة / الجناح';

  @override
  String get bookingSuiteHint => 'شقة 4ب، الطابق 2 (اختياري)';

  @override
  String get errEnterVenueAddress => 'أدخل عنوان مكان المهمة';

  @override
  String get homeCostEstimate => 'مراجعة حجزك';

  @override
  String get homeService => 'الخدمة';

  @override
  String get homeServiceTotal => 'إجمالي الخدمة';

  @override
  String get homePlatformFee => 'رسوم المنصة';

  @override
  String get homeServiceSurcharge => 'رسوم إضافية';

  @override
  String get homeTip => 'إكرامية';

  @override
  String get homeDonation => 'تبرع';

  @override
  String get homeTotalCost => 'التكلفة الإجمالية';

  @override
  String get homeEstimatedTime => 'الوقت المقدّر';

  @override
  String get homeLocation => 'الموقع';

  @override
  String get homeTasker => 'المحترف';

  @override
  String get homeTaskerProfile => 'ملف المحترف';

  @override
  String get homeTaskDetails => 'تفاصيل المهمة';

  @override
  String get homeTrackTask => 'تتبع المهمة';

  @override
  String get homeViewInTasks => 'عرض في المهام';

  @override
  String get homeBackToTasks => 'العودة إلى المهام';

  @override
  String get homeMessageTasker => 'راسل المحترف';

  @override
  String get homeChoosePayment => 'اختر طريقة الدفع';

  @override
  String get homeCash => 'نقداً';

  @override
  String get homeCashSubtitle => 'ادفع للمحترف شخصياً عند انتهاء العمل';

  @override
  String get tasksBooked => 'المهام المحجوزة';

  @override
  String get tasksHistory => 'السجل';

  @override
  String get tasksReviews => 'التقييمات';

  @override
  String get tasksNoBooked => 'ليس لديك مهام محجوزة بعد.';

  @override
  String get tasksNoPast => 'لا توجد مهام سابقة بعد.';

  @override
  String get tasksNoReviews => 'لم تترك أي تقييم بعد.';

  @override
  String get tasksShowMore => 'عرض مزيد من المهام';

  @override
  String get tasksPreviouslyHired => 'تم التعامل معهم سابقاً';

  @override
  String get tasksPreviouslyHiredSubtitle => 'محترفون عملت معهم من قبل';

  @override
  String get tasksTotalBookings => 'الحجوزات النشطة';

  @override
  String get tasksAvgRating => 'تقييماتك';

  @override
  String get profileAvgRating => 'متوسط التقييم';

  @override
  String get tasksCompletionRate => 'نسبة الإنجاز';

  @override
  String get tasksStatActiveHint => 'مفتوحة الآن';

  @override
  String get tasksStatRatingHint => 'متوسط ما منحته للمحترفين';

  @override
  String get tasksStatCompletionHint => 'أُنجزت ولم تُلغَ';

  @override
  String get tasksJobDay => 'يوم المهمة';

  @override
  String get tasksRequested => 'تم الطلب';

  @override
  String get tasksSendReminder => 'إرسال تذكير';

  @override
  String get tasksStartChat => 'ابدأ محادثة';

  @override
  String get tasksEdit => 'تعديل';

  @override
  String get tasksView => 'عرض';

  @override
  String get msgTitle => 'الرسائل';

  @override
  String get msgEmpty => 'لا توجد رسائل بعد — ألقِ التحية.';

  @override
  String get msgSend => 'إرسال';

  @override
  String get msgHint => 'اكتب رسالة';

  @override
  String get msgSendPhotos => 'إرسال صور';

  @override
  String get msgAddMorePhotos => 'أضف المزيد من الصور';

  @override
  String get walletTitle => 'محفظتي';

  @override
  String get walletLatache => 'محفظة لاتاش';

  @override
  String get walletAddFunds => 'إضافة رصيد';

  @override
  String get walletAmount => 'المبلغ';

  @override
  String get walletRecentTransactions => 'آخر المعاملات';

  @override
  String get walletMoneyIn => 'وارد';

  @override
  String get walletMoneyOut => 'صادر';

  @override
  String get walletPaymentMethods => 'طرق الدفع';

  @override
  String get walletAddPaymentMethod => 'إضافة طريقة دفع';

  @override
  String get walletAddCard => 'إضافة بطاقة جديدة';

  @override
  String get walletNoCards => 'لا توجد بطاقات محفوظة بعد.';

  @override
  String get walletNoCardsHint => 'لا توجد بطاقات — أضف واحدة للدفع بشكل أسرع.';

  @override
  String get walletBookingStatus => 'حالة الحجز';

  @override
  String get walletBookingTotal => 'إجمالي الحجز';

  @override
  String get walletPaymentReference => 'مرجع الدفع';

  @override
  String get walletDirection => 'الاتجاه';

  @override
  String get supportTitle => 'المساعدة والدعم';

  @override
  String get supportHowCanWeHelp => 'كيف يمكننا مساعدتك؟';

  @override
  String get supportContact => 'تواصل مع الدعم';

  @override
  String get supportYourRequests => 'طلباتك';

  @override
  String get supportYourDisputes => 'نزاعاتك';

  @override
  String get supportDisputesSubtitle => 'مشاكل أبلغت عنها بخصوص مهمة';

  @override
  String get supportNoRequests => 'لا توجد طلبات دعم بعد.';

  @override
  String get supportSubject => 'الموضوع';

  @override
  String get supportTellUsMore => 'أخبرنا المزيد';

  @override
  String get supportWhatIsItAbout => 'بخصوص ماذا؟';

  @override
  String get supportScreenshots => 'لقطات الشاشة';

  @override
  String get supportSendToSupport => 'إرسال إلى الدعم';

  @override
  String get supportWriteToSupport => 'اكتب إلى الدعم';

  @override
  String get supportCloseRequest => 'إغلاق هذا الطلب؟';

  @override
  String get supportReopen => 'ما زلت بحاجة لمساعدة؟ أعد الفتح';

  @override
  String get supportSendRating => 'إرسال التقييم';

  @override
  String get taskJobDetails => 'تفاصيل المهمة';

  @override
  String get taskPayment => 'الدفع';

  @override
  String get taskRate => 'السعر';

  @override
  String get taskPlatformFee => 'رسوم المنصة';

  @override
  String get taskServiceCharge => 'رسوم الخدمة';

  @override
  String get taskDiscount => 'خصم';

  @override
  String get taskAddTime => 'إضافة وقت';

  @override
  String get taskAddTimeWhenUp => 'يمكنك إضافة وقت بعد انتهاء الوقت المحجوز.';

  @override
  String get uiTaskTimerTag => 'المؤقت';

  @override
  String get uiTaskNotes => 'ملاحظات المهمة';

  @override
  String get uiFileComplaint => 'تقديم شكوى';

  @override
  String get uiElapsedTime => 'الوقت المنقضي';

  @override
  String get uiWorkUnderway => 'العمل جارٍ.';

  @override
  String get uiTimerStoppedLine => 'توقف المؤقت.';

  @override
  String get activeTimerOpen => 'افتح مؤقت المهمة';

  @override
  String get activeTimerRunning => 'المؤقت يعمل';

  @override
  String get activeTimerPaused => 'المؤقت متوقف';

  @override
  String get activeTimerOver => 'تجاوز الوقت المحجوز';

  @override
  String activeTimersCount(int count) {
    return '$count مؤقتات تعمل';
  }

  @override
  String get activeTimersHide => 'إخفاء';

  @override
  String get scheduleMoreDates => 'مزيد من التواريخ';

  @override
  String get scheduleNoSlotsDay => 'لا أوقات';

  @override
  String get customSheetTitle => 'اطلب وقتًا مخصصًا';

  @override
  String customSheetNote(String name) {
    return 'اختر أي يوم ووقت. سيقبله $name أو يرفضه.';
  }

  @override
  String get customSheetDate => 'التاريخ';

  @override
  String get customSheetTime => 'الوقت';

  @override
  String get customSheetConfirm => 'اطلب هذا الوقت';

  @override
  String get uiChooseATime => 'اختر وقتًا';

  @override
  String scheduleSlotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أوقات',
      one: 'وقت واحد',
    );
    return '$_temp0';
  }

  @override
  String get taskAddMoreTime => 'إضافة مزيد من الوقت';

  @override
  String get taskReschedule => 'إعادة الجدولة';

  @override
  String get taskMessageYourTasker => 'راسل العامل الخاص بك';

  @override
  String get taskRequestNewTime => 'طلب وقت جديد';

  @override
  String get taskNewCode => 'رمز جديد';

  @override
  String get taskCopyCode => 'نسخ الرمز';

  @override
  String get taskCodeCopied => 'تم نسخ الرمز';

  @override
  String get taskGetCompletionCode => 'احصل على رمز الإنهاء';

  @override
  String get taskApproveComplete => 'الموافقة والإنهاء';

  @override
  String get taskJobComplete => 'اكتملت المهمة';

  @override
  String get taskUnderReview => 'هذا الحجز قيد المراجعة';

  @override
  String get taskTopUpWallet => 'شحن المحفظة';

  @override
  String get taskTryPaymentAgain => 'حاول الدفع مرة أخرى';

  @override
  String get taskReviewHint => 'ما الذي سار بشكل جيد؟ وما الذي يمكن تحسينه؟';

  @override
  String get authLogin => 'تسجيل الدخول';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authNewPassword => 'كلمة مرور جديدة';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authConfirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get authResetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get authSendResetCode => 'إرسال رمز إعادة التعيين';

  @override
  String get authVerifyContinue => 'تحقق ومتابعة';

  @override
  String get authFirstName => 'الاسم الأول';

  @override
  String get authLastName => 'اسم العائلة';

  @override
  String get authContinueGoogle => 'المتابعة عبر جوجل';

  @override
  String get authContinueApple => 'المتابعة عبر آبل';

  @override
  String get callAccept => 'قبول';

  @override
  String get callDecline => 'رفض';

  @override
  String get callSpeaker => 'مكبر الصوت';

  @override
  String get callFlip => 'تبديل الكاميرا';

  @override
  String get disputeTitle => 'نزاع';

  @override
  String get disputeReportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get disputeWhatWentWrong => 'ما الذي حدث؟';

  @override
  String get disputeTellUs => 'أخبرنا بما حدث';

  @override
  String get disputePhotos => 'الصور';

  @override
  String get disputeAddPhotos => 'إضافة صور';

  @override
  String get disputeAddEvidence => 'إضافة أدلة';

  @override
  String get disputeEvidenceHint => 'صور توضح للدعم ما حدث.';

  @override
  String get disputeSubmitReport => 'إرسال البلاغ';

  @override
  String get disputeWhatYouReported => 'ما أبلغت عنه';

  @override
  String get disputeUpdates => 'التحديثات والتعليقات';

  @override
  String get disputeAddComment => 'أضف تعليقاً';

  @override
  String get disputeNeedsEvidence => 'الدعم بحاجة لمزيد من الأدلة';

  @override
  String get disputeAppeal => 'الطعن في القرار';

  @override
  String get disputeSendAppeal => 'إرسال الطعن';

  @override
  String get profileNotifications => 'الإشعارات';

  @override
  String get profileSaveChanges => 'حفظ التغييرات';

  @override
  String get profileYourName => 'اسمك';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profilePhone => 'الهاتف';

  @override
  String get profileDateOfBirth => 'تاريخ الميلاد';

  @override
  String get profileAccountType => 'نوع الحساب';

  @override
  String get profileTasksDone => 'المهام المنجزة';

  @override
  String get profileAddAddress => 'إضافة عنوان جديد';

  @override
  String get profileNoAddresses => 'لا توجد عناوين محفوظة بعد.';

  @override
  String get profileLogOutQuestion => 'تسجيل الخروج؟';

  @override
  String get profileLogOutBody =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى لحجز محترف.';

  @override
  String get utilsPhoneNumber => 'رقم الهاتف';

  @override
  String get utilsSearchCountry => 'ابحث عن دولة أو رمز';

  @override
  String get utilsTakePhoto => 'التقاط صورة';

  @override
  String get uiBack => 'رجوع';

  @override
  String get uiRetry => 'إعادة المحاولة';

  @override
  String get uiTryAgain => 'حاول مرة أخرى';

  @override
  String get uiChange => 'تغيير';

  @override
  String get serviceChooseTitle => 'اختر موقع الخدمة';

  @override
  String get serviceNoSavedAddresses =>
      'ليس لديك عناوين محفوظة بعد. ابحث أو اختر مكانًا على الخريطة.';

  @override
  String get servicePickOnMap => 'ابحث أو اختر على الخريطة';

  @override
  String get serviceDefaultTag => 'الافتراضي';

  @override
  String get uiRemove => 'إزالة';

  @override
  String get uiUndo => 'تراجع';

  @override
  String get uiKeep => 'احتفاظ';

  @override
  String get uiShowMore => 'عرض المزيد';

  @override
  String get uiStatus => 'الحالة';

  @override
  String get uiType => 'النوع';

  @override
  String get uiVerified => 'موثّق';

  @override
  String get uiFilters => 'عوامل التصفية';

  @override
  String get uiClearFilters => 'مسح عوامل التصفية';

  @override
  String get uiSelectCountry => 'اختر الدولة';

  @override
  String get uiNoInternet =>
      'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى.';

  @override
  String get uiServerSlow => 'استغرق الخادم وقتاً طويلاً للرد. حاول مرة أخرى.';

  @override
  String get uiNoSession => 'لم يُرجع الخادم جلسة. حاول مرة أخرى.';

  @override
  String get uiSignIn => 'تسجيل الدخول';

  @override
  String get uiWelcome => 'مرحباً!';

  @override
  String get uiForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get uiNotAMember => 'لست عضواً؟ ';

  @override
  String get uiRegisterNow => 'سجّل الآن';

  @override
  String get uiAlreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get uiCreateAnAccount => 'إنشاء حساب';

  @override
  String get uiEnterDetails => 'أدخل بياناتك للبدء';

  @override
  String get uiContinueAsGuest => 'المتابعة كضيف';

  @override
  String get uiOrContinueWith => 'أو تابع باستخدام';

  @override
  String get uiKeepBrowsing => 'متابعة التصفح';

  @override
  String get uiStaySignedIn => 'ابقَ مسجلاً';

  @override
  String get uiVerifyAccount => 'تأكيد الحساب';

  @override
  String get uiEnterCode => 'أدخل الرمز المكوّن من 6 أرقام';

  @override
  String get uiResendCode => 'إعادة إرسال الرمز';

  @override
  String get uiUseDifferentEmail => 'استخدام بريد آخر';

  @override
  String get uiBackToLogin => 'العودة لتسجيل الدخول';

  @override
  String get uiAvailableBalance => 'الرصيد المتاح';

  @override
  String get uiCurrentBalance => 'الرصيد الحالي';

  @override
  String get uiAddFunds => 'إضافة رصيد';

  @override
  String get uiTransactions => 'المعاملات';

  @override
  String get uiTransactionDetails => 'تفاصيل المعاملة';

  @override
  String get uiTransactionId => 'رقم المعاملة';

  @override
  String get uiNoTransactions => 'ستظهر معاملاتك هنا.';

  @override
  String get uiThisMonth => 'هذا الشهر';

  @override
  String get uiPaidFor => 'دُفع مقابل';

  @override
  String get uiPayWith => 'الدفع بواسطة';

  @override
  String get uiNewCard => 'بطاقة جديدة';

  @override
  String get uiAddCard => 'إضافة بطاقة';

  @override
  String get uiCreditDebitCard => 'بطاقة ائتمان أو خصم';

  @override
  String get uiCardHolder => 'حامل البطاقة';

  @override
  String get uiSavePaymentMethod => 'حفظ طريقة الدفع';

  @override
  String get uiManagePaymentMethods => 'إدارة طرق الدفع';

  @override
  String get uiRemoveCard => 'إزالة البطاقة؟';

  @override
  String get uiWalletPayHint => 'ادفع حجوزاتك مباشرة من محفظتك';

  @override
  String get uiBookingSummary => 'ملخص الحجز';

  @override
  String get uiCostBreakdown => 'تفصيل التكلفة';

  @override
  String get uiTotalAmount => 'المبلغ الإجمالي';

  @override
  String get uiTaskId => 'رقم المهمة';

  @override
  String get uiPerHour => 'في الساعة';

  @override
  String get uiServiceLocation => 'موقع الخدمة';

  @override
  String get uiCertifications => 'الشهادات';

  @override
  String get uiJobsTogether => 'مهام مشتركة';

  @override
  String get uiShowMoreTaskers => 'عرض المزيد من المحترفين';

  @override
  String get uiNoSavedTaskers => 'لا يوجد محترفون مفضلون بعد';

  @override
  String get uiTrustedPeople => 'الأشخاص الذين تثق بهم، جاهزون للحجز مجدداً';

  @override
  String get uiViewTask => 'عرض المهمة';

  @override
  String get uiAboutToStart => 'على وشك البدء';

  @override
  String get uiApproveFinished => 'الموافقة على العمل المنجز';

  @override
  String get uiTimerStopped => 'توقف المؤقّت. وافق عندما تكون راضياً.';

  @override
  String get uiTimerLoading => 'سيظهر المؤقّت هنا بعد تحميله.';

  @override
  String get uiCheckWorkCode => 'تحقق من العمل، ثم شارك رمز الإنهاء';

  @override
  String get uiNoMessages => 'لا توجد رسائل بعد.';

  @override
  String get uiMessage => 'رسالة';

  @override
  String get uiVoiceCall => 'مكالمة صوتية';

  @override
  String get uiVideoCall => 'مكالمة فيديو';

  @override
  String get uiAvailableToDiscuss => 'متاح لمناقشة أي تفاصيل';

  @override
  String get uiCloseRequest => 'إغلاق الطلب';

  @override
  String get uiProblemSolved => 'تم حل مشكلتي — إغلاق الطلب';

  @override
  String get uiCloseRequestHint =>
      'افعل ذلك بعد حل مشكلتك. يمكنك إعادة فتحه لاحقاً.';

  @override
  String get uiSendScreenshots => 'إرسال لقطات شاشة أو صور';

  @override
  String get uiAddScreenshots => 'إضافة لقطات شاشة أو صور';

  @override
  String get uiUpToFive => 'حتى 5 في المرة.';

  @override
  String get uiNoComments => 'لا توجد تعليقات بعد.';

  @override
  String get uiSendComment => 'إرسال التعليق';

  @override
  String get uiAppealDecision => 'الطعن في القرار';

  @override
  String get uiWhyReview => 'لماذا ينبغي مراجعة القرار؟';

  @override
  String get uiWithdraw => 'سحب';

  @override
  String get uiWithdrawDispute => 'سحب النزاع';

  @override
  String get uiWithdrawDisputeQ => 'سحب هذا النزاع؟';

  @override
  String get uiWithdrawRequest => 'سحب الطلب';

  @override
  String get uiWithdrawRequestQ => 'سحب هذا الطلب؟';

  @override
  String get uiKeepIt => 'الاحتفاظ به';

  @override
  String get uiContactSupportBooking => 'تواصل مع الدعم بخصوص هذا الحجز';

  @override
  String get uiMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get uiWhereHelp => 'أين تحتاج المساعدة؟';

  @override
  String get uiLocationWhy => 'نستخدمه للعثور على أقرب المحترفين إليك';

  @override
  String get uiUseCurrentLocation => 'استخدام موقعي الحالي';

  @override
  String get uiFastestWay => 'أسرع طريقة لرؤية المحترفين بالقرب منك';

  @override
  String get uiJustThisBooking => 'لهذا الحجز فقط';

  @override
  String get uiRenameAddress => 'إعادة تسمية العنوان';

  @override
  String get uiAddNew => '+ إضافة جديد';

  @override
  String get uiLatacheMember => 'عضو لاتاش';

  @override
  String get uiNoSlotsThatDay =>
      'لا يوجد وقت متاح في هذا اليوم — جرّب تاريخاً آخر.';

  @override
  String get uiSavedTaskersHint =>
      'اضغط على القلب لدى محترف يعجبك وسينتظرك هنا، جاهزاً للحجز مجدداً دون بحث.';

  @override
  String get uiNothingHereYet =>
      'لا يوجد شيء لعرضه بعد. اسحب للأسفل للمحاولة مرة أخرى.';

  @override
  String get uiNoTaskersMatch =>
      'لا يوجد محترفون يطابقون هذه المعايير. جرّب توسيع المسافة أو السعر.';

  @override
  String get uiRatingsNote =>
      'تُصفّى التقييمات على النتائج المتاحة في التطبيق، لذا قد يكون العدد أقل من الإجمالي.';

  @override
  String get uiNoConversations =>
      'لا توجد محادثات بعد. راسل محترفاً من ملفه أو من حجز وستظهر هنا.';

  @override
  String get uiResetEmailHint =>
      'أدخل البريد الإلكتروني لحسابك وسنرسل لك رمزاً من 6 أرقام لإعادة التعيين.';

  @override
  String get uiGuestHint =>
      'يمكنك متابعة تصفح الخدمات والمحترفين بدون حساب. أما الحجز والرسائل والمحفظة فتحتاج حساباً.';

  @override
  String get uiDescribeProblem =>
      'صف المشكلة — ما تم الاتفاق عليه، وما حدث فعلاً.';

  @override
  String get uiWithdrawDisputeHint =>
      'سيتوقف الدعم عن النظر فيه، وسيُرفع تعليق الدفع عن الحجز.';

  @override
  String get uiPrivacyPlaceholder =>
      'ستتوفر هنا تغييرات كلمة المرور والتحقق بخطوتين.';

  @override
  String get uiAddressesHint =>
      'نستخدم عناوينك المحفوظة لمساعدة المحترفين في الوصول إليك بسرعة. يمكنك تعيين عنوان افتراضي لحجز أسرع.';

  @override
  String get uiSupportIntro =>
      'راسل دعم لاتاش بخصوص أي شيء — حجز أو دفعة أو حسابك.';

  @override
  String get uiSupportFormIntro =>
      'أخبرنا بالمشكلة وسيرد عليك أحد وكلاء دعم لاتاش هنا. ستصلك إشعار.';

  @override
  String get uiCardsHint =>
      'اضغط على بطاقة لإزالتها، أو اضغط مطوّلاً لجعلها بطاقتك الأساسية عند الدفع.';

  @override
  String get uiPaymentSecurityNote =>
      'تُعالَج معلومات الدفع بأمان. لا نحتفظ ببيانات البطاقة كاملة على خوادمنا حفاظاً على خصوصيتك وأمانك.';

  @override
  String get uiPendingNote =>
      'قيد الانتظار يعني أن الدفع ما زال قيد التأكيد. سيتحدث رصيدك فور تأكيده.';

  @override
  String get uiFailedPaymentNote =>
      'لم تتم هذه العملية ولم يُحوّل أي مبلغ. احتفظ بمرجع الدفع أعلاه إذا تواصلت مع الدعم.';

  @override
  String get uiStripeFormNote =>
      'ستُدخل البطاقة في نموذج Stripe الآمن. لا ترى لاتاش رقم البطاقة إطلاقاً.';

  @override
  String get uiChargedViaStripe =>
      'يُخصم من هذه البطاقة عبر Stripe. قد يطلب منك البنك الموافقة.';

  @override
  String get uiWalletTooLow =>
      'رصيد محفظتك غير كافٍ لهذا الحجز. اشحن محفظتك أو اختر طريقة دفع أخرى.';

  @override
  String get uiNoJobsPullDown =>
      'لا توجد مهام لعرضها — اسحب للأسفل في تبويب المهام للتحديث.';

  @override
  String get uiDurationReviewNote =>
      'استغرق العمل وقتاً أطول مما سمحت به. لن يُخصم شيء حتى توافق على الوقت الإضافي.';

  @override
  String get uiPaidFromWalletNote =>
      'يُدفع من محفظة لاتاش عند قبول المحترف؛ وأي وقت إضافي في النهاية';

  @override
  String get uiChargedToCardNote =>
      'يُخصم من بطاقتك عند قبول المحترف؛ وأي وقت إضافي في النهاية';

  @override
  String get uiAddressSearchOff =>
      'البحث عن العناوين غير مُهيأ في هذه النسخة.\nما زال بإمكانك استخدام موقعك الحالي.';

  @override
  String get uiPerHourShort => '/ساعة';

  @override
  String get uiForgotPasswordLower => 'نسيت كلمة المرور؟';

  @override
  String get uiNoOtherTimes => 'لا توجد أوقات أخرى في ذلك اليوم.';

  @override
  String get uiPayUnsavedCard => 'الدفع ببطاقة غير محفوظة';

  @override
  String get uiKeepAppOpen => 'يرجى إبقاء التطبيق مفتوحاً.';

  @override
  String get uiCouldNotLoadBooking => 'تعذّر تحميل الحجز الذي تم الدفع مقابله.';

  @override
  String get uiAddressSearchOffShort =>
      'البحث عن العناوين غير مُهيأ في هذه النسخة';

  @override
  String get uiAddressLabelHint => 'المنزل، المكتب، بيت أمي…';

  @override
  String get uiJobDescriptionHint =>
      'مثال: صنبور المطبخ يسرّب والخزانة تحت الحوض رطبة. موقف السيارات في الشارع.';

  @override
  String get uiCodeSentTo => 'أدخل الرمز المكوّن من 6 أرقام الذي أرسلناه إلى';

  @override
  String uiMinimumCallout(String duration) {
    return 'يفرض هذا المحترف حداً أدنى للزيارة، لذا يغطي التقدير $duration.';
  }

  @override
  String uiReviewHelps(String name) {
    return 'تقييمك يساعد العملاء الآخرين على الاختيار، ويساعد $name على النمو.';
  }

  @override
  String uiSupportRespondBy(String time) {
    return 'يهدف الدعم للرد بحلول $time.';
  }

  @override
  String uiReportHoldsPayment(String name) {
    return 'يراجع دعم لاتاش كل بلاغ. تُحجز دفعة $name عن هذه المهمة حتى تُحل المسألة.';
  }

  @override
  String uiFollowOnMap(String day) {
    return 'يمكنك متابعته على الخريطة بمجرد انطلاقه يوم $day.';
  }

  @override
  String uiPayOrCash(String name) {
    return 'ادفع التقدير لتأكيد الحجز، أو اختر الدفع نقداً لـ $name شخصياً عند انتهاء العمل. يمكن لـ $name الانطلاق بمجرد التأكيد.';
  }

  @override
  String get valEnterEmail => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get valValidEmail => 'يرجى إدخال عنوان بريد إلكتروني صحيح';

  @override
  String get valEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get valEnterAPassword => 'يرجى إدخال كلمة مرور';

  @override
  String get valPasswordMin8 => 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get valUseAtLeast8 => 'استخدم 8 أحرف على الأقل';

  @override
  String get valIncludeLetterNumberSpecial => 'أضف حرفًا ورقمًا ورمزًا خاصًا';

  @override
  String get valEnterNewPassword => 'يرجى إدخال كلمة مرور جديدة';

  @override
  String get valConfirmPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get valPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get valFullCode => 'يرجى إدخال الرمز المكوّن من 6 أرقام بالكامل';

  @override
  String get valEnterFirstName => 'يرجى إدخال الاسم الأول';

  @override
  String get valEnterLastName => 'يرجى إدخال اسم العائلة';

  @override
  String get valEnterPhone => 'يرجى إدخال رقم هاتفك';

  @override
  String get valPhoneTooShort => 'رقم الهاتف قصير جدًا';

  @override
  String get errInvalidPhoneNumber => 'أدخل رقم هاتف صحيحًا للبلد المحدد.';

  @override
  String get valAcceptTerms => 'يرجى الموافقة على الشروط والأحكام';

  @override
  String get uiTermsAndConditions => 'الشروط والأحكام';

  @override
  String get uiPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get uiIAgreeToThe => 'أوافق على ';

  @override
  String get uiAndHaveReviewedThe => ' وقد راجعت ';

  @override
  String uiWillOpenHere(String what) {
    return 'ستُفتح $what هنا';
  }

  @override
  String get uiNewCodeOnWay => 'رمز جديد في الطريق';

  @override
  String uiResendCodeIn(String timer) {
    return 'إعادة إرسال الرمز بعد $timer';
  }

  @override
  String get uiAccountVerified => 'تم تأكيد الحساب بنجاح';

  @override
  String get uiCouldNotStartBrowsing =>
      'تعذّر بدء التصفّح. يرجى التحقق من اتصالك.';

  @override
  String uiAcceptedPayToConfirm(String name) {
    return 'قَبِل $name — ادفع للتأكيد';
  }

  @override
  String uiAcceptedYourRequest(String name) {
    return 'قَبِل $name طلبك';
  }

  @override
  String get uiRequestWithdrawnToast => 'تم سحب الطلب';

  @override
  String get uiCouldNotWithdrawRequest => 'تعذّر سحب الطلب';

  @override
  String get uiRequestWithdrawn => 'تم سحب الطلب';

  @override
  String get uiRequestSent => 'تم إرسال الطلب';

  @override
  String get uiRequestSentBang => 'تم إرسال الطلب!';

  @override
  String get uiPaymentDue => 'الدفع مستحق';

  @override
  String get uiAcceptedPaymentDue => 'تم القبول — الدفع مستحق';

  @override
  String get uiBookingConfirmedTitle => 'تم تأكيد الحجز';

  @override
  String get uiBookingConfirmedBang => 'تم تأكيد الحجز!';

  @override
  String uiSlotBackToCalendar(String name) {
    return 'عاد الموعد إلى تقويم $name';
  }

  @override
  String uiHasYourRequest(String name) {
    return 'بانتظار قبول $name. لن يُخصم منك أي مبلغ قبل ذلك.';
  }

  @override
  String uiAcceptedChoosePay(String name) {
    return 'قَبِل $name الطلب. اختر طريقة الدفع — بطاقة أو محفظة أو نقدًا — لتأكيد الحجز.';
  }

  @override
  String uiAcceptedTaskBooked(String name) {
    return 'قَبِل $name — مهمتك محجوزة';
  }

  @override
  String uiMessageName(String name) {
    return 'مراسلة $name';
  }

  @override
  String uiBookingDetailsSentToChat(String name) {
    return 'تم إرسال تفاصيل حجزك إلى $name في المحادثة.';
  }

  @override
  String uiNothingMatchesQuery(String query) {
    return 'لا نتائج لـ «$query»';
  }

  @override
  String uiShowingTaskersNear(String place) {
    return 'عرض العاملين القريبين من $place';
  }

  @override
  String get uiSeeYourTasks => 'عرض مهامك';

  @override
  String get uiMessageYourTaskers => 'مراسلة العاملين';

  @override
  String get uiUseYourWallet => 'استخدام محفظتك';

  @override
  String get uiSeeYourProfile => 'عرض ملفك الشخصي';

  @override
  String get uiFindingTaskersNearYou => 'جارٍ البحث عن عاملين قريبين منك…';

  @override
  String get uiNoTaskersInAreaYet => 'لا يوجد عاملون في هذه المنطقة حتى الآن.';

  @override
  String get uiWelcomeToLatache => 'مرحبًا بك في لاتاش';

  @override
  String uiWelcomeBackName(String name) {
    return 'مرحبًا بعودتك، $name';
  }

  @override
  String uiJobsCount(int count) {
    return '$count مهمة';
  }

  @override
  String uiKmAway(String km) {
    return '$km كم';
  }

  @override
  String uiTasksDoneCount(int count) {
    return '$count مهمة منجزة';
  }

  @override
  String uiUpToPhotosPerRequest(int count) {
    return 'حتى $count صورة لكل طلب';
  }

  @override
  String uiShowWhatNeedsDoing(String name, int room) {
    return 'أظهر لـ $name ما يحتاج إلى عمل — حتى $room أخرى.';
  }

  @override
  String get uiWordCamera => 'الكاميرا';

  @override
  String get uiWordPhotos => 'الصور';

  @override
  String get uiChoosePhotos => 'اختر الصور';

  @override
  String uiCouldNotOpenWhat(String what) {
    return 'تعذّر على لاتاش فتح $what. تحقق من الإذن في الإعدادات.';
  }

  @override
  String get uiCouldNotOpenPhotos =>
      'تعذّر على لاتاش فتح صورك. تحقق من الإذن في الإعدادات.';

  @override
  String get uiSwitchToNormalForDay => 'بدّل إلى «عادي» لاختيار يوم آخر.';

  @override
  String uiNoPublishedTimes(String name) {
    return 'لم ينشر $name أي مواعيد بعد.';
  }

  @override
  String get uiPickDateToSeeTimes => 'اختر تاريخًا لعرض المواعيد المتاحة.';

  @override
  String uiTimesShownIn(String zone) {
    return 'المواعيد معروضة بتوقيت $zone';
  }

  @override
  String uiTellWhatJobInvolves(String name) {
    return 'أخبر $name بما تتطلبه المهمة. الصور تساعده على رؤيتها قبل وصوله.';
  }

  @override
  String get uiServiceLocationTitle => 'موقع الخدمة';

  @override
  String get uiTaskDetailsLabel => 'تفاصيل المهمة';

  @override
  String get uiSelectDate => 'التاريخ المتاح';

  @override
  String get uiSelectTime => 'الوقت المتاح';

  @override
  String get uiChooseAnAddress => 'اختر عنوانًا';

  @override
  String get uiPhotoDidNotUpload => 'لم يتم رفع الصورة. أعد المحاولة';

  @override
  String get uiPhotoUploading => 'جارٍ رفع الصورة';

  @override
  String get uiPhotoAdded => 'تمت إضافة الصورة';

  @override
  String get uiRemoveFromSavedTaskers => 'إزالة من المحترفين المفضلين';

  @override
  String get uiSaveTasker => 'حفظ العامل';

  @override
  String get uiRemovedFromSaved => 'تمت الإزالة من المحترفين المفضلين';

  @override
  String uiNameRemovedFromSaved(String name) {
    return 'تمت إزالة $name من المفضلين';
  }

  @override
  String get uiKeepForNextTime => 'من تحتفظ به للمرة القادمة';

  @override
  String get uiBookPeopleYouTrust => 'احجز من تثق بهم مرة أخرى';

  @override
  String get uiSeeAll => 'عرض الكل';

  @override
  String uiSeeAllCount(int total) {
    return 'عرض الكل ($total)';
  }

  @override
  String get uiSendRequest => 'إرسال طلب الحجز';

  @override
  String uiSendRequestWith(String label) {
    return 'إرسال طلب الحجز · $label';
  }

  @override
  String get uiNoPaymentNow => 'لا دفع الآن. ';

  @override
  String uiOnceAcceptsChoosePay(String name) {
    return 'بعد أن يقبل $name، تختار البطاقة أو المحفظة أو النقد وتدفع لتأكيد الحجز.';
  }

  @override
  String get uiYourTaskerLower => 'العامل الخاص بك';

  @override
  String get uiYourTasker => 'العامل الخاص بك';

  @override
  String get uiAnyTimeThatDay => 'أي وقت في ذلك اليوم';

  @override
  String uiFromTime(String time) {
    return 'من $time';
  }

  @override
  String get uiEarliestStart => 'أقرب بداية';

  @override
  String get uiLatestFinish => 'آخر نهاية';

  @override
  String get uiTaskCategory => 'فئة المهمة';

  @override
  String get uiDistanceRadius => 'نطاق المسافة';

  @override
  String get uiAllTaskers => 'كل العاملين';

  @override
  String get uiAvailableTaskers => 'العاملون المتاحون';

  @override
  String get uiMoreFilters => 'مزيد من عوامل التصفية';

  @override
  String get uiOnRequest => 'حسب الطلب';

  @override
  String get uiWorksIn => 'يعمل في';

  @override
  String get uiWorkPhotos => 'صور الأعمال';

  @override
  String uiUpToPhotosPerMessage(int count) {
    return 'حتى $count صورة لكل رسالة';
  }

  @override
  String uiShowTheJob(int room) {
    return 'أظهر المهمة — حتى $room أخرى.';
  }

  @override
  String uiShowNameTheJob(String name, int room) {
    return 'أظهر لـ $name المهمة — حتى $room أخرى.';
  }

  @override
  String get uiOnlineStatus => 'متصل';

  @override
  String uiLastSeen(String time) {
    return 'آخر ظهور $time';
  }

  @override
  String uiNotAvailableYet(String what) {
    return '$what غير متاح بعد';
  }

  @override
  String get uiNotSent => 'لم تُرسل';

  @override
  String get uiNotSentTapRetry => 'لم تُرسل · اضغط لإعادة المحاولة';

  @override
  String get uiTypeAMessage => 'اكتب رسالة…';

  @override
  String get uiAddACaption => 'أضف تعليقًا…';

  @override
  String uiRemovePhotoNumber(int index) {
    return 'إزالة الصورة $index';
  }

  @override
  String get uiBookingChat => 'محادثة الحجز';

  @override
  String get uiConversationOptions => 'خيارات المحادثة';

  @override
  String uiShowWhatWentWrong(int room) {
    return 'أظهر ما حدث من خطأ — حتى $room أخرى.';
  }

  @override
  String get uiProblemNotReported =>
      'تعذّر الإبلاغ عن المشكلة. يرجى المحاولة مرة أخرى.';

  @override
  String uiAtLeastChars(int count) {
    return '$count حرفًا على الأقل';
  }

  @override
  String uiProposedResolution(String type) {
    return 'الحل المقترح: $type';
  }

  @override
  String uiDecisionLabel(String type) {
    return 'القرار: $type';
  }

  @override
  String uiRefundOf(String amount) {
    return 'استرداد بقيمة $amount';
  }

  @override
  String uiPleaseRespondBy(String time) {
    return 'يرجى الرد قبل $time.';
  }

  @override
  String get uiYouAcceptedResolution => 'لقد قبلت هذا الحل.';

  @override
  String get uiYouDeclinedResolution => 'لقد رفضت هذا الحل.';

  @override
  String get uiYourRatingOfHandling => 'تقييمك لطريقة معالجة الأمر';

  @override
  String get uiHowDidWeHandle => 'كيف تعاملنا مع الأمر؟';

  @override
  String get notifCategoryAll => 'الكل';

  @override
  String get notifCategoryPayments => 'المدفوعات';

  @override
  String get notifCategorySystem => 'النظام';

  @override
  String get uiNothingToCatchUp => 'لا جديد حتى الآن.';

  @override
  String uiNothingHereUnder(String category) {
    return 'لا شيء هنا ضمن $category.';
  }

  @override
  String get uiChangeProfilePhoto => 'تغيير صورة الملف الشخصي';

  @override
  String get uiSelectDateOfBirth => 'اختر تاريخ ميلادك';

  @override
  String get uiFullName => 'الاسم الكامل';

  @override
  String get uiEmailAddress => 'البريد الإلكتروني';

  @override
  String get uiEmailCannotChange => 'لا يمكن تغيير البريد الإلكتروني.';

  @override
  String get uiPhoneNumber => 'رقم الهاتف';

  @override
  String get uiBio => 'نبذة عنك';

  @override
  String get uiBioHint => 'اكتب نبذة قصيرة عن نفسك';

  @override
  String get uiYourFavouriteTaskers => 'العاملون المفضلون لديك';

  @override
  String get uiTapHeartToSave => 'اضغط على القلب لحفظ العامل';

  @override
  String get uiStoreReviewPrompt => 'ستُفتح نافذة تقييم المتجر من هنا.';

  @override
  String get uiUploadingPhoto => 'جارٍ رفع الصورة…';

  @override
  String uiUpToMore(int room) {
    return 'حتى $room أخرى.';
  }

  @override
  String get uiRequestNotSent => 'تعذّر إرسال طلبك. يرجى المحاولة مرة أخرى.';

  @override
  String uiAboutYourBooking(String label) {
    return 'بخصوص حجزك: $label';
  }

  @override
  String get uiWhatHappenedHint => 'ما الذي حدث، وما الذي كنت تتوقعه.';

  @override
  String get uiSupportWaitingReply => 'الدعم في انتظار ردك.';

  @override
  String get uiRequestFinished => 'هذا الطلب منتهٍ.';

  @override
  String uiAgentIsOnIt(String name) {
    return '$name من دعم لاتاش يتابع الأمر.';
  }

  @override
  String get uiAgentWillReplySoon => 'سيرد أحد الوكلاء قريبًا. ستصلك إشعار.';

  @override
  String get uiLatacheSupport => 'دعم لاتاش';

  @override
  String uiNameSupport(String name) {
    return '$name · الدعم';
  }

  @override
  String get uiYourRatingOfHelp => 'تقييمك لهذه المساعدة';

  @override
  String get uiHowDidSupportDo => 'كيف كان أداء الدعم؟';

  @override
  String uiWhatCopied(String what) {
    return 'تم نسخ $what';
  }

  @override
  String uiCopyWhat(String what) {
    return 'نسخ $what';
  }

  @override
  String get uiIntoYourWallet => 'إلى محفظتك';

  @override
  String get uiOutOfYourWallet => 'من محفظتك';

  @override
  String get uiViewAll => 'عرض الكل';

  @override
  String get uiPreparingPayment => 'جارٍ تجهيز الدفع…';

  @override
  String get uiConfirmingPayment => 'جارٍ تأكيد الدفع…';

  @override
  String uiChargingCard(String card) {
    return 'جارٍ الخصم من $card…';
  }

  @override
  String get uiUpdatingBalance => 'جارٍ تحديث رصيدك…';

  @override
  String get uiSavedCards => 'البطاقات المحفوظة';

  @override
  String get uiContinueToCardDetails => 'المتابعة إلى بيانات البطاقة';

  @override
  String uiPayAmount(String amount) {
    return 'ادفع $amount';
  }

  @override
  String uiAddingToWallet(String amount, String status) {
    return 'إضافة $amount إلى محفظتك. $status';
  }

  @override
  String get uiCardholderName => 'اسم حامل البطاقة';

  @override
  String get uiCardDetails => 'بيانات البطاقة';

  @override
  String get uiYourCards => 'بطاقاتك';

  @override
  String get disputeCatPoorQuality => 'جودة عمل رديئة';

  @override
  String get disputeCatMissedAppointment => 'العامل لم يحضر';

  @override
  String get disputeCatOvercharged => 'تم تحصيل مبلغ زائد';

  @override
  String get disputeCatUnprofessional => 'سلوك غير مهني';

  @override
  String get disputeCatMisbehaved => 'سوء سلوك';

  @override
  String get disputeCatSafety => 'مخاوف تتعلق بالسلامة';

  @override
  String get disputeCatScopeChange => 'المهمة اختلفت عما اتُّفق عليه';

  @override
  String get disputeCatPayment => 'مشكلة في الدفع';

  @override
  String get disputeCatOther => 'شيء آخر';

  @override
  String uiRateName(String name) {
    return 'قيّم $name';
  }

  @override
  String get uiYourReview => 'تقييمك';

  @override
  String get uiHowWasTheJob =>
      'كيف كانت المهمة؟ تقييمك يساعد الآخرين على الاختيار.';

  @override
  String get uiWriteAReview => 'اكتب تقييمًا';

  @override
  String get uiEditReview => 'تعديل التقييم';

  @override
  String uiDisputeLabel(String category) {
    return 'نزاع: $category';
  }

  @override
  String get uiSupportLookingInto => 'الدعم يراجع الأمر. اضغط للمتابعة.';

  @override
  String get uiTapToSeeResolved => 'اضغط لمعرفة كيف تم حلّه.';

  @override
  String get uiTaskDetailsTitle => 'تفاصيل المهمة';

  @override
  String uiSuggestedNewTime(String name) {
    return 'اقترح $name موعدًا جديدًا';
  }

  @override
  String uiWaitingToAccept(String name) {
    return 'في انتظار قبول $name';
  }

  @override
  String uiNothingChargedNow(String name) {
    return 'لا يتم خصم أي مبلغ الآن. بعد أن يقبل $name، تختار طريقة الدفع — بطاقة أو محفظة أو نقدًا. يمكنك مراسلته أثناء الانتظار.';
  }

  @override
  String uiAcceptedChooseHowToPay(String name) {
    return 'قَبِل $name — اختر طريقة الدفع';
  }

  @override
  String uiEstimateCoversExtra(String duration) {
    return 'التقدير يغطي $duration؛ أي وقت إضافي يُحتسب في النهاية.';
  }

  @override
  String uiChooseByOrCancelled(String time) {
    return 'اختر قبل $time، وإلا يُلغى الحجز ولن تُحصّل منك أي مبالغ.';
  }

  @override
  String uiNameIsBooked(String name) {
    return 'تم حجز $name';
  }

  @override
  String uiNameFinishedJob(String name) {
    return 'أنهى $name المهمة';
  }

  @override
  String get uiCheckAndApprove => 'تحقق من العمل ووافق عليه لإتمام المهمة.';

  @override
  String uiCheckAndApproveBy(String time) {
    return 'تحقق من العمل ووافق عليه. ستتم الموافقة تلقائيًا في $time إذا لم تفعل شيئًا.';
  }

  @override
  String get uiYouCancelledBooking => 'لقد ألغيت هذا الحجز';

  @override
  String uiNameCancelledBooking(String name) {
    return 'ألغى $name هذا الحجز';
  }

  @override
  String get uiCancelledPaymentLate => 'أُلغي — لم يكتمل الدفع في الوقت المحدد';

  @override
  String get uiRequestExpired => 'انتهت صلاحية هذا الطلب';

  @override
  String get uiBookingWasCancelled => 'تم إلغاء هذا الحجز';

  @override
  String uiNameHasArrived(String name) {
    return 'وصل $name';
  }

  @override
  String uiNameIsOnTheWay(String name) {
    return '$name في الطريق';
  }

  @override
  String get uiLivePositionSoon => 'سيظهر موقعه المباشر هنا فور وصوله.';

  @override
  String uiWaitingArrivalPhoto(String name) {
    return 'في انتظار صورة وصول $name';
  }

  @override
  String get uiShareStartCode => 'شارك رمز البدء';

  @override
  String uiPhotographsFrontDoor(String name) {
    return 'يصوّر $name باب منزلك أولًا. بعدها يمكنك إنشاء الرمز الذي يبدأ مؤقته.';
  }

  @override
  String uiCheckPhotoGiveCode(String name) {
    return 'تأكد أن الصورة لبابك، ثم أعطِ $name الرمز. المؤقت يبدأ فقط عند إدخاله.';
  }

  @override
  String uiFrontDoorAt(String time) {
    return 'الباب الأمامي · $time';
  }

  @override
  String get uiShowNewStartCode => 'إظهار رمز بدء جديد';

  @override
  String get uiGetStartCode => 'احصل على رمز البدء';

  @override
  String uiStartsTimerWhenWork(String name) {
    return 'يبدأ $name المؤقت عند بدء العمل.';
  }

  @override
  String uiTimerStoppedGiveCode(String name) {
    return 'توقّف المؤقت. عندما تكون راضيًا، أعطِ $name رمز إتمام المهمة — عندها يتم الخصم النهائي.';
  }

  @override
  String uiFinishedWorkAt(String time) {
    return 'العمل المنجز · $time';
  }

  @override
  String get uiApproveExtraTime => 'الموافقة على الوقت الإضافي';

  @override
  String uiApproveAndPay(String amount) {
    return 'وافق وادفع $amount';
  }

  @override
  String get uiTopUpWallet => 'شحن المحفظة';

  @override
  String get uiAddACard => 'إضافة بطاقة';

  @override
  String get uiConfirmPayment => 'تأكيد الدفع';

  @override
  String get uiRetryPayment => 'إعادة محاولة الدفع';

  @override
  String uiPaidThanks(String total) {
    return 'تم دفع $total. شكرًا لحجزك مع لاتاش.';
  }

  @override
  String uiPayInCash(String name, String total) {
    return 'ادفع لـ $name مبلغ $total نقدًا.';
  }

  @override
  String uiPaidInCash(String total) {
    return 'تم دفع $total نقدًا.';
  }

  @override
  String uiPaymentProcessing(String total) {
    return 'جارٍ معالجة دفعتك البالغة $total.';
  }

  @override
  String get uiBankNeedsConfirm => 'يطلب بنكك تأكيد الدفع.';

  @override
  String get uiPaymentDidNotGoThrough => 'لم تتم عملية الدفع.';

  @override
  String get uiPaymentOnHoldDispute => 'الدفع معلّق أثناء مراجعة النزاع.';

  @override
  String uiReasonStillToPay(String reason, String total) {
    return '$reason. لا يزال $total مستحقًا.';
  }

  @override
  String uiWalletDoesNotCover(String total) {
    return 'محفظتك لا تغطي $total. اشحنها لإتمام الدفع.';
  }

  @override
  String uiNoCardSaved(String total) {
    return 'لا توجد بطاقة محفوظة لخصم $total منها. أضف واحدة لإتمام الدفع.';
  }

  @override
  String get uiRefunded => 'تم الاسترداد.';

  @override
  String get uiPartlyRefunded => 'تم استرداد جزئي.';

  @override
  String get uiFinalChargePreparing => 'جارٍ تجهيز الخصم النهائي.';

  @override
  String uiRequestSentTo(String name) {
    return 'تم إرسال الطلب إلى $name';
  }

  @override
  String uiAcceptedPaymentDueName(String name) {
    return 'قَبِل $name — الدفع مستحق';
  }

  @override
  String uiNameIsWorking(String name) {
    return '$name يعمل الآن';
  }

  @override
  String get uiReadyForApproval => 'جاهز لموافقتك';

  @override
  String get uiJobCompleteShort => 'المهمة مكتملة';

  @override
  String get uiUnderReviewShort => 'قيد المراجعة';

  @override
  String uiCallName(String name) {
    return 'اتصل بـ $name';
  }

  @override
  String get uiPaidWord => 'مدفوع';

  @override
  String get uiActionNeeded => 'مطلوب إجراء';

  @override
  String get uiPendingWord => 'قيد الانتظار';

  @override
  String get uiTax => 'الضريبة';

  @override
  String get uiTaxIncluded => 'الضريبة (مشمولة)';

  @override
  String get uiTotalCharged => 'الإجمالي المخصوم';

  @override
  String get uiEstimatedTotal => 'الإجمالي التقديري';

  @override
  String get uiPaidInCashToTasker => 'مدفوع نقدًا للعامل';

  @override
  String get uiChoosePayOnAccept => 'تختار طريقة الدفع بعد أن يقبل العامل';

  @override
  String uiMinutesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: 'لا دقائق',
    );
    return '$_temp0';
  }

  @override
  String uiHoursWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: 'لا ساعات',
    );
    return '$_temp0';
  }

  @override
  String uiOverAuthorisedApproving(
    String extra,
    String authorised,
    String charge,
  ) {
    return '$extra زيادة على $authorised التي أذنت بها. الموافقة تُحصّل $charge.';
  }

  @override
  String uiOverAuthorised(String over) {
    return '$over زيادة على الوقت الذي أذنت به.';
  }

  @override
  String uiOverAuthorisedAbout(String over, String cost) {
    return '$over زيادة على الوقت الذي أذنت به — حوالي $cost إضافية، زائد الرسوم والضريبة.';
  }

  @override
  String uiNeedsMoreTime(String name, String duration) {
    return '$name يحتاج $duration إضافية';
  }

  @override
  String get uiApprovingAddsTime =>
      'الموافقة تضيف الوقت إلى ما سيُحتسب عليك في النهاية.';

  @override
  String uiApprovingAboutCost(String cost) {
    return 'هذا حوالي $cost إضافية تُضاف إلى فاتورتك النهائية. تُحتسب عليك المدة التي عُمل بها فعلًا.';
  }

  @override
  String uiLetsKeepWorking(String name) {
    return 'يسمح لـ $name بمواصلة العمل بعد الوقت الذي حجزته. لا يتم خصم أي مبلغ الآن — تدفع فقط مقابل الوقت الذي عُمل فيه فعلًا.';
  }

  @override
  String uiRatePerHour(String rate) {
    return 'السعر: $rate/ساعة';
  }

  @override
  String uiAddMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضف $count دقيقة',
      many: 'أضف $count دقيقة',
      few: 'أضف $count دقائق',
      two: 'أضف دقيقتين',
      one: 'أضف دقيقة',
      zero: 'أضف وقتًا',
    );
    return '$_temp0';
  }

  @override
  String get uiReasonPlansChanged => 'تغيّرت خططي';

  @override
  String get uiReasonWrongTime => 'حجزت الوقت الخطأ';

  @override
  String get uiReasonFoundSomeoneElse => 'وجدت شخصًا آخر';

  @override
  String get uiReasonNoLongerNeeded => 'لم أعد بحاجة إلى المهمة';

  @override
  String get uiWithdrawThisRequestQ => 'سحب هذا الطلب؟';

  @override
  String get uiCancelThisBookingQ => 'إلغاء هذا الحجز؟';

  @override
  String uiToldStraightAway(String name) {
    return 'يُبلَّغ $name على الفور، ويعود الموعد إلى تقويمه.';
  }

  @override
  String get uiCancelBooking => 'إلغاء الحجز';

  @override
  String get uiKeepRequest => 'الإبقاء على الطلب';

  @override
  String get uiKeepBooking => 'الإبقاء على الحجز';

  @override
  String uiCouldNotLoadCalendar(String name) {
    return 'تعذّر تحميل تقويم $name';
  }

  @override
  String uiPickAnotherSlot(String name) {
    return 'اختر موعدًا آخر متاحًا. يؤكد $name الموعد الجديد قبل حجزه.';
  }

  @override
  String uiStarsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      many: '$count نجمة',
      few: '$count نجوم',
      two: 'نجمتان',
      one: 'نجمة واحدة',
      zero: 'لا نجوم',
    );
    return '$_temp0';
  }

  @override
  String get uiRatingPoor => 'ضعيف';

  @override
  String get uiRatingCouldBeBetter => 'يمكن أن يكون أفضل';

  @override
  String get uiRatingGood => 'جيد';

  @override
  String get uiRatingGreat => 'ممتاز';

  @override
  String get uiRatingExcellent => 'رائع';

  @override
  String uiHowDidNameDo(String name) {
    return 'كيف كان أداء $name؟';
  }

  @override
  String get uiSubmitReview => 'إرسال التقييم';

  @override
  String get uiUpdateReview => 'تحديث التقييم';

  @override
  String get uiStepRequested => 'تم الطلب';

  @override
  String get uiStepAccepted => 'تم القبول';

  @override
  String get uiStepOnTheWay => 'في الطريق';

  @override
  String get uiStepArrived => 'وصل';

  @override
  String get uiStepWorking => 'يعمل';

  @override
  String get uiStepDone => 'انتهى';

  @override
  String uiPastAuthorised(String authorised) {
    return 'تجاوز $authorised التي أذنت بها. الوقت الإضافي يحتاج موافقتك قبل احتسابه.';
  }

  @override
  String uiMinutesAuthorised(String authorised) {
    return '$authorised مأذون بها';
  }

  @override
  String get uiTimerRunning => 'يعمل';

  @override
  String get uiTimerPaused => 'متوقف مؤقتًا';

  @override
  String get uiTimerStoppedWord => 'متوقف';

  @override
  String get uiTimerNotStarted => 'لم يبدأ';

  @override
  String get uiCodeExpired => 'انتهت صلاحية هذا الرمز';

  @override
  String uiReadCodeTo(String name) {
    return 'اقرأ هذا الرمز على $name';
  }

  @override
  String uiExpiresIn(String time) {
    return 'تنتهي الصلاحية بعد $time';
  }

  @override
  String get uiConfirmPayInCash => 'تأكيد — الدفع نقدًا';

  @override
  String get uiPayNow => 'ادفع الآن';

  @override
  String get uiLatacheWallet => 'محفظة لاتاش';

  @override
  String get uiCashWord => 'نقدًا';

  @override
  String get uiPayTaskerInPerson => 'ادفع للعامل مباشرة عند انتهاء المهمة';

  @override
  String uiBookNameAgain(String name) {
    return 'احجز $name مرة أخرى';
  }

  @override
  String get uiOneJobBooked => 'المهمة الوحيدة التي حجزتها معه';

  @override
  String get uiEveryJobBooked => 'كل مهمة حجزتها معه';

  @override
  String get uiBookATasker => 'حجز عامل';

  @override
  String uiHiredOnceLast(String date) {
    return 'تم التعيين مرة · آخرها في $date';
  }

  @override
  String uiHiredTimesLast(int times, String date) {
    return 'تم التعيين $times مرات · آخرها في $date';
  }

  @override
  String uiEditingBookingHere(String service, String name) {
    return 'سيتم تعديل حجز $service مع $name من هنا.';
  }

  @override
  String uiTrackName(String name) {
    return 'تتبّع $name';
  }

  @override
  String uiTrackingOpensOnAccept(String name) {
    return 'يبدأ التتبّع بعد أن يقبل $name.';
  }

  @override
  String chatLockedNoBooking(String name) {
    return 'يمكنك مراسلة $name أثناء وجود حجز نشط بينكما.';
  }

  @override
  String chatLockedPending(String name) {
    return 'تُفتح المراسلة بعد أن يقبل $name ويتم تأكيد الحجز.';
  }

  @override
  String chatLockedEnded(String name) {
    return 'انتهى هذا الحجز. يمكنك مراسلة $name مجددًا في حجزك القادم معه.';
  }

  @override
  String uiChatTrackingOpenOnAccept(String name) {
    return 'تُفتح الرسائل والتتبع بعد أن يقبل $name.';
  }

  @override
  String uiUpcomingTasksPosition(int index, int total) {
    return 'المهام القادمة، $index من $total';
  }

  @override
  String uiWithName(String name) {
    return 'مع $name';
  }

  @override
  String uiCompletedOnDate(String date) {
    return 'اكتملت في $date';
  }

  @override
  String uiRatePerHourShortValue(String rate) {
    return '$rate/ساعة';
  }

  @override
  String get uiMute => 'كتم';

  @override
  String get uiUnmute => 'إلغاء الكتم';

  @override
  String get uiCameraOn => 'الكاميرا';

  @override
  String get uiCameraOff => 'الكاميرا مغلقة';

  @override
  String get uiEndCall => 'إنهاء';

  @override
  String uiNameAccepts(String name) {
    return 'يقبل $name';
  }

  @override
  String get uiTrailToday => 'هذا ما يجري في مسارك اليوم';

  @override
  String get uiAbout => 'نبذة';

  @override
  String get uiSkills => 'المهارات';

  @override
  String get uiAvailability => 'التوفر';

  @override
  String get uiRatings => 'التقييمات';

  @override
  String get uiEnterSixDigitCode => 'أدخل الرمز المكوّن من 6 أرقام';

  @override
  String get uiNewPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get uiGroupNew => 'جديد';

  @override
  String get uiGroupEarlier => 'أقدم';

  @override
  String uiDurationBooked(String duration) {
    return '$duration محجوزة';
  }

  @override
  String uiMinAdded(int minutes) {
    return '(+$minutes دقيقة مضافة)';
  }

  @override
  String get errConnectionDropped => 'انقطع الاتصال';

  @override
  String get errCallsNeedConnection =>
      'المكالمات تحتاج اتصالًا مباشرًا. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get errCallNotStarted => 'تعذّر بدء المكالمة.';

  @override
  String get errAllowCameraMic =>
      'اسمح بالوصول إلى الكاميرا والميكروفون لتطبيق لاتاش في الإعدادات لإجراء مكالمات فيديو.';

  @override
  String get errAllowMic =>
      'اسمح بالوصول إلى الميكروفون لتطبيق لاتاش في الإعدادات لإجراء المكالمات.';

  @override
  String get errCallEnded => 'انتهت هذه المكالمة.';

  @override
  String get errCallNotConnect => 'تعذّر إتمام الاتصال.';

  @override
  String get errPhotoNotUploaded => 'تعذّر رفع إحدى الصور';

  @override
  String get errCouldNotLoadTimes => 'تعذّر تحميل المواعيد المتاحة';

  @override
  String get errChooseLocationFirst =>
      'اختر أولًا المكان الذي تحتاج فيه العامل';

  @override
  String get errPickDateTimeFirst => 'اختر أولًا تاريخًا وموعدًا';

  @override
  String get errPhotoDidNotUploadRetry =>
      'إحدى الصور لم تُرفع — اضغط عليها لإعادة المحاولة أو أزلها';

  @override
  String get errCouldNotPrice =>
      'تعذّر تسعير هذا الحجز. يرجى المحاولة مرة أخرى.';

  @override
  String get errCouldNotRefreshPrice => 'تعذّر تحديث السعر';

  @override
  String get errCouldNotSendRequest => 'تعذّر إرسال طلبك';

  @override
  String get uiSetYourLocation => 'حدّد موقعك';

  @override
  String get errCouldNotLoadCategories => 'تعذّر تحميل فئات الخدمات';

  @override
  String get errCouldNotLoadTaskersNearby =>
      'تعذّر تحميل العاملين القريبين منك';

  @override
  String get errCouldNotLoadMoreTaskers => 'تعذّر تحميل المزيد من العاملين';

  @override
  String get errCouldNotRefreshSaved => 'تعذّر تحديث المحترفين المفضلين';

  @override
  String get errCouldNotLoadMoreSaved =>
      'تعذّر تحميل المزيد من المحترفين المفضلين';

  @override
  String get errCouldNotSaveTasker => 'تعذّر حفظ هذا العامل';

  @override
  String get errCouldNotRemoveTasker => 'تعذّر إزالة هذا العامل';

  @override
  String get errCouldNotLoadTasker => 'تعذّر تحميل بيانات هذا العامل';

  @override
  String get errCouldNotLoadReviews => 'تعذّر تحميل التقييمات';

  @override
  String get errAddressSearchNotConfigured =>
      'البحث عن العناوين غير مُهيّأ في هذه النسخة';

  @override
  String get errCouldNotSearchAddress => 'تعذّر البحث عن هذا العنوان';

  @override
  String get errCouldNotOpenAddress => 'تعذّر فتح هذا العنوان';

  @override
  String get errCouldNotReadLocation => 'تعذّر قراءة موقعك الحالي';

  @override
  String get errCouldNotLoadMessages => 'تعذّر تحميل رسائلك';

  @override
  String get errCouldNotLoadMoreMessages => 'تعذّر تحميل المزيد من الرسائل';

  @override
  String get errCouldNotLoadConversation => 'تعذّر تحميل هذه المحادثة';

  @override
  String get errCouldNotLoadOlderMessages => 'تعذّر تحميل الرسائل الأقدم';

  @override
  String get errCouldNotSendMessage => 'تعذّر إرسال هذه الرسالة';

  @override
  String errCouldNotSendPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر إرسال هذه الصور',
      one: 'تعذّر إرسال هذه الصورة',
    );
    return '$_temp0';
  }

  @override
  String get okResetCodeOnWay =>
      'إذا كان هناك حساب مؤهل، فرمز إعادة التعيين في الطريق.';

  @override
  String get okPasswordReset =>
      'تمت إعادة تعيين كلمة المرور. يرجى تسجيل الدخول.';

  @override
  String get errNoSession => 'لم يُرجع الخادم جلسة. يرجى المحاولة مرة أخرى.';

  @override
  String get okAccountCreated => 'تم إنشاء الحساب بنجاح';

  @override
  String get errDisputeNotLoaded => 'تعذّر تحميل هذا النزاع.';

  @override
  String get errCouldNotSendComment => 'تعذّر إرسال تعليقك';

  @override
  String get errCouldNotWithdrawDispute => 'تعذّر سحب النزاع';

  @override
  String get errCouldNotSendAnswer => 'تعذّر إرسال ردك';

  @override
  String get errCouldNotSendAppeal => 'تعذّر إرسال الاستئناف';

  @override
  String get errCouldNotAddPhotos => 'تعذّر إضافة صورك';

  @override
  String get errCouldNotSaveRating => 'تعذّر حفظ تقييمك';

  @override
  String get okThanksForFeedback => 'شكرًا على ملاحظاتك';

  @override
  String get errNameEmpty => 'لا يمكن أن يكون الاسم فارغًا';

  @override
  String get errCouldNotSaveProfile => 'تعذّر حفظ ملفك الشخصي';

  @override
  String get okProfilePhotoUpdated => 'تم تحديث صورة الملف الشخصي';

  @override
  String get errCouldNotUpdatePhoto => 'تعذّر تحديث صورتك';

  @override
  String get errCouldNotLoadAddresses => 'تعذّر تحميل عناوينك المحفوظة';

  @override
  String get errCouldNotSetDefaultAddress =>
      'تعذّر تعيين هذا كعنوانك الافتراضي';

  @override
  String get errNoAddressToSave => 'هذا المكان لا يحتوي على عنوان للحفظ';

  @override
  String get errCouldNotSaveAddress => 'تعذّر حفظ هذا العنوان';

  @override
  String get errCouldNotRenameAddress => 'تعذّر تغيير اسم هذا العنوان';

  @override
  String get errCouldNotRemoveAddress => 'تعذّر إزالة هذا العنوان';

  @override
  String get errCouldNotLoadNotifications => 'تعذّر تحميل إشعاراتك';

  @override
  String get errCouldNotLoadMoreNotifications =>
      'تعذّر تحميل المزيد من الإشعارات';

  @override
  String get errCouldNotMarkRead => 'تعذّر تحديد هذا كمقروء';

  @override
  String get errCouldNotMarkAllRead => 'تعذّر تحديد الجميع كمقروء';

  @override
  String get errCouldNotSignOut => 'تعذّر تسجيل خروجك';

  @override
  String get errRequestNotLoaded => 'تعذّر تحميل هذا الطلب.';

  @override
  String get errMessageNotSent => 'لم تُرسل رسالتك';

  @override
  String get errCouldNotCloseRequest => 'تعذّر إغلاق هذا الطلب';

  @override
  String get errCouldNotReopenRequest => 'تعذّر إعادة فتح هذا الطلب';

  @override
  String get errSupportRequestsNotLoaded =>
      'تعذّر تحميل طلبات الدعم الخاصة بك.';

  @override
  String get errCouldNotLoadWallet => 'تعذّر تحميل محفظتك';

  @override
  String get errCouldNotLoadTransactions => 'تعذّر تحميل معاملاتك';

  @override
  String get errEnterAmount => 'أدخل المبلغ الذي تريد إضافته';

  @override
  String get errCouldNotAddFunds => 'تعذّرت إضافة الرصيد';

  @override
  String get errCouldNotChangePrimaryCard => 'تعذّر تغيير بطاقتك الأساسية';

  @override
  String get errCouldNotRemoveCard => 'تعذّر إزالة هذه البطاقة';

  @override
  String get errFillCardDetails => 'أكمل بيانات البطاقة أولًا';

  @override
  String get errCouldNotSaveCard => 'تعذّر حفظ هذه البطاقة';

  @override
  String get errTaskNotLoaded => 'تعذّر تحميل هذه المهمة.';

  @override
  String get errWalletBalanceTooLow =>
      'رصيد محفظتك غير كافٍ لهذا الحجز. اشحن محفظتك أو اختر طريقة دفع أخرى.';

  @override
  String get errPaymentNotCompleted => 'تعذّر إتمام الدفع';

  @override
  String get errCouldNotCreateStartCode => 'تعذّر إنشاء رمز البدء';

  @override
  String get errCouldNotCreateCompletionCode => 'تعذّر إنشاء رمز الإتمام';

  @override
  String get errCouldNotApproveTask => 'تعذّرت الموافقة على المهمة';

  @override
  String get okTaskApproved => 'تمت الموافقة على المهمة — شكرًا لك!';

  @override
  String get errCouldNotAddTime => 'تعذّرت إضافة الوقت';

  @override
  String get errCouldNotAnswerRequest => 'تعذّر الرد على الطلب';

  @override
  String get okExtraTimeDeclined => 'تم رفض الوقت الإضافي';

  @override
  String get errCouldNotApproveExtraTime => 'تعذّرت الموافقة على الوقت الإضافي';

  @override
  String get okExtraTimeApproved => 'تمت الموافقة على الوقت الإضافي';

  @override
  String get errPaymentNotRetried => 'تعذّرت إعادة محاولة الدفع';

  @override
  String get errCouldNotCancelBooking => 'تعذّر إلغاء هذا الحجز';

  @override
  String get errCouldNotMoveBooking => 'تعذّر نقل هذا الحجز';

  @override
  String get okNewTimeSent => 'تم إرسال الموعد الجديد للتأكيد';

  @override
  String get errCouldNotAnswerProposal => 'تعذّر الرد على الاقتراح';

  @override
  String get okNewTimeAccepted => 'تم قبول الموعد الجديد';

  @override
  String get errCouldNotSaveReview => 'تعذّر حفظ تقييمك';

  @override
  String get okThanksForReview => 'شكرًا على تقييمك';

  @override
  String get errCouldNotLoadTasks => 'تعذّر تحميل مهامك';

  @override
  String get errCouldNotLoadMoreTasks => 'تعذّر تحميل المزيد من المهام';

  @override
  String get errReminderCooldown =>
      'لقد أرسلت تذكيرًا للتو. يرجى المحاولة بعد قليل.';

  @override
  String get errCouldNotSendReminder => 'تعذّر إرسال التذكير';

  @override
  String okReminderSentTo(String name) {
    return 'تم إرسال تذكير إلى $name';
  }

  @override
  String get errCouldNotUpdateReview => 'تعذّر تحديث تقييمك';

  @override
  String get errCouldNotVerifyAccount =>
      'تعذّر التحقق من حسابك. يرجى المحاولة مرة أخرى.';

  @override
  String get errCouldNotResendCode =>
      'تعذّر إرسال رمز جديد. يرجى المحاولة مرة أخرى.';

  @override
  String get errTooManyAttempts =>
      'محاولات كثيرة جدًا. يرجى الانتظار دقيقة ثم المحاولة مرة أخرى.';

  @override
  String get errUnexpectedResponse => 'استجابة غير متوقعة من الخادم.';

  @override
  String get errResetCodeNotSent =>
      'تعذّر إرسال رمز إعادة التعيين. يرجى المحاولة مرة أخرى.';

  @override
  String get errPasswordNotReset =>
      'تعذّرت إعادة تعيين كلمة المرور. يرجى المحاولة مرة أخرى.';

  @override
  String get errTurnOnLocation => 'شغّل خدمات الموقع لاستخدام موقعك الحالي';

  @override
  String get errLocationDenied => 'تم رفض إذن الموقع';

  @override
  String get errLocationBlocked =>
      'الموقع محجوب عن لاتاش. فعّله في الإعدادات للمتابعة.';

  @override
  String get errEnterAmountDot => 'أدخل المبلغ الذي تريد إضافته.';

  @override
  String get errGuestSessionFailed => 'تعذّر بدء جلسة زائر.';

  @override
  String get errPaymentNotCompletedDot => 'تعذّر إتمام الدفع.';

  @override
  String get errCardDeclinedTryAnotherOrAdd =>
      'تم رفض بطاقتك. جرّب بطاقة أخرى أو أضف واحدة جديدة.';

  @override
  String get errCardDeclinedTryAnother => 'تم رفض بطاقتك. جرّب بطاقة أخرى.';

  @override
  String get errCardNotSaved => 'تعذّر حفظ البطاقة.';

  @override
  String get errBookingNotFound => 'تعذّر العثور على هذا الحجز.';

  @override
  String get errCouldNotStartAddingCard =>
      'تعذّر بدء إضافة بطاقة. يرجى المحاولة مرة أخرى.';

  @override
  String get errPickDateTimeToPrice =>
      'اختر تاريخًا وموعدًا قبل أن نتمكن من تسعير هذا الحجز.';

  @override
  String get errCouldNotPriceTrySlot =>
      'تعذّر تسعير هذا الحجز. جرّب موعدًا آخر.';

  @override
  String get errPickDateTimeToSend =>
      'اختر تاريخًا وموعدًا قبل إرسال هذا الطلب.';

  @override
  String get errBookingNotCreated => 'لم يُنشأ الحجز. يرجى المحاولة مرة أخرى.';

  @override
  String get errCouldNotCreateAccount =>
      'تعذّر إنشاء حسابك. يرجى المحاولة مرة أخرى.';

  @override
  String get errCouldNotLoadAccount => 'تعذّر تحميل حسابك.';

  @override
  String get errNothingToSave => 'لا شيء للحفظ.';

  @override
  String get errCouldNotSaveProfileDot => 'تعذّر حفظ ملفك الشخصي.';

  @override
  String get errCouldNotSignIn => 'تعذّر تسجيل دخولك. يرجى المحاولة مرة أخرى.';

  @override
  String get errAddressNeedsStreet => 'العنوان يحتاج اسم شارع.';

  @override
  String get errWriteSomething => 'اكتب شيئًا لإرساله.';

  @override
  String get errFileEmpty => 'هذا الملف فارغ.';

  @override
  String get errPhotoTooLarge => 'هذه الصورة كبيرة جدًا. جرّب صورة أصغر.';

  @override
  String get errFileTypeUnsupported =>
      'هذا النوع من الملفات غير مدعوم. جرّب JPG أو PNG.';

  @override
  String get errPhotoNotUploadedDot => 'تعذّر رفع الصورة.';

  @override
  String get errSomethingWentWrong => 'حدث خطأ ما';

  @override
  String get errSomethingWentWrongTryAgain =>
      'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get errServerTookTooLong =>
      'استغرق الخادم وقتًا طويلًا للرد. يرجى المحاولة مرة أخرى.';

  @override
  String get errNoInternet =>
      'لا يوجد اتصال بالإنترنت. تحقق من شبكتك وحاول مرة أخرى.';

  @override
  String get errNoDataFetched => 'لم تُجلب أي بيانات من الخادم.';

  @override
  String get errSocketConnecting =>
      'خطأ في الاتصال بالخادم. يرجى التحقق من اتصالك.';

  @override
  String get errServerTimeout => 'استغرق الخادم وقتًا طويلًا للرد';

  @override
  String uiSignInTo(String reason) {
    return 'سجّل الدخول لـ $reason';
  }

  @override
  String get uiRingChannelDescription => 'يرنّ عندما يتصل بك العامل';

  @override
  String get uiProfilePhoto => 'صورة الملف الشخصي';

  @override
  String get uiTaskersSeeItOnBookings => 'يراها العاملون في حجوزاتك ورسائلك.';

  @override
  String get uiChooseFromLibrary => 'اختر من المعرض';

  @override
  String get privacyTitle => 'حافظ على أمان حسابك';

  @override
  String get privacySubtitle =>
      'غيّر كلمة المرور واطّلع على الأجهزة المسجّل دخولك منها.';

  @override
  String get privacyPasswordGroup => 'كلمة المرور';

  @override
  String get privacyDevicesGroup => 'الأجهزة المسجّل دخولك منها';

  @override
  String get privacyCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get privacyChangePassword => 'تغيير كلمة المرور';

  @override
  String get privacySignedOutNote =>
      'حفاظًا على أمانك، سيتم تسجيل خروجك من جميع الأجهزة بعد التغيير.';

  @override
  String get privacyUnknownDevice => 'جهاز غير معروف';

  @override
  String privacyLastActive(String when) {
    return 'آخر نشاط $when';
  }

  @override
  String get privacySignOutDevice => 'تسجيل الخروج';

  @override
  String get privacySignOutDeviceQ => 'تسجيل خروج هذا الجهاز؟';

  @override
  String get privacySignOutDeviceBody =>
      'سيحتاج إلى كلمة المرور للعودة. وإذا كان هذا هو الجهاز الذي تستخدمه الآن فسيتم تسجيل خروجك هنا أيضًا.';

  @override
  String get privacySignOutAll => 'تسجيل الخروج من جميع الأجهزة';

  @override
  String get privacySignOutAllQ => 'تسجيل الخروج من كل مكان؟';

  @override
  String get privacySignOutAllBody =>
      'سيتم تسجيل خروج جميع الأجهزة، بما فيها هذا الجهاز، وستحتاج إلى كلمة المرور للعودة.';

  @override
  String get okPasswordChanged =>
      'تم تغيير كلمة المرور. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get okDeviceSignedOut => 'تم تسجيل خروج الجهاز';

  @override
  String get errCouldNotLoadSessions => 'تعذّر تحميل أجهزتك';

  @override
  String get errCouldNotSignOutDevice => 'تعذّر تسجيل خروج ذلك الجهاز';

  @override
  String get errCouldNotSignOutAll => 'تعذّر تسجيل الخروج من جميع الأجهزة';

  @override
  String get errCurrentPasswordWrong => 'كلمة مرورك الحالية غير صحيحة';

  @override
  String get errCouldNotChangePassword => 'تعذّر تغيير كلمة المرور';

  @override
  String get errSamePassword => 'اختر كلمة مرور مختلفة عن الحالية';

  @override
  String get rateAppUnavailable =>
      'سيُتاح التقييم بعد نشر لاتاش في المتجر. شكرًا لرغبتك في ذلك!';

  @override
  String get rateAppCouldNotOpen => 'تعذّر فتح المتجر';

  @override
  String get paymentHistoryTitle => 'سجل المدفوعات';

  @override
  String get paymentHistoryEmpty => 'لا مدفوعات حتى الآن.';

  @override
  String get paymentHistoryLoadMore => 'عرض المزيد';

  @override
  String get paymentStatusProcessing => 'قيد المعالجة';

  @override
  String get errCouldNotLoadPaymentHistory => 'تعذّر تحميل سجل مدفوعاتك';

  @override
  String get callHistoryTitle => 'المكالمات';

  @override
  String get callOutgoingVoice => 'مكالمة صوتية صادرة';

  @override
  String get callOutgoingVideo => 'مكالمة فيديو صادرة';

  @override
  String get referralTitle => 'ادعُ أصدقاءك';

  @override
  String get referralRowSubtitle => 'شارك رمزك واكسب مكافآت';

  @override
  String get referralHeroTitle => 'امنح خصمًا واكسب مكافأة';

  @override
  String referralFriendGets(String percent) {
    return 'يحصل الأصدقاء على خصم $percent% على أول حجز لهم.';
  }

  @override
  String referralYouGet(String bonus, String minimum) {
    return 'تكسب $bonus عند اكتمال أول حجز مدفوع لهم بقيمة $minimum على الأقل.';
  }

  @override
  String get referralYourCode => 'رمزك';

  @override
  String get referralCopy => 'نسخ';

  @override
  String get referralCopied => 'تم نسخ الرمز';

  @override
  String get referralShare => 'مشاركة';

  @override
  String referralShareText(String code) {
    return 'انضم إليّ في لاتاش واحصل على خصم على أول حجز. استخدم رمزي $code عند التسجيل.';
  }

  @override
  String get referralStatInvited => 'المدعوون';

  @override
  String get referralStatJoined => 'المنضمّون';

  @override
  String get referralStatEarned => 'المكتسب';

  @override
  String get referralHaveCode => 'هل لديك رمز صديق؟';

  @override
  String get referralHaveCodeBody =>
      'أدخله قبل أول حجز مدفوع لتحصل على خصمك. يمكنك استخدام رمز واحد فقط.';

  @override
  String get referralCodeHint => 'أدخل الرمز';

  @override
  String get referralApply => 'تطبيق الرمز';

  @override
  String referralInvitedBy(String name) {
    return 'دعاك $name.';
  }

  @override
  String get referralInvitedByFriend => 'دعاك أحد الأصدقاء.';

  @override
  String get referralInvitesGroup => 'الأصدقاء الذين دعوتهم';

  @override
  String get referralRewardsGroup => 'المكافآت';

  @override
  String get referralLeaderboardGroup => 'الأكثر دعوة';

  @override
  String get referralNoInvites => 'لم يستخدم أحد رمزك بعد. شاركه للبدء.';

  @override
  String get referralDisabled => 'برنامج الإحالة غير متاح حاليًا. تحقق لاحقًا.';

  @override
  String get referralFriend => 'صديق';

  @override
  String get referralYou => 'أنت';

  @override
  String referralReferralsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعوة ناجحة',
      many: '$count دعوة ناجحة',
      few: '$count دعوات ناجحة',
      two: 'دعوتان ناجحتان',
      one: 'دعوة ناجحة واحدة',
      zero: 'لا دعوات ناجحة',
    );
    return '$_temp0';
  }

  @override
  String referralClearsOn(String date) {
    return 'متاحة $date';
  }

  @override
  String get referralStatusClaimed => 'سجّل';

  @override
  String get referralStatusQualified => 'حجز';

  @override
  String get referralStatusRewarded => 'تمت المكافأة';

  @override
  String get referralStatusExpired => 'منتهية';

  @override
  String get referralStatusRevoked => 'ملغاة';

  @override
  String get referralRewardPending => 'قيد الانتظار';

  @override
  String get referralRewardSettled => 'مدفوعة';

  @override
  String get referralRewardReversed => 'مُستردّة';

  @override
  String get referralRewardCancelled => 'ملغاة';

  @override
  String get referralRewardCredit => 'مكافأة إحالة';

  @override
  String get referralRewardDiscount => 'خصم إحالة';

  @override
  String get errCouldNotLoadReferrals => 'تعذّر تحميل إحالاتك';

  @override
  String get errReferralCodeShort => 'هذا الرمز قصير جدًا';

  @override
  String get errReferralCodeNotFound => 'تعذّر العثور على هذا الرمز';

  @override
  String get errCouldNotClaimReferral => 'تعذّر استخدام هذا الرمز';

  @override
  String get okReferralClaimed => 'تم تطبيق الرمز';

  @override
  String get customTimeAsk => 'تحتاج وقتًا آخر؟ اطلب واحدًا';

  @override
  String get customTimeCantFind => 'لا تجد وقتًا مناسبًا؟';

  @override
  String get customTimeRequest => 'اطلب وقتًا مخصصًا';

  @override
  String customTimeRequested(String time) {
    return 'تم طلب الساعة $time';
  }

  @override
  String customTimeNeedsAccept(String name) {
    return 'هذا الوقت غير موجود في تقويم $name، لذا يجب أن يوافق عليه.';
  }

  @override
  String get customTimeChange => 'تغيير';

  @override
  String get errPickFutureTime => 'اختر وقتًا لم يمضِ بعد';

  @override
  String get txStatusCompleted => 'مكتملة';

  @override
  String get txStatusPending => 'قيد الانتظار';

  @override
  String get txStatusFailed => 'فاشلة';

  @override
  String get txKindTopUp => 'شحن المحفظة';

  @override
  String get txKindBookingPayment => 'دفع حجز';

  @override
  String get txKindRefund => 'استرداد';

  @override
  String get txKindWithdrawal => 'سحب';

  @override
  String get txKindTip => 'إكرامية';

  @override
  String get txKindMoneyIn => 'مبلغ وارد';

  @override
  String get txKindMoneyOut => 'مبلغ صادر';

  @override
  String get txKindOther => 'معاملة';

  @override
  String get disputeResFullRefund => 'استرداد كامل';

  @override
  String get disputeResPartialRefund => 'استرداد جزئي';

  @override
  String get disputeResNoRefund => 'بدون استرداد';

  @override
  String get disputeResWarning => 'تم إصدار تحذير';

  @override
  String get disputeStatusOpen => 'مفتوح';

  @override
  String get disputeStatusUnderReview => 'قيد المراجعة';

  @override
  String get disputeStatusEscalated => 'تم تصعيده';

  @override
  String get disputeStatusResolved => 'تم حلّه';

  @override
  String get disputeStatusClosed => 'مُغلق';

  @override
  String get disputeStatusWithdrawn => 'تم سحبه';

  @override
  String get supportCatBooking => 'حجز';

  @override
  String get supportCatPayment => 'المدفوعات والمحفظة';

  @override
  String get supportCatAccount => 'حسابي';

  @override
  String get supportCatProfile => 'ملفي الشخصي';

  @override
  String get supportCatTechnical => 'التطبيق لا يعمل';

  @override
  String get supportCatOther => 'شيء آخر';

  @override
  String get supportStatusOpen => 'مفتوح';

  @override
  String get supportStatusWaiting => 'بانتظار ردك';

  @override
  String get supportStatusInProgress => 'قيد المعالجة';

  @override
  String get supportStatusEscalated => 'تم تصعيده';

  @override
  String get supportStatusResolved => 'تم حلّه';

  @override
  String get supportStatusClosed => 'مُغلق';

  @override
  String get sortNearest => 'الأقرب';

  @override
  String get sortLowestPrice => 'الأقل سعرًا';

  @override
  String get sortHighestPrice => 'الأعلى سعرًا';

  @override
  String get sortTopRated => 'الأعلى تقييمًا';

  @override
  String get sortMostBooked => 'الأكثر حجزًا';

  @override
  String get filterEliteOnly => 'النخبة فقط';

  @override
  String get uiSavedMethod => 'طريقة محفوظة';

  @override
  String get uiDefaultMethod => 'الطريقة الافتراضية';

  @override
  String uiMemberSince(String date) {
    return 'عضو منذ $date';
  }

  @override
  String get reminderBadgeAwaiting => 'بانتظار التأكيد';

  @override
  String get reminderBadgeNext => 'تذكير المهمة القادمة';

  @override
  String get reminderBadgeOnTheWay => 'في الطريق';

  @override
  String get reminderBadgeArrived => 'وصل العامل';

  @override
  String get reminderBadgeReadyForReview => 'جاهز للمراجعة';

  @override
  String get reminderBadgeInProgress => 'المهمة جارية';

  @override
  String reminderOnTheJob(String name) {
    return '$name يعمل على المهمة';
  }

  @override
  String reminderArrivingSoon(String name) {
    return '$name سيصل قريبًا!';
  }

  @override
  String reminderComingTomorrow(String name) {
    return '$name سيأتي غدًا';
  }

  @override
  String reminderConfirmed(String name) {
    return 'تم تأكيد $name';
  }

  @override
  String reminderBodyAwaiting(
    String service,
    String when,
    String time,
    String name,
  ) {
    return 'تم إرسال طلب $serviceالخاص بك لـ $when الساعة $time. سنخبرك بمجرد أن يقبل $name.';
  }

  @override
  String reminderBodyEnRoute(String service, String time) {
    return 'تابعه مباشرة على الخريطة لمهمة $serviceالساعة $time.';
  }

  @override
  String get reminderBodyArrived =>
      'افتح المهمة للتحقق من وصوله ومشاركة رمز البدء.';

  @override
  String reminderBodyAwaitingApproval(String service) {
    return 'تحقق من مهمة $serviceالمنتهية ووافق عليها لإتمامها.';
  }

  @override
  String reminderBodyInProgress(String service, String time) {
    return 'بدأت مهمة $serviceالخاصة بك الساعة $time.';
  }

  @override
  String reminderBodyConfirmed(String service, String when, String time) {
    return 'مهمة $serviceالخاصة بك مجدولة لـ $when الساعة $time.';
  }

  @override
  String get uiToday => 'اليوم';

  @override
  String get uiTomorrow => 'غدًا';

  @override
  String get callIncomingVideo => 'مكالمة فيديو واردة';

  @override
  String get callIncomingVoice => 'مكالمة صوتية واردة';

  @override
  String get callRinging => 'جارٍ الرنين…';

  @override
  String get callConnected => 'متصل';

  @override
  String get callConnecting => 'جارٍ الاتصال…';

  @override
  String get callNoAnswer => 'لا رد';

  @override
  String get okCallDeclined => 'تم رفض المكالمة';

  @override
  String get okMissedCall => 'مكالمة فائتة';

  @override
  String get okCallCancelled => 'تم إلغاء المكالمة';

  @override
  String get okCallEnded => 'انتهت المكالمة';

  @override
  String get errCallFailed => 'فشلت المكالمة';

  @override
  String errCallNeedsBooking(String name) {
    return 'يمكنك الاتصال بـ $name بعد أن يكون لديك حجز معه.';
  }

  @override
  String get errCallsUnavailableNow => 'المكالمات غير متاحة حاليًا.';

  @override
  String errCallNeedsAcceptance(String name) {
    return 'يمكنك الاتصال بـ $name بعد أن يقبل الحجز.';
  }

  @override
  String get errCallsOnlyWhileBooked =>
      'المكالمات متاحة فقط أثناء كون المهمة محجوزة أو جارية.';

  @override
  String get errCallsUnavailableForBooking =>
      'المكالمات غير متاحة لهذا الحجز حاليًا.';

  @override
  String get uiCurrentLocation => 'الموقع الحالي';

  @override
  String get okDisputeWithdrawn => 'تم سحب النزاع';

  @override
  String get okResolutionAccepted => 'تم قبول الحل';

  @override
  String get okResolutionDeclined => 'تم رفض الحل';

  @override
  String get okAppealSent => 'تم إرسال الاستئناف';

  @override
  String get okEvidenceAdded => 'تمت إضافة الأدلة';

  @override
  String get okProfileUpdated => 'تم تحديث الملف الشخصي';

  @override
  String get okAllCaughtUp => 'لا جديد';

  @override
  String get okRequestClosed => 'تم إغلاق الطلب';

  @override
  String get okRequestReopened => 'تم إعادة فتح الطلب';

  @override
  String get uiNoCardAdded => 'لم تُضف بطاقة';

  @override
  String get okCardSaved => 'تم حفظ البطاقة';

  @override
  String get okPaymentComplete => 'تم الدفع';

  @override
  String get okBookingCancelled => 'تم إلغاء الحجز';

  @override
  String get okProposalDeclined => 'تم رفض الاقتراح';

  @override
  String get okReviewUpdated => 'تم تحديث التقييم';

  @override
  String get uiSignInToBookTasker => 'حجز عامل';

  @override
  String get uiSignInToSaveTaskers => 'حفظ العاملين';

  @override
  String get uiAndTryAgain => 'وحاول مرة أخرى.';

  @override
  String get uiCouldNotLoadSavedTaskers =>
      'تعذّر تحميل المحترفين المفضلين.\nتحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get uiAnyPrice => 'أي';

  @override
  String uiWillNoLongerSeeIt(String name) {
    return 'لن يراه $name بعد الآن، ويعود الموعد إلى تقويمه.';
  }

  @override
  String get uiPricePerHour => 'السعر في الساعة';

  @override
  String get uiPickADate => 'اختر تاريخًا';

  @override
  String get uiChooseADay => 'اختر يومًا';

  @override
  String get uiYourInbox => 'بريدك';

  @override
  String get uiTheirCalendar => 'تقويمه.';

  @override
  String get uiAddToWallet => 'إضافة إلى المحفظة';

  @override
  String get uiIncomingCalls => 'المكالمات الواردة';

  @override
  String get uiIncomingCall => 'مكالمة واردة';

  @override
  String uiSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مفضل',
      many: '$count مفضلًا',
      few: '$count مفضلين',
      two: 'مفضلان',
      one: 'مفضل واحد',
      zero: 'لا يوجد مفضلون',
    );
    return '$_temp0';
  }

  @override
  String get uiAvailableWord => 'متاح';

  @override
  String uiFiltersCount(int count) {
    return 'عوامل التصفية ($count)';
  }

  @override
  String get manualRowTitle => 'دليل الاستخدام';

  @override
  String get manualRowSubtitle => 'كيف تستخدم لاتاش خطوة بخطوة';

  @override
  String get manualTitle => 'دليل الاستخدام';

  @override
  String get manualSubtitle => 'كل ما تحتاجه لحجز المهام وإدارتها مع لاتاش.';

  @override
  String get manualTipLabel => 'نصيحة';

  @override
  String get manualHelpTitle => 'هل تحتاج إلى مساعدة؟';

  @override
  String get manualHelpBody =>
      'فريق الدعم لدينا جاهز لمساعدتك في كل ما لا يغطيه هذا الدليل.';

  @override
  String get manualHelpAction => 'تواصل مع الدعم';

  @override
  String get manualS1Title => 'أنشئ حسابك';

  @override
  String get manualS1Summary => 'سجّل، وأكّد بريدك الإلكتروني، ثم سجّل الدخول.';

  @override
  String get manualS1Steps =>
      'اضغط على إنشاء حساب وأدخل اسمك وبريدك الإلكتروني ورقم هاتفك وكلمة مرور.\nنرسل إليك رمزًا من 6 أرقام عبر البريد الإلكتروني. أدخله في شاشة التحقق لتأكيد حسابك.\nسجّل الدخول ببريدك الإلكتروني وكلمة المرور. إذا نسيت كلمة المرور فاضغط على نسيت كلمة المرور؟ واتبع الرمز الذي نرسله إليك.\nيمكنك تصفح المحترفين كزائر، لكنك تحتاج إلى حساب للحجز أو حفظ المحترفين أو إرسال الرسائل.';

  @override
  String get manualS1Tip =>
      'لا تجد الرمز؟ تحقق من مجلد الرسائل غير المرغوب فيها، أو اضغط على إعادة إرسال الرمز.';

  @override
  String get manualS2Title => 'اعثر على المحترف المناسب';

  @override
  String get manualS2Summary =>
      'تصفّح المهن، وقارن المحترفين، واحفظ المفضلين لديك.';

  @override
  String get manualS2Steps =>
      'في تبويب الرئيسية، اختر مهنة مثل كهربائي أو سباكة، أو اكتب ما تحتاجه في مربع البحث.\nتعرض القائمة تقييم كل محترف ومسافته وسعره بالساعة. رتّب حسب الأقرب أو الأعلى تقييمًا، أو أظهر محترفي إيليت فقط، أو افتح زر التصفية للسعر وغيره.\nاضغط على عرض الملف لتقرأ عن المحترف وتطّلع على مهاراته وصور أعماله السابقة وتقييمات العملاء الآخرين. اضغط على صورة العمل لعرضها بملء الشاشة.\nاضغط على القلب لإضافة المحترف إلى المفضلين. يظهر المحترفون المفضلون في تبويب الرئيسية وفي حسابي، المحترفون المفضلون.';

  @override
  String get manualS2Tip =>
      'يحمل محترفو إيليت شارة ذهبية لسجلهم المثبت على لاتاش.';

  @override
  String get manualS3Title => 'حدّد موقعك';

  @override
  String get manualS3Summary => 'يظهر المحترفون القريبون منك أولًا.';

  @override
  String get manualS3Steps =>
      'تستخدم لاتاش موقع الخدمة لعرض المحترفين القريبين منك وإخبار المحترف بمكان الذهاب. كل حجز يذهب إليه.\nللحجز في عنوان آخر، أضفه من حسابي، العناوين المحفوظة. يصبح العنوان الجديد موقع خدمتك.\nومن هناك أيضًا تدير عناوينك.';

  @override
  String get manualS3Tip =>
      'تأكد من العنوان قبل إرسال الطلب: سيتوجه المحترف إلى هذا المكان بالضبط.';

  @override
  String get manualS4Title => 'احجز مهمة';

  @override
  String get manualS4Summary => 'خطوات قصيرة من اختيار الوقت إلى إرسال طلبك.';

  @override
  String get manualS4Steps =>
      'اضغط على احجز الآن عند المحترف الذي أعجبك.\nاختيار التاريخ والوقت: اختر تاريخًا واضغط على أحد مواعيد المحترف. إذا لم يناسبك أي موعد فاضغط على تحتاج إلى وقت آخر؟ واطلب وقتك الخاص. على المحترف أن يوافق عليه.\nتفاصيل المهمة: صف العمل وأضف حتى 5 صور. كلاهما اختياري لكنه يساعد المحترف على الاستعداد.\nتقدير التكلفة: راجع ملخص حجزك وتفاصيل السعر ثم اضغط على إرسال الطلب.\nلا يُخصم أي مبلغ عند إرسال الطلب.';

  @override
  String get manualS5Title => 'بعد إرسال الطلب';

  @override
  String get manualS5Summary => 'يقبل المحترف، ثم تدفع لتأكيد الحجز.';

  @override
  String get manualS5Steps =>
      'يصل طلبك إلى المحترف، وتعرض شاشة تم إرسال الطلب حالته. وأثناء الانتظار يمكنك مراسلة المحترف أو سحب الطلب.\nعندما يقبل المحترف تصلك إشعارات وينتقل الحجز إلى الدفع مستحق.\nاختر طريقة الدفع: محفظة لاتاش أو بطاقة محفوظة أو نقدًا للمحترف شخصيًا. الدفع يؤكد الحجز.\nإذا لم تدفع في الوقت المحدد يُلغى الحجز ولا يُخصم منك أي مبلغ.';

  @override
  String get manualS5Tip => 'أبقِ الإشعارات مفعّلة لتعرف لحظة رد المحترف.';

  @override
  String get manualS6Title => 'في يوم تنفيذ العمل';

  @override
  String get manualS6Summary => 'تابع المحترف، وابدأ المؤقت، ووافق على العمل.';

  @override
  String get manualS6Steps =>
      'افتح المهمة من تبويب المهام لترى حالتها المباشرة، بما في ذلك وقت خروج المحترف إليك ووقت وصوله.\nعند الوصول يصوّر المحترف باب منزلك. تحقق من الصورة، ثم أنشئ رمز البدء وسلّمه إليه. لا يبدأ المؤقت إلا عندما يدخله.\nتحتاج إلى وقت إضافي؟ اضغط على إضافة وقت. وإذا تجاوز العمل ما سمحت به فإنك توافق على الوقت الإضافي قبل خصمه.\nعند انتهاء العمل يتوقف المؤقت. راجع النتيجة ووافق عليها وأعطِ المحترف رمز الإنجاز. يتم الخصم النهائي عندها.';

  @override
  String get manualS6Tip =>
      'لا تعطِ الرمز إلا إذا كنت راضيًا: فالرموز تبدأ الوقت المدفوع وتنهيه.';

  @override
  String get manualS7Title => 'المدفوعات والمحفظة';

  @override
  String get manualS7Summary => 'ادفع من محفظتك أو ببطاقة أو نقدًا.';

  @override
  String get manualS7Steps =>
      'يعرض تبويب المحفظة رصيدك والأموال الداخلة والخارجة هذا الشهر وآخر معاملاتك.\nاضغط على إضافة رصيد وأدخل المبلغ وادفع بالبطاقة لشحن محفظتك.\nاحفظ بطاقاتك في طرق الدفع. تُعرض بطاقتك الأساسية أولًا.\nتظهر كل دفعة وكل عملية استرداد في سجل المدفوعات مع حالتها ومبلغها.\nتُعرض الأسعار والأرصدة بالعملة المحلية.';

  @override
  String get manualS7Tip => 'الدفع من المحفظة أسرع طريقة لتأكيد الحجز.';

  @override
  String get manualS8Title => 'أدر مهامك';

  @override
  String get manualS8Summary => 'كل ما يخص حجوزاتك في تبويب واحد.';

  @override
  String get manualS8Steps =>
      'يفتح تبويب المهام على أرقامك: الحجوزات النشطة والتقييمات التي أعطيتها ونسبة الإنجاز.\nتظهر مهمتك القادمة في بطاقة، ويمكنك التمرير بين عدة بطاقات. ومنها يمكنك مراسلة المحترف أو تتبع المهمة أو إرسال تذكير.\nاستخدم المهام المحجوزة والسجل والتقييمات للتنقل بين الأعمال القادمة والسابقة والتقييمات التي كتبتها.\nافتح أي مهمة لترى تفاصيلها، أو اطلب وقتًا جديدًا عبر إعادة الجدولة، أو ألغِها.';

  @override
  String get manualS8Tip => 'يمكن إرسال تذكير إلى المحترف مرة كل 15 دقيقة.';

  @override
  String get manualS9Title => 'الرسائل والمكالمات';

  @override
  String get manualS9Summary => 'تحدث مع المحترف قبل العمل وأثناءه وبعده.';

  @override
  String get manualS9Steps =>
      'يعرض تبويب الرسائل محادثاتك. ويبيّن رقم عدد الرسائل التي لم تقرأها.\nيمكنك في المحادثة إرسال نص وصور. وترى متى يكون المحترف متصلًا أو آخر ظهور له ومتى يكتب.\nاضغط على أيقونة الهاتف في المحادثة للاتصال بالمحترف داخل التطبيق.\nتُسرد المكالمات التي أُجريت لحجز ما في شاشة مهمته ضمن سجل المكالمات.';

  @override
  String get manualS9Tip =>
      'تُرسل تفاصيل حجزك إلى المحادثة تلقائيًا عند إرسال الطلب.';

  @override
  String get manualS10Title => 'قيّم وأبدِ رأيك';

  @override
  String get manualS10Summary => 'رأيك يساعد العملاء الآخرين على الاختيار.';

  @override
  String get manualS10Steps =>
      'عند اكتمال العمل قيّم المحترف من نجمة إلى خمس نجوم واكتب تعليقًا.\nيمكنك تعديل تقييم من المهام، التقييمات، ما دام التعديل متاحًا.\nتأتي التقييمات المعروضة في ملف المحترف من عملاء حقيقيين. وتجد تقييمك وعدد تقييماتك في حسابك.';

  @override
  String get manualS10Tip =>
      'التعليقات المحددة، مثل ما سار على ما يرام، هي الأكثر فائدة.';

  @override
  String get manualS11Title => 'إذا حدث خطأ ما';

  @override
  String get manualS11Summary => 'أبلغ عن مشكلة واحصل على المساعدة.';

  @override
  String get manualS11Steps =>
      'في المهمة اضغط على الإبلاغ عن مشكلة، واشرح ما حدث وأرفق صورًا. يراجع الدعم الأمر ويبقى دفع هذا الحجز معلّقًا خلال ذلك.\nيمكنك سحب النزاع في أي وقت، وعندها يُرفع التعليق عن الدفع.\nولأي أمر آخر، اذهب إلى حسابي، المساعدة والدعم لبدء طلب ومتابعة الردود.\nتظهر المبالغ المستردة في سجل المدفوعات.';

  @override
  String get manualS11Tip =>
      'أضف الصور والتفاصيل مبكرًا: يساعد ذلك الدعم على الحسم أسرع.';

  @override
  String get manualS12Title => 'حسابك وإعداداتك';

  @override
  String get manualS12Summary => 'اجعل لاتاش يعمل بالطريقة التي تناسبك.';

  @override
  String get manualS12Steps =>
      'المعلومات الشخصية: غيّر اسمك ورقم هاتفك وصورتك.\nالعناوين المحفوظة والمحترفون المفضلون: احتفظ بالأماكن والأشخاص الذين تستخدمهم أكثر.\nاللغة: اختر الإنجليزية أو العربية (الفصحى) أو الدارجة المغربية أو الفرنسية أو الإسبانية. وتتبع الإشعارات والرسائل البريدية اختيارك أيضًا.\nالخصوصية والأمان: غيّر كلمة المرور، واطّلع على الأجهزة المسجّلة الدخول، وسجّل الخروج من جهاز واحد أو من جميعها.\nادعُ أصدقاءك: شارك رمز الإحالة الخاص بك واربح مكافآت عند انضمام أصدقائك.\nتقييم التطبيق وتسجيل الخروج في أسفل تبويب حسابي.';

  @override
  String get manualS12Tip =>
      'بعد تغيير كلمة المرور يتم تسجيل خروجك من جميع الأجهزة.';

  @override
  String get manualS13Title => 'إجابات سريعة';

  @override
  String get manualS13Summary => 'الأسئلة التي يطرحها العملاء أكثر من غيرها.';

  @override
  String get manualS13Steps =>
      'هل يُخصم مني مبلغ عند إرسال الطلب؟ || لا. تدفع فقط بعد قبول المحترف، وأنت تختار الطريقة.\nماذا لو لم يرد المحترف؟ || راسله من شاشة تم إرسال الطلب، أو أرسل تذكيرًا من تبويب المهام، أو اسحب الطلب واحجز مع شخص آخر.\nهل يمكنني تغيير الوقت؟ || نعم. افتح المهمة واضغط على إعادة الجدولة لطلب وقت جديد.\nكيف أضيف مالًا إلى محفظتي؟ || تبويب المحفظة، إضافة رصيد، ثم أدخل المبلغ وادفع بالبطاقة.\nأين أجد أعمالي السابقة؟ || تبويب المهام، السجل.\nكيف أغيّر لغة التطبيق؟ || حسابي، اللغة.';

  @override
  String get manualS13Tip =>
      'ما زلت عالقًا؟ تواصل مع الدعم من حسابي، المساعدة والدعم.';

  @override
  String uiMapAway(String distance) {
    return 'على بعد $distance';
  }

  @override
  String get uiMapAtAddress => 'عند عنوانك';

  @override
  String get uiMapRecenter => 'إظهار الموقعين';

  @override
  String get uiMapExpand => 'توسيع الخريطة';

  @override
  String get uiMapMinimize => 'تصغير الخريطة';

  @override
  String get pwdStrengthTitle => 'قوة كلمة المرور';

  @override
  String get pwdStrengthWeak => 'ضعيفة';

  @override
  String get pwdStrengthMedium => 'متوسطة';

  @override
  String get pwdStrengthStrong => 'قوية';

  @override
  String get pwdRuleLength => '8 أحرف';

  @override
  String get pwdRuleLetter => 'Aa';

  @override
  String get pwdRuleNumber => '123';

  @override
  String get pwdRuleSpecial => '@#\$';

  @override
  String get valPasswordRules =>
      'استخدم 8 أحرف على الأقل مع حرف ورقم ورمز خاص.';

  @override
  String get supportLiveChatTitle => 'الدردشة المباشرة';

  @override
  String get supportLiveChatSubtitle => 'تحدّث مع فريق الدعم مباشرةً';

  @override
  String get supportLiveChatStart => 'ابدأ الدردشة';

  @override
  String get supportLiveChatContinue => 'تابع الدردشة';

  @override
  String get supportLiveChatUnavailable =>
      'الدردشة المباشرة غير متاحة الآن. أرسل لنا طلبًا بدلًا من ذلك.';

  @override
  String get supportLiveChatPrompt => 'كيف يمكننا مساعدتك؟';

  @override
  String get supportLiveChatHint => 'اكتب رسالتك الأولى…';

  @override
  String get supportLiveChatSubject => 'الدردشة المباشرة';

  @override
  String get supportAgentTyping => 'الدعم يكتب…';

  @override
  String get errLiveChatNotStarted => 'تعذّر بدء الدردشة. حاول مرة أخرى.';

  @override
  String disputeReportedOn(String date) {
    return 'تم الإبلاغ في $date';
  }

  @override
  String disputeDecidedOn(String date) {
    return 'تقرر في $date';
  }

  @override
  String disputeEvidenceDue(String date) {
    return 'الموعد النهائي $date';
  }

  @override
  String get disputeRefundPending => 'الاسترداد قيد المعالجة';

  @override
  String get disputeRefundSent => 'تم إرسال المبلغ المسترد';

  @override
  String get disputeRefundFailed => 'لم يتم الاسترداد. سيتابع فريق الدعم معك.';

  @override
  String get disputeRefundTransferred => 'تم دفع المبلغ المسترد بالتحويل';

  @override
  String get disputeFilterAll => 'الكل';

  @override
  String get disputeFilterActive => 'النشطة';

  @override
  String get disputeFilterClosed => 'المغلقة';

  @override
  String get disputeNoneActive => 'لا توجد نزاعات نشطة.';

  @override
  String get disputeNoneClosed => 'لا توجد نزاعات مغلقة بعد.';

  @override
  String get disputeRatingCommentHint => 'أخبرنا بالمزيد (اختياري)';

  @override
  String get homeNearbyTaskers => 'محترفون بالقرب منك';

  @override
  String get homeNearbyClosest => 'الأقرب إليك أولاً';

  @override
  String get homeNearbyTopRated => 'الأعلى تقييماً بالقرب منك';

  @override
  String get homeNearbyElite => 'محترفو Elite بالقرب منك';

  @override
  String get homeNoNearbyTaskers => 'لا يوجد محترفون بالقرب منك بعد.';

  @override
  String get homeNoNearbyElite => 'لا يوجد محترفو Elite بالقرب منك بعد.';

  @override
  String uiFavouriteTaskerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محترف مفضل',
      many: '$count محترفًا مفضلًا',
      few: '$count محترفين مفضلين',
      two: 'محترفان مفضلان',
      one: 'محترف مفضل واحد',
      zero: 'لا يوجد محترفون مفضلون',
    );
    return '$_temp0';
  }

  @override
  String get homeDraftTitle => 'أكمل حجزك';

  @override
  String get homeDraftResume => 'متابعة';

  @override
  String get homeDraftDiscard => 'حذف المسودة';

  @override
  String get homeDraftNoTime => 'اختر التاريخ والوقت';

  @override
  String get locationMapCurrent => 'موقعك الحالي';

  @override
  String get locationMapSelected => 'الموقع المحدد';

  @override
  String get locationMapConfirm => 'تأكيد الموقع';

  @override
  String get locationMapRecenter => 'إعادة توسيط الخريطة';

  @override
  String get locationMapZoomIn => 'تكبير';

  @override
  String get locationMapZoomOut => 'تصغير';

  @override
  String get locationMapPinned => 'الموقع المحدد بالدبوس';

  @override
  String get locationMapDragHint => 'حرّك الخريطة لوضع الدبوس';

  @override
  String get locationMapFinding => 'جارٍ البحث عن العنوان…';

  @override
  String get locationMapSaved => 'العنوان المحفوظ';

  @override
  String get uiEditAddress => 'تعديل العنوان';

  @override
  String get uiAddressLocationLabel => 'الموقع';

  @override
  String get uiChangeOnMap => 'تغيير على الخريطة';

  @override
  String get errCouldNotUpdateAddress => 'تعذّر تحديث العنوان';

  @override
  String get uiServicesOffered => 'الخدمات';

  @override
  String get uiExperienceUnderYear => 'خبرة أقل من سنة';

  @override
  String uiExperienceYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة خبرة',
      many: '$count سنة خبرة',
      few: '$count سنوات خبرة',
      two: 'سنتان خبرة',
      one: 'سنة خبرة واحدة',
      zero: '$count سنة خبرة',
    );
    return '$_temp0';
  }

  @override
  String get callPillMissedVoice => 'مكالمة صوتية فائتة';

  @override
  String get callPillMissedVideo => 'مكالمة فيديو فائتة';

  @override
  String get callPillNoAnswerVoice => 'مكالمة صوتية بدون رد';

  @override
  String get callPillNoAnswerVideo => 'مكالمة فيديو بدون رد';

  @override
  String get callPillCancelledVoice => 'تم إلغاء المكالمة الصوتية';

  @override
  String get callPillCancelledVideo => 'تم إلغاء مكالمة الفيديو';

  @override
  String get callPillDeclinedVoice => 'تم رفض المكالمة الصوتية';

  @override
  String get callPillDeclinedVideo => 'تم رفض مكالمة الفيديو';

  @override
  String get cancelReasonHeading => 'السبب';

  @override
  String get cancelReasonOther => 'أخرى';

  @override
  String get cancelReasonHint => 'اكتب سببك الخاص…';

  @override
  String get cancelReasonTooShort => 'يرجى كتابة المزيد قليلًا';

  @override
  String get reqCardTitle => 'طلب حجز جديد';

  @override
  String get reqCardService => 'الخدمة';

  @override
  String get reqCardWhen => 'الوقت';

  @override
  String get reqCardWhere => 'المكان';

  @override
  String get reqCardEstimate => 'التقدير';

  @override
  String get reqCardPayment => 'الدفع';

  @override
  String get reqCardFinalPrice => 'يُحدَّد السعر النهائي عند إنهاء العمل';

  @override
  String get reqCardDetails => 'تفاصيل المهمة';

  @override
  String get reqCardPhotosAttached => 'تم إرفاق صور للعمل.';

  @override
  String reqCardPhotosOnRequest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور للعمل في طلب الحجز.',
      one: 'صورة واحدة للعمل في طلب الحجز.',
    );
    return '$_temp0';
  }

  @override
  String get errCouldNotOpenLink => 'تعذّر فتح الرابط';

  @override
  String get rateThisTasker => 'قيّم هذا المقدّم';

  @override
  String get rateGiveReview => 'اكتب تقييمًا';

  @override
  String get rateTapEachHint => 'اضغط على النجوم لتقييم كل بند';

  @override
  String get rateAspectService => 'الخدمة';

  @override
  String get rateAspectCommunication => 'التواصل';

  @override
  String get rateAspectBehaviour => 'السلوك';

  @override
  String get rateAspectRate => 'السعر';

  @override
  String get myReviewsTitle => 'تقييماتي';

  @override
  String get myReviewsRowSubtitle => 'ما قاله مقدمو الخدمة عنك، وتقييماتك';

  @override
  String get myReviewsAboutMe => 'عني';

  @override
  String get myReviewsIWrote => 'كتبتها';

  @override
  String get myReviewsEmptyAboutMe =>
      'تظهر هنا تقييمات مقدمي الخدمة بعد إنهاء المهام.';

  @override
  String get myReviewsEmptyWritten =>
      'تظهر هنا التقييمات التي تكتبها عن مقدمي الخدمة.';

  @override
  String myReviewsNoneWithStars(int stars) {
    return 'لا توجد تقييمات بـ $stars نجوم. اضغط على الصف مرة أخرى لرؤيتها كلها.';
  }

  @override
  String myReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييمات',
      one: 'تقييم واحد',
    );
    return '$_temp0';
  }

  @override
  String get myReviewsYouReviewed => 'قيّمت';

  @override
  String get myReviewsViewTask => 'عرض المهمة';

  @override
  String get myReviewsEdit => 'تعديل التقييم';

  @override
  String get myReviewsDelete => 'حذف التقييم';

  @override
  String get myReviewsDeleteTitle => 'حذف هذا التقييم؟';

  @override
  String get myReviewsDeleteBody => 'سيُحذف تقييمك نهائيًا.';

  @override
  String get myReviewsSomeone => 'مقدم خدمة';

  @override
  String get okReviewDeleted => 'تم حذف التقييم';

  @override
  String get errCouldNotDeleteReview => 'تعذّر حذف تقييمك';

  @override
  String get myReviewsEditShort => 'تعديل';

  @override
  String get myReviewsDeleteShort => 'حذف';

  @override
  String get privacyThisDevice => 'هذا الجهاز';

  @override
  String get activityPaymentTitle => 'تم استلام الدفع';

  @override
  String get activityPaymentNote => 'تم تسجيل الدفع بنجاح';

  @override
  String get activityCashSelectedTitle => 'تم اختيار الدفع نقدًا';

  @override
  String get activityCashSelectedNote => 'ستدفع للمهني في الموقع';

  @override
  String get activityCashReceivedTitle => 'تم استلام النقد';

  @override
  String get activityCashReceivedNote => 'أكد المهني دفعتك النقدية';

  @override
  String get activityRefundTitle => 'استرداد';

  @override
  String get activityRefundNote => 'سجّلت المنصة حالة الاسترداد';

  @override
  String get activityHeadingTitle => 'المهني في الطريق';

  @override
  String get activityHeadingNote => 'المهني متجه إليك';

  @override
  String get activityArrivedTitle => 'وصل المهني';

  @override
  String get activityArrivedNote => 'سجّل المهني وصوله';

  @override
  String get activityStartedTitle => 'بدأت المهمة';

  @override
  String get activityStartedNote => 'العمل جارٍ الآن';

  @override
  String get activityCompletedTitle => 'اكتملت المهمة';

  @override
  String get activityCompletedNote => 'تم وضع علامة على المهمة كمكتملة';

  @override
  String get activityReviewTitle => 'تم استلام تقييم';

  @override
  String get activityReviewNote => 'تم ترك تقييم لهذه المهمة';

  @override
  String get activityDisputeTitle => 'تم فتح نزاع';

  @override
  String get activityDisputeNote => 'تم تقديم نزاع';

  @override
  String get activityDisputeResolvedTitle => 'تم حل النزاع';

  @override
  String get activityDisputeResolvedNote => 'تم إغلاق النزاع';

  @override
  String get activityInvoiceTitle => 'الفاتورة جاهزة';

  @override
  String get activityInvoiceNote => 'فاتورتك متاحة';

  @override
  String get activityReceiptTitle => 'إيصال الدفع جاهز';

  @override
  String get activityReceiptNote => 'إيصال الدفع متاح';

  @override
  String get activityReceiptExplain =>
      'هذا إيصال دفعك. ستصدر الفاتورة النهائية بعد إكمال المهمة.';

  @override
  String get activityArrivalProofTitle => 'صورة الوصول';

  @override
  String get activityArrivalProofNote => 'شاركها المهني عند وصوله';

  @override
  String get activityCompletionProofTitle => 'إثبات الإنجاز';

  @override
  String get activityCompletionProofNote => 'شاركها المهني عند الانتهاء';

  @override
  String get activityOtherTitle => 'تحديث الحجز';

  @override
  String get activityOtherNote => 'سجّلته Latache';

  @override
  String get activityRefundAmount => 'مبلغ الاسترداد';

  @override
  String get activityRefundedAmount => 'المبلغ المسترد';

  @override
  String get activityRefundProcessing => 'الاسترداد قيد المعالجة';

  @override
  String get activityRefundCompleted => 'اكتمل الاسترداد';

  @override
  String get activityTotalPaid => 'إجمالي المدفوع';

  @override
  String get activityViewPdf => 'عرض PDF';

  @override
  String get activityRateTasker => 'قيّم المهني';

  @override
  String get activityEditRating => 'عدّل تقييمك';

  @override
  String get activityRatingSaved => 'شكرًا على تقييمك';

  @override
  String get activityRatingFailed =>
      'تعذّر حفظ تقييمك. يرجى المحاولة مرة أخرى.';

  @override
  String get activityRowService => 'الخدمة';

  @override
  String get activityRowWhen => 'الموعد';

  @override
  String get activityRowMethod => 'الطريقة';

  @override
  String get activityRowServiceAmount => 'مبلغ الخدمة';

  @override
  String get activityRowPlatformFee => 'رسوم المنصة';

  @override
  String get activityRowTotal => 'المجموع';

  @override
  String get activityRowRefunded => 'المسترد';

  @override
  String get activityRowInvoice => 'فاتورة';

  @override
  String get activityRowReceipt => 'إيصال';

  @override
  String get invoiceDocTitle => 'الفاتورة';

  @override
  String get invoiceReceiptTitle => 'إيصال الدفع';

  @override
  String get invoiceOpenFailed =>
      'تعذّر فتح هذا المستند. يرجى المحاولة مرة أخرى.';

  @override
  String get authReferralAsk => 'لديك رمز إحالة؟';

  @override
  String get authReferralLabel => 'رمز الإحالة (اختياري)';

  @override
  String get authReferralHint => 'رمز من صديق دعاك';

  @override
  String get authReferralLength => 'رموز الإحالة من 8 إلى 20 حرفًا';

  @override
  String get authReferralApplied => 'تم تطبيق رمز الإحالة';

  @override
  String get authReferralRejected => 'تعذّر استخدام رمز الإحالة الخاص بك';

  @override
  String get taskOvertimeLater =>
      'إذا احتاجت المهمة وقتًا أطول، يواصل المهني العمل. ستوافق على الوقت الإضافي في النهاية.';

  @override
  String taskOvertimeRunning(String time) {
    return 'تجاوز الوقت: +$time';
  }

  @override
  String get taskOvertimeApproveAtEnd =>
      'ستوافق على الوقت الإضافي عند انتهاء المهمة.';

  @override
  String get cancelQuoteLateTitle => 'تُطبّق رسوم الإلغاء المتأخر';

  @override
  String get cancelQuotePaid => 'دفعت';

  @override
  String get cancelQuoteFee => 'رسوم الإلغاء المتأخر';

  @override
  String get cancelQuoteRefund => 'تسترد';

  @override
  String get cancelQuoteFreeTitle => 'إلغاء مجاني';

  @override
  String cancelQuoteFreeBody(String amount) {
    return 'ستسترد المبلغ كاملًا $amount.';
  }

  @override
  String cancelQuoteFreeUntil(String when) {
    return 'الإلغاء مجاني حتى $when';
  }

  @override
  String get withdrawTitle => 'السحب إلى البنك';

  @override
  String get withdrawAvailable => 'المتاح للسحب';

  @override
  String get withdrawAmount => 'المبلغ';

  @override
  String get withdrawMax => 'الحد الأقصى';

  @override
  String get withdrawAmountMin => 'أدخل 1.00 على الأقل';

  @override
  String withdrawAmountTooHigh(String amount) {
    return 'يمكنك سحب ما يصل إلى $amount';
  }

  @override
  String get withdrawHolder => 'اسم صاحب الحساب';

  @override
  String get withdrawHolderHint => 'كما يظهر في حسابك البنكي';

  @override
  String get withdrawHolderMissing => 'أدخل اسم صاحب الحساب';

  @override
  String get withdrawIban => 'IBAN أو RIB';

  @override
  String get withdrawIbanHelp => 'يتكون RIB المغربي من 24 رقمًا.';

  @override
  String get withdrawIbanInvalid => 'تحقق من IBAN أو RIB';

  @override
  String get withdrawBank => 'اسم البنك (اختياري)';

  @override
  String get withdrawBankHint => 'مثال: التجاري وفا بنك';

  @override
  String get withdrawReviewNote =>
      'يُحجز المبلغ فورًا. تراجع Latache الطلب ثم ترسل التحويل البنكي.';

  @override
  String get withdrawSubmit => 'طلب السحب';

  @override
  String get withdrawSent => 'تم طلب السحب. سنعلمك عند إرساله.';

  @override
  String get withdrawUnavailable =>
      'السحب إلى البنك غير متاح بعد. تواصل مع الدعم إذا احتجت إلى رصيدك.';

  @override
  String get withdrawHistory => 'عمليات السحب';

  @override
  String get withdrawNone => 'لا توجد عمليات سحب بعد.';

  @override
  String get withdrawStatusPaid => 'تم الإرسال';

  @override
  String get withdrawStatusProcessing => 'قيد المعالجة';

  @override
  String get withdrawStatusReview => 'قيد المراجعة';

  @override
  String get withdrawStatusRejected => 'مرفوض';

  @override
  String get withdrawStatusFailed => 'فشل';

  @override
  String get withdrawStatusCancelled => 'ملغى';

  @override
  String get invoicesTitle => 'الفواتير';

  @override
  String get invoicesEmpty => 'ستظهر فواتيرك وإيصالاتك هنا بعد دفعك لمهمة.';

  @override
  String get invoicesLoadFailed => 'تعذّر تحميل فواتيرك.';

  @override
  String get invoiceKindInvoice => 'فاتورة';

  @override
  String get invoiceKindReceipt => 'إيصال الدفع';

  @override
  String get invoiceKindCreditNote => 'إشعار دائن (استرداد)';

  @override
  String get invoiceKindLateCancellation => 'إلغاء متأخر';

  @override
  String get invoiceKindDeposit => 'إيصال الوديعة';

  @override
  String get invoiceVoided => 'ملغاة';

  @override
  String get walletQuickWithdraw => 'سحب';

  @override
  String get walletQuickHistory => 'السجل';
}

/// The translations for Arabic, as used in Morocco (`ar_MA`).
class AppLocalizationsArMa extends AppLocalizationsAr {
  AppLocalizationsArMa() : super('ar_MA');

  @override
  String get languageName => 'اللغة';

  @override
  String get languageSubtitle => 'لغة ديال التطبيق';

  @override
  String get languagePickerTitle => 'ختار اللغة ديالك';

  @override
  String get languagePickerSubtitle =>
      'لاتاش غادي تستعمل هاد اللغة فالتطبيق، وفالإشعارات والإيميلات لي كنصيفطو ليك.';

  @override
  String get appearanceTitle => 'الشكل';

  @override
  String get appearanceSubtitle => 'ختار كيفاش يبان لاتاش فهاد التيليفون.';

  @override
  String get appearanceSystem => 'بحال التيليفون';

  @override
  String get appearanceLight => 'فاتح';

  @override
  String get appearanceDark => 'غامق';

  @override
  String get appearanceFollowsPhone =>
      'لاتاش كيتبدل مع الوضع الفاتح ولا الغامق ديال التيليفون ديالك.';

  @override
  String get appearanceStays =>
      'لاتاش غادي يبقى هكا كيفما كان الإعداد ديال التيليفون.';

  @override
  String get themeSwitchToDark => 'دوز للوضع الغامق';

  @override
  String get themeSwitchToLight => 'دوز للوضع الفاتح';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTasks => 'الخدمات';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navWallet => 'المحفظة';

  @override
  String get navProfile => 'الحساب';

  @override
  String get actionCancel => 'لغي';

  @override
  String get actionSave => 'سجّل';

  @override
  String get actionRetry => 'عاود جرّب';

  @override
  String get actionClose => 'سدّ';

  @override
  String get actionContinue => 'كمّل';

  @override
  String get actionApprove => 'وافق';

  @override
  String get actionDecline => 'رفض';

  @override
  String get actionAccept => 'قبل';

  @override
  String get profileAccount => 'الحساب';

  @override
  String get profilePreferences => 'الخيارات';

  @override
  String get profileSupport => 'المساعدة';

  @override
  String get profilePersonalInformation => 'المعلومات ديالك';

  @override
  String get profilePersonalInformationSubtitle => 'بدّل المعلومات ديالك';

  @override
  String get profileSavedAddresses => 'العناوين المحفوظة';

  @override
  String get profileSavedTaskers => 'الخدامة المفضلين';

  @override
  String get profilePaymentMethods => 'طرق الخلاص';

  @override
  String get profilePrivacy => 'الخصوصية والأمان';

  @override
  String get profilePrivacySubtitle => 'كلمة السر، التحقق بجوج خطوات';

  @override
  String get profileRateApp => 'قيّم التطبيق';

  @override
  String get profileRateAppSubtitle => 'قول لينا رأيك';

  @override
  String get profileHelp => 'المساعدة والدعم';

  @override
  String get profileHelpSubtitle => 'تواصل مع الدعم، الطلبات والشكايات ديالك';

  @override
  String get profileLogOut => 'خروج';

  @override
  String get profileLogOutConfirm => 'بغيتي تخرج من لاتاش؟';

  @override
  String get bookingStatusPending => 'كيتسنّى';

  @override
  String get bookingStatusPaymentDue => 'خاصك تخلّص';

  @override
  String get bookingStatusBooked => 'محجوز';

  @override
  String get bookingStatusOnTheWay => 'فالطريق';

  @override
  String get bookingStatusArrived => 'وصل';

  @override
  String get bookingStatusInProgress => 'خدّام دابا';

  @override
  String get bookingStatusAwaitingApproval => 'كيتسنّى الموافقة ديالك';

  @override
  String get bookingStatusCompleted => 'سالا';

  @override
  String get bookingStatusCancelled => 'تلغى';

  @override
  String get bookingStatusDisputed => 'فالمراجعة';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count سوايع',
      two: 'ساعتين',
      one: 'ساعة',
      zero: '$count ساعة',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقايق',
      two: 'دقيقتين',
      one: 'دقيقة',
      zero: '$count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatService => 'شنو هي الخدمة لي محتاجها؟';

  @override
  String get homeServiceCategories => 'أنواع الخدمات';

  @override
  String get homeFeaturedTaskers => 'خدامة مميزين';

  @override
  String get homeTopRated => 'أحسن تقييم حدّاك هاد السيمانة';

  @override
  String get homeViewAll => 'شوف الكل';

  @override
  String get homeFindTasker => 'قلّب على خدّام';

  @override
  String get homePickTrade => 'ختار حرفة باش تشوف شكون قريب منك';

  @override
  String get homeSavedTaskers => 'الخدامة المفضلين';

  @override
  String get homeYourSavedTaskers => 'الخدامة المفضلين';

  @override
  String get homeNoReviews =>
      'مازال ماكاين حتى تقييم — كون أول واحد لي يخدم معاه.';

  @override
  String get homeViewProfile => 'شوف البروفيل';

  @override
  String get homeBookNow => 'حجز دابا';

  @override
  String get homeBookAgain => 'عاود حجز';

  @override
  String get homeApplyFilters => 'طبّق الفلاتر';

  @override
  String get homeDistance => 'المسافة';

  @override
  String get homeHourlyRate => 'الثمن فالساعة';

  @override
  String get homeExperience => 'التجربة';

  @override
  String get homeJobsDone => 'الخدمات لي تسالاو';

  @override
  String get homeSearchAddress => 'قلّب على زنقة، حي ولا مدينة';

  @override
  String get homeAddressHint =>
      'بدا كتب العنوان، ولا استعمل الموقع ديالك دابا.';

  @override
  String get homeSelectDateTime => 'برمج المهمة ديالك';

  @override
  String get homeDateTime => 'النهار والوقت';

  @override
  String get homeDate => 'النهار';

  @override
  String get homeTime => 'الوقت';

  @override
  String get homeFlexible => 'مرن';

  @override
  String get homeToday => 'اليوم';

  @override
  String get homePhotosOfJob => 'تصاور ديال الخدمة';

  @override
  String get homeAddPhotos => 'زيد تصاور ديال الخدمة';

  @override
  String get homeRemovePhoto => 'حيّد التصويرة';

  @override
  String get homeContinueToPayment => 'كمّل الحجز';

  @override
  String get bookingVenueTitle => 'فين غادي تكون الخدمة؟';

  @override
  String get bookingVenueLabel => 'عنوان البلاصة';

  @override
  String get bookingVenueHint => 'الزنقة، العمارة، الحي';

  @override
  String get bookingVenueNote =>
      'تعمّر من موقع الخدمة. بدّلو إلا كانت الخدمة فبلاصة أخرى.';

  @override
  String get bookingSuiteLabel => 'الشقة / الطابق';

  @override
  String get bookingSuiteHint => 'شقة 4ب، الطابق 2 (اختياري)';

  @override
  String get errEnterVenueAddress => 'كتب العنوان فين غادي تكون الخدمة';

  @override
  String get homeCostEstimate => 'راجع الحجز ديالك';

  @override
  String get homeService => 'الخدمة';

  @override
  String get homeServiceTotal => 'مجموع الخدمة';

  @override
  String get homePlatformFee => 'رسوم المنصة';

  @override
  String get homeServiceSurcharge => 'زيادة على الخدمة';

  @override
  String get homeTip => 'البقشيش';

  @override
  String get homeDonation => 'تبرع';

  @override
  String get homeTotalCost => 'الثمن الإجمالي';

  @override
  String get homeEstimatedTime => 'الوقت المقدّر';

  @override
  String get homeLocation => 'الموقع';

  @override
  String get homeTasker => 'الخدّام';

  @override
  String get homeTaskerProfile => 'البروفيل ديال الخدّام';

  @override
  String get homeTaskDetails => 'تفاصيل الخدمة';

  @override
  String get homeTrackTask => 'تبّع الخدمة';

  @override
  String get homeViewInTasks => 'شوفها فالخدمات';

  @override
  String get homeBackToTasks => 'رجع للخدمات';

  @override
  String get homeMessageTasker => 'صيفط للخدّام';

  @override
  String get homeChoosePayment => 'ختار طريقة الخلاص';

  @override
  String get homeCash => 'كاش';

  @override
  String get homeCashSubtitle => 'خلّص الخدّام فاليد منين تسالا الخدمة';

  @override
  String get tasksBooked => 'الخدمات المحجوزة';

  @override
  String get tasksHistory => 'التاريخ';

  @override
  String get tasksReviews => 'التقييمات';

  @override
  String get tasksNoBooked => 'مازال ماعندك حتى خدمة محجوزة.';

  @override
  String get tasksNoPast => 'مازال ماكاين حتى خدمة فاتت.';

  @override
  String get tasksNoReviews => 'مازال ماخليتي حتى تقييم.';

  @override
  String get tasksShowMore => 'وري خدمات أخرى';

  @override
  String get tasksPreviouslyHired => 'خدمتي معاهم قبل';

  @override
  String get tasksPreviouslyHiredSubtitle => 'خدامة خدمتي معاهم من قبل';

  @override
  String get tasksTotalBookings => 'الحجوزات الجارية';

  @override
  String get tasksAvgRating => 'التقييمات اللي عطيتي';

  @override
  String get profileAvgRating => 'معدل التقييم';

  @override
  String get tasksCompletionRate => 'نسبة الإكمال';

  @override
  String get tasksStatActiveHint => 'مفتوحة دابا';

  @override
  String get tasksStatRatingHint => 'المعدل اللي عطيتي للخدامة';

  @override
  String get tasksStatCompletionHint => 'تكملات ماشي تلغات';

  @override
  String get tasksJobDay => 'نهار الخدمة';

  @override
  String get tasksRequested => 'تطلبات';

  @override
  String get tasksSendReminder => 'صيفط تذكير';

  @override
  String get tasksStartChat => 'بدا الشات';

  @override
  String get tasksEdit => 'بدّل';

  @override
  String get tasksView => 'شوف';

  @override
  String get msgTitle => 'الرسائل';

  @override
  String get msgEmpty => 'مازال ماكاين حتى رسالة — سلّم عليه.';

  @override
  String get msgSend => 'صيفط';

  @override
  String get msgHint => 'كتب رسالة';

  @override
  String get msgSendPhotos => 'صيفط تصاور';

  @override
  String get msgAddMorePhotos => 'زيد تصاور أخرى';

  @override
  String get walletTitle => 'المحفظة ديالي';

  @override
  String get walletLatache => 'محفظة لاتاش';

  @override
  String get walletAddFunds => 'زيد فلوس';

  @override
  String get walletAmount => 'المبلغ';

  @override
  String get walletRecentTransactions => 'آخر المعاملات';

  @override
  String get walletMoneyIn => 'داخل';

  @override
  String get walletMoneyOut => 'خارج';

  @override
  String get walletPaymentMethods => 'طرق الخلاص';

  @override
  String get walletAddPaymentMethod => 'زيد طريقة خلاص';

  @override
  String get walletAddCard => 'زيد كارط جديدة';

  @override
  String get walletNoCards => 'مازال ماكاين حتى كارط محفوظة.';

  @override
  String get walletNoCardsHint => 'ماكاين حتى كارط — زيد وحدة باش تخلّص بزربة.';

  @override
  String get walletBookingStatus => 'حالة الحجز';

  @override
  String get walletBookingTotal => 'مجموع الحجز';

  @override
  String get walletPaymentReference => 'مرجع الخلاص';

  @override
  String get walletDirection => 'الاتجاه';

  @override
  String get supportTitle => 'المساعدة والدعم';

  @override
  String get supportHowCanWeHelp => 'كيفاش نقدرو نعاونوك؟';

  @override
  String get supportContact => 'تواصل مع الدعم';

  @override
  String get supportYourRequests => 'الطلبات ديالك';

  @override
  String get supportYourDisputes => 'الشكايات ديالك';

  @override
  String get supportDisputesSubtitle => 'مشاكل لي بلّغتي بيهم فخدمة';

  @override
  String get supportNoRequests => 'مازال ماكاين حتى طلب.';

  @override
  String get supportSubject => 'الموضوع';

  @override
  String get supportTellUsMore => 'عاود لينا كثر';

  @override
  String get supportWhatIsItAbout => 'على شنو؟';

  @override
  String get supportScreenshots => 'تصاور ديال الشاشة';

  @override
  String get supportSendToSupport => 'صيفط للدعم';

  @override
  String get supportWriteToSupport => 'كتب للدعم';

  @override
  String get supportCloseRequest => 'تسدّ هاد الطلب؟';

  @override
  String get supportReopen => 'مازال محتاج مساعدة؟ عاود افتح';

  @override
  String get supportSendRating => 'صيفط التقييم';

  @override
  String get taskJobDetails => 'تفاصيل الخدمة';

  @override
  String get taskPayment => 'الخلاص';

  @override
  String get taskRate => 'الثمن';

  @override
  String get taskPlatformFee => 'رسوم المنصة';

  @override
  String get taskServiceCharge => 'رسوم الخدمة';

  @override
  String get taskDiscount => 'تخفيض';

  @override
  String get taskAddTime => 'زيد وقت';

  @override
  String get taskAddTimeWhenUp => 'تقدر تزيد الوقت من يسالي الوقت المحجوز.';

  @override
  String get uiTaskTimerTag => 'الكرونو';

  @override
  String get uiTaskNotes => 'ملاحظات الخدمة';

  @override
  String get uiFileComplaint => 'دير شكاية';

  @override
  String get uiElapsedTime => 'الوقت اللي دازّ';

  @override
  String get uiWorkUnderway => 'الخدمة جارية.';

  @override
  String get uiTimerStoppedLine => 'الكرونو وقف.';

  @override
  String get activeTimerOpen => 'حلّ الكرونو د الخدمة';

  @override
  String get activeTimerRunning => 'الكرونو خدّام';

  @override
  String get activeTimerPaused => 'الكرونو موقّف';

  @override
  String get activeTimerOver => 'فات الوقت المحجوز';

  @override
  String activeTimersCount(int count) {
    return '$count كرونوات خدّامين';
  }

  @override
  String get activeTimersHide => 'خبّي';

  @override
  String get scheduleMoreDates => 'تواريخ أخرى';

  @override
  String get scheduleNoSlotsDay => 'ما كاين حتى وقت';

  @override
  String get customSheetTitle => 'طلب وقت خاص';

  @override
  String customSheetNote(String name) {
    return 'ختار أي نهار وأي وقت. $name غادي يقبلو ولا يرفضو.';
  }

  @override
  String get customSheetDate => 'النهار';

  @override
  String get customSheetTime => 'الوقت';

  @override
  String get customSheetConfirm => 'طلب هاد الوقت';

  @override
  String get uiChooseATime => 'ختار وقت';

  @override
  String scheduleSlotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count د الأوقات',
      one: 'وقت واحد',
    );
    return '$_temp0';
  }

  @override
  String get taskAddMoreTime => 'زيد وقت آخر';

  @override
  String get taskReschedule => 'بدّل الوقت';

  @override
  String get taskMessageYourTasker => 'صيفط ميساج للخدّام ديالك';

  @override
  String get taskRequestNewTime => 'طلب وقت جديد';

  @override
  String get taskNewCode => 'كود جديد';

  @override
  String get taskCopyCode => 'كوبي الكود';

  @override
  String get taskCodeCopied => 'تنسخ الكود';

  @override
  String get taskGetCompletionCode => 'جيب كود السالي';

  @override
  String get taskApproveComplete => 'وافق وسالي';

  @override
  String get taskJobComplete => 'الخدمة سالات';

  @override
  String get taskUnderReview => 'هاد الحجز فالمراجعة';

  @override
  String get taskTopUpWallet => 'عمّر المحفظة';

  @override
  String get taskTryPaymentAgain => 'عاود جرّب الخلاص';

  @override
  String get taskReviewHint => 'شنو مشى مزيان؟ وشنو خاصو يتحسّن؟';

  @override
  String get authLogin => 'دخول';

  @override
  String get authCreateAccount => 'صاوب حساب';

  @override
  String get authEmail => 'الإيميل';

  @override
  String get authPassword => 'كلمة السر';

  @override
  String get authNewPassword => 'كلمة سر جديدة';

  @override
  String get authConfirmPassword => 'أكّد كلمة السر';

  @override
  String get authConfirmNewPassword => 'أكّد كلمة السر الجديدة';

  @override
  String get authResetPassword => 'بدّل كلمة السر';

  @override
  String get authSendResetCode => 'صيفط الكود';

  @override
  String get authVerifyContinue => 'أكّد وكمّل';

  @override
  String get authFirstName => 'الاسم';

  @override
  String get authLastName => 'النسب';

  @override
  String get authContinueGoogle => 'كمّل مع جوجل';

  @override
  String get authContinueApple => 'كمّل مع آبل';

  @override
  String get callAccept => 'جاوب';

  @override
  String get callDecline => 'رفض';

  @override
  String get callSpeaker => 'الهضرة بصوت عالي';

  @override
  String get callFlip => 'بدّل الكاميرا';

  @override
  String get disputeTitle => 'شكاية';

  @override
  String get disputeReportProblem => 'بلّغ على مشكل';

  @override
  String get disputeWhatWentWrong => 'شنو وقع؟';

  @override
  String get disputeTellUs => 'عاود لينا شنو وقع';

  @override
  String get disputePhotos => 'التصاور';

  @override
  String get disputeAddPhotos => 'زيد تصاور';

  @override
  String get disputeAddEvidence => 'زيد أدلة';

  @override
  String get disputeEvidenceHint => 'تصاور كتوري للدعم شنو وقع.';

  @override
  String get disputeSubmitReport => 'صيفط البلاغ';

  @override
  String get disputeWhatYouReported => 'شنو بلّغتي بيه';

  @override
  String get disputeUpdates => 'التحديثات والتعليقات';

  @override
  String get disputeAddComment => 'زيد تعليق';

  @override
  String get disputeNeedsEvidence => 'الدعم محتاج أدلة أخرى';

  @override
  String get disputeAppeal => 'عاود الطلب';

  @override
  String get disputeSendAppeal => 'صيفط الطلب';

  @override
  String get profileNotifications => 'الإشعارات';

  @override
  String get profileSaveChanges => 'سجّل التبديلات';

  @override
  String get profileYourName => 'السمية ديالك';

  @override
  String get profileEmail => 'الإيميل';

  @override
  String get profilePhone => 'التيليفون';

  @override
  String get profileDateOfBirth => 'تاريخ الازدياد';

  @override
  String get profileAccountType => 'نوع الحساب';

  @override
  String get profileTasksDone => 'الخدمات لي سالاو';

  @override
  String get profileAddAddress => 'زيد عنوان جديد';

  @override
  String get profileNoAddresses => 'مازال ماكاين حتى عنوان محفوظ.';

  @override
  String get profileLogOutQuestion => 'تخرج؟';

  @override
  String get profileLogOutBody => 'غادي تحتاج تدخل من جديد باش تحجز خدّام.';

  @override
  String get utilsPhoneNumber => 'رقم التيليفون';

  @override
  String get utilsSearchCountry => 'قلّب على بلاد ولا كود';

  @override
  String get utilsTakePhoto => 'صوّر';

  @override
  String get uiBack => 'رجع';

  @override
  String get uiRetry => 'عاود';

  @override
  String get uiTryAgain => 'عاود جرّب';

  @override
  String get uiChange => 'بدّل';

  @override
  String get serviceChooseTitle => 'ختار موقع الخدمة';

  @override
  String get serviceNoSavedAddresses =>
      'ما عندك حتى عنوان محفوظ. قلّب ولا ختار بلاصة فالخريطة.';

  @override
  String get servicePickOnMap => 'قلّب ولا ختار فالخريطة';

  @override
  String get serviceDefaultTag => 'الافتراضي';

  @override
  String get uiRemove => 'حيّد';

  @override
  String get uiUndo => 'رجّع';

  @override
  String get uiKeep => 'خلّيه';

  @override
  String get uiShowMore => 'وري كثر';

  @override
  String get uiStatus => 'الحالة';

  @override
  String get uiType => 'النوع';

  @override
  String get uiVerified => 'مُوثّق';

  @override
  String get uiFilters => 'الفلاتر';

  @override
  String get uiClearFilters => 'مسح الفلاتر';

  @override
  String get uiSelectCountry => 'ختار البلاد';

  @override
  String get uiNoInternet => 'ماكاينش الأنترنت. شوف الشبكة وعاود جرّب.';

  @override
  String get uiServerSlow => 'السيرفور طوّل باش يجاوب. عاود جرّب.';

  @override
  String get uiNoSession => 'السيرفور ماعطاش جلسة. عاود جرّب.';

  @override
  String get uiSignIn => 'دخول';

  @override
  String get uiWelcome => 'مرحبا!';

  @override
  String get uiForgotPassword => 'نسيتي كلمة السر؟';

  @override
  String get uiNotAMember => 'ماعندكش حساب؟ ';

  @override
  String get uiRegisterNow => 'سجّل دابا';

  @override
  String get uiAlreadyHaveAccount => 'عندك حساب؟ ';

  @override
  String get uiCreateAnAccount => 'صاوب حساب';

  @override
  String get uiEnterDetails => 'دخّل المعلومات ديالك باش تبدا';

  @override
  String get uiContinueAsGuest => 'كمّل كزائر';

  @override
  String get uiOrContinueWith => 'ولا كمّل مع';

  @override
  String get uiKeepBrowsing => 'كمّل التصفح';

  @override
  String get uiStaySignedIn => 'بقى داخل';

  @override
  String get uiVerifyAccount => 'أكّد الحساب';

  @override
  String get uiEnterCode => 'دخّل الكود ديال 6 أرقام';

  @override
  String get uiResendCode => 'عاود صيفط الكود';

  @override
  String get uiUseDifferentEmail => 'استعمل إيميل آخر';

  @override
  String get uiBackToLogin => 'رجع للدخول';

  @override
  String get uiAvailableBalance => 'الرصيد المتوفر';

  @override
  String get uiCurrentBalance => 'الرصيد دابا';

  @override
  String get uiAddFunds => 'زيد فلوس';

  @override
  String get uiTransactions => 'المعاملات';

  @override
  String get uiTransactionDetails => 'تفاصيل المعاملة';

  @override
  String get uiTransactionId => 'رقم المعاملة';

  @override
  String get uiNoTransactions => 'المعاملات ديالك غادي تبان هنا.';

  @override
  String get uiThisMonth => 'هاد الشهر';

  @override
  String get uiPaidFor => 'تخلّص على';

  @override
  String get uiPayWith => 'خلّص بـ';

  @override
  String get uiNewCard => 'كارط جديدة';

  @override
  String get uiAddCard => 'زيد كارط';

  @override
  String get uiCreditDebitCard => 'كارط بنكية';

  @override
  String get uiCardHolder => 'صاحب الكارط';

  @override
  String get uiSavePaymentMethod => 'سجّل طريقة الخلاص';

  @override
  String get uiManagePaymentMethods => 'دبّر طرق الخلاص';

  @override
  String get uiRemoveCard => 'تحيّد الكارط؟';

  @override
  String get uiWalletPayHint => 'خلّص الحجوزات ديالك ديركت من المحفظة';

  @override
  String get uiBookingSummary => 'ملخص الحجز';

  @override
  String get uiCostBreakdown => 'تفصيل الثمن';

  @override
  String get uiTotalAmount => 'المبلغ الإجمالي';

  @override
  String get uiTaskId => 'رقم الخدمة';

  @override
  String get uiPerHour => 'فالساعة';

  @override
  String get uiServiceLocation => 'موقع الخدمة';

  @override
  String get uiCertifications => 'الشهادات';

  @override
  String get uiJobsTogether => 'خدمات مشتركة';

  @override
  String get uiShowMoreTaskers => 'وري خدامة آخرين';

  @override
  String get uiNoSavedTaskers => 'مازال ماكاين حتى خدّام مفضل';

  @override
  String get uiTrustedPeople => 'الناس لي كتثق فيهم، جاهزين تعاود تحجز معاهم';

  @override
  String get uiViewTask => 'شوف الخدمة';

  @override
  String get uiAboutToStart => 'قريب يبدا';

  @override
  String get uiApproveFinished => 'وافق على الخدمة لي سالات';

  @override
  String get uiTimerStopped => 'الوقت توقف. وافق ملي تكون راضي.';

  @override
  String get uiTimerLoading => 'الوقت غادي يبان هنا ملي يتحمّل.';

  @override
  String get uiCheckWorkCode => 'شوف الخدمة، ومن بعد عطي كود السالي';

  @override
  String get uiNoMessages => 'مازال ماكاين حتى رسالة.';

  @override
  String get uiMessage => 'رسالة';

  @override
  String get uiVoiceCall => 'مكالمة صوتية';

  @override
  String get uiVideoCall => 'مكالمة فيديو';

  @override
  String get uiAvailableToDiscuss => 'متوفر باش تهضرو على أي تفاصيل';

  @override
  String get uiCloseRequest => 'سدّ الطلب';

  @override
  String get uiProblemSolved => 'المشكل ديالي تحلّ — سدّ الطلب';

  @override
  String get uiCloseRequestHint =>
      'دير هادشي ملي يتحلّ المشكل. تقدر تعاود تفتحو من بعد.';

  @override
  String get uiSendScreenshots => 'صيفط تصاور ديال الشاشة ولا تصاور';

  @override
  String get uiAddScreenshots => 'زيد تصاور ديال الشاشة ولا تصاور';

  @override
  String get uiUpToFive => 'حتى 5 فالمرة.';

  @override
  String get uiNoComments => 'مازال ماكاين حتى تعليق.';

  @override
  String get uiSendComment => 'صيفط التعليق';

  @override
  String get uiAppealDecision => 'عاود الطلب';

  @override
  String get uiWhyReview => 'علاش خاص القرار يتعاود فيه النظر؟';

  @override
  String get uiWithdraw => 'سحب';

  @override
  String get uiWithdrawDispute => 'سحب الشكاية';

  @override
  String get uiWithdrawDisputeQ => 'تسحب هاد الشكاية؟';

  @override
  String get uiWithdrawRequest => 'سحب الطلب';

  @override
  String get uiWithdrawRequestQ => 'تسحب هاد الطلب؟';

  @override
  String get uiKeepIt => 'خلّيه';

  @override
  String get uiContactSupportBooking => 'تواصل مع الدعم على هاد الحجز';

  @override
  String get uiMarkAllRead => 'علّم الكل كمقري';

  @override
  String get uiWhereHelp => 'فين محتاج المساعدة؟';

  @override
  String get uiLocationWhy => 'كنستعملوه باش نلقاو الخدامة لي قريبين منك';

  @override
  String get uiUseCurrentLocation => 'استعمل الموقع ديالي دابا';

  @override
  String get uiFastestWay => 'أسرع طريقة باش تشوف الخدامة لي حداك';

  @override
  String get uiJustThisBooking => 'غير لهاد الحجز';

  @override
  String get uiRenameAddress => 'بدّل اسم العنوان';

  @override
  String get uiAddNew => '+ زيد جديد';

  @override
  String get uiLatacheMember => 'عضو لاتاش';

  @override
  String get uiNoSlotsThatDay =>
      'ماكاين حتى وقت خاوي هاد النهار — جرّب نهار آخر.';

  @override
  String get uiSavedTaskersHint =>
      'دوس على القلب عند خدّام عجبك وغادي يبقى هنا، جاهز باش تعاود تحجز بلا ما تقلّب.';

  @override
  String get uiNothingHereYet => 'ماكاين مانوريو دابا. جبد لتحت باش تعاود.';

  @override
  String get uiNoTaskersMatch =>
      'ماكاين حتى خدّام كيوافق هاد الفلاتر. جرّب توسّع المسافة ولا الثمن.';

  @override
  String get uiRatingsNote =>
      'التقييمات كتتفلطر على النتائج لي عند التطبيق، لهذا العدد يقدر يكون أقل من المجموع.';

  @override
  String get uiNoConversations =>
      'مازال ماكاين حتى محادثة. صيفط لخدّام من البروفيل ديالو ولا من حجز وغادي تبان هنا.';

  @override
  String get uiResetEmailHint =>
      'دخّل الإيميل ديال الحساب وغادي نصيفطو ليك كود ديال 6 أرقام باش تبدّلها.';

  @override
  String get uiGuestHint =>
      'تقدر تكمّل تشوف الخدمات والخدامة بلا حساب. ولكن الحجز والرسائل والمحفظة خاصهم حساب.';

  @override
  String get uiDescribeProblem =>
      'وصف المشكل — شنو تفاهمتو عليه، وشنو وقع بالصح.';

  @override
  String get uiWithdrawDisputeHint =>
      'الدعم غادي يوقف البحث فيه، والخلاص لي محبوس على الحجز غادي يتسالا.';

  @override
  String get uiPrivacyPlaceholder =>
      'هنا غادي تلقى تبديل كلمة السر والتحقق بجوج خطوات.';

  @override
  String get uiAddressesHint =>
      'كنستعملو العناوين المحفوظة ديالك باش الخدامة يلقاوك بزربة. تقدر تحدد عنوان افتراضي باش الحجز يكون أسرع.';

  @override
  String get uiSupportIntro =>
      'صيفط لدعم لاتاش على أي حاجة — حجز، خلاص، ولا الحساب ديالك.';

  @override
  String get uiSupportFormIntro =>
      'عاود لينا شنو المشكل وواحد من فريق دعم لاتاش غادي يجاوبك هنا. غادي يوصلك إشعار.';

  @override
  String get uiCardsHint =>
      'دوس على كارط باش تحيّدها، ولا دوس مطوّل باش تخليها الكارط الأساسية ديالك.';

  @override
  String get uiPaymentSecurityNote =>
      'معلومات الخلاص كتعالج بأمان. ماكنحتافظوش بمعلومات الكارط كاملة فالسيرفورات ديالنا باش نحميو الخصوصية ديالك.';

  @override
  String get uiPendingNote =>
      'قيد الانتظار يعني الخلاص مازال كيتأكد. الرصيد ديالك غادي يتبدل ملي يتأكد.';

  @override
  String get uiFailedPaymentNote =>
      'هادي ماتمّاتش، وماتحرّكات حتى فلوس. احتافظ بمرجع الخلاص فوق إلى تواصلتي مع الدعم.';

  @override
  String get uiStripeFormNote =>
      'غادي تدخّل الكارط فالفورم المؤمّن ديال Stripe. لاتاش عمرها ماكتشوف الرقم.';

  @override
  String get uiChargedViaStripe =>
      'كيتخلّص من هاد الكارط عبر Stripe. البنك يقدر يطلب منك توافق.';

  @override
  String get uiWalletTooLow =>
      'الرصيد ديال المحفظة ماكافيش لهاد الحجز. عمّر المحفظة ولا ختار طريقة خلاص أخرى.';

  @override
  String get uiNoJobsPullDown =>
      'ماكاين حتى خدمة — جبد لتحت فتبويب الخدمات باش تحدّث.';

  @override
  String get uiDurationReviewNote =>
      'الخدمة طوّلات كثر من الوقت لي سمحتي بيه. ماغاديش يتخلّص والو حتى توافق على الوقت الزايد.';

  @override
  String get uiPaidFromWalletNote =>
      'كيتخلّص من محفظة لاتاش ملي يقبل الخدّام؛ والوقت الزايد فالآخر';

  @override
  String get uiChargedToCardNote =>
      'كيتخلّص من الكارط ديالك ملي يقبل الخدّام؛ والوقت الزايد فالآخر';

  @override
  String get uiAddressSearchOff =>
      'البحث على العناوين ماخدّامش فهاد النسخة.\nمازال تقدر تستعمل الموقع ديالك دابا.';

  @override
  String get uiPerHourShort => '/ساعة';

  @override
  String get uiForgotPasswordLower => 'نسيتي كلمة السر؟';

  @override
  String get uiNoOtherTimes => 'ماكاين حتى وقت آخر هاد النهار.';

  @override
  String get uiPayUnsavedCard => 'خلّص بكارط ماهياش محفوظة';

  @override
  String get uiKeepAppOpen => 'عافاك خلّي التطبيق محلول.';

  @override
  String get uiCouldNotLoadBooking => 'ماقدرناش نحمّلو الحجز لي تخلّص عليه.';

  @override
  String get uiAddressSearchOffShort =>
      'البحث على العناوين ماخدّامش فهاد النسخة';

  @override
  String get uiAddressLabelHint => 'الدار، المكتب، دار الوالدة…';

  @override
  String get uiJobDescriptionHint =>
      'مثلا: روبيني ديال الكوزينة كيقطّر والخزانة تحت لافابو مبلولة. الپاركينغ فالزنقة.';

  @override
  String get uiCodeSentTo => 'دخّل الكود ديال 6 أرقام لي صيفطنا ليك';

  @override
  String uiMinimumCallout(String duration) {
    return 'هاد الخدّام عندو حد أدنى للخرجة، لهذا التقدير كيغطي $duration.';
  }

  @override
  String uiReviewHelps(String name) {
    return 'التقييم ديالك كيعاون الناس الآخرين يختاروا، وكيعاون $name يكبر.';
  }

  @override
  String uiSupportRespondBy(String time) {
    return 'الدعم غادي يحاول يجاوب قبل $time.';
  }

  @override
  String uiReportHoldsPayment(String name) {
    return 'دعم لاتاش كيراجع كل بلاغ. الخلاص ديال $name على هاد الخدمة محبوس حتى يتحلّ المشكل.';
  }

  @override
  String uiFollowOnMap(String day) {
    return 'تقدر تتبّعو فالخريطة ملي يخرج نهار $day.';
  }

  @override
  String uiPayOrCash(String name) {
    return 'خلّص التقدير باش تأكد الحجز، ولا ختار الكاش باش تخلّص $name فاليد ملي تسالا الخدمة. $name يقدر يخرج ملي يتأكد الحجز.';
  }

  @override
  String get valEnterEmail => 'عافاك دخّل الإيميل ديالك';

  @override
  String get valValidEmail => 'عافاك دخّل إيميل صحيح';

  @override
  String get valEnterPassword => 'عافاك دخّل كلمة السر ديالك';

  @override
  String get valEnterAPassword => 'عافاك دخّل كلمة السر';

  @override
  String get valPasswordMin8 => 'كلمة السر خاصها تكون 8 حروف على الأقل';

  @override
  String get valUseAtLeast8 => 'استعمل 8 حروف على الأقل';

  @override
  String get valIncludeLetterNumberSpecial => 'زيد حرف ورقم ورمز خاص';

  @override
  String get valEnterNewPassword => 'عافاك دخّل كلمة سر جديدة';

  @override
  String get valConfirmPassword => 'عافاك أكّد كلمة السر';

  @override
  String get valPasswordsMismatch => 'كلمات السر ماشي بحال بحال';

  @override
  String get valFullCode => 'عافاك دخّل الكود كامل (6 أرقام)';

  @override
  String get valEnterFirstName => 'عافاك دخّل الإسم ديالك';

  @override
  String get valEnterLastName => 'عافاك دخّل النسب ديالك';

  @override
  String get valEnterPhone => 'عافاك دخّل نمرة التيليفون ديالك';

  @override
  String get valPhoneTooShort => 'نمرة التيليفون قصيرة بزاف';

  @override
  String get errInvalidPhoneNumber =>
      'دخّل نمرة تيليفون صحيحة للبلاد لي ختاريتي.';

  @override
  String get valAcceptTerms => 'عافاك وافق على الشروط والأحكام';

  @override
  String get uiTermsAndConditions => 'الشروط والأحكام';

  @override
  String get uiPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get uiIAgreeToThe => 'كنوافق على ';

  @override
  String get uiAndHaveReviewedThe => ' وقريت ';

  @override
  String uiWillOpenHere(String what) {
    return '$what غاتتحل هنا';
  }

  @override
  String get uiNewCodeOnWay => 'كود جديد غادي يوصلك';

  @override
  String uiResendCodeIn(String timer) {
    return 'عاود صيفط الكود من بعد $timer';
  }

  @override
  String get uiAccountVerified => 'الحساب تأكد بنجاح';

  @override
  String get uiCouldNotStartBrowsing =>
      'ماقدرناش نبداو التصفّح. شوف الأنترنيت ديالك.';

  @override
  String uiAcceptedPayToConfirm(String name) {
    return '$name قبل — خلص باش تأكد';
  }

  @override
  String uiAcceptedYourRequest(String name) {
    return '$name قبل الطلب ديالك';
  }

  @override
  String get uiRequestWithdrawnToast => 'الطلب تسحب';

  @override
  String get uiCouldNotWithdrawRequest => 'ماقدرناش نسحبو الطلب';

  @override
  String get uiRequestWithdrawn => 'الطلب تسحب';

  @override
  String get uiRequestSent => 'الطلب تصيفط';

  @override
  String get uiRequestSentBang => 'الطلب تصيفط!';

  @override
  String get uiPaymentDue => 'الخلاص واجب';

  @override
  String get uiAcceptedPaymentDue => 'تقبل — الخلاص واجب';

  @override
  String get uiBookingConfirmedTitle => 'الحجز تأكد';

  @override
  String get uiBookingConfirmedBang => 'الحجز تأكد!';

  @override
  String uiSlotBackToCalendar(String name) {
    return 'الوقت رجع للأجندة ديال $name';
  }

  @override
  String uiHasYourRequest(String name) {
    return 'كنتسناو $name يقبل. ماغاديش تخلص حتى يقبل.';
  }

  @override
  String uiAcceptedChoosePay(String name) {
    return '$name قبل. اختار كيفاش تخلص — كارط ولا بورتفاي ولا كاش — باش تأكد الحجز.';
  }

  @override
  String uiAcceptedTaskBooked(String name) {
    return '$name قبل — الخدمة ديالك محجوزة';
  }

  @override
  String uiMessageName(String name) {
    return 'صيفط رسالة لـ $name';
  }

  @override
  String uiBookingDetailsSentToChat(String name) {
    return 'تفاصيل الحجز ديالك تصيفطو لـ $name فالشات.';
  }

  @override
  String uiNothingMatchesQuery(String query) {
    return 'ماكاين حتى نتيجة لـ «$query»';
  }

  @override
  String uiShowingTaskersNear(String place) {
    return 'كنوريو الخدامة القريبين من $place';
  }

  @override
  String get uiSeeYourTasks => 'شوف الخدمات ديالك';

  @override
  String get uiMessageYourTaskers => 'صيفط رسائل للخدامة';

  @override
  String get uiUseYourWallet => 'استعمل البورتفاي ديالك';

  @override
  String get uiSeeYourProfile => 'شوف البروفيل ديالك';

  @override
  String get uiFindingTaskersNearYou => 'كنقلبو على خدامة قريبين منك…';

  @override
  String get uiNoTaskersInAreaYet => 'مازال ماكاين حتى خدام فهاد المنطقة.';

  @override
  String get uiWelcomeToLatache => 'مرحبا بيك فلاتاش';

  @override
  String uiWelcomeBackName(String name) {
    return 'مرحبا بيك من جديد، $name';
  }

  @override
  String uiJobsCount(int count) {
    return '$count خدمة';
  }

  @override
  String uiKmAway(String km) {
    return '$km كم';
  }

  @override
  String uiTasksDoneCount(int count) {
    return '$count خدمة مكملة';
  }

  @override
  String uiUpToPhotosPerRequest(int count) {
    return 'حتى $count تصاور فكل طلب';
  }

  @override
  String uiShowWhatNeedsDoing(String name, int room) {
    return 'ورّي لـ $name شنو خاص يتصاوب — حتى $room أخرين.';
  }

  @override
  String get uiWordCamera => 'الكاميرا';

  @override
  String get uiWordPhotos => 'التصاور';

  @override
  String get uiChoosePhotos => 'اختار التصاور';

  @override
  String uiCouldNotOpenWhat(String what) {
    return 'لاتاش ماقدرش يحل $what ديالك. شوف الإذن فالإعدادات.';
  }

  @override
  String get uiCouldNotOpenPhotos =>
      'لاتاش ماقدرش يحل التصاور ديالك. شوف الإذن فالإعدادات.';

  @override
  String get uiSwitchToNormalForDay => 'بدّل لـ «عادي» باش تختار نهار آخر.';

  @override
  String uiNoPublishedTimes(String name) {
    return '$name مازال مانشرش حتى وقت.';
  }

  @override
  String get uiPickDateToSeeTimes => 'اختار تاريخ باش تشوف الأوقات الخاوية.';

  @override
  String uiTimesShownIn(String zone) {
    return 'الأوقات بتوقيت $zone';
  }

  @override
  String uiTellWhatJobInvolves(String name) {
    return 'قول لـ $name شنو فيها الخدمة. التصاور كتعاونو يشوفها قبل ما يجي.';
  }

  @override
  String get uiServiceLocationTitle => 'موقع الخدمة';

  @override
  String get uiTaskDetailsLabel => 'تفاصيل الخدمة';

  @override
  String get uiSelectDate => 'النهار المتاح';

  @override
  String get uiSelectTime => 'الوقت المتاح';

  @override
  String get uiChooseAnAddress => 'اختار عنوان';

  @override
  String get uiPhotoDidNotUpload => 'التصويرة ماطلعاتش. عاود';

  @override
  String get uiPhotoUploading => 'التصويرة كتطلع';

  @override
  String get uiPhotoAdded => 'التصويرة تزادت';

  @override
  String get uiRemoveFromSavedTaskers => 'حيّد من الخدامة المفضلين';

  @override
  String get uiSaveTasker => 'حفظ الخدام';

  @override
  String get uiRemovedFromSaved => 'تحيّد من الخدامة المفضلين';

  @override
  String uiNameRemovedFromSaved(String name) {
    return '$name تحيّد من المفضلين';
  }

  @override
  String get uiKeepForNextTime => 'اللي كتحتافظ بيه للمرة الجايا';

  @override
  String get uiBookPeopleYouTrust => 'عاود احجز مع اللي كتيق فيهم';

  @override
  String get uiSeeAll => 'شوف الكل';

  @override
  String uiSeeAllCount(int total) {
    return 'شوف الكل ($total)';
  }

  @override
  String get uiSendRequest => 'صيفط طلب الحجز';

  @override
  String uiSendRequestWith(String label) {
    return 'صيفط طلب الحجز · $label';
  }

  @override
  String get uiNoPaymentNow => 'ماكاين حتى خلاص دابا. ';

  @override
  String uiOnceAcceptsChoosePay(String name) {
    return 'ملي يقبل $name، تختار كارط ولا بورتفاي ولا كاش وتخلص باش تأكد الحجز.';
  }

  @override
  String get uiYourTaskerLower => 'الخدام ديالك';

  @override
  String get uiYourTasker => 'الخدام ديالك';

  @override
  String get uiAnyTimeThatDay => 'أي وقت فداك النهار';

  @override
  String uiFromTime(String time) {
    return 'من $time';
  }

  @override
  String get uiEarliestStart => 'أقرب بداية';

  @override
  String get uiLatestFinish => 'آخر نهاية';

  @override
  String get uiTaskCategory => 'نوع الخدمة';

  @override
  String get uiDistanceRadius => 'المسافة';

  @override
  String get uiAllTaskers => 'كاع الخدامة';

  @override
  String get uiAvailableTaskers => 'الخدامة المتوفرين';

  @override
  String get uiMoreFilters => 'فلاتر أخرى';

  @override
  String get uiOnRequest => 'على الطلب';

  @override
  String get uiWorksIn => 'كيخدم ف';

  @override
  String get uiWorkPhotos => 'تصاور الخدمة';

  @override
  String uiUpToPhotosPerMessage(int count) {
    return 'حتى $count تصاور فكل رسالة';
  }

  @override
  String uiShowTheJob(int room) {
    return 'ورّي الخدمة — حتى $room أخرين.';
  }

  @override
  String uiShowNameTheJob(String name, int room) {
    return 'ورّي لـ $name الخدمة — حتى $room أخرين.';
  }

  @override
  String get uiOnlineStatus => 'متصل';

  @override
  String uiLastSeen(String time) {
    return 'آخر ظهور $time';
  }

  @override
  String uiNotAvailableYet(String what) {
    return '$what مازال ماخدامش';
  }

  @override
  String get uiNotSent => 'ماتصيفطاتش';

  @override
  String get uiNotSentTapRetry => 'ماتصيفطاتش · كليكي باش تعاود';

  @override
  String get uiTypeAMessage => 'كتب رسالة…';

  @override
  String get uiAddACaption => 'زيد تعليق…';

  @override
  String uiRemovePhotoNumber(int index) {
    return 'حيّد التصويرة $index';
  }

  @override
  String get uiBookingChat => 'شات الحجز';

  @override
  String get uiConversationOptions => 'خيارات الشات';

  @override
  String uiShowWhatWentWrong(int room) {
    return 'ورّي شنو اللي ماشي مزيان — حتى $room أخرين.';
  }

  @override
  String get uiProblemNotReported => 'ماقدرناش نبلغو على المشكل. عاود حاول.';

  @override
  String uiAtLeastChars(int count) {
    return '$count حرف على الأقل';
  }

  @override
  String uiProposedResolution(String type) {
    return 'الحل المقترح: $type';
  }

  @override
  String uiDecisionLabel(String type) {
    return 'القرار: $type';
  }

  @override
  String uiRefundOf(String amount) {
    return 'استرجاع ديال $amount';
  }

  @override
  String uiPleaseRespondBy(String time) {
    return 'عافاك جاوب قبل $time.';
  }

  @override
  String get uiYouAcceptedResolution => 'قبلتي هاد الحل.';

  @override
  String get uiYouDeclinedResolution => 'رفضتي هاد الحل.';

  @override
  String get uiYourRatingOfHandling => 'التقييم ديالك لكيفاش تعاملنا';

  @override
  String get uiHowDidWeHandle => 'كيفاش تعاملنا مع هاد الشي؟';

  @override
  String get notifCategoryAll => 'الكل';

  @override
  String get notifCategoryPayments => 'الخلاصات';

  @override
  String get notifCategorySystem => 'النظام';

  @override
  String get uiNothingToCatchUp => 'ماكاين حتى جديد دابا.';

  @override
  String uiNothingHereUnder(String category) {
    return 'ماكاين والو ف $category.';
  }

  @override
  String get uiChangeProfilePhoto => 'بدّل تصويرة البروفيل';

  @override
  String get uiSelectDateOfBirth => 'اختار تاريخ الازدياد ديالك';

  @override
  String get uiFullName => 'الإسم الكامل';

  @override
  String get uiEmailAddress => 'الإيميل';

  @override
  String get uiEmailCannotChange => 'الإيميل ما يمكنش يتبدل.';

  @override
  String get uiPhoneNumber => 'نمرة التيليفون';

  @override
  String get uiBio => 'نبذة عنك';

  @override
  String get uiBioHint => 'كتب شوية على راسك';

  @override
  String get uiYourFavouriteTaskers => 'الخدامة المفضلين ديالك';

  @override
  String get uiTapHeartToSave => 'كليكي على القلب باش تحفظ الخدام';

  @override
  String get uiStoreReviewPrompt => 'نافذة التقييم ديال الستور غاتتحل من هنا.';

  @override
  String get uiUploadingPhoto => 'التصويرة كتطلع…';

  @override
  String uiUpToMore(int room) {
    return 'حتى $room أخرين.';
  }

  @override
  String get uiRequestNotSent => 'ماقدرناش نصيفطو الطلب ديالك. عاود حاول.';

  @override
  String uiAboutYourBooking(String label) {
    return 'على الحجز ديالك: $label';
  }

  @override
  String get uiWhatHappenedHint => 'شنو وقع، وشنو كنتي متوقع.';

  @override
  String get uiSupportWaitingReply => 'الدعم كيتسنا الجواب ديالك.';

  @override
  String get uiRequestFinished => 'هاد الطلب سالا.';

  @override
  String uiAgentIsOnIt(String name) {
    return '$name من دعم لاتاش كيتبع القضية.';
  }

  @override
  String get uiAgentWillReplySoon =>
      'شي واحد غادي يجاوبك قريب. غادي توصلك إشعار.';

  @override
  String get uiLatacheSupport => 'دعم لاتاش';

  @override
  String uiNameSupport(String name) {
    return '$name · الدعم';
  }

  @override
  String get uiYourRatingOfHelp => 'التقييم ديالك لهاد المساعدة';

  @override
  String get uiHowDidSupportDo => 'كيفاش كان الدعم؟';

  @override
  String uiWhatCopied(String what) {
    return '$what تنسخ';
  }

  @override
  String uiCopyWhat(String what) {
    return 'نسخ $what';
  }

  @override
  String get uiIntoYourWallet => 'للبورتفاي ديالك';

  @override
  String get uiOutOfYourWallet => 'من البورتفاي ديالك';

  @override
  String get uiViewAll => 'شوف الكل';

  @override
  String get uiPreparingPayment => 'كنوجدو الخلاص…';

  @override
  String get uiConfirmingPayment => 'كنأكدو الخلاص…';

  @override
  String uiChargingCard(String card) {
    return 'كنخلصو من $card…';
  }

  @override
  String get uiUpdatingBalance => 'كنحدثو الرصيد ديالك…';

  @override
  String get uiSavedCards => 'الكارطات المحفوظة';

  @override
  String get uiContinueToCardDetails => 'كمل لتفاصيل الكارط';

  @override
  String uiPayAmount(String amount) {
    return 'خلص $amount';
  }

  @override
  String uiAddingToWallet(String amount, String status) {
    return 'كنزيدو $amount للبورتفاي ديالك. $status';
  }

  @override
  String get uiCardholderName => 'سمية صاحب الكارط';

  @override
  String get uiCardDetails => 'تفاصيل الكارط';

  @override
  String get uiYourCards => 'الكارطات ديالك';

  @override
  String get disputeCatPoorQuality => 'خدمة ماشي مزيانة';

  @override
  String get disputeCatMissedAppointment => 'الخدام ماجاش';

  @override
  String get disputeCatOvercharged => 'خلصت بزاف';

  @override
  String get disputeCatUnprofessional => 'تصرف ماشي مهني';

  @override
  String get disputeCatMisbehaved => 'سوء تصرف';

  @override
  String get disputeCatSafety => 'مشكل ديال السلامة';

  @override
  String get disputeCatScopeChange => 'الخدمة ماشي هي اللي تفاهمنا عليها';

  @override
  String get disputeCatPayment => 'مشكل فالخلاص';

  @override
  String get disputeCatOther => 'شي حاجة أخرى';

  @override
  String uiRateName(String name) {
    return 'قيّم $name';
  }

  @override
  String get uiYourReview => 'التقييم ديالك';

  @override
  String get uiHowWasTheJob =>
      'كيفاش كانت الخدمة؟ التقييم ديالك كيعاون الناس يختاروا.';

  @override
  String get uiWriteAReview => 'كتب تقييم';

  @override
  String get uiEditReview => 'بدّل التقييم';

  @override
  String uiDisputeLabel(String category) {
    return 'نزاع: $category';
  }

  @override
  String get uiSupportLookingInto => 'الدعم كيشوف فهاد القضية. كليكي باش تتبع.';

  @override
  String get uiTapToSeeResolved => 'كليكي باش تشوف كيفاش تحل.';

  @override
  String get uiTaskDetailsTitle => 'تفاصيل الخدمة';

  @override
  String uiSuggestedNewTime(String name) {
    return '$name قترح وقت جديد';
  }

  @override
  String uiWaitingToAccept(String name) {
    return 'كنتسناو $name يقبل';
  }

  @override
  String uiNothingChargedNow(String name) {
    return 'ماغاديش تخلص دابا. ملي يقبل $name، تختار كيفاش تخلص — كارط ولا بورتفاي ولا كاش. تقدر تصيفط ليه رسالة فهاد الوقت.';
  }

  @override
  String uiAcceptedChooseHowToPay(String name) {
    return '$name قبل — اختار كيفاش تخلص';
  }

  @override
  String uiEstimateCoversExtra(String duration) {
    return 'التقدير كيغطي $duration؛ أي وقت زايد كيتحسب فالأخير.';
  }

  @override
  String uiChooseByOrCancelled(String time) {
    return 'اختار قبل $time، وإلا الحجز غايتسالا وماغاديش تخلص.';
  }

  @override
  String uiNameIsBooked(String name) {
    return '$name محجوز';
  }

  @override
  String uiNameFinishedJob(String name) {
    return '$name كمل الخدمة';
  }

  @override
  String get uiCheckAndApprove => 'شوف الخدمة ووافق عليها باش تكمل.';

  @override
  String uiCheckAndApproveBy(String time) {
    return 'شوف الخدمة ووافق عليها. غاتوافق أوتوماتيكيا ف $time إلا ماديتي حتى حاجة.';
  }

  @override
  String get uiYouCancelledBooking => 'نتا اللي لغيتي هاد الحجز';

  @override
  String uiNameCancelledBooking(String name) {
    return '$name لغى هاد الحجز';
  }

  @override
  String get uiCancelledPaymentLate => 'تلغى — الخلاص ماكملش فالوقت';

  @override
  String get uiRequestExpired => 'هاد الطلب فات وقتو';

  @override
  String get uiBookingWasCancelled => 'هاد الحجز تلغى';

  @override
  String uiNameHasArrived(String name) {
    return '$name وصل';
  }

  @override
  String uiNameIsOnTheWay(String name) {
    return '$name فالطريق';
  }

  @override
  String get uiLivePositionSoon => 'الموقع ديالو غايبان هنا ملي يوصل.';

  @override
  String uiWaitingArrivalPhoto(String name) {
    return 'كنتسناو تصويرة الوصول ديال $name';
  }

  @override
  String get uiShareStartCode => 'شارك كود البداية';

  @override
  String uiPhotographsFrontDoor(String name) {
    return '$name كيصور الباب ديالك الأول. من بعد تقدر تصنع الكود اللي كيبدا الوقت ديالو.';
  }

  @override
  String uiCheckPhotoGiveCode(String name) {
    return 'تأكد بلي التصويرة هي الباب ديالك، ومن بعد عطي $name الكود. الوقت كيبدا غير ملي يدخلو.';
  }

  @override
  String uiFrontDoorAt(String time) {
    return 'الباب · $time';
  }

  @override
  String get uiShowNewStartCode => 'ورّي كود بداية جديد';

  @override
  String get uiGetStartCode => 'جيب كود البداية';

  @override
  String uiStartsTimerWhenWork(String name) {
    return '$name كيبدا الوقت ملي كيبدا الخدمة.';
  }

  @override
  String uiTimerStoppedGiveCode(String name) {
    return 'الوقت وقف. ملي تكون راضي، عطي $name الكود باش تكمل الخدمة — دابا غايتم الخلاص النهائي.';
  }

  @override
  String uiFinishedWorkAt(String time) {
    return 'الخدمة المكملة · $time';
  }

  @override
  String get uiApproveExtraTime => 'وافق على الوقت الزايد';

  @override
  String uiApproveAndPay(String amount) {
    return 'وافق وخلص $amount';
  }

  @override
  String get uiTopUpWallet => 'عمّر البورتفاي';

  @override
  String get uiAddACard => 'زيد كارط';

  @override
  String get uiConfirmPayment => 'أكّد الخلاص';

  @override
  String get uiRetryPayment => 'عاود الخلاص';

  @override
  String uiPaidThanks(String total) {
    return 'تخلص $total. شكرا على الحجز مع لاتاش.';
  }

  @override
  String uiPayInCash(String name, String total) {
    return 'خلص لـ $name $total كاش.';
  }

  @override
  String uiPaidInCash(String total) {
    return 'تخلص $total كاش.';
  }

  @override
  String uiPaymentProcessing(String total) {
    return 'الخلاص ديالك ديال $total كيتعالج.';
  }

  @override
  String get uiBankNeedsConfirm => 'البانكة ديالك كتطلب منك تأكد الخلاص.';

  @override
  String get uiPaymentDidNotGoThrough => 'الخلاص مادازش.';

  @override
  String get uiPaymentOnHoldDispute => 'الخلاص محجوز حتى يتراجع النزاع.';

  @override
  String uiReasonStillToPay(String reason, String total) {
    return '$reason. مازال $total خاصك تخلصو.';
  }

  @override
  String uiWalletDoesNotCover(String total) {
    return 'البورتفاي ديالك ماكافيش لـ $total. عمّرو باش تكمل الخلاص.';
  }

  @override
  String uiNoCardSaved(String total) {
    return 'ماكاين حتى كارط محفوظ باش نخلصو $total. زيد واحد باش تكمل.';
  }

  @override
  String get uiRefunded => 'ترجع الفلوس.';

  @override
  String get uiPartlyRefunded => 'ترجع جزء من الفلوس.';

  @override
  String get uiFinalChargePreparing => 'الخلاص النهائي كيتوجد.';

  @override
  String uiRequestSentTo(String name) {
    return 'الطلب تصيفط لـ $name';
  }

  @override
  String uiAcceptedPaymentDueName(String name) {
    return '$name قبل — الخلاص واجب';
  }

  @override
  String uiNameIsWorking(String name) {
    return '$name كيخدم';
  }

  @override
  String get uiReadyForApproval => 'واجد للموافقة ديالك';

  @override
  String get uiJobCompleteShort => 'الخدمة كملت';

  @override
  String get uiUnderReviewShort => 'فالمراجعة';

  @override
  String uiCallName(String name) {
    return 'عيط لـ $name';
  }

  @override
  String get uiPaidWord => 'مخلص';

  @override
  String get uiActionNeeded => 'خاص إجراء';

  @override
  String get uiPendingWord => 'فالانتظار';

  @override
  String get uiTax => 'الضريبة';

  @override
  String get uiTaxIncluded => 'الضريبة (داخلة)';

  @override
  String get uiTotalCharged => 'المجموع المخلص';

  @override
  String get uiEstimatedTotal => 'المجموع المقدر';

  @override
  String get uiPaidInCashToTasker => 'تخلص كاش للخدام';

  @override
  String get uiChoosePayOnAccept => 'تختار كيفاش تخلص ملي يقبل الخدام';

  @override
  String uiMinutesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقايق',
      two: 'جوج دقايق',
      one: 'دقيقة',
      zero: 'ماكاين دقائق',
    );
    return '$_temp0';
  }

  @override
  String uiHoursWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count سوايع',
      two: 'جوج سوايع',
      one: 'ساعة',
      zero: 'ماكاين سوايع',
    );
    return '$_temp0';
  }

  @override
  String uiOverAuthorisedApproving(
    String extra,
    String authorised,
    String charge,
  ) {
    return '$extra زايدين على $authorised اللي سمحتي بيهم. الموافقة غاتخلص $charge.';
  }

  @override
  String uiOverAuthorised(String over) {
    return '$over زايدين على الوقت اللي سمحتي بيه.';
  }

  @override
  String uiOverAuthorisedAbout(String over, String cost) {
    return '$over زايدين على الوقت اللي سمحتي بيه — تقريبا $cost زيادة، زيد عليها الرسوم والضريبة.';
  }

  @override
  String uiNeedsMoreTime(String name, String duration) {
    return '$name خاصو $duration زيادة';
  }

  @override
  String get uiApprovingAddsTime => 'الموافقة كتزيد الوقت لللي غاتخلص فالأخير.';

  @override
  String uiApprovingAboutCost(String cost) {
    return 'هادشي تقريبا $cost زيادة فالفاتورة النهائية ديالك. كتخلص على الوقت اللي تخدم بالحق.';
  }

  @override
  String uiLetsKeepWorking(String name) {
    return 'كيخلي $name يكمل الخدمة من بعد الوقت اللي حجزتي. ماغاديش تخلص دابا — غير على الوقت اللي تخدم بالحق.';
  }

  @override
  String uiRatePerHour(String rate) {
    return 'الثمن: $rate/ساعة';
  }

  @override
  String uiAddMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'زيد $count دقيقة',
      many: 'زيد $count دقيقة',
      few: 'زيد $count دقايق',
      two: 'زيد جوج دقايق',
      one: 'زيد دقيقة',
      zero: 'زيد وقت',
    );
    return '$_temp0';
  }

  @override
  String get uiReasonPlansChanged => 'تبدلو البرامج ديالي';

  @override
  String get uiReasonWrongTime => 'حجزت وقت غالط';

  @override
  String get uiReasonFoundSomeoneElse => 'لقيت شي واحد آخر';

  @override
  String get uiReasonNoLongerNeeded => 'ماعادش محتاج الخدمة';

  @override
  String get uiWithdrawThisRequestQ => 'تسحب هاد الطلب؟';

  @override
  String get uiCancelThisBookingQ => 'تلغي هاد الحجز؟';

  @override
  String uiToldStraightAway(String name) {
    return '$name غايتبلغ دغيا، والوقت غايرجع للأجندة ديالو.';
  }

  @override
  String get uiCancelBooking => 'لغي الحجز';

  @override
  String get uiKeepRequest => 'خلي الطلب';

  @override
  String get uiKeepBooking => 'خلي الحجز';

  @override
  String uiCouldNotLoadCalendar(String name) {
    return 'ماقدرناش نحملو الأجندة ديال $name';
  }

  @override
  String uiPickAnotherSlot(String name) {
    return 'اختار وقت آخر خاوي. $name غايأكد الوقت الجديد قبل ما يتحجز.';
  }

  @override
  String uiStarsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      many: '$count نجمة',
      few: '$count نجوم',
      two: 'جوج نجوم',
      one: 'نجمة',
      zero: 'ماكاين نجوم',
    );
    return '$_temp0';
  }

  @override
  String get uiRatingPoor => 'ضعيف';

  @override
  String get uiRatingCouldBeBetter => 'يمكن يكون خير';

  @override
  String get uiRatingGood => 'مزيان';

  @override
  String get uiRatingGreat => 'مزيان بزاف';

  @override
  String get uiRatingExcellent => 'ممتاز';

  @override
  String uiHowDidNameDo(String name) {
    return 'كيفاش خدم $name؟';
  }

  @override
  String get uiSubmitReview => 'صيفط التقييم';

  @override
  String get uiUpdateReview => 'حدّث التقييم';

  @override
  String get uiStepRequested => 'تطلب';

  @override
  String get uiStepAccepted => 'تقبل';

  @override
  String get uiStepOnTheWay => 'فالطريق';

  @override
  String get uiStepArrived => 'وصل';

  @override
  String get uiStepWorking => 'كيخدم';

  @override
  String get uiStepDone => 'كمل';

  @override
  String uiPastAuthorised(String authorised) {
    return 'فات $authorised اللي سمحتي بيهم. الوقت الزايد خاصو الموافقة ديالك قبل ما يتخلص.';
  }

  @override
  String uiMinutesAuthorised(String authorised) {
    return '$authorised مسموح بيهم';
  }

  @override
  String get uiTimerRunning => 'خدام';

  @override
  String get uiTimerPaused => 'محبوس';

  @override
  String get uiTimerStoppedWord => 'واقف';

  @override
  String get uiTimerNotStarted => 'مابداش';

  @override
  String get uiCodeExpired => 'هاد الكود فات وقتو';

  @override
  String uiReadCodeTo(String name) {
    return 'قرا هاد الكود لـ $name';
  }

  @override
  String uiExpiresIn(String time) {
    return 'غايفوت وقتو من بعد $time';
  }

  @override
  String get uiConfirmPayInCash => 'أكّد — خلاص كاش';

  @override
  String get uiPayNow => 'خلص دابا';

  @override
  String get uiLatacheWallet => 'بورتفاي لاتاش';

  @override
  String get uiCashWord => 'كاش';

  @override
  String get uiPayTaskerInPerson => 'خلص للخدام فيد بيد ملي تكمل الخدمة';

  @override
  String uiBookNameAgain(String name) {
    return 'عاود احجز $name';
  }

  @override
  String get uiOneJobBooked => 'الخدمة الوحيدة اللي حجزتي معاه';

  @override
  String get uiEveryJobBooked => 'كل خدمة حجزتي معاه';

  @override
  String get uiBookATasker => 'حجز خدام';

  @override
  String uiHiredOnceLast(String date) {
    return 'تخدم مرة · آخر مرة ف $date';
  }

  @override
  String uiHiredTimesLast(int times, String date) {
    return 'تخدم $times مرات · آخر مرة ف $date';
  }

  @override
  String uiEditingBookingHere(String service, String name) {
    return 'تعديل حجز $service مع $name غايكون من هنا.';
  }

  @override
  String uiTrackName(String name) {
    return 'تبّع $name';
  }

  @override
  String uiTrackingOpensOnAccept(String name) {
    return 'التتبّع غايتحل ملي يقبل $name.';
  }

  @override
  String chatLockedNoBooking(String name) {
    return 'تقدر تراسل $name ملي يكون عندكم حجز خدام.';
  }

  @override
  String chatLockedPending(String name) {
    return 'المراسلة كتحل ملي $name يقبل والحجز يتأكد.';
  }

  @override
  String chatLockedEnded(String name) {
    return 'هاد الحجز سالا. تقدر تراسل $name مرة أخرى فالحجز الجاي معاه.';
  }

  @override
  String uiChatTrackingOpenOnAccept(String name) {
    return 'الرسائل والتتبع كيتحلو ملي $name يقبل.';
  }

  @override
  String uiUpcomingTasksPosition(int index, int total) {
    return 'الخدمات الجايين، $index من $total';
  }

  @override
  String uiWithName(String name) {
    return 'مع $name';
  }

  @override
  String uiCompletedOnDate(String date) {
    return 'تسالات نهار $date';
  }

  @override
  String uiRatePerHourShortValue(String rate) {
    return '$rate/ساعة';
  }

  @override
  String get uiMute => 'سكّت';

  @override
  String get uiUnmute => 'رجّع الصوت';

  @override
  String get uiCameraOn => 'الكاميرا';

  @override
  String get uiCameraOff => 'الكاميرا مسدودة';

  @override
  String get uiEndCall => 'سالي';

  @override
  String uiNameAccepts(String name) {
    return '$name يقبل';
  }

  @override
  String get uiTrailToday => 'هاكا شنو كيوقع عندك هاد النهار';

  @override
  String get uiAbout => 'على';

  @override
  String get uiSkills => 'المهارات';

  @override
  String get uiAvailability => 'التوفر';

  @override
  String get uiRatings => 'التقييمات';

  @override
  String get uiEnterSixDigitCode => 'دخّل الكود ديال 6 أرقام';

  @override
  String get uiNewPasswordLabel => 'كلمة السر الجديدة';

  @override
  String get uiGroupNew => 'جديد';

  @override
  String get uiGroupEarlier => 'قدام';

  @override
  String uiDurationBooked(String duration) {
    return '$duration محجوزة';
  }

  @override
  String uiMinAdded(int minutes) {
    return '(+$minutes دقيقة مضافة)';
  }

  @override
  String get errConnectionDropped => 'الاتصال تقطع';

  @override
  String get errCallsNeedConnection =>
      'المكالمات خاصها أنترنيت مزيان. شوف الكونيكسيون وعاود حاول.';

  @override
  String get errCallNotStarted => 'ماقدرناش نبداو المكالمة.';

  @override
  String get errAllowCameraMic =>
      'سمح لـ لاتاش بالكاميرا والميكرو فالإعدادات باش تدير مكالمات فيديو.';

  @override
  String get errAllowMic =>
      'سمح لـ لاتاش بالميكرو فالإعدادات باش تدير مكالمات.';

  @override
  String get errCallEnded => 'هاد المكالمة سالات.';

  @override
  String get errCallNotConnect => 'المكالمة ماتربطاتش.';

  @override
  String get errPhotoNotUploaded => 'شي تصويرة ماطلعاتش';

  @override
  String get errCouldNotLoadTimes => 'ماقدرناش نحملو الأوقات المتوفرة';

  @override
  String get errChooseLocationFirst => 'اختار أول فين خاصك الخدام';

  @override
  String get errPickDateTimeFirst => 'اختار أول تاريخ ووقت';

  @override
  String get errPhotoDidNotUploadRetry =>
      'شي تصويرة ماطلعاتش — كليكي عليها باش تعاود ولا حيّدها';

  @override
  String get errCouldNotPrice =>
      'ماقدرناش نحسبو الثمن ديال هاد الحجز. عاود حاول.';

  @override
  String get errCouldNotRefreshPrice => 'ماقدرناش نحدثو الثمن';

  @override
  String get errCouldNotSendRequest => 'ماقدرناش نصيفطو الطلب ديالك';

  @override
  String get uiSetYourLocation => 'حدّد الموقع ديالك';

  @override
  String get errCouldNotLoadCategories => 'ماقدرناش نحملو أنواع الخدمات';

  @override
  String get errCouldNotLoadTaskersNearby =>
      'ماقدرناش نحملو الخدامة القريبين منك';

  @override
  String get errCouldNotLoadMoreTaskers => 'ماقدرناش نحملو خدامة أخرين';

  @override
  String get errCouldNotRefreshSaved => 'ماقدرناش نحدثو الخدامة المفضلين';

  @override
  String get errCouldNotLoadMoreSaved => 'ماقدرناش نحملو خدامة مفضلين أخرين';

  @override
  String get errCouldNotSaveTasker => 'ماقدرناش نحفظو هاد الخدام';

  @override
  String get errCouldNotRemoveTasker => 'ماقدرناش نحيدو هاد الخدام';

  @override
  String get errCouldNotLoadTasker => 'ماقدرناش نحملو هاد الخدام';

  @override
  String get errCouldNotLoadReviews => 'ماقدرناش نحملو التقييمات';

  @override
  String get errAddressSearchNotConfigured =>
      'البحث على العناوين ماشي مفعّل فهاد النسخة';

  @override
  String get errCouldNotSearchAddress => 'ماقدرناش نقلبو على هاد العنوان';

  @override
  String get errCouldNotOpenAddress => 'ماقدرناش نحلو هاد العنوان';

  @override
  String get errCouldNotReadLocation => 'ماقدرناش نعرفو الموقع ديالك';

  @override
  String get errCouldNotLoadMessages => 'ماقدرناش نحملو الرسائل ديالك';

  @override
  String get errCouldNotLoadMoreMessages => 'ماقدرناش نحملو رسائل أخرى';

  @override
  String get errCouldNotLoadConversation => 'ماقدرناش نحملو هاد الشات';

  @override
  String get errCouldNotLoadOlderMessages => 'ماقدرناش نحملو الرسائل القديمة';

  @override
  String get errCouldNotSendMessage => 'ماقدرناش نصيفطو هاد الرسالة';

  @override
  String errCouldNotSendPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ماقدرناش نصيفطو هاد التصاور',
      one: 'ماقدرناش نصيفطو هاد التصويرة',
    );
    return '$_temp0';
  }

  @override
  String get okResetCodeOnWay =>
      'إلا كان شي حساب، كود إعادة التعيين غادي يوصل.';

  @override
  String get okPasswordReset => 'كلمة السر تبدلت. عافاك دخل.';

  @override
  String get errNoSession => 'السيرفور مارجعش جلسة. عاود حاول.';

  @override
  String get okAccountCreated => 'الحساب تصنع بنجاح';

  @override
  String get errDisputeNotLoaded => 'ماقدرناش نحملو هاد النزاع.';

  @override
  String get errCouldNotSendComment => 'ماقدرناش نصيفطو التعليق ديالك';

  @override
  String get errCouldNotWithdrawDispute => 'ماقدرناش نسحبو النزاع';

  @override
  String get errCouldNotSendAnswer => 'ماقدرناش نصيفطو الجواب ديالك';

  @override
  String get errCouldNotSendAppeal => 'ماقدرناش نصيفطو الاستئناف';

  @override
  String get errCouldNotAddPhotos => 'ماقدرناش نزيدو التصاور ديالك';

  @override
  String get errCouldNotSaveRating => 'ماقدرناش نحفظو التقييم ديالك';

  @override
  String get okThanksForFeedback => 'شكرا على الملاحظات ديالك';

  @override
  String get errNameEmpty => 'الإسم ماقدرش يكون خاوي';

  @override
  String get errCouldNotSaveProfile => 'ماقدرناش نحفظو البروفيل ديالك';

  @override
  String get okProfilePhotoUpdated => 'تصويرة البروفيل تبدلت';

  @override
  String get errCouldNotUpdatePhoto => 'ماقدرناش نبدلو التصويرة ديالك';

  @override
  String get errCouldNotLoadAddresses =>
      'ماقدرناش نحملو العناوين المحفوظة ديالك';

  @override
  String get errCouldNotSetDefaultAddress =>
      'ماقدرناش ندير هادا العنوان الافتراضي';

  @override
  String get errNoAddressToSave => 'هاد البلاصة ماعندهاش عنوان نحفظوه';

  @override
  String get errCouldNotSaveAddress => 'ماقدرناش نحفظو هاد العنوان';

  @override
  String get errCouldNotRenameAddress => 'ماقدرناش نبدلو سمية هاد العنوان';

  @override
  String get errCouldNotRemoveAddress => 'ماقدرناش نحيدو هاد العنوان';

  @override
  String get errCouldNotLoadNotifications => 'ماقدرناش نحملو الإشعارات ديالك';

  @override
  String get errCouldNotLoadMoreNotifications => 'ماقدرناش نحملو إشعارات أخرى';

  @override
  String get errCouldNotMarkRead => 'ماقدرناش نعلموه كمقروء';

  @override
  String get errCouldNotMarkAllRead => 'ماقدرناش نعلمو كلشي كمقروء';

  @override
  String get errCouldNotSignOut => 'ماقدرناش نخرجوك';

  @override
  String get errRequestNotLoaded => 'ماقدرناش نحملو هاد الطلب.';

  @override
  String get errMessageNotSent => 'الرسالة ديالك ماتصيفطاتش';

  @override
  String get errCouldNotCloseRequest => 'ماقدرناش نسدو هاد الطلب';

  @override
  String get errCouldNotReopenRequest => 'ماقدرناش نعاودو نحلو هاد الطلب';

  @override
  String get errSupportRequestsNotLoaded => 'ماقدرناش نحملو طلبات الدعم ديالك.';

  @override
  String get errCouldNotLoadWallet => 'ماقدرناش نحملو البورتفاي ديالك';

  @override
  String get errCouldNotLoadTransactions => 'ماقدرناش نحملو المعاملات ديالك';

  @override
  String get errEnterAmount => 'دخّل المبلغ اللي بغيت تزيد';

  @override
  String get errCouldNotAddFunds => 'ماقدرناش نزيدو الفلوس';

  @override
  String get errCouldNotChangePrimaryCard =>
      'ماقدرناش نبدلو الكارط الرئيسي ديالك';

  @override
  String get errCouldNotRemoveCard => 'ماقدرناش نحيدو هاد الكارط';

  @override
  String get errFillCardDetails => 'كمّل تفاصيل الكارط أول';

  @override
  String get errCouldNotSaveCard => 'ماقدرناش نحفظو هاد الكارط';

  @override
  String get errTaskNotLoaded => 'ماقدرناش نحملو هاد الخدمة.';

  @override
  String get errWalletBalanceTooLow =>
      'الرصيد ديالك فالبورتفاي ماكافيش لهاد الحجز. عمّرو ولا اختار طريقة خلاص أخرى.';

  @override
  String get errPaymentNotCompleted => 'الخلاص ماكملش';

  @override
  String get errCouldNotCreateStartCode => 'ماقدرناش نصنعو كود البداية';

  @override
  String get errCouldNotCreateCompletionCode => 'ماقدرناش نصنعو كود الإتمام';

  @override
  String get errCouldNotApproveTask => 'ماقدرناش نوافقو على الخدمة';

  @override
  String get okTaskApproved => 'الخدمة توافق عليها — شكرا!';

  @override
  String get errCouldNotAddTime => 'ماقدرناش نزيدو الوقت';

  @override
  String get errCouldNotAnswerRequest => 'ماقدرناش نجاوبو على الطلب';

  @override
  String get okExtraTimeDeclined => 'الوقت الزايد ترفض';

  @override
  String get errCouldNotApproveExtraTime => 'ماقدرناش نوافقو على الوقت الزايد';

  @override
  String get okExtraTimeApproved => 'الوقت الزايد توافق عليه';

  @override
  String get errPaymentNotRetried => 'ماقدرناش نعاودو الخلاص';

  @override
  String get errCouldNotCancelBooking => 'ماقدرناش نلغيو هاد الحجز';

  @override
  String get errCouldNotMoveBooking => 'ماقدرناش نبدلو وقت هاد الحجز';

  @override
  String get okNewTimeSent => 'الوقت الجديد تصيفط للتأكيد';

  @override
  String get errCouldNotAnswerProposal => 'ماقدرناش نجاوبو على الاقتراح';

  @override
  String get okNewTimeAccepted => 'الوقت الجديد تقبل';

  @override
  String get errCouldNotSaveReview => 'ماقدرناش نحفظو التقييم ديالك';

  @override
  String get okThanksForReview => 'شكرا على التقييم ديالك';

  @override
  String get errCouldNotLoadTasks => 'ماقدرناش نحملو الخدمات ديالك';

  @override
  String get errCouldNotLoadMoreTasks => 'ماقدرناش نحملو خدمات أخرى';

  @override
  String get errReminderCooldown => 'صيفطتي تذكير دابا. عاود حاول من بعد شوية.';

  @override
  String get errCouldNotSendReminder => 'ماقدرناش نصيفطو التذكير';

  @override
  String okReminderSentTo(String name) {
    return 'تذكير تصيفط لـ $name';
  }

  @override
  String get errCouldNotUpdateReview => 'ماقدرناش نحدثو التقييم ديالك';

  @override
  String get errCouldNotVerifyAccount =>
      'ماقدرناش نأكدو الحساب ديالك. عاود حاول.';

  @override
  String get errCouldNotResendCode => 'ماقدرناش نصيفطو كود جديد. عاود حاول.';

  @override
  String get errTooManyAttempts => 'محاولات بزاف. تسنّى شوية وعاود حاول.';

  @override
  String get errUnexpectedResponse => 'جواب ماشي متوقع من السيرفور.';

  @override
  String get errResetCodeNotSent =>
      'ماقدرناش نصيفطو كود إعادة التعيين. عاود حاول.';

  @override
  String get errPasswordNotReset =>
      'ماقدرناش نبدلو كلمة السر ديالك. عاود حاول.';

  @override
  String get errTurnOnLocation => 'شعل خدمات الموقع باش تستعمل الموقع ديالك';

  @override
  String get errLocationDenied => 'إذن الموقع ترفض';

  @override
  String get errLocationBlocked =>
      'الموقع مسدود على لاتاش. فعّلو فالإعدادات باش تكمل.';

  @override
  String get errEnterAmountDot => 'دخّل المبلغ اللي بغيت تزيد.';

  @override
  String get errGuestSessionFailed => 'ماقدرناش نبداو جلسة زائر.';

  @override
  String get errPaymentNotCompletedDot => 'الخلاص ماكملش.';

  @override
  String get errCardDeclinedTryAnotherOrAdd =>
      'الكارط ديالك ترفض. جرب كارط آخر ولا زيد واحد جديد.';

  @override
  String get errCardDeclinedTryAnother => 'الكارط ديالك ترفض. جرب كارط آخر.';

  @override
  String get errCardNotSaved => 'ماقدرناش نحفظو الكارط.';

  @override
  String get errBookingNotFound => 'ماقدرناش نلقاو هاد الحجز.';

  @override
  String get errCouldNotStartAddingCard =>
      'ماقدرناش نبداو إضافة كارط. عاود حاول.';

  @override
  String get errPickDateTimeToPrice => 'اختار تاريخ ووقت قبل ما نحسبو الثمن.';

  @override
  String get errCouldNotPriceTrySlot => 'ماقدرناش نحسبو الثمن. جرب وقت آخر.';

  @override
  String get errPickDateTimeToSend => 'اختار تاريخ ووقت قبل ما تصيفط الطلب.';

  @override
  String get errBookingNotCreated => 'الحجز ماتصنعش. عاود حاول.';

  @override
  String get errCouldNotCreateAccount =>
      'ماقدرناش نصنعو الحساب ديالك. عاود حاول.';

  @override
  String get errCouldNotLoadAccount => 'ماقدرناش نحملو الحساب ديالك.';

  @override
  String get errNothingToSave => 'ماكاين والو نحفظوه.';

  @override
  String get errCouldNotSaveProfileDot => 'ماقدرناش نحفظو البروفيل ديالك.';

  @override
  String get errCouldNotSignIn => 'ماقدرناش ندخلوك. عاود حاول.';

  @override
  String get errAddressNeedsStreet => 'العنوان خاصو سمية الزنقة.';

  @override
  String get errWriteSomething => 'كتب شي حاجة باش تصيفط.';

  @override
  String get errFileEmpty => 'هاد الفيشي خاوي.';

  @override
  String get errPhotoTooLarge => 'هاد التصويرة كبيرة بزاف. جرب واحدة صغيرة.';

  @override
  String get errFileTypeUnsupported =>
      'هاد النوع ديال الفيشي ماخدامش. جرب JPG ولا PNG.';

  @override
  String get errPhotoNotUploadedDot => 'التصويرة ماطلعاتش.';

  @override
  String get errSomethingWentWrong => 'كاين شي مشكل';

  @override
  String get errSomethingWentWrongTryAgain => 'كاين شي مشكل. عاود حاول.';

  @override
  String get errServerTookTooLong => 'السيرفور خدا وقت بزاف. عاود حاول.';

  @override
  String get errNoInternet => 'ماكاين الأنترنيت. شوف الشبكة ديالك وعاود حاول.';

  @override
  String get errNoDataFetched => 'ماجاتش حتى معلومة من السيرفور.';

  @override
  String get errSocketConnecting =>
      'مشكل فالاتصال بالسيرفور. شوف الكونيكسيون ديالك.';

  @override
  String get errServerTimeout => 'السيرفور خدا وقت بزاف باش يجاوب';

  @override
  String uiSignInTo(String reason) {
    return 'دخل باش $reason';
  }

  @override
  String get uiRingChannelDescription => 'كيصوني ملي كيعيط ليك الخدام';

  @override
  String get uiProfilePhoto => 'تصويرة البروفيل';

  @override
  String get uiTaskersSeeItOnBookings =>
      'الخدامة كيشوفوها فالحجوزات والرسائل ديالك.';

  @override
  String get uiChooseFromLibrary => 'اختار من الصور';

  @override
  String get privacyTitle => 'حافظ على الحساب ديالك';

  @override
  String get privacySubtitle => 'بدّل كلمة السر وشوف فين داخل بالحساب ديالك.';

  @override
  String get privacyPasswordGroup => 'كلمة السر';

  @override
  String get privacyDevicesGroup => 'فين داخل بالحساب ديالك';

  @override
  String get privacyCurrentPassword => 'كلمة السر الحالية';

  @override
  String get privacyChangePassword => 'بدّل كلمة السر';

  @override
  String get privacySignedOutNote =>
      'من أجل الأمان ديالك، غاتخرج من جميع الأجهزة من بعد ما تبدل.';

  @override
  String get privacyUnknownDevice => 'جهاز ماعروفش';

  @override
  String privacyLastActive(String when) {
    return 'آخر نشاط $when';
  }

  @override
  String get privacySignOutDevice => 'خرّج';

  @override
  String get privacySignOutDeviceQ => 'تخرّج هاد الجهاز؟';

  @override
  String get privacySignOutDeviceBody =>
      'غايحتاج كلمة السر باش يرجع. وإلا كان هادا هو الجهاز اللي كتستعمل دابا، غاتخرج منو حتى نتا.';

  @override
  String get privacySignOutAll => 'خرّج من جميع الأجهزة';

  @override
  String get privacySignOutAllQ => 'تخرج من كلشي؟';

  @override
  String get privacySignOutAllBody =>
      'جميع الأجهزة، حتى هادا، غايخرجو وغايحتاجو كلمة السر باش يرجعو.';

  @override
  String get okPasswordChanged => 'كلمة السر تبدلات. عافاك دخل مرة أخرى.';

  @override
  String get okDeviceSignedOut => 'الجهاز خرج';

  @override
  String get errCouldNotLoadSessions => 'ماقدرناش نحملو الأجهزة ديالك';

  @override
  String get errCouldNotSignOutDevice => 'ماقدرناش نخرجو داك الجهاز';

  @override
  String get errCouldNotSignOutAll => 'ماقدرناش نخرجو من جميع الأجهزة';

  @override
  String get errCurrentPasswordWrong => 'كلمة السر الحالية ماشي هي هاديك';

  @override
  String get errCouldNotChangePassword => 'ماقدرناش نبدلو كلمة السر';

  @override
  String get errSamePassword => 'اختار كلمة سر مختلفة على الحالية';

  @override
  String get rateAppUnavailable =>
      'التقييم غايتحل ملي يكون لاتاش فالستور. شكرا بزاف على النية!';

  @override
  String get rateAppCouldNotOpen => 'ماقدرناش نحلو الستور';

  @override
  String get paymentHistoryTitle => 'تاريخ الخلاصات';

  @override
  String get paymentHistoryEmpty => 'مازال ماكاين حتى خلاص.';

  @override
  String get paymentHistoryLoadMore => 'شوف أكثر';

  @override
  String get paymentStatusProcessing => 'كيتعالج';

  @override
  String get errCouldNotLoadPaymentHistory =>
      'ماقدرناش نحملو تاريخ الخلاصات ديالك';

  @override
  String get callHistoryTitle => 'المكالمات';

  @override
  String get callOutgoingVoice => 'مكالمة صوتية خارجة';

  @override
  String get callOutgoingVideo => 'مكالمة فيديو خارجة';

  @override
  String get referralTitle => 'عرّض صحابك';

  @override
  String get referralRowSubtitle => 'شارك الكود ديالك وربح مكافآت';

  @override
  String get referralHeroTitle => 'عطي تخفيض وخد مكافأة';

  @override
  String referralFriendGets(String percent) {
    return 'الصحاب كياخدو $percent% تخفيض على أول حجز.';
  }

  @override
  String referralYouGet(String bonus, String minimum) {
    return 'كتربح $bonus ملي يكمل أول حجز مخلص ديالهم بـ $minimum على الأقل.';
  }

  @override
  String get referralYourCode => 'الكود ديالك';

  @override
  String get referralCopy => 'نسخ';

  @override
  String get referralCopied => 'الكود تنسخ';

  @override
  String get referralShare => 'شارك';

  @override
  String referralShareText(String code) {
    return 'تعالى معايا فلاتاش وخد تخفيض على أول حجز. استعمل الكود ديالي $code ملي تسجل.';
  }

  @override
  String get referralStatInvited => 'معرّضين';

  @override
  String get referralStatJoined => 'دخلو';

  @override
  String get referralStatEarned => 'مربوح';

  @override
  String get referralHaveCode => 'عندك كود ديال شي صاحب؟';

  @override
  String get referralHaveCodeBody =>
      'دخّلو قبل أول حجز مخلص باش تاخد التخفيض. تقدر تستعمل واحد غير.';

  @override
  String get referralCodeHint => 'دخّل الكود';

  @override
  String get referralApply => 'طبّق الكود';

  @override
  String referralInvitedBy(String name) {
    return '$name عرّضك.';
  }

  @override
  String get referralInvitedByFriend => 'شي صاحب عرّضك.';

  @override
  String get referralInvitesGroup => 'الصحاب اللي عرّضتي';

  @override
  String get referralRewardsGroup => 'المكافآت';

  @override
  String get referralLeaderboardGroup => 'اللي كيعرّضو بزاف';

  @override
  String get referralNoInvites =>
      'حتى واحد مازال استعمل الكود ديالك. شاركو باش تبدا.';

  @override
  String get referralDisabled => 'برنامج التعريض ماخدامش دابا. رجع من بعد.';

  @override
  String get referralFriend => 'صاحب';

  @override
  String get referralYou => 'نتا';

  @override
  String referralReferralsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعوة ناجحة',
      many: '$count دعوة ناجحة',
      few: '$count دعوات ناجحين',
      two: 'جوج دعوات ناجحين',
      one: 'دعوة وحدة ناجحة',
      zero: 'ماكاين حتى دعوة',
    );
    return '$_temp0';
  }

  @override
  String referralClearsOn(String date) {
    return 'متوفرة $date';
  }

  @override
  String get referralStatusClaimed => 'تسجل';

  @override
  String get referralStatusQualified => 'حجز';

  @override
  String get referralStatusRewarded => 'تكافأ';

  @override
  String get referralStatusExpired => 'فات وقتو';

  @override
  String get referralStatusRevoked => 'تلغى';

  @override
  String get referralRewardPending => 'فالانتظار';

  @override
  String get referralRewardSettled => 'مخلصة';

  @override
  String get referralRewardReversed => 'مرجوعة';

  @override
  String get referralRewardCancelled => 'ملغية';

  @override
  String get referralRewardCredit => 'مكافأة التعريض';

  @override
  String get referralRewardDiscount => 'تخفيض التعريض';

  @override
  String get errCouldNotLoadReferrals => 'ماقدرناش نحملو التعريضات ديالك';

  @override
  String get errReferralCodeShort => 'هاد الكود قصير بزاف';

  @override
  String get errReferralCodeNotFound => 'ماقدرناش نلقاو هاد الكود';

  @override
  String get errCouldNotClaimReferral => 'ماقدرناش نستعملو هاد الكود';

  @override
  String get okReferralClaimed => 'الكود تطبق';

  @override
  String get customTimeAsk => 'خاصك وقت آخر؟ طلبو';

  @override
  String get customTimeCantFind => 'ما لقيتيش وقت يناسبك؟';

  @override
  String get customTimeRequest => 'طلب وقت خاص';

  @override
  String customTimeRequested(String time) {
    return 'تطلب $time';
  }

  @override
  String customTimeNeedsAccept(String name) {
    return 'هاد الوقت ماشي فالأجندة ديال $name، خاصو يوافق عليه.';
  }

  @override
  String get customTimeChange => 'بدّل';

  @override
  String get errPickFutureTime => 'اختار وقت مافاتش';

  @override
  String get txStatusCompleted => 'كملت';

  @override
  String get txStatusPending => 'فالانتظار';

  @override
  String get txStatusFailed => 'فشلت';

  @override
  String get txKindTopUp => 'تعمير البورتفاي';

  @override
  String get txKindBookingPayment => 'خلاص حجز';

  @override
  String get txKindRefund => 'استرجاع';

  @override
  String get txKindWithdrawal => 'سحب';

  @override
  String get txKindTip => 'بورباز';

  @override
  String get txKindMoneyIn => 'فلوس داخلة';

  @override
  String get txKindMoneyOut => 'فلوس خارجة';

  @override
  String get txKindOther => 'معاملة';

  @override
  String get disputeResFullRefund => 'استرجاع كامل';

  @override
  String get disputeResPartialRefund => 'استرجاع جزئي';

  @override
  String get disputeResNoRefund => 'بلا استرجاع';

  @override
  String get disputeResWarning => 'تنبيه';

  @override
  String get disputeStatusOpen => 'محلول';

  @override
  String get disputeStatusUnderReview => 'فالمراجعة';

  @override
  String get disputeStatusEscalated => 'تصاعد';

  @override
  String get disputeStatusResolved => 'تحل';

  @override
  String get disputeStatusClosed => 'مسدود';

  @override
  String get disputeStatusWithdrawn => 'تسحب';

  @override
  String get supportCatBooking => 'حجز';

  @override
  String get supportCatPayment => 'الخلاصات والبورتفاي';

  @override
  String get supportCatAccount => 'الحساب ديالي';

  @override
  String get supportCatProfile => 'البروفيل ديالي';

  @override
  String get supportCatTechnical => 'الأبليكاسيون ماخدامش';

  @override
  String get supportCatOther => 'شي حاجة أخرى';

  @override
  String get supportStatusOpen => 'محلول';

  @override
  String get supportStatusWaiting => 'كيتسنا الجواب ديالك';

  @override
  String get supportStatusInProgress => 'كيتعالج';

  @override
  String get supportStatusEscalated => 'تصاعد';

  @override
  String get supportStatusResolved => 'تحل';

  @override
  String get supportStatusClosed => 'مسدود';

  @override
  String get sortNearest => 'الأقرب';

  @override
  String get sortLowestPrice => 'الأرخص';

  @override
  String get sortHighestPrice => 'الأغلى';

  @override
  String get sortTopRated => 'الأحسن تقييم';

  @override
  String get sortMostBooked => 'الأكثر حجز';

  @override
  String get filterEliteOnly => 'النخبة فقط';

  @override
  String get uiSavedMethod => 'طريقة محفوظة';

  @override
  String get uiDefaultMethod => 'الطريقة الافتراضية';

  @override
  String uiMemberSince(String date) {
    return 'عضو من $date';
  }

  @override
  String get reminderBadgeAwaiting => 'كيتسنا التأكيد';

  @override
  String get reminderBadgeNext => 'تذكير الخدمة الجايا';

  @override
  String get reminderBadgeOnTheWay => 'فالطريق';

  @override
  String get reminderBadgeArrived => 'الخدام وصل';

  @override
  String get reminderBadgeReadyForReview => 'واجد للمراجعة';

  @override
  String get reminderBadgeInProgress => 'الخدمة كتدار';

  @override
  String reminderOnTheJob(String name) {
    return '$name كيخدم';
  }

  @override
  String reminderArrivingSoon(String name) {
    return '$name غايوصل قريب!';
  }

  @override
  String reminderComingTomorrow(String name) {
    return '$name غايجي غدا';
  }

  @override
  String reminderConfirmed(String name) {
    return '$name تأكد';
  }

  @override
  String reminderBodyAwaiting(
    String service,
    String when,
    String time,
    String name,
  ) {
    return 'الطلب ديالك ديال $serviceلـ $when ف $time تصيفط. غانعلموك ملي يقبل $name.';
  }

  @override
  String reminderBodyEnRoute(String service, String time) {
    return 'تبعو مباشرة فالخريطة للخدمة ديال $serviceف $time.';
  }

  @override
  String get reminderBodyArrived =>
      'حل الخدمة باش تشوف الوصول ديالو وتشارك كود البداية.';

  @override
  String reminderBodyAwaitingApproval(String service) {
    return 'شوف خدمة $serviceاللي كملت ووافق عليها.';
  }

  @override
  String reminderBodyInProgress(String service, String time) {
    return 'الخدمة ديالك ديال $serviceبدات ف $time.';
  }

  @override
  String reminderBodyConfirmed(String service, String when, String time) {
    return 'الخدمة ديالك ديال $serviceمبرمجة لـ $when ف $time.';
  }

  @override
  String get uiToday => 'اليوم';

  @override
  String get uiTomorrow => 'غدا';

  @override
  String get callIncomingVideo => 'مكالمة فيديو واردة';

  @override
  String get callIncomingVoice => 'مكالمة صوتية واردة';

  @override
  String get callRinging => 'كيصوني…';

  @override
  String get callConnected => 'متصل';

  @override
  String get callConnecting => 'كيتربط…';

  @override
  String get callNoAnswer => 'ماجاوبش';

  @override
  String get okCallDeclined => 'المكالمة ترفضت';

  @override
  String get okMissedCall => 'مكالمة فايتة';

  @override
  String get okCallCancelled => 'المكالمة تلغات';

  @override
  String get okCallEnded => 'المكالمة سالات';

  @override
  String get errCallFailed => 'المكالمة فشلت';

  @override
  String errCallNeedsBooking(String name) {
    return 'تقدر تعيط لـ $name ملي يكون عندك حجز معاه.';
  }

  @override
  String get errCallsUnavailableNow => 'المكالمات ماشي متوفرة دابا.';

  @override
  String errCallNeedsAcceptance(String name) {
    return 'تقدر تعيط لـ $name ملي يقبل الحجز.';
  }

  @override
  String get errCallsOnlyWhileBooked =>
      'المكالمات متوفرة غير ملي الخدمة محجوزة ولا كتدار.';

  @override
  String get errCallsUnavailableForBooking =>
      'المكالمات ماشي متوفرة لهاد الحجز دابا.';

  @override
  String get uiCurrentLocation => 'الموقع الحالي';

  @override
  String get okDisputeWithdrawn => 'النزاع تسحب';

  @override
  String get okResolutionAccepted => 'الحل تقبل';

  @override
  String get okResolutionDeclined => 'الحل ترفض';

  @override
  String get okAppealSent => 'الاستئناف تصيفط';

  @override
  String get okEvidenceAdded => 'الأدلة تزادت';

  @override
  String get okProfileUpdated => 'البروفيل تحدث';

  @override
  String get okAllCaughtUp => 'ماكاين حتى جديد';

  @override
  String get okRequestClosed => 'الطلب تسد';

  @override
  String get okRequestReopened => 'الطلب تعاود تحل';

  @override
  String get uiNoCardAdded => 'ماكاين حتى كارط';

  @override
  String get okCardSaved => 'الكارط تحفظ';

  @override
  String get okPaymentComplete => 'الخلاص كمل';

  @override
  String get okBookingCancelled => 'الحجز تلغى';

  @override
  String get okProposalDeclined => 'الاقتراح ترفض';

  @override
  String get okReviewUpdated => 'التقييم تحدث';

  @override
  String get uiSignInToBookTasker => 'تحجز خدام';

  @override
  String get uiSignInToSaveTaskers => 'تحفظ الخدامة';

  @override
  String get uiAndTryAgain => 'وعاود حاول.';

  @override
  String get uiCouldNotLoadSavedTaskers =>
      'ماقدرناش نحملو الخدامة المفضلين.\nشوف الكونيكسيون وعاود حاول.';

  @override
  String get uiAnyPrice => 'أي';

  @override
  String uiWillNoLongerSeeIt(String name) {
    return '$name ماباقيش غايشوفو، والوقت غايرجع للأجندة ديالو.';
  }

  @override
  String get uiPricePerHour => 'الثمن فالساعة';

  @override
  String get uiPickADate => 'اختار تاريخ';

  @override
  String get uiChooseADay => 'اختار نهار';

  @override
  String get uiYourInbox => 'الإيميل ديالك';

  @override
  String get uiTheirCalendar => 'الأجندة ديالو.';

  @override
  String get uiAddToWallet => 'زيد للبورتفاي';

  @override
  String get uiIncomingCalls => 'المكالمات الواردة';

  @override
  String get uiIncomingCall => 'مكالمة واردة';

  @override
  String uiSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مفضل',
      many: '$count مفضل',
      few: '$count مفضلين',
      two: 'جوج مفضلين',
      one: 'واحد مفضل',
      zero: 'ماكاين حتى مفضل',
    );
    return '$_temp0';
  }

  @override
  String get uiAvailableWord => 'متوفر';

  @override
  String uiFiltersCount(int count) {
    return 'الفلاتر ($count)';
  }

  @override
  String get manualRowTitle => 'دليل الاستعمال';

  @override
  String get manualRowSubtitle => 'كيفاش تستعمل لاتاش، خطوة بخطوة';

  @override
  String get manualTitle => 'دليل الاستعمال';

  @override
  String get manualSubtitle =>
      'كلشي لي خاصك باش تحجز الخدمات وتسيرهم مع لاتاش.';

  @override
  String get manualTipLabel => 'نصيحة';

  @override
  String get manualHelpTitle => 'باقي محتاج مساعدة؟';

  @override
  String get manualHelpBody =>
      'فريق الدعم ديالنا واجد يعاونك فكل شي ماكاينش فهاد الدليل.';

  @override
  String get manualHelpAction => 'تواصل مع الدعم';

  @override
  String get manualS1Title => 'دير الحساب ديالك';

  @override
  String get manualS1Summary => 'سجل، أكد الإيميل ديالك، وبعدها دخل.';

  @override
  String get manualS1Steps =>
      'كليكي على إنشاء حساب وكتب السمية ديالك، الإيميل، نمرة التيليفون وكلمة السر.\nكنصيفطو ليك كود من 6 أرقام فالإيميل. كتبو فشاشة التحقق باش تأكد الحساب.\nدخل بالإيميل وكلمة السر ديالك. إلا نسيتي كلمة السر كليكي على نسيتي كلمة السر؟ وتبع الكود لي غنصيفطو ليك.\nتقدر تشوف الخدامة بحال ضيف، ولكن خاصك حساب باش تحجز، تحفظ الخدامة ولا تصيفط الرسائل.';

  @override
  String get manualS1Tip =>
      'ما لقيتيش الكود؟ شوف فالرسائل المزعجة (spam)، ولا كليكي على عاود صيفط الكود.';

  @override
  String get manualS2Title => 'لقا الخدام لي كيناسبك';

  @override
  String get manualS2Summary => 'شوف الحرف، قارن الخدامة وحفظ المفضلين ديالك.';

  @override
  String get manualS2Steps =>
      'فتبويب الرئيسية، ختار حرفة بحال كهربائي ولا سباكة، ولا كتب لي بغيتي فمربع البحث.\nاللائحة كتبين التقييم، المسافة وثمن الساعة ديال كل خدام. رتب بالأقرب ولا الأعلى تقييم، بين غير خدامة إيليت، ولا حل زر الفلتر للثمن وغيرو.\nكليكي على شوف البروفيل باش تقرا على الخدام، تشوف المهارات ديالو، تصاور الخدمات لي دار وتقييمات الكليان الآخرين. كليكي على تصويرة باش تشوفها فشاشة كاملة.\nكليكي على القلب باش تزيد الخدام للمفضلين. الخدامة المفضلين كيبانو فتبويب الرئيسية وفالحساب، الخدامة المفضلين.';

  @override
  String get manualS2Tip =>
      'خدامة إيليت عندهم شارة ذهبية على جال التجربة لي ثبتو فلاتاش.';

  @override
  String get manualS3Title => 'حدد الموقع ديالك';

  @override
  String get manualS3Summary => 'الخدامة القريبين منك كيبانو الأولين.';

  @override
  String get manualS3Steps =>
      'لاتاش كتستعمل موقع الخدمة باش تبين ليك الخدامة القريبين وتقول للخدام فين غادي. كل حجز كيمشي ليه.\nباش تحجز فعنوان آخر، زيدو من الحساب، العناوين المحفوظة. العنوان الجديد كيولي هو موقع الخدمة ديالك.\nومن تما حتى كتسير العناوين ديالك.';

  @override
  String get manualS3Tip =>
      'تأكد من العنوان قبل ما تصيفط الطلب: الخدام غادي يمشي لهاد البلاصة بالضبط.';

  @override
  String get manualS4Title => 'احجز خدمة';

  @override
  String get manualS4Summary =>
      'شي خطوات قصار من اختيار الوقت حتى لصيفطة الطلب.';

  @override
  String get manualS4Steps =>
      'كليكي على حجز دابا عند الخدام لي عجبك.\nختار النهار والوقت: ختار نهار وكليكي على واحد من أوقات الخدام. إلا ما ناسبك حتى وقت، كليكي على بغيتي وقت آخر؟ وطلب الوقت ديالك. خاص الخدام يوافق عليه.\nتفاصيل الخدمة: وصف الخدمة وزيد حتى 5 تصاور. بحالو اختياري ولكن كيعاون الخدام يتهيأ.\nتقدير الثمن: شوف ملخص الحجز وتفاصيل الثمن وبعدها كليكي على صيفط الطلب.\nما كيتخصم والو منك ملي كتصيفط الطلب.';

  @override
  String get manualS5Title => 'من بعد ما تصيفط الطلب';

  @override
  String get manualS5Summary => 'الخدام كيقبل، وبعدها كتخلص باش تأكد الحجز.';

  @override
  String get manualS5Steps =>
      'الطلب ديالك كيوصل للخدام، وشاشة الطلب تصيفط كتبين فين وصل. فواش كتسنى تقدر تكتب ليه ولا تسحب الطلب.\nملي الخدام كيقبل، كيوصلك إشعار والحجز كيدوز لالخلاص واجب.\nختار كيفاش تخلص: المحفظة ديال لاتاش، كارط محفوظة ولا كاش للخدام فاليد. ملي كتخلص الحجز كيتأكد.\nإلا ما خلصتيش فالوقت، الحجز كيتلغى وما كيتخصم منك والو.';

  @override
  String get manualS5Tip => 'خلّي الإشعارات مفتوحة باش تعرف ملي الخدام كيجاوب.';

  @override
  String get manualS6Title => 'نهار الخدمة';

  @override
  String get manualS6Summary => 'تبع الخدام، بدا المؤقت ووافق على الخدمة.';

  @override
  String get manualS6Steps =>
      'حل الخدمة من تبويب الخدمات باش تشوف الحالة ديالها مباشرة، من بينها ملي الخدام كيكون فالطريق وملي كيوصل.\nملي كيوصل الخدام كيصور الباب ديالك. شوف التصويرة، وبعدها دير كود البداية وعطيه ليه. المؤقت ما كيبدا حتى الخدام كيكتبو.\nمحتاج وقت زايد؟ كليكي على زيد وقت. وإلا فاتت الخدمة الوقت لي سمحتي بيه، كتوافق على الوقت الزايد قبل ما يتخصم.\nملي كتسالي الخدمة المؤقت كيوقف. شوف النتيجة، وافق عليها وعطي للخدام كود الإنجاز. الخصم الأخير كيتدار فهاديك اللحظة.';

  @override
  String get manualS6Tip =>
      'ما تعطي الكود حتى تكون راضي: الكودات هوما لي كيبداو الوقت المخلص وكيسالوه.';

  @override
  String get manualS7Title => 'الخلاص والمحفظة';

  @override
  String get manualS7Summary => 'خلص بالمحفظة، بكارط ولا بالكاش.';

  @override
  String get manualS7Steps =>
      'تبويب المحفظة كيبين ليك الرصيد، الفلوس لي دخلات وخرجات هاد الشهر وآخر المعاملات ديالك.\nكليكي على زيد فلوس، كتب المبلغ وخلص بالكارط باش تعمر المحفظة.\nحفظ الكارطات ديالك فطرق الخلاص. الكارط الأساسية كتبان الأولى.\nكل خلاصة وكل استرجاع كيبان فسجل المدفوعات مع الحالة والمبلغ.\nالأثمنة والأرصدة كيبانو بالعملة المحلية.';

  @override
  String get manualS7Tip => 'الخلاص بالمحفظة هو أسرع طريقة باش تأكد الحجز.';

  @override
  String get manualS8Title => 'سير الخدمات ديالك';

  @override
  String get manualS8Summary => 'كلشي على الحجوزات ديالك فتبويب واحد.';

  @override
  String get manualS8Steps =>
      'تبويب الخدمات كيتحل على الأرقام ديالك: الحجوزات النشيطة، التقييمات لي عطيتي ونسبة الإكمال.\nالخدمة الجاية ديالك كتبان فكارط، وتقدر تمرر بين شحال من وحدة. منها تقدر تكتب للخدام، تتبع الخدمة ولا تصيفط تذكير.\nاستعمل الخدمات المحجوزة، التاريخ والتقييمات باش تنتقل بين الخدمات الجاية، الفايتة والتقييمات لي كتبتي.\nحل أي خدمة باش تشوف التفاصيل ديالها، طلب وقت جديد بـبدّل الوقت، ولا لغيها.';

  @override
  String get manualS8Tip => 'تقدر تصيفط تذكير للخدام مرة فكل 15 دقيقة.';

  @override
  String get manualS9Title => 'الرسائل والمكالمات';

  @override
  String get manualS9Summary => 'هضر مع الخدام قبل الخدمة، فوقتها وبعدها.';

  @override
  String get manualS9Steps =>
      'تبويب الرسائل كيبين المحادثات ديالك. رقم كيبين شحال من رسالة ما قريتيهاش.\nفالمحادثة تقدر تصيفط نص وتصاور. كتشوف ملي الخدام كيكون أونلاين ولا آخر ظهور ديالو وملي كيكتب.\nكليكي على أيقونة التيليفون فالمحادثة باش تتصل بالخدام داخل التطبيق.\nالمكالمات لي تديرو على حجز كيبانو فشاشة الخدمة ديالو تحت سجل المكالمات.';

  @override
  String get manualS9Tip =>
      'تفاصيل الحجز ديالك كيتصيفطو للمحادثة بوحدهم ملي كتصيفط الطلب.';

  @override
  String get manualS10Title => 'قيّم وقول رأيك';

  @override
  String get manualS10Summary => 'رأيك كيعاون الكليان الآخرين يختارو.';

  @override
  String get manualS10Steps =>
      'ملي كتسالي الخدمة قيّم الخدام من نجمة حتى 5 نجمات وكتب تعليق.\nتقدر تعدل تقييم من الخدمات، التقييمات، مادام التعديل مسموح.\nالتقييمات لي فبروفيل الخدام جايين من كليان حقيقيين. والتقييم ديالك وعدد التقييمات لي كتبتي كتلقاهم فالحساب ديالك.';

  @override
  String get manualS10Tip =>
      'التعليقات الواضحة، بحال شنو دازت مزيان، هي لي كتعاون بزاف.';

  @override
  String get manualS11Title => 'إلا وقع شي مشكل';

  @override
  String get manualS11Summary => 'بلغ على مشكل وطلب المساعدة.';

  @override
  String get manualS11Steps =>
      'فالخدمة كليكي على بلغ على مشكل، شرح شنو وقع وزيد تصاور. الدعم كيراجع الأمر وخلاص هاد الحجز كيبقى معلق فهاد الوقت.\nتقدر تسحب النزاع فأي وقت. وهنا كيتحل التعليق على الخلاص.\nولأي حاجة أخرى سير للحساب، المساعدة والدعم باش تبدا طلب وتتبع الأجوبة.\nالمبالغ المسترجعة كتبان فسجل المدفوعات.';

  @override
  String get manualS11Tip =>
      'زيد التصاور والتفاصيل بكري: كيعاون الدعم يقرر بسرعة.';

  @override
  String get manualS12Title => 'الحساب والإعدادات ديالك';

  @override
  String get manualS12Summary => 'خلي لاتاش تخدم على ذوقك.';

  @override
  String get manualS12Steps =>
      'المعلومات ديالك: بدّل السمية، نمرة التيليفون والتصويرة ديالك.\nالعناوين المحفوظة والخدامة المفضلين: حافظ على البلايص والناس لي كتستعمل بزاف.\nاللغة: ختار الإنجليزية، العربية (الفصحى)، الدارجة المغربية، الفرنسية ولا الإسبانية. والإشعارات والإيميلات كيتبعو الاختيار ديالك.\nالخصوصية والأمان: بدّل كلمة السر، شوف الأجهزة لي مسجل فيها وخرج من جهاز واحد ولا من جميعهم.\nعرّض صحابك: شارك كود الإحالة ديالك وربح مكافآت ملي صحابك كيسجلو.\nقيّم التطبيق وخروج كاينين فآخر تبويب الحساب.';

  @override
  String get manualS12Tip => 'من بعد ما تبدل كلمة السر كتخرج من جميع الأجهزة.';

  @override
  String get manualS13Title => 'أجوبة سريعة';

  @override
  String get manualS13Summary => 'الأسئلة لي كيسولو عليها الكليان بزاف.';

  @override
  String get manualS13Steps =>
      'واش كيتخصم منيّ شي حاجة ملي كنصيفط الطلب؟ || لا. كتخلص غير من بعد ما الخدام يقبل، وأنت كتختار الطريقة.\nشنو ندير إلا الخدام ما جاوبش؟ || كتب ليه من شاشة الطلب تصيفط، صيفط تذكير من تبويب الخدمات، ولا سحب الطلب وحجز مع واحد آخر.\nواش نقدر نبدل الوقت؟ || إيه. حل الخدمة وكليكي على بدّل الوقت باش تطلب وقت جديد.\nكيفاش نزيد الفلوس فالمحفظة؟ || تبويب المحفظة، زيد فلوس، كتب المبلغ وخلص بالكارط.\nفين كنلقى الخدمات الفايتة ديالي؟ || تبويب الخدمات، التاريخ.\nكيفاش نبدل لغة التطبيق؟ || الحساب، اللغة.';

  @override
  String get manualS13Tip =>
      'باقي معطل؟ تواصل مع الدعم من الحساب، المساعدة والدعم.';

  @override
  String uiMapAway(String distance) {
    return 'بعيد بـ $distance';
  }

  @override
  String get uiMapAtAddress => 'فالعنوان ديالك';

  @override
  String get uiMapRecenter => 'بين المكانين';

  @override
  String get uiMapExpand => 'كبّر الخريطة';

  @override
  String get uiMapMinimize => 'صغّر الخريطة';

  @override
  String get pwdStrengthTitle => 'قوة كلمة السر';

  @override
  String get pwdStrengthWeak => 'ضعيفة';

  @override
  String get pwdStrengthMedium => 'متوسطة';

  @override
  String get pwdStrengthStrong => 'قوية';

  @override
  String get pwdRuleLength => '8 حروف';

  @override
  String get pwdRuleLetter => 'Aa';

  @override
  String get pwdRuleNumber => '123';

  @override
  String get pwdRuleSpecial => '@#\$';

  @override
  String get valPasswordRules =>
      'استعمل 8 حروف على الأقل فيها حرف، رقم ورمز خاص.';

  @override
  String get supportLiveChatTitle => 'الشات المباشر';

  @override
  String get supportLiveChatSubtitle => 'هضر مع فريق الدعم ديالنا دابا';

  @override
  String get supportLiveChatStart => 'بدا الشات';

  @override
  String get supportLiveChatContinue => 'كمّل الشات';

  @override
  String get supportLiveChatUnavailable =>
      'الشات المباشر ماخدامش دابا. صيفط لينا طلب عوض.';

  @override
  String get supportLiveChatPrompt => 'كيفاش نقدرو نعاونوك؟';

  @override
  String get supportLiveChatHint => 'كتب الرسالة الأولى ديالك…';

  @override
  String get supportLiveChatSubject => 'الشات المباشر';

  @override
  String get supportAgentTyping => 'الدعم كيكتب…';

  @override
  String get errLiveChatNotStarted => 'ما قدرناش نبداو الشات. عاود جرب.';

  @override
  String disputeReportedOn(String date) {
    return 'تبلّغ نهار $date';
  }

  @override
  String disputeDecidedOn(String date) {
    return 'تحسم نهار $date';
  }

  @override
  String disputeEvidenceDue(String date) {
    return 'آخر أجل $date';
  }

  @override
  String get disputeRefundPending => 'ترجاع الفلوس فالطريق';

  @override
  String get disputeRefundSent => 'الفلوس ترجعو ليك';

  @override
  String get disputeRefundFailed =>
      'ترجاع الفلوس ما دازش. الدعم غادي يتواصل معاك.';

  @override
  String get disputeRefundTransferred => 'الفلوس ترجعو بالتحويل';

  @override
  String get disputeFilterAll => 'كلشي';

  @override
  String get disputeFilterActive => 'المفتوحين';

  @override
  String get disputeFilterClosed => 'المسدودين';

  @override
  String get disputeNoneActive => 'ما كاين حتى شكاية مفتوحة.';

  @override
  String get disputeNoneClosed => 'مازال ما كاين حتى شكاية مسدودة.';

  @override
  String get disputeRatingCommentHint => 'عاود لينا كثر (اختياري)';

  @override
  String get homeNearbyTaskers => 'خدامة قراب ليك';

  @override
  String get homeNearbyClosest => 'الأقرب ليك هوما اللولين';

  @override
  String get homeNearbyTopRated => 'اللي عندهم أحسن تقييم قراب ليك';

  @override
  String get homeNearbyElite => 'خدامة Elite قراب ليك';

  @override
  String get homeNoNearbyTaskers => 'مازال ما كاين حتى خدام قريب ليك.';

  @override
  String get homeNoNearbyElite => 'مازال ما كاين حتى خدام Elite قريب ليك.';

  @override
  String uiFavouriteTaskerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خدّام مفضل',
      many: '$count خدّام مفضل',
      few: '$count خدامة مفضلين',
      two: 'جوج خدامة مفضلين',
      one: 'خدّام مفضل واحد',
      zero: 'ماكاين حتى خدّام مفضل',
    );
    return '$_temp0';
  }

  @override
  String get homeDraftTitle => 'كمّل الحجز ديالك';

  @override
  String get homeDraftResume => 'كمّل';

  @override
  String get homeDraftDiscard => 'مسح المسودة';

  @override
  String get homeDraftNoTime => 'ختار النهار والوقت';

  @override
  String get locationMapCurrent => 'الموقع ديالك دابا';

  @override
  String get locationMapSelected => 'الموقع اللي ختاريتي';

  @override
  String get locationMapConfirm => 'أكد الموقع';

  @override
  String get locationMapRecenter => 'رجّع الخريطة للوسط';

  @override
  String get locationMapZoomIn => 'كبّر';

  @override
  String get locationMapZoomOut => 'صغّر';

  @override
  String get locationMapPinned => 'الموقع اللي حطيتي';

  @override
  String get locationMapDragHint => 'حرّك الخريطة باش تحط الدبوس';

  @override
  String get locationMapFinding => 'كنقلبو على العنوان…';

  @override
  String get locationMapSaved => 'العنوان المحفوظ';

  @override
  String get uiEditAddress => 'بدّل العنوان';

  @override
  String get uiAddressLocationLabel => 'الموقع';

  @override
  String get uiChangeOnMap => 'بدّل فالخريطة';

  @override
  String get errCouldNotUpdateAddress => 'ماقدرناش نبدلو العنوان';

  @override
  String get uiServicesOffered => 'الخدمات';

  @override
  String get uiExperienceUnderYear => 'قل من عام ديال التجربة';

  @override
  String uiExperienceYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عام ديال التجربة',
      many: '$count عام ديال التجربة',
      few: '$count سنين ديال التجربة',
      two: 'عامين ديال التجربة',
      one: 'عام ديال التجربة',
      zero: '$count عام ديال التجربة',
    );
    return '$_temp0';
  }

  @override
  String get callPillMissedVoice => 'مكالمة صوتية فاتتك';

  @override
  String get callPillMissedVideo => 'مكالمة فيديو فاتتك';

  @override
  String get callPillNoAnswerVoice => 'مكالمة صوتية ما جاوب عليها حد';

  @override
  String get callPillNoAnswerVideo => 'مكالمة فيديو ما جاوب عليها حد';

  @override
  String get callPillCancelledVoice => 'المكالمة الصوتية تلغات';

  @override
  String get callPillCancelledVideo => 'مكالمة الفيديو تلغات';

  @override
  String get callPillDeclinedVoice => 'المكالمة الصوتية ترفضات';

  @override
  String get callPillDeclinedVideo => 'مكالمة الفيديو ترفضات';

  @override
  String get cancelReasonHeading => 'السبب';

  @override
  String get cancelReasonOther => 'آخر';

  @override
  String get cancelReasonHint => 'كتب السبب ديالك…';

  @override
  String get cancelReasonTooShort => 'عافاك زيد شوية د التفاصيل';

  @override
  String get reqCardTitle => 'طلب حجز جديد';

  @override
  String get reqCardService => 'الخدمة';

  @override
  String get reqCardWhen => 'فاش';

  @override
  String get reqCardWhere => 'فين';

  @override
  String get reqCardEstimate => 'التقدير';

  @override
  String get reqCardPayment => 'الخلاص';

  @override
  String get reqCardFinalPrice => 'الثمن النهائي كيتحدد منين تسالي الخدمة';

  @override
  String get reqCardDetails => 'تفاصيل الخدمة';

  @override
  String get reqCardPhotosAttached => 'تصاور الخدمة مرفقين.';

  @override
  String reqCardPhotosOnRequest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count د التصاور د الخدمة فطلب الحجز.',
      one: 'تصويرة وحدة د الخدمة فطلب الحجز.',
    );
    return '$_temp0';
  }

  @override
  String get errCouldNotOpenLink => 'ما قدرناش نفتحو الرابط';

  @override
  String get rateThisTasker => 'قيّم هاد الخدّام';

  @override
  String get rateGiveReview => 'كتب رأيك';

  @override
  String get rateTapEachHint => 'ضغط على النجوم باش تقيّم كل وحدة';

  @override
  String get rateAspectService => 'الخدمة';

  @override
  String get rateAspectCommunication => 'التواصل';

  @override
  String get rateAspectBehaviour => 'السلوك';

  @override
  String get rateAspectRate => 'الثمن';

  @override
  String get myReviewsTitle => 'التقييمات ديالي';

  @override
  String get myReviewsRowSubtitle => 'شنو قالو عليك الخدّامة، والتقييمات ديالك';

  @override
  String get myReviewsAboutMe => 'عليّا';

  @override
  String get myReviewsIWrote => 'كتبتهم';

  @override
  String get myReviewsEmptyAboutMe =>
      'التقييمات ديال الخدّامة كيبانو هنا من بعد ما تسالي الخدمة.';

  @override
  String get myReviewsEmptyWritten =>
      'التقييمات اللي كتكتب على الخدّامة كيبانو هنا.';

  @override
  String myReviewsNoneWithStars(int stars) {
    return 'ما كاين حتى تقييم ب $stars نجوم. ضغط على السطر مرة أخرى باش تشوفهم كاملين.';
  }

  @override
  String myReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييمات',
      one: 'تقييم واحد',
    );
    return '$_temp0';
  }

  @override
  String get myReviewsYouReviewed => 'قيّمتي';

  @override
  String get myReviewsViewTask => 'شوف الخدمة';

  @override
  String get myReviewsEdit => 'بدّل التقييم';

  @override
  String get myReviewsDelete => 'حيّد التقييم';

  @override
  String get myReviewsDeleteTitle => 'تحيّد هاد التقييم؟';

  @override
  String get myReviewsDeleteBody => 'التقييم ديالك غادي يتحيّد نهائيا.';

  @override
  String get myReviewsSomeone => 'شي خدّام';

  @override
  String get okReviewDeleted => 'التقييم تحيّد';

  @override
  String get errCouldNotDeleteReview => 'ما قدرناش نحيّدو التقييم ديالك';

  @override
  String get myReviewsEditShort => 'بدّل';

  @override
  String get myReviewsDeleteShort => 'حيّد';

  @override
  String get privacyThisDevice => 'هاد التيليفون';

  @override
  String get activityPaymentTitle => 'توصلنا بالخلاص';

  @override
  String get activityPaymentNote => 'الخلاص تسجل مزيان';

  @override
  String get activityCashSelectedTitle => 'تختار الخلاص بالكاش';

  @override
  String get activityCashSelectedNote => 'غادي تخلص المهني فالبلاصة';

  @override
  String get activityCashReceivedTitle => 'توصل بالكاش';

  @override
  String get activityCashReceivedNote => 'المهني أكد الخلاص ديالك بالكاش';

  @override
  String get activityRefundTitle => 'ترجيع الفلوس';

  @override
  String get activityRefundNote => 'المنصة سجلات حالة الترجيع';

  @override
  String get activityHeadingTitle => 'المهني جاي فالطريق';

  @override
  String get activityHeadingNote => 'المهني ديالك جاي عندك';

  @override
  String get activityArrivedTitle => 'المهني وصل';

  @override
  String get activityArrivedNote => 'المهني ديالك سجل الوصول';

  @override
  String get activityStartedTitle => 'الخدمة بدات';

  @override
  String get activityStartedNote => 'الخدمة خدامة دابا';

  @override
  String get activityCompletedTitle => 'الخدمة سالات';

  @override
  String get activityCompletedNote => 'الخدمة تعلمات بلي سالات';

  @override
  String get activityReviewTitle => 'توصلنا بتقييم';

  @override
  String get activityReviewNote => 'تخلا تقييم على هاد الخدمة';

  @override
  String get activityDisputeTitle => 'تحل نزاع';

  @override
  String get activityDisputeNote => 'تقدم نزاع';

  @override
  String get activityDisputeResolvedTitle => 'النزاع تحل';

  @override
  String get activityDisputeResolvedNote => 'النزاع تسد';

  @override
  String get activityInvoiceTitle => 'الفاتورة واجدة';

  @override
  String get activityInvoiceNote => 'الفاتورة ديالك متوفرة';

  @override
  String get activityReceiptTitle => 'وصل الخلاص واجد';

  @override
  String get activityReceiptNote => 'وصل الخلاص ديالك متوفر';

  @override
  String get activityReceiptExplain =>
      'هادا وصل الخلاص ديالك. الفاتورة النهائية غادي تجي ملي تسالي الخدمة.';

  @override
  String get activityArrivalProofTitle => 'تصويرة الوصول';

  @override
  String get activityArrivalProofNote => 'بارطاجاها المهني ملي وصل';

  @override
  String get activityCompletionProofTitle => 'دليل الإنجاز';

  @override
  String get activityCompletionProofNote => 'بارطاجاها المهني ملي سالا';

  @override
  String get activityOtherTitle => 'تحديث ديال الحجز';

  @override
  String get activityOtherNote => 'سجلاتو Latache';

  @override
  String get activityRefundAmount => 'مبلغ الترجيع';

  @override
  String get activityRefundedAmount => 'المبلغ اللي ترجع';

  @override
  String get activityRefundProcessing => 'الترجيع كيتعالج';

  @override
  String get activityRefundCompleted => 'الترجيع تسالا';

  @override
  String get activityTotalPaid => 'المجموع المخلص';

  @override
  String get activityViewPdf => 'شوف PDF';

  @override
  String get activityRateTasker => 'قيم المهني ديالك';

  @override
  String get activityEditRating => 'بدل التقييم ديالك';

  @override
  String get activityRatingSaved => 'شكرا على التقييم ديالك';

  @override
  String get activityRatingFailed => 'ماقدرناش نسجلو التقييم ديالك. عاود جرب.';

  @override
  String get activityRowService => 'الخدمة';

  @override
  String get activityRowWhen => 'إمتى';

  @override
  String get activityRowMethod => 'الطريقة';

  @override
  String get activityRowServiceAmount => 'ثمن الخدمة';

  @override
  String get activityRowPlatformFee => 'مصاريف المنصة';

  @override
  String get activityRowTotal => 'المجموع';

  @override
  String get activityRowRefunded => 'اللي ترجع';

  @override
  String get activityRowInvoice => 'فاتورة';

  @override
  String get activityRowReceipt => 'وصل';

  @override
  String get invoiceDocTitle => 'الفاتورة';

  @override
  String get invoiceReceiptTitle => 'وصل الخلاص';

  @override
  String get invoiceOpenFailed => 'ماقدرناش نحلو هاد الوثيقة. عاود جرب.';

  @override
  String get authReferralAsk => 'عندك كود الإحالة؟';

  @override
  String get authReferralLabel => 'كود الإحالة (اختياري)';

  @override
  String get authReferralHint => 'كود من صاحبك اللي عرضك';

  @override
  String get authReferralLength => 'كود الإحالة فيه من 8 حتى 20 حرف';

  @override
  String get authReferralApplied => 'كود الإحالة تزاد';

  @override
  String get authReferralRejected => 'ماقدرناش نخدمو بكود الإحالة ديالك';

  @override
  String get taskOvertimeLater =>
      'إلا الخدمة بغات وقت كثر، المهني كيكمل. غادي توافق على الوقت الزايد فالخر.';

  @override
  String taskOvertimeRunning(String time) {
    return 'فات الوقت: +$time';
  }

  @override
  String get taskOvertimeApproveAtEnd =>
      'غادي توافق على الوقت الزايد ملي تسالي الخدمة.';

  @override
  String get cancelQuoteLateTitle => 'كاينة مصاريف ديال الإلغاء المتأخر';

  @override
  String get cancelQuotePaid => 'خلصتي';

  @override
  String get cancelQuoteFee => 'مصاريف الإلغاء المتأخر';

  @override
  String get cancelQuoteRefund => 'غادي ترجع ليك';

  @override
  String get cancelQuoteFreeTitle => 'إلغاء بلاش';

  @override
  String cancelQuoteFreeBody(String amount) {
    return 'غادي ترجع ليك $amount كاملة.';
  }

  @override
  String cancelQuoteFreeUntil(String when) {
    return 'الإلغاء بلاش حتى $when';
  }

  @override
  String get withdrawTitle => 'سحب للبنكة';

  @override
  String get withdrawAvailable => 'اللي تقدر تسحب';

  @override
  String get withdrawAmount => 'المبلغ';

  @override
  String get withdrawMax => 'الكل';

  @override
  String get withdrawAmountMin => 'دخل على الأقل 1.00';

  @override
  String withdrawAmountTooHigh(String amount) {
    return 'تقدر تسحب حتى $amount';
  }

  @override
  String get withdrawHolder => 'سمية مول الحساب';

  @override
  String get withdrawHolderHint => 'بحال اللي مكتوب فالحساب البنكي';

  @override
  String get withdrawHolderMissing => 'دخل سمية مول الحساب';

  @override
  String get withdrawIban => 'IBAN ولا RIB';

  @override
  String get withdrawIbanHelp => 'RIB المغربي فيه 24 رقم.';

  @override
  String get withdrawIbanInvalid => 'شوف مزيان IBAN ولا RIB';

  @override
  String get withdrawBank => 'سمية البنكة (اختياري)';

  @override
  String get withdrawBankHint => 'بحال التجاري وفا بنك';

  @override
  String get withdrawReviewNote =>
      'المبلغ كيتحجز دغيا. Latache كتراجع الطلب ومن بعد كتصيفط الفيرمو.';

  @override
  String get withdrawSubmit => 'طلب السحب';

  @override
  String get withdrawSent => 'تطلب السحب. غادي نعلموك ملي يتصيفط.';

  @override
  String get withdrawUnavailable =>
      'السحب للبنكة مازال ماكاينش. تواصل مع الدعم إلا بغيتي الرصيد ديالك.';

  @override
  String get withdrawHistory => 'السحوبات ديالك';

  @override
  String get withdrawNone => 'مازال ماكاين حتى سحب.';

  @override
  String get withdrawStatusPaid => 'تصيفط';

  @override
  String get withdrawStatusProcessing => 'كيتعالج';

  @override
  String get withdrawStatusReview => 'كيتراجع';

  @override
  String get withdrawStatusRejected => 'ترفض';

  @override
  String get withdrawStatusFailed => 'فشل';

  @override
  String get withdrawStatusCancelled => 'تلغى';

  @override
  String get invoicesTitle => 'الفواتير';

  @override
  String get invoicesEmpty =>
      'الفواتير والوصولات ديالك غادي يبانو هنا ملي تخلص شي خدمة.';

  @override
  String get invoicesLoadFailed => 'ماقدرناش نجيبو الفواتير ديالك.';

  @override
  String get invoiceKindInvoice => 'فاتورة';

  @override
  String get invoiceKindReceipt => 'وصل الخلاص';

  @override
  String get invoiceKindCreditNote => 'ورقة الترجيع';

  @override
  String get invoiceKindLateCancellation => 'إلغاء متأخر';

  @override
  String get invoiceKindDeposit => 'وصل الضمانة';

  @override
  String get invoiceVoided => 'ملغية';

  @override
  String get walletQuickWithdraw => 'سحب';

  @override
  String get walletQuickHistory => 'السجل';
}
