import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/notifications/call_notifications.dart';
import 'package:latache/services/conversations_service.dart';

import 'support/fake_dio.dart';

Map<String, dynamic> callPush({String type = 'incoming_voice_call'}) => {
  'notificationId': 'n1',
  'type': type,
  'category': 'messages',
  'entityType': 'conversation_call',
  'entityId': 'call-1',
  'bookingId': '234',
  'title': 'Incoming voice call',
  'body': 'Marcus Jensen is calling you.',
};

NotificationResponse tap({String? actionId, required Map<String, dynamic> data}) =>
    NotificationResponse(
      notificationResponseType:
          NotificationResponseType.selectedNotificationAction,
      actionId: actionId,
      payload: jsonEncode(data),
    );

void main() {
  group('what a push is', () {
    test('a ringing call is told apart from everything else', () {
      expect(CallNotifications.isIncomingCall(callPush()), isTrue);
      expect(
        CallNotifications.isIncomingCall(callPush(type: 'incoming_video_call')),
        isTrue,
      );
      expect(CallNotifications.endsCall(callPush()), isFalse);

      // Anything else is an ordinary notification, however it is worded.
      for (final String type in [
        'task_confirmed',
        'booking_payment_required',
        'support_agent_reply',
        'task_time_extension_requested',
      ]) {
        expect(
          CallNotifications.isIncomingCall(callPush(type: type)),
          isFalse,
          reason: type,
        );
      }
    });

    test('a call that rang out is what stops the ringing', () {
      expect(
        CallNotifications.endsCall(callPush(type: 'missed_voice_call')),
        isTrue,
      );
      expect(
        CallNotifications.endsCall(callPush(type: 'missed_video_call')),
        isTrue,
      );
      expect(CallNotifications.endsCall(callPush()), isFalse);
    });

    test('a cancelled or declined call stops it too', () {
      expect(CallNotifications.endsCall(callPush(type: 'call_ended')), isTrue);
      expect(
        CallNotifications.isIncomingCall(callPush(type: 'call_ended')),
        isFalse,
      );
    });
  });

  group('answering from the notification', () {
    test('Accept marks the payload as already answered', () {
      final Map<String, dynamic>? data = CallNotifications.payloadOf(
        tap(actionId: CallNotifications.acceptAction, data: callPush()),
      );
      expect(data![CallNotifications.acceptedKey], isTrue);
      // The call is still named, so the app knows which one to pick up.
      expect(data['entityId'], 'call-1');
    });

    test('a plain tap opens the call without answering it', () {
      final Map<String, dynamic>? data = CallNotifications.payloadOf(
        tap(data: callPush()),
      );
      expect(data!.containsKey(CallNotifications.acceptedKey), isFalse);
      expect(data['entityId'], 'call-1');
    });

    test('Decline is not an answer', () {
      final Map<String, dynamic>? data = CallNotifications.payloadOf(
        tap(actionId: CallNotifications.declineAction, data: callPush()),
      );
      expect(data!.containsKey(CallNotifications.acceptedKey), isFalse);
    });

    test('an unreadable payload is dropped rather than thrown', () {
      expect(
        CallNotifications.payloadOf(
          const NotificationResponse(
            notificationResponseType: NotificationResponseType.selectedNotification,
            payload: 'not json',
          ),
        ),
        isNull,
      );
      expect(
        CallNotifications.payloadOf(
          const NotificationResponse(
            notificationResponseType: NotificationResponseType.selectedNotification,
          ),
        ),
        isNull,
      );
    });
  });

  group('declining with the app closed', () {
    test('it is refused over REST, by booking and call', () async {
      final FakeDio dio = FakeDio();
      dio.postRoutes['api/conversations/234/calls/call-1/reject'] = const {
        'id': 'call-1',
        'status': 'rejected',
      };

      await declineCallInBackground(
        '234',
        'call-1',
        conversations: ConversationsService(dio),
      );

      expect(dio.posts, contains('api/conversations/234/calls/call-1/reject'));
      expect(dio.postBodies['api/conversations/234/calls/call-1/reject'], {
        'reason': 'declined',
      });
    });

    test('a refusal that cannot be sent is swallowed, not thrown', () async {
      // The tap has already dismissed the ring; the caller hears it ring out.
      final FakeDio dio = FakeDio();
      dio.postRoutes['api/conversations/234/calls/call-1/reject'] =
          FakeDio.notFound('api/conversations/234/calls/call-1/reject', status: 409);

      await expectLater(
        declineCallInBackground(
          '234',
          'call-1',
          conversations: ConversationsService(dio),
        ),
        completes,
      );
    });
  });

  test('calls ring on their own channel, loudly', () {
    // Its own channel is what lets a call ring while the rest stay quiet.
    expect(CallNotifications.callChannel.id, isNot(CallNotifications.defaultChannel.id));
    expect(CallNotifications.callChannel.importance, Importance.max);
    expect(
      CallNotifications.callChannel.audioAttributesUsage,
      AudioAttributesUsage.notificationRingtone,
    );
    // Must match `default_notification_channel_id` in the Android manifest.
    expect(CallNotifications.defaultChannel.id, 'latache_default');
  });
}
