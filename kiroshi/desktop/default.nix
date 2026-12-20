{
  config,
  pkgs,
  lib,
  nixpkgs,
  ...
}: {
  allowedUnfree = [
  ];

  hardware = {
    graphics.enable = true;
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  services = {
    xserver = {
      enable = true;
      desktopManager.xfce = {
        enable = true;
        enableXfwm = true;
        enableWaylandSession = false;
      };
      displayManager.lightdm = {
        enable = true;
        greeters.gtk.enable = true;
        background = "#2e2e2e";
      };
    };

    colord.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  security.rtkit.enable = true;

  programs = {
    dconf.enable = true;

    appimage = {
      enable = true;
      binfmt = true;
    };
  };

  environment.systemPackages = with pkgs; [
    firefox
    vlc
    xiccd
  ];
}
