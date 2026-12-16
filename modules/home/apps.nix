{ pkgs, theme, ... }:
{
  imports = [
    ./vscode.nix
  ];

  # Declarative Antigravity (Hub) settings (themed from theme/palette.json)
  home.file.".gemini/config/config.json".text =
    theme.render ../../config/gemini/config/config.json;

  home.packages =
    (with pkgs; [
      calibre
      gimp
      (google-chrome.override {
        commandLineArgs = [
          "--enable-features=UseOzonePlatform"
          "--ozone-platform=wayland"
        ];
      })
      mpv
      remmina
      vlc
    ])
    ++ (with pkgs.unstable; [
      antigravity-hub
      blender
      inkscape
    ]);
}
