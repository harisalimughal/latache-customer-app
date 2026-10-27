import 'dart:convert';
import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:latache/Calls/call_kit_service.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/l10n/app_localizations.dart';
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
/// Calls get their own treatment: a ringing call is handed to the system call
/// UI ([CallKitService]), the same one the tasker app rings with, and stops
/// ringing when the push says the call is over.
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
  }

  /// Shows what [data] describes, however the app is running.
  static Future<void> show(
    Map<String, dynamic> data, {
    String title = '',
    String body = '',
  }) async {
    try {
      if (endsCall(data)) {
        await CallKitService.end(CallKitService.callIdOf(data));
        // `call_ended`'s whole job is to stop the ringing: drawing "Call
        // ended" after the fact would be a notification about nothing, which
        // is why the backend keeps it out of the feed too. A missed call is
        // worth telling, though — it falls through and is shown.
        if ('${data['type'] ?? ''}' == 'call_ended') return;
      }
      if (isIncomingCall(data)) {
        await CallKitService.showIncoming(data);
        return;
      }
      final String heading = title.isNotEmpty
          ? title
          : '${data['title'] ?? ''}';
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

  /// The app's own words, in the customer's language, with no widget tree to
  /// read them from: this runs in the background isolate, where the only
  /// record of the choice is the one on the device.
  static Future<AppLocalizations> backgroundText() async {
    try {
      final String? stored = (await SharedPrefs().getLangCode())?.toString();
      final AppLocale chosen = AppLocale.parse(stored);
      // The background isolate starts with no [LocaleController], so nothing
      // has pointed [appText] at the chosen language yet.
      useAppTextLocale(chosen);
      return await AppLocalizations.delegate.load(chosen.locale);
    } catch (e) {
      log(e.toString(), name: 'backgroundText | CallNotifications');
      return AppLocalizations.delegate.load(AppLocale.fallback.locale);
    }
  }

  /// The payload of a tapped notification, or null when there is nothing to
  /// act on.
  static Map<String, dynamic>? payloadOf(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload == null || payload.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(payload);
      if (decoded is! Map) return null;
      return Map<String, dynamic>.from(decoded);
    } catch (e) {
      log(e.toString(), name: 'payloadOf | CallNotifications');
      return null;
    }
  }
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
