# 环境与工具配置文件模板库

[![GitHub stars](https://img.shields.io/github/stars/your-repo/config-template-hub?style=social)](https://github.com/your-repo/config-template-hub)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![MkDocs](https://img.shields.io/badge/docs-MkDocs-blue)](https://your-username.github.io/config-template-hub/)

**config-template-hub** 是一个专业的配置文件模板收集项目，致力于为开发者提供跨平台、多工具的标准化配置方案。

## ✨ 核心特性

- ✅ **多环境支持**：覆盖 Windows/Linux/macOS/Docker 主流开发环境
- ✅ **多工具覆盖**：Clash 代理、fnm Node 管理、Vite 构建、Vue 前端、PowerShell 终端
- ✅ **开箱即用**：所有模板均经过实际验证，可直接使用
- ✅ **详细文档**：每个配置都附带使用说明、适用场景、常见问题解决方案
- ✅ **持续更新**：跟随工具最新版本和最佳实践持续迭代

---

## 📂 项目结构

```
config-template-hub/
├── docs/                  # MD 文档目录（网页生成源文件）
│   ├── index.md           # 首页
│   ├── env/               # 环境维度文档（Windows/Linux/macOS/Docker）
│   ├── tool/              # 工具维度文档（Clash/fnm/Vite/Vue/PowerShell）
│   └── guide/             # 使用指南（使用说明/部署指南）
├── templates/             # 原始配置文件模板
│   ├── windows/           # Windows 配置（PowerShell/Clash）
│   ├── linux/             # Linux 配置（Clash/fnm）
│   ├── macos/             # macOS 配置（Clash/fnm）
│   ├── docker/            # Docker 配置（Docker Compose）
│   └── tool/              # 通用工具配置（Vite/Vue/fnm 脚本）
├── mkdocs.yml             # MkDocs 配置文件（Material 主题）
└── README.md              # 本文件
```

---

## 🚀 快速开始

### 方式一：在线查看文档

访问在线文档网站：[https://your-username.github.io/config-template-hub/](https://your-username.github.io/config-template-hub/)

---

### 方式二：克隆仓库

```bash
# 克隆项目
git clone https://github.com/your-repo/config-template-hub.git
cd config-template-hub

# 查看所有配置模板
ls templates/
```

---

### 方式三：本地预览文档

```bash
# 1. 安装 MkDocs Material 主题
pip install mkdocs-material

# 2. 启动本地服务器
mkdocs serve

# 3. 访问 http://127.0.0.1:8000
```

---

## 📋 包含的配置模板

### 环境配置

| 环境 | 包含内容 | 文件路径 |
|------|---------|---------|
| **Windows** | PowerShell Profile、Clash TUN 配置 | `templates/windows/` |
| **Linux** | Bash/Zsh 配置、Clash 服务、fnm 集成 | `templates/linux/` |
| **macOS** | Zsh 配置、Clash 配置、fnm 集成 | `templates/macos/` |
| **Docker** | Docker Compose 多服务配置 | `templates/docker/` |

---

### 工具配置

| 工具 | 功能说明 | 文件路径 |
|------|---------|---------|
| **Clash** | HTTP/SOCKS5/TUN 代理、规则分流 | `templates/*/clash_config.yaml` |
| **fnm** | Node.js 版本管理、自动切换 | `templates/tool/fnm_switch.ps1` |
| **Vite** | Vue 3 + TypeScript 构建配置 | `templates/tool/vite.config.ts` |
| **Vue** | FontAwesome 图标集成 | `templates/tool/vue_fontawesome.js` |
| **PowerShell** | 代理配置、Claude CLI 环境、TLS 优化 | `templates/windows/powershell_profile.ps1` |

---

## 💡 使用示例

### PowerShell 代理配置

```powershell
# 1. 找到 Profile 路径
echo $PROFILE

# 2. 复制模板内容到 Profile
cp templates/windows/powershell_profile.ps1 $PROFILE

# 3. 修改代理端口和 API Key
notepad $PROFILE

# 4. 重新加载配置
. $PROFILE
```

---

### Clash 代理配置

```bash
# 1. 复制配置文件（Linux/macOS）
cp templates/linux/clash_config.yaml ~/.config/clash/config.yaml

# 2. 修改代理节点信息
nano ~/.config/clash/config.yaml

# 3. 重启 Clash
sudo systemctl restart clash
```

---

### fnm Node 版本管理

```bash
# 1. 安装 fnm
choco install fnm  # Windows
brew install fnm   # macOS

# 2. 添加到 Shell 配置
fnm env --use-on-cd | Out-String | Invoke-Expression  # PowerShell

# 3. 安装 Node 版本
fnm install 20.11.0

# 4. 在项目中创建 .node-version
echo "20.11.0" > .node-version
```

---

## 📚 文档生成和部署

### 本地预览

```bash
mkdocs serve
```

访问：http://127.0.0.1:8000

---

### 构建静态网站

```bash
mkdocs build
```

生成的静态文件在 `site/` 目录。

---

### 部署到 GitHub Pages

```bash
# 一键部署
mkdocs gh-deploy
```

---

### 自动化部署（GitHub Actions）

项目已配置 GitHub Actions，推送到 `main` 分支会自动部署。

---

## 🔧 重点配置说明

### PowerShell 代理永久配置

适用于需要通过 Clash 代理访问 Claude CLI、npm 包等场景。

**核心特性：**
- 自动设置 HTTP_PROXY/HTTPS_PROXY 环境变量
- TLS 1.2/1.3 兼容性优化
- PowerShell 5.1 兼容（Windows 10/11 内置版本）

详见：[PowerShell 配置文档](https://your-username.github.io/config-template-hub/tool/powershell/)

---

### Clash TUN 模式配置

适用于需要全局透明代理的场景（游戏、应用级代理）。

**核心特性：**
- TUN 虚拟网卡模式，无需应用支持
- DNS 劫持，解决污染问题
- 规则分流，国内外自动选择

详见：[Clash 配置文档](https://your-username.github.io/config-template-hub/tool/clash/)

---

## 🤝 贡献指南

欢迎提交新的配置模板或改进现有配置！

### 贡献流程

1. Fork 本项目
2. 在 `templates/` 目录添加配置文件
3. 在 `docs/` 目录添加对应 MD 文档
4. 提交 Pull Request，说明配置的使用场景

### 配置规范

- **文件命名**：使用小写字母和下划线（如 `clash_config.yaml`）
- **文档结构**：包含「适用场景」「配置内容」「使用步骤」「常见问题」四个章节
- **代码注释**：关键配置项需添加中文注释说明作用

---

## 📄 许可证

本项目采用 MIT 许可证，详见 [LICENSE](LICENSE) 文件。

---

## 🔗 相关链接

- **在线文档**：[https://your-username.github.io/config-template-hub/](https://your-username.github.io/config-template-hub/)
- **GitHub 仓库**：[https://github.com/your-repo/config-template-hub](https://github.com/your-repo/config-template-hub)
- **问题反馈**：[GitHub Issues](https://github.com/your-repo/config-template-hub/issues)

---

## ⭐ Star History

如果这个项目对你有帮助，请给一个 Star ⭐

---

> **最后更新**：2025-12-19
> **维护者**：config-template-hub 团队
