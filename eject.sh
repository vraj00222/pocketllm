#!/bin/bash

USB_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "  PocketLLM — Safe Eject"
echo ""

# ─── Kill Ollama processes launched from this USB ───
OLLAMA_PIDS=$(pgrep -f "$USB_DIR/bin/ollama" 2>/dev/null || true)
if [ -n "$OLLAMA_PIDS" ]; then
  echo "Stopping Ollama (PID: $OLLAMA_PIDS)..."
  echo "$OLLAMA_PIDS" | xargs kill 2>/dev/null || true
  sleep 2
  # Force kill if still running
  for pid in $OLLAMA_PIDS; do
    if kill -0 "$pid" 2>/dev/null; then
      kill -9 "$pid" 2>/dev/null || true
    fi
  done
fi

# ─── Kill UI server if running ───
UI_PIDS=$(pgrep -f "http.server.*--directory.*$USB_DIR/ui" 2>/dev/null || true)
if [ -n "$UI_PIDS" ]; then
  echo "Stopping web UI..."
  echo "$UI_PIDS" | xargs kill 2>/dev/null || true
fi

# ─── Flush writes ───
sync

echo "All processes stopped. Safe to eject your USB drive."
echo ""
