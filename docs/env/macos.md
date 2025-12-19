# macOS 环境配置合集

## 📌 适用场景

本页面汇总了 macOS 系统下常用的开发环境配置，包括：

- **Zsh 配置**：代理设置、环境变量、命令别名
- **Homebrew 集成**：包管理器配置、镜像源优化
- **Clash 代理配置**：ClashX Pro 配置、增强模式
- **fnm Node 管理**：多版本管理、自动切换

---

## 🎯 核心配置清单

| 配置项 | 功能说明 | 模板文件 | 详细文档 |
|--------|---------|---------|---------|
| Zsh Profile | 代理环境变量、fnm 集成、Homebrew 优化 | [见下方代码块](#zsh-配置) | [查看详情](#zsh-配置) |
| Clash 配置 | ClashX Pro 规则分流 | [clash_config.yaml](../../templates/macos/clash_config.yaml) | [查看详情](#clash-代理配置) |
| fnm 配置 | Node 版本自动切换 | [zshrc_fnm.zsh](../../templates/macos/zshrc_fnm.zsh) | [查看详情](../tool/fnm.md) |

---

## 1️⃣ Zsh 配置

### 适用场景

- macOS 默认 Shell（Catalina 及以后版本）
- 通过 Clash 代理访问 npm、GitHub、Homebrew
- 自动加载 fnm Node 版本管理

### 配置内容

```bash
# ================================
# Zsh Profile 配置
# 位置：~/.zshrc
# ================================

# 1. 代理配置
export HTTP_PROXY="http://127.0.0.1:7890"
export HTTPS_PROXY="http://127.0.0.1:7890"
export NO_PROXY="localhost,127.0.0.1,.local"

# 2. Homebrew 配置
# Homebrew 路径（Apple Silicon）
if [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
# Homebrew 路径（Intel）
elif [ -f /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# Homebrew 镜像源（可选，加速下载）
export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git"
export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/homebrew-core.git"
export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles"

# 3. fnm Node 版本管理
if command -v fnm &> /dev/null; then
    eval "$(fnm env --use-on-cd)"
fi

# 4. Git 代理（可选）
git config --global http.proxy $HTTP_PROXY
git config --global https.proxy $HTTPS_PROXY

# 5. 自定义别名
alias ll='ls -alh'
alias la='ls -A'
alias gst='git status'
alias gco='git checkout'
alias brewup='brew update && brew upgrade && brew cleanup'

# 6. Claude CLI 环境变量（如已安装）
export CLAUDE_API_KEY="your-api-key-here"
export CLAUDE_MODEL="claude-sonnet-4-5-20250929"

# 7. 环境变量优化
# 增加文件描述符限制
ulimit -n 10240

# 8. Oh My Zsh 集成（如已安装）
# export ZSH="$HOME/.oh-my-zsh"
# ZSH_THEME="robbyrussell"
# plugins=(git z macos)
# source $ZSH/oh-my-zsh.sh

# 9. 启动提示
echo "✅ Zsh 配置已加载"
echo "🌐 HTTP 代理: $HTTP_PROXY"
echo "🍺 Homebrew: $(brew --version | head -n 1)"
```

### 使用步骤

#### 步骤 1：编辑 Zsh 配置文件

```bash
# 使用默认编辑器
nano ~/.zshrc

# 或使用 VS Code
code ~/.zshrc
```

#### 步骤 2：粘贴配置并保存

将上述配置添加到文件末尾，修改以下参数：

- `HTTP_PROXY` 端口：根据 Clash 配置修改（默认 7890）
- `CLAUDE_API_KEY`：替换为实际 API Key
- Homebrew 镜像源：根据网络情况选择启用

保存文件（Ctrl+O，回车，Ctrl+X 退出）

#### 步骤 3：重新加载配置

```bash
source ~/.zshrc
```

### 验证配置

```bash
# 检查代理环境变量
echo $HTTP_PROXY
# 输出：http://127.0.0.1:7890

# 测试代理连通性
curl -I https://www.google.com

# 检查 Homebrew
brew --version

# 检查 fnm
fnm --version
```

---

## 2️⃣ Clash 代理配置

### 适用场景

- 使用 ClashX Pro 进行透明代理
- 规则分流（国内外流量自动选择）
- 增强模式（TUN 虚拟网卡）

### 配置内容

```yaml
# ================================
# ClashX Pro 配置
# 位置：~/.config/clash/config.yaml
# ================================

# 混合端口（HTTP + SOCKS5）
mixed-port: 7890

# 允许局域网连接
allow-lan: true

# 绑定地址
bind-address: "*"

# 运行模式
mode: Rule

# 日志级别
log-level: info

# 外部控制器
external-controller: 127.0.0.1:9090
secret: ""

# DNS 配置
dns:
  enable: true
  listen: 0.0.0.0:53
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  nameserver:
    - 223.5.5.5       # 阿里 DNS
    - 119.29.29.29    # 腾讯 DNS
  fallback:
    - https://1.1.1.1/dns-query
    - https://8.8.8.8/dns-query

# 代理节点（替换为实际节点）
proxies:
  - name: "节点1"
    type: ss
    server: server.example.com
    port: 8388
    cipher: aes-256-gcm
    password: "your-password"

# 代理组
proxy-groups:
  - name: "PROXY"
    type: select
    proxies:
      - 节点1
      - DIRECT

# 规则
rules:
  # 局域网直连
  - DOMAIN-SUFFIX,local,DIRECT
  - IP-CIDR,127.0.0.0/8,DIRECT
  - IP-CIDR,192.168.0.0/16,DIRECT

  # Apple 服务优化
  - DOMAIN-SUFFIX,apple.com,DIRECT
  - DOMAIN-SUFFIX,icloud.com,DIRECT
  - DOMAIN-SUFFIX,apple-cloudkit.com,DIRECT

  # 国外服务走代理
  - DOMAIN-SUFFIX,google.com,PROXY
  - DOMAIN-SUFFIX,github.com,PROXY
  - DOMAIN-SUFFIX,anthropic.com,PROXY

  # Homebrew 相关（可选）
  - DOMAIN-SUFFIX,githubusercontent.com,PROXY
  - DOMAIN-SUFFIX,github.io,PROXY

  # 国内服务直连
  - DOMAIN-SUFFIX,cn,DIRECT
  - GEOIP,CN,DIRECT

  # 默认规则
  - MATCH,PROXY
```

### 使用步骤

#### 步骤 1：安装 ClashX Pro

```bash
# 使用 Homebrew 安装（推荐）
brew install --cask clashx

# 或从官方下载
# https://github.com/yichengchen/clashX/releases
```

#### 步骤 2：导入配置文件

- 打开 ClashX Pro
- 点击菜单栏图标 → 配置 → 打开配置文件夹
- 将配置文件保存为 `config.yaml`
- 点击菜单栏图标 → 配置 → 重新加载配置文件

#### 步骤 3：启用增强模式（可选）

- 点击菜单栏图标 → 增强模式
- 输入管理员密码授权
- 启用后可实现透明代理（不需要配置系统代理）

#### 步骤 4：设置规则模式

- 点击菜单栏图标 → 出站模式 → 规则判断

### 验证配置

```bash
# 检查 Clash 进程
ps aux | grep Clash

# 访问 Clash Dashboard
open http://127.0.0.1:9090/ui

# 测试代理
curl https://www.google.com
```

---

## 3️⃣ fnm Node 版本管理

### 适用场景

- 多项目需要不同 Node.js 版本
- 自动检测并切换 Node 版本
- 避免使用 nvm（fnm 性能更好）

### 配置内容

```bash
# ================================
# fnm 安装与配置
# ================================

# 方法 1：使用 Homebrew 安装（推荐）
brew install fnm

# 方法 2：使用安装脚本
curl -fsSL https://fnm.vercel.app/install | bash

# 添加到 Zsh 配置（自动添加）
# ~/.zshrc 会包含以下内容：
eval "$(fnm env --use-on-cd)"

# 安装 Node 版本
fnm install 18.20.0
fnm install 20.11.0

# 设置默认版本
fnm default 20.11.0

# 在项目目录创建 .node-version
echo "18.20.0" > .node-version

# 自动切换示例
cd /path/to/project  # 自动切换到 18.20.0
```

详细配置见 [fnm 工具配置文档](../tool/fnm.md)

---

## 4️⃣ Homebrew 优化配置

### 适用场景

- 加速 Homebrew 包下载
- 避免网络问题导致安装失败

### 配置内容

```bash
# ================================
# Homebrew 镜像源配置
# ================================

# 清华大学镜像源
export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git"
export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/homebrew-core.git"
export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles"

# 中科大镜像源（备选）
# export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.ustc.edu.cn/brew.git"
# export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.ustc.edu.cn/homebrew-core.git"
# export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles"

# 禁用自动更新（可选）
export HOMEBREW_NO_AUTO_UPDATE=1

# 使用代理（可选）
export HOMEBREW_NO_INSTALL_FROM_API=1
```

---

## 🔧 常见问题

### Q1：Homebrew 安装速度慢或失败

**原因**：网络问题或默认源速度慢

**解决方案**：
```bash
# 方法 1：使用镜像源（见上方配置）

# 方法 2：使用代理
export HTTP_PROXY=http://127.0.0.1:7890
export HTTPS_PROXY=http://127.0.0.1:7890
brew install <package>

# 方法 3：更换镜像源
cd "$(brew --repo)"
git remote set-url origin https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git
brew update
```

### Q2：ClashX Pro 增强模式无法启用

**原因**：权限不足或系统安全限制

**解决方案**：
```bash
# 1. 确保授予管理员权限
# 2. 检查系统偏好设置 → 安全性与隐私 → 允许 ClashX Pro

# 3. 重新安装 ClashX Pro
brew uninstall --cask clashx
brew install --cask clashx
```

### Q3：fnm 安装后命令不可用

**原因**：PATH 环境变量未更新

**解决方案**：
```bash
# 手动添加到 Zsh 配置
echo 'eval "$(fnm env --use-on-cd)"' >> ~/.zshrc
source ~/.zshrc

# 检查 fnm 路径
which fnm
```

### Q4：Apple Silicon (M1/M2/M3) 架构兼容性问题

**原因**：部分包未提供 ARM64 版本

**解决方案**：
```bash
# 使用 Rosetta 2 运行（Intel 兼容模式）
arch -x86_64 brew install <package>

# 或安装 x86_64 版本的 Homebrew
arch -x86_64 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

---

## 📚 相关文档

- [Clash 代理配置](../tool/clash.md)
- [fnm Node 管理](../tool/fnm.md)
- [模板使用说明](../guide/usage.md)

---

> **最后更新**：2025-12-19
> **适用版本**：macOS 12 Monterey+、ClashX Pro 1.95+、Homebrew 4.0+
