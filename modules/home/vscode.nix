{ pkgs, theme, ... }:
let
  # Build the custom Nord theme directly from theme/palette.json (no npm/vsce needed)
  customTheme = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "vscode-extension-jtdubs-custom-theme";
    version = "0.0.1";

    vscodeExtPublisher = "jtdubs";
    vscodeExtName = "custom-theme";
    vscodeExtUniqueId = "${vscodeExtPublisher}.${vscodeExtName}";

    dontUnpack = true;

    colorTheme = pkgs.writeText "color-theme.json" (
      theme.render ../../theme/vscode/color-theme.json
    );

    installPhase = ''
      mkdir -p "$out/share/vscode/extensions/${vscodeExtUniqueId}/themes"
      cp ${../../theme/vscode/package.json} "$out/share/vscode/extensions/${vscodeExtUniqueId}/package.json"
      cp "$colorTheme" "$out/share/vscode/extensions/${vscodeExtUniqueId}/themes/color-theme.json"
    '';
  };
in
{
  programs.vscode = {
    enable = true;
    package = pkgs.unstable.vscode.fhs;
    mutableExtensionsDir = false;

    profiles.default.extensions =
      [ customTheme ]
      ++ (with pkgs.vscode-marketplace; [
        dbaeumer.vscode-eslint
        github.vscode-github-actions
        golang.go
        google.gemini-cli-vscode-ide-companion
        llvm-vs-code-extensions.vscode-clangd
        meta.pyrefly
        ms-python.debugpy
        ms-python.python
        ms-python.vscode-python-envs
        rust-lang.rust-analyzer
        shopify.ruby-lsp
        vscodevim.vim
      ]);
  };

  # Declarative, read-only VS Code settings & keybindings (themed from theme/palette.json)
  xdg.configFile = {
    "Code/User/settings.json".text = theme.render ../../config/Code/User/settings.json;
    "Code/User/keybindings.json".text = theme.render ../../config/Code/User/keybindings.json;
  };
}
