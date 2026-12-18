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
}
