{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: {
  users.users.user = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    hashedPasswordFile = config.sops.secrets."login/user".path;
  };

  sops.secrets."login/user" = {
    sopsFile = ../secrets.yaml;
    neededForUsers = true;
  };
}
