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
    "hypr/hypridle.conf".source = lib.mkDefault ../../config/hypr/hypridle.conf;
    "hypr/hyprlock.conf".text = theme.render ../../config/hypr/hyprlock.conf;
    "leaf/config.kdl".text = theme.render ../../config/leaf/config.kdl;
    "mako/config".text = theme.render ../../config/mako/config;
    "sway/config".text = theme.render ../../config/sway/config;
    "tofi/config".text = theme.render ../../config/tofi/config;
    "waybar/config".text = theme.render ../../config/waybar/config;
    "waybar/style.css".text = theme.render ../../config/waybar/style.css;
    "waybar/scripts/mullvad.sh" = {
      source = ../../config/waybar/scripts/mullvad.sh;
      executable = true;
    };
    "wob/wob.ini".text = theme.render ../../config/wob/wob.ini;
  };

  # Graphical session daemons (shared across leaf and sway via graphical-session.target)
  systemd.user = {
    startServices = "sd-switch";

    services = {
      waybar = {
        Unit = {
          Description = "Highly customizable Wayland bar for Sway and Wlroots based compositors";
          Documentation = "https://github.com/Alexays/Waybar/wiki/";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
          Requisite = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${pkgs.waybar}/bin/waybar";
          ExecReload = "${pkgs.coreutils}/bin/kill -SIGUSR2 $MAINPID";
          Restart = "on-failure";
          RestartSec = 1;
        };
        Install = {
          WantedBy = [ "graphical-session.target" ];
        };
      };

      mako = {
        Unit = {
          Description = "Lightweight Wayland notification daemon";
          Documentation = "man:mako(1)";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
          Requisite = [ "graphical-session.target" ];
        };
        Service = {
          Type = "dbus";
          BusName = "org.freedesktop.Notifications";
          ExecStart = "${pkgs.mako}/bin/mako";
          ExecReload = "${pkgs.mako}/bin/makoctl reload";
          Restart = "on-failure";
          RestartSec = 1;
        };
        Install = {
          WantedBy = [ "graphical-session.target" ];
        };
      };
    };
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
    overskride
    pavucontrol
    pulseaudio
    seahorse
    slurp
    swaybg
    tofi
    waybar
    wdisplays
    wlopm
    wob
  ];
}
