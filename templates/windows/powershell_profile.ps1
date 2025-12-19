<#
    Node.js 版本自动切换脚本（基于 fnm）+ Claude Code 环境配置
    功能：1. 检测项目 .node-version/.nvmrc 文件，自动安装并切换对应 Node 版本
          2. 配置 Claude Code 永久代理 & Anthropic API 环境变量
    特性：UTF8 编码强制适配、多级目录检测、Claude 代理永久生效、友好的彩色提示、错误兜底
#>

# ===================== 控制台编码配置 =====================
Write-Host "`n📝 初始化控制台环境配置..." -ForegroundColor Cyan
# 强制设置控制台输出编码为 UTF8（解决中文乱码核心配置）
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Write-Host "   ├─ 控制台输出编码：已设置为 UTF-8" -ForegroundColor White

# 设置代码页为 65001（UTF8），屏蔽原生输出并美化提示
$chcpResult = chcp 65001 2>&1 | Out-String
if ($LASTEXITCODE -eq 0) {
    Write-Host "   └─ 控制台代码页(CHCP)：已切换为 65001（UTF-8 兼容模式）" -ForegroundColor White
} else {
    Write-Host "   └─ 控制台代码页(CHCP)：切换到 65001 失败！($chcpResult)" -ForegroundColor Red
    Write-Host "      ⚠️  警告：可能导致中文乱码，建议手动执行 chcp 65001" -ForegroundColor DarkYellow
}

# ===================== fnm 环境激活 =====================
Write-Host "`n🔧 激活 fnm Node 版本管理环境..." -ForegroundColor Cyan
try {
    fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression
    Write-Host "   ✅ fnm 环境激活成功" -ForegroundColor Green
} catch {
    Write-Host "   ❌ fnm 环境激活失败：$($_.Exception.Message)" -ForegroundColor Red
    exit 1  # 激活失败则终止脚本
}

# ===================== Claude Code 环境配置 =====================
Write-Host "`n🔌 配置 Claude Code 永久运行环境..." -ForegroundColor Cyan

# -------------------- 自定义配置区（请修改为你的实际值）--------------------
$claudeConfig = @{
    # 代理配置（HTTP 代理地址，替换为你的 Clash/V2Ray 端口）
    HttpProxy  = "http://127.0.0.1:7890"
    HttpsProxy = "http://127.0.0.1:7890"
    NoProxy    = "localhost,127.0.0.1,::1,*.local,192.168.*,10.*"
    
    # Anthropic API 配置（替换为你的 Token 和兼容的 API 地址）
    AuthToken = "your-api-key-here"  # 替换为实际 API Key
    BaseUrl   = "https://anyrouter.top"
}
# -------------------- 自定义配置区结束 --------------------

# 1. 配置代理环境变量（兼容大小写，适配所有工具）
try {
    $env:HTTP_PROXY  = $claudeConfig.HttpProxy
    $env:HTTPS_PROXY = $claudeConfig.HttpsProxy
    $env:NO_PROXY    = $claudeConfig.NoProxy
    $env:http_proxy  = $claudeConfig.HttpProxy  # 兼容小写变量
    $env:https_proxy = $claudeConfig.HttpsProxy
    $env:no_proxy    = $claudeConfig.NoProxy
    
    Write-Host "   ├─ 网络代理：已配置 HTTP/HTTPS 代理（$($claudeConfig.HttpsProxy)）" -ForegroundColor White
} catch {
    Write-Host "   ├─ 网络代理：配置失败！$($_.Exception.Message)" -ForegroundColor Red
}

# 2. 配置 Anthropic API 核心变量
try {
    $env:ANTHROPIC_AUTH_TOKEN = $claudeConfig.AuthToken
    $env:ANTHROPIC_BASE_URL   = $claudeConfig.BaseUrl
    $env:CLAUDE_DEFAULT_MODEL = $claudeConfig.DefaultModel
    
    Write-Host "   ├─ API 配置：已设置 Anthropic Base URL（$($claudeConfig.BaseUrl)）" -ForegroundColor White
    Write-Host "   └─ 模型配置：默认使用 $($claudeConfig.DefaultModel)" -ForegroundColor White
} catch {
    Write-Host "   └─ API 配置：配置失败！$($_.Exception.Message)" -ForegroundColor Red
}

# 3. SSL/TLS 兼容性优化（修复 PowerShell 5.1 语法兼容问题）
try {
    # 兼容 PowerShell 5.1 的 TLS 1.2/1.3 配置方式
    $tls12 = [System.Net.SecurityProtocolType]::Tls12
    $tls13 = [System.Net.SecurityProtocolType]::Tls13
    [System.Net.ServicePointManager]::SecurityProtocol = $tls12 -bor $tls13
    
    Write-Host "   ✅ SSL/TLS 优化：已启用 TLS 1.2/1.3 兼容模式" -ForegroundColor Green
} catch {
    Write-Host "   ❌ SSL/TLS 优化：配置失败！$($_.Exception.Message)" -ForegroundColor Red
}

# ===================== 配置项定义 =====================
# 要检测的版本配置文件（优先级：.node-version > .nvmrc）
$dotfiles = @(".node-version", ".nvmrc")
# 最大向上检测目录层数（避免无限递归）
$maxDepth = 5
# 初始化变量
$foundDotfile = $false
$targetDotfilePath = ""
$currentDir = Get-Location
$depth = 0

# ===================== 检测版本配置文件 =====================
Write-Host "`n🔍 检测项目 Node 版本配置文件..." -ForegroundColor Cyan
Write-Host "   检测范围：当前目录向上 $maxDepth 层" -ForegroundColor DarkGray
Write-Host "   检测文件：$($dotfiles -join ' / ')" -ForegroundColor DarkGray

while ($currentDir -and $depth -lt $maxDepth) {
    foreach ($file in $dotfiles) {
        $filePath = Join-Path -Path $currentDir -ChildPath $file
        if (Test-Path -Path $filePath -PathType Leaf) {
            $foundDotfile = $true
            $targetDotfilePath = $filePath
            break
        }
    }
    if ($foundDotfile) { break }
    # 向上切换到父目录
    $currentDir = Split-Path -Path $currentDir -Parent
    $depth++
}

# ===================== 执行版本切换/安装 =====================
if ($foundDotfile) {
    # 读取配置文件中的版本号（去除空格/换行）
    $targetVersion = (Get-Content -Path $targetDotfilePath -Raw).Trim()
    
    Write-Host "`n✅ 找到版本配置文件" -ForegroundColor Green
    Write-Host "   📂 文件路径：$targetDotfilePath" -ForegroundColor White
    Write-Host "   📌 目标版本：$targetVersion" -ForegroundColor Yellow
    
    try {
        Write-Host "`n📥 检查/安装 Node 版本（缺失则自动下载）..." -ForegroundColor Cyan
        # 执行安装/切换（静默执行，仅捕获关键错误）
        fnm use --install-if-missing $targetVersion | Out-Null
        
        # 获取切换后的实际版本
        $actualNodeVersion = (node -v).Trim()
        $actualNpmVersion = (npm -v).Trim()
        
        Write-Host "`n🎉 Node 版本切换完成！" -ForegroundColor Green
        Write-Host "   ├─ Node 版本：$actualNodeVersion" -ForegroundColor White
        Write-Host "   └─ NPM 版本：$actualNpmVersion" -ForegroundColor White
    } catch {
        Write-Host "`n❌ Node 版本切换失败！" -ForegroundColor Red
        Write-Host "   ├─ 错误原因：$($_.Exception.Message)" -ForegroundColor White
        Write-Host "   └─ 排查建议：版本号有效性 / 网络连通性 / fnm 权限" -ForegroundColor DarkYellow
    }
} else {
    # 未找到配置文件时，显示当前全局版本
    Write-Host "`nℹ️  未找到 $($dotfiles -join '/') 配置文件" -ForegroundColor DarkGray
    Write-Host "📌 使用 fnm 全局默认版本：" -ForegroundColor Cyan
    
    try {
        $actualNodeVersion = (node -v).Trim()
        $actualNpmVersion = (npm -v).Trim()
        Write-Host "   ├─ Node 版本：$actualNodeVersion" -ForegroundColor White
        Write-Host "   └─ NPM 版本：$actualNpmVersion" -ForegroundColor White
    } catch {
        Write-Host "   └─ ❌ 全局 Node 版本未配置/未激活" -ForegroundColor Red
    }
}

# ===================== 脚本结束 =====================
Write-Host "`n📋 环境初始化 & 版本检测 & Claude 配置 脚本执行完成`n" -ForegroundColor Cyan
Write-Host "💡 验证命令：" -ForegroundColor DarkYellow
Write-Host "   ├─ 检查 Node 版本：node -v" -ForegroundColor White
Write-Host "   ├─ 检查 Claude 配置：claude env" -ForegroundColor White
Write-Host "   └─ 测试 Claude 连接：claude '测试连接，输出我的公网IP'" -ForegroundColor White
Write-Host ""