# XMPP stack (Prosody 0.12 + admin_web + NGINX + coturn)

## Quick start

```bash
cd XMPP-stack
cp .env.sample .env
# IMPORTANT: set a unique TURN_SECRET (use: openssl rand -hex 32) and your domains in .env
nano .env

# Fetch admin_web and minimal frontend deps
bash scripts/fetch_admin_web.sh

# Up the stack
docker compose up -d --build

# Create admin account
docker compose exec prosody prosodyctl register admin $XMPP_DOMAIN 'Strong#Password2025'

# Open:
#   Admin UI:       http://<host>:$HTTP_PORT/admin
#   Health (nginx): http://<host>:$HTTP_PORT/health
#   Prosody health: docker compose exec prosody wget -qO- http://localhost:$PROSODY_HTTP_PORT/health
```
