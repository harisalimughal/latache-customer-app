# Account, Notifications & Wallet — API Integration

Six screens wired to seventeen endpoints. Same structure as the rest of the app:
**screen → view model → service → `IDio` → `FlutterDio` → Dio**.

See `API_INTEGRATION.md` (Home, taskers, cost estimate, dashboard) and
`TASKS_TAB_API.md` (bookings) for the rest.

**Messaging: [`MESSAGING_API.md`](MESSAGING_API.md).**

---

## 1. Endpoint → screen map

| # | Endpoint | Screen | Service | View model |
|---|----------|--------|---------|------------|
| 1 | `GET /api/auth/me` | **Profile tab**, **Personal Information** | `AccountService.me()` | `ProfileViewModel._loadAccount()` |
| 2 | `PATCH /api/auth/me` | **Personal Information** — Save Changes | `AccountService.updateMe()` | `ProfileViewModel.saveProfile()` |
| 3 | `GET /api/notifications` | **Notifications** | `NotificationsService.notifications()` | `ProfileViewModel.loadNotifications()` |
| 4 | `GET /api/notifications/unread-count` | The bell badge, everywhere | `NotificationsService.unreadCount()` | `ProfileViewModel.refreshUnreadCount()` |
| 5 | `PATCH /api/notifications/:id/read` | Tapping a notification | `NotificationsService.markRead()` | `ProfileViewModel.markRead()` |
| 6 | `POST /api/notifications/read-all` | "Mark all as read" | `NotificationsService.markAllRead()` | `ProfileViewModel.markAllRead()` |
| 7 | `GET /api/payments/methods` | **Payment Methods**, **Wallet**, cost estimate picker | `PaymentsService.methods()` | `WalletViewModel` |
| 8 | `PATCH /api/payments/methods/:id/default` | Long-press a card | `PaymentsService.makeDefault()` | `WalletViewModel.makePrimary()` |
| 9 | `DELETE /api/payments/methods/:id` | Tap a card → Remove | `PaymentsService.remove()` | `WalletViewModel.deleteCard()` |
| 10 | `POST /api/payments/setup-intent` | **Add Payment Method** — Save | `PaymentsService.setupIntent()` | `WalletViewModel.saveCard()` |
| 11 | `GET /api/payments/wallet` | **Wallet** — balance + cards | `WalletService.wallet()` | `WalletViewModel._loadWallet()` |
| 12 | `GET /api/payments/wallet/transactions` | **Wallet** — Recent Transactions | `WalletService.transactions()` | `WalletViewModel.loadTransactions()` |
| 13 | `POST /api/payments/wallet/topups` | **Wallet** — Add Funds | `WalletService.topUp()` | `WalletViewModel.addFunds()` |
| 14 | `GET /api/addresses` | **Saved Addresses**, Profile tab's address count | `AddressesService.addresses()` | `ProfileViewModel.loadAddresses()` |
| 15 | `POST /api/addresses` | **Saved Addresses** — Add New Address | `AddressesService.create()` | `ProfileViewModel.addAddress()` |
| 16 | `PATCH /api/addresses/:id` | Tap a row (make default), pencil (rename) | `AddressesService.update()` | `ProfileViewModel.setDefaultAddress()` / `renameAddress()` |
| 17 | `DELETE /api/addresses/:id` | Bin icon → Remove | `AddressesService.remove()` | `ProfileViewModel.deleteAddress()` |

---

## 2. ⚠️ Read this first: Add Payment Method cannot finish

`POST /api/payments/setup-intent` hands back a Stripe **`clientSecret`**. Confirming a
card against it requires **Stripe's SDK** — that is the whole point of the design: the
card number goes straight to Stripe and never touches this app's servers, which is
exactly what the security note on that form promises.

`flutter_stripe` is not a dependency of this project, so **the last step is not
something the client can do yet.**

What "Save Payment Method" does today:

1. Validates the form (unchanged).
2. Calls `POST /api/payments/setup-intent` and keeps the result in
   `WalletViewModel.setupIntent`.
3. Re-reads the wallet, in case the card was attached out of band.
4. Says plainly that confirming needs the Stripe SDK, and **returns false** — the form
   stays open rather than popping back to a list that has not changed.

**To finish it:** add `flutter_stripe`, confirm `setupIntent.clientSecret` with the
collected card, then call `WalletViewModel.load()`. Nothing else in this code changes.

I did not fake this. A card that appears in the list without Stripe ever seeing it
would be a lie about where the customer's card details went.

---

## 3. Notifications

The feed is fully wired, including the parts the design does not show yet.

**Category filter.** A chip row above the feed maps to `category=`. Each chip
**re-queries** rather than filtering what is loaded — the backend holds more rows than
one page does. `all` is the absence of a filter, so it is never sent.

**Two paging schemes.** The endpoint offers both `page` and an opaque `cursor`, and
`NotificationsService` takes either. `NotificationPage.canLoadMore` reads `hasMore`
*or* `page < totalPages`, so "Show more" works whichever the backend uses.

**The badge is the backend's number.** `unreadCount` comes from the response, not from
counting unread rows on screen — those differ as soon as there is more than one page.
`refreshUnreadCount()` reads it on its own via `/unread-count`, which is cheap enough
for any screen showing the bell.

**Both read actions are optimistic and revert.** A row dims immediately; a failure puts
it back rather than leaving a notification the server still considers unread looking
read. `markAllRead` snapshots the whole feed and restores it on failure.

**Icons come from the event, not the category.** `booking_confirmed` and
`booking_cancelled` are both `category: tasks`, and a cancellation must not look like a
confirmation. `NotificationKindX.from` reads `type` first and falls back to `category`
for an event this build has not seen.

---

## 4. The account

`GET /api/auth/me` returns the same `{success, data: {user, profiles}, message}`
envelope the login endpoint uses, so it parses into the same `AuthUser` the app already
caches — `UserProfile.fromAuthUser` needed no change.

**Cache first, server second.** `load()` paints from the account cached at sign-in so
the header is never blank, then replaces it with `GET /api/auth/me`. A failure there is
logged rather than toasted: the cached account is already on screen and very likely
correct.

**What `PATCH /api/auth/me` sends.** `UpdateProfileRequest` omits every field the user
did not touch — a PATCH should not restate what it is not changing, and an empty string
would clear it. The form's single "Full Name" is split into `firstName` / `lastName`,
and "+971 501234567" into `phoneCountryCode` / `phoneNumber`.

**The email is deliberately not sent.** `PATCH /api/auth/me` does not accept one —
changing the address a customer signs in with has to go through verification, not a
profile form. The field stays visible and read-back, and the request drops it.

**A 200 that says `success: false` is a failure**, not an empty account to render.

---

## 5. The wallet

**A top-up does not move the balance.** `POST /api/payments/wallet/topups` creates a
Stripe payment intent; the money lands once that intent is confirmed and settles. So
`addFunds` re-reads `GET /api/payments/wallet` and lets the server say what the balance
now is, rather than adding the amount locally. The old code did the latter, which is
how the wallet showed money that did not exist.

**Idempotency.** The endpoint requires an `Idempotency-Key` header, so
`WalletService.topUp` sends one. A retried top-up — a flaky connection, an impatient
second tap — must not charge twice. Pass the same key to retry *the same* top-up; a
fresh one is minted per call otherwise.

**Add Funds lets the customer pick a saved card — ⚠️ confirm with backend.** After the
amount, a customer with saved cards gets a "Pay with" sheet: their cards (default
pre-selected, expired ones shown but not selectable) and "New card" beneath. With no
saved cards the new-card form opens straight after the amount, as before.

* **New card** — unchanged: `POST /api/payments/wallet/topups {"amount": 100}`, then
  Stripe's payment sheet. No customer is passed to the sheet, so it doesn't list the
  saved cards again after the customer chose not to use them.
* **Saved card** — the card's `pm_…` goes to the backend in the same field
  `POST /api/bookings` uses:

```json
{ "amount": 100, "stripePaymentMethodId": "pm_123" }
```

  The app then finishes the payment according to the `status` that comes back:

| `status` | What the app does |
|---|---|
| `succeeded` / `processing` | Nothing more — the backend charged the card. Re-reads the wallet. |
| `requires_action` | The backend confirmed with the card and the bank wants approval (3-D Secure). `Stripe.handleNextAction` shows it. |
| `requires_payment_method` / `requires_confirmation` | The backend only created the intent. The app confirms it with the saved card (`confirmPayment` + `cardFromMethodId`); Stripe runs any 3-D Secure step. |

**What the backend needs to confirm:**

1. `stripePaymentMethodId` is accepted on this endpoint (it is an assumption, borrowed
   from bookings). Ideally the backend confirms the intent with it and answers
   `succeeded` or `requires_action`.
2. Either way, the intent **must be created with `customer`** set to the user's Stripe
   customer (the `cus_…` from `POST /api/payments/setup-intent`). A saved card is
   attached to that customer, and Stripe refuses to charge it on an intent that has no
   customer — the app would show Stripe's error.

**Profile photo.** "Change Profile Photo" (or the camera badge) offers Take photo /
Choose from library. The picked image is shrunk on the device to 1024px (JPEG, quality
85), uploaded with `POST /api/uploads/single` (`multipart/form-data`, `folder:
customer-profiles`), and the `secureUrl` it returns is saved with `PATCH /api/auth/me
{"profilePicture": "<secureUrl>"}` — the photo alone, never the rest of the form. It
saves the moment it is picked, and the avatar shows it at once under a spinner until
it lands. `GET /api/auth/me` already reads `profilePicture` back.

The upload goes through the API rather than the signed direct-to-Cloudinary route
(`/api/uploads/single/signature`), which the API recommends for full-size phone photos
because serverless hosts cap request bodies. Shrinking first keeps the file to a few
hundred KB, well inside that. If larger uploads are ever needed (documents, work
photos), switch `UploadsService` to the signed route.

**Direction comes from `balanceDelta`, not `amount`.** `amount.amount` is always
positive — it is the size of the movement. Only `balanceDelta` says which way it went,
and it alone drives the arrow, the colour and the leading + or −.

**Cards are the API's.** `WalletViewModel.cards` is now `List<SavedPaymentMethod>`;
`WalletCard` is gone as a data type (its `CardBrand` enum stays, for the card-face
gradients). Making a card primary and removing one are both optimistic and revert on
failure.

**The cardholder name comes from the profile.** Stripe does not return one, and the
card face shows whose card it is — so `CreditCardTile` and `PaymentCardRow` take a
`holder` string, passed from `ProfileViewModel.profile.name`.

**No withdrawals in the app.** The Wallet tab offers Add Funds only: the balance panel was redesigned around a single full-width Add Funds button, and the Withdraw button, the amount sheet's balance cap and `WalletViewModel.withdraw()` were removed. No payout endpoint was specified, so there is nothing for one to call. Ledger entries of kind `withdrawal` are still read and labelled "Withdrawal".

---

## 5b. Saved addresses

The four endpoints the guide marked **MISSING / PROPOSED** are now wired.
`SavedAddress` was rewritten from its seeded shape onto the API's: `address` /
`city` / `area` / `latitude` / `longitude`, plus `isDefault`, `createdAt` and
`updatedAt`.

> **The street line is `address`, not `addressLine1`.** The proposal document
> specified `addressLine1` / `addressLine2`; what shipped takes a single
> `address`. Since the backend rejects unknown properties, the request's field
> list is pinned by a test rather than spot checked — see §8.

**The default leads the list.** `AddressesService` sorts it to the front on the
way out, so the screen does not depend on the backend's ordering, and the badge
in the design is always the first card.

**The list is re-read every time the screen opens.** `SavedAddressesScreen`
calls `refreshAddresses()` from `initState`. It cannot rely on the copy
`ProfileViewModel.boot()` fetched: `boot()` is guarded to run **once per app
run**, and it fires from the dashboard at launch — before the Home tab's
first-run picker has saved anything. Without this, an address added outside the
screen only appeared after a restart. A failed re-read keeps the rows already on
screen rather than replacing a correct list with "No saved addresses yet.",
which would be a false empty state rather than a blank one.

**Every mutation is optimistic.** These are one-tap actions on a list the user
is looking at, so the row moves first and the request follows; a failure puts
the previous list back and surfaces the API's own message. The one exception is
adding, which waits for the server — a new card cannot be drawn until the
backend has minted its id.

**Promoting is `PATCH {isDefault: true}` on the one being promoted.** The
backend clears the flag on whichever address held it; the client corrects both
locally so two rows never wear the badge between the tap and the next fetch.
`setDefaultAddress` returns the new `UserLocation` — or **null** if the write
failed, so the Saved Addresses screen only moves the app-wide service location
once the backend has accepted the change.

**Two client-side rules the endpoints do not state:**

- The **first** address saved is sent with `isDefault: true`; later ones send no
  `isDefault` at all, since whether an existing default should be displaced is
  the backend's call, not the client's.
- Deleting the default promotes the next address **locally**. The backend picks
  its own successor; the next `GET` settles it.
- **Deleting the address the app is pointed at moves the app off it.** The
  service location is stored separately, in shared preferences, and
  `loadLocation()` prefers that stored copy over the account — so a deleted
  address left there would go on being shown, and would survive a restart.
  `deleteAddress` returns whether the row is really gone, and the screen then
  points the app at the new default, or calls `clearLocation()` when nothing is
  left so the picker asks again. Deleting some *other* address moves nothing.
  Matching is on the printed address, since `UserLocation` carries no id.

### The first-run location is kept as an address

The Home tab's mandatory picker used to write only to shared preferences, so a
customer's location lived on the device and nowhere else — a reinstall or a
second device asked again. It now also does `POST /api/addresses`, marked
`isDefault: true`, which closes the loop with `loadLocation()`: the next launch
reads it back from the account instead of asking.

Three rules keep that from writing rows nobody asked for:

- **Only the first-run picker saves.** `setLocation(location, save: true)` is
  passed by `_ensureLocation()` alone. Changing location later — browsing
  taskers in another district — writes nothing: it is not a request for an
  address book entry, and it would move the default out from under a booking.
- **Only when the account is known to have none.** `_defaultSavedAddress()`
  records whether the fetch actually answered. A failed fetch leaves the flag
  pessimistic, so a network blip cannot produce a duplicate row.
- **Silent either way.** The user asked to set a location, not to manage
  addresses. A failure costs them nothing visible — the location still works,
  it is just held on the device rather than the account.

### Deleting the address the app is working from

The cached service location is a **copy** of the address, not a reference to
it, so deleting the address alone left the app pointed at somewhere the account
no longer held — and it survived a restart, because `loadLocation()` prefers the
stored copy over the account. Three outcomes now, decided at the delete site
because only it holds both view models:

| What was deleted | What happens |
|---|---|
| A spare address | Nothing. Someone who still has somewhere to work is not interrogated. |
| The address in use, others remain | The app follows whatever is now the default. |
| The **last** address | `forgetLocation()` clears the cache, and the screen opens the mandatory picker on the spot. |

That last case asks immediately rather than waiting for the Home tab, because
nothing re-runs the dashboard's picker loop once that screen is built — leaving
it to `needsSelection` alone would set a flag nobody reads until the next
launch.

`forgetLocation()` differs from `clearLocation()` (sign-out) in one way that
matters: it records that the account now holds **no** addresses, so the place
picked next is saved as the customer's first. Without that, deleting the last
address would quietly put them back to having none.

### Two things the client cannot fill in

- **`city` and `area`.** The location picker (Google Places) hands over one
  formatted address, not a broken-out street/city/area. The whole line is sent
  as `address` and the other two are left for the backend to derive from the
  coordinates. The card hides the city line while it is empty, so this degrades
  quietly rather than showing a blank row.

### `kind` is not a field

The design shows a house icon on Home and a briefcase on Office. The API stores
a free-text `label` and no type, so the icon is **inferred** from the label
(`AddressKindX.forLabel`) rather than round-tripped. Nothing is lost — the icon
is decoration and the label is what the server is authoritative on.

### Coordinates

`latitude` / `longitude` stay **null** when absent rather than collapsing to
`0, 0`, which is a real place in the Atlantic and would send the tasker search
there. `toUserLocation()` carries the pin through to the booking flow, so a
saved address now seeds the search with real coordinates instead of just text.

---

## 6. New and changed files

### New
| File | What it is |
|------|-----------|
| `lib/services/account_service.dart` | `GET`/`PATCH /api/auth/me`, plus `UpdateProfileRequest` |
| `lib/services/addresses_service.dart` | The four `/api/addresses` endpoints, plus `AddressRequest` |
| `lib/services/notifications_service.dart` | The four notification endpoints |
| `lib/services/wallet_service.dart` | Wallet, transactions, top-ups, plus `TransactionPage` |
| `lib/Wallet/model/wallet_summary.dart` | `WalletSummary`, `PaymentSetupIntent`, `WalletTopUp` |
| `lib/Profile/widgets/profile_skeletons.dart` | Notification, form, card, balance and transaction skeletons |

### Changed
| File | Change |
|------|--------|
| `lib/sdk/patterns/interface/iDio.dart` | Added `iPatch`; `iPost` takes optional `headers` |
| `lib/sdk/network/flutter_dio.dart` | Implements `iPatch`; per-request headers via `Options` |
| `lib/sdk/network/utils/config.dart` | Added the endpoint constants, `FEED_PAGE_LIMIT`, `ADDRESSES` / `addressById()` / `ADDRESSES_PAGE_LIMIT` |
| `lib/Profile/model/saved_address.dart` | Rewritten to the API shape (`address`, not `addressLine1`); `kind` inferred from the label; carries its pin |
| `lib/services/location_service.dart` | `labelFor()` — a device location whose reverse-geocode fell back to bare coordinates is named "Current location" rather than a lone latitude |
| `lib/Home/model/currency.dart` | Added `Money` — the `{amount, currency}` pair these endpoints quote everything in |
| `lib/Profile/model/app_notification.dart` | Rewritten to the API shape; added `NotificationCategory` and `NotificationPage` |
| `lib/Profile/view_model/profile_view_model.dart` | Account, notifications **and addresses** on the API; category filter, paging, optimistic reads and writes; seeded feed and seeded addresses deleted |
| `lib/Profile/view/saved_addresses_screen.dart` | The four actions await the network; the empty state waits on `addressesLoading` rather than the account load |
| `lib/Wallet/model/wallet_transaction.dart` | Rewritten to the API shape (`kind`, `balanceDelta`, `providerReference`) |
| `lib/Wallet/model/saved_payment_method.dart` | Added `copyWith`, `expiryShort`, `maskedNumber` |
| `lib/Wallet/view_model/wallet_view_model.dart` | Wallet/transactions/top-ups on the API; cards are `SavedPaymentMethod`; seeded balance, cards and ledger deleted |
| `lib/Wallet/widgets/wallet_widgets.dart` | Card widgets take `SavedPaymentMethod` + `holder` |
| The five screens | Skeletons while loading; notifications gained the category bar and "Show more" |

`WalletCard` the class is gone; `lib/Wallet/model/wallet_card.dart` remains for
`CardBrand` (gradients, network detection) and `WalletConnection`.

---

## 7. Still local

- **Saved-address `city` / `area` / `addressLine2`** — the picker cannot produce
  them; see §5b. Read back and displayed whenever the backend fills them in.
- **Apple Pay / stc pay / Google Pay** connections — no endpoint lists or connects
  them; the toggle is a client-side flag.
- **Withdrawals** — not offered in the app; see §5.

---

## 8. Tests

```
flutter test        # 296 passing, 1 pre-existing failure in location_test.dart
flutter analyze     # no errors
```

`test/addresses_api_test.dart` (new, 27 tests):

| Group | Covers |
|-------|--------|
| `SavedAddress` | The documented row, label→icon, a missing pin, string coordinates |
| `AddressesService` | The list and its ordering, a bare array, a malformed row, the POST/PATCH bodies, **the field allowlist**, omitted fields, delete, error passthrough |
| `ProfileViewModel` addresses | Promotion and its rollback, first-address-is-default, delete-promotes-the-rest and its rollback, a no-op rename, a failed load |
| `HomeViewModel` first-run location | The first pick is saved as the default; a customer with addresses, a failed fetch and a later change all write nothing; a failed save still sets the location |

`test/account_api_test.dart` (new, 32 tests):

| Group | Covers |
|-------|--------|
| `AccountService` | The envelope, the PATCH body, omitted fields, `success: false` |
| `NotificationsService` | The feed, the filters, the badge, both read actions, event-driven icons |
| `PaymentsService` | Default, delete, setup intent, a secret-less intent |
| `WalletService` | Summary, `balanceDelta` direction, the idempotency key, reuse, a zero top-up |
| `Money` | Formatting, signing, inheriting a currency |
| `ProfileViewModel` | Server-over-cache, cache on failure, the name/dial-code split, optimistic reads reverting, category re-query |
| `WalletViewModel` | Balance/cards/ledger, a failed ledger, optimistic default reverting, a top-up not moving the balance, the setup-intent flow |

`test/support/fake_dio.dart` gained `iPatch`, recorded `postHeaders`/`patchBodies`, and
url-aware routes (`(url, query) => …`) so `PATCH /api/notifications/:id/read` can answer
with the row it was asked about.

Every view model now takes its services as optional constructor arguments, so all six
screens are testable without a network. `test/support/api_fixtures.dart` gained
`profileModel()` and `walletModel()` alongside the existing helpers.

**Updated existing tests** — these asserted behaviour that has genuinely changed:
the Profile tab now shows the API's account rather than the cached one; the feed shows
the API's notifications; a top-up no longer moves the balance client-side; and saving a
card starts a setup intent instead of minting one locally.
