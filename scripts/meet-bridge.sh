#!/bin/bash
# Cree le bridge des peripheriques Meet sur 192.168.16.0/24
set -euo pipefail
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

# Webcam virtuelle. video_nr est fixe : le pont HDMI (Plankton) prend
# video0 et video1 des qu'une source est branchee, donc la numerotation
# n'est pas stable d'un demarrage a l'autre.
# Pas de "|| true" ici : un module absent doit faire echouer le service,
# sinon la camera disparait en silence apres une mise a jour de noyau.
modprobe v4l2loopback exclusive_caps=1 card_label="Meet Camera" video_nr=10
