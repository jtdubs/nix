{
  lib,
  pkgs,
  theme,
  ...
}:
{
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

  # Themed Wayland desktop configs (rendered from theme/palette.json)
  xdg.configFile = {
    "foot/foot.ini".text = theme.render ../../config/foot/foot.ini;
    "fuzzel/fuzzel.ini".text = theme.render ../../config/fuzzel/fuzzel.ini;
    "hypr/hypridle.conf".source = lib.mkDefault ../../config/hypr/hypridle.conf;
    "hypr/hyprlock.conf".text = theme.render ../../config/hypr/hyprlock.conf;
    "leaf/config.kdl".text = theme.render ../../config/leaf/config.kdl;
    "mako/config".text = theme.render ../../config/mako/config;
    "satty/config.toml".text = theme.render ../../config/satty/config.toml;
    "swayosd/style.css".text = theme.render ../../config/swayosd/style.css;
    "waybar/config".text = theme.render ../../config/waybar/config;
    "waybar/style.css".text = theme.render ../../config/waybar/style.css;
    "waybar/scripts/mullvad.sh" = {
      source = ../../config/waybar/scripts/mullvad.sh;
      executable = true;
    };
  };

  # On-screen display for volume & brightness
  services.swayosd.enable = true;

  # Graphical session daemons (managed via graphical-session.target)
  systemd.user = {
    startServices = "sd-switch";

    services = {
      waybar = {
        Unit = {
          Description = "Highly customizable Wayland bar";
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
    brightnessctl
    foot
    fuzzel
    grim
    hyprpicker
    iwgtk
    libnotify
    loupe
    mako
    overskride
    pwvucontrol
    satty
    slurp
    waybar
    wdisplays
    wlopm
  ];
}
