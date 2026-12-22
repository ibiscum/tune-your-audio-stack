---
title: 'Tune Your Audio Stack'
layout: hextra-home
params:
  width: wide
---

{{< hextra/hero-container
  image="images/audio-stack-landing.png"
  imageWidth="900"
  imageTitle="audio stack"
>}}
  <div class="hx:mt-6 hx:mb-6">
    {{< hextra/hero-headline >}}Tune Your Audio Stack
    {{< /hextra/hero-headline >}}
  </div>
  <div class="hx:mb-12">
    {{< hextra/hero-subtitle >}}A collection of practical guides and runbooks for building
  a high-quality Linux audio stack.
    {{< /hextra/hero-subtitle >}}
  </div>
  <div class="hx:mb-6">
    {{< hextra/hero-button text="Get Started" link="docs/introduction/" style="border-radius:0">}}
  </div>
{{< /hextra/hero-container >}}

<div class="hx:mt-6">
  {{< hextra/feature-grid >}}
    {{< hextra/feature-card
      icon="fast-forward"
      title="Raspberry Pi Boot Troubleshooting"
      subtitle="Choosing SATA SSDs needed some tweaking of configuration parameters and analysis of previous boot logs. Read more..."
      style="border-radius:0;"
      link="docs/os/raspberry-pi-boot-troubleshooting/" >}}
    {{< hextra/feature-card
      icon="clock"
      title="No realtime clock"
      subtitle="In this setup, the Pis do not have a battery-backed RTC, so the time may be incorrect after a cold boot until network time sync completes. With running certain services, this can cause immediate shutdown after boot. Read more..."
      style="border-radius:0;"
      link="docs/os/no-realtime-clock/" >}}
    {{< hextra/feature-card
      icon="beaker"
      title="Audiotools-Rs"
      subtitle="Audiotools-Rs provides command-line utilities for maintaining a local music library, submitting playback data to Last.fm, and coordinating playback across MPD, Shairport Sync/AirPlay, and Snapcast. Read more..."
      style="border-radius:0;"
      link="docs/applications/audiotools-rs/" >}}
    {{< hextra/feature-card
      icon="play"
      title="Customized Snapcast"
      subtitle="To avoid disturbing the upstream Snapcast repository, I forked it and added mostly regression tests with help from GitHub Copilot to better understand what is happening without changing the behaviour. Read more..."
      style="border-radius:0;"
      link="docs/snapcast/snapcast-fork/" >}}
    {{< hextra/feature-card
      icon="play"
      title="Shairport-Sync Notes"
      subtitle="A focused set of changes and regression checks around my Shairport-Sync fork, documented to explain behaviour. Read more..."
      style="border-radius:0;"
      link="docs/shairport-sync/" >}}
    {{< hextra/feature-card
      icon="code"
      title="Migrate to Rust"
      subtitle="My long-term goal is to move at least all user-space audio stack components to Rust, mainly for low-latency performance and memory safety. Read more..."
      style="border-radius:0;"
      link="docs/applications/" >}}
  {{< /hextra/feature-grid >}}
</div>
