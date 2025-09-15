#!/usr/bin/env bash
set -euo pipefail
export XMPP_DOMAIN="${XMPP_DOMAIN:?XMPP_DOMAIN is required}"
export TURN_HOST="${TURN_HOST:?TURN_HOST is required}"
export UPLOAD_HOST="${UPLOAD_HOST:-upload.${XMPP_DOMAIN}}"
export TURN_SECRET="${TURN_SECRET:?TURN_SECRET is required}"
export PROSODY_HTTP_PORT="${PROSODY_HTTP_PORT:-5280}"
envsubst < /etc/prosody/prosody.cfg.lua.template > /etc/prosody/prosody.cfg.lua
prosodyctl check config || { echo "Prosody config invalid"; cat /etc/prosody/prosody.cfg.lua; exit 1; }
exec prosody -F
