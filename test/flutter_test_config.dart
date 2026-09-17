import 'dart:async';

import 'package:latache/core/notifications/push_notifications.dart';
import 'package:latache/core/realtime/realtime_service.dart';

/// Runs before every test file. The app-wide live connection is swapped for
/// one that never connects, so no test opens a socket or asks the network for
/// a realtime session just by signing in or building a view model; tests that
/// exercise realtime behaviour push events into it with `debugReceive`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  RealtimeService.shared = RealtimeService.inert();
  // Likewise push: no test asks Firebase for a token or registers a device.
  PushNotifications.shared = PushNotifications.inert();
  await testMain();
}
