# Messaging — API Integration

Six conversation endpoints, plus request logging across the whole network layer.

See `API_INTEGRATION.md`, `TASKS_TAB_API.md` and `ACCOUNT_WALLET_API.md` for the rest.

---

## 1. Endpoint → screen map

| # | Endpoint | Screen | Service | View model |
|---|----------|--------|---------|------------|
| 1 | `GET /api/conversations` | **Messages tab** | `ConversationsService.conversations()` | `ChatViewModel.load()` |
| 2 | `GET /api/conversations/unread-count` | Messages tab badge | `ConversationsService.unreadCount()` | `ChatViewModel.refreshUnreadCount()` |
| 3 | `GET /api/conversations/:bookingId` | Chat header on a cold open | `ConversationsService.conversation()` | `ChatViewModel.openForBooking()` |
| 4 | `GET /api/conversations/:bookingId/messages` | **Chat screen**, **chat sheet** | `ConversationsService.messages()` | `ChatViewModel.loadThread()` |
| 5 | `POST /api/conversations/:bookingId/messages` | Sending | `ConversationsService.send()` | `ChatViewModel.send()` / `retry()` |
| 6 | `POST /api/conversations/:bookingId/read` | Opening a thread | `ConversationsService.markRead()` | `ChatViewModel._markThreadRead()` |

---

## 2. ⚠️ A conversation belongs to a booking

Every endpoint is addressed by **`:bookingId`**. There is no way to reach a thread by
tasker. That changes where chat can be opened from:

```
Select Date & Time   ──►  no booking yet  ──►  no thread
Booking Confirmed    ──►  bookingId       ──►  "Message Tasker" opens the chat
Messages tab / Tasks ──►  bookingId       ──►  opens the chat
```

The chat sheet on **Select Date & Time** could not work as designed — it was opened
with a `Tasker` and posted into a local thread. It now says *"Chat opens once you
book"* and offers a way back, instead of a composer whose send button could only fail.

`TaskerChatSheet.show(context, tasker: …, bookingId: …)` takes the booking; without one
it renders that state. `ChatViewModel.openForTasker` is gone — replaced by
`openForBooking(bookingId, seed:)`, where `seed` paints the header immediately from
what the caller already knows.

`BookingConfirmation` gained a `bookingId` field for this. **It is empty today**,
because `POST /api/bookings` still has no spec — see §6.

---

## 3. Sending is optimistic, and matched on `clientMessageId`

That field is the point of the whole design:

1. The client mints an id (`ConversationsService.newClientMessageId()`).
2. The bubble appears at once, `MessageStatus.sending`.
3. The POST carries the id; the server echoes it back.
4. The reply **replaces** the bubble, matched on that id — so a message never appears
   twice, and a retry cannot post a duplicate.

A failure marks the bubble `failed` and **keeps what the user typed**.
`ChatViewModel.retry(message)` re-sends with the *same* client id, so the backend sees
one message rather than two.

---

## 4. Read receipts

Opening a thread posts `/read` through the newest message **from the other party** that
has a real server id. Never one of ours, and never an optimistic bubble — neither is
something the endpoint can accept. It is silent: a failed receipt is not worth
interrupting a conversation for.

---

## 5. What the API does not report

**Presence.** The designs show a green dot and "Online · Electrician". Neither REST nor
the socket reports presence, so `ChatViewModel.taskerOnline` stays false, the dot stays
off, and the header states the **service name** instead.

**Typing, live messages and read receipts** now arrive over the socket — see
[REALTIME_BOOKINGS.md](REALTIME_BOOKINGS.md) §3.

**Photos.** The composer's photo button offers Take photo / Choose photos (up to 5 per
message, the endpoint's limit). Picked photos sit in a tray above the field, where they
can be removed or captioned. On send, each is shrunk on the device (1600px, JPEG 82),
uploaded with `POST /api/uploads/single` (`folder: conversation-attachments`), and the
message goes out with them as `attachments` in `ConversationAttachmentDto` shape
(`publicId`, `secureUrl`, `resourceType`, `bytes`, `originalFileName`, `mimeType`). A
caption travels as `body`; a photo on its own sends no `body` at all.

The bubble shows the photos the moment send is tapped, from the copies on the device,
under a spinner until they land. If an upload or the send fails, the bubble says
"Not sent · Tap to retry"; a retry reuses the same `clientMessageId` and uploads only the
photos that failed. Tapping a delivered photo opens it full screen (swipe, pinch to zoom).
Attachments that are not photos (a tasker's PDF, say) render as a chip that opens the file.

The booking chat sheet keeps its composer text-only, for quick questions.

---

## 6. Still missing: `POST /api/bookings`

The booking-creation endpoint has never been specified. "Confirm & Pay" still mints a
local `#TK-…` reference and creates nothing server-side, so `BookingConfirmation.bookingId`
is empty and **"Message Tasker" has no thread to open yet**.

Everything downstream of it is ready. Send the spec and it is a small change:
`BookingViewModel._submitBooking()` and one line in `booking_confirmed_screen.dart`.

---

## 7. Request logging

`lib/sdk/network/api_logger.dart` — a Dio `Interceptor` on **every** instance
(`dioInstance`, `loginDioInstance`, `signupDioInstance`, `forgetPassDioInstance`), so
one place covers GET, POST, PATCH, PUT and DELETE, including the auth paths that
previously logged nothing.

```
──▶ POST https://latache-backend.vercel.app/api/conversations/234/messages
  headers : { "Authorization": "Bearer ***(214)", … }
  body    : { "clientMessageId": "msg-…", "body": "See you at 10!" }
◀── 201 POST https://latache-backend.vercel.app/api/conversations/234/messages
  body    : { "id": "msg_003", … }
```

- **Debug only.** `kDebugMode`-guarded: request bodies carry passwords, card details
  and Stripe secrets, and device logs are readable by other software on the phone.
- **Secrets are masked, not printed** — `Authorization`, `x-api-key`, cookies, and any
  `password` / `token` / `clientSecret` / `cvv` / `cardNumber` field at any depth. A
  token still reads as `Bearer ***(214)`, which distinguishes signed-in from signed-out
  without leaking a live credential.
- Bodies over 2000 chars are cut, with the full length noted.
- The ad-hoc `log()` calls scattered through `FlutterDio` are gone — they duplicated
  this, inconsistently, and several methods had none.

`dio_instance.dart` was collapsed to one builder, since the four instances differed
only in headers.

---

## 8. New and changed files

### New
| File | What it is |
|------|-----------|
| `lib/services/conversations_service.dart` | All six endpoints, plus `newClientMessageId()` |
| `lib/sdk/network/api_logger.dart` | The request/response/error interceptor |

### Changed
| File | Change |
|------|--------|
| `lib/Messages/model/chat_message.dart` | Rewritten to the API shape; added `MessageStatus` and `ChatMessage.pending` |
| `lib/Messages/model/conversation.dart` | Rewritten and re-keyed by booking; added `ChatParticipant`, `ConversationPage`, `MessagePage` |
| `lib/Messages/view_model/chat_view_model.dart` | On the API throughout; optimistic send, retry, read receipts, search, paging; seeded threads deleted |
| `lib/Messages/widgets/tasker_chat_sheet.dart` | Takes a `bookingId`; explains itself without one |
| `lib/Messages/view/chat_screen.dart`, `chat_widgets.dart` | Presence removed; preview reads `lastMessageText` |
| `lib/Home/view/booking_confirmed_screen.dart` | "Message Tasker" opens the booking's thread; dropped a hardcoded bell count |
| `lib/Home/model/booking_confirmation.dart` | Added `bookingId` |
| `lib/sdk/network/dio_instance.dart` | One builder; every instance carries `ApiLogger` |
| `lib/sdk/network/flutter_dio.dart` | Duplicate hand-rolled logging removed |

`BookingAttachment` is reused for message attachments — identical shape, so there is
one type rather than two that must be kept in step.

---

## 9. Tests

```
flutter test        # 263 passing
flutter analyze     # no errors, no warnings
```

| File | Covers |
|------|--------|
| `test/conversations_api_test.dart` (new, 20) | The models, all six endpoints, the optimistic send/replace/retry cycle, read-through selection, search, and that presence is not claimed |
| `test/api_logger_test.dart` (new, 13) | What it prints, what it refuses to print (tokens, passwords, Stripe secrets, card numbers — including inside lists), that it never alters a request, and that every Dio instance carries it |

`FakeDio` gained `postRoutes`, so a path that reads a page on GET and writes a single
message on POST can answer both correctly.

**Updated existing tests:** the Messages tab now shows the API's threads; the chat
header states the trade rather than "Online ·"; and the booking-screen chat popup
asserts the "opens once you book" state.
