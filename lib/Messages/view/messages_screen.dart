import 'package:latache/Utils/glass.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Third tab: every conversation the user has with a tasker, newest first.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen>
    implements HomeScreenView {
  late ChatViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    _provider.boot();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Opens inside this tab, so the nav bar stays on screen.
  void _openChat(Conversation conversation) {
    _provider.openConversation(conversation);
    pushScreen(context, withNavBar: true, screen: const ChatScreen());
  }

  @override
  Widget build(BuildContext context) {
    final ChatViewModel model = context.watch<ChatViewModel>();

    return Scaffold(
      backgroundColor: AppColor.page,
      body: GlassPage(child: Column(
        children: [
          BrandTopBar(
            title: AppLocalizations.of(context).msgTitle,
            showBack: false,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  MaxWidthBox(
                    child: Column(
                      children: [
                        for (final Conversation conversation
                            in model.conversations)
                          ConversationRow(
                            conversation: conversation,
                            online: model.isOnline(conversation),
                            onTap: () => _openChat(conversation),
                          ),
                        if (model.conversations.isEmpty && !model.loading)
                          EmptyStateBox(
                            icon: Icons.chat_bubble_outline_rounded,
                            message: AppLocalizations.of(context)
                                .uiNoConversations,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      )),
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
