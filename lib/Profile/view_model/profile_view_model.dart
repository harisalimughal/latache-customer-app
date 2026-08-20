import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Profile/model/saved_address.dart';
import 'package:latache/Profile/model/user_profile.dart';
import 'package:latache/core/shared_prefs.dart';

/// The one view model behind the Profile side of the app: the Profile tab, the
/// Personal Information form, Saved Addresses and the notification feed.
///
/// These are four screens over one account, so they share a view model rather
/// than each fetching its own copy of the user — editing the name on the form
/// updates the header behind it with no plumbing in between.
///
/// The data is seeded locally for now. When the endpoints land, swap the bodies
/// of the private `_fetch*` methods for API calls — the views do not change.
class ProfileViewModel extends ChangeNotifier {
  final SharedPrefs _sharedPrefs = SharedPrefs();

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
    try {
      _loading = true;
      notifyListeners();
      _profile = await _fetchProfile();
      _addresses = await _fetchAddresses();
      _notifications = await _fetchNotifications();
    } catch (e) {
      log(e.toString(), name: 'load | catch | ProfileViewModel');
      _showError('Could not load your profile');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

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
      _profile = _profile.copyWith(
        name: name,
        email: email,
        phone: phoneController.text.trim(),
        dateOfBirth: _dateOfBirth,
      );
      await _persistProfile(_profile);
      _showSuccess('Profile updated');
      return true;
    } catch (e) {
      log(e.toString(), name: 'saveProfile | catch | ProfileViewModel');
      _showError('Could not save your profile');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Deliberately loose: the server is the authority on deliverability, and a
  /// strict client-side pattern only ever rejects addresses that do work.
  bool _looksLikeEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  /// The greeting on Home and Tasks reads the stored sign-in name, so a rename
  /// here has to land in the same place or the two screens disagree.
  Future<void> _persistProfile(UserProfile profile) async {
    await _sharedPrefs.saveUserSignInName(signInUser: profile.name);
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

  int get unreadCount => unreadNotifications.length;

  bool get hasNotifications => _notifications.isNotEmpty;

  void markRead(AppNotification notification) {
    if (notification.read) return;
    _notifications = _notifications
        .map((n) => n.id == notification.id ? n.copyWith(read: true) : n)
        .toList();
    notifyListeners();
  }

  void markAllRead() {
    if (unreadCount == 0) return;
    _notifications =
        _notifications.map((n) => n.copyWith(read: true)).toList();
    notifyListeners();
    _showSuccess('All caught up');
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

  Future<UserProfile> _fetchProfile() async {
    // The stored sign-in name wins over the seed, so the profile agrees with
    // the greeting the user already saw on Home.
    String name = 'Sarah Al-Mansouri';
    try {
      final Object? stored = await _sharedPrefs.getSignInName().timeout(
        const Duration(seconds: 5),
      );
      final String signedIn = (stored ?? '').toString();
      if (signedIn.isNotEmpty) name = signedIn;
    } catch (e) {
      log(e.toString(), name: '_fetchProfile | name | ProfileViewModel');
    }

    return UserProfile(
      name: name,
      email: 'sarah@example.com',
      phone: '+966 55 123 4567',
      tasksDone: 12,
      reviewCount: 9,
      averageRating: 4.8,
      memberSince: DateTime(2025, 1, 12),
    );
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

  Future<List<AppNotification>> _fetchNotifications() async {
    final DateTime now = DateTime.now();
    return [
      AppNotification(
        id: '1',
        kind: NotificationKind.booking,
        title: 'Booking Confirmed',
        body:
            'Your electrician task with Marcus Jensen is confirmed for '
            'tomorrow at 10:00 AM',
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      AppNotification(
        id: '2',
        kind: NotificationKind.payment,
        title: 'Payment Successful',
        body: 'Payment of \$108.90 has been processed successfully',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      AppNotification(
        id: '3',
        kind: NotificationKind.reminder,
        title: 'Task Reminder',
        body:
            'Marcus Jensen will arrive in 2 hours for your electrician task',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      AppNotification(
        id: '4',
        kind: NotificationKind.profile,
        title: 'Profile Updated',
        body: 'Your profile information has been updated successfully',
        createdAt: now.subtract(const Duration(hours: 2)),
        read: true,
      ),
      AppNotification(
        id: '5',
        kind: NotificationKind.cancelled,
        title: 'Task Cancelled',
        body: 'Your plumbing task scheduled for June 20 has been cancelled',
        createdAt: now.subtract(const Duration(days: 1)),
        read: true,
      ),
    ];
  }
}
