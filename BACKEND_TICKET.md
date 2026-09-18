# Latache API punch list — customer app → backend

Found while wiring the customer app to realtime, calls, notifications, bookings and
disputes. Every file and line reference was verified in `latache-BE` (v3.38.0). The app
works with all of these as they stand, except **API-1** and **API-2**, which push
notifications depend on.

Shareable version: https://claude.ai/artifact/M8Bf2Ffy4Qg1dV4ZzGkNtL

> **Status (18 Sep 2026):** the backend team fixed API-1 to API-9; API-10 is deferred.
> The customer app now uses the fixes — relationship-scoped chat, `pendingRescheduleProposal`,
> `GET /reviews?bookingId=`, error acknowledgements, `call:error.callId`, and presence.
> TASKER-1 is still open in the tasker app. The copy of the backend in this repo imports
> `src/modules/realtime/realtime-ack.filter.ts`, which is not included, so it does not build
> as checked in.

| ID | Item | Area | Priority |
|---|---|---|---|
| API-1 | Call notifications never reach FCM | Push | **Blocker** |
| API-2 | Push payload omits `type` and `category` | Push | **Blocker** |
| API-3 | Push ignores the token's role | Push | Should fix |
| API-4 | No priority, TTL or collapse key on FCM sends | Push | Should fix |
| API-5 | Customer withdrawals are filed under the tasker role | Notifications | Should fix |
| API-6 | A pending reschedule proposal is invisible to a restarted app | Bookings | Should fix |
| API-7 | No `bookingId` filter on reviews | Reviews | Should fix |
| API-8 | Failed socket actions send no acknowledgement | Realtime | Should fix |
| API-9 | `bookingId` is a number in typing events, a string elsewhere | Realtime | Nice to have |
| API-10 | No ETA or distance for live tracking | Bookings | Nice to have |
| TASKER-1 | Tasker app offers SDP before the call is accepted | Tasker app | **Blocker** |

## API-1 — Call notifications never reach FCM

Incoming and missed calls write their rows with `transaction.taskNotification.create(...)`
directly instead of through `NotificationsService.create()`. Only that service calls
`FcmService.enqueueNotification()`, so **no push is ever queued for a call**; they also skip
the locale templates. The customer app can only ring while it is open and connected.

*Where:* `src/modules/realtime/realtime-calls.service.ts` — ~line 257 (`initiate`), ~line 514
(`expireOneRingingCall`).
*Need:* create both through `NotificationsService.create()` (or call `enqueueNotification`
alongside), with the short-TTL/high-priority settings of API-4. Data-only (no `notification`
block) would let Android show a full-screen incoming call.

## API-2 — Push payload omits `type` and `category`

FCM `data` carries `notificationId`, `entityType`, `entityId` and metadata, but not `type` or
`category` (both present in the REST and socket payloads). `type` is what decides which screen
a tapped push opens — `booking_message` → chat, `task_confirmed`/`tasker_arrived` → task,
`incoming_voice_call` → call, `missed_voice_call` → chat. The app currently infers this from
`entityType` plus `metadata.messageId`, which will route new event types wrongly.

*Where:* `src/modules/fcm/fcm.service.ts` — `send()`, the `message.data` object.
*Need:* add `type` and `category` to `data` (both already on the row being read).

## API-3 — Push ignores the token's role

Notifications are role-scoped (`audienceRole` drives the socket room and the feed); push is
not. `enqueueNotification()` selects every enabled token for the user id, so a dual-role
account receives both apps' pushes on both devices.

*Where:* `src/modules/fcm/fcm.service.ts` — `enqueueNotification()`; `FcmDeviceTokens` has no
role column.
*Need:* store a role with the token and match it on enqueue. Name the field (e.g. `role` on
`POST /api/notifications/push-tokens`) and the app will send it — it registers right after
sign-in, when the active role is known.

## API-4 — No priority, TTL or collapse key on FCM sends

The v1 message has only `token`, `notification` and `data` — no `android` or `apns` block. On
Android messages can be held in Doze; and with backoff up to an hour (`FCM_RETRY_BASE_MS`,
`FCM_MAX_ATTEMPTS=8`) a delayed message can arrive long after it stopped being true.

*Where:* `src/modules/fcm/fcm.service.ts` — `send()`.
*Need:* per-category options — `android.priority: "high"` and `apns-priority: 10` for calls and
messages, TTL matching how long the notification stays true (≈60 s for a ringing call), and
ideally a `collapse_key` per booking.

## API-5 — Customer withdrawals are filed under the tasker role

`resolveAudienceRole()` maps `entityType: "withdrawal"` to `UserRole.Tasker` unconditionally,
but customer wallet withdrawals use the same entity type (`payments.service.ts`,
`withdrawal_requested`, `category: "wallet"`). On a dual-role account the customer's own
withdrawal notification never reaches the customer app.

*Where:* `src/modules/notifications/notifications.service.ts` — `resolveAudienceRole()`.
*Need:* a distinct entity type (`customer_withdrawal`), or an explicit `audienceRole` at the
creation site.

## API-6 — A pending reschedule proposal is invisible to a restarted app

A tasker's proposed time reaches the customer only through `booking:updated`
(`reason: "reschedule_proposed"`, with `proposalId`) or the notification. Neither survives an
app restart and `GET /api/bookings/:id` does not mention it, so the customer cannot find or
answer a proposal the booking is waiting on.

*Where:* `src/modules/bookings/bookings.service.ts` — `serialize()`.
*Need:* `pendingRescheduleProposal: {id, proposedDate, proposedTime, note, status, createdAt}`
or `null` on the booking payload.

## API-7 — No `bookingId` filter on reviews

To tell whether a booking was reviewed, the app calls `GET /api/reviews?view=given&limit=100`
and searches for the booking — a hundred rows to answer a one-booking question, and wrong for
a customer with more than a hundred reviews.

*Where:* `src/modules/reviews/reviews.dto.ts` — `ListReviewsQueryDto`.
*Need:* a `bookingId` query parameter, or `myReview` on the booking payload.

## API-8 — Failed socket actions send no acknowledgement

Call actions are emitted with an ack. On failure the gateway throws `WsException`, which sends
no ack, so the client waits out its 12 s timeout. `call:error` arrives immediately but carries
`action`, `statusCode`, `message` — no `callId`/`clientRequestId` to attribute it.

*Where:* `src/modules/realtime/realtime.gateway.ts` — `callOperation()`.
*Need:* an error ack (`{ error: { statusCode, message } }`) and the call id echoed on
`call:error`.

## API-9 — `bookingId` type is inconsistent

`conversation:typing` sends `bookingId` as a number; booking, chat and call payloads send it as
a string. Harmless (the app coerces), worth aligning.

## API-10 — No ETA or distance for live tracking

`GET /api/bookings/:id/navigation` returns `routeMetrics: null`, deliberately. Agreed — the app
shows the live position with no invented ETA. Flagging it as a product gap: "arriving in 12
min" is what customers ask for. Needs a routing provider.

## TASKER-1 — Tasker app offers SDP before the call is accepted

Not a backend bug; it blocks tasker → customer calls. `CallViewModel._place()` emits
`call:offer` straight after `call:initiate`, while ringing. The server correctly refuses to
relay before acceptance (`signalTarget()`) and replies `call:error`, which the tasker app
treats as fatal and ends the call.

*Where:* `latache_tasker/lib/Calls/view_model/call_view_model.dart` — `_place()`.
*Fix:* send the offer when `call:state` reports `accepted` (as the customer app now does); the
callee answers on `call:offer`. Also ignore `call:error` for a call that is not the current one.

## Please confirm

- **Push is on in production** — with `FCM_ENABLED=false`, `POST /api/notifications/push-tokens`
  answers 503 and the app cannot tell that apart from a misconfiguration. The BullMQ worker
  (`npm run start:worker`) must run too.
- **An APNs key is uploaded** to Firebase project `latache-5585d`, or iOS push cannot be
  delivered. The app-side iOS setup (capability, background modes) is ours.
- **Access tokens last 1 day** (`JWT_EXPIRES_IN`) and the app does not call
  `POST /api/auth/refresh`. Should clients refresh before expiry? The socket uses the same
  token, so it drops with it.
- **Dispute evidence uploads use `booking-attachments`** (what `verifyDisputeAttachments`
  accepts) — confirming that is the intended folder.
