{ pkgs, ... }:
{
  # Run dynamically-linked upstream Linux binaries (Godot, Antigravity, prebuilt CLIs, etc.)
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # Core C/C++ & system libs
      stdenv.cc.cc.lib
      zlib
      zstd
      openssl
      curl
      expat
      icu
      libffi
      libuuid
      ncurses
      readline
      sqlite

      # Desktop / Electron / GUI libs
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      cairo
      cups
      dbus
      fontconfig
      freetype
      gdk-pixbuf
      glib
      gtk3
      libdrm
      libGL
      libpulseaudio
      libxkbcommon
      mesa
      nspr
      nss
      pango
      pipewire
      systemd
      vulkan-loader
      wayland

      # X11 / XWayland compat
      libX11
      libXScrnSaver
      libXcomposite
      libXcursor
      libXdamage
      libXext
      libXfixes
      libXi
      libXrandr
      libXrender
      libXtst
      libxcb
    ];
  };

  # Developer & FHS escape hatches
  environment.systemPackages = with pkgs; [
    appimage-run
    curl
    file
    gh
    git
    steam-run
    unzip
    usbutils
    wget
  ];
}
