{
  pkgs,
  lib,
  inputs,
  ...
}: {
  imports = [
    ../common/base.nix
    ./boot
    ./filesystem
    ./gpu
    ./networking
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware = {
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
  };
}
