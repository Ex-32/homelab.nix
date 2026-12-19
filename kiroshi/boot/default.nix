{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: let
  audio-fix = pkgs.callPackage ./audio-fix.nix {
    kernel = config.boot.kernelPackages.kernel;
  };
in {
  boot = {
    # iMac18,2 has a 2x1 tiled 4K panel; stock amdgpu leaves the secondary
    # tile unlatched and distorts the display. Patch from
    # https://github.com/taprobane99/iMac5KLinux (iMac5K-7.3.0.patch).
    kernelPackages = pkgs.linuxPackages_7_3;
    kernelPatches = [
      {
        name = "imac5k-tiled-display";
        patch = ./patches/iMac5K-7.3.0.patch;
      }
    ];

    initrd = {
      availableKernelModules = ["xhci_pci" "ehci_pci" "ahci" "usbhid" "usb_storage" "sd_mod" "sr_mod"];
      kernelModules = [];
      supportedFilesystems = ["zfs"];
    };

    loader = {
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot/efi";
      };
      grub = {
        efiSupport = true;
        efiInstallAsRemovable = lib.mkForce false;
        device = "nodev";
      };
    };

    kernelModules = ["kvm-intel"];
    extraModulePackages = [audio-fix];
    supportedFilesystems = ["zfs"];
  };
}
