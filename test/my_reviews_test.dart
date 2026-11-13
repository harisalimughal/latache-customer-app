// Profile → My Reviews: what taskers wrote about the customer, with the stars
// counted and usable as a filter, and the reviews the customer wrote, which
// can be changed or removed.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Profile/view/my_reviews_screen.dart';
import 'package:latache/Profile/view_model/my_reviews_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/services/reviews_service.dart';

import 'support/fake_dio.dart';

Map<String, dynamic> _review(String id, int rating, {String author = 'Marcus Jensen', String comment = ''}) => {
  'id': id,
  'bookingId': '23$id',
  'rating': rating,
  'comment': comment,
  'author': {'id': 't$id', 'name': author, 'avatar': 'https://example.test/$id.jpg', 'role': 'tasker'},
  'recipient': {'id': 'c1', 'name': 'Sara Mansouri', 'avatar': '', 'role': 'customer'},
  'canEdit': false,
  'createdAt': '2026-11-10T09:00:00.000Z',
};

FakeDio _dio() {
  final FakeDio dio = FakeDio();
  dio.stub('api/reviews', (Map<String, dynamic>? query) {
    final int? stars = query?['rating'] as int?;
    final bool given = query?['view'] == 'given';
    final List<Map<String, dynamic>> all = given
        ? [
            {
              ..._review('9', 4, comment: 'Quick and tidy'),
              'author': {'id': 'c1', 'name': 'Sara Mansouri'},
              'recipient': {'id': 't9', 'name': 'Omar Haddad', 'avatar': ''},
              'canEdit': true,
            },
          ]
        : [
            _review('1', 5, comment: 'Clear instructions, on time.'),
            _review('2', 5),
            _review('3', 4, author: 'Lina Benali'),
          ];
    final List<Map<String, dynamic>> items = [
      for (final r in all)
        if (stars == null || r['rating'] == stars) r,
    ];
    return {
      'averageRating': given ? 4 : 4.7,
      'items': items,
      'page': 1,
      'limit': 20,
      'totalItems': items.length,
      'totalPages': 1,
    };
  });
  return dio;
}

Widget _host(FakeDio dio) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocale.supportedLocales,
  home: MyReviewsScreen(viewModel: MyReviewsViewModel(reviews: ReviewsService(dio))),
);

void main() {
  testWidgets('about me shows the average, the stars counted, and who wrote what', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(_dio()));
    await tester.pumpAndSettle();

    expect(find.text('4.7'), findsOneWidget);
    expect(find.text('3 reviews'), findsOneWidget);
    expect(find.text('Marcus Jensen'), findsNWidgets(2));
    expect(find.text('Clear instructions, on time.'), findsOneWidget);
    expect(find.text('View task'), findsNWidgets(3));
    expect(tester.takeException(), isNull);

    // Tapping the four-star row keeps only that review; again shows them all.
    await tester.tap(find.byKey(const ValueKey('breakdown-4')));
    await tester.pumpAndSettle();
    expect(find.text('Lina Benali'), findsOneWidget);
    expect(find.text('Marcus Jensen'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('breakdown-4')));
    await tester.pumpAndSettle();
    expect(find.text('Marcus Jensen'), findsNWidgets(2));
  });

  testWidgets('a review the customer wrote can be deleted', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeDio dio = _dio();

    await tester.pumpWidget(_host(dio));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I wrote'));
    await tester.pumpAndSettle();

    expect(find.text('You reviewed'), findsOneWidget);
    expect(find.text('Omar Haddad'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget, reason: 'the actions are on the card, not in a menu');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete review'));
    await tester.pumpAndSettle();

    expect(dio.deletes, contains('api/reviews/9'));
    expect(find.text('Omar Haddad'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
  });
}
