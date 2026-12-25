{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: {
  networking = {
    hostName = "relic";
    hostId = "26951925";
    useDHCP = lib.mkDefault true;
    firewall = {
      enable = lib.mkForce true;
    };
  };

  services = {
    resolved.enable = true;

    tailscale = {
      enable = true;
      openFirewall = true;
    };
  };
}
