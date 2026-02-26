#!/bin/bash
# =============================================================================
# OpenClaw AI 新闻速递 - 定时任务（短信版）
# =============================================================================
# 创建 3 个定时任务，结果通过 Twilio 发短信到手机：
#   1. 每日 08:00  - Top 5 AI 爆炸新闻 → 短信
#   2. 每周一 09:00 - Top 5 上周 AI 爆炸新闻 → 短信
#   3. 每月1日 10:00 - Top 5 上月 AI 爆炸新闻 → 短信
#
# 前置：
#   - Gateway 已启动
#   - 在 openclaw.json 的 env 中配置：TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_FROM, SMS_TO
#   - send-sms.sh 已 chmod +x，路径正确
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SEND_SMS="$SCRIPT_DIR/send-sms.sh"

echo "🦞 设置 OpenClaw AI 新闻速递定时任务（短信推送）..."
echo ""

# --- Daily: Top 5 → SMS ---
echo "📰 [1/3] 创建每日任务（每天 08:00 CST）..."
openclaw cron add \
  --name "AI每日爆炸新闻Top5-短信" \
  --cron "0 8 * * *" \
  --tz "Asia/Shanghai" \
  --session isolated \
  --message "今天是 $(date +%Y-%m-%d)。请执行：

1. 使用 tavily_search 或 web_search 搜索今天的 AI 爆炸新闻，关键词：'AI breaking news today'、'人工智能 最新重磅新闻'、'大模型 AI突破'

2. 筛选最具影响力的 Top 5 条新闻

3. 用中文写一则适合短信的简短摘要：每条一行「标题 + 一句话要点」，总长度控制在 500 字以内，便于手机阅读

4. 把这段摘要通过短信发送：执行以下命令（将「下面的摘要内容」替换为你写好的摘要文字）：
   echo '下面的摘要内容' | $SEND_SMS

注意：TWILIO_ACCOUNT_SID、TWILIO_AUTH_TOKEN、TWILIO_FROM、SMS_TO 需已在 openclaw 的 env 中配置。" \
  --model "dashscope/qwen-max"

echo "  ✅ Daily cron job created."
echo ""

# --- Weekly: Top 5 → SMS ---
echo "📰 [2/3] 创建每周任务（每周一 09:00 CST）..."
openclaw cron add \
  --name "AI每周爆炸新闻Top5-短信" \
  --cron "0 9 * * 1" \
  --tz "Asia/Shanghai" \
  --session isolated \
  --message "今天是周一。请执行：

1. 使用 tavily_search 或 web_search 搜索过去一周（7天）的 AI 重大新闻

2. 筛选上周最具影响力的 Top 5 条新闻

3. 用中文写一则适合短信的简短摘要：每条一行「标题 + 一句话要点」，总长度 500 字以内

4. 发送短信： echo '你写好的摘要' | $SEND_SMS" \
  --model "dashscope/qwen-max"

echo "  ✅ Weekly cron job created."
echo ""

# --- Monthly: Top 5 → SMS ---
echo "📰 [3/3] 创建每月任务（每月1日 10:00 CST）..."
openclaw cron add \
  --name "AI每月爆炸新闻Top5-短信" \
  --cron "0 10 1 * *" \
  --tz "Asia/Shanghai" \
  --session isolated \
  --message "今天是每月1号。请执行：

1. 使用 tavily_search 或 web_search 搜索过去一个月（30天）的 AI 重大新闻

2. 筛选上月最具影响力的 Top 5 条新闻

3. 用中文写一则适合短信的简短摘要：每条一行「标题 + 一句话要点」，总长度 500 字以内

4. 发送短信： echo '你写好的摘要' | $SEND_SMS" \
  --model "dashscope/qwen-max"

echo "  ✅ Monthly cron job created."
echo ""

echo "🔍 Listing all cron jobs..."
openclaw cron list

echo ""
echo "🎉 3 个定时任务已创建（结果发短信）"
echo ""
echo "Schedule summary:"
echo "  📅 Daily   @ 08:00 CST  → Top 5 每日AI爆炸新闻 → 短信"
echo "  📅 Weekly  @ 09:00 CST  → Top 5 上周AI爆炸新闻 → 短信"
echo "  📅 Monthly @ 10:00 CST  → Top 5 上月AI爆炸新闻 → 短信"
echo ""
echo "请确保在 openclaw.json 的 env 中配置：TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_FROM, SMS_TO"
echo "手动测试发短信: echo '测试' | $SEND_SMS"
echo ""
