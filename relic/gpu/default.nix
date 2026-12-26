{
  pkgs,
  ...
}: {
  # RTX 5080 is Blackwell (compute capability 12.0). Blackwell requires the
  # open kernel modules; the proprietary module is not supported.
  allowedUnfree = [
    "nvidia-x11"
    "nvidia-open"
    "nvidia-kernel-modules"
    "cuda-merged"
    "cccl"
    "cudnn"
    "cuda_cccl"
    "cuda_crt"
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
    "libnvvm"
    "nvtx"
  ];

  # Compute only. There is no display server and no NVIDIA KMS/modesetting:
  # nvidia-drm is blacklisted so the firmware framebuffer (simpledrm) stays
  # available for the TTY without reserving an NVIDIA display surface.
  hardware.graphics.enable = true;
  hardware.nvidia = {
    branch = "stable";
    open = true;
    modesetting.enable = false;
    nvidiaSettings = false;
    videoAcceleration = false;
    nvidiaPersistenced = false;
  };

  # Required to enable hardware.nvidia even without an X server.
  services.xserver.videoDrivers = ["nvidia"];

  # Load nvidia for CUDA; nvidia-uvm is loaded after it by the module's
  # softdep rule. Do not load the KMS/DRM modules.
  boot.kernelModules = ["nvidia"];
  boot.blacklistedKernelModules = ["nvidia_drm" "nvidia_modeset"];

  nixpkgs.config = {
    nvidia.acceptLicense = true;
    cudaSupport = true;
    # RTX 5080 = Blackwell, compute capability 12.0.
    cudaCapabilities = ["12.0"];
  };

  environment.systemPackages = [
    pkgs.cudaPackages.cudatoolkit
  ];
}
