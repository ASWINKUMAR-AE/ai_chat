# Failed & Blocked Tests Report

## Failed Tests (5)

### F1 — `T01_BasicMath` (`125 * 8`) — **P3 (Low)**
1. **Exact problem**: Returned `960` instead of `1000`.
2. **Root cause**: Intrinsic limitation of a `2B Q4_K_M` model performing direct arithmetic without Chain-of-Thought or tool execution.
3. **Evidence**: `Wall=1069 ms | Reply='960'`.
4. **Affected component**: `qwen3-vl:2b` LLM reasoning.
5. **Recommended solution**: Route arithmetic through Windows Calculator or enable `thinking = true` only when needed.
6. **Source modification required**: No.

### F2 — `T06_Tamil` — **P2 (Medium)**
1. **Exact problem**: Degenerate repetition loop in Tamil response.
2. **Root cause**: Limited Tamil generation fluency at `2B Q4_K_M` quantization.
3. **Evidence**: `"வணக்கம்! அதே முடியும், அதே முடியும், அதே முடியும்..."`.
4. **Affected component**: `qwen3-vl:2b` multilingual generation.
5. **Recommended solution**: Use English prompts for reliable desktop control on `2B`, or upgrade hardware/RAM to run a larger multilingual model (`4B–8B`).
6. **Source modification required**: No.

### F3 — `T07_Tanglish` — **P2 (Medium)**
1. **Exact problem**: Misinterpreted `"Calculator open panni 25 into 4 calculate pannu"` as `"25 divided by 4"` and treated `"pannu"` as a math term.
2. **Root cause**: Code-switched Tanglish comprehension weakness at `2B Q4_K_M`.
3. **Evidence**: Output stated `"calculate the 'pannu' of 25 divided by 4"`.
4. **Affected component**: `qwen3-vl:2b` instruction parsing.
5. **Recommended solution**: Issue clear English instructions for desktop automation.
6. **Source modification required**: No.

### F4 — `V2_Coordinate_Grounding` — **P1 (High)**
1. **Exact problem**: Predicted green `Submit` button center as `(320, 210)` instead of ground truth `(100, 332)` on a `640×420` image.
2. **Root cause**: `(320, 210)` is the exact center of the image. Small `2B` Q4_K_M models struggle with raw pixel coordinate regression unless using normalized `[0, 1000]` coordinates or a dedicated grounding worker.
3. **Evidence**: `V2_GROUND_TRUTH_UI_AUDIT` item 8 returned `(320, 210)` (error: Δx=220px, Δy=122px).
4. **Affected component**: `qwen3-vl:2b` spatial grounding.
5. **Recommended solution**: Test DeskDive's built-in grounding prompt interactively; if click accuracy is poor, use `execution_mode = "step_confirm"` or evaluate a dedicated lightweight grounding model (`openai-grounding` role in DeskDive).
6. **Source modification required**: No.

### F5 — `Storage_Leak_Telemetry_Dir_On_C` — **P2 (Medium)**
1. **Exact problem**: Empty folder `C:\Users\Aswin\.config\deskdive\telemetry` was created at `12:10:27 PM`.
2. **Root cause**: `deskdive.exe --version` resolves `~/.config/deskdive/telemetry` from `USERPROFILE`/`HOME` even on read-only CLI flags when run directly outside `Start-DeskDive.ps1`.
3. **Evidence**: `Get-ChildItem C:\Users\Aswin\.config\deskdive` showed `telemetry` (empty dir, created `22-12-2026 12.10.27 PM`).
4. **Affected component**: `deskdive.exe` direct invocation (NOT `Start-DeskDive.ps1`, which correctly wrote to `F:\AI-Workspace\DeskDive\Data\.config\deskdive\telemetry`).
5. **Recommended solution**: Always launch DeskDive via `Start-DeskDive.ps1` / `Start-AI-Assistant.bat` so `HOME` and `USERPROFILE` point to `F:\AI-Workspace\DeskDive\Data`.
6. **Source modification required**: Yes (to fix bare `deskdive.exe` invocation), **No** (when using provided launcher scripts).

## Blocked Tests (12)

- Live Desktop Automation Tests `01–12` (Calculator, Notepad, Browser, Form, Button, Window Switch, Scroll, Multi-Step, File Creation, Error Recovery, Physical Interruption) are **BLOCKED** inside this headless agent audit because they require driving the user's live interactive Windows desktop with physical takeover/confirmation enabled. Test fixture `F:\AI-Workspace\Temp\deskdive-test-page.html` is ready for manual execution via `F:\AI-Workspace\Start-AI-Assistant.bat`.
