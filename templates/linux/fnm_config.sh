# ================================
# fnm (Fast Node Manager) 配置
# 适用于：Linux (Bash/Zsh)
# 位置：~/.bashrc 或 ~/.zshrc
# ================================

# fnm 环境初始化（自动检测 .node-version）
if command -v fnm &> /dev/null; then
    eval "$(fnm env --use-on-cd)"
fi

# 自动安装缺失的 Node 版本
export FNM_AUTO_INSTALL=true

# 使用国内镜像加速（可选）
export FNM_NODE_DIST_MIRROR=https://npmmirror.com/mirrors/node

# ================================
# 自定义函数
# ================================

# 快速切换 Node 版本（自动安装）
sn() {
    if [ -z "$1" ]; then
        echo "📦 已安装的 Node 版本："
        fnm list
        echo ""
        echo "✨ 当前使用版本："
        echo "Node: $(node -v)"
        echo "npm: v$(npm -v)"
        return
    fi

    echo "🔄 正在切换到 Node $1..."
    fnm use "$1" 2>/dev/null

    if [ $? -ne 0 ]; then
        echo "❌ 版本不存在，正在安装..."
        fnm install "$1"
        fnm use "$1"
    fi

    echo "✅ 已切换到："
    echo "Node: $(node -v)"
    echo "npm: v$(npm -v)"
}

# ================================
# 启动提示
# ================================
echo "✅ fnm 配置已加载"
echo "📦 Node: $(node -v)"
