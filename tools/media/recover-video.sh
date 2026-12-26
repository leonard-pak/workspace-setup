#!/usr/bin/env bash
# recover-video.sh INPUT_FILE OUTPUT_DIR [NEW_NAME]

set -euo pipefail

if (( $# < 2 || $# > 3 )); then
    printf 'Usage: %s INPUT_FILE OUTPUT_DIR [NEW_NAME]\n' "${0##*/}" >&2
    exit 2
fi

input=$1
output_dir=$2
filename=${input##*/}
name=${3:-${filename%.*}}

if [[ ! -f $input ]]; then
    printf 'File not found: %s\n' "$input" >&2
    exit 1
fi

mkdir -p -- "$output_dir"
output="$output_dir/$name.mp4"
if [[ $input -ef $output ]]; then
    printf 'Choose an output different from the input.\n' >&2
    exit 1
fi

ffmpeg -hide_banner -fflags +discardcorrupt+genpts -err_detect ignore_err \
    -i "$(realpath -- "$input")" -map '0:v?' -map '0:a?' \
    -c:v libx264 -preset medium -crf 16 -c:a aac -b:a 192k \
    -movflags +faststart -y "$(realpath -m -- "$output")"
printf 'Saved %s\n' "$output"
