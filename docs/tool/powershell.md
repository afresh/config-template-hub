# PowerShell 配置模板

## 📌 适用场景

PowerShell 是 Windows 系统的默认 Shell，也支持跨平台使用。本页面提供实用配置，包括：

- **代理配置**：永久设置 HTTP/HTTPS 代理环境变量
- **Claude CLI 环境配置**：AI 辅助开发环境设置
- **TLS 协议优化**：兼容性和安全性提升
- **fnm Node 管理集成**：自动加载 Node 版本管理
- **自定义函数和别名**：提升终端效率

---

## 🎯 PowerShell 版本

| 版本 | 说明 | Profile 路径 |
|------|------|-------------|
| **PowerShell 5.1** | Windows 10/11 内置 | `$HOME\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` |
| **PowerShell 7+** | 跨平台版本 | `$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` |

---

## 1️⃣ 完整 Profile 配置

### 核心配置模板

```powershell
# ================================
# PowerShell Profile 配置
# 位置：$PROFILE
# ================================

# ====================================
# 1. 代理配置（永久生效）
# ====================================
$env:HTTP_PROXY = "http://127.0.0.1:7890"
$env:HTTPS_PROXY = "http://127.0.0.1:7890"
$env:NO_PROXY = "localhost,127.0.0.1,.local"

# Git 代理（可选）
git config --global http.proxy $env:HTTP_PROXY
git config --global https.proxy $env:HTTPS_PROXY

# ====================================
# 2. TLS 协议优化
# ====================================
# 启用 TLS 1.2 和 TLS 1.3（兼容 Claude CLI、npm 等）
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12 -bor [System.Net.SecurityProtocolType]::Tls13

# ====================================
# 3. Claude CLI 环境配置
# ====================================
$env:CLAUDE_API_KEY = "your-api-key-here"  # 替换为实际 API Key
$env:CLAUDE_MODEL = "claude-sonnet-4-5-20250929"  # 使用最新模型

# Claude 代理配置（使用上面的代理设置）
# Claude CLI 会自动读取 HTTP_PROXY 环境变量

# ====================================
# 4. fnm Node 版本管理
# ====================================
if (Get-Command fnm -ErrorAction SilentlyContinue) {
    # 加载 fnm 环境（自动检测 .node-version）
    fnm env --use-on-cd | Out-String | Invoke-Expression
}

# ====================================
# 5. 自定义函数
# ====================================

# 快速切换 Node 版本
function Switch-Node {
    param(
        [string]$Version
    )

    if (-not $Version) {
        Write-Host "📦 已安装的 Node 版本：" -ForegroundColor Cyan
        fnm list
        Write-Host "`n✨ 当前版本：" -ForegroundColor Yellow
        Write-Host "Node: $(node -v)" -ForegroundColor Green
        Write-Host "npm: v$(npm -v)" -ForegroundColor Green
        return
    }

    Write-Host "🔄 正在切换到 Node $Version..." -ForegroundColor Cyan
    fnm use $Version

    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 版本不存在，正在安装..." -ForegroundColor Red
        fnm install $Version
        fnm use $Version
    }

    Write-Host "✅ 已切换到：" -ForegroundColor Green
    Write-Host "Node: $(node -v)" -ForegroundColor Cyan
    Write-Host "npm: v$(npm -v)" -ForegroundColor Cyan
}

# 代理开关函数
function Enable-Proxy {
    $env:HTTP_PROXY = "http://127.0.0.1:7890"
    $env:HTTPS_PROXY = "http://127.0.0.1:7890"
    Write-Host "✅ 代理已启用：$env:HTTP_PROXY" -ForegroundColor Green
}

function Disable-Proxy {
    $env:HTTP_PROXY = ""
    $env:HTTPS_PROXY = ""
    Write-Host "❌ 代理已禁用" -ForegroundColor Red
}

# 测试代理连通性
function Test-Proxy {
    Write-Host "🌐 测试代理连通性..." -ForegroundColor Cyan
    try {
        $response = Invoke-WebRequest -Uri "https://www.google.com" -UseBasicParsing -TimeoutSec 5
        if ($response.StatusCode -eq 200) {
            Write-Host "✅ 代理连接正常" -ForegroundColor Green
        }
    } catch {
        Write-Host "❌ 代理连接失败：$($_.Exception.Message)" -ForegroundColor Red
    }
}

# 快速打开配置文件
function Edit-Profile {
    notepad $PROFILE
}

# ====================================
# 6. 自定义别名
# ====================================
Set-Alias -Name ll -Value Get-ChildItem
Set-Alias -Name c -Value claude  # 快速调用 Claude CLI
Set-Alias -Name sn -Value Switch-Node
Set-Alias -Name ep -Value Edit-Profile
Set-Alias -Name proxy-on -Value Enable-Proxy
Set-Alias -Name proxy-off -Value Disable-Proxy
Set-Alias -Name proxy-test -Value Test-Proxy

# ====================================
# 7. 启动提示
# ====================================
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "✅ PowerShell 配置已加载" -ForegroundColor Green
Write-Host "🌐 HTTP 代理: $env:HTTP_PROXY" -ForegroundColor Cyan
Write-Host "🤖 Claude 模型: $env:CLAUDE_MODEL" -ForegroundColor Yellow

if (Get-Command fnm -ErrorAction SilentlyContinue) {
    Write-Host "📦 Node: $(node -v)" -ForegroundColor Magenta
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "常用命令：" -ForegroundColor Yellow
Write-Host "  sn          - 切换 Node 版本" -ForegroundColor White
Write-Host "  proxy-on    - 启用代理" -ForegroundColor White
Write-Host "  proxy-off   - 禁用代理" -ForegroundColor White
Write-Host "  proxy-test  - 测试代理" -ForegroundColor White
Write-Host "  ep          - 编辑 Profile" -ForegroundColor White
Write-Host ""
```

---

## 2️⃣ 使用步骤

### 步骤 1：查找 Profile 路径

```powershell
# 查看 Profile 路径
echo $PROFILE

# 输出示例：
# C:\Users\YourName\Documents\PowerShell\Microsoft.PowerShell_profile.ps1
```

---

### 步骤 2：创建或编辑 Profile

```powershell
# 检查 Profile 是否存在
Test-Path $PROFILE

# 如果不存在，创建文件
if (!(Test-Path $PROFILE)) {
    New-Item -Path $PROFILE -ItemType File -Force
}

# 用记事本打开编辑
notepad $PROFILE

# 或使用 VS Code（如果已安装）
code $PROFILE
```

---

### 步骤 3：粘贴配置并保存

将上述完整配置粘贴到 Profile 文件中，修改以下参数：

- `HTTP_PROXY` 端口：根据 Clash 配置修改（默认 7890）
- `CLAUDE_API_KEY`：替换为你的 Claude API Key
- `CLAUDE_MODEL`：选择需要使用的模型版本

---

### 步骤 4：重新加载 Profile

```powershell
# 重新加载配置
. $PROFILE

# 或直接关闭并重新打开 PowerShell
```

---

## 3️⃣ 验证配置

### 检查代理环境变量

```powershell
# 查看代理设置
echo $env:HTTP_PROXY
# 输出：http://127.0.0.1:7890

echo $env:HTTPS_PROXY
# 输出：http://127.0.0.1:7890
```

---

### 测试代理连通性

```powershell
# 使用自定义函数测试
proxy-test

# 或手动测试
curl https://www.google.com
```

---

### 测试 Claude CLI

```powershell
# 检查 Claude CLI 版本
claude --version

# 测试 Claude 命令（需先安装 Claude CLI）
c "Hello, Claude!"
```

---

### 测试 fnm 集成

```powershell
# 列出已安装的 Node 版本
sn

# 切换 Node 版本
sn 20.11.0
```

---

## 4️⃣ 高级配置

### Oh My Posh 美化（可选）

```powershell
# 安装 Oh My Posh
winget install JanDeDobbeleer.OhMyPosh

# 在 Profile 中添加
oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH\paradox.omp.json" | Invoke-Expression
```

---

### PSReadLine 优化（可选）

```powershell
# 安装 PSReadLine
Install-Module -Name PSReadLine -Force

# 在 Profile 中添加
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
```

---

## 5️⃣ 执行策略配置

### 允许运行脚本

```powershell
# 查看当前执行策略
Get-ExecutionPolicy

# 设置执行策略（允许本地脚本）
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser

# 选择 Y（Yes）确认
```

---

### 执行策略说明

| 策略 | 说明 |
|------|------|
| **Restricted** | 默认策略，禁止运行脚本 |
| **RemoteSigned** | 本地脚本可运行，远程脚本需签名 |
| **AllSigned** | 所有脚本都需签名 |
| **Unrestricted** | 所有脚本都可运行（不推荐） |

---

## 🔧 常见问题

### Q1：Profile 修改后不生效

**原因**：未重新加载配置

**解决方案**：
```powershell
# 重新加载 Profile
. $PROFILE

# 或重新打开 PowerShell
```

---

### Q2：提示"无法加载文件，因为在此系统上禁止运行脚本"

**原因**：执行策略限制

**解决方案**：
```powershell
# 以管理员身份运行 PowerShell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

### Q3：代理设置后仍无法访问国外网站

**原因**：Clash 未启动或端口错误

**解决方案**：
```powershell
# 检查 Clash 进程
Get-Process | Where-Object { $_.Name -eq "Clash for Windows" }

# 检查端口占用
netstat -ano | findstr 7890

# 测试代理
proxy-test
```

---

### Q4：Claude CLI 无法使用代理

**原因**：TLS 协议不兼容

**解决方案**：
```powershell
# 确保 Profile 包含 TLS 配置
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12 -bor [System.Net.SecurityProtocolType]::Tls13
```

---

### Q5：fnm 命令不可用

**原因**：fnm 未安装或 PATH 未配置

**解决方案**：
```powershell
# 检查 fnm 是否安装
Get-Command fnm

# 如果未安装，使用 Chocolatey 安装
choco install fnm

# 重新加载 Profile
. $PROFILE
```

---

## 📚 相关文档

- [Windows 环境配置](../env/windows.md)
- [Clash 代理配置](clash.md)
- [fnm Node 管理](fnm.md)
- [模板使用说明](../guide/usage.md)

---

## 🔗 官方资源

- [PowerShell 官方文档](https://docs.microsoft.com/en-us/powershell/)
- [Oh My Posh](https://ohmyposh.dev/)
- [PSReadLine](https://github.com/PowerShell/PSReadLine)

---

> **最后更新**：2025-12-19
> **适用版本**：PowerShell 5.1+、PowerShell 7+
