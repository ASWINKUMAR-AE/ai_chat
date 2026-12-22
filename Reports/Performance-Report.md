# Performance & Stress Test Report

> Measured live on **Acer Aspire Lite AL15-52** (`i5-1235U`, `7.71 GB RAM`, CPU `ggml-cpu-alderlake.dll`, **Ollama `v0.40.25`**, **`qwen3-vl:2b`**).

## Summary Metrics

| Metric | Measured Value |
| --- | --- |
| Cold Load (`POST /api/generate`, first load) | `22,083 ms` (~22.1 s) |
| Warm Non-Stream Chat (`"Reply OK"`) | `256 ms` |
| Streaming TTFT (`POST /api/chat` stream) | `402 ms` (`1,094 ms` total, 17 chunks) |
| 10-Request Stress Test Wall Time (avg / min / max) | **`205.4 ms`** / `168 ms` / `293 ms` |
| 10-Request Stress Test Avg Generation Speed | **`24.41 tok/s`** |
| 10-Request Stress Test Failures | **`0 / 10`** |
| Free System RAM (Stress Start -> End) | `0.95 GB` -> `0.78 GB` (of `7.71 GB` total) |
| Vision `V1` (`320×200` PNG) | `77,819 ms` wall (`68,874.8 ms` prompt/image eval, `10.75 tok/s`) |
| Vision `V2` (`640×420` PNG) | `70,543 ms` wall (`63,583.2 ms` prompt/image eval, `11.33 tok/s`) |
| Average Vision Wall Latency (V1 & V2) | **`74,181 ms`** (~74.2 s) |

## LLMFit Estimate vs Measured Reality

- **LLMFit backend**: CPU (x86), `~19 GB/s` measured RAM bandwidth.
- **Actual lightweight text TPS**: `12.11–34.99 tok/s` (stress avg `24.41 tok/s`) — very responsive for text!
- **Actual vision bottleneck**: Vision encoder prompt evaluation dominates total latency (`~64–69 s` per image on CPU, independent of small vs medium resolution).

## Stability Verdict

- **Text inference & API server**: Highly stable (`0/10` failures, `0` crashes, `0` timeouts).
- **Memory pressure**: Tight due to `7.71 GB` total physical RAM; closing heavy apps before running DeskDive is strongly recommended.
