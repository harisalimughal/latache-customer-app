// The backend writes booking-activity cards into the chat (kind "system"):
// payment, the tasker on the way, completed, invoice… The customer sees each
// as a card, never as a bubble they seem to have sent themselves, and can rate
// the tasker straight from the "Job completed" card.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Messages/model/activity_card.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/widgets/activity_card_view.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/services/reviews_service.dart';

import 'support/fake_dio.dart';

Map<String, dynamic> _system(Map<String, dynamic> event) => {
  'id': 'm9',
  'conversationId': 'c1',
  'senderId': '7',
  // The backend files cards under the customer, so the customer's app is told
  // the card is "theirs". It must still not be drawn as their bubble.
  'isMine': true,
  'body': 'Job completed (B-0175)',
  'kind': 'system',
  'event': event,
  'attachments': const [],
  'createdAt': '2026-11-26T09:30:00.000Z',
};

const Map<String, dynamic> _completed = {
  'v': 1,
  'event': 'completed',
  'tone': 'success',
  'title': 'Job completed',
  'bookingId': 175,
  'bookingRef': 'B-0175',
  'rows': [
    {'label': 'Service', 'value': 'Plumbing'},
    {'label': 'When', 'value': '2026-11-27 09:00 - 11:00'},
  ],
  'action': {'kind': 'review', 'label': 'Rate your tasker'},
};

class _FakeReviews extends ReviewsService {
  _FakeReviews({this.existing}) : super(FakeDio());

  final TaskReview? existing;
  int lookups = 0;

  @override
  Future<TaskReview?> forBooking(String bookingId) async {
    lookups++;
    return existing;
  }
}

Future<void> _show(
  WidgetTester tester,
  ActivityCard card, {
  ReviewsService? reviews,
  Size size = const Size(400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ActivityCardView(
            card: card,
            at: DateTime(2026, 11, 26, 9, 30),
            taskerName: 'Atif',
            reviews: reviews,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  test('a system message carries its card; a typed one does not', () {
    final ChatMessage card = ChatMessage.fromJson(_system(_completed));
    expect(card.isActivity, isTrue);
    expect(card.activity!.event, ActivityEvent.completed);
    expect(card.activity!.actionKind, 'review');
    expect(card.copyWith(readAt: DateTime.now()).activity, isNotNull);

    expect(
      ChatMessage.fromJson({..._system(_completed), 'kind': 'user'}).isActivity,
      isFalse,
    );
  });

  testWidgets('"Job completed": its details and a button to rate the tasker', (
    tester,
  ) async {
    await _show(tester, ActivityCard.fromMessage(_system(_completed))!);
    expect(find.text('Job completed'), findsOneWidget);
    expect(find.textContaining('B-0175'), findsOneWidget);
    expect(find.text('Plumbing'), findsOneWidget);
    expect(find.text('Rate your tasker'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rating opens the review sheet', (tester) async {
    final _FakeReviews reviews = _FakeReviews();
    await _show(
      tester,
      ActivityCard.fromMessage(_system(_completed))!,
      reviews: reviews,
    );
    await tester.tap(find.text('Rate your tasker'));
    // The button's dots keep moving while the sheet is up, so the screen is
    // given time rather than waited on to settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(reviews.lookups, 1, reason: 'an earlier review is looked for first');
    expect(find.text('Submit review'), findsOneWidget);
  });

  testWidgets('an earlier review opens ready to update', (tester) async {
    final _FakeReviews reviews = _FakeReviews(
      existing: TaskReview(
        id: 'r1',
        taskerName: 'Atif',
        service: 'Plumbing',
        rating: 4,
        comment: 'Good',
        createdAt: DateTime(2026, 11, 26),
        bookingId: '175',
      ),
    );
    await _show(
      tester,
      ActivityCard.fromMessage(_system(_completed))!,
      reviews: reviews,
    );
    await tester.tap(find.text('Rate your tasker'));
    // The button's dots keep moving while the sheet is up, so the screen is
    // given time rather than waited on to settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Update review'), findsOneWidget);
  });

  testWidgets('a payment shows the total in its own band', (tester) async {
    await _show(
      tester,
      ActivityCard.fromMessage(
        _system({
          'event': 'payment',
          'bookingId': 175,
          'rows': [
            {'label': 'Method', 'value': 'Card'},
            {'label': 'Total', 'value': 'MAD 450.00'},
          ],
        }),
      )!,
    );
    expect(find.text('Total paid'), findsOneWidget);
    expect(find.text('MAD 450.00'), findsOneWidget);
    expect(find.text('Rate your tasker'), findsNothing);
  });

  testWidgets('an invoice card offers the PDF', (tester) async {
    await _show(
      tester,
      ActivityCard.fromMessage(
        _system({
          'event': 'invoice',
          'bookingId': 175,
          'rows': [
            {'label': 'Invoice', 'value': 'INV-0042'},
          ],
          'action': {'kind': 'invoice', 'invoiceId': 'inv_9'},
        }),
      )!,
    );
    expect(find.text('View PDF'), findsOneWidget);
  });

  testWidgets('fits a narrow phone', (tester) async {
    await _show(
      tester,
      ActivityCard.fromMessage(_system(_completed))!,
      size: const Size(320, 900),
    );
    expect(tester.takeException(), isNull);
  });
}
