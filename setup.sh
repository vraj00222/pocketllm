#!/bin/bash
set -euo pipefail

USB_DIR="$(cd "$(dirname "$0")" && pwd)"
OS="$(uname -s)"
ARCH="$(uname -m)"

echo ""
echo "  PocketLLM Setup"
echo "  Installing to: $USB_DIR"
echo ""

# ─── Create directory structure ───
mkdir -p "$USB_DIR"/{bin,models,context,ui,config}

# ─── Download Ollama binary ───
OLLAMA_VERSION="v0.6.2"
BASE_URL="https://github.com/ollama/ollama/releases/download/$OLLAMA_VERSION"

download_binary() {
  local os="$1"
  local target="$2"

  if [ -f "$target" ]; then
    echo "Binary already exists: $target"
    return
  fi

  echo "Downloading Ollama $OLLAMA_VERSION for $os..."
  curl -L --progress-bar "$BASE_URL/$os" -o "$target"
  chmod +x "$target"
  echo "Done."
}

case "$OS" in
  Darwin)
    download_binary "ollama-darwin" "$USB_DIR/bin/ollama-darwin"
    OLLAMA_BIN="$USB_DIR/bin/ollama-darwin"
    ;;
  Linux)
    if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
      download_binary "ollama-linux-arm64" "$USB_DIR/bin/ollama-linux"
    else
      download_binary "ollama-linux-amd64" "$USB_DIR/bin/ollama-linux"
    fi
    OLLAMA_BIN="$USB_DIR/bin/ollama-linux"
    ;;
  *)
    echo "Error: Unsupported OS: $OS"
    exit 1
    ;;
esac

# ─── Download both platforms if requested ───
if [ "${1:-}" = "--all-platforms" ]; then
  echo "Downloading binaries for all platforms..."
  download_binary "ollama-darwin" "$USB_DIR/bin/ollama-darwin"
  download_binary "ollama-linux-amd64" "$USB_DIR/bin/ollama-linux"
fi

# ─── Write default config if not present ───
if [ ! -f "$USB_DIR/config/settings.json" ]; then
  cat > "$USB_DIR/config/settings.json" << 'EOF'
{
  "default_model": "",
  "context_length": 4096,
  "ui_port": 8080,
  "save_history": true
}
EOF
  echo "Created default config."
fi

if [ ! -f "$USB_DIR/config/models.json" ]; then
  cat > "$USB_DIR/config/models.json" << 'EOF'
{
  "recommended": [
    { "name": "gemma4:e2b", "size_gb": 7.2, "ram_gb": 9, "context": "128K", "description": "Google Gemma 4 — lightweight, fast" },
    { "name": "gemma4:e4b", "size_gb": 9.6, "ram_gb": 11, "context": "128K", "description": "Google Gemma 4 — best balance of quality and speed" },
    { "name": "phi3:mini", "size_gb": 2.3, "ram_gb": 3, "context": "4K", "description": "Microsoft Phi-3 — tiny and quick" },
    { "name": "mistral:7b", "size_gb": 4.1, "ram_gb": 5, "context": "32K", "description": "Mistral 7B — strong general-purpose" },
    { "name": "llama3.1:8b", "size_gb": 4.7, "ram_gb": 6, "context": "128K", "description": "Meta Llama 3.1 — great all-rounder" }
  ]
}
EOF
  echo "Created model registry."
fi

# ─── Optional: pull a model ───
if [ -n "${1:-}" ] && [ "$1" != "--all-platforms" ]; then
  MODEL="$1"
  echo ""
  echo "Pulling model: $MODEL"
  echo "This may take a while depending on model size and connection speed."
  echo ""

  export OLLAMA_MODELS="$USB_DIR/models"
  export OLLAMA_HOME="$USB_DIR/config"

  "$OLLAMA_BIN" serve &
  SETUP_PID=$!
  sleep 3

  "$OLLAMA_BIN" pull "$MODEL"

  # Set as default model
  if command -v python3 >/dev/null 2>&1; then
    python3 -c "
import json
with open('$USB_DIR/config/settings.json', 'r') as f:
    cfg = json.load(f)
cfg['default_model'] = '$MODEL'
with open('$USB_DIR/config/settings.json', 'w') as f:
    json.dump(cfg, f, indent=2)
" 2>/dev/null || true
  fi

  kill "$SETUP_PID" 2>/dev/null
  wait "$SETUP_PID" 2>/dev/null || true

  echo ""
  echo "Model '$MODEL' ready."
fi

echo ""
echo "────────────────────────────────────────"
echo "  PocketLLM setup complete!"
echo ""
echo "  To pull a model:"
echo "    ./setup.sh gemma4:e4b"
echo ""
echo "  To start:"
echo "    ./launch.sh"
echo "────────────────────────────────────────"
echo ""
