FROM debian:12-slim
ARG DEBIAN_FRONTEND=noninteractive

# Install Prosody and build dependencies for admin_web
RUN apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends \
      ca-certificates curl gnupg locales tzdata wget unzip lua5.4 && \
    mkdir -p /etc/apt/sources.list.d && \
    curl -fsSL https://prosody.im/downloads/repos/bookworm/prosody.sources \
      -o /etc/apt/sources.list.d/prosody.sources && \
    apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends prosody prosody-modules lua-unbound && \
    rm -rf /var/lib/apt/lists/*

# Fetch admin_web module and static assets
COPY scripts/fetch_admin_web.sh /tmp/fetch_admin_web.sh
RUN bash /tmp/fetch_admin_web.sh && \
    mkdir -p /usr/lib/prosody/modules/admin_web && \
    cp modules/admin_web/mod_admin_web.lua /usr/lib/prosody/modules/ && \
    cp -a modules/admin_web/www_files /usr/lib/prosody/modules/admin_web/ && \
    rm -rf modules /tmp/fetch_admin_web.sh

COPY prosody/entrypoint.sh /entrypoint.sh
COPY prosody/prosody.cfg.lua.template /etc/prosody/prosody.cfg.lua.template
RUN chmod +x /entrypoint.sh

EXPOSE 5222 5269 5280
ENTRYPOINT ["/entrypoint.sh"]

