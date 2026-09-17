# Home & Tasker API Integration

What was wired up, which screen each endpoint feeds, and what changed on the way.
**The Tasks tab has its own document: [`TASKS_TAB_API.md`](TASKS_TAB_API.md).**
**Account, notifications and wallet: [`ACCOUNT_WALLET_API.md`](ACCOUNT_WALLET_API.md).**
Everything follows the existing project structure: **screen → view model → service →
`IDio` → `FlutterDio` → Dio**, the same path `SignInApiService` and
`PasswordResetService` already took.

**Messaging: [`MESSAGING_API.md`](MESSAGING_API.md).**

---

## 1. Endpoint → screen map

| # | Endpoint | Screen(s) | Service | View model |
|---|----------|-----------|---------|------------|
| 0 | `GET /api/dashboard/overview` | **Home tab** — greeting + balance; **Tasks tab** — the three stat tiles | `DashboardService.overview()` | `HomeViewModel.bootOverview()` |
| 1 | `GET /api/services?page=1&limit=9` | **Home tab** — "Service Categories" grid | `ServiceCatalogService.services()` | `HomeViewModel.load()` |
| 2 | `GET /api/services` (full list) | **Filters sheet** — "Task Category" chips | same | `HomeViewModel.allCategories` |
| 3 | `GET /api/taskers?lat&lng&radius=15&sort=nearest&page=1&limit=9` | **Home tab** — "Featured Taskers" | `TaskerApiService.taskers()` | `HomeViewModel.load()` |
| 4 | `GET /api/taskers?serviceSlug=…&…filters` | **Available Taskers** — the results list | `TaskerApiService.taskers()` | `HomeViewModel.loadCategory()` / `loadMoreTaskers()` |
| 5 | `GET /api/taskers/:id?serviceSlug=…` | **Tasker Profile** — the big card (about, skills, trades, work photos) | `TaskerApiService.tasker()` | `HomeViewModel.loadProfile()` |
| 6 | `GET /api/taskers/:id/reviews` | **Tasker Profile** — "Reviews (n)" block | `TaskerApiService.reviews()` | `HomeViewModel.loadReviews()` |
| 7 | `GET /api/taskers/:id/availability` | **Select Date & Time** — the date field + time strip | `TaskerApiService.availability()` | `BookingViewModel.loadSlots()` |
| 8 | `GET /api/favorites/taskers` | Seeds the ❤ on every tasker card & profile | `FavoritesService.favoriteIds()` | `HomeViewModel._loadFavorites()` |
| 9 | `POST /api/favorites/taskers/:taskerId` | ❤ tapped on a card / profile | `FavoritesService.add()` | `HomeViewModel.toggleFavorite()` |
| 10 | `DELETE /api/favorites/taskers/:taskerId` | ❤ untapped | `FavoritesService.remove()` | `HomeViewModel.toggleFavorite()` |
| 11 | `POST /api/bookings/quote` | **Cost Estimate** — every line of the breakdown. Fired on "Continue to Payment" | `BookingApiService.quote()` | `BookingViewModel.continueToPayment()` / `refreshQuote()` |
| 12 | `GET /api/payments/methods` | **Cost Estimate** — the "Payment Method" picker | `PaymentsService.methods()` | `BookingViewModel.loadPayment()` |

---

## 2. Navigation change (what you asked for)

**Before:** Home → *Service Tasks* → *Task Details* → Available Taskers
**Now:** Home → **Available Taskers** (direct)

Tapping a category on Home calls `GET /api/taskers?serviceSlug=<slug>` straight away.

**Deleted** (unlinked and removed, nothing references them any more):

- `lib/Home/view/service_tasks_screen.dart`
- `lib/Home/view/task_details_screen.dart`
- `lib/Home/model/service_task.dart` — only those screens used it
- `lib/Home/model/task_request.dart` — only those screens used it
- The whole "service request" section of `HomeViewModel` (task catalogue, the five
  form `TextEditingController`s, attachment picking, `submitRequest()`), plus the
  seeded `_catalogueFor` / `_fetchTasks` data behind it

`HomeViewModel.serviceName` now returns the tapped trade's label, which is what the
profile and booking screens carry forward.

---

## 3. New files

### Network layer
| File | What it is |
|------|-----------|
| `lib/sdk/network/utils/paged_response.dart` | The `{items, page, limit, totalItems, totalPages}` envelope every list endpoint shares, plus the `asInt` / `asDouble` / `asText` / `asStringList` coercions the models use |

### Models — `lib/Home/model/`
| File | What it is |
|------|-----------|
| `currency.dart` | `{code, symbol, market}` from the taskers envelope. Every rate on screen is now printed with `Currency.format`, not a hard-coded `$` |
| `tasker_service.dart` | One trade inside a tasker's `services[]` (`id`, `name`, `slug`, `icon`, `hourlyRate`) |
| `tasker_availability.dart` | `TaskerAvailability` → `AvailabilityDay` → `AvailabilitySlot`, plus `formatDate` (the `YYYY-MM-DD` the API wants) and `dayLabel` ("Today" / "Tomorrow" / "12 Sep") |
| `tasker_query.dart` | **The filter contract.** `TaskerSort` enum (the exact backend `sort=` strings), `AvailabilityChoice`, and `TaskerQuery.toQueryParameters()` — one object that the filter sheet returns, the view model holds and the service turns into a query string |
| `booking_quote.dart` | `BookingQuote` → `QuoteAmounts` + `PricingPolicy` + `QuoteRef`. The answer to the quote endpoint, and the authority for every figure on the Cost Estimate screen |
| `booking_quote_request.dart` | `BookingQuoteRequest` — the body the quote endpoint takes, with `toJson()` |
| `dashboard_overview.dart` | `DashboardOverview` → `DashboardCustomer`, `DashboardWallet`, `DashboardMetrics`, `DashboardNextTask`, `MonthlySpend` |

### Models — `lib/Wallet/model/`
| File | What it is |
|------|-----------|
| `saved_payment_method.dart` | One row of `GET /api/payments/methods`, plus `toPaymentMethod()` which turns it into a picker row |

### Services — `lib/services/`
| File | Endpoints |
|------|-----------|
| `service_catalog_service.dart` | `GET /api/services` |
| `tasker_api_service.dart` | `GET /api/taskers`, `/:id`, `/:id/reviews`, `/:id/availability` |
| `favorites_service.dart` | `GET`/`POST`/`DELETE` `/api/favorites/taskers` |
| `booking_api_service.dart` | `POST /api/bookings/quote` |
| `payments_service.dart` | `GET /api/payments/methods` |
| `dashboard_service.dart` | `GET /api/dashboard/overview` |

### Shimmer — the reusable part
| File | What it is |
|------|-----------|
| `lib/Utils/shimmer.dart` | **The reusable kit — use this anywhere in the app** |
| `lib/Home/widgets/home_skeletons.dart` | The Home/tasker screens' skeletons, composed from that kit |

---

## 4. The shimmer kit — how to use it anywhere

`lib/Utils/shimmer.dart` gives you three layers:

```dart
// 1. Wrap a block. One animation drives every placeholder under it.
Shimmer(
  child: Column(children: [
    ShimmerBox.circle(size: 42),          // avatar
    ShimmerLine(widthFactor: 0.6),        // a line of text
    ShimmerParagraph(lines: 3),           // a paragraph, short last line
  ]),
)

// 2. Repeat a row shape n times — the usual way to skeleton a list.
SkeletonList(
  count: 4,
  spacing: 12,
  itemBuilder: (context, i) => SkeletonCard(child: /* your row shape */),
)

// 3. Same for a grid — pass the real grid's delegate so nothing jumps.
SkeletonGrid(count: 9, gridDelegate: myDelegate, itemBuilder: …)
```

| Widget | Use for |
|--------|---------|
| `Shimmer` | Wraps a subtree and sweeps the highlight. `enabled: false` freezes it |
| `ShimmerBox` / `ShimmerBox.circle` | The base placeholder — any rectangle or avatar |
| `ShimmerLine` | A text line; `widthFactor` is a share of the available width |
| `ShimmerParagraph` | A stack of lines ending short, so it reads as text |
| `SkeletonList` / `SkeletonGrid` | Repeat one placeholder shape |
| `SkeletonCard` | The app's own `SoftCard` shell around a placeholder |

Notes:
- The sweep is painted **once** by the `Shimmer` ancestor and masked over everything
  beneath, so a screenful of placeholders costs one animation, not one per box.
- A `ShimmerBox` works on its own too — it just sits still.
- Base tone is `AppColor.fieldFill`, so skeletons read as part of the warm palette
  rather than grey holes in it.

### Where shimmer is used now
| Screen | Skeleton |
|--------|----------|
| Home tab — category grid | `CategoryGridSkeleton` (same delegate + tile height as the real grid) |
| Home tab — featured taskers | `FeaturedTaskerSkeleton` |
| Available Taskers — results | `TaskerResultSkeleton` |
| Tasker Profile — the card | `TaskerProfileSkeleton` (only on a cold open; a tapped card already has the header) |
| Tasker Profile — reviews | `ReviewSkeleton` |
| Select Date & Time — time strip | `TimeSlotSkeleton` |
| Filters sheet — category chips | `ChipRowSkeleton` |
| Cost Estimate — cost breakdown | `CostBreakdownSkeleton` |
| Cost Estimate — payment picker | `PaymentMethodSkeleton` |

---

## 5. Filters sheet → query parameters

The sheet was rebuilt to the supplied design and returns a `TaskerQuery`.

| Control in the design | Parameter sent |
|-----------------------|----------------|
| Task Category chips | `serviceSlug` |
| Price per hour (range slider) | `minPrice` + `maxPrice` |
| Availability | `date` (+ optional `startTime` / `endTime`) |
| Distance Radius (slider, 1–50 km) | `radius` |
| Ratings (Any / 3.5+ / 4.0+ / 4.5+) | **not sent — applied client-side** |
| Sort chips on the results screen | `sort` (`nearest`, `rating_desc`) and `isElite` |

### Two deliberate deviations from the design — please read

1. **Ratings are client-side.** Your own spec says: *"Rating ranges shown in the
   supplied design are NOT a supported GET /taskers query parameter in the current
   backend."* So the chips filter the page the app already fetched
   (`TaskerQuery.matches`), and the sheet shows a small note saying the count can be
   lower than the total. If the backend gains a `minRating` parameter, move one line
   in `TaskerQuery.toQueryParameters()` and delete `matches`.

2. **Availability is "Flexible / Today / Pick a date"**, not "Today / This Week /
   Flexible". The endpoint takes a *single* `date`; "this week" is not a range it can
   be asked for, so a chip labelled that way would have been a control that did
   nothing. "Pick a date" opens the calendar and maps exactly onto `date`, with an
   optional `startTime` / `endTime` window under it. Say the word if you'd rather have
   the literal three chips back.

### Query-building rules enforced in `TaskerQuery`
- A filter the user did not set is **absent**, never sent with a neutral value.
- `endTime` requires `startTime`, and both require `date` — enforced when building
  the query, not left to the caller.
- `lat`/`lng` come from the saved service location; before one is picked they fall
  back to the guide's test coordinates (`33.5697…`, `73.1536…`) so a fresh install
  still returns results.
- An empty first page is retried once at `radius=25` (guide's "15 km first, then
  25 km" rule) — see `TaskerApiService.taskers(widenIfEmpty:)`.

---

## 6. Cost Estimate — the quote and the payment picker

### When the quote fires

Tapping **Continue to Payment** on "Select Date & Time" now calls
`POST /api/bookings/quote` and **only navigates once it answers**. The button spins
in place while it does. If the quote fails, a toast says why and the user stays on
the schedule step — they never land on a Cost Estimate screen that cannot state a
cost.

```
Select Date & Time
  └─ Continue to Payment  →  POST /api/bookings/quote  →  Cost Estimate
                             (fails → toast, stay put)
```

Entering the estimate step directly (a deep link, or `BookingViewModel.forDraft`)
prices itself on open instead, via `loadPayment()`.

### Request

`BookingQuoteRequest` builds exactly the documented body:

```json
{"taskerId": "42", "serviceSlug": "ceiling-fan-installation",
 "date": "2026-09-12", "time": "10:00", "tipAmount": 10, "donationAmount": 5}
```

- `time` is the slot's **24-hour `startTime`**, not the "10:00 AM" caption. This is
  why `BookingViewModel` keeps the whole `AvailabilitySlot` and `BookingDraft` gained
  `slotId` / `startTime` / `endTime` / `serviceSlug`.
- A draft built without a slot falls back to `BookingDraft.to24Hour()`, which reads
  "1:00 PM" back into `13:00` rather than sending a caption the endpoint rejects.
- `tipAmount` / `donationAmount` are omitted when zero — the backend's own default
  should decide, not a zero from us. `refreshQuote(tip:, donation:)` re-prices when a
  tip control lands; nothing on screen sets them yet.
- The request is validated before it is sent: no tasker, trade or moment means no
  call at all.

### Response → the screen

| Row in the design | Where it comes from |
|-------------------|---------------------|
| Hourly Rate | `hourlyRate` |
| Estimated Time | `estimatedBillableMinutes`, worded ("2 hours" / "90 minutes") |
| Service Total | `amounts.service` |
| *Service Surcharge* | `amounts.serviceSurcharge` — **row hidden when zero** |
| Platform Fee | `amounts.platformFee` |
| Tax (n%) | `amounts.tax`, percent from `pricingPolicy.taxRatePercent` — **row hidden at 0%** |
| *Tip* / *Donation* | `amounts.tip` / `amounts.donation` — **rows hidden when zero** |
| **Total Amount** | `amounts.estimatedTotal`, **taken verbatim** |
| Escrow note | `chargeTiming`, read back as a sentence |

Two things the backend tells us that the design does not show, and that the screen
now says out loud:

- **Minimum billing.** When `estimatedBillableMinutes > selectedSlotMinutes`, a line
  under the total explains that the tasker bills a minimum call-out.
- **Tax inclusive.** `pricingPolicy.taxInclusive` changes the label to
  "Tax (10%, included)", since the breakdown otherwise implies it was added on top.

**The total is never recomputed from the lines above it.** Only the backend knows its
own rounding, its commission tier and its minimum task price, so re-adding the rows
would risk the pay button disagreeing with the invoice.

### Currency

The quote states its currency as a bare code (`"currency": "USD"`), unlike the tasker
endpoints which send `{code, symbol}`. `Currency.fromCode()` maps it to a symbol, and
an unknown code prints as itself — "PKR 45" is readable; a wrong "$45" is a lie.
Money on this screen uses `formatExact` (two decimals); the cards and profile keep
whole units.

### If the quote fails

The screen falls back to `CostEstimate.derived()` — the arithmetic this app used
before the endpoint existed (10% platform fee, 10% tax on the two together) — and
shows a tappable amber notice saying *"This is an estimate — we could not reach our
pricing service. Tap to try again."* An estimate is never passed off as a price;
`CostEstimate.fromQuote` is the only path that sets `fromQuote: true`.

### The payment picker

`GET /api/payments/methods` fills the "Payment Method" list. **That endpoint answers
with a bare JSON array**, not the `{items: […]}` envelope every other list endpoint
uses, so `PaymentsService` parses it by hand (it accepts an envelope too, in case it
is normalised later).

The picker is built as:

1. **Latache Wallet** — balance from `WalletViewModel`. The wallet is the app's own
   money and has no endpoint of its own yet, so this is still the same number the
   Wallet tab shows.
2. **Every saved card** from the endpoint, default first — "Visa •••• 4242",
   "Expires 12/28 · Default".
3. **Credit/Debit Card · Add new card** — always last, always disabled. The card form
   lives on the Wallet tab; this row is here so the option is visible.

Pre-selection goes to the method the user nominated (`isDefault`), falling back to the
wallet. With no saved cards the screen reads exactly as the supplied design does.

A failed card list is **not** a dead end: the wallet is still a way to pay, so the
picker falls back to it and the toast explains the rest.

---

## 6b. Sending the request — `POST /api/bookings`

`BookingRequest` builds the endpoint's published body. It was previously written
against an unpublished schema and sent a **`slotId`**, which the endpoint rejects
outright:

```json
{"statusCode": 400, "code": "VALIDATION_ERROR",
 "errors": [{"field": "slotId", "messages": ["property slotId should not exist"]}]}
```

The chosen slot still decides *when* the job happens — it just travels as the
`date` and `time` it resolved to, not as an id. `BookingDraft.slotId` is kept as
local state (it is how the schedule screen remembers the tap), but it never
leaves the device.

### The body now sent

```json
{"taskerId": "42", "serviceSlug": "cleaning", "serviceOptionId": "7",
 "date": "2026-09-12", "time": "09:00",
 "paymentSource": "stripe", "stripePaymentMethodId": "pm_123",
 "location": {"label": "12 Olaya St, Riyadh", "lat": 24.7136, "lng": 46.6753},
 "bookingDetails": {"venueAddress": "12 Olaya St",
                    "description": "Ring the bell twice",
                    "attachments": [{"name": "sink.jpg", "size": 184320,
                                     "type": "image/jpeg",
                                     "publicId": "latache/booking-attachments/…",
                                     "secureUrl": "https://res.cloudinary.com/…"}]}}
```

| Field | Where it comes from |
|-------|--------------------|
| `serviceOptionId` | **The quote's own `serviceOption.id`**, not a client choice. The backend resolved the variant when it priced the job; sending a different one would book something other than what was quoted. |
| `stripePaymentMethodId` | The selected row's id — a saved method's id already *is* a Stripe `pm_…`. Sent only when `paymentSource` is `stripe`; naming a card next to `wallet` or `cash` would name one the backend is not going to charge. |
| `location` | The picked `UserLocation`. Note the **short keys**: this endpoint takes `lat` / `lng`, unlike `/api/taskers` and `/api/addresses`, which take `latitude` / `longitude`. |
| `bookingDetails.venueAddress` | The draft's address. |
| `bookingDetails.description` | The **Task Details** field on the schedule screen (formerly "Additional notes"), up to the endpoint's 5000 characters — this is where `notes` went; it was never a top-level field. **Required**: the endpoint answers `description must be longer than or equal to 1 characters` whenever `bookingDetails` is present without one. Notes are optional on the schedule screen, so a blank one falls back to the **service name** — what the job actually is, rather than a placeholder that tells the tasker nothing. A details object with no description is dropped entirely rather than sent incomplete. |

`city`, `area` and `apartmentSuite` are omitted: the Google Places picker hands
over one formatted line, and no screen collects a suite.

`attachments` carries the photos added in the Task Details card (up to 5), in the
endpoint's `FileMetadataDto` shape above, and is `[]` when there are none. Each photo is
shrunk on the device (1600px, JPEG 82) and uploaded with `POST /api/uploads/single`
(`folder: booking-attachments`) **the moment it is picked**, so it is usually up before
the customer reaches payment. A tile shows its own progress, a tick when it lands, and a
tap-to-retry if it fails. "Continue to Payment" waits for any still uploading, and will
not go on while one has failed. Photos appear as thumbnails in the Cost Estimate
summary. A photo removed from the card is simply left out; it is not deleted from
Cloudinary (`DELETE /api/uploads` exists if that is ever wanted).

### `pending` is the point, not a stall

The response comes back `"status": "pending"` **by design** — this is a request
the tasker accepts or declines, i.e. a quote sent to them. The app already says
so: the confirmation screen reads **"Request Sent!"**, not "Booking Confirmed!",
offers no "Track Task" button, and moves no money. `BookingViewModel.refreshStatus()`
re-reads `GET /api/bookings/:id`, and the screen flips to the confirmed wording
when the status becomes `confirmed`. Two tests in `booking_flow_test.dart` pin
both halves of that.

---

## 7. Dashboard overview — one call, three things the app used to guess

`GET /api/dashboard/overview` replaced three local sources:

| Was | Now |
|-----|-----|
| Greeting name read from shared preferences | `customer.firstName` |
| Balance seeded in `WalletViewModel` | `wallet.availableBalance` + its currency |
| Tasks-tab tiles derived from the booking buckets | `metrics.*` |

### Where it is fetched

The **dashboard shell** (`DashboardScreen.initState` → `HomeViewModel.bootOverview()`),
not the Home tab — for the same reason the shell already warms the wallet and the
profile. The greeting, the balance and the stat tiles are read by Home *and* Tasks, so
loading it from the Home tab would leave the Tasks tab on derived numbers until Home
had been opened once. Home's pull-to-refresh re-fetches it through `load()`.

It lives on `HomeViewModel` because that is the app-wide model both dashboard tabs
already share — the same reason the service location lives there.

### Every field, and what became of it

| Field | Used for |
|-------|----------|
| `customer.firstName` | The greeting. Wins over the name cached at sign-in |
| `customer.profilePicture` / `accountStatus` | Parsed; the avatar still comes from `ProfileViewModel` |
| `wallet.availableBalance` + `currency` | The "Current Balance" card on **both** tabs |
| `metrics.activeTasks` | Tasks tile 1 — the tile is captioned "Active" |
| `metrics.averageRatingGiven` | Tasks tile 2 — **see below** |
| `metrics.taskCompletionPercent` | Tasks tile 3, rounded (`92.3` → "92%") |
| `metrics.completedTasks` / `favoriteTaskers` | Parsed; no tile shows them yet |
| `nextTask` | Parsed as `DashboardNextTask`. The Tasks reminder card still uses the richer `GET /api/bookings/next` |
| `monthlySpend` | Parsed, with `totalSpend`. Nothing charts it yet |
| `recentBookings` | See below |

### ✅ This resolves the Avg. Rating caveat

Last round I flagged that the Tasks tab's "Avg. Rating /5.0" tile could only show the
average rating **of the taskers hired**, because nothing reported the customer's own.
`metrics.averageRatingGiven` is that number — the average of the ratings this customer
has *given* — and the tile now shows it. The derived figure remains as the fallback.

### The header waits rather than guessing

Until the overview answers, the greeting and the balance **shimmer**. They used to
print stand-ins — the name cached at sign-in, and `WalletViewModel`'s seeded
`1245.50` — which read as this account's real numbers when they were nothing of the
kind. `HomeViewModel.overviewLoading` is true until the first attempt comes back
(success *or* failure, so a dead endpoint stops the shimmer instead of spinning
forever), and both dashboard tabs use it:

| Element | While loading | After |
|---------|---------------|-------|
| "Welcome back, …" | `GreetingSkeleton` | `customer.firstName`, or the cached name if the call failed |
| Current Balance | `BalanceCardSkeleton` | `wallet.availableBalance`, or the Wallet tab's figure if the call failed |
| Tasks stat tiles | `StatsRowSkeleton` | Reported metrics, or the derived ones if the call failed |

The tiles wait on the overview as well as on the bookings: showing the derived figures
first and swapping them for the reported ones a moment later would read as the numbers
correcting themselves.

`bootOverview()` is called by the dashboard shell *and* by each tab's `initState`. It
is idempotent, and the shell normally wins — the repeat only matters so a header shown
outside the shell fetches what it is waiting on rather than shimmering forever.

**Also removed:** the Home header was passing `notificationCount: 3` — a literal, which
overrode the live unread count `BrandBarRow` reads for itself. The bell now shows the
real number.

### Two deliberate decisions

1. **An all-zero `metrics` block is treated as absent.** A brand-new account and a
   backend that omitted the block are indistinguishable, so `HomeViewModel.metrics`
   returns null for both and the Tasks tab falls back to its derived figures rather
   than showing three zeroes.

2. **`recentBookings` is skipped, not guessed.** The documented sample sends
   `["sample-value"]` — a placeholder, not a shape. The parser takes objects and
   ignores anything else, so it is simply empty against that payload and starts
   working the moment the backend sends real bookings. Send me the real shape if it is
   not the `/api/bookings` item.

3. **A failure here is logged, not shown.** Everything it fills has a local fallback —
   the cached name, the Wallet tab's balance, the derived tiles — so the dashboard
   still renders correctly and a toast would be complaining about something invisible.

`DashboardNextTask` is kept as its own type rather than reusing `Booking`: this
payload is flatter (no verification, timing or payment breakdown) and its `tasker`
block carries four fields, so one type pretending to be the other would have been a
half-empty `Booking`.

---

## 8. Changed files

| File | Change |
|------|--------|
| `lib/sdk/network/utils/config.dart` | Added `SERVICES`, `TASKERS`, `taskerById/Reviews/Availability(id)`, `FAVORITE_TASKERS`, `favoriteTasker(id)`, fallback coordinates, radius and page-limit constants |
| `lib/sdk/network/flutter_dio.dart` | **Bug fix:** `iGet` built a query map and then never passed it to Dio — every query parameter was silently dropped. `iPut`/`iDelete` demanded the token be smuggled through `queryParameters['accessCode']`; they now read it from `SharedPrefs` like the rest. `iPost` swallowed its exception and returned `null`; it now rethrows |
| `lib/sdk/patterns/interface/iDio.dart` | Optional params declared nullable so implementations match |
| `lib/Home/model/service_category.dart` | Parses the real payload (`name`, `slug`, `icon`, `sortOrder`, `rateLimits`); icons resolved from slug **or** icon name |
| `lib/Home/model/tasker.dart` | Rewritten to the API shape (`avatar`, `completedTasks`, `pricePerHour`, `reviewsCount`, `yearsOfExperience`, `eliteTier`, `location`, `workImages`, `services`, `currency`). Added `mergeDetail()` — lays `/taskers/:id` over the tapped card **without** losing the distance or the ❤, neither of which the detail endpoint returns |
| `lib/Home/model/tasker_review.dart` | Parses `author{}` + `createdAt`; "2 weeks ago" now derived via the existing `relativeTime` helper. Added `TaskerReviewPage` (carries `averageRating` and the real total) |
| `lib/Home/view_model/home_view_model.dart` | API-backed throughout; seed data gone; server-side filters, pagination, favourites. Added the dashboard overview (`bootOverview`, `overview`, `customer`, `metrics`, `walletBalance`, `nextTask`, `monthlySpend`) |
| `lib/Home/view/dashboard_screen.dart` | Shell boots the overview alongside the wallet and profile |
| `lib/Home/widgets/dashboard_header.dart` | `BalanceCard` takes an optional pre-formatted `label`; `DashboardHeader` takes `loading` and shimmers the greeting; `notificationCount` is nullable so the bell reads the live count by default |
| `lib/Home/widgets/home_skeletons.dart` | Added `GreetingSkeleton` and `BalanceCardSkeleton` |
| `lib/Tasker/model/task_stats.dart` | Added `TaskStats.fromMetrics()` |
| `lib/Tasker/view/tasker_screen.dart` | Stat tiles prefer the reported metrics, falling back to the derived ones |
| `lib/Utils/app_surfaces.dart` | `EmptyStateBox` is full width — it was hugging the left inside every `Column(crossAxisAlignment: start)` that hosts it |
| `lib/Utils/shimmer.dart` | Darker skeleton base (`#E8DFD4`); the old `fieldFill` was near-invisible on the white cards most skeletons sit in |
| `lib/Home/view_model/booking_view_model.dart` | Slots come from `/availability`; a slot now carries its backend `id` and 24-hour times, not just a label. `continueToPayment()` is now async and quotes before it returns; `loadPayment()` fetches the saved cards; added `refreshQuote()`, `quoting`, `quote`, `savedMethods` |
| `lib/Home/model/cost_estimate.dart` | Rebuilt around explicit amounts: `CostEstimate.fromQuote()` (the real one) and `CostEstimate.derived()` (the offline fallback, same numbers as before). Added surcharge / tip / donation, `timeLabel`, `currency`, `fromQuote`, `minimumBillingApplied`, `taxInclusive` |
| `lib/Home/model/booking_draft.dart` | Added `slotId`, `startTime`, `endTime`, `serviceSlug`, `apiDate`, `apiTime` and `to24Hour()`. `slotId` is local only — it is never sent (§6b) |
| `lib/Home/model/booking_request.dart` | Rewritten to the published `POST /api/bookings` schema: `slotId` removed, `serviceOptionId` / `stripePaymentMethodId` / `location` / `bookingDetails` added; `notes` became `bookingDetails.description` |
| `lib/Home/model/currency.dart` | Added `Currency.fromCode()` (for the quote's bare code) and `formatExact()` (two decimals, for money about to be charged) |
| `lib/Home/view/cost_estimate_screen.dart` | Quote-driven rows with the optional ones hidden when zero, currency-aware money, breakdown + picker skeletons, a fallback notice, minimum-billing line, and an escrow note driven by `chargeTiming` |
| `lib/Home/view/home_screen.dart` | Category tap → Available Taskers; skeletons |
| `lib/Home/view/available_taskers_screen.dart` | Skeleton, "Filters (n)" chip, "Show more taskers", filter-aware empty state |
| `lib/Home/view/tasker_profile_screen.dart` | Profile + review skeletons, real review total, "Recent Work" gallery from `workImages` |
| `lib/Home/view/booking_schedule_screen.dart` | Real slots, timezone line, calendar greys out days the tasker has not published, three distinct empty-strip messages, and a "Continue to Payment" that spins while it quotes |
| `lib/Home/widgets/tasker_filter_sheet.dart` | Rebuilt to the design |
| `lib/Home/widgets/tasker_widgets.dart` | `HourlyRate` takes a formatted label (currency-aware); `EliteBadge.of(tasker)` shows the tier name ("Gold") |

---

## 9. Behaviour worth knowing

- **Errors show the backend's own message.** `HomeViewModel._showApiError` prefers
  `ApiError.displayMessage` over a generic string, so "No taskers found in this area"
  reaches the user instead of "Something went wrong".
- **Independent calls fail independently.** A failed catalogue does not blank the
  featured taskers, and a failed profile does not hide the reviews.
- **Favourites are optimistic.** The ❤ flips instantly; if the call fails it flips
  back and says why — it never leaves a heart the server did not record.
- **Favourites failing is not an error on Home.** A signed-out user simply has none.
- **Home search stays client-side** over the nine categories and nine taskers already
  fetched. `/api/services` and `/api/taskers` both accept `search`, so if you want
  server-side search say so — it needs a debounce, which is why I left it.
- **Elite badge** honours `eliteProfileBadgeVisible`, so an elite tasker the backend
  does not want advertised is not badged.
- **A priceless quote is a failure, not a free booking.** A response with no money in
  it throws rather than putting a "Confirm & Pay $0.00" button on screen.
- **Optional breakdown rows are hidden, not zeroed.** An ordinary booking reads
  exactly like the design instead of showing a column of zeroes.

---

## 10. Tests

```
flutter test        # 263 passing
flutter analyze     # no errors, no warnings
```

| File | Covers |
|------|--------|
| `test/tasker_api_test.dart` (35 tests) | Query building (including the guide's fully filtered call), the 15→25 km retry, every parser, the client-side rating filter, `mergeDetail`, favourites, the quote request/response, `to24Hour`, `CostEstimate` both ways, and the payments endpoint's bare array |
| `test/shimmer_test.dart` (10 tests) | The kit's behaviour and all nine skeletons at three sizes × two text scales |
| `test/dashboard_overview_test.dart` (19 tests) | The payload, the service, the greeting/balance/metrics on the view model, the all-zero-metrics rule, `TaskStats.fromMetrics`, both tabs rendering reported vs derived figures, and the header shimmering rather than showing the cached name or the seeded balance |
| `test/empty_state_test.dart` (1 test) | `EmptyStateBox` centring inside a start-aligned column (reads 55.0 without the fix, 200.0 with it) |
| `test/bookings_api_test.dart` (23 tests) | See `TASKS_TAB_API.md` |
| `test/booking_flow_test.dart` (26 tests) | Screens assert against stubbed endpoints: what was requested, filters reaching the query, failures, hearts, real slots, the quote firing on Continue with the 24-hour time, a failed quote keeping the user put, and the payment picker |
| `test/support/fake_dio.dart` (new) | Prefix-routed fake `IDio` that records every call and throws realistic `DioException`s |
| `test/support/api_fixtures.dart` (new) | The guide's example bodies, in one place |

`HomeViewModel` and `BookingViewModel` take their services as optional constructor
arguments (defaulting to `FlutterDio`), which is what makes all of this testable
without a network. `BookingScheduleScreen` passes `taskerApi` / `bookingApi` /
`paymentsApi` straight through for the same reason.

---

## 11. Not done / next up

- ~~**Submitting the booking**~~ — done; `POST /api/bookings` is wired. See §6b for
  the body it sends and why there is no `slotId` in it.
- **`city` / `area` / `apartmentSuite` on a booking's location** — the picker cannot
  produce them; see §6b.
- **A tip / donation control.** The quote endpoint accepts `tipAmount` and
  `donationAmount`, and `refreshQuote(tip:, donation:)` is wired to re-price — but
  nothing on screen sets them yet, because the design has no control for it.
- **The Wallet tab's own data** (balance, saved cards, transactions) is still seeded
  locally in `WalletViewModel`. Only the *booking* picker reads real cards, from
  `/api/payments/methods`. Once a wallet endpoint exists, both should come from it.
- **A "Saved taskers" screen** — `FavoritesService.favorites()` returns the full list
  already; only the ids are used today, to fill in the hearts.
