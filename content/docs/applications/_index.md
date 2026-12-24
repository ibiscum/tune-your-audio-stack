---
title: Rust Applications
type: docs
prev: /docs/
next: /docs/applications/rmpd/
weight: 50
sidebar:
  open: false
---

Optimized Rust applications are a strong fit for embedded systems, especially for real-time audio synchronization.

- **Near-C performance with low overhead** keeps timing-sensitive DSP and scheduling loops fast on constrained hardware.
- **Deterministic runtime behavior** (no garbage collector pauses) reduces unpredictable stalls that can cause audio dropouts.
- **Memory safety without runtime penalty** improves stability for always-on embedded devices.
- **Concurrency safety** helps prevent data races between audio, networking, and control paths.
- **Low-allocation and zero-copy patterns** reduce jitter introduced by buffer churn and heap pressure.

For real-time synchronized audio streams, this directly improves:

- **Buffer stability** (fewer under/overruns)
- **Clock drift correction timing** (resampling/sync logic runs reliably on schedule)
- **End-to-end latency** (faster packet-to-playback path)
- **Inter-device alignment consistency** (lower playout jitter across devices)

