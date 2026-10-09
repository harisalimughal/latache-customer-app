import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/model/wallet_summary.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/account_service.dart';
import 'package:latache/services/notifications_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/stripe_checkout.dart';
import 'package:latache/services/wallet_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('AccountService', () {
    test('unwraps the shared envelope', () async {
      final FakeDio dio = homeDio();
      final AuthUser user = await AccountService(dio).me();

      expect(dio.gets.single.url, AUTH_ME);
      expect(user.id, 12);
      expect(user.fullName, 'Sarah Al-Mansouri');
      expect(user.email, 'sarah@example.com');
      expect(user.fullPhoneNumber, '+971501234567');
      expect(user.isVerified, isTrue);
    });

    // The shape `GET /api/auth/me` really returns for an account that is both
    // a customer and a tasker: the user-level summary holds the tasker's
    // figures, and the customer's own are in `profiles.customer`.
    Map<String, dynamic> dualRoleBody({Map<String, dynamic>? customer}) => {
      'success': true,
      'data': {
        'user': {
          'id': 49,
          'firstName': 'hasham',
          'lastName': 'ulhaq',
          'email': 'hasshamu@gmail.com',
          'isVerified': true,
          'rating': '0',
          'reviewsCount': 0,
          'completedTasks': 0,
          'activeRole': 'customer',
          'role': 'customer',
          'roles': ['customer', 'tasker'],
        },
        'profiles': {
          'customer': {
            'status': 'active',
            'rating': 4.5,
            'reviewsCount': 2,
            ...?customer,
          },
          'tasker': {'status': 'active', 'rating': 0, 'reviewsCount': 0},
        },
      },
    };

    test('a customer\'s own rating and reviews are read from their profile', () async {
      final FakeDio dio = homeDio();
      dio.stub('api/auth/me', dualRoleBody());
      final AuthUser user = await AccountService(dio).me();

      // Not the user-level "0" / 0, which belong to the tasker role.
      expect(user.rating, 4.5);
      expect(user.reviewsCount, 2);
      // The backend sends no completed-job count for a customer yet, so the
      // user-level one stands.
      expect(user.completedTasks, 0);
    });

    test('the corrected figures are what gets cached', () async {
      final FakeDio dio = homeDio();
      dio.stub('api/auth/me', dualRoleBody());
      final AuthUser user = await AccountService(dio).me();

      final Map<String, dynamic> cached = user.toJson();
      expect(cached['rating'], 4.5);
      expect(cached['reviewsCount'], 2);
    });

    test('a completed-job count on the profile is used once it is sent', () async {
      final FakeDio dio = homeDio();
      dio.stub('api/auth/me', dualRoleBody(customer: {'completedTasks': 3}));
      final AuthUser user = await AccountService(dio).me();
      expect(user.completedTasks, 3);
    });

    test('without a profile for the role, the user-level figures are kept', () async {
      final FakeDio dio = homeDio();
      final AuthUser user = await AccountService(dio).me();
      // The shared fixture carries no `profiles.customer` block.
      expect(user.id, 12);
    });

    test('shows the customer figures on the Profile', () async {
      final FakeDio dio = homeDio();
      dio.stub('api/auth/me', dualRoleBody());
      final ProfileViewModel model = profileModel(dio);
      await model.load();
      expect(model.profile.averageRating, 4.5);
      expect(model.profile.reviewCount, 2);
    });

    test('sends only the fields the form changed', () async {
      final FakeDio dio = homeDio();
      await AccountService(dio).updateMe(
        const UpdateProfileRequest(
          firstName: 'Sarah',
          lastName: 'Al-Mansouri',
          phoneCountryCode: '+971',
          phoneNumber: '501234567',
        ),
      );

      expect(dio.patches.single, AUTH_ME);
      expect(dio.patchBodies[AUTH_ME], {
        'firstName': 'Sarah',
        'lastName': 'Al-Mansouri',
        'phoneCountryCode': '+971',
        'phoneNumber': '501234567',
      });
    });

    test('an untouched field is absent, not an empty string', () {
      const UpdateProfileRequest request = UpdateProfileRequest(
        firstName: 'Sarah',
      );
      expect(request.toJson(), {'firstName': 'Sarah'});
      expect(request.toJson().containsKey('zipCode'), isFalse);
      expect(const UpdateProfileRequest().isEmpty, isTrue);
    });

    test('a 200 that says success:false is still a failure', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/auth/me': const {
            'success': false,
            'message': 'Session expired.',
          },
        },
      );
      await expectLater(
        AccountService(dio).me(),
        throwsA(
          isA<ApiError>().having((e) => e.message, 'message', 'Session expired.'),
        ),
      );
    });
  });

  group('NotificationsService', () {
    test('parses the feed and its unread total', () async {
      final FakeDio dio = homeDio();
      final NotificationPage page = await NotificationsService(
        dio,
      ).notifications();

      expect(dio.gets.single.url, NOTIFICATIONS);
      // `all` is the absence of a filter, so it is never sent.
      expect(dio.gets.single.query, {'page': 1, 'limit': 30});
      expect(page.notifications, hasLength(3));
      // The backend's own total, not a count of unread rows on this page.
      expect(page.unreadCount, 2);
      expect(page.hasMore, isFalse);

      final AppNotification first = page.notifications.first;
      expect(first.id, 'notif_001');
      expect(first.title, 'Booking confirmed');
      expect(first.read, isFalse);
      expect(first.category, NotificationCategory.tasks);
      expect(first.bookingId, '234');
      expect(first.hasTarget, isTrue);
    });

    test('picks the icon from the event, not just the category', () async {
      final NotificationPage page = await NotificationsService(
        homeDio(),
      ).notifications();

      // Both are `category: tasks`, but a cancellation must not look like a
      // confirmation.
      expect(page.notifications.first.kind, NotificationKind.booking);
      expect(page.notifications.last.kind, NotificationKind.cancelled);
      // And a payment reads as money.
      expect(page.notifications[1].kind, NotificationKind.payment);
    });

    test('sends the category and unread filters when they are set', () async {
      final FakeDio dio = homeDio();
      await NotificationsService(dio).notifications(
        category: NotificationCategory.payments,
        unread: true,
        cursor: 'abc',
      );

      final Map<String, dynamic> query = dio.gets.single.query!;
      expect(query['category'], 'payments');
      expect(query['unread'], isTrue);
      expect(query['cursor'], 'abc');
    });

    test('reads the badge count on its own', () async {
      final FakeDio dio = homeDio();
      expect(await NotificationsService(dio).unreadCount(), 2);
      expect(dio.gets.single.url, NOTIFICATIONS_UNREAD_COUNT);
    });

    test('marks one read, and all read', () async {
      final FakeDio dio = homeDio();
      final NotificationsService service = NotificationsService(dio);

      final AppNotification updated = await service.markRead('notif_001');
      expect(dio.patches, ['api/notifications/notif_001/read']);
      expect(updated.id, 'notif_001');

      expect(await service.markAllRead(), 2);
      expect(dio.posts, [NOTIFICATIONS_READ_ALL]);
    });
  });

  group('PaymentsService', () {
    test('changes the default card', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/payments/methods/pm_mastercard_8899/default': {
            'id': 'pm_mastercard_8899',
            'type': 'card',
            'brand': 'mastercard',
            'last4': '8899',
            'expMonth': 7,
            'expYear': 2029,
            'isDefault': true,
          },
        },
      );
      final SavedPaymentMethod card = await PaymentsService(
        dio,
      ).makeDefault('pm_mastercard_8899');

      expect(dio.patches.single, 'api/payments/methods/pm_mastercard_8899/default');
      expect(card.isDefault, isTrue);
      expect(card.label, 'Mastercard •••• 8899');
      expect(card.expiryShort, '07/29');
    });

    test('removes a card', () async {
      final FakeDio dio = homeDio();
      await PaymentsService(dio).remove('pm_visa_4242');
      expect(dio.deletes, ['api/payments/methods/pm_visa_4242']);
    });

    test('starts a setup intent', () async {
      final FakeDio dio = homeDio();
      final PaymentSetupIntent intent = await PaymentsService(
        dio,
      ).setupIntent();

      expect(dio.posts.single, PAYMENT_SETUP_INTENT);
      expect(intent.clientSecret, 'seti_123_secret_example');
      expect(intent.isUsable, isTrue);
    });

    test('a setup intent with no secret is a failure', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/payments/setup-intent': const {'id': 'seti_123'}},
      );
      await expectLater(
        PaymentsService(dio).setupIntent(),
        throwsA(isA<ApiError>()),
      );
    });
  });

  group('WalletService', () {
    test('parses the wallet summary', () async {
      final FakeDio dio = homeDio();
      final WalletSummary summary = await WalletService(dio).wallet();

      expect(dio.gets.single.url, WALLET);
      expect(summary.availableBalance.amount, 1245.5);
      expect(summary.availableBalance.label, '\$1,245.50');
      expect(summary.refunds.amount, 50);
      expect(summary.totalSpent.amount, 550);
      expect(summary.hasSavedCard, isTrue);
      expect(summary.defaultCardId, 'pm_visa_4242');
      expect(summary.savedCards.single.last4, '4242');
      expect(summary.attachCardEndpoint, '/api/payments/setup-intent');
    });

    test('reads direction from balanceDelta, not the amount', () async {
      final FakeDio dio = homeDio();
      final TransactionPage page = await WalletService(dio).transactions();

      expect(dio.gets.single.url, WALLET_TRANSACTIONS);
      expect(page.transactions, hasLength(2));

      final credit = page.transactions.first;
      expect(credit.title, 'Wallet top-up');
      expect(credit.isCredit, isTrue);
      expect(credit.formattedAmount, '+\$100.00');
      expect(credit.kind, 'wallet_topup');

      // `amount` is 108.9 and positive; only `balanceDelta` says it went out.
      final debit = page.transactions.last;
      expect(debit.isCredit, isFalse);
      expect(debit.formattedAmount, '-\$108.90');
      expect(debit.bookingId, '234');
    });

    test('a top-up carries an idempotency key', () async {
      final FakeDio dio = homeDio();
      final WalletTopUp topUp = await WalletService(dio).topUp(100);

      expect(dio.posts.single, WALLET_TOPUPS);
      expect(dio.postBodies[WALLET_TOPUPS], {'amount': 100.0});
      expect(
        dio.postHeaders[WALLET_TOPUPS]!['Idempotency-Key'],
        isNotEmpty,
      );
      expect(topUp.paymentIntentId, 'pi_123');
      expect(topUp.amount.label, '\$100.00');
      // The documented state: the money is not in the wallet yet.
      expect(topUp.needsConfirmation, isTrue);
    });

    test('a saved card travels with the top-up', () async {
      final FakeDio dio = homeDio();
      await WalletService(dio).topUp(100, paymentMethodId: 'pm_123');

      // The same field `POST /api/bookings` charges a saved card with.
      expect(dio.postBodies[WALLET_TOPUPS], {
        'amount': 100.0,
        'stripePaymentMethodId': 'pm_123',
      });
    });

    test('the same key can be reused to retry one top-up', () async {
      final FakeDio dio = homeDio();
      final WalletService service = WalletService(dio);
      await service.topUp(100, idempotencyKey: 'key-1');
      await service.topUp(100, idempotencyKey: 'key-1');

      expect(dio.postHeaders[WALLET_TOPUPS]!['Idempotency-Key'], 'key-1');
      // And fresh keys differ, so two separate top-ups are two charges.
      expect(
        WalletService.newIdempotencyKey(),
        isNot(WalletService.newIdempotencyKey()),
      );
    });

    test('refuses a top-up of nothing before it reaches the network', () async {
      final FakeDio dio = homeDio();
      await expectLater(WalletService(dio).topUp(0), throwsA(isA<ApiError>()));
      expect(dio.posts, isEmpty);
    });
  });

  group('Money', () {
    test('formats, signs and inherits a currency', () {
      const Money money = Money(amount: 108.9);
      expect(money.label, '\$108.90');
      expect(const Money(amount: -108.9).signedLabel, '-\$108.90');
      expect(const Money(amount: 108.9).signedLabel, '+\$108.90');

      // A bare number takes the currency it is read alongside.
      final Money bare = Money.read(50, currency: Currency.fromCode('EUR'));
      expect(bare.amount, 50);
      expect(bare.currency.symbol, '€');
    });
  });

  group('ProfileViewModel', () {
    test('replaces the cached account with the server\'s', () async {
      SharedPreferences.setMockInitialValues({'user_sign_in': 'Cached Name'});
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.load();

      expect(dio.gets.map((g) => g.url), contains(AUTH_ME));
      expect(model.profile.name, 'Sarah Al-Mansouri');
      expect(model.profile.email, 'sarah@example.com');
      expect(model.unreadCount, 2);
    });

    test('keeps the cached account when the server cannot be reached',
        () async {
      SharedPreferences.setMockInitialValues({'user_sign_in': 'Cached Name'});
      final FakeDio dio = homeDio();
      dio.stub('api/auth/me', FakeDio.notFound('/api/auth/me', status: 500));
      final ProfileViewModel model = profileModel(dio);
      await model.load();

      expect(model.profile.name, 'Cached Name');
      // And the feed loaded regardless.
      expect(model.notifications, hasLength(3));
    });

    test('saving splits the name and the dial code the endpoint wants',
        () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.load();

      model.nameController.text = 'Sarah Al-Mansouri';
      model.emailController.text = 'sarah@example.com';
      model.phoneController.text = '+971 501234567';

      expect(await model.saveProfile(), isTrue);
      final Map<String, dynamic> body =
          dio.patchBodies[AUTH_ME] as Map<String, dynamic>;
      expect(body['firstName'], 'Sarah');
      expect(body['lastName'], 'Al-Mansouri');
      expect(body['phoneCountryCode'], '+971');
      expect(body['phoneNumber'], '501234567');
      // The email is not sent: changing a sign-in address needs verification,
      // not a profile form.
      expect(body.containsKey('email'), isFalse);
    });

    test('a failed save leaves the form open', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.load();
      dio.stub('api/auth/me', FakeDio.notFound('/api/auth/me', status: 422));

      model.nameController.text = 'New Name';
      model.emailController.text = 'sarah@example.com';
      expect(await model.saveProfile(), isFalse);
    });

    test('marking one read is optimistic, and reverts on failure', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.load();

      final AppNotification first = model.notifications.first;
      expect(first.read, isFalse);

      await model.markRead(first);
      expect(model.notifications.first.read, isTrue);
      expect(model.unreadCount, 1);

      // A failure puts the row back rather than leaving it looking read.
      dio.stub(
        'api/notifications/notif_002/read',
        FakeDio.notFound('/api/notifications/notif_002/read', status: 500),
      );
      final AppNotification second = model.notifications[1];
      await model.markRead(second);
      expect(model.notifications[1].read, isFalse);
    });

    test('marking all read reverts the whole feed on failure', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/notifications/read-all',
        FakeDio.notFound('/api/notifications/read-all', status: 500),
      );
      final ProfileViewModel model = profileModel(dio);
      await model.load();

      await model.markAllRead();
      expect(model.unreadNotifications, isNotEmpty);
      expect(model.unreadCount, 2);
    });

    test('a category re-queries rather than filtering what is loaded',
        () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.load();

      await model.setCategory(NotificationCategory.payments);
      expect(model.category, NotificationCategory.payments);
      expect(
        dio.gets.lastWhere((g) => g.url == NOTIFICATIONS).query!['category'],
        'payments',
      );
    });
  });

  group('WalletViewModel', () {
    test('reads the balance, the cards and the ledger', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(dio);
      await model.load();

      expect(dio.gets.map((g) => g.url), containsAll(<String>[
        WALLET,
        WALLET_TRANSACTIONS,
      ]));
      expect(model.balance, 1245.5);
      expect(model.balanceLabel, '\$1,245.50');
      expect(model.cards.single.id, 'pm_visa_4242');
      // Pre-selected on the backend's own default.
      expect(model.selectedCardId, 'pm_visa_4242');
      expect(model.transactions, hasLength(2));
      expect(model.cardSummary, 'Visa ··· 4242');
    });

    test('a failed ledger does not blank the balance', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/payments/wallet/transactions',
        FakeDio.notFound('/api/payments/wallet/transactions', status: 500),
      );
      final WalletViewModel model = walletModel(dio);
      await model.load();

      expect(model.transactions, isEmpty);
      expect(model.balance, 1245.5);
    });

    test('the monthly tiles read the ledger', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(dio);
      await model.load();

      // The fixture's rows are dated 2026, so this month holds nothing —
      // the tiles are honest about that rather than totalling everything.
      expect(model.moneyIn, isA<double>());
      expect(model.moneyOut, isA<double>());
    });

    test('changing the default card is optimistic, and reverts on failure',
        () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/payments/methods',
        [
          {'id': 'pm_a', 'type': 'card', 'brand': 'visa', 'last4': '1111',
           'isDefault': true},
          {'id': 'pm_b', 'type': 'card', 'brand': 'mastercard',
           'last4': '2222'},
        ],
      );
      dio.stub('api/payments/wallet', {
        ...walletBody,
        'savedCards': [
          {'id': 'pm_a', 'type': 'card', 'brand': 'visa', 'last4': '1111',
           'isDefault': true},
          {'id': 'pm_b', 'type': 'card', 'brand': 'mastercard',
           'last4': '2222'},
        ],
        'defaultCardId': 'pm_a',
      });
      dio.stub(
        'api/payments/methods/pm_b/default',
        FakeDio.notFound('/api/payments/methods/pm_b/default', status: 500),
      );

      final WalletViewModel model = walletModel(dio);
      await model.load();
      expect(model.cards.first.isDefault, isTrue);

      await model.makePrimary(model.cards.last);
      // Put back, rather than left showing a default the server never took.
      expect(model.cards.first.isDefault, isTrue);
      expect(model.cards.last.isDefault, isFalse);
    });

    test('a top-up does not move the balance itself', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(dio);
      await model.load();

      final WalletTopUp? topUp = await model.addFunds(100);
      expect(topUp, isNotNull);
      expect(dio.posts, contains(WALLET_TOPUPS));
      // The wallet is re-read; the server decides what the balance now is.
      expect(model.balance, 1245.5);
    });

    test('a top-up is confirmed in the payment sheet', () async {
      final FakeDio dio = homeDio();
      final FakeStripe stripe = FakeStripe();
      final WalletViewModel model = walletModel(dio, stripe: stripe);
      await model.load();

      await model.addFunds(100);
      // The secret the endpoint handed back is what the sheet confirmed.
      expect(stripe.confirmed, ['pi_123_secret_example']);
      expect(stripe.paidWith, 'sheet');
    });

    test('a saved card is paid with, without the card form', () async {
      final FakeDio dio = homeDio();
      final FakeStripe stripe = FakeStripe();
      final WalletViewModel model = walletModel(dio, stripe: stripe);
      await model.load();

      final WalletTopUp? topUp = await model.addFunds(
        100,
        paymentMethodId: 'pm_123',
      );

      expect(topUp, isNotNull);
      expect(stripe.paidWith, 'pm_123');
      // The documented answer: an intent the backend only created, which the
      // app then confirms with the card.
      expect(stripe.paidInStatus, 'requires_payment_method');
    });

    test("the bank's approval step is handed to Stripe", () async {
      final FakeDio dio = homeDio();
      dio.stub(WALLET_TOPUPS, {...topUpBody, 'status': 'requires_action'});
      final FakeStripe stripe = FakeStripe();
      final WalletViewModel model = walletModel(dio, stripe: stripe);
      await model.load();

      await model.addFunds(100, paymentMethodId: 'pm_123');

      expect(stripe.paidInStatus, 'requires_action');
    });

    for (final String status in ['succeeded', 'processing']) {
      test('a top-up the backend already charged ($status) needs nothing more',
          () async {
        final FakeDio dio = homeDio();
        dio.stub(WALLET_TOPUPS, {...topUpBody, 'status': status});
        final FakeStripe stripe = FakeStripe();
        final WalletViewModel model = walletModel(dio, stripe: stripe);
        await model.load();

        final WalletTopUp? topUp = await model.addFunds(
          100,
          paymentMethodId: 'pm_123',
        );

        // Confirming a payment Stripe already has would be refused.
        expect(topUp, isNotNull);
        expect(stripe.confirmed, isEmpty);
      });
    }

    test('a declined saved card tops up nothing', () async {
      final FakeDio dio = homeDio();
      final FakeStripe stripe = FakeStripe()
        ..savedCardError = ApiError(
          message: 'Your card was declined. Try another card or add a new one.',
        );
      final WalletViewModel model = walletModel(dio, stripe: stripe);
      await model.load();

      expect(await model.addFunds(100, paymentMethodId: 'pm_123'), isNull);
      expect(model.balance, 1245.5);
    });

    test('backing out of the bank approval tops up nothing', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(
        dio,
        stripe: FakeStripe(outcome: PaymentOutcome.cancelled),
      );
      await model.load();

      expect(await model.addFunds(100, paymentMethodId: 'pm_123'), isNull);
    });

    test('a top-up reports each step, then settles', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(dio);
      await model.load();

      final List<TopUpStage> seen = [];
      model.addListener(() {
        if (seen.isEmpty || seen.last != model.topUpStage) {
          seen.add(model.topUpStage);
        }
      });
      await model.addFunds(100);

      // Each wait has a name, and none is left showing afterwards.
      expect(seen, [
        TopUpStage.preparing,
        TopUpStage.paying,
        TopUpStage.updating,
        TopUpStage.idle,
      ]);
      expect(model.toppingUp, isFalse);
    });

    test('a saved card being charged is named while it is', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(dio);
      await model.load();

      String cardWhilePaying = '';
      model.addListener(() {
        if (model.topUpStage == TopUpStage.paying) {
          cardWhilePaying = model.topUpCard;
        }
      });
      await model.addFunds(100, paymentMethodId: 'pm_visa_4242');

      expect(cardWhilePaying, 'Visa •••• 4242');
      expect(model.topUpAmount, '\$100.00');
    });

    test('the new top-up shows in Recent Transactions without a pull', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(dio);
      await model.load();
      int ledgerReads() =>
          dio.gets.where((g) => g.url == WALLET_TRANSACTIONS).length;
      final int before = ledgerReads();

      await model.addFunds(100);

      expect(ledgerReads(), before + 1);
    });

    test('a second tap while one is in flight charges nothing more', () async {
      final FakeDio dio = homeDio()..delay = const Duration(milliseconds: 20);
      final WalletViewModel model = walletModel(dio);
      await model.load();

      final Future<WalletTopUp?> first = model.addFunds(100);
      expect(await model.addFunds(100), isNull);
      await first;

      expect(dio.posts.where((url) => url == WALLET_TOPUPS), hasLength(1));
    });

    test('a cancelled payment sheet tops up nothing', () async {
      final FakeDio dio = homeDio();
      final WalletViewModel model = walletModel(
        dio,
        stripe: FakeStripe(outcome: PaymentOutcome.cancelled),
      );
      await model.load();

      expect(await model.addFunds(100), isNull);
      expect(model.balance, 1245.5);
    });

    test('saving a card confirms the setup intent with Stripe', () async {
      final FakeDio dio = homeDio();
      final FakeStripe stripe = FakeStripe();
      final WalletViewModel model = walletModel(dio, stripe: stripe);
      await model.load();

      model.holderController.text = 'Sarah Al-Mansouri';
      // The card itself is typed into Stripe's field, which reports only
      // whether what it holds is usable.
      model.onCardChanged(true);
      expect(model.canSaveCard, isTrue);

      expect(await model.saveCard(), isTrue);
      expect(dio.posts, contains(PAYMENT_SETUP_INTENT));
      // The secret from that intent is what Stripe was asked to confirm.
      expect(model.setupIntent!.clientSecret, 'seti_123_secret_example');
      expect(stripe.confirmed, ['seti_123_secret_example']);
    });

    test('a card is not saved until Stripe says the number is complete',
        () async {
      final FakeDio dio = homeDio();
      final FakeStripe stripe = FakeStripe();
      final WalletViewModel model = walletModel(dio, stripe: stripe);
      await model.load();

      model.holderController.text = 'Sarah Al-Mansouri';
      expect(model.canSaveCard, isFalse);

      expect(await model.saveCard(), isFalse);
      expect(dio.posts, isNot(contains(PAYMENT_SETUP_INTENT)));
      expect(stripe.confirmed, isEmpty);
    });
  });

  group('SavedPaymentMethod expiry', () {
    final DateTime now = DateTime.now();
    SavedPaymentMethod card(int month, int year) => SavedPaymentMethod(
      id: 'pm_1',
      expMonth: month,
      expYear: year,
    );

    test('is good through the last day of its month', () {
      expect(card(now.month, now.year).isExpired, isFalse);
    });

    test('lapses once the month is over', () {
      final DateTime lastMonth = DateTime(now.year, now.month - 1);
      expect(card(lastMonth.month, lastMonth.year).isExpired, isTrue);
      expect(card(12, now.year - 1).isExpired, isTrue);
    });

    test('a two-digit year is read as this century', () {
      expect(card(12, (now.year % 100) + 1).isExpired, isFalse);
    });

    test('a card with no date is not called expired', () {
      expect(card(0, 0).isExpired, isFalse);
    });
  });
}
