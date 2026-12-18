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

  # Intel DPTF thermal management (pairs cleanly with power-profiles-daemon)
  services.thermald.enable = true;

  # Cap battery charge at 80% on boot for longevity (override before travel with:
  # echo 100 | sudo tee /sys/class/power_supply/BAT1/charge_control_end_threshold)
  systemd.services.battery-charge-limit = {
    description = "Set Framework battery charge limit to 80%";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      applied=0
      for threshold in /sys/class/power_supply/BAT*/charge_control_end_threshold; do
        if [ -w "$threshold" ]; then
          echo 80 > "$threshold"
          applied=1
        fi
      done
      if [ "$applied" = "0" ] && [ -x "${pkgs.framework-tool}/bin/framework-tool" ]; then
        ${pkgs.framework-tool}/bin/framework-tool --charge-limit 80
      fi
    '';
  };

  # Fresh install state version
  system.stateVersion = "26.11";
}
