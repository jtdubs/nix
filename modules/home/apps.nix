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

  chromeWebgpu = pkgs.writeShellScriptBin "google-chrome-webgpu" ''
    exec ${pkgs.google-chrome}/bin/google-chrome-stable \
      --user-data-dir="$HOME/.config/google-chrome-webgpu" \
      --class=google-chrome-webgpu \
      --ozone-platform=x11 \
      --use-gl=angle \
      --use-angle=vulkan \
      --enable-unsafe-webgpu \
      --enable-features=Vulkan,DefaultANGLEVulkan,VulkanFromANGLE \
      --ignore-gpu-blocklist \
      "$@"
  '';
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

  xdg.desktopEntries.google-chrome-webgpu = {
    name = "Google Chrome (WebGPU)";
    genericName = "Web Browser";
    comment = "Google Chrome with X11 + Vulkan WebGPU enabled";
    exec = "${chromeWebgpu}/bin/google-chrome-webgpu %U";
    icon = "google-chrome";
    terminal = false;
    categories = [
      "Network"
      "WebBrowser"
    ];
    mimeType = [
      "text/html"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ];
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
      remmina
      vlc
    ])
    ++ (with pkgs.unstable; [
      blender
      inkscape
    ])
    ++ [
      chromeWebgpu
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-hub
      fullstackPkg
    ];
}
