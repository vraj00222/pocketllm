<div align="center">

# PocketLLM

### Your AI. Your Hardware. Your Pocket.

**A portable, local-first LLM inference runtime with USB-based model storage, hardware-accelerated generation, and an extensible conversational interface.**

[![Website](https://img.shields.io/badge/Website-PocketLLM-00C853?style=for-the-badge)](https://pocketllm-site.vercel.app/)
[![GitHub](https://img.shields.io/badge/GitHub-Source_Code-181717?style=for-the-badge&logo=github)](https://github.com/vraj00222/pocketllm)

![Ollama](https://img.shields.io/badge/Runtime-Ollama-black?style=flat-square)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=flat-square&logo=javascript&logoColor=black)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![GGUF](https://img.shields.io/badge/Models-GGUF-blue?style=flat-square)
![macOS](https://img.shields.io/badge/macOS-Supported-black?style=flat-square&logo=apple)
![Linux](https://img.shields.io/badge/Linux-Supported-FCC624?style=flat-square&logo=linux&logoColor=black)
![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

**54 tokens/sec from USB · No host-side Ollama installation · Local inference · One-command launch**

[Getting Started](#getting-started) · [Architecture](#system-architecture) · [Benchmarks](#performance-benchmarks) · [Development](#developer-guide)

</div>

---

## Overview

PocketLLM is a portable AI infrastructure toolkit that enables large language models to run directly from removable storage without requiring a conventional host-side Ollama installation.

The project decouples model storage from inference computation by packaging the runtime, model weights, configuration, and conversational interface into a self-contained USB workspace.

Instead of permanently allocating gigabytes of internal SSD storage to language models, PocketLLM uses the host machine's CPU, GPU, and memory for computation while retaining model assets on external storage.

The result is a transportable AI environment that combines:

- Local large language model inference.
- Hardware-accelerated token generation.
- Quantized GGUF model support.
- Memory-mapped model loading.
- Automated runtime orchestration.
- Real-time conversational interfaces.
- Extensible JavaScript-based skills.
- Cross-platform process management.

Once model weights are resident in memory, PocketLLM demonstrates generation throughput comparable to an internal SSD on the benchmarked hardware.

---

## At a Glance

| Metric | Implementation |
|---|---|
| Peak measured generation throughput | 54 tokens/sec |
| Gemma USB vs. SSD throughput | 54.0 vs. 53.9 tokens/sec |
| Llama USB vs. SSD throughput | 21.4 vs. 21.2 tokens/sec |
| Model format | Quantized GGUF |
| Inference backend | Ollama |
| Model storage | External USB storage |
| Inference computation | Host CPU/GPU |
| Supported interfaces | Web UI and interactive CLI |
| Supported operating systems | macOS and Linux |
| Runtime initialization | Single-command launch |
| API architecture | Local HTTP endpoints |
| Cloud inference dependency | None for downloaded local models |
| Extension architecture | JavaScript skills and plugin manifest |

---

## Why PocketLLM?

Local AI provides greater control over inference, deployment, and data handling, but conventional setups introduce several practical limitations.

| Conventional Local LLM Setup | PocketLLM |
|---|---|
| Large model files occupy internal storage | Model weights reside on external storage |
| Runtime installed separately on each machine | Portable runtime bundled with the workspace |
| Environment configuration requires manual setup | Automated initialization through shell scripts |
| Moving models requires copying large files | Carry the model workspace on a removable drive |
| Separate tools for CLI and web interaction | Integrated terminal and browser interfaces |
| Model serving tied to an installed environment | Runtime launched on demand |
| Persistent background services | Explicit process lifecycle and shutdown |

PocketLLM treats a local AI environment as a portable software workspace rather than a permanently installed application.

---

## Key Features

### 1. Portable LLM Inference Runtime

PocketLLM organizes the inference environment around removable storage.

The workspace contains:

- Platform-specific Ollama executables.
- Model manifests and quantized weight files.
- Runtime configuration.
- Compatible inference libraries.
- Browser-based conversational interface.
- JavaScript extension modules.

The launcher resolves paths dynamically, allowing the workspace to operate from different mount locations without hardcoded absolute paths.

### 2. Hardware-Accelerated Local Inference

PocketLLM delegates model execution to Ollama and the host machine's available compute resources.

Supported execution capabilities depend on the runtime, model, operating system, and underlying hardware.

On compatible Apple Silicon machines, the runtime can leverage Metal and bundled inference libraries for accelerated generation.

The architecture separates two independent resources:

- **Storage:** External drive containing model weights.
- **Compute:** Host CPU, GPU, and available memory.

This separation enables portable model storage without requiring the USB device itself to perform computation.

### 3. Quantized Model Support

PocketLLM supports Ollama-compatible language models, including quantized GGUF representations.

Quantization reduces the storage and memory requirements of model weights by representing parameters with lower numerical precision.

Supported model families include:

- Google Gemma.
- Meta Llama.
- Mistral.
- Microsoft Phi.

Actual model compatibility depends on the bundled Ollama version, architecture, and available system resources.

### 4. Modern Conversational Web Interface

PocketLLM provides a lightweight browser-based chat application built with HTML, CSS, and JavaScript.

The interface includes:

- Incremental response streaming.
- Markdown-formatted responses.
- Structured code blocks.
- Conversation management.
- Model selection.
- Runtime connectivity indicators.
- Copy-to-clipboard interactions.
- Loading and generation feedback.
- Keyboard-friendly interaction.
- Dark visual design with animated transitions.

The frontend communicates with the locally running inference service through HTTP APIs.

No separate cloud backend is required for local model generation.

### 5. Automated Runtime Orchestration

The launcher coordinates the complete application lifecycle:

1. Detect the operating system and architecture.
2. Resolve workspace-relative paths.
3. Select the platform-specific inference binary.
4. Configure model and library locations.
5. Identify available API and web interface ports.
6. Launch the inference server.
7. Poll the API until the service becomes available.
8. Discover installed models.
9. Generate frontend runtime configuration.
10. Start the local web server.
11. Initialize the interactive chat interface.
12. Terminate child processes during shutdown.

This orchestration reduces manual environment configuration and makes the runtime reproducible across compatible machines.

### 6. Extensible Skills Architecture

PocketLLM includes a JavaScript-based extension mechanism that allows additional capabilities to be integrated into the conversational interface.

Extensions are organized under:

```text
ui/skills/
```

A manifest provides the registration mechanism for available skills.

This design separates optional functionality from the core inference and chat experience.

### 7. Local-First Privacy Architecture

Model inference runs on the host machine rather than through a hosted LLM API.

The inference server binds to the loopback interface, limiting its default network exposure to the local machine.

Core model assets remain on removable storage, reducing the need for persistent host-side model installations.

However, PocketLLM is not a forensic isolation or secure-erasure system. Browser storage, operating system caches, temporary files, swap, and external frontend assets may leave traces or generate network requests.

---

## System Architecture

```mermaid
flowchart TD
    subgraph USB["Portable USB Workspace"]
        A[Launch Script]
        B[Ollama Runtime]
        C[Quantized GGUF Models]
        D[Configuration]
        E[Web Interface]
        F[JavaScript Skills]
        G[Context Directory]
    end

    subgraph Host["Host Machine"]
        H[Runtime Orchestrator]
        I[Local Ollama API]
        J[Model Loader]
        K[Host RAM / Unified Memory]
        L[CPU / GPU Inference]
        M[Local HTTP Server]
        N[Browser Chat Interface]
        O[Terminal Chat Interface]
    end

    A --> H
    D --> H
    B --> H
    H --> I
    C --> J
    I --> J
    J --> K
    K --> L
    L --> I
    H --> M
    E --> M
    F --> N
    M --> N
    N <-->|HTTP Requests and Streaming| I
    O <--> I
```

### Architectural Responsibilities

| Component | Responsibility |
|---|---|
| Runtime launcher | Environment detection and service orchestration |
| Model loader | Accesses model weights from removable storage |
| Ollama backend | Model execution and inference APIs |
| Host compute | Performs numerical inference operations |
| HTTP server | Serves the browser interface |
| JavaScript frontend | Handles user interaction and streamed responses |
| Skills directory | Provides optional frontend extensions |
| Configuration layer | Stores model preferences and runtime settings |
| Shutdown scripts | Stops processes and flushes pending storage writes |

---

## Inference Pipeline

```mermaid
sequenceDiagram
    participant U as User
    participant W as Web Interface
    participant A as Local Ollama API
    participant M as Model Runtime
    participant S as USB Storage
    participant G as Host CPU/GPU

    U->>W: Submit prompt
    W->>A: Send inference request
    A->>M: Initialize requested model

    alt Model not resident
        M->>S: Access quantized model weights
        S-->>M: Model data
        M->>G: Initialize inference resources
    end

    M->>G: Execute token generation

    loop Incremental generation
        G-->>M: Generated token
        M-->>A: Response chunk
        A-->>W: Stream response
        W-->>U: Update conversation
    end
```

The initial model load is sensitive to storage bandwidth. Subsequent token generation is primarily determined by the inference engine, hardware capabilities, model architecture, and available memory bandwidth.

---

## Runtime Lifecycle Management

PocketLLM uses shell-based orchestration to coordinate local services without requiring container infrastructure.

```mermaid
flowchart LR
    A[Launch] --> B[Detect Environment]
    B --> C[Configure Runtime]
    C --> D[Allocate Ports]
    D --> E[Start Inference API]
    E --> F[Health Check]
    F --> G[Discover Models]
    G --> H[Start Web Server]
    H --> I[Interactive Session]
    I --> J[Shutdown Signal]
    J --> K[Terminate Processes]
    K --> L[Flush Storage Writes]
    L --> M[Ready for OS Eject]
```

### Engineering Mechanisms

| Mechanism | Purpose |
|---|---|
| OS detection | Selects the appropriate inference executable |
| Dynamic path resolution | Supports different USB mount locations |
| Environment variables | Redirect model storage and runtime configuration |
| Port discovery | Reduces conflicts with existing local services |
| API readiness polling | Prevents initialization before the backend is ready |
| Process ID tracking | Tracks spawned inference and HTTP server processes |
| Signal handling | Coordinates shutdown on interruption or termination |
| Filesystem synchronization | Flushes pending writes before drive removal |
| Runtime-generated configuration | Connects the frontend to the selected API port |

### Environment Configuration

The launcher configures the inference environment using variables such as:

| Variable | Purpose |
|---|---|
| `OLLAMA_MODELS` | Points model storage to the portable workspace |
| `OLLAMA_HOME` | Configures the intended runtime home directory |
| `OLLAMA_HOST` | Sets the local inference API address |
| `DYLD_LIBRARY_PATH` | Helps locate compatible macOS libraries |
| `LD_LIBRARY_PATH` | Helps locate compatible Linux libraries |

The runtime resolves these paths relative to the directory containing the launch script.

---

## Memory Management and Model Loading

### Storage–Compute Decoupling

Large language model inference involves two distinct phases:

1. Loading and initializing model weights.
2. Repeated computation during token generation.

During initialization, model data is accessed from the external drive and made available to the inference runtime through memory mapping and backend-specific memory management.

Once the necessary model data is resident in RAM or accelerator-accessible memory, inference primarily depends on computational throughput and memory bandwidth rather than the original storage device.

### Cold-Start Performance

An approximate model-loading time can be expressed as:

$$
T_{\text{load}} \approx
\frac{S_{\text{weights}}}{B_{\text{effective}}}
+
T_{\text{initialization}}
$$

Where:

- $S_{\text{weights}}$ is the model weight size.
- $B_{\text{effective}}$ is effective storage bandwidth.
- $T_{\text{initialization}}$ includes runtime initialization and memory allocation.

Slower external storage increases initial loading latency.

### Generation Throughput

Generation throughput is measured as:

$$
R_{\text{generation}} =
\frac{N_{\text{generated tokens}}}
{T_{\text{generation}}}
$$

For a memory-bandwidth-limited inference workload, an approximate upper bound is:

$$
R_{\text{generation}}
\lesssim
\frac{B_{\text{memory}}}
{S_{\text{active weights}}}
$$

Actual performance also depends on model architecture, quantization, context length, KV-cache behavior, batching, and hardware utilization.

PocketLLM's benchmark results demonstrate that moving model storage to USB does not necessarily reduce steady-state generation throughput.

---

## Performance Benchmarks

### Experimental Configuration

| Parameter | Configuration |
|---|---|
| Machine | MacBook Pro |
| Processor | Apple M4 |
| System memory | 16 GB |
| Inference engine | Ollama |
| Storage configurations | Internal SSD and external USB |
| Generation limit | 100 tokens |
| Prompt | Identical across storage configurations |
| Cold-start methodology | Cache purged between SSD and USB runs |

The benchmark separates initial model loading from steady-state token generation to isolate the impact of storage I/O.

### 1. Cold-Start Model Loading

Lower is better.

| Model | Internal SSD | External USB | USB/SSD Ratio |
|---|---:|---:|---:|
| Gemma 4 e2b | 7.0 s | 47.7 s | 6.81× |
| Llama 3.1 8B | 11.0 s | 29.8 s | 2.71× |

```text
Gemma 4 e2b

SSD   ████                       7.0 s
USB   ████████████████████████  47.7 s

Llama 3.1 8B

SSD   ██████                    11.0 s
USB   ███████████████           29.8 s
```

The cold-start benchmark identifies external storage I/O as a significant contributor to initialization latency.

### 2. Steady-State Inference Throughput

Higher is better.

| Model | SSD Tokens/sec | USB Tokens/sec | Difference |
|---|---:|---:|---:|
| Gemma 4 e2b | 53.9 | 54.0 | +0.19% |
| Llama 3.1 8B | 21.2 | 21.4 | +0.94% |

```text
Gemma 4 e2b

SSD   ███████████████████████████  53.9 tok/s
USB   ███████████████████████████  54.0 tok/s

Llama 3.1 8B

SSD   ███████████                  21.2 tok/s
USB   ███████████                  21.4 tok/s
```

Both models achieved practically equivalent generation throughput across the two tested storage configurations.

The small numerical differences should not be interpreted as evidence that USB storage improves inference speed.

### 3. Warm Time to First Token

Lower is better.

| Model | SSD TTFT | USB TTFT |
|---|---:|---:|
| Gemma 4 e2b | 0.08 s | 0.12 s |
| Llama 3.1 8B | 0.17 s | 0.17 s |

Time to First Token measures the delay before the first generated token becomes available.

It is distinct from total model-loading time.

### 4. Additional Cold-Start Cost

| Model | Additional USB Loading Time |
|---|---:|
| Gemma 4 e2b | 40.7 seconds |
| Llama 3.1 8B | 18.8 seconds |

### Benchmark Conclusions

- Gemma achieved approximately **54 tokens/sec** from both storage configurations.
- Llama achieved approximately **21 tokens/sec** from both storage configurations.
- USB-based initialization was substantially slower than internal SSD initialization.
- Steady-state generation differences remained below 1% in the reported measurements.
- Faster external storage may reduce model initialization overhead.
- Available memory and compute resources remain critical constraints.

These measurements are specific to the benchmarked hardware and configurations. They do not establish universal performance guarantees.

---

## Technology Stack

| Layer | Technologies |
|---|---|
| Programming Languages | Bash, JavaScript, Python, HTML5, CSS3 |
| AI Infrastructure | Ollama, Local LLM Serving |
| Model Representation | GGUF, Quantized Model Weights |
| Inference Architecture | Memory-Mapped Loading, CPU/GPU Execution |
| Hardware Acceleration | Metal and Compatible Runtime Libraries |
| Frontend Engineering | Vanilla JavaScript, DOM APIs, CSS Variables |
| Conversational Interface | Streaming Responses, Markdown Rendering |
| Backend Communication | HTTP, JSON, Local Inference APIs |
| Runtime Orchestration | Bash, Environment Configuration, Process Management |
| Networking | Loopback Interfaces, Dynamic Port Discovery |
| Deployment | Portable USB Workspace |
| Software Architecture | Client–Server Architecture, Modular Extensions |
| Operating Systems | macOS, Linux |
| Version Control | Git, GitHub |

---

## Model Compatibility

PocketLLM can use supported Ollama-compatible models that fit the host machine's available memory.

### Recommended Models

| Model | Parameters / Variant | Approximate Disk | Estimated Model RAM |
|---|---|---:|---:|
| Phi-3 Mini | 3.8B | 2.3 GB | 3 GB |
| Mistral | 7B | 4.1 GB | 5 GB |
| Llama 3.1 | 8B | 4.7 GB | 6 GB |
| Gemma 4 | e2b | 7.2 GB | 9 GB |
| Gemma 4 | e4b | 9.6 GB | 11 GB |

Storage and runtime memory requirements vary with quantization, model versions, context size, and inference backend.

The host also requires memory for its operating system, browser, and other applications.

---

## Hardware Requirements

| Component | Minimum Recommendation | Preferred Configuration |
|---|---|---|
| External storage | 64 GB USB 3.0 | 128 GB+ USB 3.2 or external SSD |
| Host RAM | 8 GB for smaller models | 16 GB or more |
| Processor | Compatible modern CPU | Hardware-accelerated inference |
| Host OS | macOS 12+ or Ubuntu 20+ | Recent supported OS |
| Internet access | Initial setup and model download | Optional for subsequent local inference |

### Platform Support

| Platform | Architecture | Status |
|---|---|---|
| macOS | Apple Silicon | Supported |
| macOS | Intel | Supported with compatible runtime |
| Linux | x86_64 | Supported |
| Linux | ARM64 | Runtime selection available |
| Windows | x86_64 | Not currently supported |

GPU acceleration depends on compatible drivers, libraries, and the selected runtime build.

---

## Repository Structure

```text
pocketllm/
│
├── launch.sh                  # Runtime initialization and orchestration
├── setup.sh                   # Runtime installation and model provisioning
├── eject.sh                   # Shutdown and filesystem synchronization
├── sync.sh                    # Development workspace synchronization
│
├── bin/
│   ├── ollama-darwin          # macOS inference runtime
│   ├── ollama-linux           # Linux inference runtime
│   └── lib/                   # Compatible inference and GPU libraries
│
├── models/
│   ├── manifests/             # Ollama model manifests
│   └── blobs/                 # Quantized model weight files
│
├── ui/
│   ├── index.html             # Conversational frontend
│   ├── config.js              # Generated API configuration
│   └── skills/
│       └── manifest.json      # Extension registration
│
├── config/
│   ├── settings.json          # Runtime preferences
│   └── models.json            # Recommended model registry
│
├── context/                   # Portable context workspace
├── .gitignore
└── README.md
```

Runtime binaries, model files, and generated configuration may be provisioned during setup rather than committed to version control.

---

## Getting Started

### Prerequisites

- A compatible macOS or Linux machine.
- A writable external drive with sufficient storage.
- Bash.
- Git.
- Python 3 for the local web server.
- Standard system utilities including `curl` and `lsof`.
- Internet access for initial runtime and model provisioning.

### Step 1 — Clone the Repository

Clone PocketLLM directly onto your external drive.

On macOS:

```bash
cd /Volumes/YOUR_USB

git clone https://github.com/vraj00222/pocketllm.git

cd pocketllm
```

On Linux, replace the mount path with the location of your external drive.

### Step 2 — Prepare the Runtime

```bash
chmod +x setup.sh launch.sh eject.sh sync.sh

./setup.sh
```

The setup script creates the workspace directories, provisions a compatible Ollama executable, and initializes configuration files.

On macOS, an existing Ollama installation may be used as a source for the runtime and compatible inference libraries.

### Step 3 — Download a Model

```bash
./setup.sh gemma4:e2b
```

For a smaller model:

```bash
./setup.sh phi3:mini
```

For Llama:

```bash
./setup.sh llama3.1:8b
```

A compatible runtime version is required for each model.

### Step 4 — Launch PocketLLM

```bash
./launch.sh
```

PocketLLM initializes the local inference backend and conversational interfaces.

Default addresses:

```text
Inference API: http://127.0.0.1:11434
Web Interface: http://localhost:8080
```

If the default ports are occupied, the launcher selects available alternatives and prints the actual addresses.

### Step 5 — Start Chatting

Use either:

- The local browser interface.
- The interactive terminal session.

Both interfaces communicate with the local model runtime.

### Step 6 — Shut Down Safely

Press:

```text
Ctrl+C
```

Alternatively, run:

```bash
./eject.sh
```

After the processes have stopped, eject or unmount the drive through your operating system before physically disconnecting it.

---

## Model Management

### Download a New Model

```bash
./setup.sh mistral:7b
```

### Import Existing Ollama Models

Models from an existing Ollama installation can be copied into the portable model directory.

```bash
cp -R ~/.ollama/models/* \
    /Volumes/YOUR_USB/pocketllm/models/
```

This can avoid downloading model weights that are already available locally.

### Model Discovery

At initialization, PocketLLM queries the local Ollama API to discover available models.

The default model is selected from the configuration when specified. Otherwise, the launcher attempts to select an available model from the discovered model list.

---

## Local API Integration

PocketLLM uses Ollama's HTTP API for model discovery and inference.

### Discover Models

```bash
curl http://127.0.0.1:11434/api/tags
```

### Generate a Response

```bash
curl http://127.0.0.1:11434/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gemma4:e2b",
    "prompt": "Explain how memory-mapped model loading works.",
    "stream": false
  }'
```

### Conversational Inference

```bash
curl http://127.0.0.1:11434/api/chat \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gemma4:e2b",
    "messages": [
      {
        "role": "user",
        "content": "Explain GPU memory bandwidth."
      }
    ],
    "stream": true
  }'
```

### API Reference

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/tags` | Discover installed models |
| POST | `/api/generate` | Generate a model response |
| POST | `/api/chat` | Perform conversational inference |

These endpoints are provided by Ollama rather than a separately implemented PocketLLM inference API.

Use the actual API port reported by the launcher if it differs from the default.

---

## Frontend Architecture

The conversational interface is implemented using lightweight browser technologies without requiring a separate frontend build pipeline.

```mermaid
flowchart TD
    A[User Input] --> B[Conversation State]
    B --> C[HTTP Request]
    C --> D[Local Ollama API]
    D --> E[Streaming Response]
    E --> F[Incremental UI Updates]
    F --> G[Markdown and Code Rendering]
    G --> H[Conversation View]
    I[Model Selector] --> B
    J[Skills and Extensions] --> H
```

### Frontend Engineering Highlights

| Feature | Implementation |
|---|---|
| Streaming inference | Incremental response processing |
| Conversation state | Client-side interaction management |
| Model selection | Runtime-discovered model options |
| Markdown rendering | Formatted conversational responses |
| Code presentation | Structured code blocks |
| User feedback | Loading and connectivity indicators |
| Runtime configuration | Dynamically generated API configuration |
| Visual styling | CSS variables, transitions, and dark theme |
| Extensibility | JavaScript skills and registration manifest |

The browser interface remains independent of the underlying model architecture, allowing users to switch between compatible models without redesigning the application.

---

## Developer Guide

### Synchronize Development Changes

The development synchronization script assists with transferring project changes to the external workspace.

```bash
./sync.sh YOUR_USB_NAME
```

### Extend the Frontend

Custom JavaScript skills can be added under:

```text
ui/skills/
```

Register the corresponding extension in:

```text
ui/skills/manifest.json
```

### Modify Runtime Configuration

Runtime preferences are maintained in:

```text
config/settings.json
```

The setup script initializes configuration fields such as the default model, context length, preferred UI port, and history preference.

Not every configuration field is necessarily consumed by the current runtime implementation.

### Development Responsibilities

| File | Responsibility |
|---|---|
| `launch.sh` | Runtime startup, health checks, and process lifecycle |
| `setup.sh` | Runtime provisioning and model installation |
| `eject.sh` | Explicit shutdown and write synchronization |
| `sync.sh` | Development synchronization |
| `ui/index.html` | Chat interface and client-side logic |
| `ui/skills/` | Optional frontend extensions |
| `config/` | Runtime preferences and model metadata |

---

## Engineering Design Decisions

### Why USB-Based Storage?

Language model weights can occupy several gigabytes per model. External storage allows these assets to remain portable without permanently consuming internal disk capacity.

### Why Ollama?

Ollama provides an existing inference runtime, model management capabilities, hardware integration, and a standardized local HTTP API.

PocketLLM builds portability and orchestration around this runtime rather than reimplementing transformer inference kernels.

### Why Memory-Mapped Loading?

Memory-mapped model access allows inference runtimes to work with large model files through operating-system-managed virtual memory.

It provides a practical foundation for loading models from external storage, although memory residency and paging behavior depend on the backend and available resources.

### Why a Lightweight Web Frontend?

A browser-based interface avoids distributing a separate native graphical application for every supported platform.

It also provides a common interaction layer across compatible operating systems.

### Why Local HTTP?

The local HTTP interface separates model execution from presentation logic.

This allows terminal applications, web interfaces, and other local integrations to communicate with the same inference service.

### Why Dynamic Port Allocation?

Fixed ports can conflict with existing development tools or inference services.

PocketLLM checks port availability before starting its local services and updates the frontend configuration accordingly.

### Why Explicit Process Cleanup?

Removing a storage device while active processes are accessing its files can interrupt execution or corrupt pending writes.

PocketLLM coordinates service termination and filesystem synchronization before the user ejects the drive.

---

## Troubleshooting

| Issue | Suggested Resolution |
|---|---|
| Ollama executable not found | Run `./setup.sh` |
| Permission denied | Ensure scripts and binaries are executable |
| Unsupported model | Verify compatibility with the bundled Ollama version |
| No models discovered | Download or import a compatible model |
| Browser interface unavailable | Verify Python 3 is installed |
| Default API port occupied | Use the alternate port printed by the launcher |
| Model initialization is slow | Use faster external storage or smaller model weights |
| Out-of-memory errors | Select a smaller model or reduce context requirements |
| GPU acceleration unavailable | Verify runtime libraries, drivers, and hardware support |
| Drive cannot be ejected | Stop runtime processes using `./eject.sh` |
| Linux executable fails | Verify the downloaded runtime matches the host architecture |

---

## Security and Privacy Considerations

PocketLLM is designed for local inference and portable model storage, but portability is not equivalent to sandboxing.

### Current Design

- Local inference without a hosted model API.
- Loopback-bound inference and web services.
- External model weight storage.
- Explicit runtime shutdown.
- No requirement to permanently install Ollama on the host.

### Important Limitations

- Browser conversation storage may persist on the host.
- External fonts or frontend resources may initiate network requests.
- Operating systems may retain temporary files, caches, or swap data.
- Local processes may communicate with loopback-bound services.
- Removable storage is not automatically encrypted.
- Shutdown and synchronization do not constitute secure data deletion.
- Third-party extensions should be reviewed before use.

Do not use PocketLLM on untrusted machines for highly sensitive workloads without additional isolation and security controls.

---

## Limitations

PocketLLM addresses model portability and runtime provisioning, not the fundamental computational requirements of language models.

- The host must have sufficient RAM or accelerator-accessible memory.
- External storage bandwidth affects initial model loading.
- Model compatibility depends on the packaged inference runtime.
- Hardware acceleration varies by operating system and machine.
- Models may be unloaded or paged out, requiring additional storage access.
- Large context windows can significantly increase memory consumption.
- Windows support is not currently implemented.
- Browser and operating system artifacts may remain after shutdown.

The external drive stores the AI workspace; the host machine still provides the computational resources.

---

## Future Directions

Potential areas for further development include:

- Windows runtime support.
- Fully bundled offline frontend assets.
- Encrypted portable conversation storage.
- Improved model compatibility validation.
- Automated benchmark collection.
- GPU capability detection.
- Runtime memory and performance telemetry.
- Configurable context-window management.
- Advanced model lifecycle controls.
- Improved isolation between host and portable workspace.
- Automated integration and cross-platform testing.
- A richer extension ecosystem.

These items represent potential improvements rather than currently implemented capabilities.

---

## Contributing

Contributions are welcome in areas including:

- Runtime portability.
- Hardware compatibility.
- Inference performance.
- Model management.
- Frontend engineering.
- Privacy and isolation.
- Documentation.
- Testing and reliability.
- JavaScript skills and extensions.

To contribute:

```bash
git clone https://github.com/vraj00222/pocketllm.git

cd pocketllm

git checkout -b feature/your-feature
```

Make your changes, validate them on compatible hardware, and submit a pull request.

---

## Acknowledgments

PocketLLM builds on the open-source local AI ecosystem, including:

- [Ollama](https://github.com/ollama/ollama) — Local model serving and inference.
- [llama.cpp](https://github.com/ggml-org/llama.cpp) — Efficient local language model inference.
- [GGUF](https://github.com/ggml-org/ggml) — Model representation and quantized weight storage.
- [Google Gemma](https://ai.google.dev/gemma) — Open model family.
- [Meta Llama](https://www.llama.com/) — Large language model family.
- [Mistral AI](https://mistral.ai/) — Open language model ecosystem.
- [Microsoft Phi](https://github.com/microsoft/Phi-3CookBook) — Compact language models.

Third-party models and runtime components remain subject to their respective licenses.

---

## License

PocketLLM is distributed under the MIT License, as specified by the project.

---

<div align="center">

## Local AI, Without the Permanent Installation.

**Portable Infrastructure × LLM Inference × Systems Engineering**

One drive. Multiple machines. Your own AI workspace.

[Explore PocketLLM](https://pocketllm-site.vercel.app/) · [Source Code](https://github.com/vraj00222/pocketllm)

[![Star on GitHub](https://img.shields.io/github/stars/vraj00222/pocketllm?style=for-the-badge&logo=github&label=Star%20PocketLLM)](https://github.com/vraj00222/pocketllm)

</div>
