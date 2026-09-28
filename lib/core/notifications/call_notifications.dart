import 'dart:convert';
import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/conversations_service.dart';

/// What the app draws for a push that arrives with no screen to show it on.
///
/// The backend sends **data-only** pushes on purpose, which means the system
/// draws nothing by itself: without this, a notification that arrives while the
/// app is in the background or closed is never seen. Everything here therefore
/// runs in the background isolate too, which is why it is plain top-level code
/// with no dependency on the app's view models.
///
/// Calls get their own treatment. A ringing call is not a banner to be read
/// later: it is shown full screen over the lock screen, rings with the
/// ringtone stream, cannot be swiped away, and carries Accept and Decline —
/// and it stops ringing on its own when the call is no longer live.
class CallNotifications {
  const CallNotifications._();

  /// Bookings, messages, everything that is not a call.
  static const AndroidNotificationChannel defaultChannel =
      AndroidNotificationChannel(
        'latache_default',
        'Latache',
        description: 'Bookings, messages and updates',
        importance: Importance.high,
      );

  /// Its own channel so it can ring like a call — and so the customer can
  /// silence calls without silencing everything else.
  static const AndroidNotificationChannel callChannel =
      AndroidNotificationChannel(
        'latache_calls',
        'Incoming calls',
        description: 'Rings when your tasker calls you',
        importance: Importance.max,
        audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
      );

  /// One ringing call at a time, and a fixed id so any of them — the answer,
  /// the caller hanging up, the ring timing out — can take it down again.
  static const int ringingId = 770001;

  static const String acceptAction = 'call_accept';
  static const String declineAction = 'call_decline';

  /// Marks a payload as "the customer already chose to answer", so the call
  /// screen the app opens on picks up rather than asking again.
  static const String acceptedKey = 'latacheCallAccepted';

  /// `incoming_voice_call` / `incoming_video_call`.
  static bool isIncomingCall(Map<String, dynamic> data) {
    final String type = '${data['type'] ?? ''}';
    return type.startsWith('incoming_') && type.endsWith('_call');
  }

  /// A call that is over — it rang out, or the caller gave up — and so a
  /// phone still ringing for it should stop.
  ///
  /// `call_ended` is the backend's coming push for a call cancelled or
  /// rejected while it rings; it is accepted here already, so the ringing
  /// stops the day that push ships rather than the day the app next does.
  static bool endsCall(Map<String, dynamic> data) {
    final String type = '${data['type'] ?? ''}';
    if (type == 'call_ended') return true;
    return type.startsWith('missed_') && type.endsWith('_call');
  }

  static FlutterLocalNotificationsPlugin get _plugin =>
      FlutterLocalNotificationsPlugin();

  /// Creates the channels. Safe to call again; Android merges by id.
  static Future<void> prepareChannels() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;
    await android.createNotificationChannel(defaultChannel);
    await android.createNotificationChannel(callChannel);
  }

  /// Shows what [data] describes, however the app is running.
  static Future<void> show(
    Map<String, dynamic> data, {
    String title = '',
    String body = '',
  }) async {
    try {
      if (endsCall(data)) {
        // Its whole job is to stop the ringing. Drawing "Call ended" after
        // the fact would be a notification about nothing — which is why the
        // backend keeps it out of the feed too.
        await dismissRinging();
        return;
      }
      if (isIncomingCall(data)) {
        await _ring(data, title: title, body: body);
        return;
      }
      final String heading = title.isNotEmpty ? title : '${data['title'] ?? ''}';
      final String message = body.isNotEmpty ? body : '${data['body'] ?? ''}';
      if (heading.isEmpty && message.isEmpty) return;
      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
        title: heading,
        body: message,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            defaultChannel.id,
            defaultChannel.name,
            channelDescription: defaultChannel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: jsonEncode(data),
      );
    } catch (e) {
      log(e.toString(), name: 'show | CallNotifications');
    }
  }

  static Future<void> _ring(
    Map<String, dynamic> data, {
    required String title,
    required String body,
  }) async {
    final String heading = title.isNotEmpty ? title : '${data['title'] ?? ''}';
    await _plugin.show(
      id: ringingId,
      title: heading.isEmpty ? 'Incoming call' : heading,
      body: body.isNotEmpty ? body : '${data['body'] ?? ''}',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          callChannel.id,
          callChannel.name,
          channelDescription: callChannel.description,
          importance: Importance.max,
          priority: Priority.max,
          // Over the lock screen, the way a phone call arrives.
          fullScreenIntent: true,
          category: AndroidNotificationCategory.call,
          // Not swipeable: a ringing call ends by being answered or refused.
          ongoing: true,
          autoCancel: false,
          audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
          playSound: true,
          enableVibration: true,
          visibility: NotificationVisibility.public,
          // The server stops ringing after its own timeout; this makes sure
          // the phone does too if that push never lands.
          timeoutAfter: const Duration(seconds: 60).inMilliseconds,
          actions: <AndroidNotificationAction>[
            const AndroidNotificationAction(
              declineAction,
              'Decline',
              // Answered without opening the app.
              showsUserInterface: false,
              cancelNotification: true,
            ),
            const AndroidNotificationAction(
              acceptAction,
              'Accept',
              // Brings the app up on the call.
              showsUserInterface: true,
              cancelNotification: true,
            ),
          ],
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode(data),
    );
  }

  static Future<void> dismissRinging() async {
    try {
      await _plugin.cancel(id: ringingId);
    } catch (e) {
      log(e.toString(), name: 'dismissRinging | CallNotifications');
    }
  }

  /// The payload of a tapped notification, with the customer's choice folded
  /// in, or null when there is nothing to act on.
  static Map<String, dynamic>? payloadOf(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload == null || payload.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(payload);
      if (decoded is! Map) return null;
      final Map<String, dynamic> data = Map<String, dynamic>.from(decoded);
      if (response.actionId == acceptAction) data[acceptedKey] = true;
      return data;
    } catch (e) {
      log(e.toString(), name: 'payloadOf | CallNotifications');
      return null;
    }
  }
}

/// Runs in its own isolate when a notification action is used without opening
/// the app — which, of the two a ringing call offers, is Decline.
///
/// Accept carries `showsUserInterface`, so it brings the app up instead and is
/// handled on the main isolate.
@pragma('vm:entry-point')
void onBackgroundNotificationAction(NotificationResponse response) {
  if (response.actionId != CallNotifications.declineAction) return;
  final Map<String, dynamic>? data = CallNotifications.payloadOf(response);
  if (data == null) return;
  // The call id travels as `callId`, and as `entityId` on older pushes.
  final String callId = '${data['callId'] ?? data['entityId'] ?? ''}';
  final String bookingId = '${data['bookingId'] ?? ''}';
  if (callId.isEmpty || bookingId.isEmpty) return;
  // Not awaited by the tap itself — the ring is already off the screen — but
  // worth doing: telling the server is what stops the caller's phone ringing.
  declineCallInBackground(bookingId, callId);
}

/// Refuses a ringing call from the background isolate, over REST.
///
/// One authenticated request rather than a socket handshake: this isolate has
/// no connection, and opening one only to say no is slow and the first thing
/// to fail on a weak network. Best effort — if it cannot be reached, the
/// caller hears it ring out instead, moments later.
Future<void> declineCallInBackground(
  String bookingId,
  String callId, {
  ConversationsService? conversations,
}) async {
  try {
    await (conversations ?? ConversationsService(FlutterDio())).rejectCall(
      bookingId,
      callId,
    );
  } catch (e) {
    log(e.toString(), name: 'declineCallInBackground');
  }
}
