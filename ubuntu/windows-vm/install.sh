#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

[[ $(id -un) == gianpaj ]] || { echo "Run as gianpaj on the Ubuntu host." >&2; exit 1; }
bin=$HOME/.local/bin
mkdir -p "$bin" "$HOME/.local/libexec"
install -m 600 windows-vm-guard "$HOME/.local/libexec/"
install -m 700 windows-gpu windows-test windows-pause "$bin/"
ln -sfnT windows-pause "$bin/windows-resume"
sudo install -o root -g root -m 755 windows-games-map /usr/local/sbin/
sudo install -o root -g root -m 644 system/90-winvm-*.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
