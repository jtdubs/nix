{
  inputs,
  pkgs,
  theme,
  ...
}:
let
  fullstackPkg = inputs.fullstack.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    cargoBuildFlags = (old.cargoBuildFlags or [ ]) ++ [ "--ignore-rust-version" ];
    cargoTestFlags = (old.cargoTestFlags or [ ]) ++ [ "--ignore-rust-version" ];
  });
in
{
  imports = [
    ./vscode.nix
  ];

  # Declarative Antigravity (Hub) & fullstack settings (themed from theme/palette.json)
  home.file.".gemini/config/config.json".text =
    theme.render ../../config/gemini/config/config.json;

  xdg.configFile = {
    "fullstack/config.kdl".source = ../../config/fullstack/config.kdl;
    "fullstack/style.css".text = theme.render ../../config/fullstack/style.css;
  };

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
    ])
    ++ [
      fullstackPkg
    ];
}
