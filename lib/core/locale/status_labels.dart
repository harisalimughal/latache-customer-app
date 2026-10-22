import 'package:flutter/widgets.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Home/model/tasker_query.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/Wallet/model/wallet_transaction.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/l10n/app_localizations.dart';

/// The words a booking's status is shown in.
///
/// The status itself is the API's vocabulary and stays in the model, untouched
/// and language-neutral — it is what the app branches on. This is only how it
/// is written for the person reading it, which is why it lives out here with
/// the other translations rather than on the enum.
extension LocalizedBookingStatus on BookingStatus {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    BookingStatus.pending => text.bookingStatusPending,
    BookingStatus.awaitingPayment => text.bookingStatusPaymentDue,
    BookingStatus.confirmed ||
    BookingStatus.unknown => text.bookingStatusBooked,
    BookingStatus.enRoute => text.bookingStatusOnTheWay,
    BookingStatus.arrived => text.bookingStatusArrived,
    BookingStatus.inProgress => text.bookingStatusInProgress,
    BookingStatus.awaitingApproval => text.bookingStatusAwaitingApproval,
    BookingStatus.completed => text.bookingStatusCompleted,
    BookingStatus.cancelled => text.bookingStatusCancelled,
    BookingStatus.disputed => text.bookingStatusDisputed,
  };
}

/// The words a booking's urgency is shown in — same split as the status above:
/// the enum stays the app's vocabulary, this is only how it is written out.
extension LocalizedServiceUrgency on ServiceUrgency {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    ServiceUrgency.normal => text.urgencyNormal,
    ServiceUrgency.sameDay => text.urgencySameDay,
    ServiceUrgency.emergency => text.urgencyEmergency,
  };
}

/// The words a notification filter is shown in — same split again.
extension LocalizedNotificationCategory on NotificationCategory {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    NotificationCategory.all => text.notifCategoryAll,
    NotificationCategory.messages => text.navMessages,
    NotificationCategory.tasks => text.navTasks,
    NotificationCategory.payments => text.notifCategoryPayments,
    NotificationCategory.wallet => text.navWallet,
    NotificationCategory.system => text.notifCategorySystem,
  };
}

/// The words a dispute's category is shown in — same split again.
extension LocalizedDisputeCategory on DisputeCategory {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    DisputeCategory.poorQuality => text.disputeCatPoorQuality,
    DisputeCategory.missedAppointment => text.disputeCatMissedAppointment,
    DisputeCategory.overcharged => text.disputeCatOvercharged,
    DisputeCategory.unprofessional => text.disputeCatUnprofessional,
    DisputeCategory.misbehaved => text.disputeCatMisbehaved,
    DisputeCategory.safety => text.disputeCatSafety,
    DisputeCategory.scopeChange => text.disputeCatScopeChange,
    DisputeCategory.payment => text.disputeCatPayment,
    DisputeCategory.other => text.disputeCatOther,
  };
}

/// Where a wallet movement got to, in words.
extension LocalizedTransactionStatus on TransactionStatus {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    TransactionStatus.completed => text.txStatusCompleted,
    TransactionStatus.pending => text.txStatusPending,
    TransactionStatus.failed => text.txStatusFailed,
  };
}

/// What kind of movement a wallet transaction is. [WalletTransaction.kind] is
/// the API's code and stays on the model; this is only how it is read out.
String localizedTransactionKind(AppLocalizations text, WalletTransaction tx) {
  switch (tx.kind.toLowerCase()) {
    case 'wallet_topup' || 'topup' || 'top_up':
      return text.txKindTopUp;
    case 'booking_charge' || 'booking_payment':
      return text.txKindBookingPayment;
    case 'refund' || 'booking_refund':
      return text.txKindRefund;
    case 'withdrawal' || 'wallet_withdrawal':
      return text.txKindWithdrawal;
    case 'tip':
      return text.txKindTip;
    case '':
      return tx.isCredit ? text.txKindMoneyIn : text.txKindMoneyOut;
  }
  // A kind this app has not met is still named, from its own code — which is
  // the server's English and the one thing here no bundle can translate.
  final String words = tx.kind.replaceAll(RegExp('[_-]+'), ' ').trim();
  return words.isEmpty
      ? text.txKindOther
      : words[0].toUpperCase() + words.substring(1);
}

/// What support decided, and where a request stands.
extension LocalizedSupportCategory on SupportCategory {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    SupportCategory.booking => text.supportCatBooking,
    SupportCategory.payment => text.supportCatPayment,
    SupportCategory.account => text.supportCatAccount,
    SupportCategory.profile => text.supportCatProfile,
    SupportCategory.technical => text.supportCatTechnical,
    SupportCategory.other => text.supportCatOther,
  };
}

extension LocalizedSupportStatus on SupportStatus {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    SupportStatus.open => text.supportStatusOpen,
    SupportStatus.waiting => text.supportStatusWaiting,
    SupportStatus.inProgress => text.supportStatusInProgress,
    SupportStatus.escalated => text.supportStatusEscalated,
    SupportStatus.resolved => text.supportStatusResolved,
    SupportStatus.closed => text.supportStatusClosed,
  };
}

/// A dispute's `status` and an outcome's `type` are the API's own codes, so
/// these take the string rather than an enum.
String localizedDisputeStatus(AppLocalizations text, String status) =>
    switch (status) {
      'open' => text.disputeStatusOpen,
      'under_investigation' => text.disputeStatusUnderReview,
      'escalated' => text.disputeStatusEscalated,
      'resolved' => text.disputeStatusResolved,
      'dismissed' => text.disputeStatusClosed,
      'withdrawn' => text.disputeStatusWithdrawn,
      _ => status,
    };

String localizedDisputeOutcome(AppLocalizations text, String type) =>
    switch (type) {
      'full_refund' => text.disputeResFullRefund,
      'partial_refund' => text.disputeResPartialRefund,
      'no_refund' || 'no_action' => text.disputeResNoRefund,
      'warning' => text.disputeResWarning,
      _ => type.replaceAll('_', ' '),
    };

/// Where a decided refund has got to, in the customer's words. Empty for a
/// status with nothing useful to say, so the line is left out.
String localizedRefundStatus(AppLocalizations text, String status) =>
    switch (status) {
      'pending' || 'requires_action' => text.disputeRefundPending,
      'succeeded' => text.disputeRefundSent,
      'failed' || 'canceled' => text.disputeRefundFailed,
      'manual_transfer_confirmed' => text.disputeRefundTransferred,
      _ => '',
    };

/// How the tasker list is ordered, and the shortcut chips above it.
extension LocalizedTaskerSort on TaskerSort {
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    TaskerSort.nearest => text.sortNearest,
    TaskerSort.priceAsc => text.sortLowestPrice,
    TaskerSort.priceDesc => text.sortHighestPrice,
    TaskerSort.ratingDesc => text.sortTopRated,
    TaskerSort.completedDesc => text.sortMostBooked,
  };
}
