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
mkdir -p "$USB_DIR/bin/lib"

# ─── Install Ollama runtime ───
install_darwin() {
  local BIN_DIR="$USB_DIR/bin"

  # Check if Ollama.app is installed locally — copy from there (fastest)
  if [ -d "/Applications/Ollama.app/Contents/Resources" ]; then
    local SRC="/Applications/Ollama.app/Contents/Resources"
    echo "Found Ollama.app — copying runtime..."

    cp -f "$SRC/ollama" "$BIN_DIR/ollama-darwin"
    chmod +x "$BIN_DIR/ollama-darwin"

    # Copy inference libraries (required for GPU acceleration)
    cp -f "$SRC"/libggml-base*.dylib "$BIN_DIR/lib/" 2>/dev/null || true
    cp -f "$SRC"/libggml-cpu*.so "$BIN_DIR/lib/" 2>/dev/null || true
    cp -Rf "$SRC"/mlx_metal_v3 "$BIN_DIR/lib/" 2>/dev/null || true
    cp -Rf "$SRC"/mlx_metal_v4 "$BIN_DIR/lib/" 2>/dev/null || true

    echo "Done — copied binary + GPU libraries."
    return
  fi

  # Fallback: download from GitHub
  if [ -f "$BIN_DIR/ollama-darwin" ]; then
    echo "Binary already exists: $BIN_DIR/ollama-darwin"
    return
  fi

  local OLLAMA_VERSION="v0.6.2"
  local BASE_URL="https://github.com/ollama/ollama/releases/download/$OLLAMA_VERSION"
  echo "Downloading Ollama $OLLAMA_VERSION..."
  curl -L --progress-bar "$BASE_URL/ollama-darwin" -o "$BIN_DIR/ollama-darwin"
  chmod +x "$BIN_DIR/ollama-darwin"
  echo "Done."
  echo "Note: GPU libraries not included — install Ollama.app and re-run setup for full performance."
}

install_linux() {
  local BIN_DIR="$USB_DIR/bin"

  if [ -f "$BIN_DIR/ollama-linux" ]; then
    echo "Binary already exists: $BIN_DIR/ollama-linux"
    return
  fi

  local OLLAMA_VERSION="v0.6.2"
  local BASE_URL="https://github.com/ollama/ollama/releases/download/$OLLAMA_VERSION"
  local SUFFIX="amd64"
  if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
    SUFFIX="arm64"
  fi

  echo "Downloading Ollama $OLLAMA_VERSION for linux-$SUFFIX..."
  curl -L --progress-bar "$BASE_URL/ollama-linux-$SUFFIX" -o "$BIN_DIR/ollama-linux"
  chmod +x "$BIN_DIR/ollama-linux"
  echo "Done."
}

case "$OS" in
  Darwin) install_darwin ;;
  Linux)  install_linux ;;
  *)      echo "Error: Unsupported OS: $OS"; exit 1 ;;
esac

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
if [ -n "${1:-}" ]; then
  MODEL="$1"
  echo ""
  echo "Pulling model: $MODEL"
  echo "This may take a while depending on model size and connection speed."
  echo ""

  export OLLAMA_MODELS="$USB_DIR/models"
  export OLLAMA_HOME="$USB_DIR/config"

  case "$OS" in
    Darwin) OLLAMA_BIN="$USB_DIR/bin/ollama-darwin" ;;
    Linux)  OLLAMA_BIN="$USB_DIR/bin/ollama-linux" ;;
  esac

  "$OLLAMA_BIN" serve &
  SETUP_PID=$!
  sleep 3

  "$OLLAMA_BIN" pull "$MODEL"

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
