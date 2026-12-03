#!/bin/bash
set -e

URL="$1"
[ -z "$URL" ] && { echo "❌ Usage: $0 <url>"; exit 1; }

FILENAME=$(basename "${URL%%\?*}")
echo "⬇️  Downloading: $FILENAME"
curl -L --fail -sS -o "$FILENAME" "$URL"

echo "⬆️  Uploading to GoFile..."
TOKEN=$(curl -s -X POST https://api.gofile.io/accounts | jq -r '.data.token')
[ -z "$TOKEN" ] || [ "$TOKEN" = "null" ] && { echo "❌ Failed to get GoFile token"; exit 1; }

SERVER=$(curl -s "https://api.gofile.io/servers?token=$TOKEN" | jq -r '.data.servers[0].name')
[ -z "$SERVER" ] || [ "$SERVER" = "null" ] && SERVER="store1"

RESPONSE=$(curl -s -X POST -F "file=@$FILENAME" -F "token=$TOKEN" \
  "https://${SERVER}.gofile.io/uploadFile")

if echo "$RESPONSE" | grep -q '"status":"ok"'; then
  LINK=$(echo "$RESPONSE" | jq -r '.data.downloadPage')
  echo "$LINK" > download_url.txt
  echo "✅ Done: $LINK"
else
  echo "❌ Upload failed"
  echo "$RESPONSE"
  exit 1
fi
