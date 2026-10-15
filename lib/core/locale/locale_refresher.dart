import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/locale/locale_controller.dart';
import 'package:provider/provider.dart';

/// Fetches again, in the new language, whatever the server had translated.
///
/// Changing the language rebuilds every widget, which is enough for the app's
/// own words — they come from the generated translations. It is **not** enough
/// for anything the server translated: service names, dashboard copy, the
/// notification feed. Those were fetched over a connection that asked for the
/// old language and would sit there, stale, until the app was restarted.
///
/// This sits above the screens so one subscription covers all of them, rather
/// than every view model having to know the language can change.
class LocaleRefresher extends StatefulWidget {
  const LocaleRefresher({super.key, required this.child});

  final Widget child;

  @override
  State<LocaleRefresher> createState() => _LocaleRefresherState();
}

class _LocaleRefresherState extends State<LocaleRefresher> {
  StreamSubscription<void>? _changes;

  @override
  void initState() {
    super.initState();
    _changes = context.read<LocaleController?>()?.changed.listen((_) {
      _refetch();
    });
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  /// Each is independent: one that fails costs its own screen, not the rest.
  void _refetch() {
    if (!mounted) return;
    _quietly('home', () => context.read<HomeViewModel?>()?.load());
    _quietly(
      'overview',
      () => context.read<HomeViewModel?>()?.refreshOverview(),
    );
    _quietly('tasks', () => context.read<TaskerViewModel?>()?.refresh());
    _quietly('chat', () => context.read<ChatViewModel?>()?.load());
    _quietly('wallet', () => context.read<WalletViewModel?>()?.load());
    // The feed is rendered per locale by the server on every read, so it comes
    // back in the new language too.
    _quietly(
      'profile',
      () => context.read<ProfileViewModel?>()?.refreshNotifications(),
    );
  }

  void _quietly(String what, void Function() run) {
    try {
      run();
    } catch (e) {
      log(e.toString(), name: '$what | LocaleRefresher');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
