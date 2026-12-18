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

  # Wayland compositor (leaf)
  programs.dconf.enable = true;
  programs.leaf.enable = true;

  # Lightweight Wayland greeter (greetd + tuigreet)
  # Automatically discovers Wayland sessions registered in sessionPackages (leaf)
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions /run/current-system/sw/share/wayland-sessions --cmd leaf";
        user = "greeter";
      };
    };
  };

  # Keyring, lock screen & PAM
  services.gnome.gnome-keyring.enable = true;
  programs.hyprlock.enable = true; # also enables services.hypridle and PAM hyprlock
  systemd.user.services.hypridle.path = with pkgs; [
    brightnessctl
    wlopm
  ];
  security.pam.services = {
    greetd.enableGnomeKeyring = true;
  };

  # Polkit authentication agent (Wayland GTK4)
  security.soteria.enable = true;

  # XDG Desktop Portals (screen sharing, file pickers, etc.)
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Graphical file manager (Thunar + GVfs for Trash/USB/SFTP + Tumbler thumbnails)
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };
  programs.xfconf.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;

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
    file-roller # archive backend for thunar-archive-plugin
    piper # GUI for ratbagd (Logitech G502 X)
    xdg-utils
    wl-clipboard
  ];
}
