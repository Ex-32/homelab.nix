# Copied from parlor; replace the /boot, /boot/efi, and swap UUIDs and verify
# the ZFS pool/datasets for relic's disks before deploying.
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
      device = "/dev/disk/by-uuid/da2c6344-e50b-4883-82dd-617eff16f221";
      fsType = "ext4";
      options = [
        "noatime"
        "noexec"
        "nosuid"
        "nodev"
      ];
    };
    "/boot/efi" = {
      device = "/dev/disk/by-uuid/73C6-2E7A";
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

    "/home" = required-dataset "rpool/home";
    "/nix" = required-dataset "rpool/nix";
    "/persist" = required-dataset "rpool/persist";
  };

  swapDevices = [
    {
      device = "/dev/disk/by-uuid/742ce3f9-7571-457b-9a42-37610d22dc1f";
    }
  ];
}
