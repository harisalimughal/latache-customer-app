# Account, Notifications & Wallet — API Integration

Six screens wired to eleven endpoints. Same structure as the rest of the app:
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

**Withdrawals report honestly.** No payout endpoint was specified, so "Withdraw"
validates and then says withdrawals arrive with that endpoint, instead of moving a
balance the server does not agree with.

---

## 6. New and changed files

### New
| File | What it is |
|------|-----------|
| `lib/services/account_service.dart` | `GET`/`PATCH /api/auth/me`, plus `UpdateProfileRequest` |
| `lib/services/notifications_service.dart` | The four notification endpoints |
| `lib/services/wallet_service.dart` | Wallet, transactions, top-ups, plus `TransactionPage` |
| `lib/Wallet/model/wallet_summary.dart` | `WalletSummary`, `PaymentSetupIntent`, `WalletTopUp` |
| `lib/Profile/widgets/profile_skeletons.dart` | Notification, form, card, balance and transaction skeletons |

### Changed
| File | Change |
|------|--------|
| `lib/sdk/patterns/interface/iDio.dart` | Added `iPatch`; `iPost` takes optional `headers` |
| `lib/sdk/network/flutter_dio.dart` | Implements `iPatch`; per-request headers via `Options` |
| `lib/sdk/network/utils/config.dart` | Added the eleven endpoint constants and `FEED_PAGE_LIMIT` |
| `lib/Home/model/currency.dart` | Added `Money` — the `{amount, currency}` pair these endpoints quote everything in |
| `lib/Profile/model/app_notification.dart` | Rewritten to the API shape; added `NotificationCategory` and `NotificationPage` |
| `lib/Profile/view_model/profile_view_model.dart` | Account + notifications on the API; category filter, paging, optimistic reads; seeded feed deleted |
| `lib/Wallet/model/wallet_transaction.dart` | Rewritten to the API shape (`kind`, `balanceDelta`, `providerReference`) |
| `lib/Wallet/model/saved_payment_method.dart` | Added `copyWith`, `expiryShort`, `maskedNumber` |
| `lib/Wallet/view_model/wallet_view_model.dart` | Wallet/transactions/top-ups on the API; cards are `SavedPaymentMethod`; seeded balance, cards and ledger deleted |
| `lib/Wallet/widgets/wallet_widgets.dart` | Card widgets take `SavedPaymentMethod` + `holder` |
| The five screens | Skeletons while loading; notifications gained the category bar and "Show more" |

`WalletCard` the class is gone; `lib/Wallet/model/wallet_card.dart` remains for
`CardBrand` (gradients, network detection) and `WalletConnection`.

---

## 7. Still local

- **Saved addresses** — no endpoint was specified. Still seeded in `ProfileViewModel`.
- **Apple Pay / stc pay / Google Pay** connections — no endpoint lists or connects
  them; the toggle is a client-side flag.
- **Withdrawals** — see §5.
- **Photo upload** — "Change Profile Photo" still reports that it needs the media
  endpoint. `PATCH /api/auth/me` accepts a `profilePicture` **URL**, so the missing
  piece is the upload that produces one.

---

## 8. Tests

```
flutter test        # 263 passing
flutter analyze     # no errors, no warnings
```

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
