#!/bin/sh
# entrypoint.sh — install the transparent redirect, then run squid in foreground.
set -e

: "${LAN_CIDR:=192.168.88.0/24}"
: "${SQUID_PORT:=3128}"
: "${INTERCEPT:=true}"

if [ "$INTERCEPT" = "true" ]; then
  # Redirect LAN client HTTP/HTTPS into squid's intercept listener.
  # The container needs NET_ADMIN for this.
  nft -f - <<EOF
table inet cache_gw {
  chain prerouting {
    type filter hook prerouting priority dstnat; policy accept;
    ip saddr ${LAN_CIDR} tcp dport 80 redirect to ${SQUID_PORT}
    ip saddr ${LAN_CIDR} tcp dport 443 redirect to ${SQUID_PORT}
  }
}
EOF
else
  echo "INTERCEPT=false: running squid without redirect (measure mode)"
fi

# squid in foreground, as the entrypoint process
exec squid -N -d 1 -f /etc/squid/squid.conf
