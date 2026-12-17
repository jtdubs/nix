# nix

Multi-host NixOS + Home Manager configuration.

## Structure

- `flake.nix` — Flake inputs, `pkgs.unstable` overlay, and `mkHost` / `mkHome` builders
- `theme/` — Centralized Nord palette (`palette.json`) and `${palette.*}` template renderer (`lib.nix`)
- `config/` — Plain, syntax-highlighted app configs using `${palette.*}` placeholders
- `modules/nixos/` — Shared OS modules (`core`, `desktop`, `dev-compat`, `laptop`, `nvidia`)
- `modules/home/` — Shared Home Manager modules (`core`, `desktop`, `apps`)
- `hosts/` — Per-machine definitions (`pebble`, and future hosts like `beefcake`)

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
./install.sh pebble
```
