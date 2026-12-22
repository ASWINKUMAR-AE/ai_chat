# Storage Compliance Audit

> Highest-priority rule: **All project-related files must reside inside `F:\AI-Workspace\`.**

## Verification Checklist

| Requirement | Status | Evidence |
| --- | --- | --- |
| DeskDive source stored on `F:\` | PASS | `F:\AI-Workspace\DeskDive\Source\` |
| DeskDive runtime stored on `F:\` | PASS | `F:\AI-Workspace\DeskDive\Runtime\deskdive.exe` (`v0.4.2`) |
| LLMFit stored on `F:\` | PASS | `F:\AI-Workspace\LLMFit\Runtime\llmfit-v1.1.26-x86_64-pc-windows-msvc\llmfit.exe` |
| Ollama runtime stored on `F:\` | PASS | `F:\AI-Workspace\Ollama\Runtime\ollama.exe` (`v0.40.25`) |
| AI model weights stored on `F:\` | PASS | `F:\AI-Workspace\Ollama\Models\blobs\` (`qwen3-vl:2b`, `1.55 GB`) |
| Model manifests stored on `F:\` | PASS | `F:\AI-Workspace\Ollama\Models\manifests-v2\ollama.com\library\qwen3-vl\2b` |
| Voice models stored on `F:\` | PASS (N/A) | `F:\AI-Workspace\Voice\` (no Whisper model downloaded; DeskDive has no bundled Whisper) |
| Project configurations stored on `F:\` | PASS | `F:\AI-Workspace\DeskDive\Config\deskdive.toml`, `F:\AI-Workspace\Ollama\Config\qwen3-vl-2b.Modelfile` |
| Project caches & temp redirected to `F:\` | PASS | Process-scoped `TEMP`, `TMP`, `XDG_CACHE_HOME` -> `F:\AI-Workspace\Temp`, `F:\AI-Workspace\Cache` |
| Project logs stored on `F:\` | PASS | `F:\AI-Workspace\Ollama\Logs\`, `F:\AI-Workspace\DeskDive\Logs\` |
| Project scripts stored on `F:\` | PASS | `F:\AI-Workspace\Scripts\`, `F:\AI-Workspace\Start-AI-Assistant.bat` |
| No symlinks/junctions redirecting outside `F:\` | PASS | Verified via `Verify-Storage.ps1` (exFAT also does not support NTFS junctions) |
| No `.ollama` created on `C:\` | PASS | `C:\Users\Aswin\.ollama` absent |
| No `.config\deskdive` created on `C:\` | PASS | `C:\Users\Aswin\.config\deskdive` absent |
| No `AppData\Local\Ollama` created on `C:\` | PASS | `C:\Users\Aswin\AppData\Local\Ollama` absent |
| Existing apps & system env vars unchanged | PASS | Only process-scoped env vars used; no global `git config` or system PATH changes |
| OS-managed writes (pagefile, event logs, prefetch) | UNVERIFIED / OS-Managed | Explicitly outside application control per Windows design |
