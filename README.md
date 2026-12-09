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
  No Google licence, no proprietary driver, and the camera, the speaker and both Edge TPUs still work.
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

<img src="assets/stack.svg" alt="Data path for the camera, audio bar, Edge TPUs and the unsolved microphone array" width="100%">

## The results

| Goal | Status |
|---|---|
| Replace ChromeOS with UEFI firmware | done, `MrChromebox-2609.3` (coreboot + edk2) |
| Debian on the internal SSD | done, 13.8 |
| Camera video in a browser | done, RTSP to `v4l2loopback`, visible as a normal webcam |
| Audio bar speaker | done, standard USB Audio Class, card `Viking` |
| Both Edge TPUs running inference | done, **3.38 ms/image, 296 img/s** |
| Google Meet in Chromium | works with no licence |

## The four findings that took the longest

1. **Write-protect is a split pad you must bridge, not a screw you remove.** See above.
2. **The camera's RTSP URL carries a query string**: `rtsp://<ip>:554/main-video?width=1920&height=1080`. Every generic path guess returns 404. The URL is advertised by the camera itself through gRPC `GetVideoFormats`.
3. **The audio bar's speaker is reachable over USB**, even though Lenovo's own spec sheet says "audio out only". It enumerates as `18d1:8004 Google Inc. Viking` and plays through the 20 W amplifier with no proprietary protocol.
4. **The two Coral halves must be built against the same TensorFlow version**, and Python 3.13 has no `tflite_runtime` wheel. A mismatch gives `Failed to load delegate from libedgetpu.so.1` with no other explanation.

## Repo layout

```
assets/   the diagrams in this README, as editable SVG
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

- **The audio bar's microphone array** is not exposed over USB, and its Ethernet protocol is not documented. Its gRPC port only exposes a firmware updater (`loonix.embedded.updater.LoonixUpdater`), and the 33 RTSP mount points tried all return 404. The speaker works, the microphone does not.
- **The camera's ONVIF endpoint** is advertised on port 1000 but never listens, so ONVIF discovery is unusable. gRPC is the real API.
- **The camera's on-device people counting** (`GetPeopleCount`) refuses to start without the detector being enabled first. Not solved.

## Disclaimer

Not affiliated with Google, Lenovo, Huddly or Inventec. This is reverse engineering for interoperability on hardware I own. The Lenovo Hardware Maintenance Manual referenced in the document is **not** redistributed here; the document links to Lenovo's own download.

## Licence

Text and diagrams: CC BY-SA 4.0. Scripts: MIT.
