# OpenClaw Gateway + Web UI（仅 Web 界面，适合微服务部署）
# 官方镜像在 GitHub Container Registry，Docker Hub 无 openclaw/openclaw
# 可选: ghcr.io/openclaw/openclaw:latest 或 Docker Hub 镜像 alpine/openclaw:latest
FROM ghcr.io/openclaw/openclaw:latest

# 可选：指定 OpenClaw 数据/配置目录（挂载 volume 时使用）
ENV OPENCLAW_HOME=/app/data

# 默认只监听 loopback；在 docker run 或 compose 中覆盖为 --bind lan 以便从外部访问 Web UI
# 端口 18789 = Gateway HTTP + WebSocket + Control UI
EXPOSE 18789

# 使用 lan 绑定，使容器内监听 0.0.0.0，便于微服务/集群访问 Web UI
CMD ["node", "openclaw.mjs", "gateway", "--allow-unconfigured", "--bind", "lan"]
