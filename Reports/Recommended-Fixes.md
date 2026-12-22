# Recommended Fixes & Optimizations

All recommendations below preserve DeskDive's original source code and strictly respect the `F:\AI-Workspace\` storage rule.

| Priority | Recommendation | Source Change? |
| --- | --- | --- |
| **P1 — High** | Always launch DeskDive via `F:\AI-Workspace\Start-AI-Assistant.bat` or `Start-DeskDive.ps1` (never invoke bare `deskdive.exe` directly) so `HOME` and `USERPROFILE` stay redirected to `F:\AI-Workspace\DeskDive\Data`. | No |
| **P1 — High** | Run the 12 live desktop automation tests interactively via `Start-AI-Assistant.bat` using `execution_mode = "step_confirm"` first, to confirm actual click coordinates before switching back to `"standard"`. | No |
| **P1 — High** | Close heavy background apps before running DeskDive so available RAM stays above `2–3 GB` on this `7.71 GB` laptop. | No |
| **P2 — Medium** | Optionally benchmark Ollama with `OLLAMA_IGPU_ENABLE=1` (Vulkan on Intel UHD Graphics) in a future test to see if vision prompt eval drops below `~64 s`. | No |
| **P2 — Medium** | Use English instructions with `qwen3-vl:2b` for best action accuracy (avoid Tamil/Tanglish until using a larger model on more RAM). | No |
| **P3 — Low** | Once done with this audit, you can manually remove the empty `C:\Users\Aswin\.config\deskdive` folder created by the bare `--version` call. | No |
| **P3 — Low** | If you later want voice input, run a lightweight local `whisper.cpp` HTTP server on `127.0.0.1` and point DeskDive's `speech = "whisper"` (`kind = "openai-transcribe"`) to it. | No |
