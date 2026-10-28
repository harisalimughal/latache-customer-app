import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// One line per step of a call, in `adb logcat` — `log()` never reaches it —
/// so a call that fails on a phone can be followed afterwards:
/// `adb logcat | grep CallTrace`.
void callTrace(String message) {
  if (_underTest) return;
  debugPrint('[CallTrace] $message');
}

/// The few frames that called the step being traced — what closed a call.
String callers() => StackTrace.current
    .toString()
    .split('\n')
    .skip(2)
    .take(4)
    .map((frame) => frame.replaceAll(RegExp(r'\s+'), ' ').trim())
    .join(' <- ');

final bool _underTest = Platform.environment.containsKey('FLUTTER_TEST');
