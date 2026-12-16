{ pkgs, theme, ... }:
{
  # Declarative Antigravity (Hub) & VS Code settings (themed from theme/palette.json)
  home.file.".gemini/config/config.json".text =
    theme.render ../../config/gemini/config/config.json;

  xdg.configFile = {
    "Code/User/settings.json".text = theme.render ../../config/Code/User/settings.json;
    "Code/User/keybindings.json".text = theme.render ../../config/Code/User/keybindings.json;
  };

  home.packages =
    (with pkgs; [
      gimp
      (google-chrome.override {
        commandLineArgs = [
          "--enable-features=UseOzonePlatform"
          "--ozone-platform=wayland"
        ];
      })
      remmina
      vlc
    ])
    ++ (with pkgs.unstable; [
      antigravity-hub
      blender
      inkscape
      vscode
    ]);
}
