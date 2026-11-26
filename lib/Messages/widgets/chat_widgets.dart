import 'package:latache/Messages/model/activity_card.dart';
import 'package:latache/Messages/widgets/activity_card_view.dart';
import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';

import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/Calls/model/call_record.dart';
import 'package:latache/Calls/widgets/call_notice.dart';
import 'package:latache/Messages/widgets/booking_request_card.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Messages/open_tasker_profile.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/relative_time.dart';
import 'package:latache/Utils/responsive.dart';

/// The conversation surface, shared by the Messages tab's thread screen and the
/// chat sheet the booking screens pull up.
///
/// Both render the same thread, so they render it with the same widgets — the
/// only difference between them is the frame around [ChatThread].

/// Tasker photo with an optional presence dot.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.photoUrl,
    required this.initials,
    this.size = 48,
    this.online,
  });

  final String photoUrl;
  final String initials;
  final double size;

  /// Null leaves the dot off entirely — used inside message rows, where
  /// presence is already stated in the header.
  final bool? online;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      color: AppColor.sandLight.withValues(alpha: 0.5),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppFonts.body(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          color: AppColor.primary,
        ),
      ),
    );

    final Widget avatar = ClipOval(
      child: SizedBox(
        height: size,
        width: size,
        child: photoUrl.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: photoUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => fallback,
                errorWidget: (context, url, error) => fallback,
              ),
      ),
    );

    if (online == null) return avatar;
    return SizedBox(
      height: size,
      width: size,
      child: Stack(
        children: [
          avatar,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              height: size * 0.26,
              width: size * 0.26,
              decoration: BoxDecoration(
                color: online! ? AppColor.success : AppColor.textSecondary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The scrolling body of a conversation: day separators, bubbles, and the
/// typing indicator at the end.
class ChatThread extends StatelessWidget {
  const ChatThread({
    super.key,
    required this.messages,
    required this.conversation,
    required this.controller,
    this.typing = false,
    this.padding = const EdgeInsets.fromLTRB(16, 18, 16, 10),
    this.onRetry,
    this.calls = const [],
  });

  final List<ChatMessage> messages;

  /// Calls that have finished, shown between the messages where they happened.
  final List<CallRecord> calls;
  final Conversation conversation;
  final ScrollController controller;
  final bool typing;
  final EdgeInsets padding;

  /// Sends a failed message again. Null leaves failed bubbles untappable.
  final ValueChanged<ChatMessage>? onRetry;

  @override
  Widget build(BuildContext context) {
    // Messages and finished calls, in the order they happened.
    final List<({DateTime at, ChatMessage? message, CallRecord? call})> items = [
      for (final ChatMessage m in messages) (at: m.sentAt, message: m, call: null),
      for (final CallRecord c in calls)
        if (callIsHistory(c)) (at: c.createdAt, message: null, call: c),
    ]..sort((a, b) => a.at.compareTo(b.at));

    if (items.isEmpty) {
      return EmptyStateBox(
        icon: Icons.chat_bubble_outline_rounded,
        message: AppLocalizations.of(context).msgEmpty,
      );
    }

    // One extra row for the typing bubble, so it scrolls with the thread
    // rather than floating over the last message.
    final int rowCount = items.length + (typing ? 1 : 0);

    // Drawn bottom-up (`reverse`), as chats are: the thread opens on the
    // newest message rather than the first one ever sent, and a reply that
    // arrives while the user is at the bottom stays in view. Row 0 is the
    // bottom of the screen — the typing bubble when there is one, then the
    // newest message.
    return ListView.builder(
      controller: controller,
      reverse: true,
      // [padding] is given top-to-bottom; reversed, the list applies it
      // bottom-to-top, so the two ends are swapped back here.
      padding: EdgeInsets.fromLTRB(
        padding.left,
        padding.bottom,
        padding.right,
        padding.top,
      ),
      itemCount: rowCount,
      itemBuilder: (context, row) {
        if (typing && row == 0) {
          return TypingBubble(conversation: conversation);
        }
        final int index = items.length - 1 - (row - (typing ? 1 : 0));

        final item = items[index];
        // A separator goes in wherever the day changes — and above the first
        // item, which always starts a day.
        final bool startsDay =
            index == 0 || !DateUtils.isSameDay(items[index - 1].at, item.at);
        final ChatMessage? message = item.message;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (startsDay) DayDivider(label: chatDayLabel(item.at)),
            if (message?.activity case final ActivityCard card)
              ActivityCardView(
                card: card,
                at: message!.sentAt,
                taskerName: conversation.firstName,
              )
            else if (message != null)
              ChatBubble(
                message: message,
                conversation: conversation,
                onRetry: onRetry == null ? null : () => onRetry!(message),
              )
            else
              CallNotice(call: item.call!),
          ],
        );
      },
    );
  }
}

/// The dated rule that separates one day of a conversation from the next.
class DayDivider extends StatelessWidget {
  const DayDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        Expanded(child: Divider(height: 1, color: kCardBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: AppFonts.body(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColor.textSecondary,
            ),
          ),
        ),
        Expanded(child: Divider(height: 1, color: kCardBorder)),
      ],
    ),
  );
}

/// One message. The user's sit right in terracotta, the tasker's left in white.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.conversation,
    this.onRetry,
  });

  final ChatMessage message;
  final Conversation conversation;

  /// Tapping a failed bubble sends it again.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final bool mine = message.fromMe;
    final bool hasPhotos = message.imageCount > 0;
    final List<BookingAttachment> files = [
      for (final BookingAttachment file in message.attachments)
        if (!file.isImage) file,
    ];
    final bool hasText = message.text.trim().isNotEmpty;
    final BookingRequestSummary? summary = BookingRequestSummary.tryParse(
      message.text,
    );
    final TextStyle textStyle = AppFonts.body(
      fontSize: 13.5,
      height: 1.45,
      fontWeight: FontWeight.w500,
      color: mine ? Colors.white : AppColor.textPrimary,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Capped so a long message wraps into a column of text instead of
          // running the full width of the screen. Photos take the whole cap.
          final double maxBubble = constraints.maxWidth * 0.74;
          return Row(
            mainAxisAlignment: mine
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine) ...[
                GestureDetector(
                  onTap: () => openChatTaskerProfile(context, conversation),
                  child: ChatAvatar(
                    photoUrl: conversation.photoUrl,
                    initials: conversation.initials,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment: mine
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: message.hasFailed ? onRetry : null,
                      child: Opacity(
                        // A message that did not go reads as not gone.
                        opacity: message.hasFailed ? 0.6 : 1,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxBubble),
                          child: summary != null
                              ? BookingRequestCard(
                                  summary: summary,
                                  photos: hasPhotos
                                      ? Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: MessagePhotos(
                                            message: message,
                                            width: maxBubble - 16,
                                          ),
                                        )
                                      : null,
                                )
                              : Container(
                            // Photos run nearly to the bubble's edge, framed by
                            // a thin border of its colour; text keeps its air.
                            padding: hasPhotos
                                ? const EdgeInsets.all(4)
                                : const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                            decoration: BoxDecoration(
                              color: mine ? AppColor.brand : AppColor.surface,
                              border: mine
                                  ? null
                                  : Border.all(color: kCardBorder),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                // The squared corner points back at the sender.
                                bottomLeft: Radius.circular(mine ? 16 : 4),
                                bottomRight: Radius.circular(mine ? 4 : 16),
                              ),
                              boxShadow: mine ? null : AppShadows.card,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hasPhotos)
                                  MessagePhotos(
                                    message: message,
                                    width: maxBubble - 8,
                                  ),
                                for (final BookingAttachment file in files)
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      hasPhotos ? 6 : 0,
                                      hasPhotos ? 8 : 0,
                                      hasPhotos ? 6 : 0,
                                      6,
                                    ),
                                    child: AttachmentChip(
                                      file: file,
                                      mine: mine,
                                    ),
                                  ),
                                if (hasText)
                                  Padding(
                                    padding: hasPhotos
                                        ? const EdgeInsets.fromLTRB(
                                            10,
                                            8,
                                            10,
                                            6,
                                          )
                                        : EdgeInsets.zero,
                                    child: Text(message.text, style: textStyle),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _BubbleStatus(message: message, onRetry: onRetry),
                    ),
                  ],
                ),
              ),
              if (mine) const SizedBox(width: 8),
            ],
          );
        },
      ),
    );
  }
}

/// Under a bubble: its time — or, for one of the user's own still on its way
/// or that did not go, which of those it is.
///
/// A failed message used to look exactly like a sent one. With photos, which
/// take a moment to upload and can fail on a poor connection, that was a
/// message the user believed the tasker had seen.
class _BubbleStatus extends StatelessWidget {
  const _BubbleStatus({required this.message, required this.onRetry});

  final ChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (message.hasFailed) {
      return Semantics(
        button: onRetry != null,
        child: GestureDetector(
          onTap: onRetry,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 13,
                color: AppColor.danger,
              ),
              const SizedBox(width: 4),
              // Flexible, so large text wraps under a narrow bubble instead
              // of running past the edge of the screen.
              Flexible(
                child: Text(
                  onRetry == null
                      ? AppLocalizations.of(context).uiNotSent
                      : AppLocalizations.of(context).uiNotSentTapRetry,
                  style: AppFonts.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColor.danger,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final TextStyle style = AppFonts.body(
      fontSize: 10.5,
      fontWeight: FontWeight.w600,
      color: AppColor.textSecondary,
    );
    if (message.isPending) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 11,
            color: AppColor.textSecondary,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              message.localImages.isEmpty ? 'Sending…' : 'Uploading…',
              style: style,
            ),
          ),
        ],
      );
    }
    if (!message.isMine) return Text(clockTime(message.sentAt), style: style);
    // Ticks on the user's own messages: one when delivered, two in the brand
    // colour once the tasker has read it — which arrives live as a receipt.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(clockTime(message.sentAt), style: style)),
        const SizedBox(width: 3),
        Semantics(
          label: message.isRead ? 'Read' : 'Delivered',
          child: Icon(
            message.isRead ? Icons.done_all_rounded : Icons.done_rounded,
            size: 13,
            color: message.isRead ? AppColor.primary : AppColor.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// The "…" bubble shown while the tasker is composing a reply.
class TypingBubble extends StatelessWidget {
  const TypingBubble({super.key, required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        ChatAvatar(
          photoUrl: conversation.photoUrl,
          initials: conversation.initials,
          size: 30,
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColor.surface,
            border: Border.all(color: kCardBorder),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(16),
            ),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Container(
                  height: 6,
                  width: 6,
                  decoration: BoxDecoration(
                    // Each dot a little fainter than the last, which reads as
                    // motion without animating anything.
                    color: AppColor.textSecondary.withValues(
                      alpha: 0.75 - (i * 0.2),
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// The input row at the foot of a conversation.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.canSend,
    required this.onChanged,
    required this.onSend,
    this.onAddPhotos,
    this.photos = const [],
    this.maxPhotos = 5,
    this.onRemovePhoto,
    this.hintText,
    this.lockedMessage,
  });

  /// When set, messaging is closed: a locked bar saying why replaces the
  /// field, so nothing can be typed or sent.
  final String? lockedMessage;

  final TextEditingController controller;
  final bool canSend;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  /// Null hides the photo button — the booking sheet is for quick questions
  /// and does not offer it.
  final VoidCallback? onAddPhotos;

  /// Photos picked for the next message, shown in a tray above the field.
  final List<Uint8List> photos;
  final int maxPhotos;
  final ValueChanged<int>? onRemovePhoto;

  /// Null falls back to the translated "Type a message…" at draw time, which
  /// a constructor default could not do.
  final String? hintText;

  @override
  Widget build(BuildContext context) => GlassBar(
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: MaxWidthBox(
          child: lockedMessage != null
              ? ChatLockedBar(message: lockedMessage!)
              : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (photos.isNotEmpty && onAddPhotos != null)
                ChatPhotoTray(
                  photos: photos,
                  max: maxPhotos,
                  onRemove: onRemovePhoto ?? (_) {},
                  onAddMore: onAddPhotos!,
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (onAddPhotos != null) ...[
                    _ComposerIcon(
                      icon: Icons.add_photo_alternate_outlined,
                      tooltip: AppLocalizations.of(context).msgSendPhotos,
                      onTap: onAddPhotos!,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColor.fieldFill,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColor.fieldBorder),
                      ),
                      child: TextField(
                        controller: controller,
                        onChanged: onChanged,
                        onSubmitted: (_) => onSend(),
                        minLines: 1,
                        // Grows for a longer question, then scrolls rather
                        // than pushing the thread off the screen.
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.send,
                        style: AppFonts.body(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                          hintText: photos.isEmpty
                              ? (hintText ??
                                    AppLocalizations.of(context).uiTypeAMessage)
                              : AppLocalizations.of(context).uiAddACaption,
                          hintStyle: AppFonts.body(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: AppLocalizations.of(context).msgSend,
                    child: GestureDetector(
                      onTap: canSend ? onSend : null,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: canSend ? 1 : 0.45,
                        child: Container(
                          height: 46,
                          width: 46,
                          decoration: BoxDecoration(
                            gradient: AppColor.primaryGradient,
                            borderRadius: BorderRadius.circular(23),
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ComposerIcon extends StatelessWidget {
  const _ComposerIcon({required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: tooltip,
    splashRadius: 20,
    icon: Icon(icon, size: 23, color: AppColor.primary),
  );
}

/// One row in the Messages tab: who, what they last said, and how long ago.
class ConversationRow extends StatelessWidget {
  const ConversationRow({
    super.key,
    required this.conversation,
    required this.onTap,
    this.online = false,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  /// Whether the tasker is online, as the socket reports it.
  final bool online;

  @override
  Widget build(BuildContext context) {
    final bool unread = conversation.unreadCount > 0;
    // A call that came after the last message is what the row shows.
    final CallRecord? call = conversation.lastCall;
    final DateTime? messageAt = conversation.lastMessageAt;
    final CallRecord? lastCall =
        call != null &&
            callIsHistory(call) &&
            (messageAt == null || call.createdAt.isAfter(messageAt))
        ? call
        : null;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SoftCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(13),
        radius: 16,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChatAvatar(
              photoUrl: conversation.photoUrl,
              initials: conversation.initials,
              size: 50,
              online: online,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.body(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                            color: AppColor.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if ((lastCall?.createdAt ?? conversation.lastMessageAt) != null)
                        Text(
                          shortRelativeTime(
                            lastCall?.createdAt ?? conversation.lastMessageAt!,
                          ),
                          maxLines: 1,
                          style: AppFonts.body(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColor.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    conversation.profession,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (lastCall != null) ...[
                        Icon(
                          callIcon(lastCall),
                          size: 15,
                          color: callConnected(lastCall)
                              ? AppColor.textSecondary
                              : AppColor.danger,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Expanded(
                        child: Text(
                          lastCall != null
                              ? callSummaryText(
                                  AppLocalizations.of(context),
                                  lastCall,
                                )
                              : conversation.lastMessage?.activity != null
                              ? activityTitle(
                                  conversation.lastMessage!.activity!,
                                  AppLocalizations.of(context),
                                )
                              : conversation.lastMessageText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.body(
                            fontSize: 12.5,
                            height: 1.3,
                            // An unread thread states itself in weight and
                            // colour, so the badge is confirmation rather than
                            // the only signal.
                            fontWeight: unread
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: lastCall != null && !callConnected(lastCall)
                                ? AppColor.danger
                                : unread
                                ? AppColor.textPrimary
                                : AppColor.textSecondary,
                          ),
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          constraints: const BoxConstraints(minWidth: 22),
                          decoration: BoxDecoration(
                            color: AppColor.brand,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Text(
                            '${conversation.unreadCount}',
                            textAlign: TextAlign.center,
                            style: AppFonts.body(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stands in for the composer while messaging is closed: a lock and the
/// reason, in the same place the field was.
class ChatLockedBar extends StatelessWidget {
  const ChatLockedBar({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.fieldBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: AppColor.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppFonts.body(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: AppColor.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
