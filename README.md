# PocketLLM

> Your AI lives on a USB stick. Plug in. Chat locally. Unplug. Zero footprint.

PocketLLM is a self-contained USB toolkit that bundles open-source LLM weights (GGUF format), a portable Ollama binary, a lightweight chat UI, and encrypted conversation storage — all on a single USB drive. Plug it into any macOS or Linux machine, run a single launch script, and get a fully functional local AI chatbot. On unplug, nothing remains on the host.

## How It Works

```
┌─────────────────────────────────────────────┐
│                 USB DRIVE                    │
│  ┌────────┐  ┌────────┐  ┌──────────────┐  │
│  │ bin/   │  │models/ │  │ context/     │  │
│  │ ollama │  │ (GGUF  │  │ history.db   │  │
│  │ binary │  │weights)│  │ (encrypted)  │  │
│  └────────┘  └────────┘  └──────────────┘  │
│  ┌────────┐  ┌────────┐  ┌──────────────┐  │
│  │ ui/   │  │config/ │  │ launch.sh    │  │
│  │ web UI│  │settings│  │ (entry point)│  │
│  └────────┘  └────────┘  └──────────────┘  │
└──────────────────┬──────────────────────────┘
                   │ USB 3.x
                   ▼
┌─────────────────────────────────────────────┐
│           HOST MACHINE (borrowed)            │
│  CPU/GPU runs inference · RAM loads model    │
│  Browser opens localhost:8080                │
│  Nothing saved to disk — zero trace          │
└─────────────────────────────────────────────┘
```

## Quick Start

```bash
# 1. Plug in your USB drive

# 2. First-time setup (downloads Ollama + default model)
./setup.sh

# 3. Launch
./launch.sh

# 4. Chat at http://localhost:8080 or in the terminal

# 5. When done — safe shutdown
# Press Ctrl+C or run:
./eject.sh

# 6. Unplug. Nothing left on the host.
```

## Features

- **Portable** — carry your entire AI workspace between machines
- **Private** — unplug the USB and nothing remains on the host
- **Zero install** — no brew, no pip, no Docker on the host machine
- **Web UI** — browser-based chat with streaming responses
- **Chat history** — conversations persist on the USB across sessions
- **Multi-model** — switch between models stored on the drive
- **Cross-platform** — macOS and Linux support

## Hardware Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| USB Drive | 64GB, USB 3.0 | 128GB+, USB 3.2 Gen 2 |
| Host RAM | 8GB (small models) | 16GB+ (7B–13B models) |
| Host OS | macOS 12+ / Linux (Ubuntu 20+) | macOS with Apple Silicon |

## Model Sizes (Q4 Quantization)

| Model | Disk | RAM (approx) |
|-------|------|--------------|
| Phi-3 mini (3.8B) | ~2.3GB | ~3GB |
| Mistral 7B | ~4.1GB | ~5GB |
| Llama 3.1 8B | ~4.7GB | ~6GB |
| Gemma 2 9B | ~5.4GB | ~7GB |

A 128GB USB comfortably holds 3–4 models plus all tooling.

## USB Directory Structure

```
PocketLLM/
├── launch.sh          # Main entry point
├── setup.sh           # First-time setup
├── eject.sh           # Safe shutdown
├── bin/               # Ollama binaries (macOS + Linux)
├── models/            # GGUF model weights
├── context/           # Chat history (SQLite)
├── ui/                # Web chat interface
├── config/            # Settings and model registry
└── README.md
```

## How It Actually Works

The core trick: PocketLLM sets `OLLAMA_MODELS` to point at the USB drive instead of the host machine's disk. Ollama reads model weights directly from the USB via `mmap`. The host's CPU/GPU handles inference, but all storage lives on the drive.

**What this solves:** no 5–50GB of model weights permanently eating your SSD.

**What this doesn't solve:** the host machine still needs enough RAM to run the model. A 7B model needs ~5–6GB RAM regardless of where the weights are stored.

## License

MIT
