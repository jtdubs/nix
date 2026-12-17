{ ... }:
{
  # Host-specific Sway monitor configuration for boulder (desktop)
  xdg.configFile."sway/outputs.conf".text = ''
    output "HDMI-A-1" {
        position 0 0
        scale 1
    }

    output "DP-1" {
        position 0 0
        scale 1
    }
  '';
}
