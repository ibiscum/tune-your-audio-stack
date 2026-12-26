---
title: Snapcast-Rs
type: docs
prev: docs/applications/audiotools-rs/scrobbler/
next: docs/applications/snapcast-rs/snapclient-profiling/
weight: 40
---

For the current setup, the focus is on optimizing routing and processing of FLAC files streamed directly to ALSA-driven DACs.

You can find the fork here: [Snapcast-Rs](https://github.com/ibiscum/snapcast-rs)

As I use a Raspberry Pi 3B+ as a client, I did some profiling of the `snapcast-client` crate. The results are described [here](snapclient-profiling/).