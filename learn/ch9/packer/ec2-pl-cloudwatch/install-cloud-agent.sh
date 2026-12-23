#!/usr/bin/env bash

set -euo pipefail

# Install CloudWatch Agent
sudo dnf install -y amazon-cloudwatch-agent

# Create shared group
sudo groupadd -f app-logs

# Create service user
if ! id app-logs >/dev/null 2>&1; then
  sudo useradd \
    --system \
    --no-create-home \
    --shell /sbin/nologin \
    --gid app-logs \
    app-logs
fi

# Add users to shared group
sudo usermod -aG app-logs app-user
sudo usermod -aG app-logs app-logs

# Create application log directory
sudo mkdir -p /var/log/bank
sudo touch /var/log/bank/app.log

# Configure permissions
sudo chown -R app-user:app-logs /var/log/bank

sudo chmod 2750 /var/log/bank
sudo chmod 640 /var/log/bank/app.log

# Copy CloudWatch Agent configuration
sudo cp /home/app-user/sample-app/cloud-watch-config.json \
  /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

# Enable CloudWatch Agent on boot
sudo systemctl enable amazon-cloudwatch-agent