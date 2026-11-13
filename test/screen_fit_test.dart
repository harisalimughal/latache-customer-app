// A narrow phone is laid out like a regular one and scaled to fit; regular
// phones are left alone.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/screen_fit.dart';

void main() {
  test('only screens narrower than the design width are scaled', () {
    expect(ScreenFit.scaleFor(412), 1);
    expect(ScreenFit.scaleFor(400), 1);
    expect(ScreenFit.scaleFor(360), closeTo(0.9, 0.001));
    expect(ScreenFit.scaleFor(280), ScreenFit.minScale, reason: 'never smaller than readable');
  });

  testWidgets('a 360-wide phone gets the 400-wide layout, and taps still land', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late double seenWidth;
    int taps = 0;
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => ScreenFit(child: child!),
      home: Builder(
        builder: (context) {
          seenWidth = MediaQuery.sizeOf(context).width;
          return Scaffold(
            body: Row(
              children: [
                // Exactly the design width: overflows unless the layout is 400 wide.
                SizedBox(
                  width: 400,
                  height: 80,
                  child: ElevatedButton(onPressed: () => taps++, child: const Text('Go')),
                ),
              ],
            ),
          );
        },
      ),
    ));

    expect(seenWidth, closeTo(400, 0.01));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Go'));
    expect(taps, 1);
  });

  testWidgets('a regular phone is left as it is', (tester) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late double seenWidth;
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => ScreenFit(child: child!),
      home: Builder(builder: (context) {
        seenWidth = MediaQuery.sizeOf(context).width;
        return const SizedBox();
      }),
    ));
    expect(seenWidth, 412);
  });
}
