# GameLink Flutter Client (MVP)

게임을 선택하고 **START** 한 번으로 ~10초 내 매칭 → LiveKit 음성 + Socket.IO 실시간 채팅.

## 요구 사항

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x+
- GameLink 백엔드 실행 중 (`apps/backend`, 기본 `http://localhost:3000`)

## 설치

```bash
cd apps/frontend
flutter pub get
```

## 실행 (Chrome / Web)

```bash
flutter run -d chrome \
  --dart-define=API_BASE_URL=http://localhost:3000/api \
  --dart-define=SOCKET_URL=http://localhost:3000 \
  --dart-define=LIVEKIT_WS_URL=ws://localhost:7880
```

## 실행 (모바일 / 에뮬레이터)

에뮬레이터에서 백엔드에 접근하려면 `localhost` 대신 호스트 IP를 사용하세요.

```bash
flutter run \
  --dart-define=API_BASE_URL=http://<HOST_IP>:3000/api \
  --dart-define=SOCKET_URL=http://<HOST_IP>:3000 \
  --dart-define=LIVEKIT_WS_URL=ws://<HOST_IP>:7880
```

## 환경 변수 (`--dart-define`)

| 변수 | 기본값 | 설명 |
|------|--------|------|
| `API_BASE_URL` | `http://localhost:3000/api` | REST API 베이스 |
| `SOCKET_URL` | `http://localhost:3000` | Socket.IO 서버 |
| `LIVEKIT_WS_URL` | `ws://localhost:7880` | LiveKit WebSocket (폴백) |

## 데모 계정

| 이메일 | 비밀번호 |
|--------|----------|
| `demo1@gamelink.local` | `password123` |
| `demo2@gamelink.local` | `password123` |

두 계정으로 각각 로그인한 뒤 같은 게임 + START → 매칭 테스트.

## 인증

- **이메일** 회원가입 / 로그인 — JWT는 `shared_preferences`에 저장
- **Google (데모)** — `POST /api/auth/google/dev-login` (로컬 전용)
- **Google OAuth** — `API_BASE_URL/auth/google` 리다이렉트, 콜백 URL의 `?token=` 자동 처리

## 앱 플로우

1. **AuthScreen** — 로그인 / 회원가입 / Google
2. **ProfileSetupScreen** — `profileCompleted=false` 일 때 필수
3. **HomeScreen** — 게임 그리드 + START
4. **PlayStyleSheet** → **MatchingScreen** — 태그 선택 후 `match:status` 수신
5. **VoiceRoomScreen** — LiveKit 음성(실패 시 graceful stub) + Socket.IO 채팅

## 프로젝트 구조

```
lib/
  main.dart, app.dart
  config/env.dart
  theme/app_theme.dart
  models/
  services/   api_client, auth, socket, matching, voice
  providers/  auth, match, chat
  screens/    auth, profile, home, matching, voice_room
  widgets/    game_card, chat_panel, play_style_*
```

## LiveKit 없이 테스트

LiveKit 서버가 없어도 **채팅·매칭·UI**는 동작합니다. 음성 패널에 연결 실패 안내가 표시되며, 뮤트/스피커 토글은 로컬 상태로 유지됩니다.

## 빌드 (Web)

```bash
flutter build web \
  --dart-define=API_BASE_URL=https://api.example.com/api \
  --dart-define=SOCKET_URL=https://api.example.com \
  --dart-define=LIVEKIT_WS_URL=wss://livekit.example.com
```

출력: `build/web/`
