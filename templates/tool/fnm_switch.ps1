# ================================
# fnm Node 版本快速切换脚本
# 适用于：Windows PowerShell
# 使用方法：.\fnm_switch.ps1 <版本号>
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
