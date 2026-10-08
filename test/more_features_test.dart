import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/model/call_record.dart';
import 'package:latache/Calls/widgets/call_history_card.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Profile/model/referral.dart';
import 'package:latache/Profile/view/referrals_screen.dart';
import 'package:latache/Profile/view_model/referrals_view_model.dart';
import 'package:latache/Wallet/model/payment_record.dart';
import 'package:latache/Wallet/view/payment_history_screen.dart';
import 'package:latache/Wallet/view_model/payment_history_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:latache/services/payment_history_service.dart';
import 'package:latache/services/referrals_service.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

DioException _http(int status) {
  final RequestOptions options = RequestOptions(path: '/');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {'statusCode': status, 'message': 'nope'},
    ),
  );
}

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocale.supportedLocales,
  home: child,
);

Map<String, dynamic> _payment(String id, String kind, String status, num amount) => {
  'id': id,
  'kind': kind,
  'provider': 'stripe',
  'providerReference': 'pi_$id',
  'bookingId': kind == 'booking_charge' ? '9' : null,
  'status': status,
  'amount': {'amount': amount, 'currency': 'USD'},
  'failureReason': status == 'failed' ? 'Your card was declined.' : null,
  'createdAt': '2026-06-01T10:00:00.000Z',
  'updatedAt': '2026-06-01T10:00:00.000Z',
};

Map<String, dynamic> _page(List<Map<String, dynamic>> items, {int page = 1, int pages = 1}) => {
  'page': page,
  'limit': 30,
  'totalItems': items.length,
  'totalPages': pages,
  'items': items,
};

void main() {
  currencySpacingTests();
  filterSliderCurrencyTests();

  group('payment history', () {
    test('tells credits, charges and failures apart', () {
      final PaymentRecord topUp = PaymentRecord.fromJson(_payment('1', 'wallet_topup', 'succeeded', 50));
      final PaymentRecord charge = PaymentRecord.fromJson(_payment('2', 'booking_charge', 'requires_action', 80));
      final PaymentRecord failed = PaymentRecord.fromJson(_payment('3', 'booking_charge', 'failed', 80));
      final PaymentRecord refund = PaymentRecord.fromJson(_payment('4', 'refund', 'succeeded', 20));

      expect(topUp.isCredit, isTrue);
      expect(refund.isCredit, isTrue);
      expect(charge.isCredit, isFalse);
      expect(charge.outcome, PaymentOutcome.needsAction);
      expect(failed.outcome, PaymentOutcome.failed);
      expect(topUp.amount.amount, 50);
    });

    test('a filter reaches the request, and paging appends', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/payments/transactions': (Map<String, dynamic>? q) {
            if (q?['kind'] == 'refund') {
              return _page([_payment('r', 'refund', 'succeeded', 5)]);
            }
            return _page(
              [_payment(q?['page'] == 2 ? 'b' : 'a', 'booking_charge', 'succeeded', 10)],
              page: (q?['page'] as int?) ?? 1,
              pages: 2,
            );
          },
        },
      );
      final PaymentHistoryViewModel model = PaymentHistoryViewModel(
        service: PaymentHistoryService(dio),
      );

      await model.load();
      expect(model.records.map((r) => r.id), ['a']);
      expect(model.hasMore, isTrue);

      await model.loadMore();
      expect(model.records.map((r) => r.id), ['a', 'b']);
      expect(model.hasMore, isFalse);

      await model.setKind(PaymentKind.refund);
      expect(model.records.map((r) => r.id), ['r']);
      expect(dio.gets.last.query?['kind'], 'refund');
    });

    test('a failed first load is reported, not shown as empty', () async {
      final FakeDio dio = FakeDio(routes: {'api/payments/transactions': _http(500)});
      final PaymentHistoryViewModel model = PaymentHistoryViewModel(
        service: PaymentHistoryService(dio),
      );
      await model.load();
      expect(model.failed, isTrue);
    });

    testWidgets('the screen lists payments with their state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final FakeDio dio = FakeDio(
        routes: {
          'api/payments/transactions': _page([
            _payment('1', 'booking_charge', 'failed', 80),
            _payment('2', 'wallet_topup', 'succeeded', 50),
          ]),
        },
      );
      await tester.pumpWidget(
        _host(
          PaymentHistoryScreen(
            viewModel: PaymentHistoryViewModel(service: PaymentHistoryService(dio)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Each appears once as a filter chip and once as a row.
      expect(find.text('Booking payment'), findsNWidgets(2));
      expect(find.text('Wallet top-up'), findsNWidgets(2));
      expect(find.text('Your card was declined.'), findsOneWidget);
      expect(find.text('Failed'), findsWidgets);
    });
  });

  group('call history', () {
    test('reads what happened on a call', () {
      final CallRecord call = CallRecord.fromJson({
        'id': 'c1',
        'bookingId': '125',
        'type': 'video',
        'status': 'ended',
        'isInitiator': true,
        'durationSeconds': 486,
        'createdAt': '2026-08-12T10:00:00.000Z',
      });
      expect(call.isVideo, isTrue);
      expect(call.status, CallStatus.ended);
      expect(call.durationLabel, '8:06');
    });

    testWidgets('shows past calls, and nothing when there are none', (
      WidgetTester tester,
    ) async {
      final FakeDio withCalls = FakeDio(
        routes: {
          'api/conversations/125/calls': _page([
            {
              'id': 'c1',
              'type': 'voice',
              'status': 'missed',
              'isInitiator': false,
              'durationSeconds': 0,
              'createdAt': '2026-08-12T10:00:00.000Z',
            },
            {
              'id': 'c2',
              'type': 'voice',
              'status': 'ended',
              'isInitiator': true,
              'durationSeconds': 75,
              'createdAt': '2026-08-12T09:00:00.000Z',
            },
          ]),
        },
      );
      await tester.pumpWidget(
        _host(
          Scaffold(
            body: CallHistoryCard(
              bookingId: '125',
              service: ConversationsService(withCalls),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Calls'), findsOneWidget);
      expect(find.text('Missed call'), findsOneWidget);
      expect(find.text('Call ended · 1:15'), findsOneWidget);

      final FakeDio none = FakeDio(
        routes: {'api/conversations/9/calls': _page(const [])},
      );
      await tester.pumpWidget(
        _host(
          Scaffold(
            body: CallHistoryCard(bookingId: '9', service: ConversationsService(none)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Calls'), findsNothing);
    });

    testWidgets('says nothing at all when the history cannot load', (
      WidgetTester tester,
    ) async {
      final FakeDio broken = FakeDio(
        routes: {'api/conversations/9/calls': _http(500)},
      );
      await tester.pumpWidget(
        _host(
          Scaffold(
            body: CallHistoryCard(bookingId: '9', service: ConversationsService(broken)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Calls'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('referrals', () {
    Map<String, dynamic> overview({bool enabled = true, Object? received}) => {
      'program': 'customer',
      'enabled': enabled,
      'code': 'LTC8A2F95C17B04D6E2',
      'policy': {
        'referralExpiryDays': 30,
        'rewardClearanceDays': 7,
        'minimumQualifyingBookingAmount': 25,
        'maximumReferrals': 0,
        'referrerBonus': 10,
        'referredBonus': {'discountPercent': 15},
        'currency': 'USD',
      },
      'receivedReferral': received,
      'summary': {
        'invitedCount': 3,
        'qualifiedCount': 1,
        'settledRewards': 10,
        'reversedRewards': 0,
        'currency': 'USD',
      },
    };

    ReferralsViewModel model(FakeDio dio) =>
        ReferralsViewModel(service: ReferralsService(dio));

    test('reads the program and what it has earned', () async {
      final ReferralOverview parsed = ReferralOverview.fromJson(overview());
      expect(parsed.enabled, isTrue);
      expect(parsed.policy.friendDiscountPercent, 15);
      expect(parsed.policy.referrerBonus, 10);
      expect(parsed.invitedCount, 3);
      expect(parsed.netRewards, 10);
      expect(parsed.wasInvited, isFalse);
    });

    test('a program that is off fetches nothing else', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/referrals/me': overview(enabled: false)},
      );
      final ReferralsViewModel vm = model(dio);
      await vm.load();
      expect(vm.overview!.enabled, isFalse);
      expect(dio.gets.where((g) => g.url.contains('history')), isEmpty);
    });

    test('a leaderboard that is off is simply absent', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/referrals/me': overview(),
          'api/referrals/history': _page(const []),
          'api/referrals/leaderboard': _http(404),
        },
      );
      final ReferralsViewModel vm = model(dio);
      await vm.load();
      expect(vm.leaderboard, isNull);
      expect(vm.failed, isFalse);
    });

    test('claiming a code uppercases it and re-reads the overview', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/referrals/me': overview(),
          'api/referrals/history': _page(const []),
          'api/referrals/leaderboard': _http(404),
        },
      );
      final ReferralsViewModel vm = model(dio);
      bool ok = false;
      vm.onSuccess = (_) => ok = true;
      expect(await vm.claim('  ltcabcdef12  '), isTrue);
      expect(dio.postBodies['api/referrals/claim'], {'code': 'LTCABCDEF12'});
      expect(ok, isTrue);
      expect(dio.gets.where((g) => g.url == 'api/referrals/me'), isNotEmpty);
    });

    test('an unknown code is refused with its own message', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/referrals/me': overview()},
        postRoutes: {'api/referrals/claim': _http(404)},
      );
      useAppTextLocale(AppLocale.english);
      final ReferralsViewModel vm = model(dio);
      expect(await vm.claim('LTCNOPE12345'), isFalse);
      expect(vm.claimError, appText.errReferralCodeNotFound);
    });

    test('a code too short never reaches the server', () async {
      final FakeDio dio = FakeDio(routes: {'api/referrals/me': overview()});
      final ReferralsViewModel vm = model(dio);
      expect(await vm.claim('abc'), isFalse);
      expect(dio.posts, isEmpty);
    });

    testWidgets('the screen shows the code and shares it', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final FakeDio dio = FakeDio(
        routes: {
          'api/referrals/me': overview(),
          'api/referrals/history': _page(const []),
          'api/referrals/leaderboard': _http(404),
        },
      );
      String? shared;
      await tester.pumpWidget(
        _host(
          ReferralsScreen(
            viewModel: model(dio),
            onShare: (String text) async => shared = text,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('LTC8A2F95C17B04D6E2'), findsOneWidget);
      expect(find.textContaining('15%'), findsOneWidget);
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(shared, contains('LTC8A2F95C17B04D6E2'));
    });
  });

  group('asking for a time that is not listed', () {
    final Tasker tasker = Tasker(
      id: '42',
      name: 'Marcus Jensen',
      profession: 'Electrician',
      title: 'Master Electrician',
      photoUrl: '',
      rating: 4.9,
      jobsDone: 1,
      reviewCount: 1,
      distanceKm: 1,
      hourlyRate: 45,
      isElite: false,
      eliteBadgeVisible: false,
      serviceSlug: 'electrician',
      availability: '',
      experienceYears: 1,
      about: '',
      skills: const [],
      certifications: const [],
    );

    BookingViewModel model() =>
        BookingViewModel(tasker: tasker, serviceName: 'Electrician');

    test('keeps the 24-hour start and a readable caption', () {
      final BookingViewModel vm = model();
      final DateTime tomorrow = DateTime.now().add(const Duration(days: 2));
      vm.setDate(tomorrow);

      expect(vm.setCustomTime(const TimeOfDay(hour: 19, minute: 30)), isTrue);

      expect(vm.isCustomTime, isTrue);
      expect(vm.timeSlot, '7:30 PM');
      expect(vm.slot, isNull);
    });

    test('a time already gone today is refused', () {
      final BookingViewModel vm = model();
      vm.setDate(DateTime.now());
      final DateTime past = DateTime.now().subtract(const Duration(hours: 1));
      // Only meaningful when an hour ago was still today.
      if (past.day != DateTime.now().day) return;
      expect(
        vm.setCustomTime(TimeOfDay(hour: past.hour, minute: past.minute)),
        isFalse,
      );
      // Nothing was chosen, so the form still cannot continue.
      expect(vm.isCustomTime, isFalse);
      expect(vm.timeSlot, isNull);
    });

    test('a requested time lets the form continue', () {
      final BookingViewModel vm = model();
      vm.setDate(DateTime.now().add(const Duration(days: 3)));
      vm.setCustomTime(const TimeOfDay(hour: 8, minute: 15));
      expect(vm.timeSlot, '8:15 AM');
    });
  });
}

void currencySpacingTests() {
  group('currency symbols', () {
    test('a lettered symbol gets a space before the amount', () {
      final Currency mad = Currency.fromJson({'code': 'MAD', 'symbol': 'MAD'});
      expect(mad.format(9), 'MAD 9');
      expect(mad.formatExact(117), 'MAD 117.00');
    });

    test('symbols that sit against the number are left alone', () {
      expect(Currency.fromJson({'code': 'USD', 'symbol': r'$'}).format(9), r'$9');
      expect(Currency.fromJson({'code': 'EUR', 'symbol': '€'}).format(9), '€9');
      expect(Currency.fromJson({'code': 'CAD', 'symbol': r'CA$'}).format(9), r'CA$9');
    });

    test('a symbol that already has its space does not get two', () {
      expect(
        Currency.fromJson({'code': 'AED', 'symbol': 'AED '}).format(9),
        'AED 9',
      );
    });

    test('a code looked up without a symbol still reads well', () {
      expect(Currency.fromCode('MAD').format(9), 'MAD 9');
    });
  });
}

void filterSliderCurrencyTests() {
  group('the price filter\'s currency', () {
    test('comes from the category\'s own rate limits, with no results at all', () {
      final home = homeModel(homeDio());
      home.openCategory(
        const ServiceCategory(
          id: '2',
          label: 'Cleaning',
          icon: Icons.cleaning_services_rounded,
          slug: 'cleaning',
          minimumHourlyRate: 5,
          maximumHourlyRate: 40,
          currencyCode: 'MAD',
          currencySymbol: 'MAD',
        ),
      );
      // Nothing has loaded, and the symbol is still the backend's, spaced.
      expect(home.currencySymbol, 'MAD ');
    });

    test('is never an assumed dollar sign when nothing is known', () {
      final home = homeModel(homeDio());
      expect(home.currencySymbol, isNot(r'$'));
      expect(home.currencySymbol, isEmpty);
    });
  });
}
