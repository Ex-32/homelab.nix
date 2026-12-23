{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: {
  imports = [
    ./impermanence.nix
  ];

  fileSystems = let
    required-dataset = name: {
      device = name;
      fsType = "zfs";
      neededForBoot = true;
    };
    optional-dataset = name: {
      device = name;
      fsType = "zfs";
      options = ["nofail"];
    };
  in {
    "/" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [
        "size=100%"
        "huge=within_size"
        "mode=755"
        "noatime"
      ];
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/12CE-A600";
      fsType = "vfat";
      options = [
        "fmask=0022"
        "dmask=0022"
      ];
    };

    "/nix" = required-dataset "rpool/encrypt/nix";
    "/persist" = required-dataset "rpool/encrypt/persist";

    "/mnt/bookorbit/db" = optional-dataset "tank/encrypt/bookorbit/db";
    "/mnt/bookorbit/library" = optional-dataset "tank/encrypt/bookorbit/library";
    "/mnt/copyparty/data" = optional-dataset "tank/encrypt/copyparty";
    "/mnt/copyparty/vol" = optional-dataset "tank/encrypt/copyparty/vol";
    "/mnt/immich/data" = optional-dataset "tank/encrypt/immich";
    "/mnt/immich/db" = optional-dataset "tank/encrypt/immich/db";
    "/mnt/immich/library" = optional-dataset "tank/encrypt/immich/library";
    "/mnt/jellyfin" = optional-dataset "tanklet/encrypt/jellyfin";
    "/mnt/logs/nextcloud" = optional-dataset "tank/encrypt/nextcloud/logs";
    "/mnt/miniflux/db" = optional-dataset "tank/encrypt/miniflux/db";
    "/mnt/nextcloud/data" = optional-dataset "tank/encrypt/nextcloud/data";
    "/mnt/nextcloud/db" = optional-dataset "tank/encrypt/nextcloud/db";
    "/mnt/nextcloud/home" = optional-dataset "tank/encrypt/nextcloud";
    "/mnt/nextcloud/logs" = optional-dataset "tank/encrypt/nextcloud/logs";
    "/mnt/pi/home" = optional-dataset "tank/encrypt/pi/home";
    "/mnt/pi/ssh" = optional-dataset "tank/encrypt/pi/ssh";
    "/mnt/samba/data" = optional-dataset "tank/encrypt/samba";
    "/mnt/samba/share" = optional-dataset "tank/encrypt/samba/share";
    "/mnt/stash/data" = optional-dataset "tank/encrypt/stash";
    "/mnt/stash/library" = optional-dataset "tank/encrypt/stash/library";
    "/mnt/syncthing" = optional-dataset "tank/encrypt/syncthing";
  };

  swapDevices = [
    {device = "/dev/disk/by-uuid/69afd819-05df-46f2-9f31-08d56b805210";}
  ];

  services.zfs.autoSnapshot = {
    enable = true;
    flags = "-k -p --utc";
    frequent = 8;
    hourly = 48;
    daily = 14;
    weekly = 8;
    monthly = 24;
  };
}
