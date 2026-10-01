import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Calls/call_launcher.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Utils/relative_time.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// A full conversation, opened from the Messages tab.
///
/// The same thread the booking sheet shows — this is the roomy version, with
/// the tasker's presence in the header and attachments in the composer.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.pickPhotos = pickTaskPhotos});

  /// Where photos come from — the camera or library by default. A test hands
  /// in its own.
  final PhotosPicker pickPhotos;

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

  /// Camera or library, into the tray above the composer — where the photos
  /// can be checked, dropped or captioned before anything is sent.
  Future<void> _addPhotos() async {
    final int room = _provider.photoSlotsLeft;
    if (room <= 0) {
      showError(
        'Up to ${ChatViewModel.maxPhotosPerMessage} photos per message',
      );
      return;
    }
    final String name = _provider.active?.name.split(' ').first ?? '';
    final ImageSource? source = await PhotoSourceSheet.show(
      context,
      title: 'Send photos',
      subtitle: name.isEmpty
          ? 'Show the job — up to $room more.'
          : 'Show $name the job — up to $room more.',
      libraryLabel: 'Choose photos',
    );
    if (source == null || !mounted) return;
    try {
      _provider.addPhotos(await widget.pickPhotos(source, room));
    } catch (e) {
      // Refused camera or library access is the usual reason; the system has
      // already asked, so this just says why nothing happened.
      final String what = source == ImageSource.camera ? 'camera' : 'photos';
      showError(
        'Latache could not open your $what. Check its access in Settings.',
      );
    }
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
          _ChatHeader(
            conversation: conversation,
            online: model.taskerOnline,
            lastSeen: model.taskerLastSeen,
          ),
          Expanded(
            child: ChatThread(
              messages: model.messages,
              conversation: conversation,
              controller: _scrollController,
              typing: model.taskerTyping,
              onRetry: model.retry,
            ),
          ),
          ChatComposer(
            controller: model.inputController,
            canSend: model.canSend,
            onChanged: model.onInputChanged,
            onSend: _send,
            onAddPhotos: _addPhotos,
            photos: [
              for (final PickedPhoto photo in model.draftPhotos) photo.bytes,
            ],
            maxPhotos: ChatViewModel.maxPhotosPerMessage,
            onRemovePhoto: model.removeDraftPhoto,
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
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// Who the user is talking to, and whether they are there right now.
class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.conversation,
    this.online = false,
    this.lastSeen,
  });

  final Conversation conversation;

  /// As the socket reports it; never assumed.
  final bool online;
  final DateTime? lastSeen;

  /// "Online", "Last seen 5m ago", or — when nothing has been said about
  /// them — the trade they are booked for.
  String get _status {
    if (online) return 'Online';
    if (lastSeen != null) return 'Last seen ${shortRelativeTime(lastSeen!)}';
    return conversation.profession;
  }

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
                online: online,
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
                      _status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: online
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
                tooltip: 'Voice call',
                onTap: () => _call(context, CallType.voice),
              ),
              //we dont need video call in out app.
              // _HeaderAction(
              //   icon: Icons.videocam_outlined,
              //   tooltip: 'Video call',
              //   onTap: () => _call(context, CallType.video),
              // ),
              // _HeaderAction(
              //   icon: Icons.more_vert_rounded,
              //   onTap: () => _notYet(context, 'Conversation options'),
              // ),
            ],
          ),
        ),
      ),
    ),
  );

  /// A call about this booking, over WebRTC. The launcher says why when the
  /// booking's stage or the connection does not allow one.
  void _call(BuildContext context, CallType type) => CallLauncher.start(
    context,
    bookingId: conversation.bookingId,
    status: conversation.bookingStatus,
    party: CallParty(
      id: conversation.otherParty.id,
      name: conversation.name,
      avatar: conversation.photoUrl,
    ),
    type: type,
    serviceName: conversation.profession,
  );

  /// The options menu needs endpoints that are not built yet; it says so
  /// rather than doing nothing when tapped.
  void _notYet(BuildContext context, String what) => ToastMessages.showToast(
    context: context,
    bgColor: AppColor.danger,
    icon: const Icon(Icons.error_outline, color: Colors.white),
    text: '$what is not available yet',
  );
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: tooltip,
    splashRadius: 21,
    icon: Icon(icon, size: 21, color: AppColor.primary),
  );
}
