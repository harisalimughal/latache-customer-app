# Tasks Tab — API Integration

The Tasks tab now runs on the bookings endpoints. Same structure as the rest of the
app: **screen → view model → service → `IDio` → `FlutterDio` → Dio**.

See `API_INTEGRATION.md` for the Home, tasker and cost-estimate endpoints.
**Account, notifications and wallet: [`ACCOUNT_WALLET_API.md`](ACCOUNT_WALLET_API.md).**

**Messaging: [`MESSAGING_API.md`](MESSAGING_API.md).**

---

## 1. Endpoint → screen map

| # | Endpoint | What it fills | Service | View model |
|---|----------|---------------|---------|------------|
| 1 | `GET /api/bookings?bucket=booked&page=1&limit=20` | **Booked Tasks** segment | `BookingsService.bookings()` | `TaskerViewModel._loadBucket()` |
| 2 | `GET /api/bookings?bucket=ongoing&page=1&limit=20` | **Booked Tasks** segment (pinned to the top) | same | same |
| 3 | `GET /api/bookings?bucket=history&page=1&limit=20` | **History** segment, **Previously Hired** card, **Completion Rate** tile | same | same |
| 4 | `GET /api/bookings/next` | **Next Task Reminder** card | `BookingsService.nextBooking()` | `TaskerViewModel._loadReminder()` |

All four fire together on open and on pull-to-refresh — the tab is four round trips
deep, and running them in sequence would be four times the wait.

---

## 2. How the three buckets map to the two list segments

The design has three segments; the API has three buckets. They are **not** the same
three.

```
API bucket          UI segment
──────────          ──────────
ongoing    ─┐
            ├──────► "Booked Tasks"   (ongoing pinned above booked)
booked     ─┘
history    ─────────► "History"
                      "Reviews"       ← no endpoint; see §6
```

**Why `ongoing` rides with `booked`:** a job that is happening right now is neither
history nor something the user should have to hunt for. It sits at the top of what is
coming, with an amber **In Progress** chip. Both are sorted soonest-first; History is
sorted newest-first, which is the order a history is read in.

Paging is **per bucket**. "Show more tasks" on History asks only History for page 2 —
it never disturbs what Booked Tasks is holding, and vice versa. `BucketState` in the
view model holds each bucket's list, page and total independently.

---

## 3. The stat tiles are derived, not fetched

There is no stats endpoint, so all three tiles are computed from the buckets. That
keeps the numbers in step with the lists underneath rather than letting two sources
drift apart.

| Tile | How it is computed |
|------|--------------------|
| **Total Bookings / Active** | `booked.totalItems + ongoing.totalItems` — the backend's counts, not the page sizes |
| **Completion Rate** | Of the history items that actually finished (`completed` + `cancelled`), the share that completed. No history yet gives **0%**, not a flattering 100% |
| **Avg. Rating** | The average `counterparty.rating` across every loaded booking |

### ✅ Superseded by `GET /api/dashboard/overview`

The derivations above are now the **fallback**. `GET /api/dashboard/overview` reports
all three directly, and the tiles prefer it:

| Tile | Reported field |
|------|----------------|
| Total Bookings / Active | `metrics.activeTasks` |
| Avg. Rating | `metrics.averageRatingGiven` |
| Completion Rate | `metrics.taskCompletionPercent`, rounded |

That closes the caveat this section used to carry: no endpoint reported the
*customer's* own average rating, so the tile could only show the average rating of the
taskers they hired. `averageRatingGiven` is the number the "/5.0" always implied.

The overview is fetched by the dashboard shell, so the Tasks tab has it whichever tab
the app opens on. The derived figures still stand in when the call fails or when the
metrics block comes back all zeroes. See `API_INTEGRATION.md` §7.

---

## 4. Reminder card and "Previously Hired"

**Next Task Reminder** comes from `GET /api/bookings/next`, built through
`TaskReminder.fromBooking`. It is the same `Booking` the list rows are built from, so
the card and the row for one job can never disagree. The card names the tasker by
first name — "Marcus is arriving soon!" reads as a person; the full name reads as a
record.

A customer with nothing booked is the ordinary case, not an error. An empty body, a
`null`, or a 404 all come back as `null` and the card simply does not render.
`_loadReminder` also swallows its own failures on purpose: a missing reminder should
not put an error toast over a screen full of perfectly good bookings.

**Previously Hired** is derived from the history bucket rather than fetched — the
taskers you have worked with *are* the counterparties on your finished bookings, so a
separate endpoint would only be a second source of the same truth. Deduped by tasker
id, dated to their most recent job, with the trade of that job as the chip.

---

## 5. New and changed files

### New
| File | What it is |
|------|-----------|
| `lib/Tasker/model/booking.dart` | The whole payload: `Booking`, plus `BookingStatus`, `BookingBucket`, `BookingCounterparty`, `BookingLocation`, `BookingDetails` + `BookingAttachment`, `WorkVerification`, `BookingTiming`, `BookingPayment`, `BookingCounts` |
| `lib/services/bookings_service.dart` | `GET /api/bookings` and `/next`, plus the `BookingPage` envelope |
| `lib/Tasker/widgets/task_skeletons.dart` | `StatsRowSkeleton`, `ReminderCardSkeleton`, `TaskListSkeleton` |

### Changed
| File | Change |
|------|--------|
| `lib/Tasker/view_model/tasker_view_model.dart` | Rewritten on the API. Per-bucket state and paging, derived stats, derived previously-hired, injectable `BookingsService`, `detach()` |
| `lib/Tasker/view/tasker_screen.dart` | Rows take `Booking`; skeletons while loading; "Show more tasks"; status colour keyed on `BookingStatus`; meta line gained the time range, the hourly rate and the message count; stat tiles prefer the dashboard's reported metrics |
| `lib/Tasker/model/task_stats.dart` | Added `TaskStats.fromMetrics()` |
| `lib/Tasker/model/task_reminder.dart` | `TaskReminder.fromBooking()` replaces the old `fromJson` |
| `lib/Tasker/model/previous_tasker.dart` | `PreviousTasker.fromBooking()` replaces the old `fromJson` |
| `lib/Home/model/tasker_service.dart` | Added `TaskerService.read()` — a booking's `service` / `serviceOption` reuse this shape |
| `lib/sdk/network/utils/config.dart` | Added `BOOKINGS`, `NEXT_BOOKING`, `BOOKINGS_PAGE_LIMIT` |

### Deleted
- `lib/Tasker/model/booked_task.dart` — `Booking` replaces it. The old model was a
  lossy subset (service, tasker name, date, status); keeping it would have meant
  throwing away the location, payment, verification and counts on every row and then
  re-fetching them for any screen that needed them.

---

## 6. Parsing decisions worth knowing

- **`totalChargedAmount` arrives as a string.** The documented sample sends
  `"sample-value"`. It is coerced, not cast, so an unreadable total becomes 0 and
  `BookingPayment.displayTotal` falls back to summing the lines.
- **`date` + `startTime` are two fields, one moment.** `Booking.scheduledAt` combines
  them; `endsAt` does the same with `endTime`. A booking with an unreadable date falls
  back to `createdAt`, then to now — a bad record should sink in the list, not crash it.
- **Unknown statuses stay visible.** `BookingStatus.unknown` rather than being folded
  into "Booked", so a new backend state shows up instead of hiding.
- **The echoed `bucket` wins.** The response states which list it answered for, and
  `BookingPage` trusts that over what was asked. It is how a late response from a
  bucket the user has since switched away from can be recognised.
- **One failed bucket does not blank the others.** Each reports its own error and the
  rest still render.
- **The Reviews segment is still seeded.** There is no endpoint for the reviews a
  *customer wrote*. `GET /api/taskers/:id/reviews` answers with `view: "received"` —
  the reviews a tasker was *given* — which is a different list. `_fetchReviews()` is
  one method to swap when a written-reviews endpoint lands; nothing else changes.

### Parsed but not yet on screen

`workVerification`, `timing` and `payment` are fully modelled and tested, but the
current design has nowhere to show them. They are ready for:

- a live-job screen (`WorkVerification.completedSteps` is a 0–4 progress reading, and
  `stateEndpoint` is the poll URL the backend hands you)
- an approval countdown (`timing.completionApprovalDueAt`, `timing.awaitingApproval`)
- a receipt (`payment.*`, `BookingPayment.totalLabel`)

---

## 7. Shimmer

Three new skeletons, built on the same kit as everything else
(`lib/Utils/shimmer.dart` — see `API_INTEGRATION.md` §4).

| Where | Skeleton |
|-------|----------|
| Greeting | `GreetingSkeleton` (in `home_skeletons.dart`) |
| Balance card | `BalanceCardSkeleton` (in `home_skeletons.dart`) |
| Header stat tiles | `StatsRowSkeleton` — waits on the dashboard overview too, so the derived figures never flash before the reported ones |
| Next Task Reminder | `ReminderCardSkeleton` |
| Booked / History rows | `TaskListSkeleton` |

The first two carry their own base colour rather than inheriting the page's cream
one — they sit on the terracotta header and the sand reminder panel, where a cream
skeleton would be invisible.

---

## 8. One layout fix that came with this

The status chip on a task card now has to fit **"In Progress"**, which is roughly
twice the width of "Booked". On a 320px phone at a 1.3× text scale it overflowed the
title row by 6.5px. Both halves of that row are now flexible (`Expanded(flex: 3)` for
the service name, `Flexible(flex: 2)` for the chip), so the row shrinks instead of
overflowing at any size.

---

## 9. Tests

```
flutter test        # 263 passing
flutter analyze     # no errors, no warnings
```

`test/bookings_api_test.dart` (new, 23 tests):

| Group | Covers |
|-------|--------|
| `Booking` | The documented payload end to end, date+time combining, the string total, every status, and a payload with nothing in it |
| `BookingsService` | The bucket query, the echoed bucket winning, paging, the next booking, and the three ways "nothing next" arrives |
| `TaskerViewModel` | All four calls firing, ongoing pinned above booked, history newest-first, the derived stats, the reminder, deduped previously-hired, one bucket failing alone, per-bucket paging |
| the Tasks tab | The rendered reminder / stats / rows, and the empty state |

`test/support/api_fixtures.dart` gained `bookingItem()`, `bookingsBody()`, the three
bucket bodies, `nextBookingBody` and `bookingsRoute()`. `test/support/fake_dio.dart`
gained query-dependent routes, so one stub can answer `?bucket=booked` and
`?bucket=history` differently — and either can be made to fail on its own.

`TaskerViewModel` takes its service as an optional constructor argument (defaulting to
`FlutterDio`), which is what makes all of this testable without a network.

---

## 10. Not done

- **Edit a booking.** The "Edit" pill in the design is present in the code but
  commented out, and there is no reschedule/cancel endpoint. The row's tap still opens
  a placeholder.
- **Start Chat / Track / Send Reminder** on the reminder card still report back
  locally — no chat, tracking or notification endpoints were supplied.
  `TaskerViewModel.nextBooking` holds the whole booking (tasker id, phone, location,
  coordinates) so all three are one call away when those land.
- **The Reviews segment** — see §6.
- **The wallet balance** in this tab's header still comes from `WalletViewModel`'s
  seeded data, as it does on Home.
