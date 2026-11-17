import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';
import 'dart:typed_data';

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
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/account_service.dart';
import 'package:latache/services/addresses_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:latache/services/notifications_service.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/account_boot.dart';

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
/// * `GET|POST /api/addresses` (+ `PATCH|DELETE /:id`) — Saved Addresses
class ProfileViewModel extends ChangeNotifier with AccountBoot {
  /// The services are injected so tests can hand in a fake [IDio] without a
  /// network; in the app they are built on the shared [FlutterDio], which is
  /// what attaches the bearer token.
  ProfileViewModel({
    AccountService? account,
    NotificationsService? notifications,
    AddressesService? addresses,
    UploadsService? uploads,
    RealtimeService? realtime,
  }) : _realtimeOverride = realtime,
       _account = account ?? AccountService(FlutterDio()),
       _notificationsApi = notifications ?? NotificationsService(FlutterDio()),
       _addressesApi = addresses ?? AddressesService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio()) {
    // From the start, not from the first feed load: the bell's badge is on
    // every header, whether or not the feed has been opened.
    _listenLive();
  }

  final SharedPrefs _sharedPrefs = SharedPrefs();
  final RealtimeService? _realtimeOverride;
  final AccountService _account;
  final UploadsService _uploads;
  final NotificationsService _notificationsApi;
  final AddressesService _addressesApi;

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
    log(
      '${apiError.statusCode} ${apiError.displayMessage}',
      name: 'ProfileViewModel',
    );
    _showError(
      apiError.displayMessage.isEmpty ? fallback : apiError.displayMessage,
    );
  }

  @override
  bool get hasView => _views.isNotEmpty;

  @override
  void settleWithoutAccount() {
    _loading = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // The account itself.

  bool _loading = true;
  bool get loading => _loading;

  UserProfile _profile = UserProfile.empty;
  UserProfile get profile => _profile;

  @override
  Future<void> load() async {
    markBooted();
    _loading = true;
    notifyListeners();

    // The cached login account paints the header immediately; `GET
    // /api/auth/me` then replaces it with what the server actually holds.
    _profile = await _cachedProfile();

    // Three independent calls: a failed account should not blank the feed, and
    // a failed feed should not hide the account or the addresses.
    await Future.wait([_loadAccount(), loadNotifications(), loadAddresses()]);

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
      log(
        ApiError.from(e).displayMessage,
        name: '_loadAccount | catch | ProfileViewModel',
      );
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
  final TextEditingController bioController = TextEditingController();
  static const int bioMaxLength = 1000;

  bool _saving = false;
  bool get saving => _saving;

  /// Seeds the form from the stored profile. Called when the form opens, so
  /// abandoning an edit and coming back starts clean rather than half-typed.
  void beginEdit() {
    nameController.text = _profile.name;
    emailController.text = _profile.email;
    phoneController.text = _profile.phone;
    bioController.text = _profile.bio;
  }

  /// The form differs from what is stored, so there is something to save.
  /// Email is read-only, so it is not compared.
  bool get hasChanges =>
      nameController.text.trim() != _profile.name.trim() ||
      phoneController.text.trim() != _profile.phone.trim() ||
      bioController.text.trim() != _profile.bio.trim();

  /// Returns true when the profile was stored, so the caller knows whether to
  /// leave the form open.
  Future<bool> saveProfile() async {
    final String name = nameController.text.trim();

    if (name.isEmpty) {
      _showError(appText.errNameEmpty);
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
      _showSuccess(appText.okProfileUpdated);
      return true;
    } catch (e) {
      _showApiError(e, appText.errCouldNotSaveProfile);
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
      bio: bioController.text.trim() == _profile.bio.trim()
          ? null
          : bioController.text.trim(),
      firstName: parts.isEmpty ? '' : parts.first,
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      phoneCountryCode: match?.group(1),
      phoneNumber: match == null
          ? (phone.isEmpty ? null : phone)
          : match.group(2)?.replaceAll(RegExp(r'[\s-]'), ''),
    );
  }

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

  /// The photo being uploaded, shown in the avatar straight away so the change
  /// is visible before the network catches up. Null when nothing is in flight.
  Uint8List? _pendingPhoto;
  Uint8List? get pendingPhoto => _pendingPhoto;

  bool get uploadingPhoto => _pendingPhoto != null;

  /// Sets a new profile photo: up to Cloudinary through
  /// `POST /api/uploads/single`, then its URL onto the account with
  /// `PATCH /api/auth/me`.
  ///
  /// Saved on its own, not with the form's "Save Changes" — the way a changed
  /// avatar works everywhere else, and so a half-edited form is never sent
  /// along with it. The picker has already shrunk the image, which keeps it
  /// well inside what the upload route accepts.
  ///
  /// Returns whether the account now shows the new photo. On failure the old
  /// photo stays, and the reason is shown.
  Future<bool> changePhoto({
    required Uint8List bytes,
    required String filename,
    required String mimeType,
  }) async {
    if (uploadingPhoto) return false;
    _pendingPhoto = bytes;
    notifyListeners();
    try {
      final UploadedFile file = await _uploads.uploadSingle(
        bytes: bytes,
        filename: filename,
        mimeType: mimeType,
        folder: UploadFolder.customerProfiles,
      );
      final AuthUser saved = await _account.updateMe(
        UpdateProfileRequest(profilePicture: file.secureUrl),
      );
      // The server's version, as with every save — and the avatar in the
      // header, the Profile tab and this form all read it from here.
      _profile = UserProfile.fromAuthUser(saved);
      await _cacheAccount(saved);
      _showSuccess(appText.okProfilePhotoUpdated);
      return true;
    } catch (e) {
      _showApiError(e, appText.errCouldNotUpdatePhoto);
      return false;
    } finally {
      _pendingPhoto = null;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Saved addresses.
  //
  // Every mutation is applied to the list first and sent afterwards: these are
  // one-tap actions on a list the user is looking at, so waiting on the network
  // before the row moves would read as the tap not having landed. A failure
  // puts the previous list back and says why.

  List<SavedAddress> _addresses = const [];
  List<SavedAddress> get addresses => _addresses;

  bool _addressesLoading = true;

  /// True until the first fetch comes back, successfully or not.
  bool get addressesLoading => _addressesLoading;

  int get addressCount => _addresses.length;

  String get addressSummary =>
      '$addressCount saved location${addressCount == 1 ? '' : 's'}';

  SavedAddress? get defaultAddress {
    for (final SavedAddress address in _addresses) {
      if (address.isDefault) return address;
    }
    return null;
  }

  /// `GET /api/addresses` — the saved places, default first.
  Future<void> loadAddresses() async {
    try {
      _addressesLoading = true;
      notifyListeners();
      final PagedResponse<SavedAddress> page = await _addressesApi.addresses();
      _addresses = page.items;
    } catch (e) {
      // The rows already on screen stay. This runs on every open, so a failed
      // re-read would otherwise replace a correct list with "No saved
      // addresses yet." — which is not a blank state, it is a false one. The
      // toast says what actually happened.
      _showApiError(e, appText.errCouldNotLoadAddresses);
    } finally {
      _addressesLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshAddresses() => loadAddresses();

  /// `PATCH /api/addresses/:id` with `isDefault: true`.
  ///
  /// Marks one address as the default and hands back the location the rest of
  /// the app should now work against; the caller applies it to the app-wide
  /// service location, which keeps the two view models independent. Returns
  /// null when the change did not stick, so the caller leaves the app-wide
  /// location where it was.
  ///
  /// The backend clears the flag on whichever address held it, so only the one
  /// being promoted is sent — but the local list has to be corrected for both,
  /// or two rows would wear the badge until the next fetch.
  Future<UserLocation?> setDefaultAddress(SavedAddress address) async {
    if (address.isDefault) return address.toUserLocation();

    final List<SavedAddress> before = _addresses;
    _addresses = _promoteDefault(_addresses, address.id);
    notifyListeners();

    try {
      final SavedAddress saved = await _addressesApi.update(
        address.id,
        const AddressRequest(isDefault: true),
      );
      _addresses = _promoteDefault([
        for (final SavedAddress a in _addresses) a.id == saved.id ? saved : a,
      ], saved.id);
      notifyListeners();
      _showSuccess('${saved.label} is now your default address');
      return saved.toUserLocation();
    } catch (e) {
      _addresses = before;
      notifyListeners();
      _showApiError(e, appText.errCouldNotSetDefaultAddress);
      return null;
    }
  }

  /// Exactly one row wears the flag, and the one that does leads the list.
  List<SavedAddress> _promoteDefault(List<SavedAddress> from, String id) {
    final List<SavedAddress> marked = [
      for (final SavedAddress a in from) a.copyWith(isDefault: a.id == id),
    ];
    marked.sort((a, b) {
      if (a.isDefault == b.isDefault) return 0;
      return a.isDefault ? -1 : 1;
    });
    return marked;
  }

  /// `POST /api/addresses` — adds a place picked from the location sheet.
  ///
  /// The first address saved becomes the default on its own: a lone address
  /// that is not the default would be a puzzle rather than a choice.
  ///
  /// The picker hands over one formatted address rather than a broken-out
  /// street, city and area, so the whole line is sent as `address` and the
  /// other two are left for the backend to fill in from the coordinates.
  /// Returns the stored address, or null when it could not be saved.
  Future<SavedAddress?> addAddress({
    required UserLocation location,
    String? label,
  }) async {
    final String line = location.displayAddress.trim();
    if (line.isEmpty) {
      _showError(appText.errNoAddressToSave);
      return null;
    }

    final String name = (label ?? location.label).trim();
    final bool first = _addresses.isEmpty;

    try {
      final SavedAddress saved = await _addressesApi.create(
        AddressRequest(
          label: name.isEmpty ? AddressKindX.forLabel(line).defaultLabel : name,
          address: line,
          latitude: location.latitude,
          longitude: location.longitude,
          // Only asserted for the first one. Sending `false` otherwise would
          // be the client deciding an existing default should stay, which is
          // the backend's call to make.
          isDefault: first ? true : null,
        ),
      );
      _addresses = saved.isDefault
          ? _promoteDefault([..._addresses, saved], saved.id)
          : [..._addresses, saved];
      notifyListeners();
      _showSuccess('${saved.label} saved');
      return saved;
    } catch (e) {
      _showApiError(e, appText.errCouldNotSaveAddress);
      return null;
    }
  }

  /// `PATCH /api/addresses/:id` — a new name, a new place on the map, or
  /// both. Only what changed is sent. Returns the saved address, or null when
  /// nothing changed or it failed (with the row put back as it was).
  Future<SavedAddress?> updateAddress(
    SavedAddress address, {
    String? label,
    UserLocation? location,
  }) async {
    final String? name = label?.trim();
    final bool renamed =
        name != null && name.isNotEmpty && name != address.label;
    final bool moved =
        location != null &&
        location.hasCoordinates &&
        (location.latitude != address.latitude ||
            location.longitude != address.longitude);
    if (!renamed && !moved) return null;

    final List<SavedAddress> before = _addresses;
    _addresses = [
      for (final SavedAddress a in _addresses)
        a.id == address.id
            ? a.copyWith(
                label: renamed ? name : null,
                address: moved ? location.displayAddress : null,
                latitude: moved ? location.latitude : null,
                longitude: moved ? location.longitude : null,
              )
            : a,
    ];
    notifyListeners();

    try {
      final SavedAddress saved = await _addressesApi.update(
        address.id,
        AddressRequest(
          label: renamed ? name : null,
          address: moved ? location.displayAddress : null,
          latitude: moved ? location.latitude : null,
          longitude: moved ? location.longitude : null,
        ),
      );
      _addresses = [
        for (final SavedAddress a in _addresses) a.id == saved.id ? saved : a,
      ];
      notifyListeners();
      return saved;
    } catch (e) {
      _addresses = before;
      notifyListeners();
      _showApiError(
        e,
        moved
            ? appText.errCouldNotUpdateAddress
            : appText.errCouldNotRenameAddress,
      );
      return null;
    }
  }

  /// `DELETE /api/addresses/:id`.
  ///
  /// Deleting the default promotes whatever is left, so the app is never left
  /// without somewhere to send a tasker. That promotion is local only — the
  /// backend picks its own successor, and the next fetch is what settles it.
  ///
  /// Returns whether the address is gone, so a caller holding the app-wide
  /// service location knows whether it now points at something deleted. The
  /// view model does not touch that location itself: only the caller has the
  /// [HomeViewModel], which is what keeps the two independent.
  Future<bool> deleteAddress(SavedAddress address) async {
    final List<SavedAddress> before = _addresses;
    final List<SavedAddress> remaining = _addresses
        .where((a) => a.id != address.id)
        .toList();
    _addresses = address.isDefault && remaining.isNotEmpty
        ? _promoteDefault(remaining, remaining.first.id)
        : remaining;
    notifyListeners();

    try {
      await _addressesApi.remove(address.id);
      _showSuccess('${address.label} removed');
      return true;
    } catch (e) {
      _addresses = before;
      notifyListeners();
      _showApiError(e, appText.errCouldNotRemoveAddress);
      return false;
    }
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

  // Live. A notification created, read or cleared anywhere — this device,
  // another one, the server — reaches the feed and the bell over the socket.

  StreamSubscription<RealtimeEvent>? _liveNotifications;
  StreamSubscription<void>? _liveReconnects;

  RealtimeService get _realtime => _realtimeOverride ?? RealtimeService.shared;

  /// Starts following `notification:*` pushes. Idempotent; called when the
  /// feed first loads.
  void _listenLive() {
    _liveNotifications ??= _realtime.events.listen(_onLiveEvent);
    _liveReconnects ??= _realtime.reconnected.listen(
      (_) => refreshUnreadCount(),
    );
  }

  void _onLiveEvent(RealtimeEvent event) {
    switch (event.name) {
      case RealtimeServerEvent.notificationCreated:
        final AppNotification incoming = AppNotification.fromJson(event.data);
        if (incoming.id.isEmpty ||
            _notifications.any((n) => n.id == incoming.id)) {
          return;
        }
        if (_category == NotificationCategory.all ||
            _category == incoming.category) {
          _notifications = [incoming, ..._notifications];
        }
        if (!incoming.read) {
          _reportedUnread = (_reportedUnread ?? unreadNotifications.length) + 1;
        }
        notifyListeners();
      case RealtimeServerEvent.notificationRead:
        final String id = asText(event.data['id']);
        final AppNotification? row = _notifications
            .where((n) => n.id == id)
            .firstOrNull;
        if (row == null || row.read) {
          // Read on another device, and not on this page: the count is what
          // is left to correct.
          if (row == null) refreshUnreadCount();
          return;
        }
        _notifications = _notifications
            .map((n) => n.id == id ? n.copyWith(read: true) : n)
            .toList();
        if (_reportedUnread != null) {
          _reportedUnread = (_reportedUnread! - 1).clamp(0, 1 << 30);
        }
        notifyListeners();
      case RealtimeServerEvent.notificationsReadAll:
        _notifications = _notifications
            .map((n) => n.read ? n : n.copyWith(read: true))
            .toList();
        _reportedUnread = 0;
        notifyListeners();
    }
  }

  /// `GET /api/notifications` — the feed, and the badge count with it.
  Future<void> loadNotifications({
    NotificationCategory category = NotificationCategory.all,
  }) async {
    _listenLive();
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
      _showApiError(e, appText.errCouldNotLoadNotifications);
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
      _showApiError(e, appText.errCouldNotLoadMoreNotifications);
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
      log(
        ApiError.from(e).displayMessage,
        name: 'refreshUnreadCount | catch | ProfileViewModel',
      );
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
      _showApiError(e, appText.errCouldNotMarkRead);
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
      _showSuccess(appText.okAllCaughtUp);
    } catch (e) {
      _notifications = before;
      _reportedUnread = previousUnread;
      notifyListeners();
      _showApiError(e, appText.errCouldNotMarkAllRead);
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
      resetBoot();
      notifyListeners();
    } catch (e) {
      log(e.toString(), name: 'logOut | catch | ProfileViewModel');
      _showError(appText.errCouldNotSignOut);
    }
  }

  @override
  void dispose() {
    _liveNotifications?.cancel();
    _liveReconnects?.cancel();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    bioController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // The cached account, read before the network answers.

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
        final UserProfile profile = UserProfile.fromAuthUser(
          AuthUser.fromJson(cached),
        );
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
}
