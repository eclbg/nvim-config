#!/usr/bin/env bash
set -euo pipefail

REPO_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LAZY_LOCKFILES_BACKUP_DIR="$REPO_PATH/lazy-lockfile-backups"
NVIM_APPNAME="${NVIM_APPNAME:-nvim}"
NVIM_CONFIG_PATH="${XDG_CONFIG_HOME:-$HOME/.config}/$NVIM_APPNAME"
USE_LOCKFILE=true

while [ "$#" -gt 0 ]; do
  case "$1" in
    --upgrade-plugins) USE_LOCKFILE=false; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

# Backup the old lockfile
mkdir -p "$LAZY_LOCKFILES_BACKUP_DIR/$NVIM_APPNAME"
if [ -f "$NVIM_CONFIG_PATH/lazy-lock.json" ]; then
  cp "$NVIM_CONFIG_PATH/lazy-lock.json" "$LAZY_LOCKFILES_BACKUP_DIR/$NVIM_APPNAME/lazy-lock.json.backup.$(date +%F_%H-%M-%S)"
fi

# Clear the nvim config directory
rm -rf "$NVIM_CONFIG_PATH"
mkdir -p "$NVIM_CONFIG_PATH"
cp -R "$REPO_PATH/nvim/." "$NVIM_CONFIG_PATH/"

# Read pins from the working tree, not the active lockfile that Lazy may rewrite.
NVIM_APPNAME="$NVIM_APPNAME" \
  NVIM_INSTALL_LOCKFILE="$REPO_PATH/nvim/lazy-lock.json" \
  NVIM_INSTALL_UPGRADE="$([ "$USE_LOCKFILE" = false ] && echo 1 || echo 0)" \
  nvim --headless "+lua require('eclbg.install')" +qa

# Only an explicit upgrade writes plugin versions back to the working tree.
if [ "$USE_LOCKFILE" = false ]; then
  cp "$NVIM_CONFIG_PATH/lazy-lock.json" "$REPO_PATH/nvim/lazy-lock.json"
fi
