import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/services/bookings_service.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/session.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/services/account_service.dart';
import 'package:latache/services/guest_service.dart';
import 'package:latache/services/addresses_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:latache/services/dashboard_service.dart';
import 'package:latache/services/notifications_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/stripe_checkout.dart';
import 'package:latache/services/wallet_service.dart';
import 'package:latache/services/favorites_service.dart';
import 'package:latache/services/service_catalog_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/reviews_service.dart';

import 'fake_dio.dart';

/// The example bodies from the Latache API guide, trimmed to what the app
/// reads. Kept in one place so the widget tests and the service tests are
/// asserting against the same payloads.

/// One chat message.
Map<String, dynamic> messageItem({
  String id = 'msg_001',
  String clientMessageId = '01JCHAT9A4R7X2K6M8Q5T3V1Z0',
  String senderId = '12',
  bool isMine = true,
  String body = 'Hello, just confirming the parking details.',
  String createdAt = '2026-09-05T10:00:00.000Z',
  String? readAt = '2026-09-05T10:01:00.000Z',
  String conversationId = chatConversationId,
}) => {
  'id': id,
  'clientMessageId': clientMessageId,
  'conversationId': conversationId,
  'bookingId': '234',
  'senderId': senderId,
  'isMine': isMine,
  'body': body,
  'attachments': [
    {
      'publicId': 'latache/customer-attachments/sample-01',
      'secureUrl': 'https://example.test/sample-01.pdf',
      'resourceType': 'raw',
      'originalFileName': 'booking-details.pdf',
      'bytes': 245760,
      'mimeType': 'application/pdf',
    },
  ],
  'readAt': readAt,
  'createdAt': createdAt,
};

const Map<String, dynamic> _otherParty = {
  'id': '42',
  'name': 'Marcus Jensen',
  'avatar': 'https://example.test/marcus.webp',
  'role': 'tasker',
  'phoneCountryCode': '+971',
  'phoneNumber': '500000000',
};

const Map<String, dynamic> _chatService = {
  'id': '7',
  'slug': 'ceiling-fan-installation',
  'name': 'Ceiling Fan Installation',
  'icon': 'fan',
};

/// The conversation between the signed-in customer and Marcus. Chat is kept
/// per customer–tasker pair, so this one id spans every booking between them.
const String chatConversationId = 'conv_42';

/// A booking as the chat endpoints summarise it (`activeBooking`,
/// `bookingHistory`).
Map<String, dynamic> chatBookingSummary({
  String id = '234',
  String status = 'confirmed',
  Map<String, dynamic>? pendingProposal,
}) => {
  'id': id,
  'status': status,
  'service': _chatService,
  'serviceOption': null,
  'schedule': {
    'date': '2026-09-12',
    'startTime': '10:00',
    'endTime': '12:00',
    'estimatedDurationMinutes': 120,
  },
  'location': {
    'label': '123 Main St',
    'lat': 25.2048,
    'lng': 55.2708,
    'city': 'Dubai',
    'area': 'Business Bay',
    'venueAddress': '123 Main St',
    'apartmentSuite': 'Apt 4B',
  },
  'payment': {
    'hourlyRate': 45,
    'currency': 'USD',
    'totalChargedAmount': null,
    'paymentStatus': 'ready',
  },
  'createdAt': '2026-09-05T09:00:00.000Z',
  'confirmedAt': null,
  'cancelledAt': null,
  'rescheduledAt': null,
  'cancelledByRole': null,
  'cancellationReason': null,
  'pendingRescheduleProposal': pendingProposal,
};

/// `GET /api/conversations`
final Map<String, dynamic> conversationsBody = {
  'page': 1,
  'limit': 30,
  'totalItems': 1,
  'totalPages': 1,
  'items': [
    {
      'id': chatConversationId,
      'otherParty': _otherParty,
      'activeBooking': chatBookingSummary(),
      'bookingHistory': const [],
      'lastMessageAt': '2026-09-05T10:00:00.000Z',
      'lastMessage': messageItem(
        id: 'msg_001',
        senderId: '42',
        isMine: false,
        body: 'I will be there at 10 AM tomorrow.',
      ),
      'unreadCount': 1,
    },
  ],
};

/// `GET /api/conversations/:conversationId` (and `with/:userId`)
final Map<String, dynamic> conversationBody = {
  'id': chatConversationId,
  'otherParty': _otherParty,
  'activeBooking': chatBookingSummary(),
  'bookingHistory': const [],
  'lastMessageAt': '2026-09-05T10:02:00.000Z',
  'lastMessage': messageItem(
    id: 'msg_002',
    senderId: '42',
    isMine: false,
    body: 'Thanks, I have the details.',
  ),
  'unreadCount': 1,
};

/// `GET /api/conversations/:conversationId/messages` (and `with/:userId/messages`)
final Map<String, dynamic> messagesBody = {
  'conversationId': chatConversationId,
  'otherParty': _otherParty,
  'activeBooking': chatBookingSummary(),
  'bookingHistory': const [],
  'page': 1,
  'limit': 50,
  'totalItems': 2,
  'totalPages': 1,
  'nextCursor': 'sample-value',
  'hasMore': false,
  'items': [
    messageItem(),
    messageItem(
      id: 'msg_002',
      clientMessageId: 'sample_001',
      senderId: '42',
      isMine: false,
      body: 'Thanks, I have the details.',
      createdAt: '2026-09-05T10:02:00.000Z',
    ),
  ],
};

/// `GET /api/conversations/unread-count`
const Map<String, dynamic> chatUnreadCountBody = {'unreadCount': 3};

/// `GET /api/auth/me` — the shared `{success, data: {user, profiles}}` envelope.
const Map<String, dynamic> authMeBody = {
  'success': true,
  'data': {
    'user': {
      'id': 12,
      'firstName': 'Sarah',
      'lastName': 'Al-Mansouri',
      'email': 'sarah@example.com',
      'phoneCountryCode': '+971',
      'phoneNumber': '501234567',
      'preferredLanguage': 'en',
      'zipCode': '00000',
      'profilePicture': 'https://example.test/sarah.webp',
      'accountStatus': 'active',
      'isVerified': true,
      'rating': 4.8,
      'reviewsCount': 9,
      'completedTasks': 12,
      'createdAt': '2025-01-05T00:00:00.000Z',
      'primaryRole': 'customer',
      'roles': ['customer'],
      'activeRole': 'customer',
      'role': 'customer',
    },
    'profiles': {'status': 'active', 'version': 1},
  },
  'message': 'Authenticated profile retrieved.',
};

/// One notification row.
Map<String, dynamic> notificationItem({
  String id = 'notif_001',
  String category = 'tasks',
  String type = 'booking_confirmed',
  String title = 'Booking confirmed',
  String body = 'Your booking is confirmed for tomorrow at 10:00 AM.',
  bool isRead = false,
  String createdAt = '2026-09-05T09:00:00.000Z',
}) => {
  'id': id,
  'audienceRole': 'customer',
  'category': category,
  'type': type,
  'title': title,
  'body': body,
  'entityType': 'booking',
  'entityId': '234',
  'metadata': {'bookingId': '234'},
  'isRead': isRead,
  'readAt': '2026-09-05T12:00:00.000Z',
  'createdAt': createdAt,
  'templateKey': type,
  'templateParams': {'bookingId': '234'},
  'renderedLocale': 'en',
  'translationFallback': false,
};

/// `GET /api/notifications`
final Map<String, dynamic> notificationsBody = {
  'page': 1,
  'limit': 30,
  'totalItems': 3,
  'totalPages': 1,
  'unreadCount': 2,
  'nextCursor': 'sample-value',
  'hasMore': false,
  'items': [
    notificationItem(),
    notificationItem(
      id: 'notif_002',
      category: 'payments',
      type: 'payment_succeeded',
      title: 'Payment Successful',
      body: 'Payment of \$108.90 has been processed successfully',
      createdAt: '2026-09-05T08:50:00.000Z',
    ),
    notificationItem(
      id: 'notif_003',
      category: 'tasks',
      type: 'booking_cancelled',
      title: 'Task Cancelled',
      body: 'Your plumbing task has been cancelled',
      isRead: true,
      createdAt: '2026-09-04T09:00:00.000Z',
    ),
  ],
};

/// `GET /api/notifications/unread-count`
const Map<String, dynamic> unreadCountBody = {'unreadCount': 2};

/// `GET /api/payments/wallet`
const Map<String, dynamic> walletBody = {
  'availableBalance': {'amount': 1245.5, 'currency': 'USD'},
  'refunds': {'amount': 50, 'currency': 'USD'},
  'totalSpent': {'amount': 550, 'currency': 'USD'},
  'hasSavedCard': true,
  'defaultCardId': 'pm_visa_4242',
  'savedCards': [
    {
      'id': 'pm_visa_4242',
      'type': 'card',
      'brand': 'visa',
      'last4': '4242',
      'expMonth': 12,
      'expYear': 2028,
      'isDefault': true,
    },
  ],
  'attachCardEndpoint': '/api/payments/setup-intent',
};

/// `GET /api/payments/wallet/transactions`
const Map<String, dynamic> walletTransactionsBody = {
  'page': 1,
  'limit': 30,
  'totalItems': 2,
  'totalPages': 1,
  'items': [
    {
      'id': 'wallet_001',
      'kind': 'wallet_topup',
      'status': 'succeeded',
      'amount': {'amount': 100, 'currency': 'USD'},
      'balanceDelta': 100,
      'bookingId': 'sample_001',
      'description': 'Wallet top-up',
      'providerReference': 'pi_123',
      'createdAt': '2026-09-05T09:00:00.000Z',
    },
    {
      'id': 'wallet_002',
      'kind': 'booking_charge',
      'status': 'succeeded',
      'amount': {'amount': 108.9, 'currency': 'USD'},
      'balanceDelta': -108.9,
      'bookingId': '234',
      'description': 'Booking payment',
      'providerReference': 'pi_123',
      'createdAt': '2026-09-04T09:00:00.000Z',
    },
  ],
};

/// `POST /api/payments/wallet/topups`
const Map<String, dynamic> topUpBody = {
  'transactionId': 'txn_001',
  'paymentIntentId': 'pi_123',
  'clientSecret': 'pi_123_secret_example',
  'amount': {'amount': 100, 'currency': 'USD'},
  'status': 'requires_payment_method',
};

/// `POST /api/payments/setup-intent`
const Map<String, dynamic> setupIntentBody = {
  'id': 'seti_123',
  'clientSecret': 'seti_123_secret_example',
  'customerId': 'cus_123',
};

/// `GET /api/dashboard/overview`
const Map<String, dynamic> overviewBody = {
  'customer': {
    'id': '12',
    'firstName': 'Sarah',
    'profilePicture': 'https://example.test/sarah.webp',
    'accountStatus': 'active',
  },
  'wallet': {'availableBalance': 1245.5, 'currency': 'USD'},
  'metrics': {
    'activeTasks': 2,
    'completedTasks': 12,
    'favoriteTaskers': 9,
    'averageRatingGiven': 4.8,
    'taskCompletionPercent': 92.3,
  },
  'nextTask': {
    'id': 'TK-2025-0234',
    'status': 'confirmed',
    'date': '2026-09-12',
    'startTime': '10:00',
    'endTime': '12:00',
    'service': {
      'id': 1,
      'name': 'Ceiling Fan Installation',
      'slug': 'ceiling-fan-installation',
      'icon': 'fan',
    },
    'tasker': {
      'id': '42',
      'name': 'Marcus Jensen',
      'profilePicture': 'https://example.test/marcus.webp',
      'rating': 4.8,
    },
    'paymentStatus': 'ready',
  },
  // The documented sample sends a placeholder string here, not a booking.
  'recentBookings': ['sample-value'],
  'monthlySpend': [
    {'month': '2026-01', 'amount': 0, 'currency': 'USD'},
    {'month': '2026-02', 'amount': 108.9, 'currency': 'USD'},
  ],
};

/// `GET /api/services?page=1&limit=9`
const Map<String, dynamic> servicesBody = {
  'items': [
    {
      'id': '1',
      'name': 'Cleaning',
      'description': 'Home and office cleaning',
      'icon': 'sparkles',
      'slug': 'cleaning',
      'isActive': true,
      'sortOrder': 2,
      'rateLimits': {
        'minimumHourlyRate': 45,
        'maximumHourlyRate': 120,
        'currency': 'USD',
        'symbol': '\$',
      },
    },
    {
      'id': '2',
      'name': 'Electrician',
      'description': 'Wiring, fixtures and repairs',
      'icon': 'bolt',
      'slug': 'electrician',
      'isActive': true,
      'sortOrder': 1,
    },
  ],
  'page': 1,
  'limit': 9,
  'totalItems': 2,
  'totalPages': 1,
};

/// `GET /api/taskers?…`
const Map<String, dynamic> taskersBody = {
  'currency': {'code': 'USD', 'symbol': '\$', 'market': 'default'},
  'items': [
    {
      'id': '42',
      'name': 'Marcus Jensen',
      'avatar': 'https://example.test/marcus.webp',
      'rating': 4.8,
      'reviewsCount': 37,
      'pricePerHour': 45,
      'bio': 'Experienced professional.',
      'completedTasks': 52,
      'yearsOfExperience': 5,
      'vehicles': ['Toyota Corolla 2022'],
      'serviceSlug': 'ceiling-fan-installation',
      'workImages': ['https://example.test/work-01.webp'],
      'isElite': true,
      'eliteTier': {'code': 'gold', 'rank': 2},
      'eliteProfileBadgeVisible': true,
      'distanceKm': 2.3,
      'location': {
        'lat': 33.5731,
        'lng': -7.5898,
        'city': 'Casablanca',
        'area': 'Maarif',
        'serviceRadiusKm': 15,
      },
    },
    {
      'id': '43',
      'name': 'Omar Haddad',
      'avatar': '',
      'rating': 4.2,
      'reviewsCount': 12,
      'pricePerHour': 30,
      'bio': 'Painter.',
      'completedTasks': 20,
      'yearsOfExperience': 3,
      'serviceSlug': 'painting',
      'isElite': false,
      'distanceKm': 4.4,
      'location': {'city': 'Casablanca', 'area': 'Gauthier'},
    },
  ],
  'page': 1,
  'limit': 9,
  'totalItems': 2,
  'totalPages': 1,
};

/// `GET /api/taskers/42`
const Map<String, dynamic> taskerDetailBody = {
  'id': '42',
  'name': 'Marcus Jensen',
  'avatar': 'https://example.test/marcus.webp',
  'rating': 4.8,
  'reviewsCount': 37,
  'pricePerHour': 45,
  'bio': 'Experienced home service professional.',
  'completedTasks': 52,
  'yearsOfExperience': 5,
  'serviceSlug': 'ceiling-fan-installation',
  'services': [
    {
      'id': '7',
      'name': 'Ceiling Fan Installation',
      'slug': 'ceiling-fan-installation',
      'icon': 'fan',
      'hourlyRate': 45,
    },
  ],
  'workImages': ['https://example.test/work-01.webp'],
  'isElite': true,
  'eliteTier': {'code': 'gold', 'name': 'Gold', 'rank': 2},
  'elitePerks': ['elite_profile_badge'],
  'eliteProfileBadgeVisible': true,
  'location': {
    'lat': 33.5731,
    'lng': -7.5898,
    'city': 'Casablanca',
    'area': 'Maarif',
    'serviceRadiusKm': 15,
  },
  'aboutMe': 'Reliable professional.',
  'skills': ['Electrical', 'Installation'],
  'currency': {'code': 'USD', 'symbol': '\$', 'market': 'default'},
};

/// `GET /api/taskers/42/reviews`
const Map<String, dynamic> reviewsBody = {
  'view': 'received',
  'averageRating': 4.8,
  'page': 1,
  'limit': 20,
  'totalItems': 37,
  'totalPages': 2,
  'items': [
    {
      'id': 'review_001',
      'bookingId': '234',
      'rating': 5,
      'comment': 'Excellent work.',
      'author': {
        'id': '12',
        'name': 'Sarah Al-Mansouri',
        'avatar': '',
        'role': 'customer',
      },
      'canEdit': false,
      'canDelete': false,
      'createdAt': '2026-09-01T09:00:00.000Z',
    },
  ],
};

/// `POST /api/bookings` — the request the tasker has yet to accept.
///
/// The published schema does not document the response, so the fixture is the
/// shape the rest of the bookings API uses: an id, a reference and a status.
const Map<String, dynamic> createdBookingBody = {
  'id': '901',
  'reference': '#TK-2026-0901',
  'status': 'pending',
  'total': 115.80,
};

/// The same booking once the tasker has run `POST /api/bookings/:id/confirm`.
const Map<String, dynamic> acceptedBookingBody = {
  'id': '901',
  'reference': '#TK-2026-0901',
  'status': 'confirmed',
  'total': 115.80,
};

/// `POST /api/bookings/quote`
const Map<String, dynamic> quoteBody = {
  'currency': 'USD',
  'tasker': {
    'id': '42',
    'name': 'Marcus Jensen',
    'profilePicture': 'https://example.test/marcus.webp',
    'rating': 4.8,
  },
  'service': {
    'id': '7',
    'name': 'Ceiling Fan Installation',
    'slug': 'ceiling-fan-installation',
  },
  'serviceOption': {
    'id': '7',
    'name': 'Standard Installation',
    'slug': 'standard',
  },
  'hourlyRate': 45,
  'selectedSlotMinutes': 120,
  'minimumBillableMinutes': 120,
  'estimatedBillableMinutes': 120,
  'amounts': {
    'service': 90,
    'platformFee': 10.8,
    'serviceSurcharge': 0,
    'tax': 0,
    'tip': 10,
    'donation': 5,
    'estimatedTotal': 115.8,
  },
  'pricingPolicy': {
    'taskerTierCode': 'gold',
    'eliteCommissionPerkApplied': true,
    'rawServiceAmount': 90,
    'minimumTaskPrice': 0,
    'minimumTaskPriceApplied': false,
    'commissionRatePercent': 12,
    'taxRatePercent': 0,
    'taxInclusive': false,
  },
  'chargeTiming': 'after_customer_approval_or_undisputed_auto_completion',
};

/// `GET /api/payments/methods` — note the bare array, not an envelope.
const List<Map<String, dynamic>> paymentMethodsBody = [
  {
    'id': 'pm_123',
    'type': 'card',
    'brand': 'visa',
    'last4': '4242',
    'expMonth': 12,
    'expYear': 2028,
    'isDefault': true,
  },
];

/// `GET /api/favorites/taskers`
const Map<String, dynamic> favoritesBody = {
  'page': 1,
  'limit': 20,
  'totalItems': 1,
  'totalPages': 1,
  'items': [
    {
      'id': 'fav_001',
      'tasker': {
        'id': '42',
        'name': 'Marcus Jensen',
        'profilePicture': '',
        'aboutMe': 'Reliable professional.',
        'rating': 4.8,
        'reviewsCount': 37,
        'completedTasks': 52,
        'isElite': true,
        'location': {'city': 'Casablanca', 'area': 'Maarif'},
        'services': [
          {
            'id': '7',
            'name': 'Ceiling Fan Installation',
            'slug': 'ceiling-fan-installation',
            'icon': 'fan',
            'hourlyRate': 45,
          },
        ],
      },
      'createdAt': '2026-09-05T08:00:00.000Z',
    },
  ],
};

/// `GET /api/taskers/42/availability`, keyed to [availabilityDate] so the
/// slots are always on a day the schedule screen can still book.
Map<String, dynamic> availabilityBody({String? date}) => {
  'taskerId': '42',
  'timezone': 'Africa/Casablanca',
  'days': [
    {
      'date': date ?? availabilityDate,
      'slots': [
        {
          'id': '101',
          'startTime': '09:00',
          'endTime': '11:00',
          'startTimeAMPM': '9:00 AM',
          'endTimeAMPM': '11:00 AM',
        },
        {
          'id': '102',
          'startTime': '11:00',
          'endTime': '13:00',
          'startTimeAMPM': '11:00 AM',
          'endTimeAMPM': '1:00 PM',
        },
      ],
    },
  ],
};

/// Tomorrow, so the fixture never goes stale the way a hard-coded date does.
String get availabilityDate {
  final DateTime day = DateTime.now().add(const Duration(days: 1));
  return '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}

/// One booking, shaped like `GET /api/bookings`'s items.
///
/// Everything the Tasks tab reads is here; the blocks it does not yet render
/// (verification, timing) are kept because the parser has to survive them.
Map<String, dynamic> bookingItem({
  String id = '234',
  String status = 'confirmed',
  String service = 'Electrician',
  String taskerName = 'Marcus Jensen',
  String taskerId = '42',
  double taskerRating = 4.8,
  String date = '2026-09-12',
  String startTime = '10:00',
  String endTime = '12:00',
  int messages = 2,
  String paymentSource = 'stripe',
}) => {
  'id': id,
  'status': status,
  'viewerRole': 'customer',
  'service': {
    'id': '7',
    'name': service,
    'slug': service.toLowerCase(),
    'icon': 'fan',
  },
  'serviceOption': {
    'id': '7',
    'name': 'Standard Installation',
    'slug': 'standard',
  },
  'counterparty': {
    'id': taskerId,
    'name': taskerName,
    'profilePicture': '',
    'phone': '+971500000000',
    'rating': taskerRating,
    'reviewsCount': 37,
    'completedTasks': 52,
    'isElite': true,
  },
  'hourlyRate': {'amount': 45, 'currency': 'USD'},
  'date': date,
  'startTime': startTime,
  'endTime': endTime,
  'location': {
    'label': '123 Main St',
    'lat': 25.2048,
    'lng': 55.2708,
    'city': 'Dubai',
    'area': 'Business Bay',
  },
  'bookingDetails': {
    'venueAddress': '123 Main St',
    'apartmentSuite': 'Apt 4B',
    'description': 'Install ceiling fan',
    'attachments': [
      {
        'publicId': 'latache/customer-attachments/sample-01',
        'secureUrl': 'https://example.test/sample-01.pdf',
        'resourceType': 'raw',
        'originalFileName': 'booking-details.pdf',
        'bytes': 245760,
        'mimeType': 'application/pdf',
      },
    ],
  },
  'workVerification': {
    'required': true,
    'frontDoorVerifiedAt': '2026-09-05T12:00:00.000Z',
    'startWorkVerifiedAt': '2026-09-05T12:00:00.000Z',
    'completionProofAt': '2026-09-05T12:00:00.000Z',
    'completionVerifiedAt': '2026-09-05T12:00:00.000Z',
    'completionVerifiedByRole': 'sample-value',
    'stateEndpoint': '/api/bookings/$id/work-verification',
  },
  'timing': {
    'estimatedDurationMinutes': 120,
    'extensionMinutes': 0,
    'authorizedDurationMinutes': 120,
    'timerStatus': 'not_started',
    'completionSubmittedAt': '2026-09-05T12:00:00.000Z',
    'completionApprovalDueAt': '2026-09-05T12:00:00.000Z',
    'completionApprovedAt': '2026-09-05T12:00:00.000Z',
    'completionApprovedByRole': 'sample-value',
    'completionAutoApprovedAt': '2026-09-05T12:00:00.000Z',
  },
  'payment': {
    'source': paymentSource,
    'status': 'ready',
    'currency': 'USD',
    'serviceAmount': 10,
    'platformFeeAmount': 0,
    'commissionRatePercent': 0,
    'taxAmount': 0,
    'taxRatePercent': 0,
    'taxInclusive': false,
    'serviceSurchargeAmount': 0,
    'tipAmount': 0,
    'donationAmount': 0,
    'donationDropoffRequested': false,
    'referralDiscountAmount': 0,
    'referralDiscountPercent': 0,
    // A string in the documented sample, so the parser has to coerce it.
    'totalChargedAmount': 'sample-value',
  },
  'counts': {'messages': messages, 'complaints': 0, 'reviews': 0},
  'createdAt': '2026-09-05T12:00:00.000Z',
  'updatedAt': '2026-09-05T12:00:00.000Z',
};

/// The `{bucket, page, …, items}` envelope the bookings endpoint answers with.
Map<String, dynamic> bookingsBody(
  String bucket,
  List<Map<String, dynamic>> items, {
  int? totalItems,
  int totalPages = 1,
  int page = 1,
}) => {
  'bucket': bucket,
  'page': page,
  'limit': 20,
  'totalItems': totalItems ?? items.length,
  'totalPages': totalPages,
  'items': items,
};

/// `GET /api/bookings?bucket=booked`
final Map<String, dynamic> bookedBookingsBody = bookingsBody('booked', [
  bookingItem(id: '234', service: 'Electrician', date: '2026-09-12'),
  bookingItem(
    id: '235',
    service: 'Plumbing',
    taskerName: 'Ahmed Al-Farsi',
    taskerId: '43',
    taskerRating: 4.6,
    date: '2026-09-15',
    startTime: '14:00',
    endTime: '16:00',
  ),
]);

/// `GET /api/bookings?bucket=ongoing`
final Map<String, dynamic> ongoingBookingsBody = bookingsBody('ongoing', [
  bookingItem(
    id: '236',
    status: 'in_progress',
    service: 'Cleaning',
    taskerName: 'Sarah Thompson',
    taskerId: '44',
    taskerRating: 5.0,
    date: '2026-09-10',
    startTime: '09:00',
    endTime: '11:00',
  ),
]);

/// `GET /api/bookings?bucket=history` — one completed, one cancelled, so the
/// derived completion rate has something real to divide.
final Map<String, dynamic> historyBookingsBody = bookingsBody('history', [
  bookingItem(
    id: '230',
    status: 'completed',
    service: 'Carpentry',
    taskerName: 'Omar Haddad',
    taskerId: '45',
    taskerRating: 4.4,
    date: '2025-11-18',
    startTime: '15:30',
    endTime: '17:30',
  ),
  bookingItem(
    id: '231',
    status: 'cancelled',
    service: 'Gardening',
    taskerName: 'Daniel Rivera',
    taskerId: '46',
    taskerRating: 4.2,
    date: '2025-10-02',
    startTime: '08:00',
    endTime: '10:00',
  ),
]);

/// `GET /api/bookings/next`
final Map<String, dynamic> nextBookingBody = bookingItem(
  id: '234',
  service: 'Electrician',
  date: '2026-09-12',
);

/// Routes `GET /api/bookings` to the right bucket's body.
///
/// Each bucket takes a body or a throwable, so one bucket can be made to fail
/// while the other two answer normally.
Object Function(Map<String, dynamic>?) bookingsRoute({
  Object? booked,
  Object? ongoing,
  Object? history,
}) => (Map<String, dynamic>? query) => switch (query?['bucket']) {
  'ongoing' => ongoing ?? ongoingBookingsBody,
  'history' => history ?? historyBookingsBody,
  _ => booked ?? bookedBookingsBody,
};

/// A [FakeDio] with every Home endpoint stubbed from the fixtures above.
/// One row of `GET /api/addresses`.
Map<String, dynamic> addressItem({
  String id = 'addr_001',
  String label = 'Home',
  bool isDefault = true,
  String address = 'Al-Malqa District, Building 42',
  String city = 'Riyadh',
  String area = 'Al-Malqa District',
  double latitude = 24.7136,
  double longitude = 46.6753,
}) => {
  'id': id,
  'label': label,
  'isDefault': isDefault,
  'address': address,
  'city': city,
  'area': area,
  'latitude': latitude,
  'longitude': longitude,
  'createdAt': '2026-09-01T10:00:00.000Z',
  'updatedAt': '2026-09-01T10:00:00.000Z',
};

/// The two addresses the Saved Addresses screen is designed around: a default
/// "Home" and an "Office" that is not the default.
final Map<String, dynamic> addressesBody = {
  'page': 1,
  'limit': 20,
  'totalItems': 2,
  'totalPages': 1,
  'items': [
    addressItem(),
    addressItem(
      id: 'addr_002',
      label: 'Office',
      isDefault: false,
      address: 'King Abdullah Financial District',
      area: 'Al Aqiq',
      latitude: 24.7625,
      longitude: 46.6425,
    ),
  ],
};

/// `PATCH|DELETE /api/addresses/:id`. The id is read back out of the path, so
/// promoting "Office" answers with the Office row now holding the flag —
/// which is what the list is rebuilt from.
Object addressByIdRoute() => (String url, Map<String, dynamic>? _) {
  final String id = url.split('/').last;
  if (id == 'addr_002') {
    return addressItem(
      id: 'addr_002',
      label: 'Office',
      isDefault: true,
      address: 'King Abdullah Financial District',
      area: 'Al Aqiq',
      latitude: 24.7625,
      longitude: 46.6425,
    );
  }
  return addressItem(isDefault: true);
};

FakeDio homeDio({
  Object? overview,
  Map<String, dynamic>? services,
  Map<String, dynamic>? taskers,
  Map<String, dynamic>? favorites,
  Object? quote,
  Object? paymentMethods,
  Object? addresses,
}) => FakeDio(
  routes: {
    'api/dashboard/overview': overview ?? overviewBody,
    'api/services': services ?? servicesBody,
    'api/taskers/42/reviews': reviewsBody,
    'api/taskers/42/availability': availabilityBody(),
    'api/taskers/42': taskerDetailBody,
    'api/taskers': taskers ?? taskersBody,
    'api/favorites/taskers': favorites ?? favoritesBody,
    'api/bookings/quote': quote ?? quoteBody,
    'api/bookings/next': nextBookingBody,
    'api/bookings': bookingsRoute(),
    'api/payments/setup-intent': setupIntentBody,
    'api/payments/wallet/transactions': walletTransactionsBody,
    'api/payments/wallet/topups': topUpBody,
    'api/payments/wallet': walletBody,
    'api/payments/methods': paymentMethods ?? paymentMethodsBody,
    'api/conversations/unread-count': chatUnreadCountBody,
    // `:bookingId/messages` (GET and POST) and `:bookingId/read` share this
    // prefix, so one route answers all three by looking at the path.
    'api/conversations/': (String url, Map<String, dynamic>? _) {
      if (url.endsWith('/read')) {
        return const {
          'updated': 1,
          'readAt': '2026-09-05T10:05:00.000Z',
          'throughMessageId': 'msg_002',
        };
      }
      if (url.endsWith('/messages')) return messagesBody;
      return conversationBody;
    },
    'api/conversations': conversationsBody,
    'api/notifications/unread-count': unreadCountBody,
    // `PATCH /api/notifications/:id/read` answers with the row it just
    // updated, so the id is read back out of the path.
    'api/notifications/': (String url, Map<String, dynamic>? _) =>
        notificationItem(id: url.split('/')[2], isRead: true),
    'api/notifications/read-all': const {'updated': 2},
    'api/notifications': notificationsBody,
    'api/addresses/': addressByIdRoute(),
    'api/addresses': addresses ?? addressesBody,
    'api/auth/me': authMeBody,
    'api/reviews': givenReviewsBody(),
  },
  postRoutes: {
    'api/guest/token': guestTokenBody(),
    // Sending answers with the stored message, echoing back the client id the
    // caller minted — which is what the optimistic bubble is matched on.
    'api/conversations/': (String url, dynamic data) {
      if (url.endsWith('/read')) {
        return const {
          'updated': 1,
          'readAt': '2026-09-05T10:05:00.000Z',
          'throughMessageId': 'msg_002',
        };
      }
      final Map<String, dynamic> sent = data is Map
          ? Map<String, dynamic>.from(data)
          : const {};
      return messageItem(
        id: 'msg_003',
        clientMessageId: (sent['clientMessageId'] ?? '').toString(),
        body: (sent['body'] ?? '').toString(),
        createdAt: '2026-09-05T10:03:00.000Z',
      );
    },
  },
);

/// A [ProfileViewModel] wired to [dio] instead of the network.
ProfileViewModel profileModel(FakeDio dio, {RealtimeService? realtime}) =>
    ProfileViewModel(
      realtime: realtime,
      account: AccountService(dio),
      notifications: NotificationsService(dio),
      addresses: AddressesService(dio),
      uploads: UploadsService(dio),
    );

/// The body of `POST /api/guest/token`.
Map<String, dynamic> guestTokenBody({
  String guestId = 'guest_5f3d9a2b1c4e0f6a8b7d2c1e',
  String token = 'guest-opaque-token',
  String expiresAt = '2027-09-06T12:00:00.000Z',
}) => {'guestId': guestId, 'token': token, 'expiresAt': expiresAt};

/// A [SessionViewModel] wired to [dio], already resolved to a **member** —
/// which is what most screens are tested as, and what the app is once someone
/// has signed in.
SessionViewModel memberSession(FakeDio dio) {
  final SessionViewModel session = SessionViewModel(
    guests: GuestService(dio),
    prefs: SharedPrefs(),
  );
  session.signedIn();
  return session;
}

/// A [SessionViewModel] that has not signed anyone in, for the guest gates.
SessionViewModel guestSession(FakeDio dio) =>
    SessionViewModel(guests: GuestService(dio), prefs: SharedPrefs());

/// A [ChatViewModel] wired to [dio] instead of the network.
ChatViewModel chatModel(FakeDio dio) => ChatViewModel(
  conversations: ConversationsService(dio),
  uploads: UploadsService(dio),
);

/// A [StripeCheckout] that never reaches Stripe: the sheet "returns"
/// [outcome] straight away, and records what it was asked to confirm.
class FakeStripe extends StripeCheckout {
  FakeStripe({this.outcome = PaymentOutcome.paid});

  final PaymentOutcome outcome;
  final List<String> confirmed = [];

  /// How the last top-up was paid: `'sheet'` for a new card, or the saved
  /// card's id — and the status the backend handed it over in.
  String paidWith = '';
  String paidInStatus = '';

  /// Set to make [payWithSavedCard] fail the way a declined card does.
  Object? savedCardError;

  @override
  Future<PaymentOutcome> confirmPayment({
    required String clientSecret,
    String? amountLabel,
  }) async {
    confirmed.add(clientSecret);
    paidWith = 'sheet';
    return outcome;
  }

  @override
  Future<PaymentOutcome> payWithSavedCard({
    required String clientSecret,
    required String paymentMethodId,
    String status = '',
  }) async {
    confirmed.add(clientSecret);
    paidWith = paymentMethodId;
    paidInStatus = status;
    if (savedCardError != null) throw savedCardError!;
    return outcome;
  }

  @override
  Future<PaymentOutcome> saveCard({
    required String clientSecret,
    String cardholderName = '',
  }) async {
    confirmed.add(clientSecret);
    return outcome;
  }
}

/// A [WalletViewModel] wired to [dio] instead of the network, and to a fake
/// payment sheet instead of Stripe.
WalletViewModel walletModel(FakeDio dio, {StripeCheckout? stripe}) =>
    WalletViewModel(
      wallet: WalletService(dio),
      payments: PaymentsService(dio),
      stripe: stripe ?? FakeStripe(),
    );

/// A [TaskerViewModel] wired to [dio] instead of the network.
TaskerViewModel taskerModel(FakeDio dio) =>
    TaskerViewModel(bookings: BookingsService(dio), reviews: ReviewsService(dio));

/// One review the customer wrote, as `GET /api/reviews?view=given` lists it.
Map<String, dynamic> givenReviewItem({
  String id = 'rev-1',
  String bookingId = '301',
  int rating = 5,
  String comment = 'Turned up on time and left the place spotless.',
  String taskerName = 'Omar Haddad',
}) => {
  'id': id,
  'bookingId': bookingId,
  'rating': rating,
  'comment': comment,
  'author': {'id': '12', 'name': 'Sarah Al-Mansouri', 'avatar': '', 'role': 'customer'},
  'recipient': {'id': '43', 'name': taskerName, 'avatar': '', 'role': 'tasker'},
  'canEdit': true,
  'canDelete': true,
  'createdAt': '2026-09-01T10:00:00.000Z',
  'updatedAt': '2026-09-01T10:00:00.000Z',
};

Map<String, dynamic> givenReviewsBody([List<Map<String, dynamic>>? items]) {
  final List<Map<String, dynamic>> rows = items ?? [givenReviewItem()];
  return {
    'view': 'given',
    'averageRating': 5,
    'page': 1,
    'limit': 100,
    'totalItems': rows.length,
    'totalPages': 1,
    'items': rows,
  };
}

/// A [HomeViewModel] wired to [dio] instead of the network.
HomeViewModel homeModel(FakeDio dio) => HomeViewModel(
  dashboard: DashboardService(dio),
  catalog: ServiceCatalogService(dio),
  taskerApi: TaskerApiService(dio),
  favorites: FavoritesService(dio),
  addresses: AddressesService(dio),
);
