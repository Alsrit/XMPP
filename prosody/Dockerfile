FROM debian:12-slim
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq &&     apt-get install -y -qq --no-install-recommends ca-certificates curl gnupg locales tzdata wget lua5.4 &&     mkdir -p /etc/apt/sources.list.d &&     curl -fsSL https://prosody.im/downloads/repos/bookworm/prosody.sources -o /etc/apt/sources.list.d/prosody.sources &&     apt-get update -qq &&     apt-get install -y -qq --no-install-recommends prosody prosody-modules lua-unbound &&     rm -rf /var/lib/apt/lists/*
COPY entrypoint.sh /entrypoint.sh
COPY prosody.cfg.lua.template /etc/prosody/prosody.cfg.lua.template
RUN chmod +x /entrypoint.sh
EXPOSE 5222 5269 5280
ENTRYPOINT ["/entrypoint.sh"]
