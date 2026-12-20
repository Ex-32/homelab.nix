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
        "size=2G"
        "huge=within_size"
        "mode=755"
        "noatime"
        "nosuid"
      ];
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/da030891-f7ce-4ead-b587-26410a08549e";
      fsType = "ext4";
      options = [
        "noatime"
        "noexec"
        "nosuid"
        "nodev"
      ];
    };
    "/boot/efi" = {
      device = "/dev/disk/by-uuid/67E3-17ED";
      fsType = "vfat";
      options = [
        "fmask=0022"
        "dmask=0022"
        "noatime"
        "noexec"
        "nosuid"
        "nodev"
      ];
    };

    "/home" = required-dataset "rpool/encrypt/home";
    "/nix" = required-dataset "rpool/encrypt/nix";
    "/persist" = required-dataset "rpool/encrypt/persist";

    "/tmp" = {
      device = "rpool/encrypt/tmp";
      fsType = "zfs";
    };
    "/var/tmp" = {
      device = "rpool/encrypt/vartmp";
      fsType = "zfs";
    };
  };
  # not a ton of ram means the only point in having swap is to cull unused
  # pages somewhat aggressively, but on HDD we don't want to overdo it
  boot.kernel.sysctl."vm.swappiness" = 10;
  swapDevices = [
    {
      device = "/dev/disk/by-partuuid/7ce019fe-fe86-497a-98a6-e1b39398bbfe";
      randomEncryption.enable = true;
    }
  ];

  systemd.services = let
    zfs = "${config.boot.zfs.package}/bin/zfs";
    umount = "${pkgs.util-linux}/bin/umount";
    mountpoint = "${pkgs.util-linux}/bin/mountpoint";
  in {
    zfs-reset-tmp = {
      description = "Roll back ephemeral ZFS /tmp datasets";

      unitConfig.DefaultDependencies = false;

      wantedBy = ["local-fs.target"];
      before = ["tmp.mount" "var-tmp.mount"];
      after = ["zfs-import.target"];

      serviceConfig.Type = "oneshot";

      script = ''
        set -euo pipefail

        reset() {
          ds="$1"
          mp="$2"

          if ${mountpoint} -q "$mp"; then
            echo "$mp is already mounted; skipping rollback of $ds"
            return 0
          fi

          ${zfs} rollback -r "$ds@empty"
        }

        reset rpool/encrypt/tmp /tmp
        reset rpool/encrypt/vartmp /var/tmp
      '';
    };
  };
}
