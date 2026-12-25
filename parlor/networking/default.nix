{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: {
  networking = {
    hostName = "parlor";
    hostId = "485d6f85";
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
