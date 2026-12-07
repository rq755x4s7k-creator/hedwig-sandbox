# cache-gateway — transparent caching gateway

A reusable gateway for client sites with slow internet links. Caches the
content that repeats: OS and application updates, installer media, package
mirrors, and common web content. In the spirit of the classic MikroTik
"proxy", expressed two ways: as a NixOS module (reproducible, versioned)
and as a docker-compose service (simple, handable to a client).

## What it is

A transparent caching gateway. LAN client HTTP and HTTPS traffic is
redirected into squid's intercept listener with no client configuration.
HTTPS is tunneled through untouched: no SSL bump, no CA certificate on
client devices, no pinned application breaks.

## Design decisions

1. **No SSL bumping.** This is a feature, not a limitation. Intercepting
   HTTPS means installing a CA on every device and debugging whatever
   pinned app breaks next. The cache wins come from plain HTTP, package
   mirrors, and update media, which is where the repeatable bandwidth is.
2. **Transparent by redirection.** nftables in the prerouting hook
   redirects ports 80 and 443 into squid. Clients need no proxy settings.
3. **Measure before promising.** A measure mode runs squid without the
   redirect, so you can establish a baseline hit ratio before committing.
   If the hit ratio is low, the complaint is bandwidth, not caching, and
   the right answer is a faster link.
4. **Per-site instantiation.** All site-specific values (interfaces, LAN
   CIDR, cache size) are parameters, so one gateway definition serves
   many clients with different hardware.

## Two deployments

### NixOS module (`cache-gateway.nix`)

```nix
imports = [ ./cache-gateway.nix ];
services.cacheGateway = {
  enable = true;
  lanInterface = "enp2s0";
  wanInterface = "enp1s0";
  lanCidr = "192.168.88.0/24";
  cacheSizeGiB = 100;
};
```

Validated against nixos-25.05: the module evaluates cleanly, generating
the squid config, the nftables redirect ruleset, and the NAT config.
See `cache-gateway-vm.nix` for a minimal VM config that instantiates it.

### Docker compose (`cache-gateway-docker/`)

```sh
LAN_CIDR=192.168.88.0/24 docker compose up -d
```

The container runs squid in intercept mode with the nftables redirect
installed at startup. It needs `NET_ADMIN` and host networking, because
it is the gateway for the LAN, not a service behind one. Cache and logs
persist on named volumes.

## Status

- NixOS module: evaluates against nixos-25.05 (2026-12-07). Not yet
  booted on real hardware.
- Docker image: written, not yet built or run.
- Test plan: see below.

## Test plan before client-ready

1. Boot the nixos config on a VM or spare box with two interfaces.
2. Point a client at the LAN, browse, confirm cache hits in the access log.
3. Measure the hit ratio over a day in measure mode.
4. If the ratio is worth it, disable measure mode and re-measure.
