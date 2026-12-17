#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-}"
if [[ -z "$HOST" ]]; then
  echo "Usage: ./install.sh <host>"
  exit 1
fi

if [[ ! -d "./hosts/$HOST" ]]; then
  echo "Unknown host: $HOST"
  exit 1
fi

CURRENT_HOST=$(hostname)
if [[ "$HOST" == "$CURRENT_HOST" ]]; then
  echo "Already running on $HOST; use 'nh os switch' instead."
  exit 1
fi

echo "==> Formatting disks for $HOST using Disko..."
sudo nix \
  --experimental-features "nix-command flakes" \
  run github:nix-community/disko/latest \
  -- \
  --mode destroy,format,mount \
  "./hosts/$HOST/disks.nix"

echo "==> Installing NixOS for $HOST..."
sudo nixos-install --no-root-passwd --flake ".#$HOST"

echo "==> Done! Reboot when ready (default user password is your username — change it with 'passwd', then run 'nh home switch' to apply user configs)."
