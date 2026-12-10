<p align="center">
  <img src="assets/hero.svg" alt="Google Meet Series One - Compute System ENDEAVOUR" width="100%">
</p>

<p align="center">
  <img alt="board" src="https://img.shields.io/badge/board-ENDEAVOUR--HMDJ-3FB950?style=flat-square">
  <img alt="firmware" src="https://img.shields.io/badge/firmware-MrChromebox%202609.3-39C5CF?style=flat-square">
  <img alt="os" src="https://img.shields.io/badge/os-Debian%2013.8-58A6FF?style=flat-square">
  <img alt="edge tpu" src="https://img.shields.io/badge/Edge%20TPU-296%20img%2Fs-3FB950?style=flat-square">
  <img alt="licence" src="https://img.shields.io/badge/licence-CC%20BY--SA%204.0-8B98A8?style=flat-square">
</p>

<p align="center">
  A second-hand <b>Google Meet Series One</b> room kit, taken apart and turned into a plain Debian machine.<br>
  No Google licence, no proprietary driver, and the camera, the speaker, the microphone and both Edge TPUs still work.
</p>

---

## What the hardware actually is

A Chromebox. Board `ENDEAVOUR-HMDJ`, i7-8550U, 4 GB RAM, 128 GB SATA SSD, and three things that make it worth the effort:

| Component | Detail |
|---|---|
| Network | **5 Gigabit Ethernet** ports: 1 Realtek uplink + 4 Intel I350 with PoE |
| Neural | **2 Coral Edge TPU** on one M.2 module, 8 TOPS total |
| Peripherals | a PoE camera (Huddly) and a PoE audio bar (Inventec), both on a private `192.168.16.0/24` segment |

The full technical write-up is in **[docs/google-meet-series-one-endeavour.md](docs/google-meet-series-one-endeavour.md)**: teardown, measurements, flashing, and the protocol work on the peripherals.

Every part number, PCI ID, OUI and firmware revision measured on this unit is indexed in **[Parts and part numbers](#parts-and-part-numbers)**.

## The room, wired

<img src="assets/architecture.svg" alt="Physical wiring: compute system, four PoE downlinks, camera, touch controller, audio bar, LAN uplink" width="100%">

Two rules come out of this, and both are undocumented:

- The audio bar is **statically addressed at `192.168.16.2`** and only speaks to a host that is `192.168.16.1`.
- The audio bar **only finishes booting on the 100 W port**. On a 15 W port it links at 100 Mb/s and then goes silent.

## The finding that cost an afternoon

<img src="assets/write-protect.svg" alt="Write-protect is a split pad, not a screw: a screw in the orange mounting ring does nothing, a washer bridging the split pad disables write-protect" width="100%">

Write-protect is disabled by **bridging a split pad**, with no debug cable. The published MrChromebox photo points at a *different board* and says "insert a screw". On `ENDEAVOUR` the pad is at the bottom left, cut in two by a slot, and a screw head is too small to reach both halves. A washer does it.

Three dead ends, in order: the linked photo, the orange rings (mounting holes), and the screw alone. The procedure is in [docs §3.1](docs/google-meet-series-one-endeavour.md).

## The stack, end to end

<img src="assets/stack.svg" alt="Data path for the camera, the audio bar and the Edge TPUs on Debian" width="100%">

## The results

| Goal | Status |
|---|---|
| Replace ChromeOS with UEFI firmware | done, `MrChromebox-2609.3` (coreboot + edk2) |
| Debian on the internal SSD | done, 13.8 |
| Camera video in a browser | done, RTSP to `v4l2loopback`, visible as a normal webcam |
| Audio bar speaker **and microphone** | done, standard USB Audio Class, card `Viking`, full duplex |
| Both Edge TPUs running inference | done, **3.38 ms/image, 296 img/s** |
| Google Meet in Chromium | works with no licence |

## The four findings that took the longest

1. **Write-protect is a split pad you must bridge, not a screw you remove.** See above.
2. **The camera's RTSP URL carries a query string**: `rtsp://<ip>:554/main-video?width=1920&height=1080`. Every generic path guess returns 404. The URL is advertised by the camera itself through gRPC `GetVideoFormats`.
3. **The audio bar is a plain full-duplex USB Audio device**, even though Lenovo's own spec sheet says "audio out only". It enumerates as `18d1:8004 Google Inc. Viking`, exposes **2 playback and 2 capture channels** at 48 kHz, and needs no proprietary protocol for either direction. Lenovo's spec sheet is simply wrong.
4. **The two Coral halves must be built against the same TensorFlow version**, and Python 3.13 has no `tflite_runtime` wheel. A mismatch gives `Failed to load delegate from libedgetpu.so.1` with no other explanation.

## Repo layout

```
assets/         the diagrams in this README, as editable SVG
assets/photos/  42 teardown photos, serials and barcodes mosaicked
docs/           the full write-up, 750 lines, measurements included
scripts/        the glue that makes the room work
```

| Script | Role |
|---|---|
| `meet-bridge.sh` | builds `br0` over the four PoE ports, loads `v4l2loopback` |
| `meet-camera.sh` | `ffmpeg` RTSP to `/dev/video10`, restarted by systemd |
| `mjpeg_server.py` | re-publishes the camera as `multipart/x-mixed-replace` for a browser |
| `coral-inference-test.py` | minimal Edge TPU inference, proves the delegate is used |
| `coral-benchmark.py` | latency measurement |
| `50-plankton.rules` | udev: keeps the HDMI-in bridge out of USB autosuspend, which would drop HPD |

## What does not work, and why

- **The audio bar's Ethernet protocol** is undocumented. Its gRPC port only exposes a firmware updater (`loonix.embedded.updater.LoonixUpdater`), and the 33 RTSP mount points tried all return 404. This no longer blocks anything: the bar is a standard full-duplex USB Audio Class device, so both the speaker and the microphone come over USB-C.
- **The camera's ONVIF endpoint** is advertised on port 1000 but never listens, so ONVIF discovery is unusable. gRPC is the real API.
- **The camera's on-device people counting** (`GetPeopleCount`) refuses to start without the detector being enabled first. Not solved.

## Parts and part numbers

Everything below was read off the hardware or out of `lspci`, `dmidecode` and the Lenovo maintenance manual. It is here so that a search for any of these identifiers lands somewhere useful.

### Kit and compute identity

| Part | Identifier | Notes |
|---|---|---|
| Product | **Google Meet Series One Room Kits by Lenovo**, gen 1, **Small Room Kit** | MTM **`20WA0006FR`**, family `20WA`, Lenovo model **`GQE60L`** |
| Compute System | board **`ENDEAVOUR`**, HWID **`ENDEAVOUR-HMDJ`** | ChromeOS board `endeavour-signed-mp-v3keys`, date of manufacture 2021-01-05 |
| Mainboard | **`DA00WNMBCE0 REV: E`** | silkscreen, date code 1828 |
| ODM | **Quanta Computer** | the OUI seen on the LAN, not Lenovo |
| Embedded controller | **`endeavour_v2.0.4278`** (RO) / **`endeavour_v2.0.4279`** (RW) | built 2020-11-20, never updated |
| Security chip | **CR50** | not Ti50 |
| SPI flash | **Winbond `W25Q128.V..M`**, 16 MB (16384 kB) | **WSON-8**, cannot be clipped |
| Stock firmware | fwid **`Google_Endeavour.13259.144.0`**, ro_fwid **`Google_Endeavour.13259.80.0`** | ChromeOS R132, `16093.68.30` |
| Power supply | **19 V / 4.74 A, 90 W**, barrel jack | adapter included |
| Dimensions | **284 x 135 x 29 mm, 985 g** | |

### Board silicon

| Function | Part | ID |
|---|---|---|
| CPU | **Intel Core i7-8550U**, Kaby Lake-R, 4C / 8T, 15 W | - |
| GPU | Intel **UHD Graphics 620** | `8086:5917` |
| PCH SATA / AHCI | Sunrise Point-LP | `8086:9d03` |
| USB xHCI | Sunrise Point-LP | `8086:9d2f` |
| HD Audio | Sunrise Point-LP | `8086:9d71` |
| SD host controller | Sunrise Point-LP, no visible reader | `8086:9d2d` |
| SoC UARTs | | `8086:9d66`, `8086:9d27` |
| Uplink NIC | **Realtek `RTL8111/8168`** | `10ec:8168` |
| PoE downlink NIC, x4 | **Intel `I350`** | `8086:1521` |
| Wi-Fi | **Intel `Wireless 7265`**, 2x2 AC + BT 4.2 | `8086:095a` |
| Edge TPU, x2 | **Coral M.2 Accelerator with Dual Edge TPU**, Global Unichip Corp. | `1ac1:089a` |
| RAM | **Transcend `TS256MSH64V4X`** 2 GB SO-DIMM DDR4-2400 1Rx16 1.2 V + 2 GB soldered | 4 GB total, one slot |
| SSD | **SanDisk `SD9SN8W1`** 128 GB, M.2 2280, SATA | rev `7000` |
| Fan | **Sunon `EG50060S1-1C020-S9A`**, 5 V 2.5 W | copper heat pipe |
| RTC cell | **Murata `ML1220`** 3 V rechargeable | never a CR2032 |
| M.2 slots | 1 x 2280 SSD, 1 x 2280 Coral, 1 x 2230 A/E Wi-Fi | three, all reachable |

### Peripherals

| Peripheral | Identifier | Notes |
|---|---|---|
| **Smart Camera** | model **`GHF10L`**, **Huddly AS**, OUI `90:E2:FC` | 12 MP 1/2.3", 1080p30, f/2.8, 120 degree HFOV |
| Camera identity | ONVIF name **`Smart Camera - Series One`**, DHCP hostname **`falcon`**, vendor class `Huddly Smart Camera` | serial withheld, see [`assets/photos`](assets/photos) |
| Camera services | **RTSP 554**, **gRPC 50051** `huddly.HuddlyService`, WS-Discovery UDP 3702 | ONVIF HTTP 1000 is advertised but never listens |
| Camera RTSP | `rtsp://<ip>:554/main-video?width=1920&height=1080` | the query string is mandatory |
| **Smart Audio Bar** | **Inventec Appliances**, OUI `F8:89:3C` | 20 W RMS, 80 Hz-24 kHz, 8-mic array, 4 m pickup |
| Bar USB | **`18d1:8004`** Google Inc. **`Viking`**, ALSA card `Viking` | USB Audio Class, full duplex: 2 playback + 2 capture channels, S24_3LE 48 kHz, plus an `iec958` PCM |
| Bar services | static **`192.168.16.2`**, **RTSP 554**, **gRPC 11000** `loonix.embedded.updater.LoonixUpdater` | TCP 15000 and 20000-24000 also open |
| Bar firmware | **`wshw_os.viking...2024.10.04.07`** | RTC stuck on 2023-12-19 |
| **Remote** | 2.4 GHz RF, 10 keys, 38-key QWERTY on the back, Li-ion + USB dock | no part number printed on the unit |
| Peripheral segment | **`192.168.16.0/24`**, compute at `192.168.16.1` | the bar only speaks to `.1` |
| **HDMI in** | **`18d1:501e`** "Plankton Captured HDMI Video" (UVC 1.00, YUYV only), **`18d1:5021`** "Plankton Captured HDMI Audio" (C-Media) | video on USB3 `SS02`, audio on USB2 `HS06`, powered from the HDMI cable's +5 V; resets unless a host holds `/dev/video0` open |
| HDMI-CEC | **2 x Chrontel `CH7322`** on I2C3 at `0x75` and `0x76` | CEC for the two HDMI **outputs** (iGPU Port B / Port C), not for capture |

### Firmware, drivers and tooling

| Item | Version / reference |
|---|---|
| Firmware installed | **`MrChromebox-2609.3`**, coreboot + edk2 |
| UEFI Full ROM image | **`coreboot_edk2-endeavour-mrchromebox_20261027.rom`** |
| RW_LEGACY image | **`rwl_altfw-kbl_18-mrchromebox_20260927.bin`** |
| Stock SPI backup | 16 MB, SHA256 `7a699aa2...b3e32`, hash-verified on both sides |
| `gasket` / `apex` | driver 1.1.4, DKMS, one-line patch for kernel 6.12 |
| `libedgetpu` | **`libedgetpu1-std` 16.0tf2.17.1** (feranick build, trixie) |
| `tflite_runtime` | **2.17.1**, cp312 wheel, `numpy < 2` |
| Unbrick tooling | **WSON-8 probe + CH341A programmer + 1.8 V adapter** |
| RAM upgrade | 16 GB DDR4-2400 SO-DIMM non-ECC 1.2 V, one slot, 18 GB total |
| SSD upgrade | 1 TB M.2 2280 **SATA** (NVMe adds nothing) |

Two identifiers are still missing, and neither is printed anywhere on the hardware: the **audio bar model number** and the **remote model number**. Lenovo's PSREF lists the kit as `20WA` and the camera as `GHF10L`, but names no equivalent for the bar.

## Disclaimer

Not affiliated with Google, Lenovo, Huddly or Inventec. This is reverse engineering for interoperability on hardware I own. The Lenovo Hardware Maintenance Manual referenced in the document is **not** redistributed here; the document links to Lenovo's own download.

## Licence

Text and diagrams: CC BY-SA 4.0. Scripts: MIT.
