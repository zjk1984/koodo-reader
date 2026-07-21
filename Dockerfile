# syntax=docker/dockerfile:1

# ── Stage 1: Build React web app ──────────────────────────────────────────────
FROM node:20-alpine AS web-builder

WORKDIR /app

COPY package.json yarn.lock .yarnrc ./
RUN yarn --ignore-scripts --network-timeout 1000000

COPY . .
RUN yarn build

# ── Stage 2: Build Go httpserver ──────────────────────────────────────────────
FROM golang:1.25-alpine AS go-builder

WORKDIR /src

COPY httpserver/go.mod httpserver/go.sum ./
RUN go mod download

COPY httpserver/ ./

ARG TARGETARCH
RUN CGO_ENABLED=0 GOOS=linux GOARCH=${TARGETARCH} \
	go build -trimpath -ldflags="-s -w" -o /out/httpserver .

# ── Stage 3: Runtime ──────────────────────────────────────────────────────────
FROM caddy:2.9-alpine

COPY --from=web-builder /app/build /usr/share/caddy
COPY --from=go-builder /out/httpserver /app/httpserver

COPY docker/Caddyfile /etc/caddy/Caddyfile
COPY docker/start.sh /start.sh

RUN mkdir -p /app/uploads && \
	chmod 755 /app/uploads /app/httpserver /start.sh

EXPOSE 80 8080 7200

ENV ENABLE_HTTP_SERVER=false \
	SERVER_USERNAME=admin \
	SERVER_PASSWORD=securePass123 \
	SERVER_PASSWORD_FILE=my_secret \
	ENABLE_KOREADER_SERVER=false \
	ENABLE_KOREADER_REGISTRATION=true \
	ENABLE_OPDS=false \
	PORT=8080 \
	KOREADER_PORT=7200

VOLUME ["/app/uploads"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
	CMD wget -qO- http://127.0.0.1/ >/dev/null 2>&1 || exit 1

CMD ["/start.sh"]
