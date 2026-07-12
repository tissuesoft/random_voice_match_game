# E2E Demo Scenario

## 준비

1. Docker Desktop 실행
2. `bash scripts/infra-up.sh`
3. `cd apps/backend && npm run start:dev`
4. Flutter 클라이언트 2개 (Chrome 창 2개 또는 에뮬 2대)

## 시나리오 A — 자체 로그인 매칭

| Step | Actor | Action | Expected |
|------|-------|--------|----------|
| 1 | Both | `demo1` / `demo2` 로그인 | JWT 저장, Home |
| 2 | demo1 | 프로필 미완이면 닉네임/나이 저장 | profileCompleted |
| 3 | Both | 같은 게임(예: 발로란트) 선택 | 카드 하이라이트 |
| 4 | Both | START → play styles에 `korean`+`casual` 포함 | Matching 화면 |
| 5 | — | 대기 | `queued` → `searching` → `matched` |
| 6 | Both | Voice Room 자동 입장 | 참가자 2명, LiveKit 연결 시도 |
| 7 | demo1 | 채팅 "ㄱㄱ" | demo2에게 `chat:message` |
| 8 | demo1 | Mute 토글 | 로컬 muted |
| 9 | demo1 | 친구추가 → demo2 | pending/accepted |
| 10 | demo2 | 신고 | reports row |
| 11 | Either | 나가기 | room ended, chat closed |

## 시나리오 B — Google 스텁

```bash
curl -s -X POST http://localhost:3000/api/auth/google/dev-login \
  -H 'Content-Type: application/json' \
  -d '{"email":"g1@gmail.com","nickname":"구글유저1"}'
```

토큰을 Flutter에 넣거나 Auth 화면의 Google 데모 버튼 사용.

## 시나리오 C — API만으로 매칭 스모크

```bash
TOKEN1=$(curl -s -X POST http://localhost:3000/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo1@gamelink.local","password":"password123"}' | jq -r .accessToken)
TOKEN2=$(curl -s -X POST http://localhost:3000/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo2@gamelink.local","password":"password123"}' | jq -r .accessToken)
GAME=$(curl -s http://localhost:3000/api/games -H "Authorization: Bearer $TOKEN1" | jq -r '.[0].id')

curl -s -X POST http://localhost:3000/api/matching/start \
  -H "Authorization: Bearer $TOKEN1" -H 'Content-Type: application/json' \
  -d "{\"gameId\":\"$GAME\",\"playStyles\":[\"casual\",\"korean\"]}"

curl -s -X POST http://localhost:3000/api/matching/start \
  -H "Authorization: Bearer $TOKEN2" -H 'Content-Type: application/json' \
  -d "{\"gameId\":\"$GAME\",\"playStyles\":[\"casual\",\"mic_ok\"]}"
```

둘 다 `matched` + `matchRoomId` 가 오면 성공.
