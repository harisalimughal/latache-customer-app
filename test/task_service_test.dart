import 'package:flutter/widgets.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/services/task_service.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';
import 'support/task_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  group('booking statuses', () {
    test('every live status the backend sends is read, not folded away', () {
      expect(BookingStatusX.from('en_route'), BookingStatus.enRoute);
      expect(BookingStatusX.from('arrived'), BookingStatus.arrived);
      expect(
        BookingStatusX.from('awaiting_customer_approval'),
        BookingStatus.awaitingApproval,
      );
      for (final BookingStatus status in [
        BookingStatus.enRoute,
        BookingStatus.arrived,
        BookingStatus.inProgress,
        BookingStatus.awaitingApproval,
      ]) {
        expect(status.isActive, isTrue, reason: status.name);
        expect(BookingStatusX.from(status.apiValue), status);
      }
      expect(BookingStatus.enRoute.label, 'On the Way');
    });

    test('the reminder speaks to each live stage', () {
      TaskReminder reminder(String status) => TaskReminder.fromBooking(
        Booking.fromJson(bookingItem(status: status)),
      );
      expect(reminder('en_route').headline(_en), 'Marcus is on the way');
      expect(reminder('arrived').headline(_en), 'Marcus has arrived');
      expect(reminder('awaiting_customer_approval').badge(_en), 'Ready for Review');
      expect(reminder('en_route').canTrack, isTrue);
    });
  });

  group('TaskService', () {
    test('reads navigation, timer and verification', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings/234/navigation': navigationBody(),
          'api/bookings/234/timer': timerBody(elapsedSeconds: 90),
          'api/bookings/234/work-verification': workVerificationBody(),
        },
      );
      final TaskService service = TaskService(dio);

      final BookingNavigation nav = await service.navigation('234');
      expect(nav.hasDestination, isTrue);
      expect(nav.tasker?.latitude, 25.2);

      final TaskTimer timer = await service.timer('234');
      expect(timer.isRunning, isTrue);
      expect(
        timer.elapsedAt(timer.fetchedAt.add(const Duration(seconds: 10))),
        const Duration(seconds: 100),
      );

      final WorkVerificationState state = await service.workVerification('234');
      expect(state.canIssueStartCode, isTrue);
      expect(state.canIssueCompletionCode, isFalse);
    });

    test('generates the start and completion codes', () async {
      final FakeDio dio = FakeDio(
        postRoutes: {
          'api/bookings/234/work/start-code': codeBody(code: '111222'),
          'api/bookings/234/work/completion-code': codeBody(code: '333444'),
        },
      );
      final TaskService service = TaskService(dio);

      final WorkCode start = await service.startCode('234');
      expect(start.code, '111222');
      expect(start.purpose, WorkCodePurpose.start);
      expect(start.isExpiredAt(DateTime.now()), isFalse);
      expect((await service.completionCode('234')).code, '333444');
    });

    test('approving completion returns the booking and payment', () async {
      final FakeDio dio = FakeDio(
        postRoutes: {
          'api/bookings/234/complete': {
            'booking': bookingItem(status: 'completed'),
            'payment': {
              'bookingId': 234,
              'status': 'requires_action',
              'clientSecret': 'pi_1_secret',
            },
          },
        },
      );
      final result = await TaskService(dio).approveCompletion('234');
      expect(result.booking?.status, BookingStatus.completed);
      expect(result.payment.needsCustomerAction, isTrue);
    });

    test('sends extend, tip, reschedule and proposal answers', () async {
      final FakeDio dio = FakeDio(
        postRoutes: {
          'api/bookings/234/extend': {'authorizedDurationMinutes': 150},
          'api/bookings/234/reschedule-proposals/prop-1/respond': proposalBody(
            status: 'accepted',
          ),
          'api/bookings/234/reschedule': bookingItem(status: 'pending'),
          'api/payments/bookings/234/retry': {'status': 'processing'},
        },
      );
      final TaskService service = TaskService(dio);

      expect(await service.extend('234', minutes: 30), 150);
      expect(dio.postBodies['api/bookings/234/extend'], {'minutes': 30});

      await service.updateTip('234', tipAmount: 5.555);
      expect(dio.patchBodies['api/bookings/234/billing'], {'tipAmount': 5.55});

      final Booking? moved = await service.reschedule(
        '234',
        date: '2026-12-20',
        time: '14:00',
      );
      expect(moved?.status, BookingStatus.pending);
      expect(dio.postBodies['api/bookings/234/reschedule'], {
        'date': '2026-12-20',
        'time': '14:00',
      });

      final RescheduleProposal answered = await service.respondToProposal(
        '234',
        'prop-1',
        accept: true,
      );
      expect(answered.status, 'accepted');
      expect(
        dio.postBodies['api/bookings/234/reschedule-proposals/prop-1/respond'],
        {'accept': true},
      );

      expect((await service.retryPayment('234', paymentMethodId: 'pm_2')).status,
          'processing');
      expect(dio.postBodies['api/payments/bookings/234/retry'], {
        'paymentMethodId': 'pm_2',
      });
    });

    test('reads the booking payment state', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/payments/bookings/234': paymentStateBody(
            status: 'review_required_duration_exceeded',
            total: null,
          ),
        },
      );
      final BookingPaymentState payment = await TaskService(dio).payment('234');
      expect(payment.needsDurationReview, isTrue);
      expect(payment.isPaid, isFalse);
      expect(payment.totalChargedAmount, isNull);
    });
  });
}
