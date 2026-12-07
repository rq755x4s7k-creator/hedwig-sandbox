# cache-gateway docker image
# Transparent caching gateway: squid intercept + nftables redirect.
# Runs with NET_ADMIN so it can install the prerouting redirect itself.
FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      squid \
      nftables \
      iptables \
      curl \
      ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# squid config delivered at build time; site-specific bits via env at runtime
COPY squid.conf /etc/squid/squid.conf
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# cache and log live on volumes
VOLUME ["/var/cache/squid", "/var/log/squid"]

EXPOSE 3128

ENTRYPOINT ["/entrypoint.sh"]
