# Windows 环境配置合集

## 📌 适用场景

本页面汇总了 Windows 系统下常用的开发环境配置，包括：

- **PowerShell 配置**：代理设置、Claude CLI 环境、TLS 优化
- **Clash 代理配置**：TUN 模式、HTTP 代理、DNS 劫持
- **fnm Node 管理**：Node 版本自动切换、多版本共存
- **开发工具集成**：Git、VS Code、Terminal 配置

---

## 🎯 核心配置清单

| 配置项 | 功能说明 | 模板文件 | 详细文档 |
|--------|---------|---------|---------|
| PowerShell Profile | 代理环境变量、Claude 配置、Node 切换 | [powershell_profile.ps1](../../templates/windows/powershell_profile.ps1) | [查看详情](#powershell-配置) |
| Clash TUN 配置 | 全局透明代理、DNS 劫持 | [clash_config.yaml](../../templates/windows/clash_config.yaml) | [查看详情](#clash-代理配置) |
| fnm 切换脚本 | 快速切换 Node 版本 | [fnm_switch.ps1](../../templates/tool/fnm_switch.ps1) | [查看详情](../tool/fnm.md) |

---

## 1️⃣ PowerShell 配置

### 适用场景

- 需要通过 Clash 代理访问 npm、GitHub、Claude CLI
- 使用 Claude Code CLI 进行 AI 辅助开发
- 需要在终端中自动应用代理设置

### 配置内容

```powershell
# ================================
# PowerShell Profile 配置
# 位置：$PROFILE（通常是 C:\Users\用户名\Documents\PowerShell\Microsoft.PowerShell_profile.ps1）
# ================================

# 1. 代理配置（永久生效）
$env:HTTP_PROXY = "http://127.0.0.1:7890"
$env:HTTPS_PROXY = "http://127.0.0.1:7890"
$env:NO_PROXY = "localhost,127.0.0.1,.local"

# 2. TLS 协议优化（兼容 Claude CLI）
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12 -bor [System.Net.SecurityProtocolType]::Tls13

# 3. Claude CLI 环境配置
$env:CLAUDE_API_KEY = "your-api-key-here"  # 替换为实际 API Key
$env:CLAUDE_MODEL = "claude-sonnet-4-5-20250929"  # 使用最新模型

# 4. fnm 自动加载（如已安装 fnm）
if (Get-Command fnm -ErrorAction SilentlyContinue) {
    fnm env --use-on-cd | Out-String | Invoke-Expression
}

# 5. 自定义别名
Set-Alias -Name ll -Value Get-ChildItem
Set-Alias -Name c -Value claude  # 快速调用 Claude CLI

# 6. 启动提示
Write-Host "✅ PowerShell 配置已加载" -ForegroundColor Green
Write-Host "🌐 HTTP 代理: $env:HTTP_PROXY" -ForegroundColor Cyan
Write-Host "🤖 Claude 模型: $env:CLAUDE_MODEL" -ForegroundColor Yellow
```

### 使用步骤

#### 步骤 1：查找 Profile 路径

```powershell
echo $PROFILE
# 输出示例：C:\Users\YourName\Documents\PowerShell\Microsoft.PowerShell_profile.ps1
```

#### 步骤 2：创建或编辑 Profile

```powershell
# 如果文件不存在，先创建
if (!(Test-Path $PROFILE)) {
    New-Item -Path $PROFILE -ItemType File -Force
}

# 用记事本打开编辑
notepad $PROFILE
```

#### 步骤 3：粘贴配置并保存

将上述配置内容粘贴到 Profile 文件中，修改以下参数：

- `HTTP_PROXY` 端口：根据 Clash 配置修改（默认 7890）
- `CLAUDE_API_KEY`：替换为你的 Claude API Key
- `CLAUDE_MODEL`：选择需要使用的模型版本

#### 步骤 4：重新加载 Profile

```powershell
. $PROFILE
# 或直接关闭并重新打开 PowerShell
```

### 验证配置

```powershell
# 检查代理环境变量
echo $env:HTTP_PROXY
# 输出：http://127.0.0.1:7890

# 测试代理连通性
curl https://www.google.com
# 如果能访问则代理生效

# 测试 Claude CLI（需先安装）
claude --version
```

---

## 2️⃣ Clash 代理配置

### 适用场景

- 需要全局透明代理（游戏、应用无需单独配置）
- 解决 DNS 污染问题
- 规则分流（国内外流量自动选择）

### 配置内容

```yaml
# ================================
# Clash for Windows TUN 模式配置
# 位置：C:\Users\用户名\.config\clash\config.yaml
# ================================

# 混合端口（HTTP + SOCKS5）
mixed-port: 7890

# 允许局域网连接
allow-lan: true

# 绑定地址
bind-address: "*"

# 运行模式：Rule（规则分流）
mode: Rule

# 日志级别
log-level: info

# 外部控制器（Clash Dashboard）
external-controller: 127.0.0.1:9090
secret: ""

# TUN 模式配置
tun:
  enable: true
  stack: gvisor  # 使用 gVisor 用户态网络栈
  dns-hijack:
    - any:53
  auto-route: true
  auto-detect-interface: true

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

# 代理节点（需替换为实际节点）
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

  # 国外服务走代理
  - DOMAIN-SUFFIX,google.com,PROXY
  - DOMAIN-SUFFIX,github.com,PROXY
  - DOMAIN-SUFFIX,anthropic.com,PROXY

  # 国内服务直连
  - DOMAIN-SUFFIX,cn,DIRECT
  - DOMAIN-SUFFIX,baidu.com,DIRECT

  # 默认规则
  - GEOIP,CN,DIRECT
  - MATCH,PROXY
```

### 使用步骤

#### 步骤 1：安装 Clash for Windows

- 下载地址：[Clash for Windows Release](https://github.com/Fndroid/clash_for_windows_pkg/releases)
- 安装并启动

#### 步骤 2：导入配置

- 打开 Clash for Windows
- 点击「Profiles」标签
- 将配置文件拖入或点击「Import from file」导入
- 选中导入的配置文件

#### 步骤 3：启用 TUN 模式

- 点击「General」标签
- 找到「TUN Mode」开关
- 点击启用（需要管理员权限）

#### 步骤 4：设置系统代理（可选）

- 启用「System Proxy」（如果不启用 TUN 模式则必须启用）
- 设置为「Rule」规则模式

### 验证配置

```powershell
# 检查 Clash 进程
Get-Process | Where-Object { $_.Name -eq "Clash for Windows" }

# 访问 Clash Dashboard
Start-Process "http://127.0.0.1:9090/ui"

# 测试代理
curl https://www.google.com
```

---

## 3️⃣ fnm Node 版本管理

### 适用场景

- 不同项目需要不同 Node.js 版本
- 需要快速切换 Node 版本
- 自动检测项目 `.node-version` 或 `.nvmrc` 文件

### 配置内容

```powershell
# fnm 安装（使用 Chocolatey）
choco install fnm

# PowerShell Profile 中添加自动加载
fnm env --use-on-cd | Out-String | Invoke-Expression

# 安装 Node 版本
fnm install 18.20.0
fnm install 20.11.0

# 设置默认版本
fnm default 20.11.0

# 在项目目录创建 .node-version 文件
echo "18.20.0" > .node-version

# 进入目录时自动切换（需配置 fnm env --use-on-cd）
cd your-project  # 自动切换到 18.20.0
```

详细配置见 [fnm 工具配置文档](../tool/fnm.md)

---

## 🔧 常见问题

### Q1：PowerShell 提示"无法加载文件，因为在此系统上禁止运行脚本"

**原因**：PowerShell 执行策略限制

**解决方案**：
```powershell
# 以管理员身份运行 PowerShell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
# 选择 Y（Yes）
```

### Q2：Clash TUN 模式无法启用

**原因**：缺少 TUN 驱动或权限不足

**解决方案**：
1. 以管理员身份运行 Clash for Windows
2. 在「General」→「Service Mode」点击安装服务模式
3. 重启 Clash 后再启用 TUN 模式

### Q3：代理后无法访问国内网站

**原因**：DNS 污染或规则配置错误

**解决方案**：
1. 检查 Clash 配置中的 `rules` 部分
2. 确保国内域名/IP 有 `DIRECT` 规则
3. 更新 GeoIP 数据库：在 Clash Dashboard 点击「Update GeoIP Database」

### Q4：fnm 切换 Node 版本后 npm 无法使用

**原因**：环境变量未刷新

**解决方案**：
```powershell
# 重新加载 fnm 环境
fnm env --use-on-cd | Out-String | Invoke-Expression

# 或重新打开 PowerShell 窗口
```

---

## 📚 相关文档

- [PowerShell 工具配置](../tool/powershell.md)
- [Clash 代理配置](../tool/clash.md)
- [fnm Node 管理](../tool/fnm.md)
- [模板使用说明](../guide/usage.md)

---

> **最后更新**：2025-12-19
> **适用版本**：Windows 10/11、PowerShell 5.1+、Clash for Windows 0.20+
