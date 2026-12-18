{ pkgs, ... }:
{
  # Power management (pairs cleanly with Framework + nixos-hardware)
  services.power-profiles-daemon.enable = true;
  services.upower = {
    enable = true;
    # zram-only swap cannot hibernate/hybrid-sleep; shut down cleanly at critical battery
    criticalPowerAction = "PowerOff";
  };

  # Firmware (LVFS) & Thunderbolt/USB4 dock authorization
  services.fwupd.enable = true;
  services.hardware.bolt.enable = true;

  # Power button & lid behavior
  services.logind.settings.Login = {
    HandlePowerKey = "suspend";
    HandlePowerKeyLongPress = "poweroff";
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # Auto-switch power profile on AC/battery transitions (still overridable via Waybar / powerprofilesctl)
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ACTION=="change", ATTR{online}=="1", RUN+="${pkgs.systemd}/bin/systemd-run --no-block ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced"
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ACTION=="change", ATTR{online}=="0", RUN+="${pkgs.systemd}/bin/systemd-run --no-block ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set power-saver"
  '';

  systemd.services.power-profile-init = {
    description = "Set initial power profile based on AC power state";
    after = [ "power-profiles-daemon.service" ];
    requires = [ "power-profiles-daemon.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      ac_online=0
      for psy in /sys/class/power_supply/*; do
        if [ -r "$psy/type" ] && [ "$(cat "$psy/type")" = "Mains" ] && [ -r "$psy/online" ] && [ "$(cat "$psy/online")" = "1" ]; then
          ac_online=1
          break
        fi
      done
      if [ "$ac_online" = "1" ]; then
        ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced
      else
        ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set power-saver
      fi
    '';
  };

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Fingerprint reader
  services.fprintd.enable = true;
  security.pam.services = {
    login.fprintAuth = false;
    greetd.fprintAuth = false;
    hyprlock.fprintAuth = false; # hyprlock talks to fprintd natively over D-Bus
  };
}
