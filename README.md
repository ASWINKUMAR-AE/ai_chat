# ZetHub AI — Local Offline Chat (Ollama + LLMFit)

A lightweight, 100% offline local AI chat assistant with a **ChatGPT-style web UI** and **ZetHub branding**, running on **portable Ollama** with vision support (`qwen3-vl:2b`) and hardware analysis via **LLMFit**.

Everything stays strictly inside **`F:\AI-Workspace\`** — no cloud APIs, no paid keys, and no global system installs required.

---

## Features

- **100% Local & Private**: Runs on `http://127.0.0.1:11434` with `OLLAMA_NO_CLOUD=1`. Nothing leaves your laptop.
- **ChatGPT-style Web UI** (`http://127.0.0.1:8080/`):
  - Offline-embedded **ZetHub** logo (`https://zethub.in/images/logo1.png`)
  - Collapsible sidebar with **New chat** and local conversation history (`localStorage`)
  - Streaming responses with **Stop** button (`AbortController`)
  - Markdown rendering (headings, lists, bold/italic, inline code, and code blocks with **Copy**)
  - Image/screenshot attachment for local vision analysis
  - Model selector & **Think** mode toggle
- **Single-Click Startup & Shutdown**: Portable PowerShell scripts + `.bat` launcher.
- **Hardware-Aware Setup**: Includes **LLMFit `v1.1.26`** reports and benchmarks for this machine.

---

## Project Structure

```text
F:\AI-Workspace\
├── Start-AI-Assistant.bat          # One-click launcher (Ollama + Web Chat)
├── README.md
├── Testing\
│   ├── Local-AI-Chat.html          # ChatGPT-style ZetHub AI Web UI
│   ├── Images\                     # ZetHub logo & vision test images
│   └── Logs\                       # AI reasoning & stress test outputs
├── Scripts\
│   ├── Start-AI-Assistant.ps1      # Starts Ollama, verifies model, opens chat
│   ├── Start-Ollama.ps1            # Starts portable Ollama on 127.0.0.1:11434
│   ├── Start-Chat-Server.ps1       # Serves Web UI on http://127.0.0.1:8080/
│   ├── Stop-AI-Assistant.ps1       # Cleanly stops only workspace processes
│   ├── Health-Check.ps1            # Checks drive, RAM, binaries, API & model
│   ├── Check-Hardware.ps1          # Detects laptop specs via CIM + LLMFit
│   ├── Benchmark-Model.ps1         # Runs warm inference timing benchmarks
│   └── Verify-Storage.ps1          # Audits folder sizes & F:\ storage rule
├── Ollama\
│   ├── Config\qwen3-vl-2b.Modelfile
│   ├── Runtime\                    # (gitignored) Portable Ollama v0.40.25
│   └── Models\                     # (gitignored) Local model weights/manifests
├── LLMFit\
│   ├── Reports\                    # Hardware & model recommendation reports
│   └── Runtime\                    # (gitignored) LLMFit v1.1.26
├── Reports\                        # Audit, hardware, benchmark & storage reports
└── Documentation\
    └── User-Guide.md
```

---

## Hardware Tested On

| Component | Specification |
| --- | --- |
| Laptop | Acer Aspire Lite `AL15-52` |
| CPU | 12th Gen Intel Core `i5-1235U` (10 cores / 12 threads) |
| RAM | `7.71 GB` usable (`8 GB` DDR4-3200) |
| GPU | Intel UHD Graphics (CPU inference via `ggml-cpu-alderlake.dll`) |
| OS | Windows 11 Home 64-bit (Build `26300`) |
| Model | `qwen3-vl:2b` (`Q4_K_M` + `Q8_0` CLIP vision projector, `num_ctx 8192`) |

---

## Step-by-Step Installation

> Binaries and model weights are excluded from Git via `.gitignore` because they exceed GitHub's file size limits. Follow the steps below to set up a fresh machine on `F:\AI-Workspace\`.

### 1. Clone this repository

```powershell
git clone https://github.com/ASWINKUMAR-AE/ai_chat.git F:\AI-Workspace
cd F:\AI-Workspace
```

### 2. Create runtime directories

```powershell
New-Item -ItemType Directory -Force -Path `
  "F:\AI-Workspace\Ollama\Runtime", `
  "F:\AI-Workspace\Ollama\Models", `
  "F:\AI-Workspace\Ollama\Data", `
  "F:\AI-Workspace\Ollama\Logs", `
  "F:\AI-Workspace\LLMFit\Runtime", `
  "F:\AI-Workspace\Downloads", `
  "F:\AI-Workspace\Cache", `
  "F:\AI-Workspace\Temp"
```

### 3. Download & extract portable Ollama (Windows AMD64)

Download `ollama-windows-amd64.zip` from the official [Ollama Releases](https://github.com/ollama/ollama/releases) page, verify against `sha256sum.txt`, and extract into `F:\AI-Workspace\Ollama\Runtime\`:

```powershell
curl.exe -L -o "F:\AI-Workspace\Downloads\ollama-windows-amd64.zip" `
  "https://github.com/ollama/ollama/releases/latest/download/ollama-windows-amd64.zip"

tar.exe -xf "F:\AI-Workspace\Downloads\ollama-windows-amd64.zip" -C "F:\AI-Workspace\Ollama\Runtime"
```

### 4. (Optional) Download & extract LLMFit

Download `llmfit-v1.1.26-x86_64-pc-windows-msvc.zip` from [LLMFit Releases](https://github.com/AlexsJones/llmfit/releases), verify its `.sha256`, and extract into `F:\AI-Workspace\LLMFit\Runtime\`:

```powershell
Expand-Archive `
  -Path "F:\AI-Workspace\Downloads\llmfit-v1.1.26-x86_64-pc-windows-msvc.zip" `
  -DestinationPath "F:\AI-Workspace\LLMFit\Runtime" -Force
```

### 5. Download & import `qwen3-vl:2b` into local Ollama

Download the official `Q4_K_M` language model and `Q8_0` vision projector from HuggingFace (`Qwen/Qwen3-VL-2B-Instruct-GGUF`):

```powershell
New-Item -ItemType Directory -Force -Path "F:\AI-Workspace\Downloads\qwen3-vl-2b-gguf"

curl.exe -L -o "F:\AI-Workspace\Downloads\qwen3-vl-2b-gguf\Qwen3VL-2B-Instruct-Q4_K_M.gguf" `
  "https://huggingface.co/Qwen/Qwen3-VL-2B-Instruct-GGUF/resolve/main/Qwen3VL-2B-Instruct-Q4_K_M.gguf"

curl.exe -L -o "F:\AI-Workspace\Downloads\qwen3-vl-2b-gguf\mmproj-Qwen3VL-2B-Instruct-Q8_0.gguf" `
  "https://huggingface.co/Qwen/Qwen3-VL-2B-Instruct-GGUF/resolve/main/mmproj-Qwen3VL-2B-Instruct-Q8_0.gguf"
```

Start the local Ollama server and create the model from `Ollama\Config\qwen3-vl-2b.Modelfile` (`num_ctx 8192`):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File F:\AI-Workspace\Scripts\Start-Ollama.ps1

$env:OLLAMA_MODELS = "F:\AI-Workspace\Ollama\Models"
$env:OLLAMA_HOST   = "127.0.0.1:11434"
F:\AI-Workspace\Ollama\Runtime\ollama.exe create qwen3-vl:2b -f F:\AI-Workspace\Ollama\Config\qwen3-vl-2b.Modelfile
```

Verify the model is ready:

```powershell
F:\AI-Workspace\Ollama\Runtime\ollama.exe list
```

---

## Usage

### Start (One Click)

Double-click:

```text
F:\AI-Workspace\Start-AI-Assistant.bat
```

This automatically starts:
1. Portable **Ollama** at `http://127.0.0.1:11434` (`OLLAMA_NO_CLOUD=1`)
2. **ZetHub AI Web Chat** at **`http://127.0.0.1:8080/`** and opens it in your default browser.

> **Important**: Always open the chat via **`http://127.0.0.1:8080/`** (not by double-clicking `Local-AI-Chat.html` directly). Opening it as `file://` causes browser CORS errors (`Failed to fetch`).

### Stop Cleanly

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File F:\AI-Workspace\Scripts\Stop-AI-Assistant.ps1
```

### Health Check & Benchmarks

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File F:\AI-Workspace\Scripts\Health-Check.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File F:\AI-Workspace\Scripts\Benchmark-Model.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File F:\AI-Workspace\Scripts\Verify-Storage.ps1
```

---

## Performance Notes

On `i5-1235U` / `7.71 GB` RAM (CPU-only):
- **Text streaming speed**: ~`12–24 tok/s` (`~0.2–2 s` for short warm replies)
- **Cold model load**: ~`22–25 s` (reading from SDXC/exFAT drive)
- **Vision (image upload)**: ~`60–75 s` per image on CPU
- Close heavy browser tabs/apps before running local vision prompts to keep free RAM comfortable.

---

## Troubleshooting

| Issue | Fix |
| --- | --- |
| `Ollama offline` / `Failed to fetch` | Open **`http://127.0.0.1:8080/`** (not `file://`) and run `Start-AI-Assistant.bat`. |
| Port `11434` or `8080` busy | Run `Stop-AI-Assistant.ps1` and start again. |
| Model missing | Run `ollama.exe create qwen3-vl:2b -f F:\AI-Workspace\Ollama\Config\qwen3-vl-2b.Modelfile`. |
| Slow responses | Leave **Think** unchecked for fast replies; close heavy background apps. |
