import 'package:flutter/widgets.dart';

/// The first load of a tab whose data belongs to an account.
///
/// Tasks, Messages, Wallet and Profile are each one person's own bookings,
/// threads, money and account. A guest has none of them, and asking for them
/// only earns a 401 — so these tabs must not fetch until there is an account.
///
/// The tab's `initState` cannot be trusted to decide that. The tab view builds
/// a tab's screen the moment it is selected, *before* the dashboard's guest
/// gate bounces the guest back to Home, so a screen that loads from
/// `initState` has already fired its calls by the time the gate speaks.
///
/// And `initState` runs once. The shell keeps a visited tab alive, so after a
/// guest signs in and comes back to the same dashboard, a tab they touched as
/// a guest never loads again on its own — it sits on whatever it failed to
/// fetch until it is pulled down by hand.
///
/// So the decision lives here instead: the screen asks to [boot], the
/// dashboard says whether there is an account through [readsAccount], and
/// gaining one re-boots any tab that is already on screen.
mixin AccountBoot on ChangeNotifier {
  /// Whether this tab may make account calls.
  ///
  /// Defaults to true, so a screen rendered on its own — a test, a deep link —
  /// behaves as it always has. The dashboard turns it off for a guest and
  /// back on when they sign in.
  bool get readsAccount => _readsAccount;
  bool _readsAccount = true;

  set readsAccount(bool value) {
    if (_readsAccount == value) return;
    _readsAccount = value;
    if (!value) return;
    // An account has just arrived. A tab that is already on screen holds
    // nothing it fetched for it, and its `initState` will not run again, so
    // it is booted here. One that has not been opened loads when it is.
    _booted = false;
    if (hasView) boot();
  }

  bool _booted = false;

  /// The tab's first load, run once per account.
  ///
  /// Called from the screen's `initState` and from the dashboard, in either
  /// order, so it is idempotent. Deferred to after the frame because the first
  /// `notifyListeners` would otherwise land mid-build.
  void boot() {
    if (_booted) return;
    if (!_readsAccount) {
      // Nothing is coming, so the tab shows its empty state rather than
      // sitting on skeletons for data a guest will never be given.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => settleWithoutAccount(),
      );
      return;
    }
    _booted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  /// Called at the top of [load], so a pull-to-refresh that beats [boot] to
  /// it counts as the first load rather than being followed by a second.
  @protected
  void markBooted() => _booted = true;

  /// Forgets that the tab has loaded, so the next account to use it fetches
  /// its own data rather than inheriting the last one's — for sign-out.
  @protected
  void resetBoot() => _booted = false;

  /// Whether the tab's screen is currently attached.
  @protected
  bool get hasView;

  /// Fetches everything the tab shows.
  Future<void> load();

  /// Takes the tab out of its loading state without fetching, for a guest.
  @protected
  void settleWithoutAccount();
}
