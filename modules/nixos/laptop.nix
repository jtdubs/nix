{ ... }:
{
  # Power management (pairs cleanly with Framework + nixos-hardware)
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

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
