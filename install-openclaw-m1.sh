#!/bin/bash
# =============================================================================
# OpenClaw M1 原生安装脚本
# 在 M1 上安装原生 Homebrew、Node 22 和 OpenClaw
# 运行: arch -arm64 bash install-openclaw-m1.sh
# =============================================================================

set -e

if [ "$(id -u)" -eq 0 ]; then
    echo "❌ 请不要用 sudo 运行此脚本！"
    echo "   直接运行: arch -arm64 bash install-openclaw-m1.sh"
    exit 1
fi

echo "🦞 OpenClaw M1 原生安装脚本"
echo "================================"
echo ""

# Step 0: 清理未完成的 Homebrew 安装
if [ -d /opt/homebrew ] && [ ! -f /opt/homebrew/bin/brew ]; then
    echo "🧹 检测到未完成的 Homebrew 安装，正在清理..."
    echo "   （需要输入 Mac 密码以删除 /opt/homebrew）"
    sudo rm -rf /opt/homebrew
    echo "  ✅ 清理完成"
    echo ""
fi

# Step 1: 安装 M1 原生 Homebrew
if [ ! -f /opt/homebrew/bin/brew ]; then
    echo "📦 [1/5] 安装 M1 原生 Homebrew 到 /opt/homebrew..."
    echo "  （按提示输入 Mac 登录密码，按回车确认）"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo ""
fi

# 加载 Homebrew 环境
if [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
    if ! grep -q '/opt/homebrew/bin/brew shellenv' ~/.zshrc; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc
    fi
    echo "  ✅ Homebrew: $(brew --prefix)"
else
    echo "❌ Homebrew 安装失败，请检查网络或手动安装"
    exit 1
fi
echo ""

# Step 2: 确认 arm64 环境
echo "🔍 [2/5] 确认 arm64 环境..."
ARCH=$(arch)
if [ "$ARCH" != "arm64" ]; then
    echo "  ⚠️  当前: $ARCH，需要 arm64"
    echo "  请用 arch -arm64 运行: arch -arm64 bash install-openclaw-m1.sh"
    exit 1
fi
echo "  ✅ 架构: $ARCH"
echo ""

# Step 3: 安装 Node 22
echo "📦 [3/5] 安装 Node.js 22..."
brew install node@22
export PATH="/opt/homebrew/opt/node@22/bin:$PATH"
if ! grep -q '/opt/homebrew/opt/node@22/bin' ~/.zshrc; then
    echo 'export PATH="/opt/homebrew/opt/node@22/bin:$PATH"' >> ~/.zshrc
fi
echo "  ✅ Node $(node --version)"
echo ""

# Step 4: 确认 Node 为 arm64
echo "🔍 [4/5] 确认 Node 为 arm64..."
NODE_ARCH=$(node -p "process.arch")
if [ "$NODE_ARCH" != "arm64" ]; then
    echo "  ⚠️  Node: $NODE_ARCH，需要 arm64"
    exit 1
fi
echo "  ✅ Node 架构: $NODE_ARCH"
echo ""

# Step 5: 删除旧的 openclaw（如有）并安装
echo "📦 [5/5] 安装 OpenClaw（使用 --ignore-scripts 避免 @discordjs/opus 编译失败，AI 新闻功能不受影响）..."
rm -f /usr/local/bin/openclaw 2>/dev/null
npm install -g openclaw@latest --ignore-scripts
echo ""
echo "  ✅ OpenClaw 安装完成"
echo ""

# 完成
echo "================================"
echo "🎉 安装完成！"
echo ""
echo "执行以下命令使环境生效："
echo "  eval \"\$(/opt/homebrew/bin/brew shellenv)\""
echo "  export PATH=\"/opt/homebrew/opt/node@22/bin:\$PATH\""
echo "  source ~/.zshrc"
echo ""
echo "验证："
echo "  openclaw --version"
echo ""
echo "下一步：openclaw onboard --install-daemon"
echo "================================"
