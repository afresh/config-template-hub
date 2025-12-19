# 环境与工具配置文件模板库

## 📖 项目简介

**config-template-hub** 是一个专业的配置文件模板收集项目，致力于为开发者提供跨平台、多工具的标准化配置方案。

### 核心特性

- ✅ **多环境支持**：覆盖 Windows/Linux/macOS/Docker 主流开发环境
- ✅ **多工具覆盖**：Clash 代理、fnm Node 管理、Vite 构建、Vue 前端、PowerShell 终端
- ✅ **开箱即用**：所有模板均经过实际验证，可直接使用
- ✅ **详细文档**：每个配置都附带使用说明、适用场景、常见问题解决方案
- ✅ **持续更新**：跟随工具最新版本和最佳实践持续迭代

---

## 🚀 快速导航

### 按环境查找
适合按操作系统筛选配置方案

| 环境 | 适用场景 | 查看文档 |
|------|---------|---------|
| **Windows** | PowerShell 配置、Clash TUN 代理、Claude 环境配置 | [查看详情](env/windows.md) |
| **Linux** | Bash/Zsh 配置、Clash 服务配置、Docker 容器化 | [查看详情](env/linux.md) |
| **macOS** | Zsh 配置、Homebrew 集成、fnm Node 管理 | [查看详情](env/macos.md) |
| **Docker** | 容器化开发环境、Docker Compose 配置 | [查看详情](env/docker.md) |

### 按工具查找
适合针对特定工具查找配置

| 工具 | 功能说明 | 查看文档 |
|------|---------|---------|
| **Clash** | HTTP/SOCKS5/TUN 代理配置、DNS 劫持、规则分流 | [查看详情](tool/clash.md) |
| **fnm** | Node.js 版本管理、自动切换、多版本共存 | [查看详情](tool/fnm.md) |
| **Vite** | 前端构建工具、Vue 集成、响应式配置 | [查看详情](tool/vite.md) |
| **Vue** | FontAwesome 图标集成、组件封装、响应式布局 | [查看详情](tool/vue.md) |
| **PowerShell** | 代理配置、Claude CLI 环境、TLS 优化 | [查看详情](tool/powershell.md) |

---

## 💡 使用指南

### 方式一：直接使用配置文件

1. 进入 [templates 目录](https://github.com/your-repo/config-template-hub/tree/main/templates)
2. 根据环境或工具选择对应目录
3. 复制配置文件到系统指定位置
4. 按文档说明修改配置参数

### 方式二：查阅在线文档

1. 访问本文档网站（通过 MkDocs 生成）
2. 按环境或工具维度查找配置
3. 复制代码块中的配置内容
4. 根据「使用步骤」章节完成配置

### 方式三：本地预览

```bash
# 克隆项目
git clone <项目地址>
cd config-template-hub

# 安装 MkDocs（需要 Python 环境）
pip install mkdocs-material

# 本地预览
mkdocs serve
# 访问 http://127.0.0.1:8000
```

---

## 📚 重点配置推荐

### PowerShell 代理永久配置
适用于需要通过 Clash 代理访问 Claude CLI、npm 包等场景。

**核心特性：**
- 自动设置 HTTP_PROXY/HTTPS_PROXY 环境变量
- TLS 1.2/1.3 兼容性优化
- PowerShell 5.1 兼容（Windows 10/11 内置版本）

👉 [查看完整配置](tool/powershell.md)

---

### Clash TUN 模式配置
适用于需要全局透明代理的场景（游戏、应用级代理）。

**核心特性：**
- TUN 虚拟网卡模式，无需应用支持
- DNS 劫持，解决污染问题
- 规则分流，国内外自动选择

👉 [查看完整配置](tool/clash.md)

---

### fnm Node 版本管理
适用于多项目不同 Node 版本需求场景。

**核心特性：**
- 自动检测 `.node-version` 和 `.nvmrc`
- 自动安装缺失的 Node 版本
- PowerShell/Bash/Zsh 跨平台支持

👉 [查看完整配置](tool/fnm.md)

---

### Vite + Vue 响应式配置
适用于前端项目构建配置。

**核心特性：**
- Vue 3 + TypeScript 集成
- 实验性 Rolldown 打包器支持
- 响应式配置（开发/生产环境自动切换）

👉 [查看完整配置](tool/vite.md)

---

## 🔧 常见问题

### Q1：配置文件放在哪里？
**A：** 不同工具的配置路径不同：
- **PowerShell**：`$PROFILE`（通过 `echo $PROFILE` 查看路径）
- **Clash**：`~/.config/clash/config.yaml`（Linux/macOS）或 `C:\Users\用户名\.config\clash\config.yaml`（Windows）
- **fnm**：Shell 配置文件（`.bashrc`、`.zshrc`、`$PROFILE`）
- **Vite**：项目根目录 `vite.config.ts`

### Q2：如何验证配置是否生效？
**A：**
- **PowerShell**：运行 `echo $env:HTTP_PROXY` 检查代理环境变量
- **Clash**：访问 `http://127.0.0.1:9090/ui` 查看 Clash Dashboard
- **fnm**：运行 `fnm list` 查看已安装的 Node 版本
- **Vite**：运行 `npm run dev` 检查开发服务器是否启动

### Q3：遇到权限错误怎么办？
**A：**
- **Windows PowerShell**：以管理员身份运行 `Set-ExecutionPolicy RemoteSigned`
- **Linux/macOS**：给配置文件添加执行权限 `chmod +x <文件>`
- **Docker**：确保用户在 `docker` 用户组 `sudo usermod -aG docker $USER`

---

## 📝 贡献指南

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

本项目采用 MIT 许可证，详见 [LICENSE](../LICENSE) 文件。

---

## 🔗 相关链接

- **GitHub 仓库**：[config-template-hub](https://github.com/your-repo/config-template-hub)
- **问题反馈**：[GitHub Issues](https://github.com/your-repo/config-template-hub/issues)
- **在线文档**：本站点（通过 MkDocs 生成）

---

> **最后更新**：2025-12-19
> **维护者**：config-template-hub 团队
