{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: {
  boot = {
    initrd = {
      # NVMe is used by the AMD platform; ahci is kept for SATA disks.
      availableKernelModules = ["xhci_pci" "ehci_pci" "ahci" "nvme" "usbhid" "usb_storage" "sd_mod" "sr_mod"];
      kernelModules = [];
      supportedFilesystems = ["zfs"];
    };

    # EFI vars don't seem to work :/
    loader = {
      efi = {
        canTouchEfiVariables = false;
        efiSysMountPoint = "/boot/efi";
      };
      grub = {
        efiSupport = true;
        efiInstallAsRemovable = true;
        device = "nodev";
        configurationLimit = 15;
      };
    };

    # Keep the firmware framebuffer (simpledrm/efifb) as the console. The
    # NVIDIA display driver is intentionally not given KMS/modesetting.
    kernelParams = ["console=tty0"];

    kernelModules = ["kvm-amd"];
    extraModulePackages = [];
    supportedFilesystems = ["zfs"];
  };
}
