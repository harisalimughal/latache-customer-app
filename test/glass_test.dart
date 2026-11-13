// Cards on the five tab pages are frosted glass; everywhere else they stay solid.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/app_theme.dart';
import 'package:latache/Utils/glass.dart';

Widget _host(Widget child) => MaterialApp(theme: AppTheme.light, home: Scaffold(body: child));

void main() {
  testWidgets('a card on a glass page blurs what is behind it', (tester) async {
    await tester.pumpWidget(_host(const GlassPage(child: Center(child: SoftCard(child: SizedBox(width: 120, height: 40))))));
    expect(find.byType(GlassSurface), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card elsewhere stays solid', (tester) async {
    await tester.pumpWidget(_host(const Center(child: SoftCard(child: SizedBox(width: 120, height: 40)))));
    expect(find.byType(GlassSurface), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('a card with its own colour keeps it, even on a glass page', (tester) async {
    await tester.pumpWidget(_host(GlassPage(
      child: Center(child: SoftCard(color: Colors.red, child: const SizedBox(width: 120, height: 40))),
    )));
    expect(find.byType(GlassSurface), findsNothing);
  });
}
