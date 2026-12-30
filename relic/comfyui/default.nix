{
  pkgs,
  lib,
  ...
}: let
  # ComfyUI-GGUF custom node (not packaged in nixpkgs).
  # Pinned rev + hash from `nix-prefetch-git https://github.com/city96/ComfyUI-GGUF`.
  # fetchFromGitHub output is the repo tree, which is what custom_nodes/ expects.
  comfyui-gguf = pkgs.fetchFromGitHub {
    owner = "city96";
    repo = "ComfyUI-GGUF";
    rev = "6ea2651e7df66d7585f6ffee804b20e92fb38b8a";
    hash = "sha256-/ZwecgxTTMo9J1whdEJci8lEkOy/yP+UmjbpOAA3BvU=";
  };

  # Per-image reference strength/timestep/mask control for FLUX.2 Klein.
  comfyui-reference-latent-plus = pkgs.fetchFromGitHub {
    owner = "shootthesound";
    repo = "comfyui-ReferenceLatentPlus";
    rev = "7550e53015b12cd024615cc338f6cf68f6a94071";
    hash = "sha256-1SkiO5frcZz2p1LOHbQXXlOt2K8Hx5TCJ5h/lNwFjrw=";
  };
in {
  # ComfyUI serves its browser UI and HTTP API from the same port.
  services.comfyui = {
    enable = true;
    listen = ["0.0.0.0"];
    port = 8188;
    # GGUF support: the python `gguf` library goes into ComfyUI's env via
    # extraPackages; the node code itself is symlinked into custom_nodes/
    # below (extraPackages feeds python.withPackages, so only put python
    # packages there).
    extraPackages = ps: [ps.gguf];
  };

  # The module copies custom_nodes/ from the package on first start but
  # never updates them afterwards; relink the GGUF node on every start so
  # config changes propagate. (Idempotent: ln -sfn overwrites.)
  systemd.services.comfyui.serviceConfig.ExecStartPre =
    lib.mkAfter
    [
      "${pkgs.coreutils}/bin/ln -sfn ${comfyui-gguf} /var/lib/comfyui/custom_nodes/ComfyUI-GGUF"
      "${pkgs.coreutils}/bin/ln -sfn ${comfyui-reference-latent-plus} /var/lib/comfyui/custom_nodes/ComfyUI-ReferenceLatentPlus"
    ];

  # ComfyUI has no built-in authentication. Restrict the port to the
  # tailnet; use `http://relic:8188` from a Tailscale-connected machine.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [8188];
}
