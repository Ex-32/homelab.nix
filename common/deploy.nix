{config, lib, ...}: {
  deployment = {
    targetHost = lib.mkDefault config.networking.hostName;
    targetPort = lib.mkDefault 22;
    targetUser = lib.mkDefault "admin";
    privilegeEscalationCommand = ["doas" "-n" "--"];
  };
}
