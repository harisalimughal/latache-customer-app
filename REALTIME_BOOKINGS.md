# Realtime, live tasks, calls, notifications, reviews and disputes

The customer side of everything that happens to a booking after it is sent, the
Socket.IO connection that keeps it live, and notifications (in-app and push).

REST stays the source of truth throughout: a socket event is a cue to re-read, never
the state itself, so a dropped connection costs freshness, not correctness.

---

## 1. The connection — `lib/core/realtime/`

| | |
|---|---|
| Discovery | `GET /api/realtime/session` (namespace, path, transports, auth key, call policy, ICE servers) |
| Connect | `wss://<api host>/realtime`, path `/socket.io`, websocket only, `auth.token = <access JWT>` |
| Who | Members only — started by `SessionViewModel.signedIn()` (`restart()`), stopped by `signedOut()`. Guest tokens are rejected by the gateway, so guests never connect |
| Rooms | `booking:subscribe {bookingId}` for a job's status, timer and location; `conversation:subscribe {conversationId}` for a chat. Both reference-counted and rejoined on every reconnect |
| Refused actions | Acknowledged with an error (`{error: {statusCode, message}}`) instead of timing out; the message is kept as `lastActionError` and shown |
| Duplicates | Persisted events arrive in `{eventId, occurredAt, data}` and are de-duplicated by `eventId` (last 300); transient ones (typing, SDP, ICE) never are |
| Reconnect | `reconnected` fires after a drop (and on app resume), and every listener re-reads over REST |
| Revoked session | `auth:session_invalid` stops the socket; the next REST call's 401 handles sign-out |

`RealtimeService.shared` is the one connection. Every view model takes an optional
`RealtimeService`; tests run against `RealtimeService.inert()` (set globally in
`test/flutter_test_config.dart`) and push events with `debugReceive`.
`RealtimeTransport` wraps socket.io so the service is tested with `FakeTransport`.

Verified against production: `wss://api.xn--latche-yta.com/socket.io/?EIO=4&transport=websocket` upgrades (101).

## 2. Booking lifecycle

`Booking.status` now reads every backend status:
`pending → confirmed → en_route → arrived → in_progress → awaiting_customer_approval → completed`, plus `cancelled`.
`en_route`, `arrived` and `awaiting_customer_approval` used to fall through to
"Booked"; they are now "On the Way", "Arrived" and "Awaiting Approval", count as
active, and drive the reminder card's wording.

`TaskService` (`lib/services/task_service.dart`) — the customer's endpoints:

| Endpoint | Used for |
|---|---|
| `GET /api/bookings/:id` | The task |
| `GET /api/bookings/:id/navigation` | Destination + tasker's last position (map) |
| `GET /api/bookings/:id/timer` | Billable clock (counts on locally from when it was fetched, not from the device clock vs `startedAt`) |
| `GET /api/bookings/:id/work-verification` | Front-door / completion proof photos, whether a code can be issued |
| `POST …/work/start-code`, `…/work/completion-code` | The 6-digit codes the customer reads to the tasker |
| `POST /api/bookings/:id/complete` | Approve a submitted job (`requires_action` → Stripe `handleNextAction`) |
| `POST /api/bookings/:id/extend` | Authorise 15/30/60/90 more minutes while in progress |
| `POST …/duration-review/approve` | Accept overtime that is holding the charge |
| `PATCH /api/bookings/:id/billing` | Tip |
| `POST /api/bookings/:id/cancel` | Cancel / withdraw, with a reason |
| `POST /api/bookings/:id/reschedule` | Move to another open slot (from `GET /api/taskers/:id/availability`) |
| `GET/POST …/reschedule-proposals/:id(/respond)` | A time the tasker proposed — carried on the booking as `pendingRescheduleProposal` (so it is found after a restart), and pushed as `booking:updated` reason `reschedule_proposed` |
| `GET /api/payments/bookings/:id`, `POST …/retry` | Final charge state, retry |

### Task Details screen — `lib/Tasker/view/task_details_screen.dart`

Opened from a task card, the reminder card's **Track**, Hired Tasker job rows,
Transaction Details ("View task") and **Track Task** on the booking confirmation.
It joins the booking's room while open:

| Event | Effect |
|---|---|
| `booking:updated` | Re-reads the booking and the pieces its stage needs (coalesced 250 ms); tells the Tasks tab |
| `booking:location` | Moves the tasker pin on the map immediately |
| `booking:timer` | Re-reads the timer |

Stage cards: waiting for acceptance → booked → **live map** (flutter_map + OpenStreetMap
tiles, no key; no ETA/route, since the backend has none) → **front-door photo + start
code** → **running timer** with Add time → **completion photo + completion code** (or
Approve & complete without verification) → **approve** (with the auto-approval time) →
**payment** (paid / retry / approve extra time / tip) → **review** and **disputes**.
Reschedule and Cancel sit at the bottom while allowed.

The Tasks tab (`TaskerViewModel`) joins the rooms of every booking in play and
re-reads its lists quietly (no skeletons) on `booking:updated`. The booking
confirmation screen updates on `booking:updated` instead of waiting for a pull.

## 3. Chat — `ChatViewModel`

Chat is **relationship-scoped**: one conversation per customer–tasker pair, across
every job, which can start before any booking — see `MESSAGING_API.md` §2.

| Event | Effect |
|---|---|
| `conversation:message` | Appended to the open thread (own echoes matched by `clientMessageId` and ignored), row moves to the top, unread badge +1 unless the thread is on screen — in which case it is marked read |
| `conversation:read` | The customer's messages up to `throughMessageId` get read ticks (✓ → ✓✓ in terracotta) |
| `conversation:typing` | "…" bubble for the other party; clears on their message, on `isTyping: false`, or after 6 s |
| `presence:online` / `presence:offline` | The header's online dot and "Last seen …" line, and the dot on the list rows |

All carry `conversationId`. The customer's own typing is sent (throttled to every 3 s,
stopped after 4 s idle, on send, or on leaving the thread). The tab joins the rooms of
the conversations it lists; a message for one it has not loaded re-reads the list.

## 4. Voice and video calls — `lib/Calls/`

`flutter_webrtc`, peer to peer; the socket only carries the lifecycle and signalling.

1. Caller emits `call:initiate {bookingId, type, clientRequestId}` → ack is the call (ringing).
2. Callee gets `call:incoming` (user room). `IncomingCallWatcher` (started in `main`) opens `CallScreen` over whatever is on screen.
3. Callee emits `call:accept`; both sides get `call:state` accepted.
4. **The caller creates the offer only after `call:state` says accepted** — the server refuses to relay SDP/ICE for a ringing call. The callee answers. ICE candidates are relayed both ways and queued until the remote description is set.
5. `call:end` / `call:reject` / `call:cancel`; any over state on `call:state` closes the screen. Ringing times out from the call's `expiresAt`.

Calls are offered from the chat header (voice and video) and the Task Details tasker
card, only while the booking is `confirmed / en_route / arrived / in_progress` (the
server's `allowedBookingStatuses`) and the socket is up; otherwise `CallLauncher` says
why. ICE servers (STUN/TURN) come from the session. Media sits behind `CallMedia`,
so the signalling is tested with a fake.

Platform: Android `RECORD_AUDIO`, `CAMERA`, `MODIFY_AUDIO_SETTINGS`, network and
Bluetooth permissions; iOS `NSMicrophoneUsageDescription`, updated camera text, and
background `audio` so a call survives locking the phone.

Calls ring only while the app is open — waking a closed app needs push (not wired).

## 5. Notifications — `lib/core/notifications/`

Three channels, one record. The **feed** (`GET /api/notifications`) is the durable
list; the **socket** delivers `notification:created` / `notification:read` /
`notifications:read_all` while the app is open; **FCM** delivers when it is not.

| | |
|---|---|
| Register | `POST /api/notifications/push-tokens` `{token, platform, deviceId}` on sign-in and on every token rotation |
| Unregister | `DELETE /api/notifications/push-tokens` — run *before* the session is cleared, since it needs the bearer token |
| Feed and badge | Live: a notification created anywhere is prepended and the bell's count moves; read on another device clears it here |
| In the foreground | A banner slides down over any screen (`InAppNotificationWatcher`) — except a ringing call (the call screen takes over) and a message in the chat already open |
| In the background | The system's own notification; tapping it opens the app at the right screen |
| Launched from a push | Held until the dashboard is on screen, then opened |
| Socket down | The FCM copy is shown as a local notification instead, so nothing is missed and nothing is shown twice |

Where a tap goes (`NotificationTarget`, decided from `entityType` / `type` /
metadata, so the feed, a banner and a push all agree):

| Notification | Opens |
|---|---|
| `booking` (accepted, on the way, arrived, codes, completion, payment…) | Task Details |
| `conversation` (`booking_message`) | That conversation |
| `reschedule_proposal` | Task Details, with the proposal to accept or decline |
| `conversation_call` (`incoming_*_call`, `missed_*_call`) | Looked up over REST on tap: the call screen if it is still ringing, otherwise the chat with whoever called |
| `dispute` | The dispute |
| wallet / payment without a booking | The Wallet tab |
| anything else | The notification feed |

Platform: Android `POST_NOTIFICATIONS`, a `latache_default` high-importance channel
declared as the FCM default, and core-library desugaring (needed by
`flutter_local_notifications`); iOS `remote-notification` background mode.

**Still needed outside the app:** in Xcode, add the *Push Notifications* capability to
the Runner target, and upload an APNs key to the Firebase project — without those, iOS
push cannot be delivered. The backend must run with `FCM_ENABLED=true` and its worker;
while it is off, `POST /push-tokens` answers 503 and the app carries on with the socket
and the feed.

## 6. Disputes — `lib/Disputes/`

| Endpoint | |
|---|---|
| `POST /api/bookings/:id/disputes` | **Report a problem** — category, description (≥ 20 chars), up to 5 photos (uploaded to `booking-attachments`), `Idempotency-Key` |
| `GET /api/disputes?bookingId=` | Disputes shown on the task |
| `GET /api/disputes/:id` | Dispute screen |
| `POST /api/disputes/:id/actions` | `comment`, `withdraw`, `accept_proposal` / `reject_proposal`, `appeal` — offered only when `availableParticipantActions` lists them |
| `POST /api/disputes/:id/evidence` | Answer an evidence request with photos |
| `POST /api/disputes/:id/satisfaction` | Rate the handling once closed |

"Report a problem" appears once the job has been submitted as done
(`awaiting_customer_approval` or `completed`) and no dispute is active.

## 7. Reviews — `ReviewsService`

`GET /api/reviews?view=given&bookingId=` finds the review for one task.
`GET /api/reviews?view=given` fills the Tasks tab's Reviews segment (replacing the
seeded rows) and finds the review for a task; `POST /api/reviews/bookings/:id` writes
one from Task Details; `PATCH /api/reviews/:id` edits (from either place).

---

## Not done

- **`referral:updated`** socket events — referrals are not in the customer app.
- **Support tickets** (`support:*` events and `/api/support/tickets`) — not booking work.
- **Send Reminder** on the reminder card — no endpoint.
- **Call history** (`GET /api/conversations/:id/calls`) is used only to settle a lost accept, not listed anywhere.

## Tests

| File | Covers |
|---|---|
| `test/realtime_service_test.dart` | Envelope parsing, session policy, rooms + ref counts, rejoin on reconnect, de-duplication, revoked session, restart, acks |
| `test/task_service_test.dart` | New statuses and reminder wording; every lifecycle endpoint's request and parsing |
| `test/task_details_test.dart` | Live map follows `booking:location`; status push re-reads; start code; timer + add time; completion code; approve; retry payment; withdraw with reason; reschedule; live reschedule proposal; task card → details; Tasks tab quiet refresh |
| `test/chat_realtime_test.dart` | Conversation rooms, unread bump + de-dup, typing bubble, live reply marked read, read receipts, own typing on/off, presence |
| `test/conversations_api_test.dart` | The relationship model; every endpoint by id and by tasker; opening by tasker; the first message creating the conversation |
| `test/calls_test.dart` | Caller offers only after accept; callee answers; refused microphone; server refusal message; cancel while ringing; incoming ring + decline + auto-close; controls |
| `test/reviews_disputes_test.dart` | Reviews segment from the API; rate from details; report a problem with photos → dispute screen; accept settlement + comment; open dispute replaces Report |
| `test/notifications_test.dart` | Where every notification leads (feed, banner and push agree); push registration, rotation and unregister; a 503 backend; foreground push only while the socket is down; launch-from-push; live feed and badge; banner rules; feed tap marks read and opens |
