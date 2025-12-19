# Docker 环境配置合集

## 📌 适用场景

本页面汇总了 Docker 容器化开发环境配置，包括：

- **Docker Compose 配置**：多容器编排、环境隔离
- **开发环境容器化**：Node.js、Python、数据库等
- **代理配置**：容器内网络加速
- **跨平台部署**：统一开发/生产环境

---

## 🎯 核心配置清单

| 配置项 | 功能说明 | 模板文件 | 详细文档 |
|--------|---------|---------|---------|
| Docker Compose | 多容器编排、服务定义 | [docker-compose-config.yml](../../templates/docker/docker-compose-config.yml) | [查看详情](#docker-compose-配置) |
| Dockerfile | 自定义镜像构建 | [见下方代码块](#dockerfile-模板) | [查看详情](#dockerfile-模板) |
| Docker 代理配置 | 镜像拉取加速、容器内代理 | [见下方代码块](#docker-代理配置) | [查看详情](#docker-代理配置) |

---

## 1️⃣ Docker Compose 配置

### 适用场景

- 多服务协同开发（前端 + 后端 + 数据库）
- 一键启动完整开发环境
- 统一团队开发环境

### 配置内容

```yaml
# ================================
# Docker Compose 配置示例
# 位置：项目根目录 docker-compose.yml
# ================================

version: "3.8"

services:
  # Node.js 应用服务
  app:
    image: node:20-alpine
    container_name: my-app
    working_dir: /app
    volumes:
      - .:/app
      - /app/node_modules  # 避免覆盖 node_modules
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
      - HTTP_PROXY=http://host.docker.internal:7890  # 使用宿主机代理
      - HTTPS_PROXY=http://host.docker.internal:7890
    command: npm run dev
    depends_on:
      - db
      - redis

  # PostgreSQL 数据库
  db:
    image: postgres:15-alpine
    container_name: my-postgres
    ports:
      - "5432:5432"
    environment:
      - POSTGRES_USER=admin
      - POSTGRES_PASSWORD=password
      - POSTGRES_DB=mydb
    volumes:
      - postgres_data:/var/lib/postgresql/data

  # Redis 缓存
  redis:
    image: redis:7-alpine
    container_name: my-redis
    ports:
      - "6379:6379"
    command: redis-server --appendonly yes
    volumes:
      - redis_data:/data

  # Nginx 反向代理
  nginx:
    image: nginx:alpine
    container_name: my-nginx
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./public:/usr/share/nginx/html:ro
    depends_on:
      - app

# 数据卷定义
volumes:
  postgres_data:
  redis_data:

# 网络定义（可选）
networks:
  default:
    name: my-network
```

### 使用步骤

#### 步骤 1：创建配置文件

```bash
# 在项目根目录创建 docker-compose.yml
nano docker-compose.yml
# 粘贴上述配置内容
```

#### 步骤 2：启动所有服务

```bash
# 启动所有容器（后台运行）
docker-compose up -d

# 查看日志
docker-compose logs -f

# 查看运行状态
docker-compose ps
```

#### 步骤 3：进入容器调试

```bash
# 进入 app 容器
docker-compose exec app sh

# 在容器内运行命令
docker-compose exec app npm install
docker-compose exec app npm test
```

#### 步骤 4：停止和清理

```bash
# 停止所有容器
docker-compose stop

# 停止并删除容器
docker-compose down

# 删除容器和数据卷
docker-compose down -v
```

### 验证配置

```bash
# 检查容器状态
docker-compose ps

# 测试应用访问
curl http://localhost:3000

# 测试数据库连接
docker-compose exec db psql -U admin -d mydb -c "SELECT version();"
```

---

## 2️⃣ Dockerfile 模板

### 适用场景

- 自定义镜像构建
- 打包应用为 Docker 镜像
- 生产环境部署

### Node.js 应用 Dockerfile

```dockerfile
# ================================
# Node.js 应用 Dockerfile
# 多阶段构建，减少镜像体积
# ================================

# 构建阶段
FROM node:20-alpine AS builder

WORKDIR /app

# 复制依赖文件
COPY package*.json ./

# 安装依赖（生产环境）
RUN npm ci --only=production

# 复制源代码
COPY . .

# 构建应用（如果需要）
RUN npm run build

# 运行阶段
FROM node:20-alpine

WORKDIR /app

# 复制构建产物和依赖
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./

# 设置环境变量
ENV NODE_ENV=production
ENV PORT=3000

# 暴露端口
EXPOSE 3000

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1))"

# 启动应用
CMD ["node", "dist/index.js"]
```

### Python 应用 Dockerfile

```dockerfile
# ================================
# Python 应用 Dockerfile
# ================================

FROM python:3.11-slim

WORKDIR /app

# 安装系统依赖
RUN apt-get update && apt-get install -y \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# 复制依赖文件
COPY requirements.txt .

# 安装 Python 依赖
RUN pip install --no-cache-dir -r requirements.txt

# 复制应用代码
COPY . .

# 设置环境变量
ENV PYTHONUNBUFFERED=1

# 暴露端口
EXPOSE 8000

# 启动应用
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### 使用步骤

```bash
# 构建镜像
docker build -t my-app:latest .

# 运行容器
docker run -d -p 3000:3000 --name my-app my-app:latest

# 查看日志
docker logs -f my-app

# 进入容器
docker exec -it my-app sh
```

---

## 3️⃣ Docker 代理配置

### 适用场景

- 加速镜像拉取（使用国内镜像源）
- 容器内访问国外资源（通过宿主机代理）
- CI/CD 环境配置

### Docker 守护进程代理配置

#### Linux 系统

```bash
# 创建配置目录
sudo mkdir -p /etc/systemd/system/docker.service.d

# 创建代理配置文件
sudo nano /etc/systemd/system/docker.service.d/http-proxy.conf
```

添加以下内容：

```ini
[Service]
Environment="HTTP_PROXY=http://127.0.0.1:7890"
Environment="HTTPS_PROXY=http://127.0.0.1:7890"
Environment="NO_PROXY=localhost,127.0.0.1,docker.io"
```

重启 Docker：

```bash
sudo systemctl daemon-reload
sudo systemctl restart docker
```

#### macOS/Windows Docker Desktop

1. 打开 Docker Desktop
2. Settings → Resources → Proxies
3. 启用 Manual proxy configuration
4. 填入代理地址：`http://127.0.0.1:7890`

### 容器内代理配置

#### 方法 1：环境变量（推荐）

```yaml
# docker-compose.yml
services:
  app:
    environment:
      - HTTP_PROXY=http://host.docker.internal:7890
      - HTTPS_PROXY=http://host.docker.internal:7890
```

```bash
# docker run 命令
docker run -e HTTP_PROXY=http://host.docker.internal:7890 \
           -e HTTPS_PROXY=http://host.docker.internal:7890 \
           my-app
```

#### 方法 2：构建时传递参数

```dockerfile
# Dockerfile
ARG HTTP_PROXY
ARG HTTPS_PROXY

RUN npm install
```

```bash
# 构建时传递代理参数
docker build \
  --build-arg HTTP_PROXY=http://127.0.0.1:7890 \
  --build-arg HTTPS_PROXY=http://127.0.0.1:7890 \
  -t my-app .
```

### 国内镜像源配置

```bash
# 编辑 Docker 配置文件
# Linux: /etc/docker/daemon.json
# macOS/Windows: Docker Desktop → Settings → Docker Engine

{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://mirror.ccs.tencentyun.com",
    "https://hub-mirror.c.163.com"
  ]
}
```

重启 Docker 后生效。

---

## 4️⃣ 跨平台开发环境

### 适用场景

- 团队成员使用不同操作系统
- 统一开发环境配置
- 避免"在我机器上能运行"问题

### 配置内容

```yaml
# ================================
# 跨平台开发环境 docker-compose.yml
# ================================

version: "3.8"

services:
  # 开发容器
  dev:
    build:
      context: .
      dockerfile: Dockerfile.dev
    volumes:
      - .:/workspace
      - /workspace/node_modules
    ports:
      - "3000:3000"
      - "5173:5173"  # Vite 开发服务器
    environment:
      - NODE_ENV=development
    command: npm run dev
    stdin_open: true
    tty: true
```

```dockerfile
# Dockerfile.dev
FROM node:20-alpine

# 安装开发工具
RUN apk add --no-cache \
    git \
    openssh \
    bash \
    curl

# 安装全局工具
RUN npm install -g pnpm typescript vite

WORKDIR /workspace

CMD ["sh"]
```

### 使用步骤

```bash
# 构建并启动开发环境
docker-compose up -d

# 进入开发容器
docker-compose exec dev sh

# 在容器内开发
npm install
npm run dev
```

---

## 🔧 常见问题

### Q1：容器无法访问宿主机代理

**原因**：容器网络隔离

**解决方案**：
```yaml
# 使用 host.docker.internal（macOS/Windows）
HTTP_PROXY: http://host.docker.internal:7890

# Linux 使用宿主机 IP
HTTP_PROXY: http://172.17.0.1:7890
# 或使用 host 网络模式
network_mode: host
```

### Q2：镜像拉取速度慢

**原因**：网络问题或默认源速度慢

**解决方案**：
```bash
# 使用国内镜像源（见上方配置）
# 或使用代理拉取
docker pull --network host image:tag
```

### Q3：容器内文件权限问题

**原因**：宿主机和容器用户 UID 不匹配

**解决方案**：
```yaml
# docker-compose.yml
services:
  app:
    user: "${UID}:${GID}"  # 使用宿主机用户

# 或在 Dockerfile 中创建同 UID 用户
RUN adduser -D -u 1000 appuser
USER appuser
```

### Q4：Docker 占用磁盘空间过大

**原因**：未清理的镜像、容器、数据卷

**解决方案**：
```bash
# 清理未使用的镜像
docker image prune -a

# 清理未使用的容器
docker container prune

# 清理未使用的数据卷
docker volume prune

# 一键清理所有未使用资源
docker system prune -a --volumes
```

---

## 📚 相关文档

- [Windows 环境配置](windows.md)
- [Linux 环境配置](linux.md)
- [macOS 环境配置](macos.md)
- [模板使用说明](../guide/usage.md)

---

> **最后更新**：2025-12-19
> **适用版本**：Docker 24.0+、Docker Compose 2.0+
