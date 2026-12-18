{ ... }:
{
  # Laptop idle profile (dim -> lock -> DPMS off -> suspend)
  xdg.configFile."hypr/hypridle.conf".source = ../../config/hypr/hypridle-laptop.conf;

  # Low-battery desktop notifications via mako (20% warning, 10% critical, 5% danger)
  services.batsignal = {
    enable = true;
    extraArgs = [
      "-w"
      "20"
      "-c"
      "10"
      "-d"
      "5"
    ];
  };

  # Host-specific Sway monitor & lid configuration for pebble (Framework 13)
  xdg.configFile."sway/outputs.conf".text = ''
    set $laptop "eDP-1"

    output $laptop {
        mode 2256x1504@59.999Hz
        position 1920 0
        scale 1.5
        scale_filter smart
    }

    output "DP-1" {
        mode 3840x2160@60Hz
        position 0 0
        scale 2
        scale_filter smart
    }

    output "DP-2" {
        mode 3840x2160@60Hz
        position 0 0
        scale 2
        scale_filter smart
    }

    focus output "DP-1"

    workspace 1 output "DP-1"
    workspace 2 output $laptop

    bindswitch --reload --locked lid:on output $laptop disable
    bindswitch --reload --locked lid:off output $laptop enable
  '';
}
