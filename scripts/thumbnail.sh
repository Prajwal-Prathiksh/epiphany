#!/usr/bin/env bash
# Renders template/thumbnail.png, the template preview Typst Universe shows, from the first page of
# the template. Universe wants at least 1080 pixels on the longer side and at most 3 MB; 144 ppi
# makes an A4 page 1191 by 1684.
#   scripts/thumbnail.sh
source "$(dirname "$0")/lib.sh"

mkdir -p out
ep_typst compile --root . --creation-timestamp 1795000000 --ppi 144 --pages 1 template/main.typ template/thumbnail.png
if command -v oxipng >/dev/null; then oxipng -q -o 4 --strip safe template/thumbnail.png; fi
echo "template/thumbnail.png: $(du -h template/thumbnail.png | cut -f1)"
