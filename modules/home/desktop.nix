{
  lib,
  pkgs,
  theme,
  ...
}:
{
  # Nix store files have epoch-0 timestamps, so tofi-drun's cache doesn't notice new apps
  home.activation.clearTofiCache = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rm -f "$HOME/.cache/tofi-drun"
  '';

  home.sessionVariables = {
    BROWSER = "google-chrome-stable";
    NIXOS_OZONE_WL = "1";
  };

  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 16;
    gtk.enable = true;
    x11 = {
      enable = true;
      defaultCursor = "Adwaita";
    };
  };

  # System GTK3/GTK4 theming (adw-gtk3-dark + Nord palette overrides)
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    gtk3 = {
      extraConfig.gtk-application-prefer-dark-theme = true;
      extraCss = theme.render ../../config/gtk/gtk.css;
    };
    gtk4 = {
      extraConfig.gtk-application-prefer-dark-theme = true;
      extraCss = theme.render ../../config/gtk/gtk.css;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "adw-gtk3-dark";
    };
  };

  # Themed Wayland / Sway desktop configs (rendered from theme/palette.json)
  xdg.configFile = {
    "alacritty/alacritty.toml".text = theme.render ../../config/alacritty/alacritty.toml;
    "leaf/config.kdl".text = theme.render ../../config/leaf/config.kdl;
    "mako/config".text = theme.render ../../config/mako/config;
    "sway/config".text = theme.render ../../config/sway/config;
    "swaylock/config".text = theme.render ../../config/swaylock/config;
    "tofi/config".text = theme.render ../../config/tofi/config;
    "waybar/config".text = theme.render ../../config/waybar/config;
    "waybar/style.css".text = theme.render ../../config/waybar/style.css;
    "waybar/scripts/mullvad.sh" = {
      source = ../../config/waybar/scripts/mullvad.sh;
      executable = true;
    };
    "wob/wob.ini".text = theme.render ../../config/wob/wob.ini;
  };

  home.packages = with pkgs; [
    alacritty
    brightnessctl
    feh
    fuzzel
    grim
    iwgtk
    libnotify
    mako
    pavucontrol
    pulseaudio
    seahorse
    slurp
    swaybg
    swayidle
    swaylock
    tofi
    waybar
    wdisplays
    wob
  ];
}
