# fnm Node 版本管理配置

## 📌 适用场景

fnm (Fast Node Manager) 是一款高性能的 Node.js 版本管理工具，采用 Rust 编写。适用于：

- 不同项目需要不同 Node.js 版本
- 自动检测项目 `.node-version` 或 `.nvmrc` 文件
- 快速切换 Node 版本（比 nvm 快 40 倍）
- 跨平台支持（Windows/Linux/macOS）

---

## 🎯 fnm vs nvm 对比

| 特性 | fnm | nvm |
|------|-----|-----|
| **性能** | ⚡ 极快（Rust 实现） | 🐢 较慢（Bash 脚本） |
| **跨平台** | ✅ Windows/Linux/macOS | ⚠️ Linux/macOS（Windows 需要 nvm-windows） |
| **自动切换** | ✅ 支持 `.node-version` 和 `.nvmrc` | ✅ 需要额外配置 |
| **Shell 集成** | ✅ Bash/Zsh/Fish/PowerShell | ✅ Bash/Zsh |
| **安装方式** | ✅ 二进制安装，无依赖 | ⚠️ 需要 Bash 环境 |

---

## 1️⃣ 安装 fnm

### Windows

#### 方法 1：使用 Chocolatey（推荐）

```powershell
choco install fnm
```

#### 方法 2：使用 Scoop

```powershell
scoop install fnm
```

#### 方法 3：使用安装脚本

```powershell
winget install Schniz.fnm
```

---

### Linux

```bash
# 使用安装脚本
curl -fsSL https://fnm.vercel.app/install | bash

# 或使用包管理器（Ubuntu/Debian）
curl -fsSL https://github.com/Schniz/fnm/releases/latest/download/fnm-linux.zip -o fnm.zip
unzip fnm.zip
sudo mv fnm /usr/local/bin/
rm fnm.zip
```

---

### macOS

#### 方法 1：使用 Homebrew（推荐）

```bash
brew install fnm
```

#### 方法 2：使用安装脚本

```bash
curl -fsSL https://fnm.vercel.app/install | bash
```

---

## 2️⃣ Shell 集成配置

### PowerShell（Windows）

#### 配置 Profile

```powershell
# 编辑 PowerShell Profile
notepad $PROFILE

# 添加以下内容
fnm env --use-on-cd | Out-String | Invoke-Expression
```

#### 完整配置示例

```powershell
# ================================
# PowerShell Profile - fnm 配置
# 位置：$PROFILE
# ================================

# fnm 环境初始化
if (Get-Command fnm -ErrorAction SilentlyContinue) {
    fnm env --use-on-cd | Out-String | Invoke-Expression
}

# 自定义函数：快速切换 Node 版本
function Switch-Node {
    param(
        [string]$Version
    )

    if (-not $Version) {
        Write-Host "可用的 Node 版本：" -ForegroundColor Cyan
        fnm list
        Write-Host "`n当前版本：" -ForegroundColor Yellow
        node -v
        return
    }

    Write-Host "正在切换到 Node $Version..." -ForegroundColor Cyan
    fnm use $Version

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ 已切换到 Node $(node -v)" -ForegroundColor Green
    } else {
        Write-Host "❌ 版本切换失败，尝试安装..." -ForegroundColor Red
        fnm install $Version
        fnm use $Version
    }
}

# 别名
Set-Alias -Name sn -Value Switch-Node
```

---

### Bash（Linux）

```bash
# 编辑 ~/.bashrc
nano ~/.bashrc

# 添加以下内容
eval "$(fnm env --use-on-cd)"
```

---

### Zsh（macOS/Linux）

```bash
# 编辑 ~/.zshrc
nano ~/.zshrc

# 添加以下内容
eval "$(fnm env --use-on-cd)"
```

---

## 3️⃣ 基本使用

### 安装 Node 版本

```bash
# 安装最新 LTS 版本
fnm install --lts

# 安装指定版本
fnm install 20.11.0
fnm install 18.20.0

# 安装最新版本
fnm install latest

# 查看可安装版本
fnm ls-remote
```

---

### 切换 Node 版本

```bash
# 使用指定版本
fnm use 20.11.0

# 切换到最新 LTS
fnm use --lts

# 查看当前版本
node -v
```

---

### 设置默认版本

```bash
# 设置默认版本（新终端会自动使用）
fnm default 20.11.0

# 查看默认版本
fnm current
```

---

### 列出已安装版本

```bash
# 列出本地已安装版本
fnm list

# 列出可远程安装的版本
fnm ls-remote
```

---

### 卸载版本

```bash
# 卸载指定版本
fnm uninstall 18.20.0
```

---

## 4️⃣ 项目级版本管理

### 使用 .node-version 文件

```bash
# 在项目根目录创建 .node-version
echo "20.11.0" > .node-version

# 进入目录时自动切换（需配置 fnm env --use-on-cd）
cd your-project
# 自动切换到 20.11.0
```

---

### 使用 .nvmrc 文件

```bash
# 创建 .nvmrc（兼容 nvm）
echo "20.11.0" > .nvmrc

# fnm 会自动识别并切换
cd your-project
```

---

### 自动安装缺失版本

```bash
# 配置自动安装（添加到 Shell 配置）
export FNM_AUTO_INSTALL=true

# 进入项目时，如果版本不存在会自动安装
cd new-project  # 自动安装并切换到 .node-version 指定版本
```

---

## 5️⃣ 高级配置

### 多版本共存

```bash
# 安装多个版本
fnm install 18.20.0
fnm install 20.11.0
fnm install 22.0.0

# 在不同终端窗口使用不同版本
# 终端 1
fnm use 18.20.0

# 终端 2
fnm use 20.11.0
```

---

### 自定义安装目录

```bash
# 设置 fnm 目录（添加到 Shell 配置）
export FNM_DIR="/custom/path/.fnm"
eval "$(fnm env --use-on-cd)"
```

---

### 国内镜像加速

```bash
# 使用淘宝镜像（添加到 Shell 配置）
export FNM_NODE_DIST_MIRROR=https://npmmirror.com/mirrors/node

# PowerShell
$env:FNM_NODE_DIST_MIRROR = "https://npmmirror.com/mirrors/node"
```

---

## 6️⃣ 实用脚本

### PowerShell 快速切换脚本

```powershell
# ================================
# fnm 快速切换脚本
# 保存为：fnm_switch.ps1
# ================================

param(
    [string]$Version,
    [switch]$List,
    [switch]$Install
)

# 显示可用版本
if ($List) {
    Write-Host "📦 已安装的 Node 版本：" -ForegroundColor Cyan
    fnm list
    Write-Host "`n✨ 当前使用版本：" -ForegroundColor Yellow
    Write-Host "Node: $(node -v)" -ForegroundColor Green
    Write-Host "npm: v$(npm -v)" -ForegroundColor Green
    exit
}

# 安装新版本
if ($Install) {
    if (-not $Version) {
        Write-Host "❌ 请指定版本号，例如：.\fnm_switch.ps1 -Install 20.11.0" -ForegroundColor Red
        exit 1
    }
    Write-Host "📥 正在安装 Node $Version..." -ForegroundColor Cyan
    fnm install $Version
    fnm use $Version
    Write-Host "✅ 安装完成！" -ForegroundColor Green
    exit
}

# 切换版本
if ($Version) {
    Write-Host "🔄 正在切换到 Node $Version..." -ForegroundColor Cyan
    fnm use $Version

    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 版本不存在，是否安装？(y/n)" -ForegroundColor Yellow
        $confirm = Read-Host
        if ($confirm -eq 'y') {
            fnm install $Version
            fnm use $Version
        }
    } else {
        Write-Host "✅ 已切换到：" -ForegroundColor Green
        Write-Host "Node: $(node -v)" -ForegroundColor Cyan
        Write-Host "npm: v$(npm -v)" -ForegroundColor Cyan
    }
} else {
    Write-Host "用法：" -ForegroundColor Yellow
    Write-Host "  .\fnm_switch.ps1 <版本号>      切换到指定版本"
    Write-Host "  .\fnm_switch.ps1 -List         列出所有版本"
    Write-Host "  .\fnm_switch.ps1 -Install 20   安装并切换版本"
}
```

#### 使用示例

```powershell
# 列出版本
.\fnm_switch.ps1 -List

# 切换版本
.\fnm_switch.ps1 20.11.0

# 安装新版本
.\fnm_switch.ps1 -Install 22.0.0
```

---

### Bash/Zsh 快速切换函数

```bash
# ================================
# fnm 快速切换函数
# 添加到 ~/.bashrc 或 ~/.zshrc
# ================================

# 切换 Node 版本（自动安装）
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
```

---

## 🔧 常见问题

### Q1：fnm 命令不可用

**原因**：PATH 环境变量未更新

**解决方案**：
```bash
# Bash/Zsh
echo 'eval "$(fnm env --use-on-cd)"' >> ~/.bashrc
source ~/.bashrc

# PowerShell
Add-Content $PROFILE 'fnm env --use-on-cd | Out-String | Invoke-Expression'
. $PROFILE
```

### Q2：切换版本后 npm 无法使用

**原因**：环境变量未刷新

**解决方案**：
```bash
# 重新加载 fnm 环境
eval "$(fnm env)"

# PowerShell
fnm env --use-on-cd | Out-String | Invoke-Expression
```

### Q3：自动切换不生效

**原因**：未配置 `--use-on-cd` 参数

**解决方案**：
```bash
# 确保 Shell 配置包含此参数
eval "$(fnm env --use-on-cd)"

# PowerShell
fnm env --use-on-cd | Out-String | Invoke-Expression
```

### Q4：安装速度慢

**原因**：网络问题或默认源速度慢

**解决方案**：
```bash
# 使用国内镜像
export FNM_NODE_DIST_MIRROR=https://npmmirror.com/mirrors/node

# PowerShell
$env:FNM_NODE_DIST_MIRROR = "https://npmmirror.com/mirrors/node"
```

---

## 📚 相关文档

- [Windows 环境配置](../env/windows.md)
- [Linux 环境配置](../env/linux.md)
- [macOS 环境配置](../env/macos.md)
- [PowerShell 配置](powershell.md)

---

## 🔗 官方资源

- [fnm GitHub 仓库](https://github.com/Schniz/fnm)
- [fnm 官方文档](https://fnm.vercel.app/)

---

> **最后更新**：2025-12-19
> **fnm 版本**：1.35.0+
