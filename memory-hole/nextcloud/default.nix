{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: let
  base-dir = "/mnt/nextcloud";
  db-dir = base-dir + "/db";
  home-dir = base-dir + "/home";
  data-dir = base-dir + "/data";

  # FIXME: don't hardcode this
  domain = "cloud.astrocontrol.net";
in {
  webService.nextcloud = {
    id = 5;
  };

  containers.nextcloud = {
    autoStart = true;
    ephemeral = true;

    bindMounts = {
      db = {
        mountPoint = db-dir;
        hostPath = db-dir;
        isReadOnly = false;
      };

      home = {
        mountPoint = home-dir;
        hostPath = home-dir;
        isReadOnly = false;
      };

      data = {
        mountPoint = home-dir + "/data";
        hostPath = data-dir;
        isReadOnly = false;
      };

      logs = {
        mountPoint = "/var/log";
        hostPath = "/mnt/logs/nextcloud";
        isReadOnly = false;
      };
    };
    config = let
      globalConfig = config;
    in
      {
        config,
        pkgs,
        lib,
        ...
      }: {
        imports = [
          ../container
          globalConfig.webService.nextcloud.module
        ];

        users = {
          users.nextcloud = {
            uid = globalConfig.users.users.service.uid;
            group = "nextcloud";
          };
          groups.nextcloud.gid = globalConfig.users.groups.service.gid;
        };

        services.nextcloud = {
          enable = true;
          package = pkgs.nextcloud35;

          home = home-dir;
          # this controls where config is and where data would be if not overridden
          datadir = home-dir;

          hostName = domain;
          configureRedis = true;
          config = {
            dbtype = "pgsql";
          };
          database.createLocally = true;

          settings = {
            trusted_domains = [
              domain
              "memory-hole.tail3782b9.ts.net"
            ];
            trusted_proxies = [
              globalConfig.webService.nextcloud.hostIP
            ];
            "overwrite.cli.url" = "https://${domain}";
            overwriteprotocol = "https";
          };
        };

        services.nginx.defaultHTTPListenPort =
          globalConfig.webService.nextcloud.internalPort;

        services.postgresql.dataDir = db-dir;
        systemd.tmpfiles.rules = [
          "d ${db-dir} 0700 postgres postgres -"
        ];

        system.stateVersion = globalConfig.system.stateVersion;
      };
  };
}
