#!/bin/sh
set -e
UUID="${UUID:-$(cat /proc/sys/kernel/random/uuid)}"
PORT="${PORT:-8080}"
WS_PATH="${WS_PATH:-/ws}"
SB_PORT=8081

cat > /etc/sb.json <<EOF
{
  "log": {"level": "info", "timestamp": true},
  "inbounds": [{
    "type": "vless",
    "tag": "vless-in",
    "listen": "127.0.0.1",
    "listen_port": ${SB_PORT},
    "users": [{"uuid": "${UUID}"}],
    "transport": {"type": "ws", "path": "${WS_PATH}"}
  }],
  "outbounds": [{"type": "direct"}]
}
EOF

mkdir -p /run/nginx /var/log/nginx
cat > /etc/nginx/http.d/default.conf <<EOF
server {
    listen ${PORT};
    server_name _;
    location = / {
        default_type text/plain;
        return 200 "ok\n";
    }
    location ${WS_PATH} {
        if (\$http_upgrade = "") {
            return 404;
        }
        proxy_pass http://127.0.0.1:${SB_PORT};
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_read_timeout 3600s;
    }
}
EOF

echo ">>> UUID=${UUID} PORT=${PORT} WS_PATH=${WS_PATH}"
sing-box run -c /etc/sb.json &
exec nginx -g 'daemon off;'
