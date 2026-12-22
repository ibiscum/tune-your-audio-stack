---
title: No Realtime Clock
type: docs
weight: 20
prev: docs/raspberry-pi-boot-troubleshooting/
next: /docs/snapcast/snapcast-fork/
---

In this setup, the Pis do not have a battery-backed RTC, so the time may be incorrect after a cold boot until network time sync completes. With running certain services, this can cause immediate shutdown after boot.

## Reference incident
Use this as the reference case for time-related shutdown behavior:

- Boot reached multi-user mode.
- Clock synchronized and jumped from about 01:53 to 06:03.
- `nightly-shutdown.timer` (`OnCalendar=*-*-* 02:30:00`, `Persistent=true`)
immediately triggered `nightly-shutdown.service`.

Conclusion for this incident: immediate shutdown was caused by timer catch-up after late time synchronization.

## No-RTC runbook to setup Chrony with systemd
Goal: reliable boot on no-RTC systems with predictable timer behavior.

### Step 1: Enforce one NTP stack
Use Chrony only; avoid two competing NTP clients.

```bash
systemctl is-enabled chrony.service chrony-wait.service systemd-timesyncd.service
systemctl is-active chrony.service chrony-wait.service systemd-timesyncd.service
```

Expected target state:

- `chrony.service`: enabled, active
- `chrony-wait.service`: enabled
- `systemd-timesyncd.service`: disabled/inactive (or not installed)

### Step 2: Apply baseline Chrony daemon and service tuning

Set explicit daemon options in `/etc/default/chrony` and make
`chrony.service` robust on delayed network bring-up:

```bash
cat << 'EOF' | sudo tee /etc/default/chrony
# Chrony daemon options (Debian/Raspberry Pi OS)
# -s: set system time from RTC or drift history at startup (useful on no-RTC systems)
# -F 1: enable seccomp sandboxing (compatible baseline)
DAEMON_OPTS="-s -F 1"
EOF

sudo mkdir -p /etc/systemd/system/chrony.service.d
cat << 'EOF' | sudo tee /etc/systemd/system/chrony.service.d/override.conf
[Unit]
Wants=network-online.target
After=network-online.target

[Service]
Restart=on-failure
RestartSec=5s
EOF
```

Apply a no-RTC-friendly baseline in `/etc/chrony/chrony.conf` (keep your
existing `pool`/`server` lines, and ensure these directives exist once):

```bash
sudo cp -a /etc/chrony/chrony.conf /etc/chrony/chrony.conf.bak.$(date +%F-%H%M%S)
sudo editor /etc/chrony/chrony.conf
```

Required directives:

```conf
# Fast initial correction, then normal slewing
makestep 1.0 3

# Keep RTC in sync if hardware RTC exists; harmless otherwise
rtcsync

# Save drift calibration across boots
driftfile /var/lib/chrony/chrony.drift
```

### Step 3: Configure bounded wait for synchronization

Apply a finite wait for `chrony-wait.service` so offline boots do not block
indefinitely:

```bash
sudo mkdir -p /etc/systemd/system/chrony-wait.service.d
cat << 'EOF' | sudo tee /etc/systemd/system/chrony-wait.service.d/timeout.conf
[Unit]
Wants=network-online.target
After=network-online.target

[Service]
ExecStart=
ExecStart=/usr/bin/chronyc -a 'waitsync 30 0.1'
EOF
```

### Step 4: Make timer behavior deterministic after clock jumps

For `nightly-shutdown.timer`, prevent missed-run catch-up and order it after
time sync:

```bash
sudo mkdir -p /etc/systemd/system/nightly-shutdown.timer.d
cat << 'EOF' | sudo tee /etc/systemd/system/nightly-shutdown.timer.d/override.conf
[Unit]
Requires=chrony-wait.service
After=chrony-wait.service

[Timer]
Persistent=false
EOF
```

### Step 5: Apply and enable

```bash
sudo systemctl daemon-reload
sudo systemctl enable chrony.service chrony-wait.service
sudo systemctl restart nightly-shutdown.timer
```

### Step 6: Choose fallback policy per service

Do not apply one policy to all units.

- **Strict (fail-closed):** wrong time is unsafe (for example TLS or signed
  timestamps).
  - `Requires=chrony-wait.service`
  - `After=chrony-wait.service`
- **Tolerant (fail-open):** service may start offline and recover later.
  - `Wants=chrony-wait.service`
  - `After=chrony-wait.service` (or `After=time-sync.target`)

### Step 7: Verify with checklist

```bash
systemctl cat chrony-wait.service --no-pager
systemctl cat chrony.service --no-pager
grep -E '^DAEMON_OPTS=' /etc/default/chrony
grep -E '^(makestep|rtcsync|driftfile)\b' /etc/chrony/chrony.conf
systemctl cat nightly-shutdown.timer --no-pager
systemctl show nightly-shutdown.timer -p Persistent -p After -p Requires
systemctl list-timers nightly-shutdown.timer --all --no-pager
systemctl list-dependencies time-sync.target --no-pager
timedatectl status
chronyc tracking
chronyc sources -v
systemd-analyze critical-chain --no-pager
```

Pass criteria:

- Chrony is the only active NTP client.
- `chrony.service` is ordered after `network-online.target` and restarts on transient failures.
- `/etc/default/chrony` sets `DAEMON_OPTS="-s -F 1"`.
- `/etc/chrony/chrony.conf` includes `makestep 1.0 3`, and a persistent `driftfile`.
- `chrony-wait.service` uses bounded wait (`waitsync 30 0.1`).
- `nightly-shutdown.timer` shows `Persistent=no` and depends on
  `chrony-wait.service`.
- Next timer run is the next 02:30 (not immediate catch-up).

### Step 8: Offline image/rootfs variant

When preparing a mounted target rootfs (for example `/mnt/rpi`), place the same drop-ins under:

- `/mnt/rpi/etc/default/chrony`
- `/mnt/rpi/etc/chrony/chrony.conf`
- `/mnt/rpi/etc/systemd/system/chrony-wait.service.d/timeout.conf`
- `/mnt/rpi/etc/systemd/system/chrony.service.d/override.conf`
- `/mnt/rpi/etc/systemd/system/nightly-shutdown.timer.d/override.conf`

Then enable units on first boot of that target:

```bash
sudo systemctl daemon-reload
sudo systemctl enable chrony.service chrony-wait.service
```
