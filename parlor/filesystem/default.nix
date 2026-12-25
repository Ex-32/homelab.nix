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
      device = "/dev/disk/by-uuid/5f3e5c16-9051-45db-807c-5f8b0850dd02";
      fsType = "ext4";
      options = [
        "noatime"
        "noexec"
        "nosuid"
        "nodev"
      ];
    };
    "/boot/efi" = {
      device = "/dev/disk/by-uuid/CB54-C185";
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
      device = "/dev/disk/by-uuid/82a9842c-0eb0-4217-94d9-b4b106fa6919";
    }
  ];
}
