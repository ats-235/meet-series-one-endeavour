#!/bin/bash
# Pont RTSP -> webcam virtuelle
set -euo pipefail
CAM=192.168.16.10
VDEV=/dev/video10

# v4l2loopback est charge par meet-bridge.service ; attendre le noeud.
for _ in $(seq 1 30); do
  [ -c "$VDEV" ] && break
  sleep 1
done
if [ ! -c "$VDEV" ]; then
  echo "$VDEV absent: v4l2loopback non charge (verifier dkms status)" >&2
  exit 1
fi

exec ffmpeg -hide_banner -loglevel warning \
  -rtsp_transport tcp \
  -i "rtsp://${CAM}:554/main-video?width=1280&height=720" \
  -vf format=yuv420p -f v4l2 "$VDEV"
