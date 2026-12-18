{
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.leaf.nixosModules.default ];

  # Graphics & firmware
  hardware = {
    enableAllFirmware = true;
    graphics.enable = true;
  };

  # Wayland compositors (leaf + sway)
  programs.dconf.enable = true;
  programs.leaf.enable = true;

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # Register sway session alongside leaf (leaf is registered by programs.leaf)
  services.displayManager.sessionPackages = [
    pkgs.sway
  ];

  # Lightweight Wayland greeter (greetd + tuigreet)
  # Automatically discovers Wayland sessions (sway, and later leaf), defaulting to sway
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions /run/current-system/sw/share/wayland-sessions --cmd sway";
        user = "greeter";
      };
    };
  };

  # Keyring, lock screen & PAM
  services.gnome.gnome-keyring.enable = true;
  programs.hyprlock.enable = true; # also enables services.hypridle and PAM hyprlock
  security.pam.services = {
    greetd.enableGnomeKeyring = true;
  };

  # Polkit authentication agent (Wayland)
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    requisite = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # XDG Desktop Portals (screen sharing, file pickers, etc.)
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Power profiles (Waybar indicator & balanced/performance/power-saver switching)
  services.power-profiles-daemon.enable = true;

  # Gaming mouse configuration daemon (Logitech G502 X via Piper)
  services.ratbagd.enable = true;

  # Flatpak for upstream GUI apps when desired
  services.flatpak.enable = true;

  # System-wide fonts
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    noto-fonts
    noto-fonts-color-emoji
  ];

  # Wayland hints for Electron/Chromium apps
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  environment.systemPackages = with pkgs; [
    piper # GUI for ratbagd (Logitech G502 X)
    polkit_gnome
    xdg-utils
    wl-clipboard
  ];
}
