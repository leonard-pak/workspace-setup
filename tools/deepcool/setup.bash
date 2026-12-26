#!/usr/bin/env bash
set -euo pipefail

dir=$(dirname "$(realpath "$0")")
url=https://github.com/Nortank12/deepcool-digital-linux/releases/latest/download
binary=$(mktemp)
trap 'rm -f -- "$binary"' EXIT

curl -fsSL "$url/deepcool-digital-linux" -o "$binary"
test -s "$binary"
sudo install -m755 "$binary" /usr/sbin/deepcool-digital-linux
sudo install -m644 "$dir/deepcool-digital.service" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable deepcool-digital.service
sudo systemctl restart deepcool-digital.service
