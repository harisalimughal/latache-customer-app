import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';

/// What happened. Each kind carries its own icon and colour so a glance down
/// the feed separates money from scheduling from trouble, without reading.
enum NotificationKind { booking, payment, reminder, profile, cancelled }

extension NotificationKindX on NotificationKind {
  IconData get icon => switch (this) {
    NotificationKind.booking => Icons.check_circle_outline_rounded,
    NotificationKind.payment => Icons.attach_money_rounded,
    NotificationKind.reminder => Icons.notifications_active_outlined,
    NotificationKind.profile => Icons.info_outline_rounded,
    NotificationKind.cancelled => Icons.error_outline_rounded,
  };

  /// Only the alarming ones get a loud colour; the rest stay in the brand's
  /// range so the feed does not read as a wall of alerts.
  Color get color => switch (this) {
    NotificationKind.booking => AppColor.success,
    NotificationKind.payment => const Color(0xFF3E6FD0),
    NotificationKind.reminder => AppColor.sand,
    NotificationKind.profile => AppColor.textSecondary,
    NotificationKind.cancelled => AppColor.danger,
  };
}

/// One row in the notification feed the bell opens.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    createdAt: createdAt,
    read: read ?? this.read,
  );

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: (json['id'] ?? '').toString(),
        kind: NotificationKind.values.firstWhere(
          (k) => k.name == json['kind'],
          orElse: () => NotificationKind.profile,
        ),
        title: (json['title'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
        createdAt: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
        read: json['read'] == true,
      );
}
