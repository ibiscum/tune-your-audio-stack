---
title: Audiotools-Rs
type: docs
aliases:
  - /docs/audiotools-rs/
prev: /docs/applications/shairport-sync-rs/shairplay-rust/
next: /docs/applications/audiotools-rs/maintain-album-art/
sidebar:
  open: false
---

You can find my repository here: [Audiotools-Rs](https://github.com/ibiscum/audiotools-rs)

I created documents that explain the workspace applications in detail.

[Maintain Album Art](maintain-album-art) -- The application scans a directory tree for .flac and .mp3 music files and audits album-art completeness at both track and directory level.

[Scale Cover](scale-cover) -- The application standardizes cover images in the current directory by using folder.jpg as source and producing front.jpg as exact 1000x1000 JPEG.

[Scrobbler](scrobbler) -- This application reads playback metadata from Shairport Sync and/or MPD, sends Last.fm “Now Playing” updates, and attempts to scrobble recognized tracks.

[Stream Arbiter](stream-arbiter) -- monitors Snapcast stream activity and switches managed groups to the highest-priority active stream.