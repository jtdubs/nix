# Agent Orientation for `nix` (Multi-Host NixOS & Home Manager)

This repository declaratively manages the user's NixOS machines (`pebble`, `boulder`) using a single Flake with standalone Home Manager, Disko, and a centralized Nord theming system.

## Architecture & Layout

```text
flake.nix            # Inputs, unstable & vscode-marketplace overlays, mkHost builder
theme/
  palette.json       # Single source of truth for the 16-color Nord palette
  lib.nix            # theme.palette, theme.render, theme.renderString
  vscode/            # Custom VS Code theme (built directly in Nix, no npm/vsce)
config/              # Plain, syntax-highlighted app configs with ${palette.*} placeholders
modules/
  nixos/             # Shared OS modules: core, desktop, dev-compat, laptop, nvidia, gaming
  home/              # Shared Home Manager modules: core, desktop, apps, vscode
hosts/<host>/        # Per-host config: default.nix, hardware.nix, disks.nix, home.nix
install.sh           # Fresh-install script (Disko + nixos-install --no-root-passwd)
```

### Core Conventions
- **Channels & Overlays:** Base OS uses latest stable (`nixos-26.11` + `home-manager/release-26.11`). Fast-moving packages are pulled via the `pkgs.unstable.<pkg>` overlay—do **not** pass separate `stable`/`unstable` `specialArgs`.
- **Standalone Home Manager:** Home Manager is exposed separately via `homeConfigurations."<user>@<host>"` (`mkHome` in `flake.nix`). Use `nh home switch` for fast user/dotfile updates and `nh os switch` for OS-level changes.
- **Rebuild Tooling:** Use `nh os switch` and `nh home switch` (configured in `modules/nixos/core.nix`). `programs.nh.clean` handles automatic garbage collection (`--keep-since 7d --keep 5`)—do **not** also enable `nix.gc.automatic`.
- **Adding a New Host:** Create `hosts/<name>/{default.nix,hardware.nix,disks.nix,home.nix}`, import the relevant `modules/nixos/*` profiles (e.g., `nvidia.nix`, `gaming.nix`, or `laptop.nix`), and register it with `mkHost` and `mkHome` in `flake.nix`.
- **Storage Standard:** Disko GPT with a `1G` `/boot` ESP (`vfat`) and `btrfs` subvolumes (`/root`, `/home`, `/nix`) mounted with `compress=zstd,noatime`.

## Centralized Theming (`theme/`)

- **`theme/palette.json`** is the single source of truth for colors.
- **Keep configs as plain files** under `config/` using `${palette.<name>}` placeholders, and render them in Home Manager via `theme.render ../../config/<path>`.
- **Do not** embed large app configs inside Nix multiline strings (`'' ... ''`), and **do not** add third-party theming frameworks like `nix-colors`.
- **VS Code custom theme** (`theme/vscode/`) is built directly as a `stdenvNoCC` derivation in `modules/home/vscode.nix` using `theme.render`—no Node/npm/vsce required.
- **Declarative app configs:** Antigravity (`~/.gemini/config/config.json`), VS Code (`Code/User/{settings,keybindings}.json`), `leaf` (`config/leaf/config.kdl`), and `fullstack` (`config/fullstack/{config.kdl,style.css}`) are all managed declaratively and read-only.

## Desktop & Window Managers

- **Greeter:** `greetd` + `tuigreet` auto-discovers Wayland sessions registered in `services.displayManager.sessionPackages` (`sway` and `leaf`).
- **Host-specific outputs:** `config/sway/config` includes `~/.config/sway/outputs.conf`, defined per-host in `hosts/<host>/home.nix`.
- **`tofi-drun` cache:** Because `/nix/store` files have epoch-0 timestamps, `tofi-drun` won't notice new apps unless its cache is cleared. `home.activation.clearTofiCache` in `modules/home/desktop.nix` handles this automatically on every switch.

## First-Party Projects (`leaf`, `fullstack`)

- Installed system-wide as flake inputs in `flake.nix` (following `nixpkgs-unstable`).
- Promote new GitHub commits to the installed system with:
  ```bash
  nix flake update leaf fullstack && nh os switch && nh home switch
  ```
- For local development, clone the repo and use `direnv` + `nix-direnv` (`use flake` in `.envrc`) with the repo's `devShells.default`.
- To test an unpushed local checkout system-wide:
  ```bash
  nh os switch ~/dev/nix -- --override-input leaf path:/home/jtdubs/dev/leaf
  ```

## Handling Back-Level or Non-Nix Software (Escalation Ladder)

1. Pull from `pkgs.unstable.<pkg>` (or test with `nix run nixpkgs#<pkg>`).
2. Use an upstream flake input, Flatpak (`services.flatpak.enable = true`), or `appimage-run`.
3. Run upstream Linux binaries directly via `programs.nix-ld` (pre-configured with C++/desktop/GPU libs in `modules/nixos/dev-compat.nix`) or `steam-run <binary>`.
4. Use `distrobox` (on top of Podman) for throwaway experiments, `.deb` files, or vendor SDKs.
5. Write a small `.overrideAttrs` overlay for keepers that need a newer version before `nixpkgs` catches up.
- Prefer FHS-wrapped IDEs (`pkgs.unstable.vscode.fhs`, `antigravity-ide-fhs`) so extensions and LSPs work without patching.

## NixOS 26.11 / Repo Gotchas (Do Not Regress)

- **System attribute:** Use `pkgs.stdenv.hostPlatform.system` (not deprecated `pkgs.system`).
- **Mullvad VPN:** Use `services.mullvad-vpn = { enable = true; gui.enable = true; };` — do **not** set `package = pkgs.mullvad-vpn`.
- **Home Manager 26.11 options:**
  - Set `home.pointerCursor.enable = true;` explicitly.
  - Use `programs.zsh.initContent` (not `initExtra`).
  - Use `programs.git.settings` (not `userName`/`userEmail`/`extraConfig`).
- **Neovim:** Keep `programs.neovim` on the matching 26.11 `neovim-unwrapped` (mixing `pkgs.unstable.neovim-unwrapped` with 26.11's `wrapNeovim` can break desktop file patching).
- **SSH access:** `modules/nixos/core.nix` enables key-only `openssh` with the user's `beefcake` public key so hosts can be managed/debugged over SSH immediately after install.
- **Git hygiene:** Always keep `flake.lock` committed and pushed when adding or updating flake inputs.
