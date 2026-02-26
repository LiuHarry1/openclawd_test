# 短信推送配置（Twilio）

AI 新闻摘要通过 Twilio 发到你的手机。

## 1. 注册 Twilio

1. 打开 [twilio.com](https://www.twilio.com) 注册账号  
2. 进入 [Console](https://console.twilio.com)  
3. 在 Dashboard 找到 **Account SID** 和 **Auth Token**（Auth Token 可点击显示）

## 2. 获取发信号码

- **Trial 试用账号**：Twilio 会分配一个试用号码，只能给「Verified Caller IDs」里的号码发短信；先到 Phone Numbers → Manage → Verified Caller IDs 添加你的手机号（E.164 格式，如 +8613800138000）  
- **付费账号**：在 Phone Numbers → Buy a number 购买一个支持 SMS 的号码，即可给任意号码发短信  

记下你的 Twilio 号码（例如 +1234567890）。

## 3. 配置 openclaw.json

在 `~/.openclaw/openclaw.json` 的 `env` 里加上（替换成你的真实值）：

```json
"TWILIO_ACCOUNT_SID": "ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
"TWILIO_AUTH_TOKEN": "你的32位Auth_Token",
"TWILIO_FROM": "+1234567890",
"SMS_TO": "+8613800138000"
```

- **SMS_TO**：你的手机号，E.164 格式（中国 +86，去掉第一个 0，如 +8613800138000）  
- **TWILIO_FROM**：你的 Twilio 号码  

## 4. 测试发短信

```bash
export TWILIO_ACCOUNT_SID="你的Account_SID"
export TWILIO_AUTH_TOKEN="你的Auth_Token"
export TWILIO_FROM="+你的Twilio号"
export SMS_TO="+86138xxxxxxxx"
chmod +x /Users/harry/cursor_workspace/openclaw_test/send-sms.sh
echo "OpenClaw 短信测试" | /Users/harry/cursor_workspace/openclaw_test/send-sms.sh
```

收到短信即表示配置正确。之后 Gateway 的 cron 会使用 openclaw.json 里的 env，无需再 export。

## 5. 创建定时任务

Gateway 启动后执行：

```bash
bash /Users/harry/cursor_workspace/openclaw_test/setup-cron-jobs.sh
```

---

**说明**：短信内容会做简短摘要（约 500 字内），适合手机阅读。发往中国号码时，Twilio 试用账号需先验证该号码；付费账号无此限制。
