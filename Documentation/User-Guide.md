# DeskDive + LLMFit + Ollama Local AI Assistant — User Guide

Everything is installed strictly inside **`F:\AI-Workspace\`** on this laptop (`Acer Aspire Lite AL15-52`, `i5-1235U`, `7.71 GB RAM`, `Intel UHD Graphics`). No files were intentionally installed on `C:\` or `D:\`, and **DeskDive's original source code in `F:\AI-Workspace\DeskDive\Source\` is completely untouched.**

## Quick Start (One Click)

Double-click:

```text
F:\AI-Workspace\Start-AI-Assistant.bat
```

This automatically:
1. Verifies drive `F:\` is connected.
2. Sets process-scoped environment variables pointing strictly to `F:\AI-Workspace\`.
3. Starts the portable **Ollama `v0.40.25`** server on `http://127.0.0.1:11434` (`OLLAMA_NO_CLOUD=1`).
4. Waits for the local API health check to succeed.
5. Verifies the selected vision model (`qwen3-vl:2b`) is present on `F:\`.
6. Launches **DeskDive `v0.4.2`** terminal console (`ui`) connected to local Ollama.

## Stopping Everything Cleanly

Run in PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File F:\AI-Workspace\Scripts\Stop-AI-Assistant.ps1
```

This stops **only** DeskDive and Ollama processes launched from `F:\AI-Workspace\`.

## Useful Scripts (`F:\AI-Workspace\Scripts\`)

| Script | Purpose |
| --- | --- |
| `Start-Ollama.ps1` | Starts only the portable Ollama server on `127.0.0.1:11434` |
| `Start-DeskDive.ps1` | Launches DeskDive (`-Mode ui`, `run`, `doctor`, `self-check`; add `-TextOnly` with `-Mode run`) |
| `Start-AI-Assistant.ps1` | Full startup (checks F:, starts Ollama, verifies model, launches DeskDive) |
| `Stop-AI-Assistant.ps1` | Cleanly stops only workspace-owned processes |
| `Check-Hardware.ps1` | Re-detects hardware and updates `Reports\Hardware-Report.json` |
| `Benchmark-Model.ps1` | Runs repeatable warm inference benchmarks against `http://127.0.0.1:11434` |
| `Health-Check.ps1` | Verifies drive, RAM headroom, binaries, Ollama API, model, and source integrity |
| `Verify-Storage.ps1` | Audits folder sizes, checks for symlinks/junctions, and checks C:\ default paths |

## Safety Controls

- **Physical takeover**: Moving your physical mouse or pressing any key immediately pauses DeskDive automation.
- **Emergency stop**: Press **`Escape` twice** or click **Stop** on the floating DeskDive HUD pill.
- **Risky action approval**: `execution_mode = "standard"` keeps the local `Confirm` button enabled — AI models cannot bypass it.
- **Local-only inference**: Cloud fallback is disabled (`OLLAMA_NO_CLOUD=1`, endpoint `127.0.0.1:11434`).
- **Voice control**: Local Whisper is **not bundled** inside DeskDive (`speech = "disabled"`). DeskDive supports external OpenAI-compatible Whisper HTTP servers (`whisper.cpp`, `faster-whisper`) via `kind = "openai-transcribe"` if added later.

## Performance Tips for 7.71 GB RAM

- Close heavy browser tabs / IDEs before running local vision automation so `qwen3-vl:2b` has comfortable RAM headroom.
- `thinking = false` and `vision_max_edge = 1024` are pre-configured in `F:\AI-Workspace\DeskDive\Config\deskdive.toml` for faster CPU responses.
- Because `F:` is an exFAT SDXC card, the first (cold) model load takes longer than warm follow-up requests.
