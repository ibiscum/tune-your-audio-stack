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
    {{< hextra/hero-subtitle >}}A collection of practical guides and runbooks towards
  a high class Linux audio stack.
    {{< /hextra/hero-subtitle >}}
  </div>
  <div class="hx:mb-6">
    {{< hextra/hero-button text="Get Started" link="docs" style="border-radius:0">}}
  </div>
{{< /hextra/hero-container >}}

<div class="hx:mt-6">
  {{< hextra/feature-grid >}}
    {{< hextra/feature-card
      icon="fast-forward"
      title="Raspberry Pi Boot Troubleshooting"
      subtitle="Choosing SATA SSDs needed some tweaking of configuration parameters and analysis of previous boot logs. Read more..."
      style="border-radius:0;"
      link="/docs/raspberry-pi-boot-troubleshooting" >}}
    {{< hextra/feature-card
      icon="clock"
      title="No realtime clock"
      subtitle="In this setup, the Pis do not have a battery-backed RTC, so the time may be incorrect after a cold boot until network time sync completes. With running certain services, this can cause immediate shutdown after boot. Read more..."
      style="border-radius:0;"
      link="/docs/no-realtime-clock" >}}
  {{< /hextra/feature-grid >}}
</div>
