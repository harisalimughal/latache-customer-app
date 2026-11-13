import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/open_tasker_profile.dart';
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
/// **A conversation belongs to the pair, not to a booking.** One thread holds
/// everything the customer and this tasker say across every job, and it can
/// start before any booking exists — so the sheet works from the schedule
/// step as well as after the request is sent. The server creates the thread
/// on the first message.
class TaskerChatSheet extends StatefulWidget {
  const TaskerChatSheet({super.key, required this.tasker});

  final Tasker tasker;

  /// Opens the chat over the current screen.
  static Future<void> show(BuildContext context, {required Tasker tasker}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.35),
        builder: (_) => TaskerChatSheet(tasker: tasker),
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
    _provider.openWithTasker(
      ChatParticipant(
        id: widget.tasker.id,
        name: widget.tasker.name,
        avatar: widget.tasker.photoUrl,
        role: 'tasker',
      ),
    );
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
        // The thread is drawn bottom-up, so the newest message is at 0.
        0,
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

    if (conversation == null) return const SizedBox.shrink();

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
          child: GlassBar(
            solidity: 0.88,
            child: Column(
              children: [
                _SheetHeader(conversation: conversation),
                Expanded(
                  child: ChatThread(
                    messages: model.messages,
              calls: model.calls,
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
                  hintText: AppLocalizations.of(context).msgHint,
                  lockedMessage: model.messagingBlockedReason(
                    AppLocalizations.of(context),
                  ),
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
    decoration: BoxDecoration(
      gradient: AppColor.bandGradient,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
    child: MaxWidthBox(
      child: Row(
        children: [
          // The photo and name open the tasker's profile.
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => openChatTaskerProfile(
                context,
                conversation,
                withNavBar: false,
              ),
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
                          style: AppFonts.body(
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
                                  ? AppLocalizations.of(context).uiBookingChat
                                  : conversation.profession,
                              style: AppFonts.body(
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
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            splashRadius: 20,
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The floating "your tasker is here" nudge that sits above the booking CTA.
/// Tapping it opens [TaskerChatSheet].
class ChatPromptBubble extends StatelessWidget {
  const ChatPromptBubble({
    super.key,
    required this.tasker,
    required this.onTap,
  });

  final Tasker tasker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
      decoration: BoxDecoration(
        color: AppColor.surface,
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
                  style: AppFonts.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                Text(
                  AppLocalizations.of(context).uiAvailableToDiscuss,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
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
