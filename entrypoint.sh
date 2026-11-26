#!/bin/sh
set -e
if [ -z "$UUID" ]; then
  echo "ERROR: UUID env var is not set. Set UUID in Hostless App Settings > Environment Variables." >&2
  exit 1
fi
PORT="${PORT:-8080}"
mkdir -p /etc/xray
cat > /etc/xray/config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": $PORT,
    "protocol": "vless",
    "settings": {"clients": [{"id": "$UUID"}]},
    "streamSettings": {
      "network": "ws",
      "security": "none",
      "wsSettings": {"path": "/ws"}
    }
  }],
  "outbounds": [{"protocol": "freedom", "settings": {}}]
}
EOF
echo "Starting Xray on port $PORT, path /ws"
exec /usr/local/bin/xray run -c /etc/xray/config.json
