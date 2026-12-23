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
      }: let
        nextcloud = globalConfig.webService.nextcloud;
        collabora = globalConfig.webService.collabora;
        nextcloud-internal-url = "http://${nextcloud.localIP}:${toString nextcloud.internalPort}";
        collabora-internal-url = "http://${collabora.localIP}:${toString collabora.internalPort}";
      in {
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

          extraApps = {
            inherit (pkgs.nextcloud35Packages.apps) richdocuments;
          };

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
            allow_local_remote_servers = true;
            trusted_domains = [
              domain
              "memory-hole.tail3782b9.ts.net"
              nextcloud.localIP
              "${nextcloud.localIP}:${toString nextcloud.internalPort}"
            ];
            trusted_proxies = [
              globalConfig.webService.nextcloud.hostIP
            ];
            "overwrite.cli.url" = "https://${domain}";
          };
        };

        services.nginx.defaultHTTPListenPort =
          globalConfig.webService.nextcloud.internalPort;

        services.postgresql.dataDir = db-dir;
        systemd.tmpfiles.rules = [
          "d ${db-dir} 0700 postgres postgres -"
        ];

        systemd.services.nextcloud-richdocuments-config = {
          description = "Configure Nextcloud Office with Collabora";
          wantedBy = ["multi-user.target"];
          wants = ["nextcloud-setup.service"];
          after = ["nextcloud-setup.service"];
          path = [config.services.nextcloud.occ pkgs.curl pkgs.coreutils];
          serviceConfig = {
            Type = "oneshot";
            User = "nextcloud";
          };
          script = ''
            i=0
            while [ "$i" -lt 30 ]; do
              if curl -fsS --max-time 2 "${collabora-internal-url}/hosting/capabilities" >/dev/null 2>&1; then
                break
              fi
              i=$((i + 1))
              sleep 2
            done

            nextcloud-occ richdocuments:activate-config \
              --wopi-url "${collabora-internal-url}" \
              --callback-url "${nextcloud-internal-url}"
          '';
        };

        system.stateVersion = globalConfig.system.stateVersion;
      };
  };
}
