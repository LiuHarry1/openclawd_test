---
name: ai-news-digest
description: "生成 AI 爆炸新闻摘要（每日/上周/上月 Top 5）。触发词：今日AI新闻、AI新闻摘要、ai-news-digest、今日AI Top5、上周AI新闻、上月AI新闻。用 tavily_search 或 web_search 搜新闻，筛选后直接输出到对话；仅当用户明确说「发邮件」或「发短信」时才调用发送工具。"
---

# AI News Digest（AI 新闻速递）

用户说 **「今日AI新闻」**、**「AI新闻摘要」**、**「ai-news-digest」**、**「今日/上周/上月 AI Top5」** 等时，执行本 Skill。

## 默认行为

1. **只生成、只输出**：把 Top 5 摘要直接写在你的回复里，**不要**主动发邮件或发短信。
2. **仅当用户明确要求**「发到邮箱」「发短信」「发送」时，才调用 himalaya / send-sms 等发送工具。

## 今日摘要（Daily Top 5）

1. 用 `tavily_search` 或 `web_search` 搜索今日 AI 爆炸新闻，例如：
   - `AI breaking news today`
   - `人工智能 最新重磅新闻`、`大模型 AI突破`
2. 去重、按影响力排序，选出 **Top 5**。
3. 用中文写出每条：**标题** + **1～2 句摘要**，编号 1～5。
4. 把上述内容**直接放在你的回复正文里**，不要调用邮件/短信。

## 上周摘要（Weekly Top 5）

用户说「上周AI新闻」「本周AI要闻」时：

1. 搜索过去 7 天的 AI 重大新闻。
2. 选出 Top 5，每条 2～3 句中文摘要。
3. **直接输出到回复**，除非用户要求发送。

## 上月摘要（Monthly Top 5）

用户说「上月AI新闻」「月度AI要闻」时：

1. 搜索过去 30 天的 AI 重大新闻。
2. 选出 Top 5，每条 3～4 句中文摘要，可加一句月度小结。
3. **直接输出到回复**，除非用户要求发送。

## 用户要求「发邮件」时

- 使用 `himalaya template send`，收件人 593953214@qq.com，主题如 `[AI新闻速递] 每日Top5`。
- 正文用简洁 HTML：编号 1～5、标题加粗、中文摘要、可带链接。

## 用户要求「发短信」时

- 把摘要压缩成适合短信的短文（建议 500 字内），然后执行：
  `echo '摘要内容' | /Users/harry/cursor_workspace/openclaw_test/send-sms.sh`
- 需已配置环境变量：TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_FROM, SMS_TO。

## 搜索与排序

- 中英文关键词都搜，时间范围与用户说的「今日/上周/上月」一致。
- 排序优先：行业影响 > 技术突破 > 政策/融资 > 产品发布。
