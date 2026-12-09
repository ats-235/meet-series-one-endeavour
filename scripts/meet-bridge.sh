#!/bin/bash
# Cree le bridge des peripheriques Meet sur 192.168.16.0/24
set -e
for i in eno1 enp5s0f1 enp5s0f2 enp5s0f3; do
  nmcli device set "$i" managed no 2>/dev/null || true
done
ip link show br0 >/dev/null 2>&1 || ip link add name br0 type bridge
for i in eno1 enp5s0f1 enp5s0f2 enp5s0f3; do
  ip link set "$i" master br0 2>/dev/null || true
  ip link set "$i" up
done
ip addr replace 192.168.16.1/24 dev br0
ip link set br0 up
modprobe v4l2loopback exclusive_caps=1 card_label="Meet Camera" 2>/dev/null || true
