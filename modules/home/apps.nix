{ pkgs, ... }:
{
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
