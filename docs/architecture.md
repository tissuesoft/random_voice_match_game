# Architecture

## Overview

```
┌─────────────┐     REST/JWT      ┌──────────────────┐
│  Flutter    │◄─────────────────►│  NestJS API      │
│  Client     │     Socket.IO     │  + Gateways      │
└──────┬──────┘◄─────────────────►└────────┬─────────┘
       │ LiveKit WS                        │
       ▼                                   ▼
┌─────────────┐                   ┌────────────────┐
│  LiveKit    │                   │ Postgres       │
│  (voice)    │                   │ Redis (queue)  │
└─────────────┘                   └────────────────┘
```

## Layers

| Layer | Tech | Role |
|-------|------|------|
| Client | Flutter | Auth UI, Home/START, Matching wait, Voice Room + Chat |
| API | NestJS | REST for auth/profile/games/social; JWT |
| Realtime | Socket.IO | Matching status push + room text chat |
| Voice | LiveKit | SFU; server issues room join tokens |
| Data | PostgreSQL | Users, games, rooms, messages, social |
| Cache | Redis | Matching queue ZSET (DB fallback if Redis down) |
| Push | FCM stub | Structure only (`PushService`) |

## Matching (MVP)

1. Client `POST /matching/start` or socket `match:start` with `gameId` + `playStyles[]`
2. Entry stored in `matching_queue` + Redis ZSET (`match:queue:{gameId}`)
3. Worker tick (~1.5s) + immediate try:
   - same `gameId`
   - max play-style overlap
   - FIFO among ties
   - skip blocked pairs
   - after `MATCH_RELAX_AFTER_MS` allow 0-overlap
4. Create `match_rooms` + `voice_rooms`, emit `match:status` → `matched` with LiveKit token
5. Client joins chat room + LiveKit

State machine: `queued → searching → matched → joined → left`

## Chat

- Scope: MatchRoom only (no DM / global)
- Events: `chat:join|leave|send|message|history|error`
- Persistence: `chat_messages`
- Filters: empty/max length, simple profanity mask, hide blocked senders in history

## Auth

- Local: bcrypt password hash, email unique
- Google: OAuth2 via passport; local `dev-login` when credentials unset
- JWT in `Authorization` header; Socket auth `{ token }`

## Expansion points (not implemented)

- Party size > 2 (`MatchRoom.capacity`)
- Friend DM module (separate namespace)
- FCM on `matched`
- AI moderation / smarter matching
- Discord invite one-click

See `docs/future.md`.

## Backend modules

```
modules/auth, users, profile, games, matching, voice, chat, social, push
gateways/app.gateway.ts   # Socket.IO
database/entities + seeds
```
