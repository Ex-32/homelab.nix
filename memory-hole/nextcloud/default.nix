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

  systemd.services."container@nextcloud" = {
    wants = ["container@collabora.service"];
    after = ["container@collabora.service"];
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
        collabora-domain = "office.astrocontrol.net";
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
            inherit (pkgs.nextcloud35Packages.apps) richdocuments calendar contacts tasks;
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
              globalConfig.networking.fqdn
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
          description = "Configure Nextcloud Office";
          wantedBy = ["multi-user.target"];
          wants = ["nextcloud-setup.service"];
          after = ["nextcloud-setup.service"];
          path = [config.services.nextcloud.occ pkgs.curl pkgs.coreutils];
          serviceConfig = {
            # Keep this off the boot critical path: save the endpoint config
            # immediately, then wait for Collabora in the background.
            Type = "simple";
            User = "nextcloud";
          };
          script = ''
            nextcloud-occ config:app:set richdocuments wopi_url --value="${collabora-internal-url}"
            nextcloud-occ config:app:set richdocuments public_wopi_url --value="https://${collabora-domain}"
            nextcloud-occ config:app:set richdocuments wopi_callback_url --value="${nextcloud-internal-url}"
            # Container traffic is masqueraded to the target container's host
            # address by networking.nat.internalInterfaces = ["ve-+"].
            nextcloud-occ config:app:set richdocuments wopi_allowlist --value="${nextcloud.hostIP}"

            until curl -fsS --max-time 2 "${collabora-internal-url}/hosting/discovery" >/dev/null 2>&1; do
              sleep 2
            done

            # Populate the discovery/capabilities cache used by the New menu.
            nextcloud-occ richdocuments:activate-config \
              --wopi-url "${collabora-internal-url}" \
              --callback-url "${nextcloud-internal-url}"
          '';
        };

        system.stateVersion = globalConfig.system.stateVersion;
      };
  };
}
