import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// A full conversation, opened from the Messages tab.
///
/// The same thread the booking sheet shows — this is the roomy version, with
/// the tasker's presence in the header and attachments in the composer.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> implements HomeScreenView {
  late ChatViewModel _provider;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
  }

  @override
  void dispose() {
    _provider.detach(this);
    // Leaving the screen leaves the thread, so a later send cannot post into a
    // chat the user has walked away from.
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
    final Conversation? conversation = model.active;

    // Nothing to show once the thread has been closed on the way out; the
    // screen is already being popped.
    if (conversation == null) {
      return const Scaffold(backgroundColor: AppColor.cream);
    }

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          _ChatHeader(conversation: conversation),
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
            onAttach: model.attach,
          ),
        ],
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
      bgColor: AppColor.success,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// Who the user is talking to, and whether they are there right now.
class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: kCardBorder)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 12, 10),
        child: MaxWidthBox(
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                splashRadius: 22,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 19,
                  color: AppColor.primary,
                ),
              ),
              ChatAvatar(
                photoUrl: conversation.photoUrl,
                initials: conversation.initials,
                size: 42,
                online: conversation.online,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      conversation.online
                          ? 'Online · ${conversation.profession}'
                          : conversation.profession,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: conversation.online
                            ? AppColor.success
                            : AppColor.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _HeaderAction(
                icon: Icons.call_outlined,
                onTap: () => _notYet(context, 'Calling'),
              ),
              _HeaderAction(
                icon: Icons.more_vert_rounded,
                onTap: () => _notYet(context, 'Conversation options'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// Both header actions need endpoints that are not built yet; they say so
  /// rather than doing nothing when tapped.
  void _notYet(BuildContext context, String what) => ToastMessages.showToast(
    context: context,
    bgColor: AppColor.danger,
    icon: const Icon(Icons.error_outline, color: Colors.white),
    text: '$what is not available yet',
  );
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    splashRadius: 21,
    icon: Icon(icon, size: 21, color: AppColor.primary),
  );
}
