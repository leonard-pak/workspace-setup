#!/usr/bin/env bash
set -euo pipefail

tv_name="Mi TV"

# Give the display driver time to expose the connected monitors.
sleep 5
for edid in /sys/class/drm/card*-*/edid; do
    [[ -r $edid ]] || continue
    # Some displays provide usable names despite EDID validation errors.
    details=$(edid-decode "$edid" 2>/dev/null || true)
    if [[ $details == *"$tv_name"* ]]; then
        exec steam -tenfoot
    fi
done
