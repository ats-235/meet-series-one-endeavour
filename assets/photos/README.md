# Hardware photos

Real photographs of this unit. Kept small on purpose - they are documentation,
not an archive.

## Convention

- One file per subject, named `NN-subject.jpeg`, zero padded so they sort in
  teardown order: `01-kit-closed.jpeg`, `02-panel-removed.jpeg`,
  `03-write-protect-pad.jpeg`, `04-mainboard-label.jpeg`.
- Long edge 1600 px, JPEG quality 80. Bigger is wasted on GitHub.
- **Strip all EXIF.** This repo is public and a phone writes GPS, device
  serials and timestamps into every frame.
- Convert to sRGB. macOS shoots Display P3 and GitHub does not colour manage,
  so unconverted files look oversaturated.

## Adding one

```bash
sips -Z 1600 -m "/System/Library/ColorSync/Profiles/sRGB Profile.icc" \
     -s format jpeg -s formatOptions 80 \
     in.jpeg --out assets/photos/03-write-protect-pad.jpeg
exiftool -all= -overwrite_original assets/photos/03-write-protect-pad.jpeg
```

Typical result is 120-200 KB per photo, so a dozen of them costs about 2 MB -
less than a single firmware dump would.

Reference them from `docs/` as `../assets/photos/03-write-protect-pad.jpeg`,
and from the top-level README as `assets/photos/03-write-protect-pad.jpeg`.

## Redaction

Serial numbers, FRU part numbers and MAC addresses are mosaicked before a photo
lands here. The label stays visible so you can see *that* there is a label, but
the value is unreadable. Barcodes and QR codes are treated the same way - a
decoded QR is a serial number with extra steps.

The mosaic is applied with `ffmpeg`, 12 px blocks:

```bash
ffmpeg -i in.jpeg -vf "crop=W:H:X:Y,scale=iw/12:ih/12:flags=neighbor,scale=iw*12:ih*12:flags=neighbor" ...
```

Check the result, do not trust the first pass: re-run OCR and a barcode decoder
over the redacted file. If a code still decodes, the mosaic missed it.

## Index

Teardown order, not capture order.

| File | Size | Weight |
|---|---|---|
| `01-compute-system-bottom-label` | 1600x619 | 168 KB |
| `02-smart-camera-bottom-label` | 1600x1508 | 227 KB |
| `03-smart-audio-bar-label` | 1600x358 | 190 KB |
| `04-meet-logo-backlit` | 1600x1200 | 329 KB |
| `05-compute-system-rear-ports` | 1600x197 | 74 KB |
| `06-rear-ports-closeup` | 1600x394 | 154 KB |
| `07-rear-rj45-and-dc-jack` | 1600x345 | 124 KB |
| `08-meet-lenovo-logo-and-rca` | 1600x1454 | 335 KB |
| `09-ethernet-ports-and-orange-cable` | 1600x1200 | 251 KB |
| `10-mainboard-overview` | 1600x1200 | 479 KB |
| `11-mainboard-dimm-and-ssd` | 1200x1600 | 410 KB |
| `12-mainboard-fan-and-wifi-card` | 1600x1200 | 501 KB |
| `13-fan-and-heatpipe` | 1200x1600 | 377 KB |
| `14-mainboard-heatsinks` | 1600x1200 | 473 KB |
| `15-mainboard-model-own` | 1200x1600 | 387 KB |
| `16-sodimm-transcend-label` | 1600x873 | 214 KB |
| `17-ssd-label-closeup` | 1600x805 | 362 KB |
| `18-mainboard-ssd-label` | 1600x1200 | 499 KB |
| `19-board-detail-mounting` | 1200x1600 | 331 KB |
| `20-chromeos-recovery-usb` | 1600x890 | 243 KB |
| `21-chromeos-recovery-os-verification` | 1600x922 | 283 KB |
| `22-chromeos-recovery-blank-screen` | 1600x1200 | 286 KB |
| `23-meet-dev-mode-preparation` | 1600x795 | 223 KB |
| `24-debian-about-panel` | 1600x1511 | 1083 KB |
| `25-psu-label` | 1600x436 | 186 KB |
| `26-soundbar-shell-bottom` | 1600x611 | 273 KB |
| `27-soundbar-internal-shell` | 1600x294 | 94 KB |
| `28-speaker-driver` | 1600x835 | 271 KB |
| `29-speaker-and-passive-radiator` | 1600x1200 | 498 KB |
| `30-soundbar-mainboard-shields` | 1600x576 | 297 KB |
| `31-soundbar-mainboard-ffc` | 1600x1200 | 577 KB |
| `32-soundbar-board-closeup` | 1600x1200 | 449 KB |
| `33-soundbar-board-connector` | 1600x1200 | 581 KB |
| `34-mic-array-board` | 1600x340 | 148 KB |
| `35-mic-board-detail` | 1600x1200 | 610 KB |
| `36-mic-connector-board` | 1600x1245 | 566 KB |
| `37-mic-board-label` | 1600x878 | 232 KB |
| `38-mic-board-label-2` | 1600x1276 | 336 KB |
| `39-mic-board-label-3` | 1600x703 | 96 KB |
| `40-obs-two-capture-devices` | 1600x1019 | 396 KB |
| `41-obs-meet-camera-loopback` | 1600x1200 | 449 KB |
| `42-obs-plankton-hdmi-capture` | 1600x1200 | 495 KB |

## What does not belong here

Firmware images, vendor PDFs and full resolution dumps stay out of git. They
are large, they are not documentation, and their licensing is unclear. Keep
them next to the machine, not in the repo.
