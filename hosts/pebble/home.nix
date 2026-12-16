{ ... }:
{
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
