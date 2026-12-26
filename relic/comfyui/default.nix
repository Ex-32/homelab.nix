{
  ...
}: {
  # ComfyUI serves its browser UI and HTTP API from the same port.
  services.comfyui = {
    enable = true;
    listen = ["0.0.0.0"];
    port = 8188;
  };

  # ComfyUI has no built-in authentication. Restrict the port to the
  # tailnet; use `http://relic:8188` from a Tailscale-connected machine.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [8188];
}
