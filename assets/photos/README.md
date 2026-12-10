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

## What does not belong here

Firmware images, vendor PDFs and full resolution dumps stay out of git. They
are large, they are not documentation, and their licensing is unclear. Keep
them next to the machine, not in the repo.
