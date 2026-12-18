{
  inputs,
  lib,
  pkgs,
  theme,
  ...
}:
let
  fullstackPkg = inputs.fullstack.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    cargoBuildFlags = (old.cargoBuildFlags or [ ]) ++ [ "--ignore-rust-version" ];
    cargoTestFlags = (old.cargoTestFlags or [ ]) ++ [ "--ignore-rust-version" ];
  });

  geminiConfigTemplate = pkgs.writeText "gemini-config.json" (
    theme.render ../../config/gemini/config/config.json
  );
in
{
  imports = [
    ./vscode.nix
  ];

  # Antigravity mutates ~/.gemini/config/config.json at runtime (plugins, sidecars, hostname),
  # so merge our themed settings into a mutable file instead of a read-only Nix store symlink.
  home.activation.mergeGeminiConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="$HOME/.gemini/config/config.json"
    mkdir -p "$(dirname "$cfg")"
    if [ -L "$cfg" ]; then
      rm -f "$cfg"
    fi
    tmp="$(mktemp "$cfg.tmp.XXXXXX")"
    if [ -f "$cfg" ]; then
      ${pkgs.jq}/bin/jq -s '
        .[0] as $cur | .[1] as $tpl |
        ($cur * $tpl)
        | .userSettings.globalPermissionGrants.allow = (
            (($cur.userSettings.globalPermissionGrants.allow // [])
             + ($tpl.userSettings.globalPermissionGrants.allow // []))
            | unique
          )
      ' "$cfg" ${geminiConfigTemplate} > "$tmp"
    else
      cp ${geminiConfigTemplate} "$tmp"
    fi
    chmod 600 "$tmp"
    mv "$tmp" "$cfg"
  '';

  xdg.configFile = {
    "fullstack/config.kdl".source = ../../config/fullstack/config.kdl;
    "fullstack/style.css".text = theme.render ../../config/fullstack/style.css;
  };

  home.packages =
    (with pkgs; [
      bitwarden-desktop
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
      blender
      inkscape
    ])
    ++ [
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-hub
      fullstackPkg
    ];
}
