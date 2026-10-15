import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/core/notifications/push_notifications.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/guest_service.dart';
import 'package:latache/services/logout_service.dart';

/// Who the app is currently acting as.
enum SessionKind {
  /// Nothing decided yet — the splash screen is still working it out.
  unknown,

  /// Browsing on a guest token. The catalogue works; anything that belongs to
  /// a person does not.
  guest,

  /// A real account.
  member,
}

/// The app's answer to "who is using this?", and the one place that decides
/// what a guest is allowed to do.
///
/// A guest is not a signed-out user: they hold a real bearer token from
/// `POST /api/guest/token`, stored in the same slot as a member's, so every
/// service in the app authenticates them without knowing guests exist. What
/// separates the two is [kind], and the gates below read it.
///
/// Provided at the app root so any screen can ask, and a `ChangeNotifier` so
/// signing in updates the nav bar and the gates at once.
class SessionViewModel extends ChangeNotifier {
  SessionViewModel({
    GuestService? guests,
    SharedPrefs? prefs,
    this._realtime,
    this._push,
    LogoutService? logout,
  }) : _guests = guests ?? GuestService(FlutterDio()),
       _logoutService = logout ?? LogoutService(FlutterDio()),
       _prefs = prefs ?? SharedPrefs();

  final GuestService _guests;
  final LogoutService _logoutService;
  final SharedPrefs _prefs;

  /// The live connection belongs to an account: it opens when one signs in
  /// and closes when they leave. Read at call time rather than captured, so
  /// the app-wide connection can be swapped (the tests make it inert).
  final RealtimeService? _realtime;
  RealtimeService get _live => _realtime ?? RealtimeService.shared;

  /// Push registration belongs to an account too: registered on sign-in, and
  /// given up on the way out.
  final PushNotifications? _push;
  PushNotifications get _pushes => _push ?? PushNotifications.shared;

  SessionKind _kind = SessionKind.unknown;
  SessionKind get kind => _kind;

  bool get isGuest => _kind == SessionKind.guest;
  bool get isMember => _kind == SessionKind.member;

  /// True before the splash has decided, so a screen can wait rather than
  /// briefly treating a member as a guest.
  bool get isResolved => _kind != SessionKind.unknown;

  String _guestId = '';
  String get guestId => _guestId;

  // ---------------------------------------------------------------------------
  // What a guest may do.
  //
  // Stated once, here, rather than as an `isGuest` check scattered through the
  // screens: the list of what needs an account is a product decision, and it
  // should be readable in one place.

  /// Browsing the catalogue — services, taskers, profiles, reviews and
  /// availability — is open. That is the whole point of a guest session: see
  /// what the app offers before committing to an account.
  bool get canBrowse => true;

  /// Booking, chat, the wallet, the task list and the account itself all
  /// belong to a person. A guest has no bookings to list, no one to message
  /// and no balance to spend, so these are the gates.
  bool get canBook => isMember;
  bool get canMessage => isMember;
  bool get canUseWallet => isMember;
  bool get canViewTasks => isMember;
  bool get canManageAccount => isMember;

  /// Hearting a tasker is stored against the account, so it needs one.
  bool get canSaveFavourites => isMember;

  // ---------------------------------------------------------------------------

  /// Decides who is using the app, and makes sure there is a usable token
  /// either way. Called once, by the splash screen.
  ///
  /// A stored member session wins: [signedIn] is what the sign-in flow calls
  /// once it has replayed those credentials, so this only has to handle the
  /// case where nobody is signed in.
  ///
  /// Returns false when even a guest session could not be started, which is
  /// the one case the app cannot browse in — the caller sends the user to
  /// sign in instead of to a dashboard whose every call would 401.
  Future<bool> startAsGuest() async {
    final GuestSession? stored = await _storedGuest();
    if (stored != null && stored.isLive) {
      // Still valid, so it is reused rather than a new one minted on every
      // launch — the backend would otherwise accumulate a guest per app open.
      _adoptGuest(stored);
      return true;
    }

    try {
      final GuestSession session = await _guests.token(
        deviceId: await _deviceId(),
      );
      await _prefs.saveAccessCode(session.token);
      await _prefs.saveGuestSession(
        guestId: session.guestId,
        expiresAt: session.expiresAt?.toIso8601String() ?? '',
      );
      _adoptGuest(session);
      return true;
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: 'startAsGuest | catch | SessionViewModel',
      );
      return false;
    }
  }

  void _adoptGuest(GuestSession session) {
    _guestId = session.guestId;
    _kind = SessionKind.guest;
    notifyListeners();
  }

  /// A real account has taken over.
  ///
  /// The guest record is cleared rather than kept alongside: the bearer token
  /// in shared preferences is now the member's, so a lingering `is_guest` flag
  /// would have the gates locking a signed-in user out of their own account.
  Future<void> signedIn() async {
    try {
      await _prefs.clearGuestSession();
    } catch (e) {
      log(e.toString(), name: 'signedIn | catch | SessionViewModel');
    }
    _guestId = '';
    _kind = SessionKind.member;
    notifyListeners();
    // After the guest record is cleared, so the socket reads the member's
    // token. Restarted rather than started: the previous account's rooms must
    // not carry over.
    _live.restart();
    _pushes.start();
  }

  /// Signed out, and back to browsing.
  ///
  /// The app stays usable rather than dead-ending on a login screen: the
  /// catalogue is public, and someone who has just left their account is
  /// exactly who might want to look around before deciding to return.
  ///
  /// Returns whether a guest session could be started.
  /// Called before the stored session is wiped: unregistering this device for
  /// push needs the bearer token that is about to go.
  /// Also ends the server-side session, for the same reason: it needs the
  /// token that is about to go.
  Future<void> leavingAccount() async {
    await _pushes.stop();
    await _logoutService.logout();
  }

  Future<bool> signedOut() async {
    _live.stop();
    _kind = SessionKind.unknown;
    _guestId = '';
    notifyListeners();
    return startAsGuest();
  }

  /// Reads back a guest session stored on a previous launch. Null when there
  /// is none, or when what was stored is unusable.
  Future<GuestSession?> _storedGuest() async {
    try {
      if (!await _prefs.getIsGuest()) return null;
      final Object? token = await _prefs.getAccessCode();
      final String value = (token ?? '').toString();
      if (value.isEmpty) return null;
      return GuestSession.stored(
        guestId: (await _prefs.getGuestId()) ?? '',
        token: value,
        expiresAt: (await _prefs.getGuestExpiry()) ?? '',
      );
    } catch (e) {
      log(e.toString(), name: '_storedGuest | catch | SessionViewModel');
      return null;
    }
  }

  Future<String> _deviceId() async {
    try {
      return await _prefs.deviceId();
    } catch (e) {
      // Optional metadata, never a reason to fail the call that gets the user
      // into the app.
      log(e.toString(), name: '_deviceId | catch | SessionViewModel');
      return '';
    }
  }
}
