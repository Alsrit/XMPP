# XMPP Server Stack

This repository provides a simple Docker setup with:

- **Prosody** – XMPP server
- **Coturn** – TURN/STUN server
- **Nginx** – serves a bundled web client and proxies BOSH/WebSocket
- **Converse.js** – in-browser XMPP client (v12.0.0)

## Usage

1. Ensure Docker and Docker Compose are installed.
2. Start services:

   ```bash
   docker compose up -d
   ```

3. Create an XMPP admin user (inside the `prosody` container):

   ```bash
   docker compose exec prosody prosodyctl register admin localhost password
   ```

4. Open <http://localhost> in a browser and log in with the created account using the bundled Converse.js interface.

5. Visit the Prosody admin interface at <https://localhost:5281/admin> and authenticate with the `admin@localhost` account (browser will warn about the self-signed certificate).

The configuration uses the shared secret `changeme` for Prosody ↔ Coturn auth; change it for production.
