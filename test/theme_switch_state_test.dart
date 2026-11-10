import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Utils/app_theme.dart';
import 'package:latache/core/theme/page_backdrop.dart';
import 'package:latache/core/theme/palette_scope.dart';

int _inits = 0;

class _Probe extends StatefulWidget {
  const _Probe();
  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    _inits++; // a screen's initState is where it loads its data
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('switching light and dark does not rebuild the screens from scratch', (tester) async {
    _inits = 0;
    Widget app(ThemeMode mode) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          builder: (_, child) => PaletteScope(child: PageBackdrop(child: child!)),
          home: const _Probe(),
        );
    await tester.pumpWidget(app(ThemeMode.light));
    await tester.pumpWidget(app(ThemeMode.dark));
    await tester.pumpWidget(app(ThemeMode.light));
    expect(_inits, 1);
  });
}
