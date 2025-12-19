# Clash 代理配置模板

## 📌 适用场景

Clash 是一款功能强大的代理工具，支持多种代理协议和规则分流。适用于：

- 开发者访问国外技术资源（GitHub、Stack Overflow、npm 包等）
- 需要全局透明代理的应用（游戏、桌面软件）
- 规则分流（国内外流量自动选择线路）
- DNS 劫持和防污染

---

## 🎯 支持平台

| 平台 | 客户端 | TUN 模式 | 配置文件位置 |
|------|--------|----------|-------------|
| **Windows** | Clash for Windows | ✅ | `C:\Users\用户名\.config\clash\config.yaml` |
| **Linux** | Clash Premium | ✅ | `~/.config/clash/config.yaml` |
| **macOS** | ClashX Pro | ✅ | `~/.config/clash/config.yaml` |
| **Android** | Clash for Android | ✅ | 应用内导入 |
| **iOS** | Shadowrocket | ❌ | 应用内导入 |

---

## 1️⃣ 核心配置模板

### 通用配置结构

```yaml
# ================================
# Clash 通用配置模板
# 支持 Windows/Linux/macOS
# ================================

# 混合端口（HTTP + SOCKS5）
mixed-port: 7890

# SOCKS5 端口（可选）
socks-port: 7891

# HTTP 端口（可选）
port: 7892

# 允许局域网连接
allow-lan: true

# 绑定地址（"*" 表示所有接口）
bind-address: "*"

# 运行模式：Rule（规则分流）/ Global（全局代理）/ Direct（直连）
mode: Rule

# 日志级别：info / warning / error / debug / silent
log-level: info

# 外部控制器（Clash Dashboard）
external-controller: 127.0.0.1:9090

# 控制器密钥（可选，建议设置）
secret: ""

# IPv6 支持
ipv6: false

# TUN 模式配置（透明代理）
tun:
  enable: true
  stack: system  # system / gvisor / lwip
  dns-hijack:
    - any:53     # 劫持所有 DNS 请求
  auto-route: true
  auto-detect-interface: true

# DNS 配置
dns:
  enable: true
  listen: 0.0.0.0:53
  ipv6: false
  enhanced-mode: fake-ip  # fake-ip / redir-host
  fake-ip-range: 198.18.0.1/16
  fake-ip-filter:
    - "*.lan"
    - "localhost.ptlogin2.qq.com"

  # 默认 DNS 服务器
  nameserver:
    - 223.5.5.5       # 阿里 DNS
    - 119.29.29.29    # 腾讯 DNS
    - 114.114.114.114 # 114 DNS

  # 备用 DNS（用于解析国外域名）
  fallback:
    - https://1.1.1.1/dns-query       # Cloudflare DNS over HTTPS
    - https://8.8.8.8/dns-query       # Google DNS over HTTPS
    - https://dns.quad9.net/dns-query # Quad9 DNS over HTTPS

  # Fallback 触发条件
  fallback-filter:
    geoip: true
    geoip-code: CN
    ipcidr:
      - 240.0.0.0/4

# ================================
# 代理节点配置
# ================================
proxies:
  # Shadowsocks 节点示例
  - name: "SS-节点1"
    type: ss
    server: server1.example.com
    port: 8388
    cipher: aes-256-gcm
    password: "your-password"
    udp: true

  # VMess 节点示例
  - name: "VMess-节点2"
    type: vmess
    server: server2.example.com
    port: 443
    uuid: your-uuid-here
    alterId: 0
    cipher: auto
    tls: true
    skip-cert-verify: false

  # Trojan 节点示例
  - name: "Trojan-节点3"
    type: trojan
    server: server3.example.com
    port: 443
    password: "your-password"
    sni: server3.example.com
    skip-cert-verify: false

# ================================
# 代理组配置
# ================================
proxy-groups:
  # 手动选择节点
  - name: "PROXY"
    type: select
    proxies:
      - SS-节点1
      - VMess-节点2
      - Trojan-节点3
      - DIRECT

  # 自动选择（延迟最低）
  - name: "AUTO"
    type: url-test
    proxies:
      - SS-节点1
      - VMess-节点2
      - Trojan-节点3
    url: "http://www.gstatic.com/generate_204"
    interval: 300

  # 负载均衡
  - name: "BALANCE"
    type: load-balance
    proxies:
      - SS-节点1
      - VMess-节点2
    url: "http://www.gstatic.com/generate_204"
    interval: 300

# ================================
# 规则配置
# ================================
rules:
  # 局域网直连
  - DOMAIN-SUFFIX,local,DIRECT
  - IP-CIDR,127.0.0.0/8,DIRECT
  - IP-CIDR,172.16.0.0/12,DIRECT
  - IP-CIDR,192.168.0.0/16,DIRECT
  - IP-CIDR,10.0.0.0/8,DIRECT

  # 屏蔽广告
  - DOMAIN-SUFFIX,ad.com,REJECT
  - DOMAIN-KEYWORD,adservice,REJECT

  # 国外常用服务走代理
  - DOMAIN-SUFFIX,google.com,PROXY
  - DOMAIN-SUFFIX,youtube.com,PROXY
  - DOMAIN-SUFFIX,github.com,PROXY
  - DOMAIN-SUFFIX,githubusercontent.com,PROXY
  - DOMAIN-SUFFIX,anthropic.com,PROXY
  - DOMAIN-SUFFIX,openai.com,PROXY
  - DOMAIN-SUFFIX,docker.com,PROXY
  - DOMAIN-SUFFIX,npmjs.com,PROXY

  # 国内服务直连
  - DOMAIN-SUFFIX,cn,DIRECT
  - DOMAIN-SUFFIX,baidu.com,DIRECT
  - DOMAIN-SUFFIX,taobao.com,DIRECT
  - DOMAIN-SUFFIX,qq.com,DIRECT
  - DOMAIN-SUFFIX,alipay.com,DIRECT

  # 中国 IP 直连
  - GEOIP,CN,DIRECT

  # 其他流量走代理
  - MATCH,PROXY
```

---

## 2️⃣ 平台特定配置

### Windows (Clash for Windows)

#### 特殊配置项

```yaml
# 额外的 Windows 专用配置
cfw-bypass:
  - localhost
  - 127.*
  - 192.168.*
  - 10.*
  - "*.local"
  - "*.cn"

cfw-latency-timeout: 5000
```

#### 使用步骤

1. **下载并安装 Clash for Windows**
   - 下载地址：[Clash for Windows Releases](https://github.com/Fndroid/clash_for_windows_pkg/releases)

2. **导入配置**
   - 打开 Clash for Windows
   - 点击「Profiles」标签
   - 将配置文件拖入或点击「Import from file」

3. **启用 TUN 模式**
   - 点击「General」标签
   - 启用「TUN Mode」（需要管理员权限）

4. **设置系统代理**（可选）
   - 启用「System Proxy」

---

### Linux (Clash Premium)

#### 安装步骤

```bash
# 下载 Clash Premium
wget https://github.com/Dreamacro/clash/releases/download/premium/clash-linux-amd64-latest.gz
gunzip clash-linux-amd64-latest.gz
sudo mv clash-linux-amd64-latest /usr/local/bin/clash
sudo chmod +x /usr/local/bin/clash

# 创建配置目录
mkdir -p ~/.config/clash

# 下载配置文件
# 将配置保存到 ~/.config/clash/config.yaml
```

#### Systemd 服务配置

```ini
# /etc/systemd/system/clash.service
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

```bash
# 启用服务
sudo systemctl daemon-reload
sudo systemctl enable clash
sudo systemctl start clash
```

---

### macOS (ClashX Pro)

#### 安装步骤

```bash
# 使用 Homebrew 安装
brew install --cask clashx
```

#### 配置导入

1. 打开 ClashX Pro
2. 点击菜单栏图标 → 配置 → 打开配置文件夹
3. 将配置文件保存为 `config.yaml`
4. 重新加载配置

---

## 3️⃣ 高级配置

### 规则集（Rule Providers）

```yaml
# 使用在线规则集（自动更新）
rule-providers:
  reject:
    type: http
    behavior: domain
    url: "https://cdn.jsdelivr.net/gh/Loyalsoldier/clash-rules@release/reject.txt"
    path: ./ruleset/reject.yaml
    interval: 86400

  proxy:
    type: http
    behavior: domain
    url: "https://cdn.jsdelivr.net/gh/Loyalsoldier/clash-rules@release/proxy.txt"
    path: ./ruleset/proxy.yaml
    interval: 86400

  direct:
    type: http
    behavior: domain
    url: "https://cdn.jsdelivr.net/gh/Loyalsoldier/clash-rules@release/direct.txt"
    path: ./ruleset/direct.yaml
    interval: 86400

# 在 rules 中使用规则集
rules:
  - RULE-SET,reject,REJECT
  - RULE-SET,proxy,PROXY
  - RULE-SET,direct,DIRECT
  - MATCH,PROXY
```

### 脚本增强（Script）

```yaml
# 使用脚本自定义规则
script:
  shortcuts:
    PROXY: proxy
    DIRECT: direct
    REJECT: reject

# 在 rules 中使用脚本
rules:
  - SCRIPT,your-script,PROXY
```

---

## 🔧 常见问题

### Q1：TUN 模式无法启用

**原因**：权限不足或驱动缺失

**解决方案**：
- **Windows**：以管理员身份运行 Clash，安装 Service Mode
- **Linux**：使用 root 权限运行 `sudo clash`
- **macOS**：授予管理员权限，启用增强模式

### Q2：代理后无法访问国内网站

**原因**：规则配置错误，国内流量被代理

**解决方案**：
```yaml
# 确保规则中包含国内直连
rules:
  - DOMAIN-SUFFIX,cn,DIRECT
  - GEOIP,CN,DIRECT
```

### Q3：DNS 污染导致无法解析域名

**原因**：DNS 配置错误

**解决方案**：
```yaml
dns:
  enable: true
  enhanced-mode: fake-ip  # 使用 fake-ip 模式
  fake-ip-range: 198.18.0.1/16
```

### Q4：部分应用无法使用代理

**原因**：应用不支持系统代理

**解决方案**：
- 启用 TUN 模式（透明代理）
- 或在应用中手动配置代理：`127.0.0.1:7890`

---

## 📚 相关文档

- [Windows 环境配置](../env/windows.md)
- [Linux 环境配置](../env/linux.md)
- [macOS 环境配置](../env/macos.md)
- [模板使用说明](../guide/usage.md)

---

## 🔗 官方资源

- [Clash Premium 文档](https://github.com/Dreamacro/clash/wiki/premium-core-features)
- [Clash for Windows 文档](https://docs.cfw.lbyczf.com/)
- [ClashX Pro 项目](https://github.com/yichengchen/clashX)

---

> **最后更新**：2025-12-19
> **配置版本**：Clash Premium 2023.08+
