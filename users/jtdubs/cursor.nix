{ stable, ... }:
{
  # Large pointer
  home.pointerCursor = {
    name = "Adwaita";
    package = stable.gnome.adwaita-icon-theme;
    size = 12;
    x11 = {
      enable = true;
      defaultCursor = "Adwaita";
    };
  };
}
