# GameLink — 부트스트랩 완료

## 폴더 구조

```
apps/backend   NestJS
apps/frontend  Flutter
infra/         docker-compose
docs/          architecture, api, future, e2e-demo
scripts/       infra-up, demo, smoke-match
```

## MVP 체크리스트

- [x] 모노레포 구조
- [x] docker-compose + infra-up.sh (Postgres / Redis / LiveKit)
- [x] DB 엔티티 12종 + 시드 (게임 9종, demo1/demo2)
- [x] Auth: Google OAuth + 이메일/비밀번호 + JWT
- [x] Profile / Games / Favorites / Recent
- [x] Matching Queue (Redis + DB) + Socket `match:status`
- [x] LiveKit Voice token
- [x] Socket.IO Text Chat
- [x] Friend / Report / Block
- [x] Flutter 핵심 플로우 UI
- [x] 단위 테스트 (matching + chat) — 10 passed
- [x] README / architecture / api / future / e2e-demo
- [x] .env.example

## 다음 로컬 스텝

1. Docker Desktop 실행
2. `bash scripts/infra-up.sh`
3. `cd apps/backend && npm run start:dev`
4. Flutter 클라이언트로 2계정 매칭 데모
