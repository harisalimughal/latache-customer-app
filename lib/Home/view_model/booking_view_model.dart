import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/booking_quote.dart';
import 'package:latache/Home/model/booking_quote_request.dart';
import 'package:latache/Home/model/booking_request.dart';
import 'package:latache/Home/model/booking_summary_message.dart';
import 'package:latache/Home/model/cost_estimate.dart';
import 'package:latache/Home/model/payment_method.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/task_photo.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Tasker/model/booking.dart';

/// The whole booking transaction in one view model: "Select Date & Time" and
/// "Cost Estimate" are two screens over the same state, so they share this
/// instead of copying a draft between two view models.
///
/// It is created when a booking starts and dies when the flow is left, which
/// is why it stays separate from the app-wide `HomeViewModel` — a half-filled
/// booking must not outlive its screens.
class BookingViewModel extends ChangeNotifier {
  BookingViewModel({
    required this.tasker,
    required this.serviceName,
    UserLocation? initialLocation,
    WalletViewModel? wallet,
    TaskerApiService? taskerApi,
    BookingApiService? bookingApi,
    PaymentsService? paymentsApi,
    UploadsService? uploads,
    ConversationsService? conversations,
  }) : _location = initialLocation,
       _wallet = wallet,
       _taskerApi = taskerApi ?? TaskerApiService(FlutterDio()),
       _bookingApi = bookingApi ?? BookingApiService(FlutterDio()),
       _paymentsApi = paymentsApi ?? PaymentsService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio()),
       _conversations = conversations ?? ConversationsService(FlutterDio());

  /// Direct entry on the estimate step with a finished draft — used by tests
  /// and any future deep link into payment.
  BookingViewModel.forDraft(
    BookingDraft draft, {
    WalletViewModel? wallet,
    TaskerApiService? taskerApi,
    BookingApiService? bookingApi,
    PaymentsService? paymentsApi,
    UploadsService? uploads,
    ConversationsService? conversations,
  }) : tasker = draft.tasker,
       serviceName = draft.serviceName,
       _location = null,
       _wallet = wallet,
       _taskerApi = taskerApi ?? TaskerApiService(FlutterDio()),
       _bookingApi = bookingApi ?? BookingApiService(FlutterDio()),
       _paymentsApi = paymentsApi ?? PaymentsService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio()),
       _conversations = conversations ?? ConversationsService(FlutterDio()) {
    _urgency = draft.urgency;
    _date = draft.date;
    _timeSlot = draft.timeSlot;
    notesController.text = draft.notes;
    _draft = draft;
    // The local fallback, so entering here directly still shows a breakdown.
    // The estimate screen re-prices it against the quote endpoint on open.
    _estimate = _estimateFor(draft);
  }

  final Tasker tasker;

  /// What the user is booking, carried through to the estimate and receipt.
  final String serviceName;

  /// The app's wallet, so the payment step offers the user's real cards and
  /// charges the real balance. Null only where a booking is built without the
  /// provider stack, in which case the payment step falls back to its own
  /// seeded wallet row.
  final WalletViewModel? _wallet;

  /// Where the bookable slots come from: `GET /api/taskers/:id/availability`.
  final TaskerApiService _taskerApi;

  /// The bookings endpoints: the quote behind every figure on the Cost
  /// Estimate screen, and the request itself.
  final BookingApiService _bookingApi;

  /// Handed on to the request-sent screen, which outlives this view model —
  /// the booking stack is popped before it is pushed — and so cannot read the
  /// service off it later. Exposing it here is what keeps the whole flow
  /// injectable from one place in tests.
  BookingApiService get bookingApi => _bookingApi;

  /// `GET /api/payments/methods` — the saved cards in the payment picker.
  final PaymentsService _paymentsApi;

  /// Puts the job's photos on Cloudinary; the booking then carries references
  /// to them, never the files.
  final UploadsService _uploads;

  /// Posts the request's summary into the booking's chat once it is made.
  final ConversationsService _conversations;

  final TextEditingController notesController = TextEditingController();

  // ---------------------------------------------------------------------------
  // Photos of the job, sent with the request as `bookingDetails.attachments`.

  /// The most photos one request carries. The endpoint sets no limit; five is
  /// plenty to show a job, and keeps the tiles to a single row.
  static const int maxTaskPhotos = 5;

  List<TaskPhoto> _taskPhotos = const [];

  /// In the order they were added, each with its upload's progress.
  List<TaskPhoto> get taskPhotos => _taskPhotos;

  int get taskPhotoSlotsLeft => maxTaskPhotos - _taskPhotos.length;

  bool get uploadingTaskPhotos => _taskPhotos.any((p) => p.isUploading);

  int _nextPhotoId = 0;

  /// The uploads still running, which "Continue to Payment" waits on.
  final Map<int, Future<void>> _photoUploads = {};

  /// Set once the screen is gone. An upload can land after that, and there is
  /// then nothing left to tell.
  bool _disposed = false;

  /// Adds photos and starts each one uploading straight away — so they are
  /// usually there before the customer reaches payment, and a failure shows
  /// on the photo it happened to rather than on the whole request.
  void addTaskPhotos(List<PickedPhoto> photos) {
    if (photos.isEmpty) return;
    final int room = taskPhotoSlotsLeft;
    if (photos.length > room) {
      _showError('Up to $maxTaskPhotos photos per request');
    }
    if (room <= 0) return;
    final List<TaskPhoto> added = [
      for (final PickedPhoto photo in photos.take(room))
        TaskPhoto(id: _nextPhotoId++, photo: photo),
    ];
    _taskPhotos = [..._taskPhotos, ...added];
    notifyListeners();
    added.forEach(_startUpload);
  }

  /// Tries a failed photo again. Only that one — the rest are already up.
  void retryTaskPhoto(int id) {
    final TaskPhoto? photo = _taskPhoto(id);
    if (photo == null || !photo.failed) return;
    final TaskPhoto again = TaskPhoto(id: id, photo: photo.photo);
    _putTaskPhoto(again);
    _startUpload(again);
  }

  void removeTaskPhoto(int id) {
    _taskPhotos = [
      for (final TaskPhoto photo in _taskPhotos)
        if (photo.id != id) photo,
    ];
    _photoUploads.remove(id);
    notifyListeners();
  }

  TaskPhoto? _taskPhoto(int id) {
    for (final TaskPhoto photo in _taskPhotos) {
      if (photo.id == id) return photo;
    }
    return null;
  }

  void _putTaskPhoto(TaskPhoto photo) {
    _taskPhotos = [
      for (final TaskPhoto p in _taskPhotos) p.id == photo.id ? photo : p,
    ];
    notifyListeners();
  }

  void _startUpload(TaskPhoto photo) {
    final Future<void> upload = _uploadTaskPhoto(photo);
    _photoUploads[photo.id] = upload;
    upload.whenComplete(() {
      // A retry may have replaced this entry with its own upload by now.
      if (identical(_photoUploads[photo.id], upload)) {
        _photoUploads.remove(photo.id);
      }
    });
  }

  Future<void> _uploadTaskPhoto(TaskPhoto photo) async {
    try {
      final UploadedFile file = await _uploads.uploadSingle(
        bytes: photo.photo.bytes,
        filename: photo.photo.filename,
        mimeType: photo.photo.mimeType,
        folder: UploadFolder.bookingAttachments,
      );
      // Removed while it was on its way, or the screen has gone.
      if (_disposed || _taskPhoto(photo.id) == null) return;
      _putTaskPhoto(photo.copyWith(uploaded: file));
    } catch (e) {
      if (_disposed || _taskPhoto(photo.id) == null) return;
      _putTaskPhoto(photo.copyWith(failed: true));
      final ApiError error = ApiError.from(e);
      _showError(
        error.displayMessage.isEmpty
            ? 'A photo could not be uploaded'
            : error.displayMessage,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Attached views: the two screens of the flow attach on init and detach on
  // dispose, so errors surface on whichever step is on top.

  final List<BookingView> _views = [];

  void _attach(BookingView view) {
    view.setViewModel(this);
    _views.add(view);
  }

  void detach(BookingView view) => _views.remove(view);

  void _showError(String msg) {
    if (_views.isNotEmpty) _views.last.showError(msg);
  }

  void _showSuccess(String msg) {
    if (_views.isNotEmpty) _views.last.showSuccess(msg);
  }

  /// Schedule screen entry: attach and fetch the time slots. Deferred to after
  /// the frame because `init` runs from the view's `initState`, and the first
  /// `notifyListeners` would land mid-build.
  void initSchedule({required BookingView view}) {
    _attach(view);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadSlots());
  }

  /// Estimate screen entry: attach and fetch the payment methods.
  void initPayment({required BookingView view}) {
    _attach(view);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadPayment());
  }

  // ---------------------------------------------------------------------------
  // Step one: urgency, the date field, the time strip and the notes box, plus
  // the validation that gates "Continue to Payment".

  bool _loading = true;
  bool get loading => _loading;

  ServiceUrgency _urgency = ServiceUrgency.normal;
  ServiceUrgency get urgency => _urgency;

  DateTime? _date;
  DateTime? get date => _date;

  /// The chosen slot's label, which is what the draft and the receipt carry.
  String? _timeSlot;
  String? get timeSlot => _timeSlot;

  /// The chosen slot itself, kept so the booking can be submitted with the
  /// backend's own slot id and 24-hour times rather than a parsed label.
  AvailabilitySlot? _slot;
  AvailabilitySlot? get slot => _slot;

  /// The tasker's published calendar. Fetched once when the step opens; the
  /// date field and the time strip are both read out of it.
  TaskerAvailability _availability = TaskerAvailability.empty;
  TaskerAvailability get availability => _availability;

  /// The slots free on the chosen day. Empty until a day is picked, which is
  /// what the strip renders as its "pick a date first" state.
  List<AvailabilitySlot> get slots => _availability.slotsOn(_date);

  /// The tasker's timezone, printed beside the strip so a slot is never
  /// silently read as the customer's local time.
  String get timezone => _availability.timezone;

  /// Where the job happens. Seeded from the app-wide service location and
  /// changeable here for this booking alone — a user whose default is home may
  /// well be booking for their office. Changing it here deliberately does not
  /// overwrite the saved default.
  UserLocation? _location;
  UserLocation? get location => _location;

  String get address => _location?.displayAddress ?? _draft?.address ?? '';

  /// True when this booking is going somewhere other than the saved default,
  /// which the screen calls out so the difference is never a surprise.
  bool _locationOverridden = false;
  bool get locationOverridden => _locationOverridden;

  /// Nothing downstream can be built without a place, a day and a slot, so the
  /// CTA stays disabled until all three are picked.
  bool get canContinue =>
      _location != null && _date != null && (_timeSlot?.isNotEmpty ?? false);

  String get formattedDate =>
      _date == null ? '' : DateFormat('MMMM dd, yyyy').format(_date!);

  /// Same-day work cannot be scheduled for a future date, so the picker's
  /// range tightens with the urgency rather than letting the two contradict.
  DateTime get firstSelectableDate => DateUtils.dateOnly(DateTime.now());

  DateTime get lastSelectableDate {
    final DateTime first = firstSelectableDate;
    if (_urgency != ServiceUrgency.normal) return first;
    // Calendar arithmetic rather than `add(Duration(days: 60))`, which is 60
    // *absolute* days and lands an hour off across a DST change.
    return DateTime(first.year, first.month, first.day + 60);
  }

  /// True when the chosen urgency pins the job to today. The screen reads this
  /// to say so, instead of opening a calendar with every other day greyed out
  /// and no explanation for it.
  bool get isDateFixedToToday => _urgency != ServiceUrgency.normal;

  /// True when the tasker has published nothing at all — a different message
  /// from "nothing free on the day you picked".
  bool get hasNoPublishedSlots =>
      !_loading && _availability.bookableDays.isEmpty;

  /// Whether [day] is one the tasker actually works. The date picker greys out
  /// everything else, so a day with nothing free cannot be chosen and then
  /// leave the user staring at an empty time strip.
  bool isBookableDay(DateTime day) =>
      _availability.slotsOn(day).isNotEmpty;

  Future<void> loadSlots() async {
    try {
      _loading = true;
      notifyListeners();
      _availability = await _taskerApi.availability(tasker.id);
      // Opening on the first day the tasker is actually free saves the user a
      // trip through the calendar in the common case.
      if (_date == null && !isDateFixedToToday) {
        _date = _availability.firstBookableDate;
      }
      // A day carried in from a previous choice may have nothing on it any
      // more, in which case the slot chosen under it is no longer real.
      if (_slot != null && !slots.any((s) => s.id == _slot!.id)) {
        _slot = null;
        _timeSlot = null;
      }
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('${error.statusCode} ${error.displayMessage}',
          name: 'loadSlots | catch | BookingViewModel');
      _availability = TaskerAvailability.empty;
      _showError(
        error.displayMessage.isEmpty
            ? 'Could not load available times'
            : error.displayMessage,
      );
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Pull-to-refresh / retry on the schedule step.
  Future<void> refreshSlots() => loadSlots();

  void setUrgency(ServiceUrgency urgency) {
    if (_urgency == urgency) return;
    _urgency = urgency;
    // Urgency narrows the bookable range, so a date chosen under the old range
    // may now sit outside it. Same-day and emergency snap to today — the only
    // day they can mean — rather than silently blanking the field, which reads
    // as the date picker having broken.
    if (isDateFixedToToday) {
      _date = firstSelectableDate;
    } else if (_date != null && _date!.isAfter(lastSelectableDate)) {
      _date = null;
    }
    // The new day may not carry the slot chosen under the old one.
    if (_slot != null && !slots.any((s) => s.id == _slot!.id)) {
      _slot = null;
      _timeSlot = null;
    }
    notifyListeners();
  }

  /// Points this booking at a different address. Local to the draft — the
  /// saved default is only changed from the Home header.
  void setLocation(UserLocation location) {
    _location = location;
    _locationOverridden = true;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _date = DateUtils.dateOnly(date);
    // Slots belong to a day: 9:00 AM on Tuesday is not 9:00 AM on Wednesday,
    // so changing the day drops the choice rather than carrying it across.
    if (_slot != null && !slots.any((s) => s.id == _slot!.id)) {
      _slot = null;
      _timeSlot = null;
    }
    notifyListeners();
  }

  void setTimeSlot(AvailabilitySlot slot) {
    _slot = slot;
    _timeSlot = slot.label;
    notifyListeners();
  }

  /// True while the quote call behind "Continue to Payment" is in flight, so
  /// the CTA can spin rather than the screen going blank.
  bool _quoting = false;
  bool get quoting => _quoting;

  /// Snapshots everything the user picked, prices it against
  /// `POST /api/bookings/quote`, and only then lets the flow move on.
  ///
  /// Returns null when the form is incomplete or the quote failed, so the
  /// caller can never navigate to a Cost Estimate screen that cannot state a
  /// price. The pricing is the backend's — the client has no idea what
  /// commission tier this tasker is on or what tax the market charges.
  Future<BookingDraft?> continueToPayment() async {
    if (_quoting) return null;
    if (_location == null) {
      _showError('Choose where you need the tasker first');
      return null;
    }
    if (!canContinue) {
      _showError('Pick a date and a time slot first');
      return null;
    }

    // Photos still going up are waited for here — the button spins — rather
    // than sent without, which would leave the tasker a request missing the
    // very photos the customer took the trouble to add.
    if (_photoUploads.isNotEmpty) {
      _quoting = true;
      notifyListeners();
      await Future.wait(_photoUploads.values.toList());
      _quoting = false;
      notifyListeners();
    }
    if (_taskPhotos.any((photo) => photo.failed)) {
      _showError('A photo did not upload — tap it to retry, or remove it');
      return null;
    }

    final AvailabilitySlot? slot = _slot;
    final BookingDraft draft = BookingDraft(
      tasker: tasker,
      serviceName: serviceName,
      urgency: _urgency,
      date: _date!,
      timeSlot: _timeSlot!,
      address: address,
      notes: notesController.text.trim(),
      photos: [
        for (final TaskPhoto photo in _taskPhotos)
          if (photo.uploaded != null) photo.uploaded!,
      ],
      slotId: slot?.id ?? '',
      startTime: slot?.startTime ?? '',
      endTime: slot?.endTime ?? '',
      serviceSlug: _serviceSlug,
    );

    try {
      _quoting = true;
      notifyListeners();
      _quote = await _bookingApi.quote(_quoteRequestFor(draft));
      _estimate = CostEstimate.fromQuote(_quote!);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('${error.statusCode} ${error.displayMessage}',
          name: 'continueToPayment | catch | BookingViewModel');
      _showError(
        error.displayMessage.isEmpty
            ? 'We could not price this booking. Please try again.'
            : error.displayMessage,
      );
      return null;
    } finally {
      _quoting = false;
      notifyListeners();
    }

    _draft = draft;
    // Coming back and editing the schedule re-enters payment with a fresh
    // pre-selection rather than a stale one.
    _selectedMethodId = '';
    return draft;
  }

  /// Which trade the quote is priced against: the slug the search ran under,
  /// falling back to the tasker's own primary service.
  String get _serviceSlug {
    if (tasker.serviceSlug.isNotEmpty) return tasker.serviceSlug;
    return tasker.primaryService?.slug ?? '';
  }

  BookingQuoteRequest _quoteRequestFor(BookingDraft draft) =>
      BookingQuoteRequest(
        taskerId: draft.tasker.id,
        // A draft built without a slug — entered directly on this step — still
        // knows its tasker, and the tasker knows their trade.
        serviceSlug:
            draft.serviceSlug.isEmpty ? _serviceSlug : draft.serviceSlug,
        date: draft.apiDate,
        time: draft.apiTime,
        tipAmount: _tipAmount,
        donationAmount: _donationAmount,
      );

  /// Optional extras the quote endpoint accepts. Nothing on screen sets them
  /// yet — they are held here so the re-price below is the only place that has
  /// to change when a tip control lands.
  double _tipAmount = 0;
  double _donationAmount = 0;

  double get tipAmount => _tipAmount;
  double get donationAmount => _donationAmount;

  /// Re-prices the booking already in [draft], e.g. after a tip is added or
  /// after a failed quote is retried from the estimate screen.
  Future<void> refreshQuote({double? tip, double? donation}) async {
    final BookingDraft? draft = _draft;
    if (draft == null) return;
    _tipAmount = tip ?? _tipAmount;
    _donationAmount = donation ?? _donationAmount;
    try {
      _quoting = true;
      notifyListeners();
      _quote = await _bookingApi.quote(_quoteRequestFor(draft));
      _estimate = CostEstimate.fromQuote(_quote!);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('${error.statusCode} ${error.displayMessage}',
          name: 'refreshQuote | catch | BookingViewModel');
      // The screen keeps whatever estimate it already had — a stale price the
      // user can see beats an empty breakdown — and says the retry failed.
      _showError(
        error.displayMessage.isEmpty
            ? 'Could not refresh the price'
            : error.displayMessage,
      );
    } finally {
      _quoting = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Step two: the booking summary, the derived cost breakdown, the payment
  // picker and the confirm-and-pay call. Only reachable once
  // [continueToPayment] has produced a draft.

  BookingDraft? _draft;

  /// Non-null from the moment the user continues past the schedule step.
  BookingDraft get draft => _draft!;

  CostEstimate? _estimate;

  /// Every money figure comes off this one object, so the lines and the total
  /// can never drift apart.
  CostEstimate get estimate => _estimate!;

  BookingQuote? _quote;

  /// The backend's pricing, once it has answered. Null only where the quote
  /// call failed and the local fallback is standing in — which
  /// [CostEstimate.fromQuote] flags as `fromQuote`, and the screen says.
  BookingQuote? get quote => _quote;

  /// The offline fallback: the arithmetic this app used before the quote
  /// endpoint existed. Only reached by [BookingViewModel.forDraft], which is
  /// entered with a finished draft and no quote yet.
  static CostEstimate _estimateFor(BookingDraft draft) => CostEstimate.derived(
    hourlyRate: draft.effectiveHourlyRate,
    hours: draft.estimatedHours,
    currency: draft.tasker.currency,
  );

  bool _paymentLoading = true;
  bool get paymentLoading => _paymentLoading;

  /// Separate from [paymentLoading] so the page stays visible while the
  /// request is in flight and only the CTA shows a spinner.
  bool _sending = false;
  bool get sending => _sending;

  double _walletBalance = 0;
  double get walletBalance => _walletBalance;

  List<PaymentMethod> _methods = const [];
  List<PaymentMethod> get methods => _methods;

  String _selectedMethodId = '';
  String get selectedMethodId => _selectedMethodId;

  bool get canSend => _selectedMethodId.isNotEmpty && !_sending;

  /// The customer's saved cards, from `GET /api/payments/methods`. Empty for
  /// an account that has not added one, which is the state the design shows.
  List<SavedPaymentMethod> _savedMethods = const [];
  List<SavedPaymentMethod> get savedMethods => _savedMethods;

  /// The estimate screen's entry point: fetch the saved cards and, when this
  /// model was entered directly with a draft, price it.
  Future<void> loadPayment() async {
    _paymentLoading = true;
    notifyListeners();

    // The wallet is the app's own money and has no endpoint of its own yet, so
    // the balance still comes from `WalletViewModel` — the same number the
    // Wallet tab shows, which is the point of sharing it.
    _walletBalance = _wallet?.balance ?? await _fetchWalletBalance();

    try {
      _savedMethods = await _paymentsApi.methods();
      _methods = _buildMethods();
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('${error.statusCode} ${error.displayMessage}',
          name: 'loadPayment | catch | BookingViewModel');
      // A failed card list is not a dead end: the wallet is still a way to
      // pay, so the picker falls back to it rather than offering nothing.
      _savedMethods = const [];
      _methods = _wallet?.paymentOptions ?? _buildMethods();
      _showError(
        error.displayMessage.isEmpty
            ? 'Could not load your payment methods'
            : error.displayMessage,
      );
    }

    _selectedMethodId = _defaultMethodId();
    _paymentLoading = false;
    notifyListeners();

    // Entered straight on this step with a draft but no quote — price it now,
    // so even a deep link shows the backend's figures rather than the local
    // fallback.
    if (_quote == null && _draft != null) await refreshQuote();
  }

  /// Pre-selects the method the user nominated, so the common path is one tap
  /// on the CTA. Falls back to the first method that can actually be paid with.
  String _defaultMethodId() {
    for (final SavedPaymentMethod method in _savedMethods) {
      if (method.isDefault) return method.id;
    }
    for (final PaymentMethod method in _methods) {
      if (method.enabled) return method.id;
    }
    return '';
  }

  void selectMethod(PaymentMethod method) {
    if (!method.enabled || _selectedMethodId == method.id) return;
    _selectedMethodId = method.id;
    notifyListeners();
  }

  /// `POST /api/bookings` — sends the request to the tasker.
  ///
  /// **Nothing is charged here.** The endpoint reserves the tasker's slot and
  /// records which method will settle it; the money moves only after the work
  /// is done and approved. So the wallet is not debited, and a short balance
  /// is a warning rather than a wall — there is time to top up before the job
  /// is finished, and blocking the request over it would be wrong.
  ///
  /// What comes back is a booking at `pending`. The tasker accepts it with
  /// their own `POST /api/bookings/:id/confirm`, which is the step this app
  /// waits on rather than performs.
  ///
  /// Returns null on failure, so the caller stays put instead of pushing a
  /// request-sent screen for a request that was not sent.
  Future<BookingConfirmation?> sendRequest() async {
    if (!canSend) return null;
    if (_selectedMethodId == 'wallet' && _walletBalance < estimate.total) {
      _showError(
        'Your wallet is short of the estimate — top it up before the job is '
        'finished',
      );
    }
    try {
      _sending = true;
      notifyListeners();

      final BookingConfirmation booking = await _bookingApi.create(
        BookingRequest.fromDraft(
          draft,
          serviceSlug: _serviceSlug,
          paymentSource: _paymentSource,
          // The variant the quote priced, not one the client chose — booking a
          // different option than the one quoted would change the price.
          serviceOptionId: _quote?.serviceOption.id ?? '',
          stripePaymentMethodId: _stripePaymentMethodId,
          location: _location,
          tipAmount: _tipAmount,
          donationAmount: _donationAmount,
        ),
        draft: draft,
        fallbackTotal: estimate.total,
      );

      // The tasker gets the details in the chat too — the first thing in the
      // thread, so the conversation starts from what was asked for.
      final bool sentToChat = await _sendSummaryToChat(booking);
      _showSuccess('Request sent to ${tasker.name.split(' ').first}');
      return booking.copyWith(detailsSentToChat: sentToChat);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('${error.statusCode} ${error.displayMessage}',
          name: 'sendRequest | catch | BookingViewModel');
      _showError(
        error.displayMessage.isEmpty
            ? 'Could not send your request'
            : error.displayMessage,
      );
      return null;
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  /// Posts the request's summary into the booking's chat: the job, when,
  /// where, the estimate, how it is paid, the task description — and the
  /// photos, uploaded again into the chat's own folder, which the message
  /// endpoint insists on.
  ///
  /// Never fails the booking: the request already exists by the time this
  /// runs. Returns whether the message went, so the confirmation screen only
  /// says it did when it did. Bounded, so a slow chat cannot keep the "Send
  /// Request" button spinning.
  Future<bool> _sendSummaryToChat(BookingConfirmation booking) async {
    if (booking.bookingId.isEmpty || booking.draft.tasker.id.isEmpty) {
      return false;
    }
    try {
      await _postSummary(booking).timeout(const Duration(seconds: 20));
      return true;
    } catch (e) {
      log(e.toString(), name: '_sendSummaryToChat | catch | BookingViewModel');
      return false;
    }
  }

  Future<void> _postSummary(BookingConfirmation booking) async {
    final List<PickedPhoto> photos = [
      for (final TaskPhoto photo in _taskPhotos)
        if (photo.isReady) photo.photo,
    ];
    List<Map<String, dynamic>> attachments = const [];
    if (photos.isNotEmpty) {
      try {
        final List<UploadedFile> files = await Future.wait([
          for (final PickedPhoto photo in photos)
            _uploads.uploadSingle(
              bytes: photo.bytes,
              filename: photo.filename,
              mimeType: photo.mimeType,
              folder: UploadFolder.conversationAttachments,
            ),
        ]);
        attachments = [
          for (final UploadedFile file in files) file.toConversationAttachment(),
        ];
      } catch (e) {
        // The words matter more than the pictures, which are on the booking
        // request either way: the details go without them.
        log(e.toString(), name: '_postSummary | photos | BookingViewModel');
      }
    }

    // Chat is kept per customer–tasker pair, so the summary goes to the
    // thread with this tasker — created by this message if they have never
    // spoken.
    await _conversations.sendToUser(
      booking.draft.tasker.id,
      clientMessageId: BookingSummaryMessage.clientMessageIdFor(
        booking.bookingId,
      ),
      body: BookingSummaryMessage.build(
        draft: booking.draft,
        reference: booking.taskId,
        estimate: _estimate == null
            ? ''
            : _estimate!.currency.formatExact(_estimate!.total),
        payment: _selectedMethodLabel,
        photosAttached: attachments.isNotEmpty,
        photosOnRequest: attachments.isEmpty ? booking.draft.photos.length : 0,
      ),
      attachments: attachments,
    );
  }

  /// "Latache Wallet", "Visa •••• 4242" — the chosen row as the list shows it.
  String get _selectedMethodLabel {
    for (final PaymentMethod method in _methods) {
      if (method.id == _selectedMethodId) return method.label;
    }
    return '';
  }

  /// How the chosen row maps onto the endpoint's `paymentSource`. Every saved
  /// card is Stripe's; the wallet is the app's own balance.
  PaymentSource get _paymentSource => switch (_selectedMethodId) {
    'wallet' => PaymentSource.wallet,
    'cash' => PaymentSource.cash,
    _ => PaymentSource.stripe,
  };

  /// The card to charge when the work is approved.
  ///
  /// A saved method's own id is already a Stripe `pm_…`, so the selected row
  /// *is* the payment method id — except for the two sentinel rows, which name
  /// no card.
  String get _stripePaymentMethodId =>
      _paymentSource == PaymentSource.stripe ? _selectedMethodId : '';

  /// Re-reads the booking so the screen can say whether the tasker has
  /// accepted. Silent on failure: a poll that could not reach the server is
  /// not worth a red toast over a screen that is already showing the truth it
  /// last knew.
  Future<BookingStatus?> refreshStatus(String bookingId) async {
    if (bookingId.isEmpty) return null;
    try {
      return await _bookingApi.status(bookingId);
    } catch (e) {
      log(ApiError.from(e).displayMessage,
          name: 'refreshStatus | catch | BookingViewModel');
      return null;
    }
  }

  /// `POST /api/bookings/:id/cancel` — withdraws a request the tasker has not
  /// accepted, or calls off one they have.
  Future<bool> cancelBooking(String bookingId, {required String reason}) async {
    try {
      _sending = true;
      notifyListeners();
      await _bookingApi.cancel(bookingId, reason: reason);
      _showSuccess('Request withdrawn');
      return true;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('${error.statusCode} ${error.displayMessage}',
          name: 'cancelBooking | catch | BookingViewModel');
      _showError(
        error.displayMessage.isEmpty
            ? 'Could not withdraw the request'
            : error.displayMessage,
      );
      return false;
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  /// The picker: the Latache Wallet, then every card the payments endpoint
  /// returned, then the "add a card" row that exists to be tapped when nothing
  /// above fits.
  List<PaymentMethod> _buildMethods() => [
    PaymentMethod(
      id: 'wallet',
      label: 'Latache Wallet',
      subtitle: 'Balance: ${_money(_walletBalance)}',
      icon: Icons.account_balance_wallet_outlined,
    ),
    for (final SavedPaymentMethod method in _savedMethods)
      method.toPaymentMethod(),
    // Always last, and disabled: the card form lives on the Wallet tab, and
    // this row is here so the user can see the option exists.
    const PaymentMethod(
      id: 'add_card',
      label: 'Credit/Debit Card',
      subtitle: 'Add new card',
      icon: Icons.credit_card_rounded,
      enabled: false,
    ),
  ];

  /// Wallet money is printed in the booking's own currency, so the balance and
  /// the total on the same screen are quoted in the same units.
  String _money(double amount) =>
      (_estimate?.currency ?? tasker.currency).formatExact(amount);

  Future<double> _fetchWalletBalance() async => 1245.50;

  @override
  void dispose() {
    _disposed = true;
    notesController.dispose();
    super.dispose();
  }
}
