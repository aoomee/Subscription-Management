#!/usr/bin/env bash
# ============================================================
#  subman 服务器一键部署脚本（在服务器上运行一次即可）
#  用法：bash deploy.sh
#  说明：自动检查环境、拉代码、生成账号密码、启动、等就绪
# ============================================================
set -e

APP_DIR="${APP_DIR:-$HOME/subman}"
GIT_URL="https://github.com/aoomee/subman.git"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok()   { echo -e "${GREEN}[✓]${NC} $1"; }
info() { echo -e "${YELLOW}[•]${NC} $1"; }
fail() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

cat <<'EOF'
==============================================
   subman 一键部署脚本
==============================================
EOF

# ---------- 1. 检查环境 ----------
command -v docker >/dev/null 2>&1 || fail "未安装 Docker。请先安装 Docker 后再运行本脚本。"
docker compose version >/dev/null 2>&1 || fail "Docker Compose 版本过低，请升级到 v2 以上。"
ok "Docker 环境正常"

# ---------- 2. 拉取代码 ----------
if [ -d "$APP_DIR/.git" ]; then
  info "更新代码..."
  git -C "$APP_DIR" pull --ff-only || true
else
  info "首次部署，克隆代码..."
  command -v git >/dev/null 2>&1 || fail "未安装 git。请先安装 git。"
  git clone "$GIT_URL" "$APP_DIR"
fi
cd "$APP_DIR"
ok "代码就绪: $APP_DIR"

# ---------- 3. 生成 .env（首次） ----------
if [ ! -f .env ]; then
  info "首次部署，自动生成 .env 和安全配置..."
  cp .env.production.example .env
  ADMIN_PASSWORD=$(openssl rand -base64 12 | tr -d '=/+' | head -c 12)
  SESSION_SECRET=$(openssl rand -hex 32)
  # 先删掉模板里的注释占位行，再把真实密码/密钥追加进 .env（保证一定生效）
  sed -i '/^# *ADMIN_PASSWORD=/d; /^ADMIN_PASSWORD=/d' .env
  sed -i '/^# *SESSION_SECRET=/d; /^SESSION_SECRET=/d' .env
  echo "ADMIN_PASSWORD=$ADMIN_PASSWORD" >> .env
  echo "SESSION_SECRET=$SESSION_SECRET" >> .env
  echo ""
  echo "=============================================="
  echo "  请务必记下以下登录信息："
  echo "  账号: ${YELLOW}admin${NC}"
  echo "  密码: ${YELLOW}$ADMIN_PASSWORD${NC}"
  echo "=============================================="
else
  info "使用已有 .env（如需修改账号密码请编辑 $APP_DIR/.env）"
fi

# ---------- 4. 启动 ----------
info "启动容器（首次会自动拉取镜像，可能需要几分钟）..."
docker compose up -d

# ---------- 5. 等待就绪 ----------
info "等待服务就绪..."
for i in $(seq 1 60); do
  if curl -sf http://localhost:3001/api/health >/dev/null 2>&1; then
    IP=$(hostname -I 2>/dev/null | awk '{print $1}')
    echo ""
    echo "=============================================="
    echo -e "  ${GREEN}部署成功！${NC}"
    echo "  访问地址: http://${IP:-你的服务器IP}:3001"
    echo "  账号: admin   密码: $ADMIN_PASSWORD（如本次自动生成）"
    echo "=============================================="
    exit 0
  fi
  sleep 2
done
fail "服务 120 秒内未就绪。请执行: docker compose logs subscription-manager 查看日志。"
