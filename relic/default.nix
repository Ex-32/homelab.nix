{
  pkgs,
  lib,
  inputs,
  ...
}: {
  imports = [
    ../common/base.nix
    ./boot
    ./comfyui
    ./filesystem
    ./gpu
    ./networking
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware = {
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = true;
  };
}
