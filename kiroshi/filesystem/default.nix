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
  };

  swapDevices = [
    {
      device = "/dev/disk/by-uuid/2048ac7b-2d6a-4e0a-92ed-4aaf1c3a1027";
      randomEncryption.enable = true;
    }
  ];
}
