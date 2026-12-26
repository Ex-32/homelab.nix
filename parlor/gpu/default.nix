{
  pkgs,
  ...
}: {
  # Pascal (GP100) is only supported by the 580 driver branch; 580 is also
  # the last branch that supports Turing (RTX 2060).
  allowedUnfree = [
    "nvidia-x11"
    "nvidia-kernel-modules"
    "cuda-merged"
    "cuda_cccl"
    "cuda_cudart"
    "cuda_cuobjdump"
    "cuda_cupti"
    "cuda_cuxxfilt"
    "cuda_gdb"
    "cuda_nvcc"
    "cuda_nvdisasm"
    "cuda_nvml_dev"
    "cuda_nvprune"
    "cuda_nvrtc"
    "cuda_profiler_api"
    "cuda_sanitizer_api"
    "libcublas"
    "libcufft"
    "libcurand"
    "libcusolver"
    "libcusparse"
    "libnpp"
    "libnvjitlink"
    "nvtx"
  ];

  # Headless compute only for now.
  hardware.graphics.enable = true;
  hardware.nvidia = {
    branch = "legacy_580";
    # GP100 is Pascal; nvidia-open does not support it.
    open = false;
    modesetting.enable = false;
    nvidiaSettings = false;
    videoAcceleration = false;
    # Persistenced retries a failed GPU init every 60s, turning a broken GPU
    # into a ~1min hang for nvidia-smi and a dmesg error loop.
    nvidiaPersistenced = false;
  };

  # Required to enable hardware.nvidia even without an X server.
  services.xserver.videoDrivers = ["nvidia"];

  # Without services.xserver.enable the nvidia module does not add "nvidia"
  # to boot.kernelModules. nvidia-uvm is loaded afterwards via the module's
  # softdep rule.
  boot.kernelModules = ["nvidia"];

  # Headless compute does not need KMS/DRM. udev auto-loads these otherwise.
  boot.blacklistedKernelModules = ["nvidia_drm" "nvidia_modeset"];

  # Diagnostic workarounds for the GP100 Xid 62 PMU halt at RmInitAdapter.
  # NVIDIA documents NVreg_EnableMSI=0 for initialization failures; ASPM
  # power management can also disrupt older Pascal cards on some root ports.
  boot.extraModprobeConfig = ''
    options nvidia NVreg_EnableMSI=0 NVreg_NvLinkDisable=1
  '';
  boot.kernelParams = ["pcie_aspm=off"];

  # CUDA 13.x dropped Pascal. Keep the default CUDA package set on 12.x
  # (currently 12.9) so CUDA-enabled packages also target the GP100.
  nixpkgs.overlays = [
    (final: prev: {
      cudaPackages = prev.cudaPackages_12;
    })
  ];

  nixpkgs.config = {
    nvidia.acceptLicense = true;
    cudaSupport = true;
    # GP100 = CC 6.0 (Pascal), RTX 2060 = CC 7.5 (Turing).
    # 6.0 is not in nixpkgs' default capability list for CUDA 12.x.
    cudaCapabilities = ["6.0" "7.5"];
  };

  environment.systemPackages = [
    pkgs.cudaPackages.cudatoolkit
  ];
}
