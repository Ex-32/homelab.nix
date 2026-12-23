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

        # Local grammar checker; Collabora calls it over loopback.
        services.languagetool = {
          enable = true;
          port = 8081;
          jvmOptions = ["-Xmx1g"];
        };

        systemd.services.coolwsd = {
          # LibreOffice looks up hunspell dictionaries through DICPATH.
          # They live in the Nix store, which is mounted inside the Collabora jail.
          environment.DICPATH = lib.concatStringsSep ":" (
            map (dict: "${dict}/share/hunspell") [
              pkgs.hunspellDicts.en_US
              pkgs.hunspellDicts."en_GB-ise"
            ]
          );

          wants = ["languagetool.service"];
          after = ["languagetool.service"];
        };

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
            languagetool = {
              enabled = true;
              base_url = "http://127.0.0.1:8081/v2";
            };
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
