# cache-gateway-vm.nix
#
# A tiny QEMU/KVM VM config that instantiates the cache-gateway module,
# purely to prove the module evaluates against a real nixpkgs and that
# `nixos-generate-config`-style evaluation produces a buildable system.
#
# Run with:
#   nix-build '<nixpkgs/nixos>' -I nixos-config=./cache-gateway-vm.nix
#
# This does NOT boot anything. It only proves evaluation and closure
# construction succeed.

{ config, lib, pkgs, modulesPath, ... }:

{
  imports =
    [ (modulesPath + "/profiles/minimal.nix")
      ./cache-gateway.nix
    ];

  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;

  # Two fake interfaces: one LAN, one WAN.
  networking.interfaces.enp1s0.useDHCP = false;
  networking.interfaces.enp2s0.useDHCP = false;
  networking.interfaces.enp1s0.ipv4.addresses = [
    { address = "10.0.0.1"; prefixLength = 24; }
  ];
  networking.interfaces.enp2s0.ipv4.addresses = [
    { address = "192.168.88.1"; prefixLength = 24; }
  ];

  services.cacheGateway = {
    enable = true;
    lanInterface = "enp2s0";
    wanInterface = "enp1s0";
    lanCidr = "192.168.88.0/24";
    cacheSizeGiB = 10;
    measureMode = false;
  };

  system.stateVersion = "25.05";
}
