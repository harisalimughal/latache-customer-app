import 'package:flutter/material.dart';

/// Gives every scroll view in the app Android's end-of-list behaviour, on
/// every platform.
///
/// iOS defaults to [BouncingScrollPhysics], which lets a list drag past its
/// ends — and whatever is painted behind it shows through the gap. Under the
/// terracotta dashboard header that reads as a pale band tearing loose from
/// the panel, which is the bug this fixes. Android clamps at the ends and
/// stretches the content instead, so nothing behind the list is ever exposed.
///
/// Pinning both halves here rather than on each `ListView` means a screen only
/// has to say whether it scrolls, never how. Screens that pass their own
/// physics (`AlwaysScrollableScrollPhysics`, so the pull-to-refresh works on a
/// short page) still land on these: Flutter applies a widget's physics *on top
/// of* the behaviour's rather than in place of them.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();

  // The default only draws this on Android; drawing it everywhere is what
  // makes an iPhone overscroll look like the one the app was designed against.
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => StretchingOverscrollIndicator(
    axisDirection: details.direction,
    clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
    child: child,
  );
}
