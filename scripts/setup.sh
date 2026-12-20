
#!/bin/bash

# Automated DevOps Server Setup Script

set -euo pipefail

export LC_ALL=C

# Project configuration
APP_USER="webapp"
APP_DIR="/opt/webapp"
CONFIG_DIR="/etc/webapp"
LOG_DIR="/var/log/webapp"

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Display timestamped setup messages
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# Report unexpected errors
trap 'echo "ERROR: Setup failed at line $LINENO" >&2' ERR

# Check root privileges
if [ "$EUID" -ne 0 ]; then
    echo "Please run this script using sudo."
    exit 1
fi

# Check required project files
for file in \
    app/app.py \
    app/requirements.txt \
    configs/.env.example \
    configs/webapp.service \
    configs/nginx.conf \
    configs/webapp-monitor.cron \
    scripts/monitor.sh
do
    if [ ! -f "$PROJECT_DIR/$file" ]; then
        echo "ERROR: Missing project file: $file"
        exit 1
    fi
done

log_message "========== Server Setup Started =========="

# Step 1: Install required packages
log_message "Installing required packages"

apt-get update

DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 install -y \
    python3 \
    python3-pip \
    python3-venv \
    nginx \
    git \
    curl \
    ufw \
    openssh-server \
    sysstat \
    procps \
    cron \
    dnsutils
# Step 2: Create dedicated service user
log_message "Configuring service user"

if ! id "$APP_USER" >/dev/null 2>&1; then
    useradd --system \
        --user-group \
        --no-create-home \
        --shell /usr/sbin/nologin \
        "$APP_USER"
fi

# Step 3: Create required directories
log_message "Creating application directories"

install -d -o root -g "$APP_USER" -m 750 "$APP_DIR"
install -d -o root -g "$APP_USER" -m 750 "$CONFIG_DIR"
install -d -o root -g "$APP_USER" -m 750 "$LOG_DIR"

# Step 4: Deploy application files
log_message "Deploying Flask application"

cp -r "$PROJECT_DIR/app/." "$APP_DIR/"

# Step 5: Create Python virtual environment
log_message "Creating Python virtual environment"

if [ ! -x "$APP_DIR/venv/bin/python" ]; then
    env -u PYTHONPATH python3 -m venv "$APP_DIR/venv"
fi

env -u PYTHONPATH "$APP_DIR/venv/bin/python" \
    -m pip install -r "$APP_DIR/requirements.txt"

# Configure application permissions
chown -R root:"$APP_USER" "$APP_DIR"
chmod -R u=rwX,g=rX,o= "$APP_DIR"

# Step 6: Configure environment variables
log_message "Configuring environment variables"

if [ ! -f "$CONFIG_DIR/webapp.env" ]; then
    install -o root -g "$APP_USER" -m 640 \
        "$PROJECT_DIR/configs/.env.example" \
        "$CONFIG_DIR/webapp.env"
fi

# Step 7: Configure systemd service
log_message "Configuring Gunicorn service"

install -o root -g root -m 644 \
    "$PROJECT_DIR/configs/webapp.service" \
    /etc/systemd/system/webapp.service

systemctl daemon-reload
systemctl enable webapp
systemctl restart webapp

# Step 8: Configure Nginx
log_message "Configuring Nginx reverse proxy"

install -o root -g root -m 644 \
    "$PROJECT_DIR/configs/nginx.conf" \
    /etc/nginx/sites-available/webapp

ln -sfn /etc/nginx/sites-available/webapp \
    /etc/nginx/sites-enabled/webapp

rm -f /etc/nginx/sites-enabled/default

nginx -t

systemctl enable --now nginx
systemctl reload nginx

# Step 9: Configure SSH and firewall
log_message "Configuring networking and firewall"

systemctl enable --now ssh

ufw default deny incoming
ufw default allow outgoing

ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp

ufw --force enable

# SSH password authentication is not disabled
# automatically. SSH keys must be verified first.

# Step 10: Configure monitoring log
log_message "Configuring monitoring logs"

touch "$LOG_DIR/monitor.log"

chown "$APP_USER:$APP_USER" "$LOG_DIR/monitor.log"
chmod 640 "$LOG_DIR/monitor.log"

# Step 11: Install monitoring script
log_message "Installing monitoring script"

install -o root -g root -m 755 \
    "$PROJECT_DIR/scripts/monitor.sh" \
    /usr/local/bin/webapp-monitor

# Step 12: Configure Cron
log_message "Configuring automated monitoring"

install -o root -g root -m 644 \
    "$PROJECT_DIR/configs/webapp-monitor.cron" \
    /etc/cron.d/webapp-monitor

systemctl enable --now cron

# Step 13: Verify service status
log_message "Verifying services"

systemctl is-active --quiet webapp
systemctl is-active --quiet nginx
systemctl is-active --quiet cron
systemctl is-active --quiet ssh

# Step 14: Verify application health
log_message "Checking application health"

HTTP_STATUS="000"

for attempt in {1..10}; do
    HTTP_STATUS=$(curl -s -o /dev/null \
        -w "%{http_code}" \
        --max-time 5 \
        http://127.0.0.1/health) || HTTP_STATUS="000"

    if [ "$HTTP_STATUS" = "200" ]; then
        break
    fi

    sleep 2
done

if [ "$HTTP_STATUS" = "200" ]; then
    log_message "SUCCESS: Application is healthy (HTTP 200)"
else
    log_message "ERROR: Application health check failed"
    exit 1
fi

# Step 15: Execute initial monitoring check
log_message "Running initial monitoring check"

runuser -u "$APP_USER" -- /usr/local/bin/webapp-monitor

log_message "========== Server Setup Completed =========="

echo ""
echo "Application URL: http://127.0.0.1"
echo "Health endpoint: http://127.0.0.1/health"
echo "Monitoring log: /var/log/webapp/monitor.log"
echo "SSH key verification and hardening must be completed separately."
