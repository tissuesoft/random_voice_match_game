# API Reference

Base URL: `http://localhost:3000/api`  
Auth header: `Authorization: Bearer <accessToken>`

---

## REST

### Auth

| Method | Path | Auth | Body / Notes |
|--------|------|------|--------------|
| POST | `/auth/register` | — | `{ email, password, nickname }` |
| POST | `/auth/login` | — | `{ email, password }` → `{ accessToken, user }` |
| POST | `/auth/forgot-password` | — | stub |
| GET | `/auth/me` | JWT | current user |
| GET | `/auth/google` | — | OAuth redirect |
| GET | `/auth/google/callback` | — | redirects to `OAUTH_SUCCESS_REDIRECT?token=` |
| POST | `/auth/google/dev-login` | — | `{ email?, nickname? }` (non-prod) |

### Profile

| Method | Path | Notes |
|--------|------|-------|
| GET | `/profile` | profile + gameProfiles |
| PUT | `/profile` | `{ nickname, age, gender, country, language, favoriteGameIds, gameProfiles[] }` |
| GET | `/profile/recent` | recent matches |

### Games

| Method | Path | Notes |
|--------|------|-------|
| GET | `/games` | active games |
| GET | `/games/play-styles` | tag + labelKo |

### Matching

| Method | Path | Notes |
|--------|------|-------|
| POST | `/matching/start` | `{ gameId, playStyles[] }` |
| POST | `/matching/cancel` | cancel queue |
| GET | `/matching/status` | current queue/match |
| GET | `/matching/rooms/:id` | room + participants + voice |
| POST | `/matching/rooms/:id/leave` | end room for all |

### Voice

| Method | Path | Notes |
|--------|------|-------|
| GET | `/voice/rooms/:matchRoomId/token` | `{ url, token, roomName }` |

### Chat

| Method | Path | Notes |
|--------|------|-------|
| GET | `/chat/rooms/:matchRoomId/history` | last N messages |

### Social

| Method | Path | Notes |
|--------|------|-------|
| POST | `/social/friends` | `{ addresseeId }` |
| POST | `/social/friends/:id/accept` | |
| GET | `/social/friends` | |
| POST | `/social/reports` | `{ reportedId, reason, matchRoomId?, detail? }` |
| POST | `/social/blocks` | `{ blockedId }` |
| DELETE | `/social/blocks/:blockedId` | |
| GET | `/social/blocks` | |

---

## Socket.IO

Connect: `http://localhost:3000`  
Handshake auth: `{ token: "<JWT>" }`

### Matching events

| Event | Direction | Payload |
|-------|-----------|---------|
| `match:start` | C→S | `{ gameId, playStyles }` |
| `match:cancel` | C→S | — |
| `match:joined` | C→S | `{ matchRoomId }` |
| `match:status` | S→C | see below |

`match:status` payload:

```json
{
  "userId": "uuid",
  "status": "queued|searching|matched|joined|left|cancelled",
  "queueId": "uuid",
  "waitingCount": 3,
  "estimatedSeconds": 10,
  "matchRoomId": "uuid",
  "voiceRoomId": "uuid",
  "livekitRoomName": "room_...",
  "livekitToken": "...",
  "livekitUrl": "ws://localhost:7880",
  "partnerId": "uuid",
  "participants": [{ "id": "...", "nickname": "..." }]
}
```

### Chat events

| Event | Direction | Payload |
|-------|-----------|---------|
| `chat:join` | C→S | `{ matchRoomId }` → emits `chat:history` + system join message |
| `chat:leave` | C→S | `{ matchRoomId }` |
| `chat:send` | C→S | `{ matchRoomId, content }` |
| `chat:message` | S→C | message DTO |
| `chat:history` | S→C | `message[]` |
| `chat:error` | S→C | `{ message }` |

Message DTO:

```json
{
  "id": "uuid",
  "matchRoomId": "uuid",
  "senderId": "uuid|null",
  "nickname": "string|null",
  "content": "string",
  "type": "user|system",
  "createdAt": "ISO-8601"
}
```

---

## Play style tags

`casual`, `tryhard`, `ranked`, `normal`, `newbie_welcome`, `pro_welcome`, `mic_ok`, `mic_required`, `age_20_plus`, `korean`
