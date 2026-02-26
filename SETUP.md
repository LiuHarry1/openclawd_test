# OpenClaw AI 新闻速递 - 完整配置指南

自动抓取每日/每周/每月 AI 爆炸新闻，发送到 593953214@qq.com。

## 目录

1. [安装 Node.js 22+](#1-安装-nodejs-22)
2. [安装 OpenClaw](#2-安装-openclaw)
3. [获取 Brave Search API Key](#3-获取-brave-search-api-key)
4. [配置 OpenClaw](#4-配置-openclaw)
5. [安装并配置 Himalaya 邮件客户端](#5-安装并配置-himalaya-邮件客户端)
6. [安装 AI News Digest Skill](#6-安装-ai-news-digest-skill)
7. [启动 Gateway 并创建 Cron Jobs](#7-启动-gateway-并创建-cron-jobs)
8. [验证与测试](#8-验证与测试)

---

## 1. 安装 Node.js 22+

OpenClaw 要求 Node.js >= 22。

```bash
# 使用 nvm 安装（推荐）
nvm install 22
nvm use 22
node --version  # 确认 v22.x.x

# 或使用 brew
brew install node@22
```

## 2. 安装 OpenClaw

```bash
npm install -g openclaw@latest

# 验证安装
openclaw --version
```

## 3. 获取 Brave Search API Key

OpenClaw 使用 Brave Search 进行网页搜索（也可用 Perplexity）。

1. 访问 https://brave.com/search/api/
2. 注册账号
3. 选择 **Data for Search** 计划（有免费额度）
4. 生成 API Key
5. 记下 API Key，下一步要用

**替代方案：使用 Perplexity**

如果偏好 Perplexity，访问 https://docs.perplexity.ai/ 获取 API Key，
然后修改 `openclaw.json` 中的 `tools.web.search` 配置。

## 4. 配置 OpenClaw

```bash
# 运行 onboarding 向导（推荐，会引导你完成所有配置）
openclaw onboard --install-daemon

# 或者手动配置：
mkdir -p ~/.openclaw
cp openclaw.json ~/.openclaw/openclaw.json
```

然后编辑 `~/.openclaw/openclaw.json`，替换以下值：

```json5
{
  "agent": {
    "model": "anthropic/claude-opus-4-6"  // 或你偏好的模型
  },
  "tools": {
    "web": {
      "search": {
        "provider": "brave",
        "apiKey": "你的_BRAVE_API_KEY",  // ← 替换这里
        "maxResults": 10,
        "timeoutSeconds": 30
      }
    }
  },
  "cron": {
    "enabled": true
  }
}
```

你还需要配置 AI 模型的认证（Anthropic API Key 或 OAuth）：

```bash
# 设置 Anthropic API Key
export ANTHROPIC_API_KEY="your-anthropic-api-key"

# 或在 openclaw.json 中配置
```

## 5. 安装并配置 Himalaya 邮件客户端

Himalaya 是 OpenClaw 用来发送邮件的 CLI 工具。

```bash
# macOS 安装
brew install himalaya

# 验证
himalaya --version
```

### 获取 QQ 邮箱授权码

⚠️ QQ 邮箱不能用登录密码发送邮件，必须用**授权码**。

1. 登录 [QQ邮箱](https://mail.qq.com)
2. 进入 **设置** → **账户**
3. 找到 **POP3/IMAP/SMTP/Exchange/CardDAV/CalDAV服务**
4. 开启 **IMAP/SMTP服务**
5. 按提示完成短信验证
6. 获得一个 **16位授权码**（类似 `abcdefghijklmnop`）

### 配置 Himalaya

```bash
mkdir -p ~/.config/himalaya
cp himalaya-config.toml ~/.config/himalaya/config.toml
```

编辑 `~/.config/himalaya/config.toml`，将 `YOUR_QQ_AUTHORIZATION_CODE` 替换为你的授权码：

```toml
[accounts.qq]
email = "593953214@qq.com"
display-name = "AI News Digest"
default = true

backend.type = "imap"
backend.host = "imap.qq.com"
backend.port = 993
backend.encryption.type = "tls"
backend.login = "593953214@qq.com"
backend.auth.type = "password"
backend.auth.raw = "你的16位授权码"      # ← 替换这里

message.send.backend.type = "smtp"
message.send.backend.host = "smtp.qq.com"
message.send.backend.port = 465
message.send.backend.encryption.type = "tls"
message.send.backend.login = "593953214@qq.com"
message.send.backend.auth.type = "password"
message.send.backend.auth.raw = "你的16位授权码"  # ← 替换这里
```

### 测试邮件发送

```bash
cat << 'MAIL' | himalaya template send
From: 593953214@qq.com
To: 593953214@qq.com
Subject: OpenClaw 邮件测试

这是一封测试邮件，确认 himalaya 配置正确。
MAIL
```

如果收到邮件，说明配置成功。

## 6. 安装 AI News Digest Skill

将 skill 复制到 OpenClaw workspace：

```bash
mkdir -p ~/.openclaw/workspace/skills
cp -r skills/ai-news-digest ~/.openclaw/workspace/skills/
```

## 7. 启动 Gateway 并创建 Cron Jobs

### 启动 Gateway

```bash
# 启动 Gateway（后台运行）
openclaw gateway --port 18789 --verbose
```

### 创建定时任务

```bash
# 运行 cron job 创建脚本
bash setup-cron-jobs.sh
```

这会创建 3 个定时任务：

| 任务 | 时间 | 内容 | 邮箱 |
|------|------|------|------|
| 每日 | 每天 08:00 CST | Top 10 AI 爆炸新闻 | 593953214@qq.com |
| 每周 | 每周一 09:00 CST | Top 5 上周 AI 爆炸新闻 | 593953214@qq.com |
| 每月 | 每月1日 10:00 CST | Top 5 上月 AI 爆炸新闻 | 593953214@qq.com |

## 8. 验证与测试

### 查看所有 Cron Jobs

```bash
openclaw cron list
```

### 手动触发测试

```bash
# 手动运行某个 job（替换 <job-id> 为实际 ID）
openclaw cron run <job-id>
```

### 查看运行历史

```bash
openclaw cron runs --id <job-id> --limit 10
```

### 检查系统状态

```bash
openclaw doctor
```

---

## 故障排除

### 邮件发不出去

1. 确认授权码正确：`himalaya envelope list`（能列出邮件说明 IMAP 连通）
2. 确认 SMTP 端口 465 没被防火墙阻止
3. 尝试使用 587 端口 + STARTTLS：修改 config 中的 `port = 587` 和 `encryption.type = "start-tls"`

### Cron Job 不运行

1. 确认 Gateway 在运行：`openclaw doctor`
2. 确认 cron 已启用：检查 `openclaw.json` 中 `cron.enabled: true`
3. 确认时区正确：job 使用 `Asia/Shanghai`

### Web Search 失败

1. 确认 Brave API Key 正确
2. 检查 API 配额是否用完
3. 可切换到 Perplexity 作为备选
