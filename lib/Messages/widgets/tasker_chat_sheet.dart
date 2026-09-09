import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// The chat popup the booking screens pull up so the user can ask the tasker
/// something before paying.
///
/// It is a sheet rather than a pushed screen on purpose: the booking form stays
/// mounted behind it, so closing the chat returns the user exactly where they
/// were mid-form.
///
/// It runs on the app-wide [ChatViewModel], which is what makes a question
/// asked here show up in the Messages tab as the same conversation.
///
/// **A conversation belongs to a booking.** Every chat endpoint is addressed by
/// `:bookingId`, so this sheet can only carry a real thread once the booking
/// exists. Opened from the schedule step — before there is one — it says so
/// rather than presenting a composer that could not post anywhere.
class TaskerChatSheet extends StatefulWidget {
  const TaskerChatSheet({super.key, required this.tasker, this.bookingId = ''});

  final Tasker tasker;

  /// The booking this chat belongs to. Empty before one exists.
  final String bookingId;

  /// Opens the chat over the current screen.
  static Future<void> show(
    BuildContext context, {
    required Tasker tasker,
    String bookingId = '',
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => TaskerChatSheet(tasker: tasker, bookingId: bookingId),
  );

  @override
  State<TaskerChatSheet> createState() => _TaskerChatSheetState();
}

class _TaskerChatSheetState extends State<TaskerChatSheet>
    implements HomeScreenView {
  late ChatViewModel _provider;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // Only a booking has a thread. Without one the sheet shows why instead of
    // opening a chat that has nowhere to post.
    if (widget.bookingId.isNotEmpty) {
      _provider.openForBooking(
        widget.bookingId,
        seed: Conversation.forBooking(
          bookingId: widget.bookingId,
          otherParty: ChatParticipant(
            id: widget.tasker.id,
            name: widget.tasker.name,
            avatar: widget.tasker.photoUrl,
            role: 'tasker',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _provider.detach(this);
    _provider.closeConversation();
    _scrollController.dispose();
    super.dispose();
  }

  /// Newest bubble in view — run after the frame so the list has already laid
  /// out the message that was just added.
  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send() {
    _provider.send();
    _scrollToLatest();
  }

  @override
  Widget build(BuildContext context) {
    final ChatViewModel model = context.watch<ChatViewModel>();
    final MediaQueryData media = MediaQuery.of(context);
    final Conversation? conversation = model.active;

    // No booking yet: say so, rather than showing a composer that would have
    // nowhere to post.
    if (widget.bookingId.isEmpty || conversation == null) {
      return _NotYetBookedSheet(tasker: widget.tasker, media: media);
    }

    return Padding(
      // Lifts the whole sheet above the keyboard so the input never hides
      // under it.
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        // Tall enough to be a conversation, short enough that the screen
        // behind still shows through and the chat reads as a popup.
        height: media.size.height * 0.72,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: Container(
            color: AppColor.cream,
            child: Column(
              children: [
                _SheetHeader(conversation: conversation),
                Expanded(
                  child: ChatThread(
                    messages: model.messages,
                    conversation: conversation,
                    controller: _scrollController,
                    typing: model.taskerTyping,
                  ),
                ),
                ChatComposer(
                  controller: model.inputController,
                  canSend: model.canSend,
                  onChanged: model.onInputChanged,
                  onSend: _send,
                  hintText: 'Share a message',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  setViewModel(t) {
    _provider = t;
  }

  @override
  showError(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: msg,
    );
  }

  @override
  showSuccess(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// The terracotta cap of the sheet: who is on the other end, and the way out.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
    child: MaxWidthBox(
      child: Row(
        children: [
          ChatAvatar(
            photoUrl: conversation.photoUrl,
            initials: conversation.initials,
            size: 48,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tasker ${conversation.firstName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      conversation.profession.isEmpty
                          ? 'Booking chat'
                          : conversation.profession,
                      style: GoogleFonts.manrope(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            splashRadius: 20,
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
          ),
        ],
      ),
    ),
  );
}

/// The floating "your tasker is here" nudge that sits above the booking CTA.
/// Tapping it opens [TaskerChatSheet].
class ChatPromptBubble extends StatelessWidget {
  const ChatPromptBubble({super.key, required this.tasker, required this.onTap});

  final Tasker tasker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: AppShadows.card,
        border: Border.all(color: kCardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              TaskerAvatar.of(tasker, size: 40, circle: true),
              // Presence dot, so the nudge reads as "someone is actually there".
              Positioned(
                right: 1,
                bottom: 1,
                child: Container(
                  height: 11,
                  width: 11,
                  decoration: BoxDecoration(
                    color: AppColor.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hi, Your Tasker ${tasker.name.split(' ').first}!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                Text(
                  'Available to discuss any details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


/// What the sheet shows before the booking exists.
///
/// The chat endpoints are all `:bookingId`-scoped, so there is genuinely
/// nowhere to send a message from the schedule step. Saying that is better
/// than a composer whose send button could only fail.
class _NotYetBookedSheet extends StatelessWidget {
  const _NotYetBookedSheet({required this.tasker, required this.media});

  final Tasker tasker;
  final MediaQueryData media;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: Container(
        color: AppColor.cream,
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 34),
        child: SafeArea(
          top: false,
          child: MaxWidthBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TaskerAvatar.of(tasker, size: 62, circle: true),
                const SizedBox(height: 16),
                Text(
                  'Chat opens once you book',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Messages belong to a booking, so you can reach '
                  '${tasker.name.split(' ').first} as soon as this one is '
                  'confirmed.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    height: 48,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppShadows.primary,
                    ),
                    child: Text(
                      'Back to booking',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
