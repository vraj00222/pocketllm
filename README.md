# PocketLLM

> Your AI lives on a USB stick. Plug in. Chat locally. Unplug. Zero footprint.

PocketLLM is a portable USB toolkit for running local LLMs. It bundles everything — the Ollama runtime, model weights, a chat UI, and conversation history — on a single USB drive. Plug it into any Mac or Linux machine, run one command, and you have a fully working local AI. No install required on the host. On unplug, nothing remains.

## Quick Start

```bash
# First time — run setup from the USB
cd /Volumes/YOUR_USB/pocketllm
./setup.sh              # Downloads Ollama runtime + GPU libraries
./setup.sh gemma4:e2b   # Pull a model (optional — or copy one manually)

# Every time after
./launch.sh             # That's it
```

This opens a terminal chat and a web UI at `http://localhost:8080`. Press `Ctrl+C` to stop.

**No Ollama installation needed on the host machine.** Everything runs from the USB.

## How It Works

```
┌─────────────────────────────────────────────┐
│                 USB DRIVE                    │
│                                              │
│  bin/           models/         context/     │
│  ollama         GGUF weights    history.db   │
│  + GPU libs     (your models)   (encrypted)  │
│                                              │
│  ui/            config/         launch.sh    │
│  web chat       settings        (entry point)│
│  + skills                                    │
└──────────────────┬──────────────────────────┘
                   │ USB 3.x
                   ▼
┌─────────────────────────────────────────────┐
│           HOST MACHINE (borrowed)            │
│                                              │
│  CPU/GPU runs inference                      │
│  RAM loads model weights via mmap            │
│  Browser opens localhost:8080                │
│                                              │
│  Nothing installed. Nothing saved to disk.   │
└─────────────────────────────────────────────┘
```

The core trick: `launch.sh` sets `OLLAMA_MODELS` to point at the USB instead of the host's disk. Ollama reads weights directly from the drive. The host's CPU/GPU handles inference, but all storage lives on the USB.

## What's on the USB

```
pocketllm/
├── launch.sh              # Plug in and run this
├── setup.sh               # First-time setup (downloads Ollama runtime)
├── eject.sh               # Safe shutdown
├── sync.sh                # Dev tool — sync code from Mac to USB
│
├── bin/
│   ├── ollama-darwin       # macOS binary (Intel + Apple Silicon)
│   ├── ollama-linux        # Linux binary
│   └── lib/                # GPU acceleration libraries (Metal, etc.)
│
├── models/                 # Your model weights (GGUF format)
│   ├── manifests/          # Model registry
│   └── blobs/              # Weight files
│
├── ui/
│   ├── index.html          # Chat interface
│   └── skills/             # Drop-in JS plugins
│
├── config/
│   ├── settings.json       # Preferences
│   └── models.json         # Recommended models list
│
└── context/
    └── history.db          # Chat history (stays on USB)
```

## Features

- **Zero install** — no Ollama, no brew, no Docker needed on the host
- **Portable** — carry your AI workspace between machines
- **Private** — unplug and nothing remains on the host
- **Any model** — works with any Ollama-compatible model (Gemma, Llama, Mistral, Phi, etc.)
- **Web UI** — browser chat with markdown rendering, code blocks, conversation history
- **Terminal chat** — drops into interactive chat on launch
- **Skills** — extend the UI with drop-in JavaScript plugins
- **Cross-platform** — macOS (Intel + Apple Silicon) and Linux

## Hardware Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| USB Drive | 64GB, USB 3.0 | 128GB+, USB 3.2 Gen 2 |
| Host RAM | 8GB (small models) | 16GB+ (7B+ models) |
| Host OS | macOS 12+ / Ubuntu 20+ | macOS with Apple Silicon |

### Model Sizes

| Model | Disk | RAM Needed |
|-------|------|------------|
| Phi-3 mini (3.8B) | ~2.3GB | ~3GB |
| Mistral 7B | ~4.1GB | ~5GB |
| Gemma 4 e2b | ~7.2GB | ~9GB |
| Llama 3.1 8B | ~4.7GB | ~6GB |

## Benchmarks

Tested on MacBook Pro M4, 16GB RAM. Comparing models running from **local SSD** vs **USB drive** (exFAT).

### gemma4:e2b (5.1B params, 7.2GB)

| Prompt | Source | TTFT | Tokens/sec | Tokens | Total |
|--------|--------|------|------------|--------|-------|
| Short (2-sentence answer) | SSD | 0.11s | 54.3 tok/s | 275 | 57.4s |
| Short (2-sentence answer) | USB | 0.11s | 53.4 tok/s | 257 | 53.8s |
| Code (reverse linked list) | SSD | 0.23s | 54.5 tok/s | 698 | 59.9s |
| Code (reverse linked list) | USB | 0.12s | 48.9 tok/s | 475 | 10.5s |
| Long (5-step tutorial) | SSD | 0.15s | 51.9 tok/s | 1,792 | 85.1s |
| Long (5-step tutorial) | USB | 0.10s | 50.6 tok/s | 2,264 | 46.6s |

### llama3.1:8b (8B params, 4.9GB)

| Prompt | Source | TTFT | Tokens/sec | Tokens | Total |
|--------|--------|------|------------|--------|-------|
| Short (2-sentence answer) | SSD | 0.37s | 21.1 tok/s | 63 | 33.0s |
| Short (2-sentence answer) | USB | 0.17s | 19.6 tok/s | 84 | 34.2s |
| Code (reverse linked list) | SSD | 0.17s | 21.0 tok/s | 249 | 41.7s |
| Code (reverse linked list) | USB | 0.18s | 20.1 tok/s | 276 | 14.1s |
| Long (5-step tutorial) | SSD | 0.31s | 20.8 tok/s | 605 | 59.2s |
| Long (5-step tutorial) | USB | 0.18s | 20.2 tok/s | 619 | 31.1s |

### Key Takeaways

- **USB is nearly identical to SSD** for inference speed. The difference is negligible (< 5%) because Ollama uses `mmap` — once the model is loaded into RAM, the USB I/O is no longer the bottleneck
- **Time to first token** is sub-400ms on both SSD and USB — the initial model load is the only USB-dependent part, and it only happens once per session
- **gemma4:e2b** generates tokens 2.5x faster than llama3.1:8b (51–54 vs 20–21 tok/s)
- **llama3.1:8b** is more concise — useful for quick answers with less RAM (5.5GB vs 7GB)
- **You lose almost nothing running from USB.** That's the whole point of PocketLLM

## Adding Models

**Option 1** — Pull directly to USB:
```bash
./setup.sh gemma4:e2b
```

**Option 2** — Copy from an existing Ollama install:
```bash
cp -R ~/.ollama/models/* /Volumes/YOUR_USB/pocketllm/models/
```

Any model that works with Ollama works with PocketLLM.

## What This Solves (and Doesn't)

**Solves:** No 5–50GB of model weights permanently on your SSD. Carry models between machines. Zero trace on the host.

**Doesn't solve:** The host still needs enough RAM to run the model. A 7B model needs ~5–6GB RAM regardless of where the weights are stored. The host's CPU/GPU still does all the compute.

## For Developers

```bash
# Sync code changes from your dev machine to USB
./sync.sh YOUR_USB_NAME

# Add a UI skill
# Drop a .js file in ui/skills/ and register it in ui/skills/manifest.json
```

## License

MIT
