#!/bin/bash
# Start OpenClaw Dashboard
# Usage: ./start-dashboard.sh

DIR="/home/openclaw/.openclaw/workspace/dashboard"

echo "Starting OpenClaw Dashboard..."

# Start API server
cd "$DIR"
nohup python3 api.py > /tmp/dashboard-api.log 2>&1 &
echo "API server started on port 9090"

# Start static file server
nohup python3 -m http.server 8080 > /tmp/dashboard-web.log 2>&1 &
echo "Web server started on port 8080"

# Start cloudflared tunnel
nohup /tmp/cloudflared tunnel --url http://localhost:8080 > /tmp/dashboard-tunnel.log 2>&1 &
echo "Cloudflare tunnel starting..."

sleep 3

# Get tunnel URL
TUNNEL_URL=$(grep -o 'https://[a-z-]*\.trycloudflare\.com' /tmp/dashboard-tunnel.log | head -1)
if [ -n "$TUNNEL_URL" ]; then
    echo ""
    echo "✅ Dashboard is live!"
    echo "🌐 $TUNNEL_URL"
else
    echo ""
    echo "⏳ Tunnel starting, check /tmp/dashboard-tunnel.log for URL"
fi
