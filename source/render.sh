#!/bin/zsh
set -eu
set -o pipefail
cd "$(dirname "$0")/.."
source source/env.sh
node source/render.cjs | ffmpeg -y -v error -f image2pipe -vcodec mjpeg -framerate 30 -i - -an -pix_fmt yuv420p -c:v libx264 -preset fast -crf 14 -movflags +faststart Lake.mp4
