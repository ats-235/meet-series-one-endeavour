# Liberating a Google Meet Series One compute system

Everything I measured, learned and broke while turning a second-hand **Google Meet Series One** room kit (Lenovo, board `ENDEAVOUR`) into a plain Debian machine that still does video conferencing, with no Google licence and no proprietary driver.

The full technical write-up is in **[docs/google-meet-series-one-endeavour.md](docs/google-meet-series-one-endeavour.md)**.

## What the hardware actually is

A Chromebox. Board `ENDEAVOUR-HMDJ`, i7-8550U, 4 GB RAM, 128 GB SATA SSD, and three things that make it worth the effort:

| Component | Detail |
|---|---|
| Network | **5 Gigabit Ethernet** ports: 1 Realtek uplink + 4 Intel I350 with PoE |
| Neural | **2 Coral Edge TPU** on one M.2 module, 8 TOPS total |
| Peripherals | a PoE camera (Huddly) and a PoE audio bar (Inventec), both on a private `192.168.16.0/24` segment |

## The results

| Goal | Status |
|---|---|
| Replace ChromeOS with UEFI firmware | done, `MrChromebox-2609.3` (coreboot + edk2) |
| Debian on the internal SSD | done |
| Camera video in a browser | done, RTSP to `v4l2loopback`, visible as a normal webcam |
| Audio bar speaker **and** microphone | done, standard USB Audio Class |
| Both Edge TPUs running inference | done, **3.38 ms/image, 296 img/s** |
| Google Meet in Chromium | works with no licence |

## The four findings that took the longest

1. **Write-protect is a split pad you must bridge, not a screw you remove.** The published MrChromebox photo points at a *different board*. On `ENDEAVOUR` the pad is at the bottom left, cut in two by a slot, and a screw head alone is too small to connect both halves. A washer does it. See [docs §3.1](docs/google-meet-series-one-endeavour.md).
2. **The camera's RTSP URL carries a query string**: `rtsp://<ip>:554/main-video?width=1920&height=1080`. Every generic path guess returns 404. The URL is advertised by the camera itself through gRPC `GetVideoFormats`.
3. **The audio bar exposes its microphone over USB**, even though Lenovo's own spec sheet says "audio out only". Measured: real signal, `max_volume: -7.2 dB`.
4. **The two Coral halves must be built against the same TensorFlow version**, and Python 3.13 has no `tflite_runtime` wheel. Mismatch gives `Failed to load delegate from libedgetpu.so.1` with no other explanation.

## Repo layout

```
docs/     the full write-up, 750 lines, measurements included
scripts/  the glue that makes the room work
```

| Script | Role |
|---|---|
| `meet-bridge.sh` | builds `br0` over the four PoE ports, loads `v4l2loopback` |
| `meet-camera.sh` | `ffmpeg` RTSP to `/dev/video0`, restarted by systemd |
| `mjpeg_server.py` | re-publishes the camera as `multipart/x-mixed-replace` for a browser |
| `coral-inference-test.py` | minimal Edge TPU inference, proves the delegate is used |
| `coral-benchmark.py` | latency measurement |

## What does not work, and why

- **The camera's ONVIF endpoint** is advertised on port 1000 but never listens, so ONVIF discovery is unusable. gRPC is the real API.
- **The audio bar's Ethernet protocol** is not documented. Its gRPC port only exposes a firmware updater (`loonix.embedded.updater.LoonixUpdater`). The 33 RTSP mount points I tried all return 404. The microphone is reachable over USB, so this matters less than it sounds.
- **The camera's on-device people counting** (`GetPeopleCount`) refuses to start without the detector being enabled first. Not solved.

## Disclaimer

Not affiliated with Google, Lenovo, Huddly or Inventec. This is reverse engineering for interoperability on hardware I own. The Lenovo Hardware Maintenance Manual referenced in the document is **not** redistributed here; the document links to Lenovo's own download.

## Licence

Text: CC BY-SA 4.0. Scripts: MIT.
