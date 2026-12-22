# Hardware Detection Report

> Automatically detected via Windows PowerShell CIM/WMI and **LLMFit `v1.1.26`**.
> Note: The actual detected hardware differs substantially from the reference specification provided in the prompt (Acer Aspire Lite AMD Ryzen 7 5700U / 16 GB RAM). All model selection, sizing, and configuration decisions are based strictly on the **actual detected hardware** below.

## Summary

| Property | Reference Spec (Prompt) | Actual Detected Hardware |
| --- | --- | --- |
| Manufacturer / Model | Acer Aspire Lite | **Acer Aspire Lite AL15-52** |
| OS | Windows 64-bit | **Microsoft Windows 11 Home Single Language (64-bit, Build 26300)** |
| CPU | AMD Ryzen 7 5700U | **12th Gen Intel(R) Core(TM) i5-1235U** |
| Physical Cores / Logical Threads | — | **10 physical cores / 12 logical processors** |
| Base / Max Clock | — | **1300 MHz base (turbo higher)** |
| Total Physical RAM | 16 GB | **7.71 GB** (`8 GB` DDR4-3200 single module, Part `ZH4G6S8DXN`) |
| Available RAM at Setup | — | **~0.83 – 1.61 GB** (varies with running desktop apps) |
| Measured RAM Bandwidth (LLMFit) | — | **~19 GB/s** |
| GPU | AMD Radeon Integrated | **Intel(R) UHD Graphics** (`0x8086:0x4628`) |
| GPU Driver Version | — | **32.0.101.7080** (2025-11-03) |
| Dedicated VRAM | — | **0 GB** (integrated GPU; uses shared system RAM) |
| Vulkan Support | Unverified | **Vulkan 1.4.323 detected** (`Intel(R) UHD Graphics`, shared heap `3.86 GiB`, driver budget `3.47 GiB` — NOT dedicated VRAM) |
| ROCm / CUDA / NPU | Unverified | **Not available** (`nvidia-smi`, `rocm-smi`, `npu-smi` not found) |
| LLMFit Detected Backend | — | **CPU (x86)** (`has_gpu: false`) |
| Ollama Runtime Backends | — | `ggml-cpu-alderlake.dll` (active), `vulkan\ggml-vulkan.dll` (present; disabled by default unless `OLLAMA_IGPU_ENABLE=1`) |
| F: Drive Type & Filesystem | — | **SDXC Card (`SD` bus), exFAT** (`127.86 GB` total) |
| F: Drive Free Space (Pre-Setup) | — | **110.45 GB free** (`118,598,139,904` bytes) |
| Internal Storage (Not Used) | — | Phison `ESO512GHLCA1-E9C` 512 GB NVMe SSD (C:/D: — untouched) |

## Key Engineering Implications

1. **Tight System RAM (`7.71 GB` total)**: Large 7B/8B/9B models are unsuitable. Only compact quantized vision models (`~1.6–2.0 GB` download, `~2.2–2.8 GB` active runtime footprint) can operate safely without excessive paging or destabilizing Windows, DeskDive, and a browser.
2. **Integrated GPU Shared Memory**: The Vulkan heap (`3.86 GiB`) is carved out of the same `7.71 GB` system RAM pool — it must NOT be counted as additional physical RAM. Ollama `v0.40.25` intentionally drops the integrated GPU by default (`dropping integrated GPU; to enable, set OLLAMA_IGPU_ENABLE=1`) and uses `ggml-cpu-alderlake.dll`.
3. **SDXC Card (`exFAT`) Storage Characteristics**: `F:` provides plenty of capacity (~110+ GB free) but has lower random/sequential I/O than NVMe SSD, so model downloads and cold model loads take longer. Also, `exFAT` does not record POSIX ownership (requiring `-c safe.directory=F:/AI-Workspace/DeskDive/Source` on Git commands without altering global git config) and does not preserve exact file timestamps during `tar.exe` extraction.
