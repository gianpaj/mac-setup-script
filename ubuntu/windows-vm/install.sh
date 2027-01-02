#!/bin/bash
set -euo pipefail
cd -P "$(dirname "$0")"

[[ $(id -un) == gianpaj ]] || { echo "Run as gianpaj on the Ubuntu host." >&2; exit 1; }
if (( $# > 1 )) || [[ $# == 1 && $1 != --links-only ]]; then
    echo "Usage: $0 [--links-only]" >&2
    exit 2
fi
bin=$HOME/.local/bin
mkdir -p "$bin" "$HOME/.local/libexec"
ln -sfnT "$PWD/windows-vm-guard" "$HOME/.local/libexec/windows-vm-guard"
for cmd in windows-gpu windows-test windows-pause; do
    ln -sfnT "$PWD/$cmd" "$bin/$cmd"
done
ln -sfnT windows-gpu "$bin/ubuntu-gpu"
ln -sfnT windows-pause "$bin/windows-resume"
[[ ${1:-} == --links-only ]] && exit 0

sudo install -o root -g root -m 755 windows-games-map /usr/local/sbin/
sudo install -o root -g root -m 644 system/90-winvm-*.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
