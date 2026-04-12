#!/bin/bash
set -euo pipefail

# ─── Resolve paths ───
USB_DIR="$(cd "$(dirname "$0")" && pwd)"
OS="$(uname -s)"
ARCH="$(uname -m)"

echo ""
echo "  PocketLLM v0.1.0"
echo "  USB:  $USB_DIR"
echo "  OS:   $OS ($ARCH)"
echo ""

# ─── Select correct binary ───
case "$OS" in
  Darwin) OLLAMA="$USB_DIR/bin/ollama-darwin" ;;
  Linux)  OLLAMA="$USB_DIR/bin/ollama-linux" ;;
  *)      echo "Error: Unsupported OS: $OS" ; exit 1 ;;
esac

if [ ! -x "$OLLAMA" ]; then
  echo "Error: Ollama binary not found: $OLLAMA"
  echo "Run ./setup.sh first."
  exit 1
fi

# ─── Set environment ───
export OLLAMA_MODELS="$USB_DIR/models"
export OLLAMA_HOME="$USB_DIR/config"
export OLLAMA_HOST="127.0.0.1:11434"

# Point to bundled GPU/inference libraries
if [ -d "$USB_DIR/bin/lib" ]; then
  export DYLD_LIBRARY_PATH="$USB_DIR/bin/lib:${DYLD_LIBRARY_PATH:-}"
  export LD_LIBRARY_PATH="$USB_DIR/bin/lib:${LD_LIBRARY_PATH:-}"
fi

# ─── Find available port ───
find_port() {
  local port="$1"
  while lsof -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; do
    port=$((port + 1))
  done
  echo "$port"
}

API_PORT=$(find_port 11434)
UI_PORT=$(find_port 8080)
export OLLAMA_HOST="127.0.0.1:$API_PORT"

# ─── Cleanup on exit ───
OLLAMA_PID=""
UI_PID=""

cleanup() {
  echo ""
  echo "Shutting down PocketLLM..."
  [ -n "$OLLAMA_PID" ] && kill "$OLLAMA_PID" 2>/dev/null && wait "$OLLAMA_PID" 2>/dev/null || true
  [ -n "$UI_PID" ] && kill "$UI_PID" 2>/dev/null || true
  sync
  echo "Safe to eject your USB drive."
  exit 0
}
trap cleanup INT TERM EXIT

# ─── Start Ollama server ───
echo "Starting Ollama server on port $API_PORT..."
"$OLLAMA" serve &
OLLAMA_PID=$!

# ─── Wait for server ready ───
echo "Waiting for Ollama API..."
for i in $(seq 1 30); do
  if curl -s "http://127.0.0.1:$API_PORT/api/tags" > /dev/null 2>&1; then
    break
  fi
  if ! kill -0 "$OLLAMA_PID" 2>/dev/null; then
    echo "Error: Ollama failed to start."
    exit 1
  fi
  sleep 0.5
done

if ! curl -s "http://127.0.0.1:$API_PORT/api/tags" > /dev/null 2>&1; then
  echo "Error: Ollama API not responding after 15s."
  exit 1
fi

# ─── Check models ───
MODEL_COUNT=$(curl -s "http://127.0.0.1:$API_PORT/api/tags" | grep -o '"name"' | wc -l | tr -d ' ')
echo "Models available: $MODEL_COUNT"

if [ "$MODEL_COUNT" -eq 0 ]; then
  echo ""
  echo "No models found on this drive."
  echo "Pull one with:  OLLAMA_MODELS=$USB_DIR/models $OLLAMA pull <model>"
  echo ""
fi

# ─── Detect default model ───
# Use config if set, otherwise pick the first model on the drive
DEFAULT_MODEL=""
if [ -f "$USB_DIR/config/settings.json" ]; then
  DEFAULT_MODEL=$(grep -o '"default_model"[[:space:]]*:[[:space:]]*"[^"]*"' "$USB_DIR/config/settings.json" 2>/dev/null | head -1 | sed 's/.*"default_model"[[:space:]]*:[[:space:]]*"//' | sed 's/"//')
fi

if [ -z "$DEFAULT_MODEL" ] && [ "$MODEL_COUNT" -gt 0 ]; then
  DEFAULT_MODEL=$(curl -s "http://127.0.0.1:$API_PORT/api/tags" | grep -o '"name":"[^"]*"' | head -1 | sed 's/"name":"//;s/"//')
  echo "Auto-detected model: $DEFAULT_MODEL"
fi

# ─── Serve Web UI ───
if [ -f "$USB_DIR/ui/index.html" ]; then
  # Write runtime config so UI knows the API port
  cat > "$USB_DIR/ui/config.js" << JSEOF
window.POCKETLLM = {
  apiPort: $API_PORT,
  apiBase: "http://127.0.0.1:$API_PORT"
};
JSEOF

  echo "Starting web UI on http://localhost:$UI_PORT"
  python3 -m http.server "$UI_PORT" --bind 127.0.0.1 --directory "$USB_DIR/ui" > /dev/null 2>&1 &
  UI_PID=$!

  # Open browser on macOS
  if [ "$OS" = "Darwin" ]; then
    sleep 1
    open "http://localhost:$UI_PORT" 2>/dev/null || true
  fi
fi

# ─── Ready ───
echo ""
echo "────────────────────────────────────────"
echo "  PocketLLM is ready!"
echo "  API:   http://127.0.0.1:$API_PORT"
[ -n "$UI_PID" ] && echo "  UI:    http://localhost:$UI_PORT"
[ -n "$DEFAULT_MODEL" ] && echo "  Model: $DEFAULT_MODEL"
echo "  Ctrl+C to shutdown"
echo "────────────────────────────────────────"
echo ""

# ─── Interactive chat if a model is available ───
if [ "$MODEL_COUNT" -gt 0 ] && [ -n "$DEFAULT_MODEL" ]; then
  "$OLLAMA" run "$DEFAULT_MODEL"
else
  echo "Ollama server running. Use the web UI or run:"
  echo "  OLLAMA_HOST=127.0.0.1:$API_PORT $OLLAMA run <model>"
  echo ""
  # Keep alive until Ctrl+C
  wait "$OLLAMA_PID"
fi
