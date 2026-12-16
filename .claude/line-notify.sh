#!/usr/bin/env bash
# Hygge Tokyo 公式LINE（@790bjkep）からオーナーの個人LINEへプッシュ通知を送る。
# 使い方: .claude/line-notify.sh "メッセージ本文"
# 必要なもの:
#   - 環境の network secret（api.line.me 用チャネルアクセストークン）: プロキシが自動で付与
#   - 環境変数 LINE_NOTIFY_TO: 送信先（オーナー個人）の LINE ユーザーID（U から始まる33文字）
set -euo pipefail

msg="${1:-}"
if [ -z "$msg" ]; then
  echo "usage: $0 \"message\"" >&2
  exit 2
fi
if [ -z "${LINE_NOTIFY_TO:-}" ]; then
  echo "LINE_NOTIFY_TO が未設定のため通知を送れません" >&2
  exit 1
fi

body=$(python3 -c 'import json,sys; print(json.dumps({"to": sys.argv[1], "messages": [{"type": "text", "text": sys.argv[2][:5000]}]}))' "$LINE_NOTIFY_TO" "$msg")

# トークンはプロキシが差し替えるので、ここではダミー値を送る
curl -sS --fail-with-body -X POST https://api.line.me/v2/bot/message/push \
  -H "Authorization: Bearer proxy-injected" \
  -H "Content-Type: application/json" \
  -d "$body"
echo
