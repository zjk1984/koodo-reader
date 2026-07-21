#!/bin/sh
set -eu

cd /app

if [ ! -x /app/httpserver ]; then
	echo "httpserver binary is missing or not executable" >&2
	exit 1
fi

/app/httpserver &
httpserver_pid=$!

terminate() {
	kill -TERM "$httpserver_pid" 2>/dev/null || true
	wait "$httpserver_pid" 2>/dev/null || true
}

trap terminate INT TERM

exec caddy run --config /etc/caddy/Caddyfile
