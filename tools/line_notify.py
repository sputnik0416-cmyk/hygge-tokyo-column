"""HYGGE TOKYO 公式LINEから山本さんへ通知を送る。

使い方: python3 -I tools/line_notify.py <本文のテキストファイル>
- 送り先は環境変数 LINE_NOTIFY_TO（このリポジトリには書かない）
- 鍵（チャネルアクセストークン）は作業環境のネットワーク設定が自動で付けるため、ここには書かない
- 1通 5000 文字まで。超える分は切り詰める
"""
import json
import os
import sys
import urllib.request

def main() -> int:
    to = os.environ.get("LINE_NOTIFY_TO", "")
    if not to.startswith("U"):
        print("LINE_NOTIFY_TO が設定されていません", file=sys.stderr)
        return 1
    with open(sys.argv[1], encoding="utf-8") as f:
        text = f.read().strip()[:5000]
    body = json.dumps({"to": to, "messages": [{"type": "text", "text": text}]}, ensure_ascii=False).encode()
    req = urllib.request.Request(
        "https://api.line.me/v2/bot/message/push",
        data=body,
        headers={"Content-Type": "application/json", "Authorization": "Bearer placeholder"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=20) as res:
        print("HTTP", res.status)
    return 0

if __name__ == "__main__":
    sys.exit(main())
