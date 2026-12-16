{ config, ... }:
{
  # Reusable NVIDIA module (ready for beefcake's RTX 4070 Ti in Phase 4)
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = true; # Recommended for Ada Lovelace (RTX 40-series)
    powerManagement.enable = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # GPU passthrough for Podman/Docker containers
  hardware.nvidia-container-toolkit.enable = true;
}
