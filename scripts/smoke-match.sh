#!/usr/bin/env bash
# API smoke: login two demos and start matching
set -euo pipefail
API="${API:-http://localhost:3000/api}"

TOKEN1=$(curl -sf -X POST "$API/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo1@gamelink.local","password":"password123"}' | python3 -c 'import sys,json; print(json.load(sys.stdin)["accessToken"])')
TOKEN2=$(curl -sf -X POST "$API/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo2@gamelink.local","password":"password123"}' | python3 -c 'import sys,json; print(json.load(sys.stdin)["accessToken"])')

GAME=$(curl -sf "$API/games" -H "Authorization: Bearer $TOKEN1" | python3 -c 'import sys,json; print(json.load(sys.stdin)[0]["id"])')
echo "gameId=$GAME"

echo "Starting match for demo1..."
curl -sf -X POST "$API/matching/start" \
  -H "Authorization: Bearer $TOKEN1" -H 'Content-Type: application/json' \
  -d "{\"gameId\":\"$GAME\",\"playStyles\":[\"casual\",\"korean\"]}"
echo

echo "Starting match for demo2..."
RESULT=$(curl -sf -X POST "$API/matching/start" \
  -H "Authorization: Bearer $TOKEN2" -H 'Content-Type: application/json' \
  -d "{\"gameId\":\"$GAME\",\"playStyles\":[\"casual\",\"mic_ok\"]}")
echo "$RESULT"

sleep 2
echo "Status demo1:"
curl -sf "$API/matching/status" -H "Authorization: Bearer $TOKEN1"
echo
echo "Status demo2:"
curl -sf "$API/matching/status" -H "Authorization: Bearer $TOKEN2"
echo
