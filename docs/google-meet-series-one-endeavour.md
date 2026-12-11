# Google Meet Series One (Lenovo) - Compute System `ENDEAVOUR`

Technical documentation, hardware measurements and write-protect procedure for the Google Meet Compute System shipped in the Series One room kits.

**Version:** 1.2
**Date:** 2026-12-09
**Status:** complete. Firmware replaced, Debian installed on the internal SSD, camera and audio bar working, both Edge TPUs running inference.

> **Scope.** This document covers a second-hand unit bought without a Google licence. It records what the hardware actually is, what it can do in its intended role, and how to take it over as an ordinary x86 machine. No passwords, MAC addresses, device serial numbers or LAN addresses are included; serial and barcode labels are mosaicked in the photographs too.

---

## 0. Summary

The "Google Meet Compute System" shipped in **Series One** room kits is a **Chromebox**: board `ENDEAVOUR`, Kaby Lake-R CPU, ChromeOS locked to Google Meet. Without a Google Meet hardware licence (240 EUR ex-VAT per year per room), it does nothing.

Behind the lock is an interesting machine:

- **i7-8550U**, 4 cores / 8 threads, with AES-NI;
- **5 Gigabit Ethernet ports** (1 Realtek uplink + 4 Intel I350 PoE downlinks);
- **2 Coral Edge TPU accelerators** on a single M.2 module (8 TOPS total);
- 2 x HDMI out, 1 x HDMI in, 3 x USB-A, 1 x USB-C, Wi-Fi + Bluetooth;
- **4 GB RAM** on a single SO-DIMM slot, upgradeable to 18 GB;
- replaceable M.2 2280 SATA SSD.

The **MrChromebox** project officially supports this board: both `RW_LEGACY` and **UEFI Full ROM** are available. Write-protect is disabled by **bridging a split pad**, with no debug cable required - see §3.1, which corrects the published documentation.

The price is explicit: **the camera, the audio bar and the remote become inert** (proprietary protocol over PoE). You trade a complete video conferencing kit for a 5-port x86 node.

---

## 1. Machine identity

Read from the device in developer mode via `crossystem`, `ectool` and `lspci`.

| Item | Measured value |
|---|---|
| HWID (board) | **`ENDEAVOUR-HMDJ`** |
| ChromeOS board | `endeavour-signed-mp-v3keys` |
| Device type | `DEVICETYPE=CHROMEBOX` |
| ChromeOS | **R132**, `16093.68.30`, stable channel, Official Build |
| Active firmware (fwid) | `Google_Endeavour.13259.144.0` |
| Read-only firmware (ro_fwid) | `Google_Endeavour.13259.80.0` |
| Firmware type at boot | `developer` (developer mode active) |
| **EC** | `endeavour_v2.0.4278` (RO) / `endeavour_v2.0.4279` (RW), built **2020-11-20** |
| Security chip | **CR50** (not Ti50: `AllowUnverifiedRo` absent from `gsctool`) |
| Write-protect | **disabled** - `WP_L=1`, `crossystem wpsw_cur=0`, `gsctool -a -w` reports `Flash WP: disabled` |
| SPI flash chip | **Winbond `W25Q128.V..M`**, 16 MB (16384 kB) |
| SPI regions | descriptor read-only, ME locked, **BIOS read-write** (`0x00200000-0x00ffffff`) |
| `block_devmode` | **0** - developer mode is not blocked by policy |
| `cros_debug` | 1 |
| MrChromebox support | RW_LEGACY yes / UEFI Full ROM yes |
| Remote access | SSH server available in developer mode, full `root` shell |

**What this implies.** The device is not locked by an enterprise policy (`block_devmode=0`), so developer mode enables normally. Firmware is the stock Google build, unmodified. The EC has never been updated since 2020, consistent with a unit deployed once and then frozen. The whole diagnostic and flashing workflow can be done over SSH, with no display or keyboard attached.

---

## 2. Specifications

### 2.1 Compute

| Item | Value |
|---|---|
| CPU | **Intel Core i7-8550U** - 4C / 8T, 1.8 GHz base, 4.0 GHz turbo, 8 MB cache, 15 W |
| Chipset | Kaby Lake-R SoC, Sunrise Point-LP PCH |
| GPU | Intel **UHD Graphics 620** (`8086:5917`) |
| RAM | **4 GB** DDR4-2400 = **2 GB soldered + 1 x 2 GB SO-DIMM** (Transcend `TS256MSH64V4X`, 1Rx16, 1.2 V, made 10.2020) |
| RAM as seen by the OS | `MemTotal: 3922164 kB` (3.74 GiB) - consistent with 2 + 2 GB |
| Memory slots | **one** SO-DIMM, non-ECC, DDR4-2400 |
| Cooling | copper heat pipe + **Sunon `EG50060S1-1C020-S9A`** fan, 5 V 2.5 W |

### 2.2 Storage

| Item | Value |
|---|---|
| Shipped drive | **SanDisk `SD9SN8W1`** 128 GB, M.2 2280, **SATA** (rev `7000`) |
| Controller | PCH SATA/AHCI (`8086:9d03`), exposed as `/dev/sda` (119.2 GiB) |
| M.2 slots | **three**: 1 x 2280 for the SSD, 1 x 2280 occupied by the Coral module, 1 x 2230 A/E key for Wi-Fi |
| Swap | 7.5 GB zram (ChromeOS default) |

### 2.3 Network

| Interface | Controller | Original role |
|---|---|---|
| `eth0` | **Realtek RTL8111/8168** (`10ec:8168`) | **uplink** - the only port routed to the LAN |
| `eth1` to `eth4` | **4 x Intel I350** (`8086:1521`) | **downlink** - camera, audio bar, controller, with PoE |
| `wlan0` | **Intel Wireless 7265** (`8086:095a`), 2x2 AC + BT 4.2 | fallback |

The four I350 ports are **four separate controllers** on the same PCIe bus, not an internal switch. Under Linux they appear as four independent Gigabit NICs. The downlink ports supply **PoE** to the kit peripherals.

### 2.4 I/O

| Port | Detail |
|---|---|
| Video | 2 x **HDMI 1.4 out** with **CEC**, 1 x **HDMI 1.4 in** (wired content sharing) |
| USB | 3 x USB-A 3.2 Gen1 + 1 x USB-C 3.2 Gen1 (xHCI `8086:9d2f`) |
| Audio | 3.5 mm combo jack, **Sunrise Point-LP HD Audio** codec (`8086:9d71`) |
| Network | 5 x RJ45 Gigabit |
| Power | **19 V / 4.74 A (90 W)**, barrel jack, adapter included |
| Other | SD Host controller present (`8086:9d2d`), **no visible card reader**; several SoC UARTs exposed (`8086:9d66`, `8086:9d27`) |
| Battery | **ML1220 3 V rechargeable** (Murata) - **not** a CR2032 |
| Dimensions / weight | 284 x 135 x 29 mm, 985 g |
| Mainboard | `DA00WNMBCE0 REV: E`, date code 1828 |

### 2.5 Accelerators: two Coral Edge TPUs

| Bus | ID | Device |
|---|---|---|
| `03:00.0` | `1ac1:089a` | **Global Unichip Corp. Coral Edge TPU** |
| `04:00.0` | `1ac1:089a` | **Global Unichip Corp. Coral Edge TPU** |

Two Edge TPUs on a single M.2 2280 module: this is the **Coral M.2 Accelerator with Dual Edge TPU**, **8 TOPS** total (2 x 4 TOPS, 2 W). Under ChromeOS they appear as `/dev/apex_0` and `/dev/apex_1`. This is the silicon running **TrueVoice** noise cancellation and the camera's automatic framing.

---

## 3. Teardown findings

### 3.1 Write-protect is a **split pad to bridge**, not a screw to remove

This cost the most time, and the published documentation is misleading. Three traps in a row.

**Trap 1 - the reference photo is for a different board.** The MrChromebox Supported Devices page links `ENDEAVOUR` to `Excelsior_wp.jpg`, which shows an **Excelsior** board (the ASUS/CTL KBL Meet kit). Excelsior's instruction is "insert a screw". The pads are not the same on `ENDEAVOUR`, and that instruction does not apply.

**Trap 2 - the orange rings are mounting holes.** The write-protect pad is not an orange ring. Screwing a screw into one has **no effect**: `WP_L` stays 0, `crossystem wpsw_cur` stays 1.

**Trap 3 - a screw alone is not enough, the pad must be bridged.** The WP pad is **split into two separate contacts** by a slot. Both halves must be connected, and an ordinary screw head is **too small** to cover both.

| Landmark | Detail |
|---|---|
| Position | **bottom left of the board**, between the corner and the first RJ45 port, right in front of the metal chassis tab holding a threaded tube |
| Appearance | orange pad **cut by a horizontal slot** into two halves. Roughly **1 cm left of and 5 mm above** another plain orange ring, that one fitted with a chewed-up screw |
| Do not confuse | the adjacent **plain** orange ring (chewed screw) is a mounting hole; so is the **empty ring under the ML1220 battery** |
| Method | **bridge both halves**: a **metal washer** under the screw head, wide enough to cover the slot. Failing that, flattened aluminium foil |
| Mechanism | the two halves are two distinct nets; connecting them disables hardware write-protect on the SPI flash |
| Verification | `WP_L` flips from 0 to 1 live (`ectool gpioget`), then `crossystem wpsw_cur` = **0** and `gsctool -a -w` reports **`Flash WP: disabled`** |

**Community evidence.** GitHub issue `MrChromebox/firmware#506` on `ENDEAVOUR` concludes: "if the screw terminal contacts are bridged on the board, hardware WP is disabled". The same thread notes that a SuzyQ cable **does not expose UART** on these platforms, even with CCD open - the cable route is a dead end here. On the ChrUltrabook forum, for the `AMBASSADOR` Meet Compute of the same family: "the screw head is too small to make the jumper connections [...] I used a small washer along with the m.2 screw and that did the trick".

**Practical consequence.** Neither a SuzyQ cable nor `gsctool` is needed on this board. A washer is enough, and write-protect stays disabled for as long as the bridge is in place.

### 3.2 The rest of the board

- Three distinct M.2 slots, all reachable without removing the heat pipe.
- The Coral module is held by a screwed metal tab, components facing the board: it is a contact heatsink, not a decorative cover.
- **ML1220 rechargeable** coin cell: never replace it with a CR2032. The board charges it, and a non-rechargeable cell will overheat.
- Fan and heat pipe are sized for 15 W: silent at idle, audible under sustained load.

**Photographs.** [`assets/photos`](../assets/photos) carries 42 frames in teardown
order. The board itself is [`10-mainboard-overview`](../assets/photos/10-mainboard-overview.jpeg)
through [`19-board-detail-mounting`](../assets/photos/19-board-detail-mounting.jpeg):
DIMM and SSD, the Sunon fan and heat pipe, the Transcend SO-DIMM label, the
Delta PSU label. Serial, FRU and barcode labels are mosaicked - see the
redaction note in that directory.

---

## 4. The kit and what it can do

The documented unit is a **Small Room Kit** (MTM `20WA0006FR`), complete: compute + camera + audio bar + remote. Only the display is missing.

| Component | Specifications |
|---|---|
| **Smart Camera** `GHF10L` | 12 MP 1/2.3" sensor, 1080p30, f/2.8, **120 degree horizontal field of view**, RJ45 PoE, omnidirectional mic, **digital** PTZ, AI auto-framing. Co-developed with **Huddly** |
| **Smart Audio Bar** | 20 W RMS, 80 Hz-24 kHz, **8-microphone** linear beamforming array, 4 m pickup, **AEC + ANC + TrueVoice** via Edge TPU, 1 x USB-C UAC, 1 x stereo RCA (assistive listening), 1 x RJ45 PoE, 2 x RJ45 daisy chain |
| **Remote** | 2.4 GHz RF, 10 keys, **38-key QWERTY keyboard on the back**, Li-ion battery + USB dock |

### 4.1 Capabilities

| Capability | Detail |
|---|---|
| Two displays | 2 x HDMI out with CEC. Two maximum, a product limit |
| Wired presenting | HDMI in: one cable, no guest software |
| **Native Zoom and Webex** | built-in interoperability, **enabled by default, no extra cost** |
| **SIP (via Pexip)** | can call any SIP destination. **One-way only**: the room calls out, it cannot be called |
| Auto-framing | "Framing by Huddly", also available on remote-controlled-only devices since July 2024 |
| TrueVoice | multi-channel noise cancellation on the Edge TPU, up to 44 channels in the largest configuration |
| Voice assistant | "Hey Google, join my meeting", mute, end |
| Administration | fully remote from the Google Admin console |

### 4.2 Known limits

1. **No Cast or AirPlay receiver.** Google documents no wireless presentation receiver on Meet hardware. Wireless content goes through companion mode, otherwise it is the HDMI cable.
2. **One-way lock.** A stock Chromebox cannot become Meet hardware, and Meet hardware cannot become a normal ChromeOS device. There is no browser fallback mode.
3. **Degraded interoperability.** In Zoom or Webex: no dual screen, no captions, no chat. HDMI presenting works on Zoom and Webex, **not on Teams**.
4. **Primary platform is Meet only.** Interop lets the room join, not host.

### 4.3 Recurring cost

| Item | Amount |
|---|---|
| **Google Meet hardware licence** | **240 EUR ex-VAT / year / room** (observed at several European resellers, 230 to 280 EUR) |
| Google Workspace subscription | required in addition, on the domain |
| Kit when new (Small Room Kit, gen 1) | about 2,000 to 3,300 EUR depending on reseller |

A licence that is not renewed does not degrade gracefully: it **suspends** the room, then **deprovisions** the device and deletes its data.

---

## 5. The software lock and its timeline

Google announced in **September 2026** that its Meet hardware portfolio is moving from ChromeOS to **Android (AOSP)**. Existing ChromeOS devices remain supported until their own dates.

| Date | What ends |
|---|---|
| **end of 2027** | Google end of support (EoS) for the **Smart Camera** (Huddly) - the camera loses certification before anything else |
| **2027-06-17** | **Lenovo** end of support for the product (PSREF) |
| **June 2028** | Google end of support (EoS) for the **Series One compute** - the date that matters for the room |
| Feb 2027 / Apr 2027 | end of sale for Logitech/CTL then ASUS ChromeOS compute systems |

In other words: **18 to 24 months of comfortable support** at the time of writing, no more. A generation 1 Series One kit has no place in a five-year plan, whether licensed or converted.

---

## 6. Two paths, one trade-off

| Criterion | **A. Keep the kit** | **B. Take control** |
|---|---|---|
| Cost | 240 EUR ex-VAT / year, indefinitely | ~45 EUR (RAM) + ~25 EUR (WSON-8 probe) + one USB stick |
| What you get | a complete, remotely managed meeting room | an x86 node with 5 GbE ports and 2 Edge TPUs |
| What you lose | nothing | **camera, audio bar, remote** - permanently |
| Horizon | until June 2028 | unlimited |
| Reversibility | - | Full ROM is final (recovery only via the firmware backup) |

**The honest trade-off.** A complete kit is worth several thousand euros new; the bare machine is worth a few hundred. If the meeting room is a real need, **one annual licence costs less than what conversion destroys**. If the need is a router/firewall or a compute node, conversion is the only way to salvage anything from an unlicensed device.

There is no third path: the camera and audio bar cannot be used without the Meet software.

---

## 7. Taking control: procedure

> **Hardware required:** an HDMI display, a USB keyboard, an Ethernet cable with Internet access, a 16 GB USB stick, and **a WSON-8 probe + CH341A programmer** if you want a safety net (see §10).

### 7.1 Step 0 - read-only diagnostics

In developer mode the device runs an SSH server. From another host on the network:

```
ssh root@<compute-ip>
```

Then, without changing anything:

```
crossystem hwid              # ENDEAVOUR-HMDJ
crossystem wpsw_cur          # 1 = write-protect active
crossystem block_devmode     # 0 = developer mode not blocked
grep MemTotal /proc/meminfo  # 3922164 kB on a 2+2 GB unit
lspci -nn                    # 5 network controllers + 2 Coral
lsblk                        # SanDisk SATA SSD on sda
gsctool -a -w                # WP state, CR50 side
flashrom --wp-status         # WP state, flash side
```

**Security note.** A `root` SSH login with a short password on a flat network segment is an open door. Change it, or treat the device as already compromised. Flashing wipes everything, so the problem resolves itself at step 6.

### 7.2 Step 1 - developer mode

1. Paperclip into the **recovery hole** (above the Kensington slot), hold, press Power, release when the screen lights up.
2. On the Recovery screen: **`CTRL+D`**.
3. The prompt asks you to press the **RESTORATION** button to confirm: that is **the same physical button**, paperclip once. (`ESC` cancels.)
4. The device shows "Preparing the system for developer mode", beeps and reboots. **Wait 2 to 3 minutes without touching the keyboard**: keys pressed during that phase are ignored and the screen can stay black.
5. **"OS verification is OFF"** screen: `CTRL+D` to boot ChromeOS.
6. On the enrolment screen: **`CTRL+ALT+F2`**, log in as `chronos` (no password).

> **Mac keyboard trap.** On an Apple keyboard the function row sends media keys. The combination is **`CTRL+ALT+Fn+F2`**, or `CTRL+ALT+F2` if "Use F1, F2, etc. as standard function keys" is enabled.

### 7.3 Step 2 - RW_LEGACY first, zero risk

`RW_LEGACY` **does not require** write-protect to be disabled and **cannot brick** the device. Do this before any disassembly.

From the shell (VT2 as `chronos`, or SSH as `root`):

```
cd /tmp
curl -sI https://mrchromebox.tech | head -1     # confirm Internet access
curl -LO mrchromebox.tech/firmware-util.sh
sudo bash firmware-util.sh
```

Select **"Install/Update RW_LEGACY"**. The script is interactive (whiptail menus) and works over SSH as well as in VT2.

What you get: a **UEFI (edk2)** payload reachable with `CTRL+L`, leaving ChromeOS intact. Limitation: no UEFI NVRAM, so boot entries are not persistent.

### 7.4 Step 3 - write-protect

See §3.1 for pad identification. Summary:

1. Power off, unplug AC, open the lid.
2. Locate the **split pad** bottom left (horizontal slot, in front of the metal chassis tab).
3. Unscrew the pad's screw, insert a **metal washer** covering both halves, screw back in.
4. Reassemble, reboot into developer mode.
5. Verify: `ectool gpioget | grep WP_L` must show **1**, `crossystem wpsw_cur` **0**, `gsctool -a -w` **`Flash WP: disabled`**.

The bridge must stay in place: write-protect follows the pin state at boot (`at boot: follow_batt_pres`).

### 7.5 Step 4 - back up the stock firmware

Before flashing anything, capture the full SPI image:

```
flashrom -p internal -r /tmp/endeavour-stock.rom
```

The chip is a 16 MB Winbond `W25Q128.V..M`. Copy the file off the machine:

```
scp root@<compute-ip>:/tmp/endeavour-stock.rom ~/
```

**This file is your only way back.** Keep it somewhere other than the device.

Recorded backup for this unit (verify before relying on it):

| Item | Value |
|---|---|
| File | `firmware-backups/endeavour-stock-2026-12-09.rom` |
| Size | 16 777 216 bytes (16 MB) |
| SHA256 | `7a699aa273b89a972f6767aec9aeb12077c7620886fa753f687af2dbee0b3e32` |
| Chip reported by flashrom | `Winbond W25Q128.V..M`, 16384 kB, internal programmer |

### 7.6 Step 5 - test Linux before committing

1. Write a **live** image (Debian live, Ubuntu desktop) to the USB stick. From macOS: `diskutil list`, `diskutil unmountDisk /dev/diskN`, then `sudo dd if=image.iso of=/dev/rdiskN bs=4m`.
2. Stick into a USB-A port, reboot, **`CTRL+L`** at the dev screen.
3. Check: `ip link` (5 Ethernet interfaces), `lspci` (2 Coral), `lsblk` (the SSD).

If Linux boots and sees the hardware, conversion is safe.

### 7.7 Step 6 - UEFI Full ROM

```
sudo bash firmware-util.sh
```

1. **"Backup Current Firmware"** to the USB stick, if you skipped §7.5.
2. **"Install/Update UEFI (Full ROM)"**.
3. Reboot: the machine starts straight into UEFI, no dev screen, no ChromeOS.

### 7.8 Step 7 - install the OS

Boot the stick from UEFI and install the target: OPNsense, Proxmox, Debian. The internal SSD is an M.2 2280 SATA, so any SATA drive of the same format works.

---

## 8. After flashing: what works, what does not

### 8.1 What works

| Item | State |
|---|---|
| CPU, GPU (UHD 620) | full, AES-NI available |
| **5 x Gigabit Ethernet** | 5 independent interfaces, ideal for a router/firewall |
| 2 x HDMI out | standard video, CEC to be tested per display |
| USB-A / USB-C | full |
| Analogue audio | standard HD Audio codec, 3.5 mm jack |
| SATA SSD | replaceable |
| Wi-Fi 7265 + Bluetooth | working with `iwlwifi` firmware |
| **2 x Coral Edge TPU** | usable through the `gasket`/`apex` driver (`drivers/staging` in mainline) and `libedgetpu` |
| Cooling | firmware-controlled, no overheating observed |

### 8.2 What is lost, and what comes back

The stock firmware hides five peripherals and functions behind ChromeOS. Measured on this unit, four of them come back once Linux runs. The fifth, the remote, is untested. Two more are gone for good, and they are not hardware.

| Item | Behind the lock | After flashing |
|---|---|---|
| **Smart Camera** | proprietary protocol over PoE | **back** - RTSP + gRPC on the peripheral segment, §13.3 |
| **Smart Audio Bar** | proprietary protocol over PoE | **back** - full-duplex USB Audio, speaker and microphone, §13.4 |
| **HDMI in** | not PCI, not I2C: a USB device that only powers up once a source is plugged in | **back and verified** - standard UVC video + UAC audio, no driver to write; needs an always-on consumer to hold HPD, see below |
| **PoE on the four downlinks** | driven by the EC | **works** - 15 W on ports 11-13, 100 W on port 14; camera and bar both powered and answering on `192.168.16.0/24` |
| **Remote** | 2.4 GHz RF, paired by the Google stack | not tested |
| Google Admin remote management | - | **lost**, permanently |
| ChromeOS updates, verified boot | - | **lost**, replaced by the installed OS |

#### HDMI in is a USB capture device, not an I2C one

An earlier version of this document said HDMI in was "driven by the ChromeOS stack over I2C/SPI" and should be treated as lost. That was wrong, and the error came from conflating two unrelated chips.

The two **Chrontel `CH7322`** devices on `I2C3` (`\_SB.PCI0.I2C3`, ACPI `PRP0001` with `compatible = "chrontel,ch7322"`, addresses `0x75` and `0x76`, interrupts on GPIO `0x12` and `0x14`) are **CEC controllers only**. Chrontel's own datasheet lists input CEC, output CEC, no audio interface, no video interface. Mainline's `ch7322` driver agrees, and carries a DMI table for this exact board:

```c
static struct ch7322_conn_match google_endeavour[] = {
    { "i2c-PRP0001:00", "0000:00:02.0", "Port B" },
    { "i2c-PRP0001:01", "0000:00:02.0", "Port C" },
};
```

Port B and Port C are the iGPU's two HDMI **outputs**. The CEC chips exist so the box can power the room's displays; they have nothing to do with capture.

The input is a separate USB bridge, declared by the ACPI on the xHCI root hub next to the ordinary Type-A and Type-C ports:

| ACPI node | Name |
|---|---|
| `\_SB.PCI0.XHCI.RHUB.SS02` | `USB3 HDMI Video In` |
| `\_SB.PCI0.XHCI.RHUB.HS02` | `USB2 HDMI In` |
| `\_SB.PCI0.XHCI.RHUB.HS06` | `USB2 HDMI Audio In` |

Plug a source in and it enumerates by itself, with nothing installed and nothing configured:

```
usb 2-2: 18d1:501e  Plankton Captured HDMI Video  -> uvcvideo      -> /dev/video1
usb 1-6: 18d1:5021  Plankton Captured HDMI Audio  -> snd-usb-audio -> card 2
```

| Item | Value |
|---|---|
| Video | `18d1:501e`, UVC 1.00, `/dev/video1` + `/dev/video2` + `/dev/media0` |
| Formats | `YUYV` 1920x1080 at 60 / 50 / 30, 1280x720 at 60 |
| Audio | `18d1:5021`, C-Media, ALSA card 2, capture on, volume 28/28 |
| Drivers | none to install: `uvcvideo` and `snd-usb-audio` bind automatically |
| Power | drawn from the HDMI cable's +5 V, so the bridge is invisible until a source is connected |
| HID interface | consumer volume/mute only, no vendor control channel to unlock |

**Status: verified, with one caveat that matters.** With a MacBook as source the bridge delivers frames. 300 frames of `YUYV` 1920x1080 were captured and decoded, showing the source's own Displays panel with the external display recognised as **`TSB48kHz`**. No driver work, no firmware, no board init.

**The caveat is HPD.** The bridge resets its entire USB side whenever the UVC stream is closed - both functions disconnect within 140 ms and re-enumerate about 2.5 s later:

```
[ 2457.306847] usb 1-6: USB disconnect, device number 9
[ 2457.445856] usb 2-2: USB disconnect, device number 4
[ 2459.894295] usb 2-2: new SuperSpeed USB device number 5 using xhci_hcd
[ 2462.937906] usb 1-6: new full-speed USB device number 10 using xhci_hcd
```

Each reset drops HPD, so the source loses the display. That is exactly the "the external display appears for a second, then disappears" symptom: **the bridge only stays up while a host holds `/dev/video0` open.** With a capture held open for 35 s, 267 frames arrived and not one reset occurred; with nothing consuming the stream, the board cycles.

Two consequences for anyone rebuilding this:

- HDMI in needs an **always-on consumer** on `/dev/video0`, otherwise the source never keeps the display. A plain `v4l2-ctl --stream-mmap` is enough. **On this unit the consumer is OBS**, and it works: a V4L2 source bound to `Plankton Captured HDMI Video` keeps the node open and the display stays up indefinitely. The catch is that OBS releases a capture device the moment its source leaves the active scene, so the HDMI-in source has to stay in the live scene (or in the Studio Mode preview) for as long as a source is plugged in. Hide the source and the display drops within seconds.
- Node map on this unit, worth writing down because the names are unhelpful: `/dev/video0` is the Plankton HDMI video, `/dev/video1` is its metadata node (not a second camera), `/dev/video10` is the `Meet Camera` loopback. OBS lists all three plus a `Meet Camera (video10)` entry.
- The bridge accepts **uncompressed `YUYV` only**, so that consumer costs real bandwidth. At 1280x720 and the ~8 fps this source negotiated, about 14 MB/s. Do not plan to run it off a slow bus.
- USB autosuspend must stay off, or the same HPD drop happens on idle. `scripts/50-plankton.rules` pins `power/control=on` for both Plankton functions.

**Practical consequence:** the four I350 ports become four ordinary network ports, and the room's own peripherals run on them. Out of the box, **it is no longer a meeting room**. §13 shows how to rebuild one, and the result is a Meet room with no Google licence attached.

---

## 9. Hardware upgrades

| Upgrade | Detail | Cost |
|---|---|---|
| **RAM** | one slot. Replace the 2 GB module with a **16 GB DDR4-2400 SO-DIMM non-ECC 1.2 V** → **18 GB** total (2 soldered + 16) | ~45 EUR |
| **SSD** | replace the 128 GB SanDisk with a 1 TB M.2 2280 SATA. NVMe adds nothing if the slot is wired for SATA - check before buying | ~70 EUR |
| **Coral** | two Edge TPUs already present: nothing to buy, but budget driver work | 0 EUR |
| 32 GB RAM | possible in one module, but poorly trained by this generation and pointless for a router | ~150 EUR, not recommended |

**Why 18 GB and not 32.** The i7-8550U supports 32 GB total, but there is **one slot** and 2 GB are soldered. A 16 GB module is the best capacity/reliability/price point. A 32 GB module exists but costs three times more and is not guaranteed on this firmware.

---

## 10. Risks and rollback

| Risk | Severity | Mitigation |
|---|---|---|
| **Bricking during Full ROM flash** | high | the SPI chip is **WSON-8** on this generation and **cannot be clipped**. Recovery needs a **WSON-8 pogo probe** + CH341A. Note the part is the **3 V** `JV` variant - the 1.8 V adapter belongs to the `JW` variant and will not read this chip reliably, see §10.1 |
| Developer mode refused | medium | `block_devmode=0` on this unit, so not blocked. On a managed unit the fallback is the pad plus an external programmer |
| Losing the stock firmware | high | the backup from §7.5, **on a USB stick, off the machine** |
| Losing the kit peripherals | certain | that is the price, accept it before starting |
| Write-protect re-enabled | low | once software WP is off it stays off until explicitly re-enabled; the hardware bridge only matters for the initial flash |
| ML1220 replaced by a CR2032 | **danger** | the board charges the cell. A CR2032 is not rechargeable |

**Do not** disable software write-protect manually (`flashrom --wp-disable`). The MrChromebox script handles it, and doing it by hand is a known path to a brick.

### 10.1 SPI extraction: assessed, not needed

An external programmer (CH341A, SOP8 clip, 1.8 V converters, SOP8-to-DIP8
adapters) was acquired for this build. It is **not part of the procedure**, for
three reasons.

1. **The package cannot be clipped.** `W25Q128JV` is **WSON-8**: no legs, pads
   under the body. A SOIC/SOP8 clip has nothing to grip. Reaching it means a
   WSON-8 pogo probe, or hot-air removal and a replacement chip.
2. **It would reproduce a file we already have.** The 16 MB image was captured
   through the internal programmer (§7.5) with write-protect bridged, hash
   verified on both sides and stored off-device. An external read returns the
   same bytes through a worse path.
3. **The risk window has closed.** The Full ROM flash completed and the machine
   boots Debian. External programming is brick insurance for a flash that
   already succeeded.

**Voltage trap.** `W25Q128JV` is the **3 V** family (2.7-3.6 V). The 1.8 V part
is `W25Q128JW`. Applying 1.8 V to a `JV` returns unreliable reads, and a corrupt
dump is easy to mistake for a corrupt chip. Read the marking before connecting
the converter.

**Where the programmer is still worth having.** Generic `24Cxx` / `25Qxx` work -
router, GPU and monitor firmware - recurs often enough that the kit pays for
itself. It is just not a tool this board needs.

**The sound bar is the one place a dump would say something new** - Inventec
`Viking`, running Linux, with only `LoonixUpdater` gRPC on `:11000` exposed. But
its main board is shielded, and speaker plus microphone already work over USB-C
(§13.4), so a dump is archival rather than capability. The cheaper route to the
same knowledge is to capture `LoonixUpdater` traffic during an update.

---

## 11. Appendix A - diagnostic commands

```
# identity
crossystem hwid
crossystem fwid
crossystem ro_fwid
crossystem mainfw_type
cat /etc/lsb-release

# write-protect
ectool gpioget | grep WP_L
crossystem wpsw_cur
gsctool -a -w
gsctool -a -I | grep -i allowunverifiedro   # empty = CR50
flashrom --wp-status

# hardware
grep MemTotal /proc/meminfo
lspci -nn
lsblk -o NAME,SIZE,TYPE,MODEL
lsusb
ectool version
cat /sys/block/sda/device/model

# developer mode
crossystem block_devmode
crossystem cros_debug
crossystem dev_boot_usb
crossystem dev_boot_altfw
crossystem dev_default_boot
```

> `dev_boot_legacy` is deprecated on this generation: use **`dev_boot_altfw`**.

---

## 12. Appendix B - references

| Topic | Source |
|---|---|
| Board firmware support | `docs.mrchromebox.tech/docs/supported-devices.html` (entry "Google Meet Series One (Lenovo) - ENDEAVOUR") |
| Write-protect disabling | `docs.mrchromebox.tech/docs/firmware/wp/disabling.html` |
| Developer mode | `docs.mrchromebox.tech/docs/boot-modes/developer.html` |
| Firmware types (RW_LEGACY / Full ROM) | `docs.mrchromebox.tech/docs/firmware/types.html` |
| CH341A unbricking | `docs.mrchromebox.tech/docs/support/unbricking/unbrick-ch341a.html` |
| ENDEAVOUR bring-up and WP discussion | `github.com/MrChromebox/firmware/issues/506` |
| AMBASSADOR washer fix | `forum.chrultrabook.com/t/asus-meet-compute-system-ambassador/8050` |
| Kit product data and components | `psref.lenovo.com` - "Google Meet Series One Room Kits by Lenovo", MTM `20WA` |
| Capabilities, interop, licensing | `support.google.com/meethardware` and `knowledge.workspace.google.com` |
| Android transition, September 2026 | `workspaceupdates.googleblog.com` |
| End of support dates | `knowledge.workspace.google.com/admin/meet-hardware/google-meet-hardware-certification-program-for-chromeos-and-aosp` |
| Remote-control framing, July 2024 | `workspaceupdates.googleblog.com/2024/05/google-meet-hardware-framing-improvements.html` |

---

## 13. The kit peripherals: network plan and protocols

The camera and the audio bar are **not USB devices**. They are IP peripherals on a private segment behind the compute. Everything in this section was measured on the hardware, because none of it is published anywhere.

### 13.1 Addressing plan

| Element | Value |
|---|---|
| Peripheral subnet | **`192.168.16.0/24`** |
| Compute (expected role) | `192.168.16.1` |
| **Smart Audio Bar** | **`192.168.16.2`**, static, self-assigned |
| **Smart Camera** | DHCP; falls back to APIPA `169.254.x.x`; DHCP hostname **`falcon`** |
| IPv6 | both take an EUI-64 link-local and send router solicitations at boot |
| mDNS | both advertise on UDP 5353 |

The `192.168.16.0/24` segment is the single most important thing to reproduce: the audio bar is **statically addressed** in it and will not speak to a host that is not `192.168.16.1`.

### 13.2 Physical port map (from the Lenovo HMM, `docs-reference/`)

| Port | Function | PoE |
|---|---|---|
| 9 | Ethernet **uplink** (Realtek `eno0`) | none |
| 11 | Touch Controller | 15 W |
| **12** | **Camera** | 15 W |
| 13 | free | 15 W |
| **14** | **Smart Audio Bar** (the port nearest the DC jack, often red) | **100 W** |
| 15 | DC-in | - |

**Do not daisy-chain the camera behind the audio bar.** The bar's two RJ45 daisy-chain ports are for the Add-on Audio Bar and the Mic Pods, and its pass-through PoE is only enabled once the bar is initialised. Chained that way, the camera stays dark.

**The bar needs the 100 W port.** On a 15 W port it links at 100 Mb/s but never finishes booting: no DHCP, no mDNS, silence.

### 13.3 Smart Camera

| Item | Value |
|---|---|
| OUI | `90:E2:FC:9` **Huddly AS** |
| Name (ONVIF) | `Smart Camera - Series One` |
| Serial | withheld - mosaicked in [`02-smart-camera-bottom-label`](../assets/photos/02-smart-camera-bottom-label.jpeg) |
| DHCP vendor class | `Huddly Smart Camera` |
| DHCP hostname | **`falcon`** |
| ONVIF discovery | WS-Discovery on **UDP 3702**, advertises `http://<ip>:1000/onvif/device_service` |
| ONVIF HTTP | **port 1000 does not listen**, even with a valid address |
| **RTSP** | **554**, GStreamer RTSP server, MJPEG |
| **gRPC** | **50051**, service `huddly.HuddlyService`, no reflection |

**Video URLs** (the path carries a query string, which is why generic path guessing returns 404):

```
rtsp://<ip>:554/main-video?width=1920&height=1080    MJPEG, 30 fps
rtsp://<ip>:554/main-video?width=1280&height=720     MJPEG, 30 fps
rtsp://<ip>:554/main-video?width=640&height=360      MJPEG, 30 fps
rtsp://<ip>:554/preview-video?width=832&height=624   MJPEG, 3 fps  <- lightest
```

**gRPC API.** The definition is `huddly.proto`, shipped inside the NuGet package `Huddly.CameraProto` (the npm package `@huddly/camera-proto` only contains generated JS). No server reflection: you must supply the proto.

```
grpcurl -plaintext -import-path /tmp -proto huddly.proto <ip>:50051 \
  huddly.HuddlyService/GetVideoFormats
```

RPCs worth knowing:

| RPC | Use |
|---|---|
| `GetVideoFormats` | lists resolutions **and the RTSP URI template** |
| `GetRawBuffer` | raw frame stream (`stream Chunk`) |
| `GetDetections` / `GetPeopleCount` | on-camera AI, no host TPU needed |
| `SetCnnFeature` / `GetCnnFeatureStatus` | neural features |
| `SetPTZ`, `SetPan/Tilt/Zoom`, `PtzTransition`, `SetOneShotFraming` | framing |
| `GetTemperatures`, `GetUptime`, `GetDeviceVersion` | telemetry |
| `StreamAudio` | audio, untested |

### 13.4 Smart Audio Bar

| Item | Value |
|---|---|
| OUI | `F8:89:3C` **Inventec Appliances** |
| Address | **`192.168.16.2`**, static |
| **RTSP** | **554**, standard RTSP server (`OPTIONS, DESCRIBE, SETUP, TEARDOWN, PLAY, PAUSE, GET_PARAMETER, SET_PARAMETER`) |
| **gRPC** | **11000** (fingerprinted as gRPC by nmap) |
| Other TCP open | 15000, 20000, 21000, 22000, 23000, 24000 (all `tcpwrapped`) |
| mDNS | heavy traffic on 5353, service names not yet decoded |

**Teardown.** The bar comes apart into shell, two drivers plus a passive
radiator, and two boards: the main board under dotted shields, and a separate
mic/connector board. Photographs
[`26-soundbar-shell-bottom`](../assets/photos/26-soundbar-shell-bottom.jpeg)
through [`39-mic-board-label-3`](../assets/photos/39-mic-board-label-3.jpeg).
The main board is **shielded**, which is why it cannot be probed in place.

**USB: both directions work, and it is the easy path.** Plug the bar's USB-C into the compute while Ethernet stays connected for PoE. It enumerates as `18d1:8004 Google Inc. Viking` and exposes three interfaces:

| Interface | Detail | Usable |
|---|---|---|
| **USB Audio Class** | ALSA card `Viking`, **full duplex**: 2 playback + 2 capture channels, `S24_3LE` at 48 kHz, single mixer control `PCM` (0-25, default 13 = 52 %), plus an `iec958` PCM | **yes - speaker and microphone** |
| HID | `hidraw` device | unexplored |
| CDC-ACM | `/dev/ttyACM0` | silent so far; would be a serial console on the bar's Linux |

```
amixer -c 1 sset PCM 100%          # the default 52 % is quiet
aplay  -D plughw:1,0 file.wav      # plays through the bar's 20 W amplifier
arecord -D plughw:1,0 -d 5 t.wav   # captures from the microphone array
```

`/proc/asound/card1/stream0` settles it, and `ls /proc/asound/card1` shows both `pcm0p` and `pcm0c`:

| Direction | Interface | Format | Channels | Endpoint |
|---|---|---|---|---|
| Playback | 1 | `S24_3LE` | 2 | `0x01` (OUT, adaptive) |
| **Capture** | **2** | `S24_3LE` | **2** | **`0x81`** (IN, async) |

Both run at 48 kHz. The speaker was confirmed by ear on this unit. **Lenovo's PSREF line is wrong**: it says *1x USB-C with USB 2.0 UAC (only for audio out)*, but the capture endpoint is there regardless. Nothing about the microphone is locked behind the proprietary Ethernet protocol - the bar is a standard full-duplex USB Audio Class device.

> **One caveat measured on this unit.** The capture stream enumerated and ran at the correct rate, but carried digital silence (`max_volume: -84.3 dB` over 5 s, `mean_volume: -91.0 dB`). The interface is a normal UAC capture device, so if the array stays silent the mute is on the bar's DSP side, not in the driver. Raise `PCM`, check the bar is out of standby, and re-measure before concluding anything.

#### Hardware inventory, and why this unit is now a parts donor

Opened on 2026-12-11. The bar carries **no SPI NOR at all** - storage is a single eMMC, so there is nothing to clip and nothing to reprogram out of circuit.

| Item | Part | Notes |
|---|---|---|
| Storage | **Kingston `EMMC08G-MB29`**, FBGA-153, eMMC 5.1 | 8 GB: BOOT1/BOOT2 4 MB each, plus ~7.28 GB user area |
| RAM | 3 x **Nanya `NT5AD256M16D4-HR`** DDR4 | 1.5-2 GB |
| Power | **uPI `VP9014R`** + 2 x **`VP6014 HF`** DrMOS, 4 x 10 uH | a full apps-processor VRM, not a microcontroller rail |
| Mux | **Parade `PS516A`** | |
| Config EEPROM | 8-pin Microchip SOIC, marking `SLD / E949 / WWO` | board identity only, holds no firmware. The only clippable part on the bar; left alone |
| Mic daughterboard | 8 MEMS mics -> 2 quad ADCs -> FFC | **sensors only**: no SoC, no flash, no firmware |

Three board part numbers are silkscreened, and they are easy to confuse:

| Board | Marking | Carries |
|---|---|---|
| `6050A0400601` | `MV-6` / `HSB J` | the test-point cluster: `TP101`-`TP104`, `TP306`-`TP313`, `TP405`/`TP409`/`TP410`, `TP501`/`TP505` |
| `6050R0400601` | `MV-01-Connector PVT` / `H58J` | the speaker JSTs and the intact end of the `MAIN BD` FFC |
| `6050R0400501` | `4551H` / `GTW` | the damaged board, see below |

**The damage.** During reassembly a **~40-contact, dual-row, sub-millimetre-pitch connector was torn completely off** board `6050R0400501`. The footprint survived - the pads are still on the board, though one row lost its surface finish and the whole field is covered in Kapton adhesive. The connector body is destroyed, with several solder tails snapped.

**Decision: parts donor, no repair.** This bar will not be brought back.

1. Forty contacts at sub-millimetre pitch cannot be re-made by pressure or tape. Reassembled as-is, it does not work.
2. A proper repair means hot-air rework, and the connector's part number is **not silkscreened**. Identification would have to come from the intact twin on `6050R0400601`.
3. The research value was in the storage, not the speaker.

**No dump attempted.** The eMMC is **BGA-153**, so there is no clip path - the same wall as the `W25Q128JV` on the compute (§10.1). An in-circuit read would need `CLK`/`CMD`/`DAT0`/`VCC`/`VCCQ` brought out and the SoC held in reset; anything less is a desolder-and-reball bench job. The bar's firmware is not needed for the room stack, so the cost does not justify it.

> **Consequence for the room stack.** This unit no longer provides a speaker or a microphone. The USB Audio Class path described above was measured while the bar was intact. The room stack now has to source its audio elsewhere - the display over HDMI, a USB speakerphone, or the compute's 3.5 mm jack.

### 13.5 Bring-up sequence

What a peripheral needs before it starts talking:

1. **PoE on the correct port** - 100 W for the bar, 15 W for the camera.
2. **A link partner at `192.168.16.1/24`** - the bar is statically addressed in that range.
3. **An IPv6 router advertisement** - both devices send RS at boot and go silent if nobody answers.
4. **A DHCP server** - for the camera, which otherwise falls back to APIPA.

Minimal setup on a Linux host:

```
ip link set eno1 up
ip addr add 192.168.16.1/24 dev eno1
ip -6 addr add fd00:16::1/64 dev eno1
radvd --config /etc/radvd.conf        # prefix fd00:16::/64 on eno1
dnsmasq --interface=eno1 \
        --dhcp-range=192.168.16.100,192.168.16.150,12h --log-dhcp
```

Then **power-cycle the peripheral** by unplugging its Ethernet cable. It only announces itself at boot.

### 13.6 Viewing the camera stream remotely

The stream is already MJPEG, so no re-encoding is needed. A small Python server re-publishes it as `multipart/x-mixed-replace` (what browsers expect), and an SSH tunnel exposes it:

```
# on the compute, inside tmux
python3 /tmp/mjpeg_server.py          # serves http://127.0.0.1:8080/

# on the workstation
ssh -f -N -L 9999:127.0.0.1:8080 root@<compute-ip>
# then open http://localhost:9999/
```

Pulling the Preview stream costs about 1.5 Mbit/s, which is comfortable over Wi-Fi. The 1080p Mainview stream costs about 110 Mbit/s: use it only on a wired link.

### 13.7 A working room stack on Debian

The following was built and verified on this unit: Debian 13 installed on the internal SSD, camera and audio bar on the peripheral segment, camera exposed as a virtual webcam.

| Component | Configuration |
|---|---|
| Bridge | `br0` with `eno1`, `enp5s0f1`, `enp5s0f2`, `enp5s0f3`; address `192.168.16.1/24` |
| DHCP | dnsmasq on `br0`, range `192.168.16.100-150`, static reservation for the camera |
| Camera | `192.168.16.10`, hostname `falcon` |
| Audio bar | `192.168.16.2`, plus USB Audio for speaker and microphone (2 channels each way) |
| Virtual webcam | `ffmpeg` RTSP to `v4l2loopback` on `/dev/video10`, 1280x720 YU12 |

**Validated end to end in Chromium**: the virtual webcam appears as a normal capture device and the `Viking` card provides both the microphone and the speaker. A Google Meet call can be joined from this machine with no Google licence and no proprietary driver.

Persistent units created:

| Unit | Role |
|---|---|
| `meet-bridge.service` | builds `br0`, enslaves the four PoE ports, loads `v4l2loopback` on `/dev/video10` |
| `meet-camera.service` | `ffmpeg` RTSP to `/dev/video10`, `Restart=always` |
| `dnsmasq.service` | DHCP for the peripheral segment |

**Two traps that break the room after a reboot.** Both were hit on this unit, both are silent.

1. **A kernel upgrade kills the out-of-tree modules.** `v4l2loopback` and `gasket`/`apex` are DKMS builds. Booting into a kernel whose headers are absent leaves them unbuilt: the virtual webcam simply disappears and the Edge TPUs stop, with no error anywhere except `modprobe` failing. Install the meta-package once and it stops happening:

```
apt-get install linux-headers-amd64
# then, after any kernel upgrade
dkms autoinstall
```

Do not write `modprobe v4l2loopback ... || true` in a boot script: that turns the failure into a silent one. Let the unit fail so `systemctl status` tells you.

2. **`dnsmasq` must be enabled, not just started.** Started by hand during setup, it does not survive a reboot, and the camera then falls back to an APIPA `169.254.x.x` address while `meet-camera` restart-loops against `192.168.16.10`:

```
systemctl enable --now dnsmasq
```

If it already happened, bounce the camera's bridge port to force a fresh DHCP request - the camera only asks at boot, but a link drop makes it ask again:

```
ip link set enp5s0f1 down; sleep 4; ip link set enp5s0f1 up
```

**The virtual webcam must be pinned to a fixed number.** The HDMI bridge enumerates as `video0` and `video1` whenever a source is connected, so an unpinned `v4l2loopback` lands on a different node depending on what is plugged in - and `ffmpeg` would then write the camera into the HDMI capture device. `video_nr=10` in `meet-bridge.sh` makes the node deterministic.

**Suspending must be disabled**, otherwise the machine drops off the network after a period of inactivity. Four things to set:

```
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
# /etc/systemd/logind.conf.d/90-no-sleep.conf
[Login]
IdleAction=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
```

```
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type nothing
gsettings set org.gnome.desktop.session idle-delay 0
gsettings set org.gnome.desktop.screensaver lock-enabled false
```

The `gsettings` calls need the user's session bus (`DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus`); running them as root over SSH silently does nothing. On a live image the default is `suspend` after about 20 minutes, which looks exactly like a dead machine.

Also enable Wake-on-LAN as a safety net: `ethtool -s eno0 wol g`.

### 13.8 What is still unknown

- ~~The soundbar's gRPC API~~ and ~~ports 15000 / 20000-24000~~ - **closed as moot.** No public proto was ever found, the 554 RTSP server exposed no valid mount point out of 33 tried, and the bar is now a parts donor (§13.4). `loonix.embedded.updater.LoonixUpdater` will not be mapped.
- The camera's ONVIF HTTP endpoint never listens, so ONVIF-based discovery and profile enumeration are unusable.
- Whether the camera's `StreamAudio` returns the far-end audio or its own microphones.

---

### 13.9 Kiosk on a large display

The room use case: the compute drives one TV, boots straight into a full-screen conference client, and nobody touches a keyboard.

#### The chain

| Stage | Component | State |
|---|---|---|
| Display | 2 x HDMI 1.4 out, CEC through 2 x Chrontel `CH7322` | works; CEC untested per TV |
| Video in | Huddly camera `192.168.16.10` -> RTSP -> `ffmpeg` -> `/dev/video10` | **works** |
| Audio in and out | **gone** - the soundbar is a parts donor (§13.4) | **the one blocker** |
| Browser | Chromium inside `cage`, one window, no desktop | written, not yet run on the TV |

#### Audio is the open decision, and HDMI audio is not available

The bar used to supply microphone and speaker over USB Audio Class. It does not any more, and this is the only thing between the current stack and a working room.

**Measured on this unit: there is no HDMI audio output.** `/proc/asound/cards` lists exactly one card, `avs_rt5663`, which is the 3.5 mm headset codec. The Intel Sunrise Point-LP HD Audio controller is present on PCI (`8086:9d71`) but **no codec is bound** - there is no `codec#*` node and no HDMI PCM device. So "let the TV play the sound over HDMI" is not a shortcut that works here. It would need the HDA codec brought up first, which is its own project.

That leaves the 3.5 mm jack and USB. The jack has no echo cancellation, so a plain microphone plus the TV or a wired speaker howls.

| Option | AEC | Verdict |
|---|---|---|
| **USB speakerphone** (Jabra Speak, Poly Sync, Anker PowerConf) | **hardware, inside the device** | **recommended** - enumerates as a standard UAC device, zero software, and puts the microphone next to the people instead of inside the TV |
| 3.5 mm jack + a USB microphone | none | howls |
| TV speakers over HDMI + USB microphone | none, and HDMI audio does not work on this unit anyway | not available |
| Software AEC (PipeWire `module-echo-cancel`) | yes, but fragile | fallback only |

#### Display mode

HDMI 1.4 caps at 4K30 or 1080p60. **Run 1080p60.** Conference video is 1080p at best, the UHD 620 has nothing to gain, and 30 Hz judder on a 4K panel is worse than a clean upscale. Let the TV scale 1080p to its native panel.

`meet-camera.sh` currently asks the camera for 1280x720. On a large screen that is soft. Raise the query string to `1920x1080` and check `ffmpeg` keeps up before committing to it.

#### Auto-join: one press is unavoidable

Google Meet has no deep link that starts a call. The kiosk lands on the room's permanent link and **someone presses Join**. Make that press cheap rather than trying to remove it:

1. A USB keyboard or a one-key macro pad, mapped to Enter.
2. A USB footswitch or arcade button wired as Enter.
3. `ydotool` firing Enter a few seconds after load - brittle, and it needs a fixed load time.

Do not automate the click through the DOM. Meet changes it, and the automation rots silently.

#### Files

| File | Role |
|---|---|
| `scripts/kiosk-launch.sh` | starts `cage` and puts Chromium inside it |
| `scripts/kiosk.service` | systemd unit, `Restart=always`, self-restart every 24 h |
| `/etc/kiosk/url` | the room's permanent link, one line |

#### Setup

```
# Chromium refuses to run as root, hence a dedicated user
useradd --create-home --groups video,render,audio kiosk

install -m 755 scripts/kiosk-launch.sh /usr/local/bin/
install -m 644 scripts/kiosk.service /etc/systemd/system/
install -d -m 755 /etc/kiosk
echo 'https://meet.google.com/xxx-yyyy-zzz' > /etc/kiosk/url

# cage owns the DRM device, so nothing else may hold it
systemctl disable --now gdm3 2>/dev/null || true
systemctl daemon-reload
systemctl enable --now kiosk.service
```

Then sign in to Google **once** inside the kiosk profile, so the room link does not ask for credentials on every boot. The profile lives in `/var/lib/kiosk/profile` and survives reboots.

#### Three traps

1. **Chromium will not run as root.** Hence the `kiosk` user. Running it as `ezra` would work but ties the room to a human account.
2. **The permission bubble blocks the screen.** `--use-fake-ui-for-media-stream` is what makes an unattended room possible. Without it the room waits for a click nobody will make, and the preview stays black.
3. **A kernel upgrade silently kills the camera.** `v4l2loopback` is a DKMS build (§13.7). If `/dev/video10` is gone, the kiosk shows a black preview with no error on screen. Check `systemctl status meet-camera` first, not the browser.

---

## 14. The two Coral Edge TPUs

The compute carries a **Coral M.2 Accelerator with Dual Edge TPU**: two `1ac1:089a` devices on PCI, 4 TOPS each. They are useless out of the box, because Debian does not build the staging `gasket` driver. Getting them to run inference took four separate problems to solve.

### 14.1 The driver does not build on kernel 6.12

`git clone https://github.com/google/gasket-driver` then `make` fails:

```
gasket_core.c:1376:19: error: 'no_llseek' undeclared
```

`no_llseek` was removed from the kernel. Removing the line from the `file_operations` struct restores the intended behaviour (an undefined `.llseek` means `no_llseek` for a character device), so the fix is to delete it, not to substitute `noop_llseek`, which would silently allow seeking.

```
sed -i '/\.llseek = no_llseek,/d' gasket_core.c
```

The `Makefile` only provides `all` and `clean`, so modules are installed by hand and then registered with DKMS:

```
mkdir -p /usr/src/gasket-1.0 && cp -r src/* /usr/src/gasket-1.0/
# dkms.conf: PACKAGE_NAME="gasket", BUILT_MODULE_NAME[0]="gasket", [1]="apex"
dkms add /usr/src/gasket-1.0 && dkms build gasket/1.0 && dkms install gasket/1.0
echo -e "gasket\napex" > /etc/modules-load.d/gasket.conf
```

After that, `/dev/apex_0` and `/dev/apex_1` appear and both PCI devices bind to `apex` (driver version 1.1.4).

### 14.2 The official Coral repository is dead

`https://packages.cloud.google.com/apt coral-edgetpu-stable` returns **403 Forbidden** and has no `Release` file for any suite. The working source is **`github.com/feranick/libedgetpu`**, which publishes `.deb` builds per Debian codename, including trixie:

```
libedgetpu1-std_16.0tf2.17.1-1.trixie_amd64.deb
```

### 14.3 The two halves must be the same TensorFlow version

The single most common failure is `Failed to load delegate from libedgetpu.so.1` caused by a mismatch between the `libedgetpu` build and the `tflite_runtime` build. They must come from the same TF release.

| Component | Version used here |
|---|---|
| `libedgetpu1-std` | `16.0tf2.17.1` (feranick) |
| `tflite_runtime` | `2.17.1` cp312 wheel (feranick/TFlite-builds) |
| `numpy` | **< 2** (1.26.4) - the wheel is built against NumPy 1.x |

### 14.4 Python 3.13 has no wheels

Debian 13 ships Python 3.13; `tflite_runtime` wheels stop at 3.12. Solution: a separate 3.12 interpreter, which `uv` makes painless.

```
uv python install 3.12
uv venv --python 3.12 /opt/coral/venv
uv pip install --python /opt/coral/venv/bin/python "numpy<2" pillow ./tflite_runtime-2.17.1-cp312-cp312-linux_x86_64.whl
```

### 14.5 Result

```python
from tflite_runtime.interpreter import Interpreter, load_delegate
it = Interpreter(model_path="model_edgetpu.tflite",
                 experimental_delegates=[load_delegate("libedgetpu.so.1")])
```

| Test | Result |
|---|---|
| MobileNetV2 224x224, int8, 965 classes | inference correcte |
| Latency | **3.38 ms, soit 296 images/s** |
| Same model without the delegate | fails with `unresolved custom op: edgetpu-custom-op` |

The failure without the delegate is the proof that the accelerator is really used: the model is compiled for the Edge TPU and cannot run anywhere else.

---

## 15. Measurement log

| Date | Action | Result |
|---|---|---|
| 2026-12-08 | Kit received | complete, 19 V adapter included |
| 2026-12-08 | Network inventory | present on the LAN, OUI **Quanta Computer** (the ODM, not Lenovo) - consistent, Google has this compute built by Quanta |
| 2026-12-09 | Teardown | 3 x M.2, Coral dual TPU module, single SO-DIMM slot, split WP pad identified |
| 2026-12-09 | Software diagnostics | `ENDEAVOUR-HMDJ`, CR50, WP active, `block_devmode=0`, R132, Winbond 16 MB SPI |
| 2026-12-09 | Remote access | SSH server active in developer mode, full `root` shell: all diagnostics and flashing possible with no display or keyboard |
| 2026-12-09 | Developer mode | enabled |
| 2026-12-09 | Write-protect | **disabled** - split pad bridged with a washer. `WP_L=1`, `wpsw_cur=0`, `Flash WP: disabled`. Two dead ends eliminated along the way: the ring under the ML1220 and the neighbouring screw (both mounting holes) |
| 2026-12-09 | Stock firmware backup | **done** - `flashrom -p internal -r`, 16 MB read, SHA256 `7a699aa2...b3e32`, stored off-device and hash-verified on both sides |
| 2026-12-09 | RW_LEGACY | installed (`rwl_altfw-kbl_18-mrchromebox_20260927.bin`). edk2 display fails on this board: white screen, then a fallback into recovery |
| 2026-12-09 | **UEFI Full ROM** | **flashed** - `coreboot_edk2-endeavour-mrchromebox_20261027.rom`, BIOS reports `MrChromebox-2609.3`, vendor `coreboot` |
| 2026-12-09 | Linux | Debian 13 live from USB, 5 NICs up, 2 Coral visible on PCI, no gasket/apex driver in the Debian kernel |
| 2026-12-09 | Camera brought up | PoE OK on a 15 W port, DHCP, gRPC on 50051, RTSP MJPEG 1080p30 and preview 3 fps, live image confirmed |
| 2026-12-09 | Soundbar brought up | needs the 100 W port and the `192.168.16.0/24` segment; static `192.168.16.2`, RTSP 554 (33 mount points tried, none valid), gRPC 11000 = `loonix.embedded.updater.LoonixUpdater` only, firmware `wshw_os.viking...2024.10.04.07`, clock stuck on 2023-12-19 |
| 2026-12-09 | **Soundbar speaker solved** | USB-C into the compute: enumerates as `18d1:8004 Google Inc. Viking`, standard USB Audio Class, mixer `PCM` at 100 %, tone audible. No proprietary protocol needed |
| 2026-12-09 | Soundbar microphone | **exposed over USB** - card `Viking` carries a 2-channel capture endpoint (`pcm0c`, interface 2, `S24_3LE`, 48 kHz). Enumerated and streaming; see the silence caveat in §13.4 |
| 2026-12-09 | **OS installed on the SSD** | Debian 13.8, `sda2` 110.8 GB ext4 + 8.2 GB swap, ESP 300 MB, hostname `ezra-endeavour`, SSH key persistent |
| 2026-12-09 | Room stack | bridge `br0`, dnsmasq, camera at `192.168.16.10`, bar at `192.168.16.2`, virtual webcam `/dev/video10` at 1280x720, audio in and out on card `Viking` |
| 2026-12-09 | Sleep disabled | systemd targets masked, logind `IdleAction=ignore`, GNOME `sleep-inactive-ac-type=nothing`, `idle-delay=0`, Wake-on-LAN on |
| 2026-12-09 | **Room stack validated** | Chromium sees `/dev/video10` as a capture device and the `Viking` card as microphone + speaker |
| 2026-12-09 | **Coral TPUs operational** | `gasket`+`apex` built (one-line patch for 6.12), DKMS registered, `libedgetpu` 16.0tf2.17.1, `tflite_runtime` 2.17.1 on Python 3.12 via uv, **3.38 ms/inference, 296 img/s** |
| 2026-12-10 | **Hardware photos** | 42 teardown photos added under `assets/photos`, serials, FRU numbers, MACs and every decodable barcode mosaicked; verified by re-running OCR and a barcode decoder over the redacted files |
| 2026-12-10 | SPI extraction assessed | **not needed** - WSON-8 cannot be clipped, the 16 MB image already exists from the internal programmer, and the flash already succeeded. See §10.1 |
| 2026-12-11 | Soundbar teardown | 8 GB Kingston `EMMC08G-MB29` eMMC 5.1, **no SPI NOR anywhere**, 3 x Nanya DDR4, uPI VRM. The mic daughterboard is **sensors only** - 8 MEMS into 2 quad ADCs into an FFC, no SoC and no flash |
| 2026-12-11 | Kiosk prerequisites | Chromium, `ffmpeg` and `cec-ctl` present, **`cage` missing**. A 4K display is live on `HDMI-A-2` (3840x2160, 2560x1440, 1920x1080). **No HDMI audio**: `/proc/asound/cards` holds only `avs_rt5663` (the 3.5 mm codec), and the HDA controller `8086:9d71` binds no codec at all |
| 2026-12-11 | **Soundbar destroyed** | a ~40-contact dual-row connector was torn off `6050R0400501` during reassembly. Pads survived, connector did not. **Decision: parts donor, no repair, no dump** - see §13.4. The room stack loses its speaker and microphone |
