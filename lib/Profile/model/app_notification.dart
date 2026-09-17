import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// What a notification is about, as `category` on the payload. It is what the
/// feed can be filtered by, and the coarse grouping behind the row's icon.
enum NotificationCategory { all, messages, tasks, payments, wallet, system }

extension NotificationCategoryX on NotificationCategory {
  /// The exact `category=` value. `all` is the absence of a filter rather than
  /// a category the backend knows, so it is never sent.
  String get value => name;

  String get label => switch (this) {
    NotificationCategory.all => 'All',
    NotificationCategory.messages => 'Messages',
    NotificationCategory.tasks => 'Tasks',
    NotificationCategory.payments => 'Payments',
    NotificationCategory.wallet => 'Wallet',
    NotificationCategory.system => 'System',
  };

  static NotificationCategory from(String value) =>
      switch (value.toLowerCase()) {
        'messages' => NotificationCategory.messages,
        'tasks' => NotificationCategory.tasks,
        'payments' => NotificationCategory.payments,
        'wallet' => NotificationCategory.wallet,
        'system' => NotificationCategory.system,
        _ => NotificationCategory.all,
      };
}

/// How a row is drawn. Each kind carries its own icon and colour so a glance
/// down the feed separates money from scheduling from trouble, without reading.
///
/// Derived from the notification's `type` first — that is the specific event —
/// and from its `category` when the type is one this build has not seen.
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

  /// The event decides the icon. A cancellation has to look different from a
  /// confirmation even though both are `category: tasks`.
  static NotificationKind from(String type, NotificationCategory category) {
    final String event = type.toLowerCase();
    if (event.contains('cancel') ||
        event.contains('declin') ||
        event.contains('fail') ||
        event.contains('dispute')) {
      return NotificationKind.cancelled;
    }
    if (event.contains('remind') || event.contains('arriv')) {
      return NotificationKind.reminder;
    }
    if (event.contains('confirm') ||
        event.contains('complet') ||
        event.contains('accept')) {
      return NotificationKind.booking;
    }
    if (event.contains('payment') ||
        event.contains('refund') ||
        event.contains('topup') ||
        event.contains('top_up')) {
      return NotificationKind.payment;
    }

    // An unrecognised event still has a category to fall back on.
    return switch (category) {
      NotificationCategory.payments || NotificationCategory.wallet =>
        NotificationKind.payment,
      NotificationCategory.tasks => NotificationKind.booking,
      NotificationCategory.messages => NotificationKind.reminder,
      _ => NotificationKind.profile,
    };
  }
}

/// One row in the notification feed the bell opens, as `GET /api/notifications`
/// returns it.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.category = NotificationCategory.system,
    this.type = '',
    this.entityType = '',
    this.entityId = '',
    this.metadata = const {},
    this.readAt,
    this.templateKey = '',
    this.renderedLocale = '',
    this.translationFallback = false,
  });

  final String id;

  /// Presentation only — see [NotificationKindX.from].
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  final NotificationCategory category;

  /// The specific event, e.g. `booking_confirmed`. Kept verbatim so a new one
  /// is visible in the logs rather than silently folded into a kind.
  final String type;

  /// What the notification is about, and which one — `booking` / `234`. This
  /// is what a tap would open.
  final String entityType;
  final String entityId;

  /// Anything else the backend attached, e.g. `{"bookingId": "234"}`.
  final Map<String, dynamic> metadata;

  final DateTime? readAt;

  /// Which server-side template rendered [title] and [body], the locale it was
  /// rendered in, and whether that fell back to another language. Not shown;
  /// carried so a mis-worded notification can be traced to its template.
  final String templateKey;
  final String renderedLocale;
  final bool translationFallback;

  /// True when there is somewhere to go on tap.
  bool get hasTarget => entityType.isNotEmpty && entityId.isNotEmpty;

  /// The booking this is about, when it is about one.
  String get bookingId {
    if (entityType == 'booking' && entityId.isNotEmpty) return entityId;
    final Object? fromMetadata = metadata['bookingId'];
    return fromMetadata == null ? '' : fromMetadata.toString();
  }

  AppNotification copyWith({bool? read, DateTime? readAt}) => AppNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    createdAt: createdAt,
    read: read ?? this.read,
    category: category,
    type: type,
    entityType: entityType,
    entityId: entityId,
    metadata: metadata,
    readAt: readAt ?? this.readAt,
    templateKey: templateKey,
    renderedLocale: renderedLocale,
    translationFallback: translationFallback,
  );

  /// A push message's payload. FCM data values are all strings, and the
  /// backend sends `notificationId`, `entityType`, `entityId` and the
  /// notification's metadata flattened alongside them — but not its `type` or
  /// `category`, so the kind is inferred from the entity.
  factory AppNotification.fromPush(
    Map<String, dynamic> data, {
    String title = '',
    String body = '',
  }) {
    const Set<String> envelope = {
      'notificationId',
      'entityType',
      'entityId',
      'type',
      'category',
    };
    final String entityType = asText(data['entityType']);
    final String type = asText(data['type']);
    final NotificationCategory category = NotificationCategoryX.from(
      asText(data['category']).isNotEmpty
          ? asText(data['category'])
          : switch (entityType) {
              'conversation_call' => 'messages',
              'booking' || 'reschedule_proposal' || 'dispute' => 'tasks',
              'payment_transaction' || 'customer_wallet' => 'payments',
              _ => 'system',
            },
    );
    return AppNotification(
      id: asText(data['notificationId']),
      kind: NotificationKindX.from(type, category),
      title: title.isNotEmpty ? title : asText(data['title']),
      body: body.isNotEmpty ? body : asText(data['body']),
      createdAt: DateTime.now(),
      category: category,
      type: type,
      entityType: entityType,
      entityId: asText(data['entityId']),
      metadata: {
        for (final MapEntry<String, dynamic> entry in data.entries)
          if (!envelope.contains(entry.key)) entry.key: entry.value,
      },
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final NotificationCategory category = NotificationCategoryX.from(
      asText(json['category']),
    );
    final String type = asText(json['type']);
    final Object? metadata = json['metadata'];

    return AppNotification(
      id: asText(json['id']),
      kind: NotificationKindX.from(type, category),
      title: asText(json['title']),
      body: asText(json['body']),
      // A row with no timestamp sorts to now rather than crashing the feed.
      createdAt:
          DateTime.tryParse(asText(json['createdAt']))?.toLocal() ??
          DateTime.now(),
      read: json['isRead'] == true,
      category: category,
      type: type,
      entityType: asText(json['entityType']),
      entityId: asText(json['entityId']),
      metadata: metadata is Map
          ? Map<String, dynamic>.from(metadata)
          : const {},
      // Sent even on an unread notification in some payloads, so `isRead` is
      // what decides, not the presence of this.
      readAt: DateTime.tryParse(asText(json['readAt']))?.toLocal(),
      templateKey: asText(json['templateKey']),
      renderedLocale: asText(json['renderedLocale']),
      translationFallback: json['translationFallback'] == true,
    );
  }
}

/// The notifications envelope. It adds an unread total and a cursor to the
/// usual paging fields.
@immutable
class NotificationPage {
  const NotificationPage({
    required this.notifications,
    this.unreadCount = 0,
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
    this.nextCursor = '',
    this.hasMore = false,
  });

  final List<AppNotification> notifications;

  /// The backend's own unread total — the number the bell badge shows. It is
  /// not the same as counting unread rows on this page.
  final int unreadCount;

  final int page;
  final int totalItems;
  final int totalPages;

  /// Opaque cursor for the next page, when the backend paginates that way.
  final String nextCursor;
  final bool hasMore;

  /// Whether there is another page, by either paging scheme.
  bool get canLoadMore => hasMore || page < totalPages;

  static const NotificationPage empty = NotificationPage(notifications: []);

  factory NotificationPage.fromJson(Map<String, dynamic> json) {
    final PagedResponse<AppNotification> paged = PagedResponse.fromJson(
      json,
      AppNotification.fromJson,
    );
    return NotificationPage(
      notifications: paged.items,
      unreadCount: asInt(json['unreadCount']),
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
      nextCursor: asText(json['nextCursor']),
      hasMore: json['hasMore'] == true,
    );
  }
}
