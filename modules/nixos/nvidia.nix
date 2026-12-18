{ config, pkgs, ... }:
{
  # Reusable NVIDIA module (RTX 4070 Ti on boulder)
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable32Bit = true;
    extraPackages = with pkgs; [
      nvidia-vaapi-driver
    ];
  };

  hardware.nvidia = {
    modesetting.enable = true;
    open = true; # Recommended for Ada Lovelace (RTX 40-series)
    powerManagement.enable = true; # Preserve VRAM across suspend/resume
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Enable VA-API hardware video decode via NVDEC
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };

  # Allow Sway fallback session to launch cleanly on NVIDIA
  programs.sway.extraOptions = [ "--unsupported-gpu" ];

  environment.systemPackages = with pkgs; [
    nvtopPackages.nvidia
  ];
}
