{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.nixos-hardware.nixosModules.framework-13th-gen-intel
    ./hardware.nix
    ./disks.nix

    ../../modules/nixos/core.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/dev-compat.nix
    ../../modules/nixos/laptop.nix
  ];

  # Latest kernel for best Framework hardware support
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Fresh install state version
  system.stateVersion = "26.11";
}
