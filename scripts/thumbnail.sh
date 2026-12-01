#!/usr/bin/env bash
# Renders thumbnail.png, the template preview Typst Universe shows, from the first page of the
# template. It sits at the root, not in template/, because typst init copies template/ into every
# new project. Universe wants at least 1080 pixels on the longer side and at most 3 MB; 144 ppi
# makes an A4 page 1191 by 1684.
#   scripts/thumbnail.sh
source "$(dirname "$0")/lib.sh"

mkdir -p out
ep_typst compile --root . --creation-timestamp 1795000000 --ppi 144 --pages 1 template/main.typ thumbnail.png
if command -v oxipng >/dev/null; then oxipng -q -o 4 --strip safe thumbnail.png; fi
echo "thumbnail.png: $(du -h thumbnail.png | cut -f1)"
