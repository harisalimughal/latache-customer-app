import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/cost_estimate.dart';
import 'package:latache/Home/model/payment_method.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';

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
  }) : _location = initialLocation,
       _wallet = wallet;

  /// Direct entry on the estimate step with a finished draft — used by tests
  /// and any future deep link into payment.
  BookingViewModel.forDraft(BookingDraft draft, {WalletViewModel? wallet})
    : tasker = draft.tasker,
      serviceName = draft.serviceName,
      _location = null,
      _wallet = wallet {
    _urgency = draft.urgency;
    _date = draft.date;
    _timeSlot = draft.timeSlot;
    notesController.text = draft.notes;
    _draft = draft;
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

  final TextEditingController notesController = TextEditingController();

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

  String? _timeSlot;
  String? get timeSlot => _timeSlot;

  List<String> _slots = const [];
  List<String> get slots => _slots;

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

  Future<void> loadSlots() async {
    try {
      _loading = true;
      notifyListeners();
      _slots = await _fetchSlots();
    } catch (e) {
      log(e.toString(), name: 'loadSlots | catch | BookingViewModel');
      _showError('Could not load available times');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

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
    notifyListeners();
  }

  void setTimeSlot(String slot) {
    _timeSlot = slot;
    notifyListeners();
  }

  /// Snapshots everything the user picked and moves the flow onto the payment
  /// step. Returns null when the form is incomplete so the caller cannot
  /// navigate forward with a half-filled booking.
  BookingDraft? continueToPayment() {
    if (_location == null) {
      _showError('Choose where you need the tasker first');
      return null;
    }
    if (!canContinue) {
      _showError('Pick a date and a time slot first');
      return null;
    }
    final BookingDraft draft = BookingDraft(
      tasker: tasker,
      serviceName: serviceName,
      urgency: _urgency,
      date: _date!,
      timeSlot: _timeSlot!,
      address: address,
      notes: notesController.text.trim(),
    );
    _draft = draft;
    _estimate = _estimateFor(draft);
    // Coming back and editing the schedule re-enters payment with a fresh
    // pre-selection rather than a stale one.
    _selectedMethodId = '';
    return draft;
  }

  Future<List<String>> _fetchSlots() async => const [
    '08:00 AM',
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
  ];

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

  static CostEstimate _estimateFor(BookingDraft draft) => CostEstimate(
    hourlyRate: draft.effectiveHourlyRate,
    hours: draft.estimatedHours,
  );

  bool _paymentLoading = true;
  bool get paymentLoading => _paymentLoading;

  /// Separate from [paymentLoading] so the page stays visible while the
  /// payment call is in flight and only the CTA shows a spinner.
  bool _paying = false;
  bool get paying => _paying;

  double _walletBalance = 0;
  double get walletBalance => _walletBalance;

  List<PaymentMethod> _methods = const [];
  List<PaymentMethod> get methods => _methods;

  String _selectedMethodId = '';
  String get selectedMethodId => _selectedMethodId;

  bool get canPay => _selectedMethodId.isNotEmpty && !_paying;

  Future<void> loadPayment() async {
    try {
      _paymentLoading = true;
      notifyListeners();
      // The wallet is the authority on both the balance and the saved cards,
      // so a card added on the Wallet tab is offered here without this screen
      // knowing anything about how it got there.
      final WalletViewModel? wallet = _wallet;
      _walletBalance = wallet?.balance ?? await _fetchWalletBalance();
      _methods = wallet?.paymentOptions ?? _buildMethods();
      // Pre-select the first method the user can actually pay with, so the
      // common path is one tap on the CTA.
      _selectedMethodId = _methods
          .firstWhere(
            (m) => m.enabled,
            orElse: () => const PaymentMethod(
              id: '',
              label: '',
              subtitle: '',
              icon: Icons.payment,
            ),
          )
          .id;
    } catch (e) {
      log(e.toString(), name: 'loadPayment | catch | BookingViewModel');
      _showError('Could not load your payment methods');
    } finally {
      _paymentLoading = false;
      notifyListeners();
    }
  }

  void selectMethod(PaymentMethod method) {
    if (!method.enabled || _selectedMethodId == method.id) return;
    _selectedMethodId = method.id;
    notifyListeners();
  }

  /// Charges the selected method and returns the receipt. Returns null on
  /// failure so the caller stays put instead of pushing an empty confirmation.
  Future<BookingConfirmation?> confirmAndPay() async {
    if (!canPay) return null;
    final bool payingFromWallet = _selectedMethodId == 'wallet';
    if (payingFromWallet && _walletBalance < estimate.total) {
      _showError('Not enough balance in your Latache Wallet');
      return null;
    }
    try {
      _paying = true;
      notifyListeners();
      final BookingConfirmation confirmation = await _submitBooking();
      // Only now is the money actually moved, so a failed submission never
      // leaves a debit behind in the wallet's ledger.
      if (payingFromWallet) {
        _wallet?.chargeWallet(
          estimate.total,
          description: 'Payment to ${tasker.name.split(' ').first}',
        );
      }
      _showSuccess('Payment held in escrow');
      return confirmation;
    } catch (e) {
      log(e.toString(), name: 'confirmAndPay | catch | BookingViewModel');
      _showError('Payment could not be completed');
      return null;
    } finally {
      _paying = false;
      notifyListeners();
    }
  }

  /// Fallback picker for a booking built without the wallet — a lone wallet
  /// row, so the step still works rather than offering nothing.
  List<PaymentMethod> _buildMethods() => [
    PaymentMethod(
      id: 'wallet',
      label: 'Latache Wallet',
      subtitle: 'Balance: \$${_walletBalance.toStringAsFixed(2)}',
      icon: Icons.account_balance_wallet_outlined,
    ),
    const PaymentMethod(
      id: 'card',
      label: 'Credit/Debit Card',
      subtitle: 'Add new card',
      icon: Icons.credit_card_rounded,
      enabled: false,
    ),
  ];

  Future<double> _fetchWalletBalance() async => 1245.50;

  Future<BookingConfirmation> _submitBooking() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return BookingConfirmation(
      taskId: _generateTaskId(),
      draft: draft,
      totalPaid: estimate.total,
    );
  }

  /// Placeholder reference until the API issues one.
  String _generateTaskId() {
    final int year = draft.date.year;
    final String serial = (DateTime.now().millisecondsSinceEpoch % 10000)
        .toString()
        .padLeft(4, '0');
    return '#TK-$year-$serial';
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }
}
