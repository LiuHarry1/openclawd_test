#!/bin/bash
# =============================================================================
# 通过 Twilio 发送短信
# 用法: echo "内容" | ./send-sms.sh  或  ./send-sms.sh "内容"
# 需设置环境变量: TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_FROM, SMS_TO
# =============================================================================

set -e

# 从参数或 stdin 读取内容
if [ -n "$1" ]; then
  BODY="$*"
else
  BODY=$(cat)
fi

[ -z "$BODY" ] && { echo "Usage: echo 'text' | $0  OR  $0 'text'"; exit 1; }
[ -z "$TWILIO_ACCOUNT_SID" ] || [ -z "$TWILIO_AUTH_TOKEN" ] || [ -z "$TWILIO_FROM" ] || [ -z "$SMS_TO" ] && {
  echo "Error: Set TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_FROM, SMS_TO"
  exit 1
}

# SMS 单条建议不超过 1600 字符（Twilio 会自动分段）
# 超长时只发前 1500 字 + ...
if [ ${#BODY} -gt 1500 ]; then
  BODY="${BODY:0:1500}..."
fi

RESP=$(curl -s -w "\n%{http_code}" -X POST \
  "https://api.twilio.com/2010-04-01/Accounts/${TWILIO_ACCOUNT_SID}/Messages.json" \
  -u "${TWILIO_ACCOUNT_SID}:${TWILIO_AUTH_TOKEN}" \
  --data-urlencode "From=${TWILIO_FROM}" \
  --data-urlencode "To=${SMS_TO}" \
  --data-urlencode "Body=${BODY}")

HTTP_CODE=$(echo "$RESP" | tail -n1)
if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
  echo "SMS sent successfully."
else
  echo "SMS failed (HTTP $HTTP_CODE)." >&2
  echo "$RESP" | head -n -1 >&2
  exit 1
fi
