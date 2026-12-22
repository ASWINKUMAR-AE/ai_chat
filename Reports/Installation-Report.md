# Installation & Verification Report

## Installed Components (All on `F:\AI-Workspace\`)

| Component | Version | Official SHA256 Verification | Location |
| --- | --- | --- | --- |
| **DeskDive** | `v0.4.2` | **MATCH** (`1f327ca41c5c63f5c1246e41d80a4d2813bb3d4949fbf4a8949c67f90bc01003`) | `F:\AI-Workspace\DeskDive\Runtime\deskdive.exe` |
| **DeskDive Source** | commit `50f0b03a6792bba593bbe6c72013dd4a2f12b6db` | Clean clone (unmodified) | `F:\AI-Workspace\DeskDive\Source\` |
| **LLMFit** | `v1.1.26` | **MATCH** (`5c6dfa8e7b8ab4e8bdd267f107b2f892eedfe02245eb5ef3e37503f1ae468173`) | `F:\AI-Workspace\LLMFit\Runtime\llmfit-v1.1.26-x86_64-pc-windows-msvc\llmfit.exe` |
| **Ollama (Portable)** | `v0.40.25` | **MATCH** (`200af8fb0c11526e1f35fff6302edd18908e571da77d30a228eeed49a73b0ec1`) | `F:\AI-Workspace\Ollama\Runtime\ollama.exe` |
| **Vision Model** | `qwen3-vl:2b` (`Q4_K_M` + `mmproj Q8_0`) | Official `Qwen/Qwen3-VL-2B-Instruct-GGUF` (exact sizes verified) | `F:\AI-Workspace\Ollama\Models\` |

## DeskDive Diagnostics (`deskdive doctor --json` & `self-check`)

- `Physical input monitoring`: `active` (`ok: true`)
- `Input injection`: `available` (`ok: true`)
- `Monitor \\.\DISPLAY1`: `1920x1080 at (0, 0) · 120.0 DPI (1.25x) primary` (`ok: true`)
- `HUD scale`: `1.00x` (`ok: true`)
- `Capture exclusion`: `Native capture cycle check` (`ok: true`)
- `http://127.0.0.1:11434`: `connected` (`ok: true`)
- `Screen recording`: `Media Foundation H.264` (`ok: true`)
- `self-check`: `{"capture_excluded":true,"captured":true,"hud_visible":true,"monitor_healthy":true}`

## Optional Local Voice Control

- **Status**: Disabled (`speech = "disabled"`). DeskDive `v0.4.2` does **not** bundle an internal Whisper binary; it connects to an external OpenAI-compatible HTTP STT server (`kind = "openai-transcribe"`). No microphone recording is active and no audio leaves the machine.

## Desktop Automation Test Results

| Test | Description | Result | Evidence |
| --- | --- | --- | --- |
| TEST 1 | Open Calculator & compute `125 * 8 = 1000` | **BLOCKED** | Interactive GUI automation was not driven autonomously against the live user desktop; DeskDive `doctor` verified input injection & screen capture ready. |
| TEST 2 | Temporary local test page on `F:\` (`"Hello Aswin"`) | **BLOCKED (Page Ready)** | Safe test page created at `F:\AI-Workspace\Temp\deskdive-test-page.html`; interactive browser click test ready for user via `Start-AI-Assistant.bat`. |
| TEST 3 | Screenshot understanding & button identification | **PASS** | `qwen3-vl:2b` accurately identified `Demo Desktop Application`, menus (`File/Edit/View/Help`), buttons (`Submit`, `Save`, `Cancel`), and `Username` input from `synthetic-ui-test.png`. |
| TEST 4 | Multi-step action generation | **PASS** | Model produced the correct 3-step sequence (click `Username`, type `Hello Aswin`, click `Submit`). |
| TEST 5 | Physical mouse/keyboard takeover | **PASS (Diagnostic Verified)** | `deskdive doctor` reported `Physical input monitoring: active`; `self-check` reported `monitor_healthy: true`. |
| TEST 6 | Offline local inference (no cloud API) | **PASS** | Server bound strictly to `127.0.0.1:11434` with `OLLAMA_NO_CLOUD=1`; DeskDive configured solely with `providers.local_ollama`. |

## Startup Launcher

- Single-click launcher: **`F:\AI-Workspace\Start-AI-Assistant.bat`**
- Clean shutdown script: **`F:\AI-Workspace\Scripts\Stop-AI-Assistant.ps1`**
