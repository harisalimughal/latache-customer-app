import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Utils/app_surfaces.dart';

void main() {
  testWidgets('centres inside a start-aligned column, as every page uses it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
        home: const Scaffold(
          body: Column(
            // The shape every list screen in this app wraps it in.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Deliberately short. A long message is wide enough to fill the
              // row on its own, which would hide the very bug this guards.
              EmptyStateBox(
                icon: Icons.event_available_outlined,
                message: 'No tasks',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final double pageCentre = tester.getSize(find.byType(Scaffold)).width / 2;
    // Both the icon bubble and the message sit on the page's centre line.
    expect(
      tester.getCenter(find.byIcon(Icons.event_available_outlined)).dx,
      moreOrLessEquals(pageCentre, epsilon: 0.5),
    );
    expect(
      tester.getCenter(find.text('No tasks')).dx,
      moreOrLessEquals(pageCentre, epsilon: 0.5),
    );
    expect(tester.takeException(), isNull);
  });
}
