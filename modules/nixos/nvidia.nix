{ config, ... }:
{
  # Reusable NVIDIA module (RTX 4070 Ti on boulder)
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics.enable32Bit = true;

  hardware.nvidia = {
    modesetting.enable = true;
    open = true; # Recommended for Ada Lovelace (RTX 40-series)
    powerManagement.enable = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Allow Sway fallback session to launch cleanly on NVIDIA
  programs.sway.extraOptions = [ "--unsupported-gpu" ];

  # GPU passthrough for Podman/Docker containers
  hardware.nvidia-container-toolkit.enable = true;
}
