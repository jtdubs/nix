{ pkgs, ... }:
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

  # Gigabyte X570 motherboard sensors & AMD I2C bus (for RGB-off control)
  boot.kernelModules = [
    "gigabyte_wmi"
    "i2c-dev"
    "i2c-piix4"
  ];

  # Declarative cooling curve & LED-off for Corsair Hydro H115i Platinum AIO
  # (runs on the cooler's onboard controller based on liquid temp; no daemon needed)
  systemd.services.h115i-cooling = {
    description = "Configure Corsair H115i Platinum fan curve, pump mode, and LEDs";
    wantedBy = [
      "multi-user.target"
      "post-resume.target"
    ];
    after = [
      "systemd-udev-settle.service"
      "suspend.target"
      "hibernate.target"
      "hybrid-sleep.target"
    ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      ${pkgs.liquidctl}/bin/liquidctl --match "H115i Platinum" initialize --pump-mode balanced
      ${pkgs.liquidctl}/bin/liquidctl --match "H115i Platinum" set fan speed 25 30  32 45  37 65  42 85  45 100
      ${pkgs.liquidctl}/bin/liquidctl --match "H115i Platinum" set led color off
    '';
  };

  # sched_ext BPF CPU scheduler (LAVD for low-latency desktop & gaming responsiveness)
  services.scx-loader = {
    enable = true;
    config = {
      default_sched = "scx_lavd";
      default_mode = "Auto";
    };
  };

  # Prevent accidental desktop power-button taps from shutting down
  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
    HandlePowerKeyLongPress = "poweroff";
  };

  # Turn off case & motherboard RGB on boot (Corsair Lighting Node Pro, IT8297, H115i)
  services.udev.packages = [ pkgs.openrgb ];
  systemd.services.rgb-off = {
    description = "Turn off case and motherboard RGB LEDs";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-udev-settle.service" ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      ${pkgs.openrgb}/bin/openrgb --noautoconnect --mode static --color 000000 || true
    '';
  };

  environment.systemPackages = with pkgs; [
    liquidctl
    lm_sensors
  ];

  # Keep default stable kernel for rock-solid NVIDIA driver compatibility
  system.stateVersion = "26.11";
}
