# Future (설계만 — MVP 미구현)

## 오늘 기분 태그

매칭 전에 `mood` 태그(예: 텐션업 / 조용히 / 수다)를 추가해 아이스브레이킹과 soft matching 신호로 사용. `MatchingQueue`에 optional `moodTags` 컬럼으로 확장.

## AI 아이스브레이커

Voice Room 입장 시 게임·티어·태그 기반 추천 첫 멘트 1~2개를 서버가 제안. Chat UI에 "추천 멘트" 칩으로 표시. 외부 LLM 어댑터 인터페이스만 두고 기본은 템플릿 풀.

## 매너 점수

신고/칭찬/완주율로 `User.mannerScore` 집계. 매칭 시 soft filter. Ban과 분리된 신뢰 레이어.

## 원클릭 Discord 초대

매칭 성공 후 Discord OAuth로 임시 음성 채널 초대 링크 발급. MVP는 LiveKit만; `VoiceRoom.externalInviteUrl` 확장 포인트.

## 친구 DM

`dm_threads` / `dm_messages` + Socket namespace `/dm`. MatchRoom 채팅과 분리. 친구 `accepted` 상태에서만 허용.

---

이 문서는 로드맵 스케치이며 현재 스프린트 코드에 구현하지 않는다.
