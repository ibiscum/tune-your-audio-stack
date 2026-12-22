---
title: Cyanrip-Rs
type: docs
prev: /docs/applications/rmpc/
weight: 10
next: /docs/applications/shairport-sync-rs/
---
sidebar:
  open: true

**cyanrip-rs** is a Rust port of the cyanrip CD ripping program.

You can find my repository here: [Cyanrip-Rs](https://github.com/ibiscum/cyanrip-rs)

[Architecture -- Context Mapping](architecture-context-mapping) -- This document explains how the Rust codebase replaces the upstream C monolithic runtime context **cyanrip_ctx** with explicit, smaller structures and typed flow boundaries.

[CDDA Paranoia State Machine](cdda-paranoia-state-machine) -- This document captures the state machine for paranoia-mode ripping. It is derived from **src/cyanrip_main.c**.
