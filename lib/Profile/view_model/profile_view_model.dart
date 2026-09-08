import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Profile/model/saved_address.dart';
import 'package:latache/Profile/model/user_profile.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/account_service.dart';
import 'package:latache/services/notifications_service.dart';

/// The one view model behind the Profile side of the app: the Profile tab, the
/// Personal Information form, Saved Addresses and the notification feed.
///
/// These are four screens over one account, so they share a view model rather
/// than each fetching its own copy of the user — editing the name on the form
/// updates the header behind it with no plumbing in between.
///
/// Two endpoints back it:
///
/// * `GET|PATCH /api/auth/me` — the account, and the Personal Information form
/// * `GET /api/notifications` (+ `/unread-count`, `/:id/read`, `/read-all`)
///
/// Saved addresses are the one part still seeded locally; no endpoint was
/// specified for them.
class ProfileViewModel extends ChangeNotifier {
  /// The services are injected so tests can hand in a fake [IDio] without a
  /// network; in the app they are built on the shared [FlutterDio], which is
  /// what attaches the bearer token.
  ProfileViewModel({
    AccountService? account,
    NotificationsService? notifications,
  }) : _account = account ?? AccountService(FlutterDio()),
       _notificationsApi = notifications ?? NotificationsService(FlutterDio());

  final SharedPrefs _sharedPrefs = SharedPrefs();
  final AccountService _account;
  final NotificationsService _notificationsApi;

  // ---------------------------------------------------------------------------
  // Attached views. Several screens share this view model, so each attaches on
  // init and detaches on dispose; errors surface on whichever screen is on top.

  final List<HomeScreenView> _views = [];

  void init({required HomeScreenView view}) {
    view.setViewModel(this);
    _views.add(view);
  }

  void detach(HomeScreenView view) => _views.remove(view);

  void _showError(String msg) {
    if (_views.isNotEmpty) _views.last.showError(msg);
  }

  void _showSuccess(String msg) {
    if (_views.isNotEmpty) _views.last.showSuccess(msg);
  }

  /// Every network failure ends here: the API's own message when it sent one,
  /// and the screen's fallback when it did not.
  void _showApiError(Object error, String fallback) {
    final ApiError apiError = ApiError.from(error);
    log('${apiError.statusCode} ${apiError.displayMessage}',
        name: 'ProfileViewModel');
    _showError(
      apiError.displayMessage.isEmpty ? fallback : apiError.displayMessage,
    );
  }

  /// Called once from the Profile tab's `initState`. Deferred to after the
  /// frame because the first `notifyListeners` would otherwise land mid-build.
  void boot() {
    if (_booted) return;
    _booted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  bool _booted = false;

  // ---------------------------------------------------------------------------
  // The account itself.

  bool _loading = true;
  bool get loading => _loading;

  UserProfile _profile = UserProfile.empty;
  UserProfile get profile => _profile;

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    // The cached login account paints the header immediately; `GET
    // /api/auth/me` then replaces it with what the server actually holds.
    _profile = await _cachedProfile();
    _addresses = await _fetchAddresses();

    // Two independent calls: a failed account should not blank the feed, and a
    // failed feed should not hide the account.
    await Future.wait([_loadAccount(), loadNotifications()]);

    _loading = false;
    notifyListeners();
  }

  Future<void> refresh() => load();

  /// `GET /api/auth/me` — the account as the server holds it.
  ///
  /// A failure is logged rather than shown: the cached account is already on
  /// screen and is very likely correct, so a toast would be complaining about
  /// something the user cannot see.
  Future<void> _loadAccount() async {
    try {
      final AuthUser user = await _account.me();
      _profile = UserProfile.fromAuthUser(user);
      await _cacheAccount(user);
    } catch (e) {
      log(ApiError.from(e).displayMessage,
          name: '_loadAccount | catch | ProfileViewModel');
    }
  }

  // ---------------------------------------------------------------------------
  // Personal Information form.
  //
  // The controllers live here rather than in the screen so the form survives a
  // rebuild, and so `saveProfile` can read the fields without the view handing
  // them over.

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  DateTime? _dateOfBirth;
  DateTime? get dateOfBirth => _dateOfBirth;

  bool _saving = false;
  bool get saving => _saving;

  /// Seeds the form from the stored profile. Called when the form opens, so
  /// abandoning an edit and coming back starts clean rather than half-typed.
  void beginEdit() {
    nameController.text = _profile.name;
    emailController.text = _profile.email;
    phoneController.text = _profile.phone;
    _dateOfBirth = _profile.dateOfBirth;
  }

  void setDateOfBirth(DateTime date) {
    _dateOfBirth = DateUtils.dateOnly(date);
    notifyListeners();
  }

  /// A birthday cannot be in the future, and the picker should not offer one.
  DateTime get lastSelectableBirthday => DateUtils.dateOnly(DateTime.now());

  /// Returns true when the profile was stored, so the caller knows whether to
  /// leave the form open.
  Future<bool> saveProfile() async {
    final String name = nameController.text.trim();
    final String email = emailController.text.trim();

    if (name.isEmpty) {
      _showError('Your name cannot be empty');
      return false;
    }
    if (!_looksLikeEmail(email)) {
      _showError('That email address does not look right');
      return false;
    }

    try {
      _saving = true;
      notifyListeners();

      final AuthUser saved = await _account.updateMe(
        _updateRequestFor(name: name),
      );
      // The server's version wins, not the one just typed — it is what the
      // account now actually holds.
      _profile = UserProfile.fromAuthUser(saved);
      await _cacheAccount(saved);
      _showSuccess('Profile updated');
      return true;
    } catch (e) {
      _showApiError(e, 'Could not save your profile');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Splits what the form collected back into the fields the endpoint takes.
  ///
  /// The email is deliberately absent: `PATCH /api/auth/me` does not accept
  /// one, since changing the address a customer signs in with has to go
  /// through verification rather than a profile form.
  UpdateProfileRequest _updateRequestFor({required String name}) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    final String phone = phoneController.text.trim();
    // "+971501234567" splits into the dial code and the number; anything that
    // does not look like that is sent whole as the number.
    final Match? match = RegExp(r'^(\+\d{1,4})[\s-]?(.*)$').firstMatch(phone);

    return UpdateProfileRequest(
      firstName: parts.isEmpty ? '' : parts.first,
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      phoneCountryCode: match?.group(1),
      phoneNumber: match == null
          ? (phone.isEmpty ? null : phone)
          : match.group(2)?.replaceAll(RegExp(r'[\s-]'), ''),
    );
  }

  /// Deliberately loose: the server is the authority on deliverability, and a
  /// strict client-side pattern only ever rejects addresses that do work.
  bool _looksLikeEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  /// Caches what the server returned.
  ///
  /// The greeting on Home and Tasks reads the stored sign-in name, and the
  /// splash screen replays the cached account, so both have to move with the
  /// server's version or the screens disagree with it.
  Future<void> _cacheAccount(AuthUser user) async {
    try {
      await _sharedPrefs.saveUserSignInName(signInUser: user.fullName);
      await _sharedPrefs.saveEmail(user.email);
      await _sharedPrefs.saveUser(user.toJson());
    } catch (e) {
      log(e.toString(), name: '_cacheAccount | catch | ProfileViewModel');
    }
  }

  /// Photo upload needs the media endpoint, which is not built yet. The button
  /// stays visible so the screen is complete, and says so honestly.
  void changePhoto() =>
      _showError('Photo upload arrives with the media endpoint');

  // ---------------------------------------------------------------------------
  // Saved addresses.

  List<SavedAddress> _addresses = const [];
  List<SavedAddress> get addresses => _addresses;

  int get addressCount => _addresses.length;

  String get addressSummary =>
      '$addressCount saved location${addressCount == 1 ? '' : 's'}';

  SavedAddress? get defaultAddress {
    for (final SavedAddress address in _addresses) {
      if (address.isDefault) return address;
    }
    return null;
  }

  /// Marks one address as the default and hands back the location the rest of
  /// the app should now work against. The caller applies it to the app-wide
  /// service location, which keeps the two view models independent.
  UserLocation setDefaultAddress(SavedAddress address) {
    _addresses = _addresses
        .map((a) => a.copyWith(isDefault: a.id == address.id))
        .toList();
    notifyListeners();
    _showSuccess('${address.label} is now your default address');
    return address.toUserLocation();
  }

  /// Adds a place picked from the location sheet. The first address saved
  /// becomes the default on its own — a lone address that is not the default
  /// would be a puzzle rather than a choice.
  void addAddress({required UserLocation location, AddressKind? kind}) {
    final AddressKind resolved = kind ?? _kindFor(location.label);
    final SavedAddress address = SavedAddress(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: resolved,
      label: location.label.isEmpty ? resolved.defaultLabel : location.label,
      address: location.displayAddress,
      isDefault: _addresses.isEmpty,
    );
    _addresses = [..._addresses, address];
    notifyListeners();
    _showSuccess('${address.label} saved');
  }

  /// Guesses the kind from what the place is called, so a place named "Office"
  /// gets the briefcase without the user picking an icon.
  AddressKind _kindFor(String label) {
    final String lower = label.toLowerCase();
    if (lower.contains('home') || lower.contains('house')) {
      return AddressKind.home;
    }
    if (lower.contains('office') || lower.contains('work')) {
      return AddressKind.office;
    }
    return AddressKind.other;
  }

  void renameAddress(SavedAddress address, String label) {
    final String trimmed = label.trim();
    if (trimmed.isEmpty) return;
    _addresses = _addresses
        .map((a) => a.id == address.id ? a.copyWith(label: trimmed) : a)
        .toList();
    notifyListeners();
  }

  /// Deleting the default promotes whatever is left, so the app is never left
  /// without somewhere to send a tasker.
  void deleteAddress(SavedAddress address) {
    final bool wasDefault = address.isDefault;
    _addresses = _addresses.where((a) => a.id != address.id).toList();
    if (wasDefault && _addresses.isNotEmpty) {
      _addresses = [
        _addresses.first.copyWith(isDefault: true),
        ..._addresses.skip(1),
      ];
    }
    notifyListeners();
    _showSuccess('${address.label} removed');
  }

  // ---------------------------------------------------------------------------
  // Notifications. The bell in every header reads [unreadCount] from here, so
  // marking the feed read updates the badge everywhere at once.

  List<AppNotification> _notifications = const [];
  List<AppNotification> get notifications => _notifications;

  List<AppNotification> get unreadNotifications =>
      _notifications.where((n) => !n.read).toList();

  List<AppNotification> get readNotifications =>
      _notifications.where((n) => n.read).toList();

  /// The backend's own unread total, which counts rows this page has not
  /// loaded. Falls back to counting what is on screen when the server has not
  /// stated one.
  int? _reportedUnread;

  int get unreadCount => _reportedUnread ?? unreadNotifications.length;

  NotificationCategory _category = NotificationCategory.all;
  NotificationCategory get category => _category;

  String _nextCursor = '';
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  bool get hasMoreNotifications => _hasMore;
  bool get loadingMoreNotifications => _loadingMore;

  bool get hasNotifications => _notifications.isNotEmpty;

  bool _notificationsLoading = true;

  /// True until the first fetch comes back, successfully or not.
  bool get notificationsLoading => _notificationsLoading;

  /// `GET /api/notifications` — the feed, and the badge count with it.
  Future<void> loadNotifications({
    NotificationCategory category = NotificationCategory.all,
  }) async {
    try {
      _notificationsLoading = true;
      _category = category;
      notifyListeners();
      final NotificationPage page = await _notificationsApi.notifications(
        category: category,
      );
      _notifications = page.notifications;
      _reportedUnread = page.unreadCount;
      _nextCursor = page.nextCursor;
      _hasMore = page.canLoadMore;
    } catch (e) {
      _notifications = const [];
      _reportedUnread = null;
      _showApiError(e, 'Could not load your notifications');
    } finally {
      _notificationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshNotifications() => loadNotifications(category: _category);

  /// Narrows the feed to one category, re-fetching rather than filtering what
  /// is already loaded — the backend holds more rows than this page does.
  Future<void> setCategory(NotificationCategory category) {
    if (category == _category) return Future<void>.value();
    return loadNotifications(category: category);
  }

  /// Appends the next page. The rows already on screen stay put on failure.
  Future<void> loadMoreNotifications() async {
    if (_loadingMore || _notificationsLoading || !_hasMore) return;
    try {
      _loadingMore = true;
      notifyListeners();
      final NotificationPage page = await _notificationsApi.notifications(
        category: _category,
        cursor: _nextCursor,
        page: _page + 1,
      );
      _notifications = [..._notifications, ...page.notifications];
      _page = page.page;
      _nextCursor = page.nextCursor;
      _hasMore = page.canLoadMore;
      _reportedUnread = page.unreadCount;
    } catch (e) {
      _showApiError(e, 'Could not load more notifications');
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  /// `GET /api/notifications/unread-count` — the badge on its own.
  ///
  /// Cheaper than the whole feed, so any screen showing the bell can keep the
  /// number honest without fetching rows it will not draw.
  Future<void> refreshUnreadCount() async {
    try {
      _reportedUnread = await _notificationsApi.unreadCount();
      notifyListeners();
    } catch (e) {
      // The badge is not worth a toast; the count simply stays as it was.
      log(ApiError.from(e).displayMessage,
          name: 'refreshUnreadCount | catch | ProfileViewModel');
    }
  }

  /// `PATCH /api/notifications/:id/read`.
  ///
  /// Optimistic: the row dims immediately and the call catches up. A failure
  /// puts it back, rather than leaving a notification the server still
  /// considers unread looking read.
  Future<void> markRead(AppNotification notification) async {
    if (notification.read) return;
    _applyRead(notification.id, true);
    try {
      final AppNotification updated = await _notificationsApi.markRead(
        notification.id,
      );
      // Replace with the server's row: it carries the real `readAt`.
      _notifications = _notifications
          .map((n) => n.id == updated.id ? updated : n)
          .toList();
      // Keep the badge in step without re-fetching the count.
      _reportedUnread = _reportedUnread == null
          ? null
          : (_reportedUnread! - 1).clamp(0, 1 << 30);
      notifyListeners();
    } catch (e) {
      _applyRead(notification.id, false);
      _showApiError(e, 'Could not mark that as read');
    }
  }

  void _applyRead(String id, bool read) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(read: read) : n)
        .toList();
    notifyListeners();
  }

  /// `POST /api/notifications/read-all`.
  Future<void> markAllRead() async {
    if (unreadCount == 0) return;
    final List<AppNotification> before = _notifications;
    _notifications = _notifications.map((n) => n.copyWith(read: true)).toList();
    final int? previousUnread = _reportedUnread;
    _reportedUnread = 0;
    notifyListeners();

    try {
      await _notificationsApi.markAllRead();
      _showSuccess('All caught up');
    } catch (e) {
      _notifications = before;
      _reportedUnread = previousUnread;
      notifyListeners();
      _showApiError(e, 'Could not mark them all as read');
    }
  }

  // ---------------------------------------------------------------------------
  // Sign out.

  /// Wipes the stored session. The caller is left to clear the service
  /// location and send the user back to login, since only it holds the
  /// navigator.
  Future<void> logOut() async {
    try {
      await _sharedPrefs.clearSharedPreData();
      _profile = UserProfile.empty;
      _addresses = const [];
      _notifications = const [];
      _booted = false;
      notifyListeners();
    } catch (e) {
      log(e.toString(), name: 'logOut | catch | ProfileViewModel');
      _showError('Could not sign you out');
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Seed data, to be replaced by API calls.

  /// The account as it was cached at sign-in — name, email, phone, photo, join
  /// date and the three counts.
  ///
  /// Only a first paint: [_loadAccount] replaces it with what the server holds
  /// as soon as `GET /api/auth/me` answers. It is read first so the header is
  /// never blank while that call is in flight.
  ///
  /// A guest never wrote one, so this falls back to whatever the app does
  /// know (the stored sign-in name and email) rather than showing a stranger's
  /// details.
  Future<UserProfile> _cachedProfile() async {
    try {
      final Map<String, dynamic>? cached = await _sharedPrefs.getUser().timeout(
        const Duration(seconds: 5),
      );
      if (cached != null) {
        final UserProfile profile =
            UserProfile.fromAuthUser(AuthUser.fromJson(cached));
        // A rename made on the form is saved to the sign-in name, which the
        // Home greeting also reads; prefer it so the two never disagree.
        final String signedIn = await _storedSignInName();
        return signedIn.isEmpty || signedIn == profile.name
            ? profile
            : profile.copyWith(name: signedIn);
      }
    } catch (e) {
      log(e.toString(), name: '_cachedProfile | catch | ProfileViewModel');
    }

    return UserProfile(
      name: await _storedSignInName(),
      email: await _storedEmail(),
      phone: '',
    );
  }

  Future<String> _storedSignInName() async {
    try {
      final Object? stored = await _sharedPrefs.getSignInName().timeout(
        const Duration(seconds: 5),
      );
      return (stored ?? '').toString();
    } catch (e) {
      log(e.toString(), name: '_storedSignInName | ProfileViewModel');
      return '';
    }
  }

  Future<String> _storedEmail() async {
    try {
      final Object? stored = await _sharedPrefs.getEmail().timeout(
        const Duration(seconds: 5),
      );
      return (stored ?? '').toString();
    } catch (e) {
      log(e.toString(), name: '_storedEmail | ProfileViewModel');
      return '';
    }
  }

  Future<List<SavedAddress>> _fetchAddresses() async => const [
    SavedAddress(
      id: '1',
      kind: AddressKind.home,
      label: 'Home',
      address: 'Al-Malqa District, Building 42',
      city: 'Riyadh',
      isDefault: true,
    ),
    SavedAddress(
      id: '2',
      kind: AddressKind.office,
      label: 'Office',
      address: 'King Abdullah Financial District',
      city: 'Riyadh',
    ),
  ];
}
