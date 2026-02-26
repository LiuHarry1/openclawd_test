# OpenClaw 仅 Web UI 的 Docker 部署

只跑 **Gateway**，通过浏览器访问 **Web 控制台**（Control UI），不跑 macOS/移动端等。

---

## 1. 结论：可以只部署 Web UI

- OpenClaw 的 **Web UI 和 Gateway 是一体的**，跑 Gateway 就会在同一端口提供 Web 界面。
- 默认端口：**18789**（HTTP + WebSocket + Control UI）。
- 容器内需加 **`--bind lan`**，才能从宿主机/集群访问（否则只监听 127.0.0.1）。

---

## 2. 用官方镜像直接跑（最快）

**说明**：Docker Hub 上没有 `openclaw/openclaw`，官方镜像在 **GitHub Container Registry (ghcr.io)**。若拉取 ghcr.io 慢，可用 Docker Hub 镜像 `alpine/openclaw:latest`。

```bash
# 使用 GHCR 官方镜像
docker run -d \
  --name openclaw-web \
  -p 18789:18789 \
  -e DASHSCOPE_API_KEY=你的Key \
  -e TAVILY_API_KEY=你的Key \
  ghcr.io/openclaw/openclaw:latest \
  node openclaw.mjs gateway --allow-unconfigured --bind lan
```

```bash
# 或使用 Docker Hub 社区镜像（国内可能更快）
docker run -d --name openclaw-web -p 18789:18789 \
  -e DASHSCOPE_API_KEY=你的Key -e TAVILY_API_KEY=你的Key \
  alpine/openclaw:latest \
  node openclaw.mjs gateway --allow-unconfigured --bind lan
```

浏览器访问：**http://localhost:18789/**（或 http://你的服务器IP:18789）

---

## 3. 用本仓库的 Dockerfile（基于官方镜像）

```bash
cd /Users/harry/cursor_workspace/openclaw_test
docker build -t openclaw-web:local .
docker run -d -p 18789:18789 -e DASHSCOPE_API_KEY=... -e TAVILY_API_KEY=... openclaw-web:local
```

若 `ghcr.io` 拉取失败，可改 Dockerfile 第一行为：`FROM alpine/openclaw:latest`，或从源码构建（见下方「从源码构建」）。

### 从源码构建（不依赖预构建镜像）

```bash
git clone https://github.com/openclaw/openclaw.git
cd openclaw
docker build -t openclaw:local -f Dockerfile .
docker run -d -p 18789:18789 -e DASHSCOPE_API_KEY=... -e TAVILY_API_KEY=... \
  openclaw:local node dist/index.js gateway --allow-unconfigured --bind lan
```

---

## 4. 用 Docker Compose（推荐，方便挂载配置）

1. **准备数据目录**（首次）：

   ```bash
   mkdir -p openclaw-data/.openclaw
   cp openclaw.json openclaw-data/.openclaw/
   cp -r skills openclaw-data/.openclaw/workspace/
   ```

   若用 volume 挂载，需把 **openclaw.json 里的 workspace 改成容器内路径**，例如：

   ```json
   "agent": {
     "model": "dashscope/qwen-max",
     "workspace": "/app/data/.openclaw/workspace"
   }
   ```

2. **启动**：

   ```bash
   export DASHSCOPE_API_KEY=你的
   export TAVILY_API_KEY=你的
   docker-compose up -d
   ```

3. 访问：**http://localhost:18789/**

---

## 5. 微服务/生产注意

| 项目 | 说明 |
|------|------|
| **认证** | 建议设 `gateway.auth.mode: "password"` 或 token，避免 Control UI 裸奔 |
| **HTTPS** | 若对外暴露，前面加 Nginx/Ingress 做 TLS 和反向代理 |
| **持久化** | 用 volume 挂载 `OPENCLAW_HOME`（如 `/app/data`），否则重启丢配置/会话 |
| **资源** | 建议至少 1GB 内存；若开浏览器能力再酌情加大 |

---

## 6. 仅 Web UI 的含义

- **有**：Gateway、Web 控制台、Agent 对话、Cron、技能、插件（如 Tavily）。
- **无**：不包含 macOS 客户端、iOS/Android、桌面 App；只通过浏览器用 Web UI 即可。
