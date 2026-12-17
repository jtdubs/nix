{
  pkgs,
  hostName,
  username,
  ...
}:
{
  # Nix & flake settings
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "@wheel"
    ];
  };

  # nh: modern nixos-rebuild wrapper with diffs & automatic GC
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 14d --keep 5";
    };
    flake = "/home/${username}/dev/nix";
  };

  # Bootloader
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  # Networking
  networking = {
    inherit hostName;
    nftables.enable = true;
    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
    };
    wireless.iwd = {
      enable = true;
      settings.Settings.AutoConnect = true;
    };
  };

  # Mullvad VPN
  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  # Compressed in-RAM swap
  zramSwap.enable = true;

  # Incus system containers & VMs
  virtualisation.incus.enable = true;

  # Locale & timezone
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Audio (PipeWire)
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Security
  security.polkit.enable = true;
  security.sudo.wheelNeedsPassword = false;

  # Printing
  services.printing = {
    enable = true;
    drivers = [ pkgs.brlaser ];
  };
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  hardware.printers = {
    ensurePrinters = [
      {
        name = "Brother_HL-L2370DW";
        location = "Home";
        deviceUri = "http://brw802bf96c8917.home.dubs.zone:631/ipp";
        model = "drv:///cupsfilters.drv/pwgrast.ppd";
      }
    ];
    ensureDefaultPrinter = "Brother_HL-L2370DW";
  };

  # SSH (key-based auth enabled out of the box)
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
  };

  # User account
  programs.zsh.enable = true;
  users.users.${username} = {
    isNormalUser = true;
    description = "Justin Dubs";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "video"
      "podman"
      "incus-admin"
    ];
    shell = pkgs.zsh;
    initialPassword = username;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOqUDGX4cXBDMZLeZliU3XmUKqNwupeGvyOiDmrIaXc7 jtdubs@boulder"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK2X81grk/FKpNBGDCW3bMs9HmTtpLc46c+/wANxuvpH jtdubs@pebble"
    ];
  };
}
