# Subscription Manager

A modern subscription management system that helps users easily manage and track expenses and renewals for various subscription services.

## 📸 Interface Preview

![Dashboard](docs/images/dashboard.png)
![Subscription Management](docs/images/subscriptions.png)
![Payment History](docs/images/subscriptions-payments.png)
![Monthly Expenses](docs/images/monthly-expense.png)
![Expense Reports](docs/images/reports.png)
![Dark Theme](docs/images/reports-dark.png)

## 🌟 Features

- **Smart Subscription Management** - Full lifecycle management with automatic/manual renewal
- **Multi-currency Support** - 7+ major currencies with real-time exchange rate updates
- **Expense Analysis Reports** - Powerful data analysis and visualization
- **Responsive Design** - Desktop and mobile friendly
- **Local-first** - SQLite-based local data storage for privacy
- **Docker Deployment** - One-click deployment, ready out of the box

## 🚀 Quick Start (Docker)

```bash
docker run -d \
  --name subman \
  -e NODE_ENV=production \
  -e SESSION_SECRET=your_random_secret \
  -e ADMIN_USERNAME=admin \
  -e ADMIN_PASSWORD=your_secure_password \
  -v subman-data:/app/data \
  -p 3001:3001 \
  ghcr.io/aoomee/subman:latest
```

Access `http://your-server-ip:3001`.

> 📘 Full deployment guide: [docs/DEPLOYMENT.zh-CN.md](docs/DEPLOYMENT.zh-CN.md) (Chinese)

## 📄 License

MIT License
