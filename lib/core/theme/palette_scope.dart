import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latache/Utils/app_theme.dart';
import 'package:latache/core/theme/app_palette.dart';

/// Keeps [AppPalette.current] equal to the palette of the theme on screen, and
/// repaints every screen when it changes.
///
/// The screens read their colours through `AppColor`, which reads
/// [AppPalette.current] rather than depending on the theme, so a change of
/// theme would otherwise leave already-built screens in the old colours. Put
/// it directly under `MaterialApp`, through `MaterialApp.builder`.
class PaletteScope extends StatefulWidget {
  const PaletteScope({super.key, required this.child});

  final Widget child;

  @override
  State<PaletteScope> createState() => _PaletteScopeState();
}

class _PaletteScopeState extends State<PaletteScope> {
  AppPalette? _shown;

  /// Marks everything below as needing a build, the way a hot reload does.
  void _rebuildBelow() {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
    AppPalette.current = palette;
    if (_shown != null && _shown != palette) _rebuildBelow();
    _shown = palette;
    // Every page opens with a terracotta header, in light and in dark, so the
    // clock and battery are white over it (dark icons vanished into the orange).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayFor(palette).copyWith(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: widget.child,
    );
  }
}
