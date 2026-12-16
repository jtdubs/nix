# nix

Multi-host NixOS + Home Manager configuration.

## Structure

- `flake.nix` — Flake inputs, `pkgs.unstable` overlay, and `mkHost` builder
- `theme/` — Centralized Nord palette (`palette.json`) and `${palette.*}` template renderer (`lib.nix`)
- `config/` — Plain, syntax-highlighted app configs using `${palette.*}` placeholders
- `modules/nixos/` — Shared OS modules (`core`, `desktop`, `dev-compat`, `laptop`, `nvidia`)
- `modules/home/` — Shared Home Manager modules (`core`, `desktop`, `apps`)
- `hosts/` — Per-machine definitions (`pebble`, and future hosts like `beefcake`)

## Day-to-Day Usage

```bash
# Apply OS + Home Manager changes (with clean diffs)
nh os switch

# Update flake inputs and rebuild
nix flake update && nh os switch
```

## Fresh Install (from NixOS Minimal ISO)

```bash
git clone https://github.com/jtdubs/nix.git
cd nix
./install.sh pebble
```
