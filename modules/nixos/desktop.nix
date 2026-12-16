{
  inputs,
  pkgs,
  ...
}:
let
  leafPkg = inputs.leaf.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.unstable.libgbm ];
    cargoBuildFlags = (old.cargoBuildFlags or [ ]) ++ [ "--ignore-rust-version" ];
    postFixup = (old.postFixup or "") + ''
      patchelf --add-rpath "${pkgs.lib.makeLibraryPath [ pkgs.unstable.libgbm ]}" "$out/bin/leaf"
    '';
    passthru = (old.passthru or { }) // {
      providedSessions = [ "leaf" ];
    };
  });
in
{
  # Graphics & firmware
  hardware = {
    enableAllFirmware = true;
    graphics.enable = true;
  };

  # Wayland / Sway
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # Register Wayland sessions for greetd/tuigreet (sway and leaf)
  services.displayManager.sessionPackages = [
    pkgs.sway
    leafPkg
  ];
  environment.pathsToLink = [ "/share/wayland-sessions" ];
  systemd.packages = [ leafPkg ];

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

  # Keyring & PAM
  services.gnome.gnome-keyring.enable = true;
  security.pam.services = {
    greetd.enableGnomeKeyring = true;
    swaylock = { };
  };

  # Polkit authentication agent (Wayland)
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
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
    foot # fallback terminal
    leafPkg
    polkit_gnome
    xdg-utils
    wl-clipboard
  ];
}
