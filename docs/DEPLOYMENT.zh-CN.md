# 部署指南（Docker Compose）

本文档详细说明如何通过 **Docker Compose** 部署本应用（前端 + 后端一体化镜像）。

---

## 1. 架构说明

应用是一个**单体容器**，同时包含：

- **前端**：Vite + React 构建产物（`dist/`），由 Express 静态托管
- **后端**：Express API（`server/`），端口 **3001**
- **数据库**：SQLite（better-sqlite3），文件存于 `/app/data/database.sqlite`

容器只暴露 **一个端口**，前端和后端同源，无需额外跨域配置。

```
浏览器 ──▶ :3001 ──▶ Express
                        ├── 静态前端 (/)
                        ├── API (/api/*)
                        └── SQLite (/app/data/database.sqlite)
```

---

## 2. 前置条件

| 软件 | 版本要求 | 验证命令 |
|------|----------|----------|
| Docker | ≥ 20.10 | `docker --version` |
| Docker Compose | ≥ 2.20 | `docker compose version` |

> 旧版 `docker-compose`（独立二进制）也可用，把命令换成 `docker-compose` 即可。

---

## 3. 获取代码

```bash
git clone https://github.com/aoomee/subman.git
cd subman
```

---

## 4. 配置环境变量（`.env`）

在项目根目录创建 `.env` 文件（**该文件会被 `.dockerignore` 排除，不会打进镜像，也不会提交到 git**）：

```bash
cp .env.production.example .env
```

然后编辑 `.env`，**至少**要设置以下几项：

```bash
# ============ 必填 ============
# 管理员账号（默认 admin）
ADMIN_USERNAME=admin

# 管理员密码 —— 二选一：
# 方式 A：明文密码（首次启动自动生成哈希）
ADMIN_PASSWORD=换成你的强密码
# 方式 B（推荐）：预生成 bcrypt 哈希（避免明文出现在进程环境变量里）
# ADMIN_PASSWORD_HASH=$2a$12$....

# 会话密钥 —— 必须设置！否则重启后所有登录状态失效
SESSION_SECRET=换成一段足够长的随机字符串

# ============ 可选 ============
# 对外端口（默认 3001）
PORT=3001

# 基础货币（默认 CNY）：USD/EUR/GBP/CNY/JPY/CAD/AUD/TRY/HKD
BASE_CURRENCY=CNY

# 天行数据汇率 API Key（不填则用内置汇率，不实时更新）
# https://www.tianapi.com/
# TIANAPI_KEY=

# Telegram 通知机器人 Token（不填则无 Telegram 通知）
# https://t.me/botfather
# TELEGRAM_BOT_TOKEN=

# 邮件/SMTP（不填则邮件通知不可用）
# EMAIL_HOST=smtp.example.com
# EMAIL_PORT=587
# EMAIL_SECURE=false
# EMAIL_USER=user@example.com
# EMAIL_PASSWORD=secret
# EMAIL_FROM=Subscription Manager <no-reply@example.com>

# CORS 白名单（逗号分隔；不填则允许任意来源，生产环境建议填写）
# CORS_ORIGIN=https://sub.yourapp.com

# 反向代理时信任代理层数（默认生产环境=1，一般不用改）
# TRUST_PROXY=1
```

### 4.1 生成安全随机值（推荐用命令生成，别手打）

```bash
# 生成 SESSION_SECRET（32 字节 hex）
openssl rand -hex 32

# 生成 ADMIN_PASSWORD_HASH（bcrypt cost=12）
# 先装依赖：cd server && npm install
node -e 'const b=require("bcryptjs");console.log(b.hashSync("你的密码",12))'
```

> **生产安全门禁**：容器启动时若 `NODE_ENV=production` 且**未设置** `ADMIN_PASSWORD`/`ADMIN_PASSWORD_HASH` 或 `SESSION_SECRET`，会**拒绝启动**（防止用默认 `admin/admin` 裸奔）。

---

## 4.2 发布你的美化镜像到 GHCR

镜像里装的**就是你自己美化后的项目**（绿色主题 + 中文）。发布后 `docker-compose.yml` 直接从 GHCR 拉取。

### 方式 1：CI 自动发布（推荐，零操作）

`.github/workflows/docker-build.yml` 会在以下时机自动构建并推送 `ghcr.io/aoomee/subman`：

| 触发 | 推送的 tag |
|------|-----------|
| push 到 `main` | `latest`、`main`、`<短sha>` |
| 打 tag `v*`（如 `v1.2.0`） | `latest`、`v1.2.0`、`<短sha>` |
| Actions 手动触发（Run workflow） | `latest`、`<短sha>` |

构建产物：`linux/amd64` + `linux/arm64` 双架构。**只要你 push 到 main，CI 就会自动把美化版构建成镜像上传，无需手动操作。**

查看构建状态 / 手动触发：

```bash
# 打开 Actions 页面查看构建日志
open https://github.com/aoomee/subman/actions
# 手动触发：Actions → Build and Push Docker Image → Run workflow
```

### 方式 2：手动构建上传（不用 CI 时）

```bash
# 1. 登录 GHCR（Personal Access Token，权限需含 write:packages）
echo $CR_PAT | docker login ghcr.io -u aoomee --password-stdin

# 2. 在仓库根目录构建 + 推送
cd subman
docker build -t ghcr.io/aoomee/subman:latest .
docker push ghcr.io/aoomee/subman:latest
```

### ⚠️ 重要：把 GHCR 包设为 Public

GitHub 容器镜像默认是**私有**的，私有包在部署服务器上拉取会因未登录而失败。发布后请设置：

1. 打开 https://github.com/users/aoomee/packages/container/package/subman
2. 右侧 **Package settings** → **Change visibility** → 选 **Public**
3. 确认（Public 包任何人可拉取，无需 token）

---

## 5. 启动服务

仓库的 `docker-compose.yml` **默认从 GHCR 拉取你自己的美化镜像**（`ghcr.io/aoomee/subman:latest`，由 CI 自动构建上传，含绿色主题 + 中文），无需在本机编译。

### 方式 A：从 GHCR 拉取（默认，推荐）

```bash
docker compose up -d
```

> 前提：镜像已发布到 GHCR（见 4.2），且 GHCR 包已设为 **Public**（否则拉取需登录）。

### 方式 B：从源码本地构建（备选）

想跳过 GHCR、直接本地编译，编辑 `docker-compose.yml`：

```yaml
services:
  subscription-manager:
    # image: ghcr.io/aoomee/subman:latest   ← 注释掉这行
    build:                                   ← 取消注释 build 段
      context: .
      dockerfile: Dockerfile
      image: subscription-manager:local
```

然后：

```bash
docker compose up -d --build
```

构建过程：
1. `frontend-builder` 阶段：`npm ci` + `vite build` 打包前端
2. `backend-builder` 阶段：`npm ci --omit=dev` 安装后端依赖（含 better-sqlite3 原生编译）
3. `production` 阶段：合并前端产物 + 后端代码，以非 root 用户 `nodeuser` 运行

### 5.1 首次启动流程

1. 拉取/构建镜像
2. 创建数据目录并初始化 SQLite 数据库（自动建表 + 迁移 + 创建管理员）
3. 启动 Express，监听 3001
4. 健康检查通过后容器进入 `healthy` 状态

```bash
# 查看启动状态
docker compose ps

# 查看日志（初始化过程）
docker compose logs -f
```

### 5.2 访问

打开浏览器访问：

```
http://服务器IP:3001
```

首次使用用 `.env` 里的 `ADMIN_USERNAME` / `ADMIN_PASSWORD` 登录。

---

## 6. 常用运维命令

```bash
# 查看状态
docker compose ps

# 实时日志
docker compose logs -f subscription-manager

# 最近 100 行日志
docker compose logs --tail=100 subscription-manager

# 重启
docker compose restart

# 停止（保留数据卷）
docker compose down

# 停止并删除数据卷（⚠️ 会清空数据！）
docker compose down -v

# 进入容器调试
docker compose exec subscription-manager sh

# 查看健康状态
docker inspect --format='{{.State.Health.Status}}' subscription-manager
```

---

## 7. 升级到新版本

```bash
# 拉最新代码（触发 CI 重新构建并上传最新镜像）
git pull

# 方式 A（默认，GHCR）：拉取最新镜像并滚动更新
docker compose pull
docker compose up -d

# 方式 B（本地构建）：重新构建镜像
docker compose up -d --build

# 清理旧镜像
docker image prune -f
```

> 升级不会动数据卷，数据库会自动执行增量迁移（`server/db/migrations.js`）。

---

## 8. 数据备份与恢复

SQLite 是**单文件数据库**，备份 = 备份 `database.sqlite` 文件。

### 8.1 手动备份

```bash
# 停服务（避免写库时备份不一致）
docker compose stop

# 从数据卷导出备份文件
docker run --rm -v subman_subscription-data:/data -v $PWD:/backup alpine sh -c 'cp /data/database.sqlite /backup/database-$(date +%F).sqlite'

docker compose start
```

> 提示：数据卷实际名字取决于项目目录名，用 `docker volume ls | grep subscription-data` 确认。

### 8.2 定时自动备份（crontab 示例，每天 03:00）

```bash
crontab -e
```

```
0 3 * * * docker run --rm -v subman_subscription-data:/data -v /srv/backups/subman:/backup alpine sh -c 'cp /data/database.sqlite /backup/database-$(date +\%F).sqlite'
```

### 8.3 恢复

```bash
docker compose stop

# 把备份文件放回数据卷
docker run --rm -v subman_subscription-data:/data -v $PWD:/backup alpine sh -c 'cp /backup/database-2024-01-01.sqlite /data/database.sqlite'

docker compose start
```

---

## 9. 反向代理 + HTTPS（推荐生产使用）

不要直接暴露 3001 端口，用 Nginx/Caddy 反代并启用 HTTPS。

### 9.1 Nginx 示例

```nginx
server {
    listen 80;
    server_name sub.example.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl http2;
    server_name sub.example.com;

    ssl_certificate     /etc/nginx/ssl/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/privkey.pem;

    # 关键：传递原始协议，让应用识别 HTTPS（session cookie secure）
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header Host $host;

    location / {
        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
    }
}
```

> 应用默认 `TRUST_PROXY=1`，配合 `X-Forwarded-Proto` 即可正确签发/校验 secure cookie。

### 9.2 Caddy（自动 HTTPS，最简单）

```caddy
sub.example.com {
    reverse_proxy 127.0.0.1:3001
}
```

Caddy 自动申请/续期 Let's Encrypt 证书。此时建议在 `.env` 设置：

```
CORS_ORIGIN=https://sub.example.com
SESSION_COOKIE_SECURE=true
```

---

## 10. 健康检查说明

- 应用暴露公开端点 `GET /api/health`（无需登录），返回 200 表示健康。
- Compose 与 Dockerfile 均配置了 healthcheck，每 30s 检查一次，3 次失败标记 `unhealthy`。

手动验证：

```bash
curl http://localhost:3001/api/health
# {"message":"Subscription Management Backend is running!","status":"healthy"}
```

---

## 11. 常见问题排查

### 11.1 容器一直 unhealthy / 健康检查失败

```bash
docker compose logs subscription-manager
```

- 确认容器内监听 3001（`PORT=3001` 已在 compose 里固定）。
- 若数据库初始化失败会直接退出，看日志里 `Database initialization failed`。

### 11.2 启动即退出（Exit 1）

大概率是**生产安全门禁**拦截：

```
[ERROR] NODE_ENV=production requires ADMIN_PASSWORD or ADMIN_PASSWORD_HASH
[ERROR] NODE_ENV=production requires SESSION_SECRET
```

→ 检查 `.env` 是否完整设置，然后 `docker compose up -d`（重新读取 env）。

### 11.3 登录提示密码错误 / 忘记密码

- 初始密码来自 `.env` 的 `ADMIN_PASSWORD` 或 `ADMIN_PASSWORD_HASH`。
- 注意：改 `.env` 不会覆盖已存在的用户密码；需要进容器重置哈希。

```bash
docker compose exec subscription-manager node -e 'const b=require("bcryptjs");const D=require("better-sqlite3");const db=new D("/app/data/database.sqlite");db.prepare("UPDATE users SET password_hash=? WHERE username=?").run(b.hashSync("新密码",12),"admin");console.log("done")'
```

### 11.4 端口被占用

```bash
# 改对外端口
PORT=8080 docker compose up -d
# 访问 http://服务器IP:8080
```

### 11.5 数据库被锁 / SQLITE_BUSY

- SQLite 单写者：不要对数据卷做并发写操作。
- 备份时若报 busy，先 `docker compose stop` 再备份。

### 11.6 重启后登录状态丢失

- 确认 `.env` 里设置了**固定** `SESSION_SECRET`（未设置时每次启动随机生成，导致会话失效）。

### 11.7 容器以非 root 运行，数据卷权限问题

- 镜像内已 `chown` `/app/data` 给 `nodeuser(1001)`。若用绑定挂载（`./data:/app/data`），宿主目录需：

```bash
mkdir -p data && chown 1001:1001 data
```

### 11.8 拉取 GHCR 镜像失败 / denied

- 先确认 GHCR 包已设为 **Public**（见 4.2）。
- 私有包需先 `docker login ghcr.io -u aoomee` 再拉取。
- 镜像可能还没构建：检查 Actions 是否成功，或改用本地 build。

---

## 12. 安全清单（部署前逐项确认）

- [ ] `ADMIN_PASSWORD` / `ADMIN_PASSWORD_HASH` 已设置（不是默认 `admin`）
- [ ] `SESSION_SECRET` 已设置为随机长字符串
- [ ] 已通过反向代理启用 HTTPS
- [ ] 生产环境配置了 `CORS_ORIGIN`（限制跨域来源）
- [ ] 不直接对外暴露 3001 端口（仅本机/内网监听）
- [ ] 已配置定时备份 SQLite 数据卷
- [ ] 容器镜像来自可信来源（本地构建或 `ghcr.io/aoomee/subman`）

---

## 13. 相关文档

- 环境变量完整清单：`.env.production.example`
- API 文档：`docs/API_DOCUMENTATION.md`
- 认证说明：`docs/AUTHENTICATION.md`
- 后端架构：`docs/BACKEND_ARCHITECTURE.md`

---

## 14. 部署验证清单（从零到可用的完整步骤）

照着下面的步骤从零部署，**每步确认 ✓ 再进入下一步**。

### 阶段 1：仓库侧准备

- [ ] main 分支代码是最终美化版（绿色主题 + 中文）
- [ ] 镜像已发布：`ghcr.io/aoomee/subman:latest` 存在（Actions 构建成功）
      - 检查构建：https://github.com/aoomee/subman/actions
- [ ] GHCR 包已设为 **Public**（https://github.com/users/aoomee/packages/container/package/subman）

### 阶段 2：服务器准备

- [ ] Docker ≥ 20.10：`docker --version`
- [ ] Docker Compose ≥ 2.20：`docker compose version`
- [ ] 已放行防火墙端口 3001（或反代端口 443/80）
- [ ] 磁盘空间充足（镜像约 200MB+，数据量看订阅量）

### 阶段 3：部署操作

- [ ] `git clone https://github.com/aoomee/subman.git && cd subman`
- [ ] `cp .env.production.example .env`
- [ ] `.env` 已设置 `ADMIN_PASSWORD`（或 `ADMIN_PASSWORD_HASH`）
- [ ] `.env` 已设置 `SESSION_SECRET`（用 `openssl rand -hex 32` 生成）
- [ ] （可选）`.env` 已设置 `CORS_ORIGIN`（有域名/反代时）
- [ ] `docker compose up -d`

### 阶段 4：启动验证

- [ ] `docker compose ps` 显示 `Up` 且状态为 `(healthy)`
- [ ] `curl http://localhost:3001/api/health` 返回 `{"message":"...","status":"healthy"}`
- [ ] 浏览器访问 `http://服务器IP:3001`，页面正常加载（绿色主题）
- [ ] 用 `ADMIN_USERNAME` / `ADMIN_PASSWORD` 能成功登录
- [ ] 日志无 ERROR：`docker compose logs --tail=100 subscription-manager`

### 阶段 5：收尾加固

- [ ] 已配置反向代理 + HTTPS（见第 9 章）
- [ ] 已配置定时备份（见 8.2）
- [ ] 重启一次服务，确认登录状态仍有效（验证 `SESSION_SECRET` 固定生效）
- [ ] 已把 `ADMIN_PASSWORD` 换成不可猜测的强密码
