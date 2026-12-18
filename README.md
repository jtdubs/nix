# nix

Multi-host NixOS + standalone Home Manager configuration.

> Personal configuration shared for reference—feel free to borrow anything useful, though this repo isn't set up for external contributions.

## Highlights

- **Standalone Home Manager + `nh`:** Fast user/dotfile rebuilds (`nh home switch`) decoupled from OS rebuilds (`nh os switch`), with automatic GC via `programs.nh.clean`.
- **Single-channel base + `pkgs.unstable` overlay:** NixOS `26.11` base with selective unstable packages via `pkgs.unstable.<pkg>`.
- **Declarative Disko storage:** GPT + `1G` `/boot` ESP and `btrfs` subvolumes (`/root`, `/home`, `/nix`) with `compress=zstd,noatime`.
- **Centralized Nord theming:** Plain, syntax-highlighted app configs under `config/` using `${palette.*}` placeholders rendered from `theme/palette.json` via `theme/lib.nix`—including a custom VS Code theme built directly in Nix without npm/vsce.
- **Wayland desktop:** [`leaf`](https://github.com/jtdubs/leaf) compositor, [`fullstack`](https://github.com/jtdubs/fullstack), `greetd` + `tuigreet`, `waybar`, `foot`, `fuzzel`, `mako`, and `hyprlock`/`hypridle`.

## Hosts

| Host | Hardware | Profiles & Notes |
| --- | --- | --- |
| `pebble` | Framework Laptop (13th-gen Intel) | `nixos-hardware`, `laptop`, `thermald`, latest kernel, 80% battery charge limit |
| `boulder` | Desktop (AMD + NVIDIA) | `nvidia`, `gaming`, `scx_lavd` scheduler, `liquidctl` AIO curve, `openrgb` LEDs-off |

## Structure

- `flake.nix` — Flake inputs, `pkgs.unstable` & VS Code marketplace overlays, `mkHost` / `mkHome` builders, and dev shell
- `theme/` — Centralized Nord palette (`palette.json`), `${palette.*}` template renderer (`lib.nix`), and Nix-built VS Code theme (`vscode/`)
- `config/` — Plain app configs using `${palette.*}` placeholders
- `modules/nixos/` — Shared OS modules (`core`, `desktop`, `dev-compat`, `gaming`, `laptop`, `nvidia`)
- `modules/home/` — Shared Home Manager modules (`core`, `desktop`, `apps`, `vscode`)
- `hosts/` — Per-machine definitions (`pebble`, `boulder`)
- `install.sh` — Fresh-install helper (Disko + `nixos-install`)

## Day-to-Day Usage

```bash
# Apply Home Manager / dotfile changes (fast, no sudo, no boot entries)
nh home switch

# Apply NixOS system-level changes
nh os switch

# Update flake inputs and rebuild everything
nix flake update && nh os switch && nh home switch
```

## Fresh Install (from NixOS Minimal ISO)

```bash
git clone https://github.com/jtdubs/nix.git
cd nix
./install.sh <host>
```

## License

[MIT-0](LICENSE)
