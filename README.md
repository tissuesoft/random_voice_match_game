# GameLink MVP

게임을 고르고 **START** 한 번이면, 같은 조건의 사람과 빠르게 매칭되고 앱 안에서 즉시 **음성 + 실시간 텍스트 채팅**이 연결되는 플랫폼.

> "게임계의 Omegle" — 완전 랜덤이 아니라 **게임 + 플레이 스타일** 기반 매칭.

## 폴더 구조

```
random_voice_match_game/
├── apps/
│   ├── backend/     # NestJS (REST + Socket.IO + LiveKit token)
│   └── frontend/    # Flutter 클라이언트
├── infra/
│   └── docker-compose.yml
├── docs/
│   ├── architecture.md
│   ├── api.md
│   └── future.md
├── scripts/
│   ├── infra-up.sh  # docker compose 없이 인프라 기동
│   └── demo.sh
├── .env.example
└── README.md
```

## 사전 요구

- Node.js 20+
- Docker Desktop (Postgres / Redis / LiveKit)
- Flutter 3.22+ (클라이언트)
- (선택) Google Cloud OAuth 클라이언트 — 없으면 이메일 로그인 + `google/dev-login` 사용

## 빠른 시작

### 1) 환경변수

```bash
cp .env.example .env
cp .env.example apps/backend/.env
```

### 2) 인프라 기동

Docker Desktop을 켠 뒤:

```bash
# compose 플러그인이 있으면
docker compose -f infra/docker-compose.yml up -d

# 없거나 실패하면
bash scripts/infra-up.sh
```

### 3) 백엔드

```bash
cd apps/backend
npm install
npm run start:dev
# → http://localhost:3000/api
```

시드 계정:
| 이메일 | 비밀번호 |
|--------|----------|
| demo1@gamelink.local | password123 |
| demo2@gamelink.local | password123 |

### 4) Flutter

```bash
cd apps/frontend
flutter pub get
flutter run -d chrome \
  --dart-define=API_BASE_URL=http://localhost:3000/api \
  --dart-define=SOCKET_URL=http://localhost:3000 \
  --dart-define=LIVEKIT_WS_URL=ws://localhost:7880
```

모바일 실기기에서는 `localhost` 대신 PC LAN IP를 넣으세요.

### 5) 2인 매칭 데모

1. 브라우저/에뮬 두 개에서 `demo1` / `demo2` 로그인
2. 같은 게임 선택 → 플레이 스타일 일부 겹치게 선택 → START
3. 매칭 완료 → Voice Room 자동 입장
4. Mute / 채팅 / 친구추가 / 신고 / 나가기 확인

또는 한 번에:

```bash
bash scripts/demo.sh   # 인프라 + 백엔드
```

## Auth

| 방식 | 엔드포인트 |
|------|------------|
| 이메일 회원가입 | `POST /api/auth/register` |
| 이메일 로그인 | `POST /api/auth/login` |
| Google OAuth | `GET /api/auth/google` → callback |
| Google 로컬 스텁 | `POST /api/auth/google/dev-login` (non-production) |
| 세션 | JWT Bearer (`Authorization: Bearer <token>`) |

Google 실연동: `.env`에 `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` 설정.

## 테스트

```bash
cd apps/backend
npm test
# matching play-style overlap + chat validate/profanity
```

## 문서

- [아키텍처](docs/architecture.md)
- [REST + Socket API](docs/api.md)
- [향후 기능 (설계만)](docs/future.md)

## MVP 범위 요약

구현됨: Auth(Google+Local) · Profile · Home · Matching · LiveKit Voice · Socket.IO Chat · Friend/Report/Block

비범위: Apple/Discord 로그인 · AI 욕설/매칭 · Premium · 화면공유 · 파티 자동구성 · 친구 DM
