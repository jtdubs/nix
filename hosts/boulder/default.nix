{ ... }:
{
  imports = [
    ./hardware.nix
    ./disks.nix

    ../../modules/nixos/core.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/dev-compat.nix
    ../../modules/nixos/nvidia.nix
    ../../modules/nixos/gaming.nix
  ];

  # Bluetooth (onboard Intel AX200)
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Keep default stable kernel for rock-solid NVIDIA driver compatibility
  system.stateVersion = "26.11";
}
