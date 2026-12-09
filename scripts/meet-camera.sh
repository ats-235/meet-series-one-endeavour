#!/bin/bash
# Pont RTSP -> webcam virtuelle
CAM=192.168.16.144
exec ffmpeg -hide_banner -loglevel warning \
  -rtsp_transport tcp \
  -i "rtsp://${CAM}:554/main-video?width=1280&height=720" \
  -vf format=yuv420p -f v4l2 /dev/video0
