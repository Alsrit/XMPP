# XMPP stack (Prosody 0.12 + admin_web + NGINX + coturn)

## Quick start

```bash
cd XMPP
cp .env.sample .env
# IMPORTANT: set a unique TURN_SECRET (use: openssl rand -hex 32) and your domains in .env
nano .env

# Up the stack (admin_web and deps fetched during build)
docker compose up -d --build

# Create admin account
docker compose exec prosody prosodyctl register admin $XMPP_DOMAIN 'Strong#Password2025'

# Open:
#   Admin UI:       http://<host>:$HTTP_PORT/admin
#   Web client:     http://<host>:$HTTP_PORT/
#   Health (nginx): http://<host>:$HTTP_PORT/health
#   Prosody health: docker compose exec prosody wget -qO- http://localhost:$PROSODY_HTTP_PORT/health
```

> **Note:** Running this stack requires a Docker daemon with permission to adjust networking (IPv4 forwarding and iptables). In restricted or rootless environments where these capabilities are unavailable, `docker compose up` will fail to start the services.

