{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: let
  domain = "office.astrocontrol.net";
  nextcloud-domain = "cloud.astrocontrol.net";
  unfree-fonts = [
    "corefonts"
    "vista-fonts"
  ];
in {
  allowedUnfree = unfree-fonts;

  webService.collabora = {
    id = 6;
    internalPort = 9980;
  };

  containers.collabora = {
    autoStart = true;
    ephemeral = true;

    config = let
      globalConfig = config;
      nextcloud = globalConfig.webService.nextcloud;
    in
      {
        config,
        pkgs,
        lib,
        ...
      }: {
        imports = [
          ../container
          globalConfig.webService.collabora.module
        ];

        nixpkgs.config.allowUnfreePredicate = pkg:
          builtins.elem (lib.getName pkg) unfree-fonts;

        services.collabora-online = {
          enable = true;
          port = globalConfig.webService.collabora.internalPort;

          aliasGroups = [
            {
              host = "http://${nextcloud.localIP}:${toString nextcloud.internalPort}";
            }
          ];

          settings = {
            server_name = domain;
            ssl.enable = false;
            ssl.termination = true;
            admin_console.enable = false;
            net.content_security_policy =
              "frame-ancestors https://${nextcloud-domain} https://${globalConfig.networking.fqdn}:${toString nextcloud.httpsPort};";
          };
        };

        fonts.packages = with pkgs; [
          corefonts
          vista-fonts
          liberation_ttf
          dejavu_fonts
          carlito
          caladea
        ];

        system.stateVersion = globalConfig.system.stateVersion;
      };
  };
}
