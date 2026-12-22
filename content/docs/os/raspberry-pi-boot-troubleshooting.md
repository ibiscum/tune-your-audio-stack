---
title: Raspberry Pi boot troubleshooting
type: docs
weight: 15
aliases:
  - /docs/raspberry-pi-boot-troubleshooting/
prev: /docs/
next: /docs/os/no-realtime-clock/
---

This guide covers a Raspberry Pi 4 booting from a USB SSD with a HiFiBerry DAC.
It separates observations from one successful boot from steps for diagnosing a
failed cold boot.

## Observations from a successful boot

- `vcgencmd get_throttled` returned `0x0`; no undervoltage or throttling
  messages were observed in that boot.
- The SSD and root filesystem mounted without observed I/O errors, EXT4 errors,
  kernel panics, or watchdog resets.
- `hbos-bluetooth.service` failed repeatedly with a D-Bus error reporting an
  invalid signature for `Pairable`.
- `config-detect.service` completed successfully and reported using the stored
  sound card configuration `DAC2 Pro`, bypassing detection.

These observations do not establish the cause of an earlier failed boot.
In particular, the Bluetooth failure is worth investigating but has not been
shown to cause the hang.

## Capture failed boot runbook

### Step 1: Enable persistent logs before reproduction

```bash
sudo mkdir -p /etc/systemd/journald.conf.d /var/log/journal
sudo tee /etc/systemd/journald.conf.d/99-persistent.conf >/dev/null <<'EOF'
[Journal]
Storage=persistent
Compress=yes
SystemMaxUse=500M
EOF
sudo systemd-tmpfiles --create --prefix /var/log/journal
sudo systemctl restart systemd-journald
sudo journalctl --flush
sudo journalctl --list-boots --no-pager
```

Pass criteria: `journalctl --list-boots` shows multiple boot entries after
subsequent restarts.

### Step 2 (optional): Enable verbose boot logging

Edit active `cmdline.txt` (commonly `/boot/firmware/cmdline.txt` or
`/boot/cmdline.txt`):

1. Back up current file.
2. Remove `quiet` and `splash` if present.
3. Append to the same single line:

```text
systemd.log_level=debug systemd.log_target=kmsg log_buf_len=4M ignore_loglevel initcall_debug udev.log_level=debug printk.devkmsg=on
```

Mandatory constraint: `cmdline.txt` must remain a single line.

### Step 3: Reproduce and collect immediate evidence

1. Shut down: `sudo poweroff`
2. Remove power for ~10 seconds.
3. Power on and reproduce.
4. If boot hangs, restart and collect:

```bash
sudo journalctl --list-boots --no-pager
sudo journalctl -b -1 -p warning..alert --no-pager
sudo journalctl -b -1 --no-pager | grep -Ei 'under-voltage|throttl|reset|usb|uas|xhci|I/O error|ext4|watchdog|oom|segfault|panic'
sudo vcgencmd get_throttled
```

Notes:

- `-b -1` is the previous recorded boot, not always the failed attempt.
- `vcgencmd get_throttled` is current-session state only.

### Step 4: Export full diagnostics bundle

```bash
mkdir -p ~/boot-debug
sudo journalctl -b -1 -o short-monotonic --no-pager > ~/boot-debug/boot-1-full.log
sudo journalctl -k -b -1 --no-pager > ~/boot-debug/boot-1-kernel.log
sudo journalctl -b 0 -o short-monotonic --no-pager > ~/boot-debug/boot0-full.log
sudo journalctl -k -b 0 --no-pager > ~/boot-debug/boot0-kernel.log
systemd-analyze critical-chain --no-pager > ~/boot-debug/boot0-critical-chain.txt
systemd-analyze blame --no-pager > ~/boot-debug/boot0-blame.txt
```

Pass criteria: all six files exist under `~/boot-debug`.

### Step 5: Restore normal logging after diagnosis

Remove temporary debug kernel arguments from `cmdline.txt` and restore prior
settings to reduce boot log volume.

## Service investigation runbook

### Step 1: Collect current service state

```bash
systemctl --failed --no-pager
systemctl status hbos-bluetooth.service config-detect.service --no-pager -n 80
sudo journalctl -b -u hbos-bluetooth.service --no-pager
sudo journalctl -b -u config-detect.service --no-pager
systemctl is-enabled hbos-bluetooth.service config-detect.service
systemctl is-active hbos-bluetooth.service config-detect.service
```

### Step 2: Decide Bluetooth provisioning requirement

- If provisioning is required: keep `hbos-bluetooth.service` enabled and debug
  the service/package.
- If provisioning is not required: disable the service:

```bash
sudo systemctl disable --now hbos-bluetooth.service
```

### Step 3: Decide whether auto card detection is required

Only change `config-detect.service` if card detection is confirmed unnecessary.

```bash
sudo systemctl disable --now config-detect.service
sudo systemctl mask config-detect.service
```

### Step 4: Verify after each change

```bash
systemctl is-enabled hbos-bluetooth.service config-detect.service
systemctl is-active hbos-bluetooth.service config-detect.service
systemctl --failed --no-pager
```

Pass criteria: intended service states match decisions and no new critical
failures appear.

### Step 5: Roll back if needed

Restore each service to its recorded original state. If `config-detect.service`
was masked, unmask before enabling:

```bash
sudo systemctl unmask config-detect.service
```

Then re-enable only services that were previously enabled.

## Boot configuration runbook

### Step 1: Back up active boot configuration

Back up active `cmdline.txt` and `config.txt` before any change.

Mandatory constraints:

- Never replace `cmdline.txt` with a generic example.
- Preserve system-specific values (`root=PARTUUID`, filesystem options, etc.).
- Keep `cmdline.txt` as a single line.

### Step 2: Confirm hardware overlay mapping before edits

Current logs show `DAC2 Pro`; do not assume this equals `DAC Pro`.
Verify the exact card model and documented overlay before changing `config.txt`
or disabling detection logic.

### Step 3: Apply only one diagnostic boot change per test cycle

Candidate changes (one at a time):

1. Disable onboard Wi-Fi if unused: `dtoverlay=disable-wifi`
2. Disable onboard Bluetooth if unused: `dtoverlay=disable-bt`
3. If USB storage is implicated:
   - disable autosuspend: `usbcore.autosuspend=-1`
   - or apply device-specific UAS quirk, e.g.
     `usb-storage.quirks=0bda:9210:u` (confirm USB bridge ID first with
     `lsusb`)

### Step 4: Validate each single change

For each change, record:

- exact parameter changed
- boot result (success/failure)
- observed side effects (for example USB throughput impact)

Do not stack multiple experimental changes in one test.

### Step 5: EEPROM configuration checks (separate track)

Inspect/edit EEPROM config only after recording current values:

```bash
rpi-eeprom-config
sudo rpi-eeprom-config --edit
```

EEPROM updates are separate from configuration edits. Do not perform updates as a routine diagnostic step without explicit version and procedure review.
