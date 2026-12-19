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
