import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';
import 'dart:typed_data';

import 'package:dio/dio.dart' show Dio, Options, Response, ResponseType;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/saved_booking_draft.dart';
import 'package:latache/core/booking_draft_store.dart';
import 'package:latache/Home/model/booking_quote.dart';
import 'package:latache/Home/model/booking_quote_request.dart';
import 'package:latache/Home/model/booking_request.dart';
import 'package:latache/Home/model/booking_summary_message.dart';
import 'package:latache/Home/model/cost_estimate.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/task_photo.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/conversations_service.dart';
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
    TaskerApiService? taskerApi,
    BookingApiService? bookingApi,
    UploadsService? uploads,
    ConversationsService? conversations,
    SavedBookingDraft? resume,
    BookingDraftStore? drafts,
    Future<Uint8List> Function(String url)? downloadPhoto,
  }) : _location = initialLocation,
       _taskerApi = taskerApi ?? TaskerApiService(FlutterDio()),
       _bookingApi = bookingApi ?? BookingApiService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio()),
       _conversations = conversations ?? ConversationsService(FlutterDio()),
       _drafts = drafts ?? BookingDraftStore.shared,
       _downloadPhoto = downloadPhoto ?? _download {
    venueController.text = initialLocation?.displayAddress ?? '';
    if (resume != null) _restore(resume);
    notesController.addListener(_markChanged);
    venueController.addListener(_venueTyped);
    suiteController.addListener(_markChanged);
  }

  /// Direct entry on the estimate step with a finished draft — used by tests
  /// and any future deep link into payment.
  BookingViewModel.forDraft(
    BookingDraft draft, {
    TaskerApiService? taskerApi,
    BookingApiService? bookingApi,
    UploadsService? uploads,
    ConversationsService? conversations,
  }) : tasker = draft.tasker,
       serviceName = draft.serviceName,
       _location = null,
       _taskerApi = taskerApi ?? TaskerApiService(FlutterDio()),
       _bookingApi = bookingApi ?? BookingApiService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio()),
       _conversations = conversations ?? ConversationsService(FlutterDio()),
       _drafts = null,
       _downloadPhoto = _download {
    _date = draft.date;
    _timeSlot = draft.timeSlot;
    notesController.text = draft.notes;
    venueController.text = draft.address;
    suiteController.text = draft.apartmentSuite;
    _draft = draft;
    // No price yet, and none is invented: the estimate screen asks the quote
    // endpoint on open and shows the backend's figures when they arrive.
  }

  final Tasker tasker;

  /// What the user is booking, carried through to the estimate and receipt.
  final String serviceName;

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

  /// Puts the job's photos on Cloudinary; the booking then carries references
  /// to them, never the files.
  final UploadsService _uploads;

  /// Posts the request's summary into the booking's chat once it is made.
  final ConversationsService _conversations;

  final TextEditingController notesController = TextEditingController();

  /// Where the job is, in words: starts as the service location's address and
  /// is the customer's to correct. It is what the tasker is sent as
  /// `bookingDetails.venueAddress`.
  final TextEditingController venueController = TextEditingController();

  /// "Apt 4B, floor 2": optional, `bookingDetails.apartmentSuite`.
  final TextEditingController suiteController = TextEditingController();

  /// Set once the customer has typed in the venue, so a later change of
  /// location does not write over their words.
  bool _venueEdited = false;

  /// Guards the listener while the venue is being filled in by the app.
  bool _fillingVenue = false;

  void _venueTyped() {
    if (!_fillingVenue) _venueEdited = true;
    _markChanged();
  }

  void _fillVenue(String text) {
    _fillingVenue = true;
    venueController.text = text;
    _fillingVenue = false;
  }

  /// A venue address is required by the booking endpoint.
  bool get hasVenue => venueController.text.trim().isNotEmpty;

  // ---------------------------------------------------------------------------
  // The unfinished-booking draft. The backend has no draft endpoint, so a
  // booking left before sending is kept on the device and offered back on
  // Home. Null on the estimate-only entry, which has nothing to save.

  final BookingDraftStore? _drafts;

  /// Fetches a resumed draft's photo back from its upload, so it is shown
  /// and sent exactly like one just picked.
  final Future<Uint8List> Function(String url) _downloadPhoto;

  static Future<Uint8List> _download(String url) async {
    final Response<List<int>> response = await Dio().get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  /// Downloads of a resumed draft's photos, which "Continue" waits on like
  /// an upload.
  final List<Future<void>> _photoRestores = [];

  /// Set once the customer chooses anything. Opening a booking and backing
  /// straight out leaves nothing worth offering back.
  bool _changed = false;

  /// Set once the request is sent; a sent booking is no longer a draft.
  bool _sent = false;

  /// The slot a resumed draft had chosen, picked again once the tasker's
  /// calendar has loaded and only if it is still offered.
  String _resumeSlotId = '';

  void _markChanged() => _changed = true;

  /// Puts a saved draft back. The day only if it is still to come, and the
  /// time only once the calendar confirms it ([loadSlots]).
  void _restore(SavedBookingDraft draft) {
    final DateTime? day = draft.upcomingDate;
    _date = day;
    notesController.text = draft.notes;
    if (draft.venue.isNotEmpty) {
      _fillVenue(draft.venue);
      _venueEdited = true;
    }
    suiteController.text = draft.suite;
    for (final UploadedFile file in draft.photos.take(maxTaskPhotos)) {
      _photoRestores.add(_restorePhoto(file));
    }
    if (day != null) {
      _resumeSlotId = draft.slotId;
      if (draft.customStart.isNotEmpty) _restoreCustomTime(day, draft);
    }
    _changed = true;
  }

  /// Puts one of a draft's photos back, already uploaded. One that cannot
  /// be fetched is left out, and goes with the draft it no longer belongs to.
  Future<void> _restorePhoto(UploadedFile file) async {
    try {
      final Uint8List bytes = await _downloadPhoto(file.secureUrl);
      if (_disposed || bytes.isEmpty || taskPhotoSlotsLeft <= 0) {
        _unrestoredPhotos.add(file);
        return;
      }
      _taskPhotos = [
        ..._taskPhotos,
        TaskPhoto(
          id: _nextPhotoId++,
          photo: PickedPhoto(
            bytes: bytes,
            filename: file.originalFileName.isEmpty
                ? 'photo.jpg'
                : file.originalFileName,
            mimeType: file.mimeType.isEmpty ? 'image/jpeg' : file.mimeType,
          ),
          uploaded: file,
        ),
      ];
      notifyListeners();
    } catch (e) {
      log('draft photo not restored: $e', name: 'BookingViewModel');
      _unrestoredPhotos.add(file);
    }
  }

  /// A draft's photos that could not be put back this time — the download
  /// failed, or the customer left first. They stay in the draft rather than
  /// being deleted as though the customer had taken them out.
  final List<UploadedFile> _unrestoredPhotos = [];

  void _restoreCustomTime(DateTime day, SavedBookingDraft draft) {
    final List<String> parts = draft.customStart.split(':');
    final int? hour = parts.isEmpty ? null : int.tryParse(parts.first);
    final int? minute = parts.length < 2 ? null : int.tryParse(parts[1]);
    if (hour == null || minute == null) return;
    final DateTime at = DateTime(day.year, day.month, day.day, hour, minute);
    if (!at.isAfter(DateTime.now())) return;
    _customStart = draft.customStart;
    _timeSlot = draft.timeLabel;
  }

  /// What is kept if the customer leaves now.
  SavedBookingDraft _snapshot(String notes) => SavedBookingDraft(
    venue: venueController.text.trim(),
    suite: suiteController.text.trim(),
    tasker: tasker,
    serviceName: serviceName,
    savedAt: DateTime.now(),
    date: _date,
    slotId: _slot?.id ?? '',
    timeLabel: _timeSlot ?? '',
    customStart: _customStart ?? '',
    notes: notes,
    // Only photos that finished uploading: one still on its way has nothing
    // to point at yet.
    photos: [
      for (final TaskPhoto photo in _taskPhotos)
        if (photo.uploaded != null) photo.uploaded!,
      ..._unrestoredPhotos,
    ],
  );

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
    _changed = true;
    final int room = taskPhotoSlotsLeft;
    if (photos.length > room) {
      _showError(appText.uiUpToPhotosPerRequest(maxTaskPhotos));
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
      // Removed while it was on its way.
      if (_taskPhoto(photo.id) == null) return;
      final TaskPhoto done = photo.copyWith(uploaded: file);
      // The screen has gone: nothing to redraw, but the draft being saved
      // on the way out still wants this photo.
      if (_disposed) {
        _taskPhotos = [for (final p in _taskPhotos) p.id == done.id ? done : p];
        return;
      }
      _putTaskPhoto(done);
    } catch (e) {
      if (_disposed || _taskPhoto(photo.id) == null) return;
      _putTaskPhoto(photo.copyWith(failed: true));
      final ApiError error = ApiError.from(e);
      _showError(
        error.displayMessage.isEmpty
            ? appText.errPhotoNotUploaded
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

  /// Lets a later step show errors on its own screen without re-running the
  /// loading that [initSchedule] and [initPayment] start.
  void attach(BookingView view) => _attach(view);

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

  /// Estimate screen entry: attach and make sure the job is priced.
  void initPayment({required BookingView view}) {
    _attach(view);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadEstimate());
  }

  // ---------------------------------------------------------------------------
  // Step one: the date field, the time strip and the notes box, plus
  // the validation that gates "Continue to Payment".

  bool _loading = true;
  bool get loading => _loading;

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

  /// The days the tasker has published time on, from today on: the row of dates
  /// the customer chooses from.
  List<AvailabilityDay> get availableDays {
    final DateTime today = firstSelectableDate;
    return [
      for (final AvailabilityDay day in _availability.bookableDays)
        if (day.dateTime != null && !DateUtils.dateOnly(day.dateTime!).isBefore(today)) day,
    ];
  }

  /// The tasker's timezone, printed beside the strip so a slot is never
  /// silently read as the customer's local time.
  String get timezone => _availability.timezone;

  /// Where the job happens. Seeded from the app-wide service location and
  /// changeable here for this booking alone — a user whose default is home may
  /// well be booking for their office. Changing it here deliberately does not
  /// overwrite the saved default.
  UserLocation? _location;
  UserLocation? get location => _location;

  /// The venue the customer confirmed, else the service location's address.
  String get address => venueController.text.trim().isNotEmpty
      ? venueController.text.trim()
      : (_location?.displayAddress ?? _draft?.address ?? '');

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

  DateTime get firstSelectableDate => DateUtils.dateOnly(DateTime.now());

  DateTime get lastSelectableDate {
    final DateTime first = firstSelectableDate;
    // Calendar arithmetic rather than `add(Duration(days: 60))`, which is 60
    // *absolute* days and lands an hour off across a DST change.
    return DateTime(first.year, first.month, first.day + 60);
  }

  /// True when the tasker has published nothing at all — a different message
  /// from "nothing free on the day you picked".
  bool get hasNoPublishedSlots =>
      !_loading && _availability.bookableDays.isEmpty;

  /// Whether [day] is one the tasker actually works. The date picker greys out
  /// everything else, so a day with nothing free cannot be chosen and then
  /// leave the user staring at an empty time strip.
  bool isBookableDay(DateTime day) => _availability.slotsOn(day).isNotEmpty;

  /// The first day on or after [from] that the tasker has time on, or null when
  /// there is none: where the calendar of published days opens.
  DateTime? nearestBookableDay(DateTime from) {
    final DateTime start = DateUtils.dateOnly(from);
    DateTime? best;
    for (final AvailabilityDay day in availableDays) {
      final DateTime? date = day.dateTime == null ? null : DateUtils.dateOnly(day.dateTime!);
      if (date == null || date.isBefore(start)) continue;
      if (best == null || date.isBefore(best)) best = date;
    }
    return best;
  }

  Future<void> loadSlots() async {
    try {
      _loading = true;
      notifyListeners();
      _availability = await _taskerApi.availability(tasker.id);
      // Opening on the first day the tasker is actually free saves the user a
      // trip through the calendar in the common case.
      if (_date == null) {
        _date = _availability.firstBookableDate;
      }
      // A resumed draft's time, if the tasker still offers it that day.
      if (_resumeSlotId.isNotEmpty) {
        for (final AvailabilitySlot s in slots) {
          if (s.id == _resumeSlotId) {
            _slot = s;
            _timeSlot = s.label;
          }
        }
        _resumeSlotId = '';
      }
      // A day carried in from a previous choice may have nothing on it any
      // more, in which case the slot chosen under it is no longer real.
      if (_slot != null && !slots.any((s) => s.id == _slot!.id)) {
        _slot = null;
        _timeSlot = null;
      }
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        '${error.statusCode} ${error.displayMessage}',
        name: 'loadSlots | catch | BookingViewModel',
      );
      _availability = TaskerAvailability.empty;
      _showError(
        error.displayMessage.isEmpty
            ? appText.errCouldNotLoadTimes
            : error.displayMessage,
      );
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Pull-to-refresh / retry on the schedule step.
  Future<void> refreshSlots() => loadSlots();

  /// Points this booking at a different address. Local to the draft — the
  /// saved default is only changed from the Home header.
  void setLocation(UserLocation location) {
    _location = location;
    // The venue follows the place unless the customer has put their own words
    // there.
    if (!_venueEdited) _fillVenue(location.displayAddress);
    _locationOverridden = true;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _changed = true;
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
    _changed = true;
    _slot = slot;
    _customStart = null;
    _timeSlot = slot.label;
    notifyListeners();
  }

  /// A time the customer asked for that is not on the tasker's calendar, as
  /// 24-hour "HH:mm". The backend books any time, flags it as a custom-time
  /// request, and the tasker accepts or declines it like any pending booking.
  String? _customStart;

  bool get isCustomTime => _customStart != null;

  /// Asks for [time] on the chosen day instead of one of the listed slots.
  /// Returns false, with a message, for a time that has already gone today.
  bool setCustomTime(TimeOfDay time) {
    final DateTime? day = _date;
    if (day != null) {
      final DateTime at = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      );
      if (!at.isAfter(DateTime.now())) {
        _showError(appText.errPickFutureTime);
        return false;
      }
    }
    _changed = true;
    _slot = null;
    _customStart =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    // The caption the draft and the receipt print, in the same "10:00 AM" form
    // a listed slot uses.
    _timeSlot = DateFormat('h:mm a')
        .format(DateTime(2000, 1, 1, time.hour, time.minute));
    notifyListeners();
    return true;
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
      _showError(appText.errChooseLocationFirst);
      return null;
    }
    if (!canContinue) {
      _showError(appText.errPickDateTimeFirst);
      return null;
    }
    if (!hasVenue) {
      _showError(appText.errEnterVenueAddress);
      return null;
    }

    // Photos still going up are waited for here — the button spins — rather
    // than sent without, which would leave the tasker a request missing the
    // very photos the customer took the trouble to add.
    if (_photoRestores.isNotEmpty) {
      await Future.wait(_photoRestores);
      _photoRestores.clear();
    }
    if (_photoUploads.isNotEmpty) {
      _quoting = true;
      notifyListeners();
      await Future.wait(_photoUploads.values.toList());
      _quoting = false;
      notifyListeners();
    }
    if (_taskPhotos.any((photo) => photo.failed)) {
      _showError(appText.errPhotoDidNotUploadRetry);
      return null;
    }

    final AvailabilitySlot? slot = _slot;
    final BookingDraft draft = BookingDraft(
      tasker: tasker,
      serviceName: serviceName,
      date: _date!,
      timeSlot: _timeSlot!,
      address: address,
      notes: notesController.text.trim(),
      apartmentSuite: suiteController.text.trim(),
      photos: [
        for (final TaskPhoto photo in _taskPhotos)
          if (photo.uploaded != null) photo.uploaded!,
      ],
      slotId: slot?.id ?? '',
      // A requested time has no slot, so the quote is priced on its start
      // alone and the backend works out how long the booking runs.
      startTime: slot?.startTime ?? _customStart ?? '',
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
      log(
        '${error.statusCode} ${error.displayMessage}',
        name: 'continueToPayment | catch | BookingViewModel',
      );
      _showError(
        error.displayMessage.isEmpty
            ? appText.errCouldNotPrice
            : error.displayMessage,
      );
      return null;
    } finally {
      _quoting = false;
      notifyListeners();
    }

    _draft = draft;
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
        serviceSlug: draft.serviceSlug.isEmpty
            ? _serviceSlug
            : draft.serviceSlug,
        date: draft.apiDate,
        time: draft.apiTime,
        donationAmount: _donationAmount,
      );

  /// An optional extra the quote endpoint accepts. Nothing on screen sets it
  /// yet.
  double _donationAmount = 0;

  double get donationAmount => _donationAmount;

  /// Re-prices the booking already in [draft], e.g. after a failed quote is
  /// retried from the estimate screen.
  Future<void> refreshQuote({double? donation}) async {
    final BookingDraft? draft = _draft;
    if (draft == null) return;
    _donationAmount = donation ?? _donationAmount;
    try {
      _quoting = true;
      notifyListeners();
      _quote = await _bookingApi.quote(_quoteRequestFor(draft));
      _estimate = CostEstimate.fromQuote(_quote!);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        '${error.statusCode} ${error.displayMessage}',
        name: 'refreshQuote | catch | BookingViewModel',
      );
      // The screen keeps the last price the backend quoted, if there was one,
      // and says the retry failed. With none, it says so and offers a retry —
      // it does not stand a made-up figure in its place.
      _showError(
        error.displayMessage.isEmpty
            ? appText.errCouldNotRefreshPrice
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
  /// can never drift apart. Null until the backend has quoted a price — the
  /// app never works one out for itself.
  CostEstimate? get estimate => _estimate;

  /// Whether there is a price to show and to ask the customer to agree to.
  bool get hasEstimate => _estimate != null;

  BookingQuote? _quote;

  /// The backend's pricing, once it has answered.
  BookingQuote? get quote => _quote;

  /// Only the CTA shows a spinner while the request is in flight; the page
  /// stays as it was.
  bool _sending = false;
  bool get sending => _sending;

  /// A request is only sent with a price the backend quoted.
  bool get canSend => !_sending && _estimate != null;

  /// Entered straight on this step with a draft but no quote — price it now,
  /// so even a deep link shows the backend's figures rather than the local
  /// fallback.
  Future<void> loadEstimate() async {
    if (_quote == null && _draft != null) await refreshQuote();
  }

  /// `POST /api/bookings` — sends the request to the tasker.
  ///
  /// **No payment is chosen or taken here.** The endpoint reserves the
  /// tasker's slot; once the tasker accepts, the customer picks card, wallet
  /// or cash on the task's screen and pays (or confirms cash) there.
  ///
  /// What comes back is a booking at `pending`. The tasker accepts it with
  /// their own `POST /api/bookings/:id/confirm`, which is the step this app
  /// waits on rather than performs.
  ///
  /// Returns null on failure, so the caller stays put instead of pushing a
  /// request-sent screen for a request that was not sent.
  Future<BookingConfirmation?> sendRequest() async {
    if (!canSend) return null;
    try {
      _sending = true;
      notifyListeners();

      final BookingConfirmation booking = await _bookingApi.create(
        BookingRequest.fromDraft(
          draft,
          serviceSlug: _serviceSlug,
          // The variant the quote priced, not one the client chose — booking a
          // different option than the one quoted would change the price.
          serviceOptionId: _quote?.serviceOption.id ?? '',
          location: _location,
          donationAmount: _donationAmount,
        ),
        draft: draft,
        fallbackTotal: _estimate?.total ?? 0,
      );

      // The tasker gets the details in the chat too — the first thing in the
      // thread, so the conversation starts from what was asked for.
      // Sent, so no longer a draft to come back to.
      _sent = true;
      _drafts?.clear(keepPhotos: true);
      final bool sentToChat = await _sendSummaryToChat(booking);
      // No "request sent" toast: the Request Sent screen that opens next says
      // it. Only a failure is announced, from the catch below.
      return booking.copyWith(detailsSentToChat: sentToChat);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        '${error.statusCode} ${error.displayMessage}',
        name: 'sendRequest | catch | BookingViewModel',
      );
      _showError(
        error.displayMessage.isEmpty
            ? appText.errCouldNotSendRequest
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
          for (final UploadedFile file in files)
            file.toConversationAttachment(),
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
        photosAttached: attachments.isNotEmpty,
        photosOnRequest: attachments.isEmpty ? booking.draft.photos.length : 0,
      ),
      attachments: attachments,
    );
  }

  /// Re-reads the booking so the screen can say whether the tasker has
  /// accepted. Silent on failure: a poll that could not reach the server is
  /// not worth a red toast over a screen that is already showing the truth it
  /// last knew.
  Future<BookingStatus?> refreshStatus(String bookingId) async {
    if (bookingId.isEmpty) return null;
    try {
      return await _bookingApi.status(bookingId);
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: 'refreshStatus | catch | BookingViewModel',
      );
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
      _showSuccess(appText.uiRequestWithdrawnToast);
      return true;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        '${error.statusCode} ${error.displayMessage}',
        name: 'cancelBooking | catch | BookingViewModel',
      );
      _showError(
        error.displayMessage.isEmpty
            ? appText.uiCouldNotWithdrawRequest
            : error.displayMessage,
      );
      return false;
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    // Left before sending, having chosen something: keep it to come back to,
    // once any photo still uploading has landed, so it is kept too.
    final BookingDraftStore? drafts = _drafts;
    if (!_sent && _changed && drafts != null) {
      final String notes = notesController.text.trim();
      final List<Future<void>> pending = [
        ..._photoUploads.values,
        ..._photoRestores,
      ];
      if (pending.isEmpty) {
        drafts.save(_snapshot(notes));
      } else {
        Future.wait(pending).whenComplete(() => drafts.save(_snapshot(notes)));
      }
    }
    notesController.removeListener(_markChanged);
    notesController.dispose();
    venueController.removeListener(_venueTyped);
    venueController.dispose();
    suiteController.removeListener(_markChanged);
    suiteController.dispose();
    super.dispose();
  }
}
