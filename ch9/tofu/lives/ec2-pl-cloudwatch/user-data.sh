#!/usr/bin/env bash

set -e

su app-user <<'EOF'
cd /home/app-user/sample-app
npm install
pm2 start app.config.js
pm2 save
EOF