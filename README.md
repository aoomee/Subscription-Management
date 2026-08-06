# SubMan 订阅管家 📊

[简体中文](README.md) | [English](README.en.md)

一款轻量、现代的**订阅服务管理**工具，帮你把 Netflix、Spotify、云服务等所有订阅统一管理起来，自动统计每月/每年花费、提前提醒到期续费，花得明明白白。

✅ 中文界面 · 🔒 本地存储 · 🐳 一键 Docker 部署

---

## ✨ 功能亮点

- 📋 **订阅管理** — 新增 / 编辑 / 续费 / 删除，全生命周期管理
- 💰 **智能仪表盘** — 月度、年度花费统计 + 即将到期提醒
- 📊 **报表分析** — 趋势图、分类统计，消费一目了然
- 🌍 **多币种支持** — 支持 9 种货币，汇率自动更新
- 🔔 **到期通知** — Telegram / 邮件提醒，不再被悄悄扣费
- 🌙 **深色模式** — 浅色 / 深色 / 跟随系统切换
- 🔒 **本地优先** — 数据存在自己的 SQLite，隐私安全

## 📸 界面预览

![仪表盘](docs/images/dashboard.png)
![订阅管理](docs/images/subscriptions.png)
![月度花费](docs/images/monthly-expense.png)
![报表分析](docs/images/reports.png)

## 🚀 部署教程

### 方式一：一键脚本（推荐，最简单）

在服务器上执行**一条命令**，自动完成：检查环境 → 下载代码 → 生成账号密码 → 启动 → 输出访问地址。

```bash
curl -sSL https://raw.githubusercontent.com/aoomee/subman/main/deploy.sh -o deploy.sh && bash deploy.sh
```

脚本会自动帮你：

1. 检查服务器是否已安装 Docker 和 Docker Compose
2. 下载项目代码到 `~/subman`
3. **自动生成**管理员密码和会话密钥（写入 `.env`）
4. 启动容器并等待服务就绪
5. 最后输出 **访问地址、账号、密码**（请务必记下！）

> 💡 以后想升级到最新版？重新运行一次 `cd ~/subman && bash deploy.sh` 即可，自动拉取更新并重启。

### 方式二：Docker Compose 手动搭建

适合想自己掌控每一步、或需要自定义配置的用户。

**第 1 步：准备服务器**（需安装 Docker 与 Docker Compose v2）

**第 2 步：下载代码**

```bash
git clone https://github.com/aoomee/subman.git
cd subman
```

**第 3 步：创建配置文件 `.env`**

```bash
cp .env.production.example .env
```

然后编辑 `.env`，**至少**填写以下三项：

```bash
# 管理员账号
ADMIN_USERNAME=admin

# 管理员密码（首次启动用）
ADMIN_PASSWORD=换成你自己的强密码

# 会话密钥（必填！可用命令生成：openssl rand -hex 32）
SESSION_SECRET=换成随机生成的密钥
```

**第 4 步：启动**

```bash
docker compose up -d
```

首次启动会自动从 `ghcr.io/aoomee/subman:latest` 下载镜像（约 3~5 分钟）。

**第 5 步：访问**

浏览器打开 `http://你的服务器IP:3001`，用上面设置的账号密码登录即可。

**常用命令：**

```bash
docker compose logs -f                              # 查看运行日志
docker compose restart                              # 重启服务
docker compose pull && docker compose up -d         # 更新到最新版
docker compose down                                 # 停止并删除容器（数据保留）
```

**可选配置**（在 `.env` 里取消注释并填写）：

| 配置项 | 说明 |
|--------|------|
| `PORT=3001` | 对外访问端口（默认 3001）|
| `BASE_CURRENCY=CNY` | 默认币种，支持 USD / EUR / GBP / CNY / JPY / CAD / AUD / TRY / HKD |
| `TIANAPI_KEY=xxx` | 天行数据 API 密钥，用于实时汇率（可选，不填则用内置汇率）|
| `TELEGRAM_BOT_TOKEN=xxx` | Telegram 机器人 Token，用于到期通知（可选）|
| `EMAIL_HOST` 等 | 邮件 SMTP 配置，用于邮件通知（可选）|

## 🛠 技术栈

| 部分 | 技术 |
|------|------|
| 前端 | React 18 · TypeScript · Vite · Tailwind CSS |
| 后端 | Node.js · Express 5 · SQLite |
| 部署 | Docker · Docker Compose · GitHub Actions |

## 📄 开源协议

[MIT](LICENSE)
