#!/bin/bash
set -euo pipefail

USB_NAME="${1:-}"
OS="$(uname -s)"

# ─── Find USB ───
if [ -n "$USB_NAME" ]; then
  USB_TARGET="/Volumes/$USB_NAME/pocketllm"
else
  # Auto-detect: look for a USB with pocketllm/ on it
  for vol in /Volumes/*/; do
    if [ -f "${vol}pocketllm/launch.sh" ] 2>/dev/null; then
      USB_TARGET="${vol}pocketllm"
      break
    fi
  done
fi

if [ -z "${USB_TARGET:-}" ] || [ ! -d "$USB_TARGET" ]; then
  echo "Error: Could not find PocketLLM on any USB drive."
  echo "Usage: ./sync.sh <usb-volume-name>"
  echo "       ./sync.sh vrajusb"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "  PocketLLM Sync"
echo "  From: $SCRIPT_DIR"
echo "  To:   $USB_TARGET"
echo ""

# ─── Sync project files (not models, not binaries) ───
rsync -av --delete \
  --exclude 'bin/ollama-*' \
  --exclude 'models/blobs/' \
  --exclude 'models/manifests/' \
  --exclude 'context/history.db' \
  --exclude 'context/vault.key' \
  --exclude 'ui/config.js' \
  --exclude '.git/' \
  --exclude '.gitkeep' \
  --exclude '.DS_Store' \
  "$SCRIPT_DIR/" "$USB_TARGET/"

echo ""
echo "Synced. Models and binaries untouched."
echo ""
