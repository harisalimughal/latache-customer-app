const String BASE_URL = 'https://api.xn--latche-yta.com/';
String ChatBASE_URL = "https://api.openai.com/v1";

const String Apikey = '';
const String AiKey = '';

// signup and login
const String SIGN_UP = 'api/auth/customers/register';
const String Login = 'api/auth/login';

// password reset
const String FORGOT_PASSWORD = 'api/auth/forgot-password';
const String RESET_PASSWORD = 'api/auth/reset-password';

// email verification — the six-digit code sent after signup
const String VERIFY_EMAIL = 'api/auth/verify-email';
const String RESEND_VERIFICATION = 'api/auth/resend-verification-email';

// the customer's dashboard: greeting, wallet, headline metrics and next task
const String DASHBOARD_OVERVIEW = 'api/dashboard/overview';

// service catalogue — the Home category grid
const String SERVICES = 'api/services';

// taskers — the results list, one profile, its reviews and its free slots
const String TASKERS = 'api/taskers';

String taskerById(String id) => '$TASKERS/$id';
String taskerReviews(String id) => '$TASKERS/$id/reviews';
String taskerAvailability(String id) => '$TASKERS/$id/availability';

// bookings — the quote behind the Cost Estimate screen, and the Tasks tab
const String BOOKINGS = 'api/bookings';
const String BOOKING_QUOTE = 'api/bookings/quote';
const String NEXT_BOOKING = 'api/bookings/next';

/// One booking, readable by either participant. This is how the customer finds
/// out the tasker has accepted: the status on it moves from `pending` to
/// `confirmed`.
String bookingById(String id) => '$BOOKINGS/$id';

/// `POST` — nudges the tasker about an active booking. The backend allows one
/// per booking every 15 minutes and answers 429 `BOOKING_REMINDER_COOLDOWN`
/// in between.
String bookingReminder(String id) => '$BOOKINGS/$id/reminder';

/// `POST` — withdrawing a request, or calling off a booking already accepted.
/// The endpoint requires a reason.
String bookingCancel(String id) => '$BOOKINGS/$id/cancel';
String bookingCancellationQuote(String id) =>
    '$BOOKINGS/$id/cancellation-quote';

// the live job, as the customer sees it
String bookingNavigation(String id) => '$BOOKINGS/$id/navigation';
String bookingTimer(String id) => '$BOOKINGS/$id/timer';
String bookingWorkVerification(String id) => '$BOOKINGS/$id/work-verification';
String bookingStartCode(String id) => '$BOOKINGS/$id/work/start-code';
String bookingCompletionCode(String id) => '$BOOKINGS/$id/work/completion-code';

/// `POST` — the customer approves a job the tasker submitted as done.
String bookingComplete(String id) => '$BOOKINGS/$id/complete';
String bookingCompletePayment(String id) => '$BOOKINGS/$id/complete-payment';
String extensionRequestRespond(String bookingId, String requestId) =>
    '$BOOKINGS/$bookingId/extension-requests/$requestId/respond';
String bookingDurationReviewApprove(String id) =>
    '$BOOKINGS/$id/duration-review/approve';
String bookingReschedule(String id) => '$BOOKINGS/$id/reschedule';
String rescheduleProposal(String bookingId, String proposalId) =>
    '$BOOKINGS/$bookingId/reschedule-proposals/$proposalId';
String rescheduleProposalRespond(String bookingId, String proposalId) =>
    '$BOOKINGS/$bookingId/reschedule-proposals/$proposalId/respond';

// the final charge for a completed booking
String bookingPayment(String id) => 'api/payments/bookings/$id';
String bookingPaymentRetry(String id) => 'api/payments/bookings/$id/retry';

/// How many bookings one page of a bucket holds.
const int BOOKINGS_PAGE_LIMIT = 20;

/// A browsing session for someone who has not signed up.
///
/// Public: it is the one call the app can make with no credential at all, and
/// what it answers with is the credential every other call then travels with.
const String GUEST_TOKEN = 'api/guest/token';

// referrals — the customer's code, claiming a friend's, and what it has earned
const String REFERRALS_ME = 'api/referrals/me';
const String REFERRALS_CLAIM = 'api/referrals/claim';
const String REFERRALS_HISTORY = 'api/referrals/history';
const String REFERRALS_LEADERBOARD = 'api/referrals/leaderboard';

// the signed-in account
const String AUTH_ME = 'api/auth/me';
const String AUTH_REFRESH = 'api/auth/refresh';

/// `POST` — ends this device's session on the server, so its refresh token
/// stops working. Clearing local storage alone leaves it valid.
const String AUTH_LOGOUT = 'api/auth/logout';

/// `PATCH` — current and new password. The server revokes **every** session,
/// this one included, so the app signs the customer out on success.
const String AUTH_CHANGE_PASSWORD = 'api/auth/change-password';

/// `GET` — the devices signed in to this account.
const String AUTH_SESSIONS = 'api/auth/sessions';

/// `DELETE` — one session, by the id the list gave it.
String authSession(String id) => '$AUTH_SESSIONS/$id';

/// `POST` — signs every device out, this one included.
const String AUTH_LOGOUT_ALL = 'api/auth/sessions/logout-all';

// one file up to Cloudinary through the API, answered with its `secureUrl` —
// how a profile photo becomes the URL `PATCH /api/auth/me` takes
const String UPLOADS_SINGLE = 'api/uploads/single';
// DELETE with { publicId, resourceType }: removes one of the account's own
// uploads from Cloudinary.
const String UPLOADS = 'api/uploads';

// the customer's saved addresses, offered in Saved Addresses and the booking
// form
const String ADDRESSES = 'api/addresses';

String addressById(String id) => '$ADDRESSES/$id';

/// How many saved addresses one page holds. A customer keeps a handful, so a
/// single page is effectively the whole list.
const int ADDRESSES_PAGE_LIMIT = 20;

// the notification feed the bell opens
const String NOTIFICATIONS = 'api/notifications';
const String NOTIFICATIONS_UNREAD_COUNT = 'api/notifications/unread-count';
const String NOTIFICATIONS_READ_ALL = 'api/notifications/read-all';

String notificationRead(String id) => '$NOTIFICATIONS/$id/read';

/// `POST` registers this device's FCM token for push; `DELETE` stops pushes to
/// it (on sign-out).
const String NOTIFICATIONS_PUSH_TOKENS = 'api/notifications/push-tokens';

// chat, scoped to the customer–tasker pair
const String CONVERSATIONS = 'api/conversations';
const String CONVERSATIONS_UNREAD_COUNT = 'api/conversations/unread-count';

/// Chat is scoped to the **pair**, not to a booking: one conversation holds
/// everything a customer and a tasker have said across every job, and the row
/// is created by the server on the first message.
String conversationById(String conversationId) =>
    '$CONVERSATIONS/$conversationId';
String conversationMessages(String conversationId) =>
    '$CONVERSATIONS/$conversationId/messages';
String conversationRead(String conversationId) =>
    '$CONVERSATIONS/$conversationId/read';

/// The thread with one tasker, addressed by *their* user id — how a chat is
/// opened before either side has written anything.
String conversationWith(String userId) => '$CONVERSATIONS/with/$userId';
String conversationWithMessages(String userId) =>
    '$CONVERSATIONS/with/$userId/messages';

/// Calls stay booking-scoped, unaffected by the relationship-scoped chat.
/// Declining a ringing call over REST, for a Decline tapped with the app
/// closed — no socket to open first.
String conversationCallReject(String bookingId, String callId) =>
    '$CONVERSATIONS/$bookingId/calls/$callId/reject';

/// `GET` — the calls made on one booking, newest first.
String conversationCalls(String bookingId) => '$CONVERSATIONS/$bookingId/calls';

String conversationCall(String bookingId, String callId) =>
    '$CONVERSATIONS/$bookingId/calls/$callId';

/// One page of a thread. Longer than the feed page: a chat reads better with
/// more history already in hand.
const int MESSAGES_PAGE_LIMIT = 50;

// the customer's saved cards, offered in the payment picker
const String PAYMENT_METHODS = 'api/payments/methods';
const String PAYMENT_SETUP_INTENT = 'api/payments/setup-intent';

String paymentMethodDefault(String id) => '$PAYMENT_METHODS/$id/default';
String paymentMethodById(String id) => '$PAYMENT_METHODS/$id';

/// Stripe's publishable key — the only Stripe credential that belongs in a
/// client. It identifies the account when the SDK talks to Stripe directly and
/// is safe to ship: card details go from the device straight to Stripe, and
/// nothing here can move money on its own. The secret key stays on the backend.
///
/// This is the **test** key (`pk_test_`), so it charges nothing real. Swap it
/// for the live key when the app goes to production.
const String STRIPE_PUBLISHABLE_KEY =
    'pk_test_51Pq87vFhu12NlsPQO9s6ULBFDt33Su9AQiaHYq66fF7lDAoEjLhlquvjgs'
    'TnV7KlKcHRN2oGI3fqzqTOzsCqcq4J00QdyoaInb';

// the Wallet tab
const String WALLET = 'api/payments/wallet';
const String WALLET_TRANSACTIONS = 'api/payments/wallet/transactions';

/// Every card and wallet payment, failed attempts included — not just the
/// wallet's own ledger above.
const String PAYMENT_TRANSACTIONS = 'api/payments/transactions';
const String WALLET_TOPUPS = 'api/payments/wallet/topups';
const String WALLET_WITHDRAWALS = 'api/payments/wallet/withdrawals';

/// How many rows one page of a feed holds — notifications and wallet
/// transactions both default to thirty.
const int FEED_PAGE_LIMIT = 30;

// the live connection: namespace, transports and the WebRTC ICE servers
const String REALTIME_SESSION = 'api/realtime/session';

// saved taskers
const String FAVORITE_TASKERS = 'api/favorites/taskers';

String favoriteTasker(String taskerId) => '$FAVORITE_TASKERS/$taskerId';

/// Where the tasker search is centred when the user has not picked a place
/// with coordinates yet. These are the coordinates the API guide tests
/// against, so a fresh install still comes back with results instead of an
/// empty list.
const double FALLBACK_LATITUDE = 33.56977786588841;
const double FALLBACK_LONGITUDE = 73.15366804582803;

/// The search radius, in kilometres. `/api/taskers` is retried at
/// [WIDE_SEARCH_RADIUS_KM] when the first pass at [DEFAULT_SEARCH_RADIUS_KM]
/// finds nobody, which is the fallback the API guide prescribes.
const int DEFAULT_SEARCH_RADIUS_KM = 15;
const int WIDE_SEARCH_RADIUS_KM = 25;

/// The Home grid shows the first nine active categories.
const int HOME_CATEGORY_LIMIT = 9;
const int TASKER_PAGE_LIMIT = 9;
// Featured Taskers on Home: a short list, with "View All" paging through the
// rest in pages of [TASKER_PAGE_LIMIT].
const int HOME_FEATURED_LIMIT = 5;

// reviews the customer has written, and writing one after a finished job
const String REVIEWS = 'api/reviews';

/// An invoice or payment receipt as a PDF; booking-activity cards in the chat
/// link to one.
String invoicePdfUrl(String invoiceId) => 'api/invoices/$invoiceId/pdf';
const String INVOICES = 'api/invoices';
String reviewForBooking(String bookingId) => '$REVIEWS/bookings/$bookingId';
String reviewById(String id) => '$REVIEWS/$id';

// disputes on a booking: opening one, and following it through to a resolution
const String DISPUTES = 'api/disputes';
String disputeById(String id) => '$DISPUTES/$id';
String disputeEvidence(String id) => '$DISPUTES/$id/evidence';
String disputeActions(String id) => '$DISPUTES/$id/actions';
String disputeSatisfaction(String id) => '$DISPUTES/$id/satisfaction';
String bookingDisputes(String bookingId) => '$BOOKINGS/$bookingId/disputes';

// support tickets: asking Latache for help, and the conversation that follows
const String SUPPORT_TICKETS = 'api/support/tickets';
const String SUPPORT_UNREAD = '$SUPPORT_TICKETS/unread-count';
const String SUPPORT_CAPABILITIES = '$SUPPORT_TICKETS/capabilities';
String supportTicketById(String id) => '$SUPPORT_TICKETS/$id';
String supportTicketMessages(String id) => '$SUPPORT_TICKETS/$id/messages';
String supportTicketRead(String id) => '$SUPPORT_TICKETS/$id/read';
String supportTicketActions(String id) => '$SUPPORT_TICKETS/$id/actions';
String supportTicketFeedback(String id) => '$SUPPORT_TICKETS/$id/feedback';

/// Locales the backend accepts. The app also ships `ur` and `hi`, which the
/// API rejects with `UNSUPPORTED_LOCALE`, so anything outside this list is
/// sent as English.
const List<String> SUPPORTED_API_LOCALES = ['en', 'ar', 'ary'];

String apiLocale(String? appLanguageCode) {
  final code = (appLanguageCode ?? '').toLowerCase();
  return SUPPORTED_API_LOCALES.contains(code) ? code : 'en';
}
