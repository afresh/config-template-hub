# Linux 环境配置合集

## 📌 适用场景

本页面汇总了 Linux 系统下常用的开发环境配置，包括：

- **Bash/Zsh 配置**：代理设置、环境变量、命令别名
- **Clash 服务配置**：Systemd 服务、TUN 模式、自动启动
- **fnm Node 管理**：多版本管理、自动切换
- **Docker 集成**：容器化开发环境

---

## 🎯 核心配置清单

| 配置项 | 功能说明 | 模板文件 | 详细文档 |
|--------|---------|---------|---------|
| Bash/Zsh Profile | 代理环境变量、fnm 集成 | [见下方代码块](#bashzsh-配置) | [查看详情](#bashzsh-配置) |
| Clash 配置 | Systemd 服务、规则分流 | [clash_config.yaml](../../templates/linux/clash_config.yaml) | [查看详情](#clash-代理配置) |
| fnm 配置 | Node 版本自动切换 | [fnm_config.sh](../../templates/linux/fnm_config.sh) | [查看详情](../tool/fnm.md) |

---

## 1️⃣ Bash/Zsh 配置

### 适用场景

- 通过 Clash 代理访问 npm、GitHub、Docker Hub
- 自动加载 fnm Node 版本管理
- 统一开发环境配置

### 配置内容

```bash
# ================================
# Bash/Zsh Profile 配置
# 位置：~/.bashrc 或 ~/.zshrc
# ================================

# 1. 代理配置
export HTTP_PROXY="http://127.0.0.1:7890"
export HTTPS_PROXY="http://127.0.0.1:7890"
export NO_PROXY="localhost,127.0.0.1,.local"

# Git 代理（可选）
git config --global http.proxy $HTTP_PROXY
git config --global https.proxy $HTTPS_PROXY

# 2. fnm Node 版本管理
if command -v fnm &> /dev/null; then
    eval "$(fnm env --use-on-cd)"
fi

# 3. 自定义别名
alias ll='ls -alh'
alias la='ls -A'
alias gst='git status'
alias gco='git checkout'

# 4. Claude CLI 环境变量（如已安装）
export CLAUDE_API_KEY="your-api-key-here"
export CLAUDE_MODEL="claude-sonnet-4-5-20250929"

# 5. Docker 无 sudo 配置（需先添加到 docker 用户组）
# sudo usermod -aG docker $USER

# 6. 启动提示
echo "✅ Shell 配置已加载"
echo "🌐 HTTP 代理: $HTTP_PROXY"
```

### 使用步骤

#### 步骤 1：编辑 Shell 配置文件

```bash
# Bash 用户
nano ~/.bashrc

# Zsh 用户
nano ~/.zshrc
```

#### 步骤 2：粘贴配置并保存

将上述配置添加到文件末尾，修改以下参数：

- `HTTP_PROXY` 端口：根据 Clash 配置修改（默认 7890）
- `CLAUDE_API_KEY`：替换为实际 API Key

保存文件（Ctrl+O，回车，Ctrl+X 退出）

#### 步骤 3：重新加载配置

```bash
# Bash
source ~/.bashrc

# Zsh
source ~/.zshrc
```

### 验证配置

```bash
# 检查代理环境变量
echo $HTTP_PROXY
# 输出：http://127.0.0.1:7890

# 测试代理连通性
curl -I https://www.google.com
# 返回 HTTP 200 则代理生效

# 检查 fnm 是否加载
fnm --version
```

---

## 2️⃣ Clash 代理配置

### 适用场景

- 需要透明代理（TUN 模式）
- 作为服务器端代理转发
- Systemd 服务自动启动

### 配置内容

```yaml
# ================================
# Clash for Linux 配置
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
external-controller: 0.0.0.0:9090
secret: ""

# TUN 模式配置（需要 root 权限）
tun:
  enable: true
  stack: system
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
    - 223.5.5.5
    - 119.29.29.29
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

  # 国外服务走代理
  - DOMAIN-SUFFIX,google.com,PROXY
  - DOMAIN-SUFFIX,github.com,PROXY
  - DOMAIN-SUFFIX,docker.com,PROXY

  # 国内服务直连
  - DOMAIN-SUFFIX,cn,DIRECT
  - GEOIP,CN,DIRECT

  # 默认规则
  - MATCH,PROXY
```

### 使用步骤

#### 步骤 1：安装 Clash Premium

```bash
# 下载 Clash Premium（支持 TUN 模式）
wget https://github.com/Dreamacro/clash/releases/download/premium/clash-linux-amd64-latest.gz
gunzip clash-linux-amd64-latest.gz
mv clash-linux-amd64-latest /usr/local/bin/clash
chmod +x /usr/local/bin/clash

# 创建配置目录
mkdir -p ~/.config/clash
```

#### 步骤 2：导入配置文件

```bash
# 将配置保存到指定位置
nano ~/.config/clash/config.yaml
# 粘贴上述配置内容并保存
```

#### 步骤 3：配置 Systemd 服务（开机自启）

```bash
# 创建服务文件
sudo nano /etc/systemd/system/clash.service
```

添加以下内容：

```ini
[Unit]
Description=Clash Daemon
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/local/bin/clash -d /root/.config/clash
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

启用服务：

```bash
sudo systemctl daemon-reload
sudo systemctl enable clash
sudo systemctl start clash
```

#### 步骤 4：验证服务状态

```bash
# 查看服务状态
sudo systemctl status clash

# 查看日志
sudo journalctl -u clash -f

# 测试代理
curl -x http://127.0.0.1:7890 https://www.google.com
```

---

## 3️⃣ fnm Node 版本管理

### 适用场景

- 多项目需要不同 Node.js 版本
- 自动检测并切换 Node 版本
- 避免全局 Node 版本冲突

### 配置内容

```bash
# ================================
# fnm 安装与配置
# ================================

# 安装 fnm
curl -fsSL https://fnm.vercel.app/install | bash

# 添加到 Shell 配置（自动添加）
# ~/.bashrc 或 ~/.zshrc 会包含以下内容：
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

## 4️⃣ Docker 集成配置

### 适用场景

- 容器化开发环境
- 隔离不同项目依赖
- CI/CD 自动化部署

### 配置内容

```bash
# Docker 安装（Ubuntu/Debian）
sudo apt-get update
sudo apt-get install -y docker.io docker-compose

# 添加当前用户到 docker 组（避免每次 sudo）
sudo usermod -aG docker $USER
newgrp docker

# 验证安装
docker --version
docker-compose --version

# 配置 Docker 代理（让容器可以拉取镜像）
sudo mkdir -p /etc/systemd/system/docker.service.d
sudo nano /etc/systemd/system/docker.service.d/http-proxy.conf
```

添加以下内容：

```ini
[Service]
Environment="HTTP_PROXY=http://127.0.0.1:7890"
Environment="HTTPS_PROXY=http://127.0.0.1:7890"
Environment="NO_PROXY=localhost,127.0.0.1"
```

重启 Docker：

```bash
sudo systemctl daemon-reload
sudo systemctl restart docker
```

---

## 🔧 常见问题

### Q1：代理配置后仍无法访问国外网站

**原因**：Clash 服务未启动或配置错误

**解决方案**：
```bash
# 检查 Clash 进程
ps aux | grep clash

# 检查端口占用
sudo netstat -tlnp | grep 7890

# 重启 Clash 服务
sudo systemctl restart clash
```

### Q2：TUN 模式无法启用

**原因**：权限不足或内核模块缺失

**解决方案**：
```bash
# 以 root 权限运行 Clash
sudo systemctl start clash

# 检查 TUN 模块
lsmod | grep tun
# 如果没有输出，加载模块
sudo modprobe tun
```

### Q3：Docker 无法拉取镜像

**原因**：容器内无法使用宿主机代理

**解决方案**：
```bash
# 方法 1：配置 Docker 守护进程代理（见上方配置）

# 方法 2：使用国内镜像源
# 编辑 /etc/docker/daemon.json
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://mirror.ccs.tencentyun.com"
  ]
}

# 重启 Docker
sudo systemctl restart docker
```

### Q4：fnm 安装后命令不可用

**原因**：PATH 环境变量未更新

**解决方案**：
```bash
# 手动添加到 Shell 配置
echo 'eval "$(fnm env --use-on-cd)"' >> ~/.bashrc
source ~/.bashrc
```

---

## 📚 相关文档

- [Clash 代理配置](../tool/clash.md)
- [fnm Node 管理](../tool/fnm.md)
- [Docker 环境配置](docker.md)
- [模板使用说明](../guide/usage.md)

---

> **最后更新**：2025-12-19
> **适用版本**：Ubuntu 20.04+、Debian 11+、CentOS 8+、Clash Premium 2023+
