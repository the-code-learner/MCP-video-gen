#!/bin/sh
set -eu
cd "$(dirname "$0")"
ffmpeg -v error -y -f lavfi -i "testsrc2=size=640x360:rate=24:duration=5" -f lavfi -i "sine=frequency=440:duration=5" -c:v libx264 -pix_fmt yuv420p -c:a aac -movflags +faststart reference.mp4
