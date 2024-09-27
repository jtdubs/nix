{ config, unstable, ... }:
let
  palette = config.colorScheme.palette;
in
{
  xdg.configFile."fuzzel/fuzzel.ini".text = ''
    font=FiraCode Nerd Fond

    [colors]
    background=${palette.night1}ff
    text=${palette.snow1}ff
    match=${palette.auroraGreen}ff
    selection=${palette.frost0}ff
    selection-text=${palette.night1}ff
    selection-match=${palette.snow0}ff
    border=${palette.night0}ff

    [border]
    width=2
    radius=2
  '';
}
