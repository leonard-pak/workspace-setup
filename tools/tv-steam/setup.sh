#!/usr/bin/env bash
set -euo pipefail

dir=$(dirname "$(realpath "$0")")
autostart="$HOME/.config/autostart"
mkdir -p "$autostart"

launcher=/usr/local/bin/tv-steam.sh
if [[ ! -L $launcher || ! $launcher -ef $dir/tv-steam.sh ]]; then
    sudo ln -sT "$dir/tv-steam.sh" "$launcher"
fi

entry="$autostart/tv-steam.desktop"
if [[ ! -L $entry || ! $entry -ef $dir/tv-steam.desktop ]]; then
    ln -sT "$dir/tv-steam.desktop" "$entry"
fi
