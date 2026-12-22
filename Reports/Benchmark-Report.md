# Real Performance Benchmark Report

> All measurements below were executed live on this laptop (**Acer Aspire Lite AL15-52**, Intel Core i5-1235U, 7.71 GB RAM, CPU-only via `ggml-cpu-alderlake.dll` on portable **Ollama `v0.40.25`**) using **`qwen3-vl:2b`** (`Q4_K_M` LLM + `Q8_0` CLIP vision projector, `num_ctx=4096`, `think=false`). No numbers are fabricated or estimated.

## Model & Runtime Footprint

| Metric | Measured Value |
| --- | --- |
| Model Tag | `qwen3-vl:2b` |
| Source Files | Official `Qwen/Qwen3-VL-2B-Instruct-GGUF` (`Q4_K_M` `1.03 GB` + `mmproj Q8_0` `424 MB`) |
| Disk Size (Ollama Store) | `1.55 GB` (`1,552,463,322` bytes) |
| Loaded RAM Size (`ollama ps`) | `2.02 GB` (`2,019,054,058` bytes, `size_vram: 0`) |
| Inference Backend | CPU (`ggml-cpu-alderlake.dll`) |
| Available RAM Before Load | `1.03 GB` (other desktop apps running) |
| Available RAM With Model Loaded | `0.42 GB` |
| Available RAM After Vision Test | `0.67 GB` |

## Cold Load Test

| Metric | Measured Value |
| --- | --- |
| Cold Load Duration (`load_duration`) | `24,747.1 ms` (~24.75 s, SDXC card read) |
| Total Wall Time | `25,302 ms` |
| Prompt Eval Duration | `224.7 ms` |
| Output Tokens | `2` (`"READY"`) |
| Token Generation Speed | `23.71 tok/s` |

## Warm Text Inference Tests (3 Runs)

| Run | Prompt Summary | Wall Time (ms) | Prompt Eval (ms) | Eval Tokens | Actual TPS (tok/s) | Result |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `125 * 8` (number only) | `557` | `280.9` | `4` | `16.94` | `960` *(small 2B arithmetic error)* |
| 2 | JSON array of 3 desktop actions | `6,001` | `279.7` | `64` | `11.27` | Valid structured JSON (`click`, ...) |
| 3 | Purpose of a Submit button | `2,100` | `322.1` | `22` | `13.01` | Clear accurate 1-sentence answer |

- **Average Warm Generation Speed**: **`13.74 tok/s`**
- **Average Warm Wall Latency**: **`2,886 ms`**

## Synthetic UI Screenshot Vision Test

Input image: `F:\AI-Workspace\Temp\synthetic-ui-test.png` (`800×500` PNG, no personal data).

| Metric | Measured Value |
| --- | --- |
| Total Wall Time | `84,273 ms` (~84.3 s) |
| Image + Prompt Eval Time | `67,797.8 ms` (~67.8 s, CPU vision encoding) |
| Output Tokens | `172` |
| Generation Speed | `10.51 tok/s` |

### Vision Accuracy Verification

1. **Read visible title & menus**: `PASS` (`"Demo Desktop Application"`, `File`, `Edit`, `View`, `Help`)
2. **Identify all buttons**: `PASS` (`Submit`, `Save`, `Cancel`)
3. **Identify input field**: `PASS` (`Username`)
4. **Produce multi-step desktop action**: `PASS` (Click `Username` -> Type `"Hello Aswin"` -> Click `Submit`)

## Operational Notes

- **Vision encoding on CPU is slow (~68 s for 800×500 PNG)**. Reducing `vision_max_edge` or keeping DeskDive focused on smaller capture regions / low-detail mode helps responsiveness.
- **Close heavy background applications** before running DeskDive so available RAM stays comfortably above ~2–3 GB (this system has `7.71 GB` total physical RAM).
- **Do not rely on `qwen3-vl:2b` for mental arithmetic**; use Windows Calculator via desktop automation instead.
- Lightweight fallback `moondream:1.8b` was **not** downloaded because `qwen3-vl:2b` passed compatibility, memory stability, and vision accuracy tests.
