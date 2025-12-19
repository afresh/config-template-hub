# 网页部署指南

## 📖 部署说明

本页面说明如何将文档生成为静态网页并部署到 GitHub Pages 或其他托管平台。

---

## 🎯 部署方式

| 方式 | 难度 | 速度 | 说明 |
|------|------|------|------|
| **GitHub Pages** | ⭐⭐ | 快速 | 免费托管，自动化部署 |
| **本地预览** | ⭐ | 极快 | 本地开发和测试 |
| **Netlify** | ⭐⭐ | 快速 | 免费托管，支持自定义域名 |
| **Vercel** | ⭐⭐ | 快速 | 免费托管，性能优秀 |

---

## 1️⃣ 环境准备

### 安装 Python

MkDocs 需要 Python 环境。

#### Windows

```powershell
# 使用 Chocolatey 安装
choco install python

# 或下载安装包
# https://www.python.org/downloads/
```

#### Linux

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install python3 python3-pip

# CentOS/RHEL
sudo yum install python3 python3-pip
```

#### macOS

```bash
# 使用 Homebrew 安装
brew install python
```

---

### 安装 MkDocs 和插件

```bash
# 安装 MkDocs Material 主题
pip install mkdocs-material

# 或使用国内镜像加速
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple mkdocs-material

# 验证安装
mkdocs --version
```

---

## 2️⃣ 本地预览

### 启动开发服务器

```bash
# 进入项目目录
cd config-template-hub

# 启动本地服务器
mkdocs serve

# 输出示例：
# INFO    -  Building documentation...
# INFO    -  Cleaning site directory
# INFO    -  Documentation built in 0.52 seconds
# INFO    -  [12:34:56] Serving on http://127.0.0.1:8000/
```

---

### 访问本地网站

打开浏览器访问：**http://127.0.0.1:8000**

---

### 自定义端口

```bash
# 使用自定义端口
mkdocs serve -a 127.0.0.1:8080
```

---

### 实时预览

MkDocs 支持热重载，修改文档后会自动刷新浏览器。

```bash
# 修改任何 .md 文件后，浏览器自动更新
# 无需手动刷新
```

---

## 3️⃣ 构建静态网站

### 生成静态文件

```bash
# 构建网站
mkdocs build

# 输出目录：site/
# 包含所有 HTML、CSS、JS 文件
```

---

### 检查构建结果

```bash
# 查看生成的文件
ls -la site/

# site/
# ├── index.html
# ├── env/
# │   ├── windows/
# │   ├── linux/
# │   └── ...
# ├── tool/
# ├── assets/
# └── ...
```

---

### 清理旧构建

```bash
# 清理 site 目录
mkdocs build --clean

# 或手动删除
rm -rf site/
```

---

## 4️⃣ 部署到 GitHub Pages

### 方法一：一键部署（推荐）

```bash
# 使用 MkDocs 命令一键部署
mkdocs gh-deploy

# 该命令会：
# 1. 构建静态网站
# 2. 创建 gh-pages 分支
# 3. 推送到 GitHub
# 4. 自动发布
```

---

### 方法二：手动部署

#### 步骤 1：构建网站

```bash
mkdocs build
```

#### 步骤 2：推送到 gh-pages 分支

```bash
# 创建 gh-pages 分支（首次）
git checkout -b gh-pages

# 删除除 site/ 外的所有文件
git rm -rf .
git clean -fxd

# 移动 site/ 内容到根目录
mv site/* .
rm -rf site/

# 提交并推送
git add .
git commit -m "Deploy documentation"
git push origin gh-pages --force
```

#### 步骤 3：配置 GitHub Pages

1. 打开 GitHub 仓库设置
2. 进入「Pages」页面
3. Source 选择「gh-pages」分支
4. 点击「Save」

---

### 自定义域名（可选）

#### 步骤 1：在 docs/ 目录创建 CNAME 文件

```bash
# 创建 CNAME 文件
echo "docs.example.com" > docs/CNAME
```

#### 步骤 2：配置 DNS

在域名提供商添加 CNAME 记录：

| 类型 | 主机记录 | 记录值 |
|------|---------|--------|
| CNAME | docs | your-username.github.io |

#### 步骤 3：在 GitHub 设置自定义域名

1. 打开仓库设置 → Pages
2. Custom domain 输入：`docs.example.com`
3. 等待 DNS 检查通过
4. 启用「Enforce HTTPS」

---

## 5️⃣ 部署到 Netlify

### 步骤 1：注册 Netlify

访问 [netlify.com](https://www.netlify.com/) 注册账号。

---

### 步骤 2：连接 GitHub 仓库

1. 点击「New site from Git」
2. 选择 GitHub
3. 授权并选择仓库

---

### 步骤 3：配置构建设置

| 配置项 | 值 |
|--------|-----|
| **Build command** | `mkdocs build` |
| **Publish directory** | `site` |

---

### 步骤 4：部署

点击「Deploy site」，等待构建完成。

---

### 自定义域名

1. 进入 Site settings → Domain management
2. 点击「Add custom domain」
3. 输入域名并验证
4. 配置 DNS（按 Netlify 提示操作）

---

## 6️⃣ 部署到 Vercel

### 步骤 1：安装 Vercel CLI

```bash
npm install -g vercel
```

---

### 步骤 2：登录 Vercel

```bash
vercel login
```

---

### 步骤 3：部署项目

```bash
# 进入项目目录
cd config-template-hub

# 构建网站
mkdocs build

# 部署
vercel --prod ./site
```

---

### 步骤 4：自动化部署

创建 `vercel.json` 配置文件：

```json
{
  "buildCommand": "pip install mkdocs-material && mkdocs build",
  "outputDirectory": "site",
  "installCommand": "pip install mkdocs-material"
}
```

提交并推送后，Vercel 会自动部署。

---

## 7️⃣ CI/CD 自动化

### GitHub Actions 配置

创建 `.github/workflows/deploy.yml`：

```yaml
name: Deploy Documentation

on:
  push:
    branches:
      - main  # 或 master

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v3

      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.x'

      - name: Install dependencies
        run: |
          pip install mkdocs-material

      - name: Build documentation
        run: mkdocs build

      - name: Deploy to GitHub Pages
        uses: peaceiris/actions-gh-pages@v3
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}
          publish_dir: ./site
```

---

### 工作流程

1. 提交代码到 main 分支
2. GitHub Actions 自动运行
3. 构建并部署到 gh-pages
4. 网站自动更新

---

## 🔧 故障排查

### Q1：mkdocs serve 无法启动

**原因**：端口被占用

**解决方案**：
```bash
# 使用其他端口
mkdocs serve -a 127.0.0.1:8080

# 或查找并关闭占用进程
lsof -i :8000  # macOS/Linux
netstat -ano | findstr 8000  # Windows
```

---

### Q2：GitHub Pages 显示 404

**原因**：分支或目录配置错误

**解决方案**：
1. 检查 GitHub Pages 设置中的分支是否为 `gh-pages`
2. 确保根目录有 `index.html`
3. 等待几分钟让 DNS 生效

---

### Q3：样式丢失或 CSS 不加载

**原因**：base URL 配置错误

**解决方案**：
```yaml
# mkdocs.yml
site_url: https://your-username.github.io/config-template-hub/
```

---

### Q4：构建失败

**原因**：依赖未安装或版本不兼容

**解决方案**：
```bash
# 重新安装依赖
pip install --upgrade mkdocs-material

# 检查版本
pip show mkdocs-material
```

---

## 📚 相关资源

- [MkDocs 官方文档](https://www.mkdocs.org/)
- [Material for MkDocs](https://squidfunk.github.io/mkdocs-material/)
- [GitHub Pages 文档](https://docs.github.com/en/pages)
- [Netlify 文档](https://docs.netlify.com/)
- [Vercel 文档](https://vercel.com/docs)

---

## 🎉 部署检查清单

在部署前，确保完成以下检查：

- [ ] 所有 MD 文档无语法错误
- [ ] mkdocs.yml 配置正确
- [ ] 本地预览正常显示
- [ ] 构建无错误和警告
- [ ] 导航链接可访问
- [ ] 图片和资源正确加载
- [ ] 移动端显示正常
- [ ] 搜索功能正常

---

> **最后更新**：2025-12-19
