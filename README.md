# SubMan 订阅管家 📊

[简体中文](README.md) | [English](README.en.md)

一款轻量、现代的**订阅服务管理**工具，帮你把 Netflix、Spotify、云服务等所有订阅统一管理起来，自动统计每月/每年花费、提前提醒到期续费，花得明明白白。

✅ 中文界面 · 🔒 本地存储 · 🐳 一键 Docker 部署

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

## 🚀 快速开始

推荐使用 Docker，一条命令即可启动（自动拉取镜像，免编译）：

```bash
docker run -d \
  --name subman \
  -e NODE_ENV=production \
  -e SESSION_SECRET=请换成随机密钥 \
  -e ADMIN_USERNAME=admin \
  -e ADMIN_PASSWORD=请换成你的密码 \
  -v subman-data:/app/data \
  -p 3001:3001 \
  ghcr.io/aoomee/subman:latest
```

启动后访问 `http://你的服务器IP:3001` 即可使用。

> 📖 详细中文部署文档（含 .env 配置、HTTPS 反向代理、备份恢复、常见问题）：[docs/DEPLOYMENT.zh-CN.md](docs/DEPLOYMENT.zh-CN.md)

## 🛠 技术栈

| 部分 | 技术 |
|------|------|
| 前端 | React 18 · TypeScript · Vite · Tailwind CSS |
| 后端 | Node.js · Express 5 · SQLite |
| 部署 | Docker · Docker Compose · GitHub Actions |

## 📄 开源协议

[MIT](LICENSE)
