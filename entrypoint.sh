#!/bin/sh
set -e
if [ -z "$UUID" ]; then
  echo "ERROR: UUID env var is not set. Set UUID in Hostless App Settings > Environment Variables." >&2
  exit 1
fi
PORT="${PORT:-8080}"
# Hostless runs the container with a read-only root filesystem,
# so write the generated config to /tmp (writable) instead of /etc/xray.
mkdir -p /tmp/xray
cat > /tmp/xray/config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": $PORT,
    "protocol": "vless",
    "settings": {"clients": [{"id": "$UUID"}], "decryption": "none"},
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
exec /usr/local/bin/xray run -c /tmp/xray/config.json
