# Vision Model Comparison & Selection Report

> Hardware basis: **Acer Aspire Lite AL15-52**, Intel Core i5-1235U (10C/12T), **7.71 GB total physical RAM** (~1.5 GB available during setup), Intel UHD Graphics (integrated, CPU backend active).
> Source of sizes & capabilities: **Official Ollama Registry manifests** (`registry.ollama.ai`) and **Ollama Library** documentation.
> Clearly separated from measured results: real inference latency, tokens/sec, and RAM usage are recorded in `Benchmark-Report.md`.

## Selection Criteria & Weightage

| Criterion | Weight |
| --- | --- |
| Vision and UI understanding | 30% |
| Hardware compatibility (7.71 GB RAM / CPU x86) | 25% |
| Inference speed | 20% |
| Instruction and action accuracy | 15% |
| Memory efficiency | 10% |

## Top 5 Official Ollama Vision Candidates

| Rank | Ollama Model Tag | Family | Params | Download Size (Official Manifest) | Capabilities | Hardware Fit (7.71 GB RAM) | Weighted Assessment |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **1 (Primary)** | **`qwen3-vl:2b`** | Qwen3-VL | 2B | **1.76 GB** (`1,889,519,136` B) | `vision`, `tools`, `thinking` | **Good** (compact CPU/RAM footprint) | Best balance of modern GUI/agent vision reasoning, tool-calling, structured output, and small RAM footprint. Supports `thinking = false` in DeskDive for low-latency steps. |
| **2 (Fallback)** | **`moondream:1.8b`** | Moondream2 | 1.8B | **1.62 GB** (`1,738,450,635` B) | `vision` | **Good** (smallest footprint) | Slightly smaller and faster on CPU, but lacks native tool-calling and weaker multi-step GUI action accuracy. Retained as fallback only (not downloaded unless needed). |
| **3** | `qwen2.5vl:3b` | Qwen2.5-VL | 3B | **2.98 GB** (`3,200,626,601` B) | `vision` | Marginal / Tight | Strong OCR and document parsing, but ~70% larger than `qwen3-vl:2b` and risks paging on 7.71 GB total RAM. |
| **4** | `qwen3-vl:4b` | Qwen3-VL | 4B | **3.11 GB** (`3,336,618,981` B) | `vision`, `tools`, `thinking` | Marginal / Heavy | Highest vision/GUI quality in this list, but too heavy for comfortable multitasking on 7.71 GB total RAM. |
| **5** | `gemma3:4b` | Gemma 3 | 4B | **3.12 GB** (`3,350,272,259` B) | `vision` | Marginal / Heavy | Strong general vision model, but lacks `qwen3-vl`'s explicit GUI agent/tool focus and exceeds preferred RAM headroom. |

*Excluded*: `minicpm-v:8b` (`5.10 GB` download) — exceeds safe runtime memory limits on a 7.71 GB system.

## Note on LLMFit Default Catalog Recommendations

`llmfit recommend --capability vision --json` was executed on the actual hardware (`F:\AI-Workspace\LLMFit\Reports\recommend-vision.json`). Because LLMFit's general HuggingFace catalog includes many small niche OCR/research fine-tunes (e.g., `ADISH007/Aws_donut_10k_Epoch_*`, `nebulette/mnn-pocket-0.3b-vision`) that are **not** official Ollama vision-agent models, LLMFit's hardware detection (`7.71 GB RAM`, `12 logical cores`, `~19 GB/s bandwidth`, `CPU (x86)`, `Vulkan 1.4.323` integrated GPU) was combined with verified official **Ollama library** vision-language models to select the best desktop automation model.

## Final Decision

- **Primary Model (Downloaded)**: `qwen3-vl:2b` (`1.76 GB`, `vision` + `tools` + `thinking`, configured with `thinking = false` in DeskDive for fast deterministic desktop actions)
- **Fallback Model (Not Downloaded)**: `moondream:1.8b` (`1.62 GB`)
- **Cloud Fallback**: Disabled (`OLLAMA_NO_CLOUD=1`, DeskDive routes exclusively to `http://127.0.0.1:11434`)
- **Paid API Dependency**: None
