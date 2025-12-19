# 模板使用说明

## 📖 使用指南

本页面详细说明如何使用本项目的配置模板，包括获取模板、自定义配置、常见操作等。

---

## 1️⃣ 获取配置模板

### 方式一：在线查看（推荐）

1. 访问本文档网站
2. 根据需求选择环境或工具分类
3. 找到对应的配置章节
4. 复制代码块中的配置内容

---

### 方式二：克隆仓库

```bash
# 克隆项目
git clone <项目地址>
cd config-template-hub

# 查看所有模板
ls templates/

# 目录结构
# templates/
# ├── windows/      # Windows 配置
# ├── linux/        # Linux 配置
# ├── macos/        # macOS 配置
# ├── docker/       # Docker 配置
# └── tool/         # 通用工具配置
```

---

### 方式三：直接下载单个文件

```bash
# 使用 wget（Linux/macOS）
wget https://raw.githubusercontent.com/your-repo/config-template-hub/main/templates/windows/powershell_profile.ps1

# 使用 curl
curl -O https://raw.githubusercontent.com/your-repo/config-template-hub/main/templates/windows/powershell_profile.ps1
```

---

## 2️⃣ 使用配置模板

### PowerShell Profile 配置

#### 步骤 1：找到 Profile 路径

```powershell
# Windows PowerShell
echo $PROFILE
# 输出：C:\Users\YourName\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1

# PowerShell 7+
echo $PROFILE
# 输出：C:\Users\YourName\Documents\PowerShell\Microsoft.PowerShell_profile.ps1
```

#### 步骤 2：创建或编辑 Profile

```powershell
# 检查是否存在
Test-Path $PROFILE

# 不存在则创建
if (!(Test-Path $PROFILE)) {
    New-Item -Path $PROFILE -ItemType File -Force
}

# 编辑文件
notepad $PROFILE
```

#### 步骤 3：粘贴配置并自定义

```powershell
# 复制模板内容到 Profile 文件
# 修改以下参数：

# 代理端口（根据 Clash 配置）
$env:HTTP_PROXY = "http://127.0.0.1:7890"  # 修改端口

# Claude API Key（如果使用 Claude CLI）
$env:CLAUDE_API_KEY = "your-api-key-here"  # 替换为实际 Key
```

#### 步骤 4：重新加载配置

```powershell
# 重新加载
. $PROFILE

# 或重启 PowerShell
```

---

### Clash 配置

#### 步骤 1：找到配置文件路径

| 平台 | 配置路径 |
|------|---------|
| **Windows** | `C:\Users\用户名\.config\clash\config.yaml` |
| **Linux** | `~/.config/clash/config.yaml` |
| **macOS** | `~/.config/clash/config.yaml` |

#### 步骤 2：备份原配置（重要）

```bash
# Linux/macOS
cp ~/.config/clash/config.yaml ~/.config/clash/config.yaml.bak

# Windows PowerShell
Copy-Item "$env:USERPROFILE\.config\clash\config.yaml" "$env:USERPROFILE\.config\clash\config.yaml.bak"
```

#### 步骤 3：应用新配置

```bash
# 复制模板到配置目录
cp templates/windows/clash_config.yaml ~/.config/clash/config.yaml

# 修改配置中的代理节点信息
nano ~/.config/clash/config.yaml
```

#### 步骤 4：重启 Clash

- **Windows**：重启 Clash for Windows
- **Linux**：`sudo systemctl restart clash`
- **macOS**：重新加载 ClashX Pro 配置

---

### fnm 配置

#### 步骤 1：安装 fnm

```bash
# Windows（Chocolatey）
choco install fnm

# Linux/macOS
curl -fsSL https://fnm.vercel.app/install | bash
```

#### 步骤 2：集成到 Shell

**PowerShell（Windows）**

```powershell
# 编辑 $PROFILE，添加：
fnm env --use-on-cd | Out-String | Invoke-Expression
```

**Bash/Zsh（Linux/macOS）**

```bash
# 编辑 ~/.bashrc 或 ~/.zshrc，添加：
eval "$(fnm env --use-on-cd)"
```

#### 步骤 3：安装 Node 版本

```bash
# 安装 LTS 版本
fnm install --lts

# 安装指定版本
fnm install 20.11.0

# 设置默认版本
fnm default 20.11.0
```

---

### Vite 配置

#### 步骤 1：在项目根目录创建配置文件

```bash
# 复制模板
cp templates/tool/vite.config.ts ./vite.config.ts
```

#### 步骤 2：自定义配置

```typescript
// 修改端口
server: {
  port: 5173,  // 改为你需要的端口
}

// 修改代理
proxy: {
  '/api': {
    target: 'http://your-api-server.com',  // 改为实际 API 地址
    changeOrigin: true
  }
}
```

#### 步骤 3：安装依赖并启动

```bash
# 安装依赖
npm install

# 启动开发服务器
npm run dev
```

---

## 3️⃣ 自定义配置

### 修改代理端口

**场景**：Clash 使用非默认端口（如 7891）

```powershell
# PowerShell Profile
$env:HTTP_PROXY = "http://127.0.0.1:7891"  # 修改为实际端口
$env:HTTPS_PROXY = "http://127.0.0.1:7891"
```

```yaml
# Clash 配置
mixed-port: 7891  # 修改为实际端口
```

---

### 添加自定义别名

**PowerShell**

```powershell
# 添加到 $PROFILE
Set-Alias -Name gs -Value git status
Set-Alias -Name gp -Value git push
Set-Alias -Name gl -Value git log
```

**Bash/Zsh**

```bash
# 添加到 ~/.bashrc 或 ~/.zshrc
alias gs='git status'
alias gp='git push'
alias gl='git log'
```

---

### 配置国内镜像源

**fnm（Node 安装）**

```bash
# 设置环境变量
export FNM_NODE_DIST_MIRROR=https://npmmirror.com/mirrors/node

# PowerShell
$env:FNM_NODE_DIST_MIRROR = "https://npmmirror.com/mirrors/node"
```

**npm**

```bash
npm config set registry https://registry.npmmirror.com
```

---

## 4️⃣ 验证配置

### 检查代理设置

```powershell
# 查看环境变量
echo $env:HTTP_PROXY

# 测试连通性
curl https://www.google.com
```

---

### 检查 Clash 状态

```bash
# 查看进程
ps aux | grep clash  # Linux/macOS
Get-Process | Where-Object { $_.Name -eq "Clash" }  # Windows

# 访问 Dashboard
# 浏览器打开：http://127.0.0.1:9090/ui
```

---

### 检查 fnm 状态

```bash
# 查看版本
fnm --version

# 列出已安装版本
fnm list

# 查看当前版本
node -v
```

---

## 5️⃣ 故障排查

### 配置不生效

**可能原因**：

1. 配置文件路径错误
2. 配置文件语法错误
3. 未重新加载配置

**解决方案**：

```bash
# 检查文件路径
ls -la ~/.config/clash/config.yaml  # Linux/macOS
Test-Path $PROFILE  # Windows

# 重新加载配置
. $PROFILE  # PowerShell
source ~/.bashrc  # Bash
```

---

### 权限错误

**Windows PowerShell 脚本执行被阻止**

```powershell
# 以管理员身份运行
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**Linux/macOS 文件无执行权限**

```bash
chmod +x ~/.config/clash/config.yaml
chmod +x ~/scripts/fnm_switch.sh
```

---

### 代理无法连接

**检查清单**：

1. ✅ Clash 是否运行
2. ✅ 端口是否正确
3. ✅ 防火墙是否允许
4. ✅ 代理节点是否可用

**测试命令**：

```bash
# 测试端口占用
netstat -ano | findstr 7890  # Windows
lsof -i :7890  # Linux/macOS

# 测试代理连接
curl -x http://127.0.0.1:7890 https://www.google.com
```

---

## 6️⃣ 最佳实践

### 1. 备份原配置

在应用新配置前，务必备份原文件。

```bash
cp config.yaml config.yaml.bak
```

---

### 2. 分步验证

逐步应用配置，每步验证后再继续。

```bash
# 1. 先配置代理
# 2. 测试代理连通性
# 3. 再配置 fnm
# 4. 测试 Node 版本切换
```

---

### 3. 使用版本控制

将配置文件纳入版本管理。

```bash
git add .config/clash/config.yaml
git commit -m "Update Clash config"
```

---

### 4. 定期更新

定期检查配置模板更新。

```bash
git pull origin main
```

---

## 📚 相关文档

- [Windows 环境配置](../env/windows.md)
- [Linux 环境配置](../env/linux.md)
- [macOS 环境配置](../env/macos.md)
- [网页部署指南](deploy.md)

---

> **最后更新**：2025-12-19
