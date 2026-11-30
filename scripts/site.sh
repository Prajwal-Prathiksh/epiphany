#!/usr/bin/env bash
# Builds the package's website into site/: the gallery as a standalone web page (index.html), its
# PDF, and its live figure's script. The Pages workflow publishes the folder as it is.
#   scripts/site.sh
source "$(dirname "$0")/lib.sh"

rm -rf site
mkdir -p site
ep_typst compile --root . gallery/gallery.typ site/epiphany-gallery.pdf
# HTML export warns that it is experimental on every build; any other warning is shown.
ep_typst compile --root . --features html --format html gallery/gallery.typ site/index.html 2>&1 \
  | sed '/html export is under active development/,/^$/d' >&2
cp gallery/binary-search.js site/
echo "site/: $(ls site | tr '\n' ' ')"
