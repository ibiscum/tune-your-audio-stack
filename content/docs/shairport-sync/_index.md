---
title: Shairport-Sync Notes
weight: 20
type: docs
prev: /
next: docs/shairport-sync/shairport-main-flow
sidebar:
  open: false
---

You can find my fork here: [Shairport-Sync fork](https://github.com/ibiscum/shairport-sync)

I generated documents that explain the program flow in detail. They helped me understand how Shairport-Sync works.

[Shairport Main Flow](/docs/shairport-sync/shairport-main-flow/) -- Overview of the main Shairport-Sync execution flow and core control path.

[ALSA Audio Backend Flow](/docs/shairport-sync/alsa-audio-backend-flow/) -- How the ALSA backend handles output buffering, playback timing, and device interaction.

[Pipe Audio Backend Flow](/docs/shairport-sync/pipe-audio-backend-flow/) -- Flow for the pipe backend used to forward decoded audio to external consumers.

[Player Flow](/docs/shairport-sync/player-flow/) -- End-to-end playback flow from decoded frames to synchronized audio output.

[Activity Monitor Flow](/docs/shairport-sync/activity-monitor-flow/) -- Monitoring and activity-state transitions used to track stream/player behavior.

[D-Bus Service Flow](/docs/shairport-sync/d-bus-service-flow/) -- D-Bus service interactions for status reporting and control integration.

[RTP Flow](/docs/shairport-sync/rtp-flow/) -- RTP packet handling flow for receiving, sequencing, and preparing network audio data.
