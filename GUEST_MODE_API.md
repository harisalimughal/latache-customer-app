# Guest Mode — API Integration

The app opens on the dashboard, not the login screen. Someone who has just
installed it can browse the catalogue immediately; the parts that belong to a
person ask them to sign in at the moment they reach for one.

---

## 1. The one endpoint

| Endpoint | Auth | Service | Called by |
|----------|------|---------|-----------|
| `POST /api/guest/token` | **Public** | `GuestService.token()` | `SessionViewModel.startAsGuest()` |

```json
// request                          // response
{"deviceId": "optional"}            {"guestId": "guest_5f3d…", "token": "…", "expiresAt": "…"}
```

`deviceId` is a stable per-install id, minted once into shared preferences and
sent so the backend can recognise a returning device. It is omitted rather than
sent empty when it cannot be read.

Sent through the **public** transport (`iLogin` — `x-api-key`, no bearer). This
is what a device with no credential calls; attaching a stale or expired bearer
would be offering one the endpoint has no use for.

---

## 2. The design decision that made this small

**The guest token is stored in the same slot as a member's** —
`SharedPrefs.accessCodeKey`, which `FlutterDio._accessCode()` already reads into
`Authorization: Bearer …` on every authenticated call.

So **no service changed**. Not one. `/api/services`, `/api/taskers`,
`/api/taskers/:id/reviews`, availability — all of them authenticate a guest
without knowing guests exist. What separates a guest from a member is
`SessionViewModel.kind`, and only the UI reads it.

The alternative — a parallel "guest dio", or an `isGuest` check inside each
service — would have touched every file in `lib/services/` to express something
none of them care about.

---

## 3. Who is using the app

`SessionViewModel` (`lib/core/session.dart`), provided at the app root.

| State | Meaning |
|---|---|
| `unknown` | The splash has not decided yet |
| `guest` | Browsing on a guest token |
| `member` | A real account |

| Transition | When |
|---|---|
| `startAsGuest()` | Splash finds no stored credentials; "Continue as guest" on login |
| `signedIn()` | Login succeeds, or the splash replays a stored session |
| `signedOut()` | Log out — mints a fresh guest so the app stays usable |

**A live stored token is reused.** Minting on every launch would leave the
backend with one guest per app open. Expiry is checked with a minute of slack
for clock skew, so the app renews just before the backend starts refusing
rather than just after. A token with **no** `expiresAt` is treated as having no
known expiry, not as expired.

**A failed mint is reported, not swallowed.** `startAsGuest()` returns false and
the splash sends the user to sign in — every dashboard call would 401 otherwise,
and a screen full of unexplained errors is worse than a login screen.

---

## 4. What a guest may do

Stated once, in `SessionViewModel`, rather than as `isGuest` checks scattered
through the screens — the list is a product decision and should be readable in
one place.

| | Guest | Member |
|---|---|---|
| Services, taskers, profiles, reviews, availability | ✅ | ✅ |
| Book a tasker | 🔒 | ✅ |
| Messages | 🔒 | ✅ |
| Wallet | 🔒 | ✅ |
| Tasks (bookings) | 🔒 | ✅ |
| Profile / addresses | 🔒 | ✅ |
| Save a tasker (♥) | 🔒 | ✅ |

### Where the gates sit

`SignInGate.require(context, reason: …)` — one sheet, one wording, one way back,
wherever the wall is met. `reason` completes "Sign in to …".

- **Tabs** — `DashboardScreen._onTabChanged` bounces a guest back to Home and
  explains. The tab view has already switched by then, so it switches back after
  the frame, while the controller is no longer mid-notification.
- **Booking** — `_openBooking` on the tasker profile and the results list.
  Gated at the *entry* to booking, not at "Send Request": a guest cannot price a
  quote either, and being stopped three screens in is worse than being stopped
  at the door.
- **Favourites** — `_toggleFavorite` on both screens.

`require()` returns **false** even after the user agrees to sign in. Signing in
leaves the screen behind, so the action is not resumed behind their back — it is
theirs to take again once they are in.

### Guests fire no account calls

Three screens can be the first one built — the shell, Home and Tasks — and all
three boot the dashboard overview. So the guard is **not** at the call sites; it
is `HomeViewModel.readsAccount`, set once by the shell, and honoured by every
account-scoped fetch in that view model:

| Fetch | For a guest |
|---|---|
| `GET /api/dashboard/overview` | Skipped — greeting, balance and stat tiles all belong to a person |
| `GET /api/favorites/taskers` | Skipped — a guest has no hearts |
| `GET /api/addresses` | Skipped — a guest has no saved addresses |
| `GET /api/auth/me`, `GET /api/payments/wallet` | Never booted; the shell only warms these for a member |

`readsAccount` defaults to **true**, so a view model with no shell above it — a
screen under test, a header rendered alone — behaves exactly as it always has.

**Skipping a call is not the same as one being in flight.** `overviewLoading` is
`!_overviewLoaded`, and the header and stat tiles shimmer on it, so returning
early without marking the attempt resolved leaves a guest shimmering forever —
the exact failure the `finally` in `_loadOverview` already existed to prevent.
Every guard sets its resolved state on the way out.

### What a guest's header says

| | Member | Guest |
|---|---|---|
| Greeting | "Welcome back, Sarah" | "Welcome to Latache" |
| Balance | The account's | Nothing |

`_greetingName()` returns empty for a guest rather than its usual `'there'`
fallback — "Welcome back" is wrong for someone who has never been here. The
balance card is omitted rather than zeroed: `$0.00` reads as an account with no
money, not as no account.

A guest still gets the mandatory location picker: they need somewhere to search
from. What they pick is stored on the device only, since `POST /api/addresses`
would be writing to an account they do not have.

### Signing in does not rebuild the dashboard

**This one bites.** The nav bar package hangs a `GlobalKey<ScaffoldState>` off
each `PersistentTabView`, so two alive at once — *even only during a
transition* — is a hard crash:

```
Multiple widgets used the same GlobalKey.
The key [LabeledGlobalKey<ScaffoldState>] was used by multiple widgets…
```

Guest mode created that stack for the first time: dashboard → gate pushes login
→ sign in. Before, login was always the root and the dashboard was only ever
built once.

`pushNamedAndRemoveUntil` does **not** help — the new route is built before the
old ones come down, so both are briefly mounted. The fix is not to build a
second dashboard at all: `_goHome()` pops back to the one already underneath
when `canPop()`, and only builds one when login is the root (from the splash, or
after logging out).

That makes the shell long-lived across a sign-in, so it listens to
`SessionViewModel` and loads the account when the session changes — not only in
`initState`.

---

## 5. Changed files

### New
| File | What it is |
|------|-----------|
| `lib/services/guest_service.dart` | `POST /api/guest/token`, plus `GuestSession` |
| `lib/core/session.dart` | `SessionViewModel` — who is using the app, and what they may do |
| `lib/core/sign_in_gate.dart` | The one sign-in prompt |

### Changed
| File | Change |
|------|--------|
| `lib/core/shared_prefs.dart` | Guest id / expiry / flag, and a stable `deviceId()` |
| `lib/sdk/network/utils/config.dart` | `GUEST_TOKEN` |
| `lib/main.dart` | Provides `SessionViewModel` |
| `lib/Splash/splash_screen.dart` | No stored session → guest → dashboard, instead of → login |
| `lib/Authentications/SignIn/screen/login_screen.dart` | `signedIn()` on success; "Continue as guest" |
| `lib/Profile/view/profile_screen.dart` | Log out returns to a guest session |
| `lib/Home/view/dashboard_screen.dart` | Tab gating; account boots only for members |
| `lib/Home/view/tasker_profile_screen.dart` | Booking and ♥ gated |
| `lib/Home/view/available_taskers_screen.dart` | Booking and ♥ gated |
| `lib/Home/view_model/home_view_model.dart` | `readsAccount` gates the overview, favourites and addresses fetches |
| `lib/Navigation/navigation_service.dart` | `navigateAndClearStack()` |
| `test/support/fake_dio.dart` | Implements `iLogin` (the public transport) |

---

## 6. Tests

```
flutter test        # 356 passing
flutter analyze     # no errors, no warnings
```

`test/guest_mode_test.dart` (new, 20 tests):

| Group | Covers |
|-------|--------|
| `GuestSession` | The documented response, a missing expiry, an expired one, the renewal slack, a tokenless one |
| `GuestService` | The body, an omitted device id, the enveloped shape, a tokenless response |
| `SessionViewModel` | The token landing in the shared bearer slot, reuse of a live token, replacement of an expired one, a failed mint, sign-in clearing the guest record, sign-out returning to browsing |
| What a guest may do | Both permission tables |
| `SignInGate` | A guest stopped at Book Now and told why; a member through; `require()`'s return value |
| The dashboard | A guest fires no account call but still loads the catalogue; signing in loads the account without a new shell |
| A guest is never left loading | The overview resolves rather than shimmering; a member still waits for real figures; a guest's header shows no balance and a greeting that reads |

`test/navigation_stack_test.dart` (new, 3 tests) reproduces the duplicate
`GlobalKey` crash with the same shape and none of the package, and pins both
routes into the dashboard — including one test that asserts the *old* approach
still crashes, so `_goHome()` is not "simplified" back into a push by someone
who cannot see why it exists.

---

## 7. Not done

- **Resuming the gated action after sign-in.** Signing in replaces the screen,
  so the user taps Book Now again. Carrying the intent through login would need
  a pending-action store; it was not worth the machinery for one extra tap.
- **Merging a guest's activity into the account they create.** Nothing is
  stored against `guestId` on the client, so there is nothing to migrate — but
  if the backend later attaches browsing history or a cart to it, `signedIn()`
  is where that hand-off belongs.
- **Guest expiry mid-session.** The token is checked at launch, not while the
  app is open. A long-lived session that expires in the background will start
  401-ing; a refresh-on-401 interceptor is the fix if that becomes real.
