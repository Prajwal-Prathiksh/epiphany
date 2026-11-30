#!/usr/bin/env bash
# Links this checkout into the machine's Typst package directory as @preview/epiphany:<version>,
# so documents in other projects that import that version use this checkout (and its unreleased
# changes) without a download. Typst looks in the local package directory before downloading, so
# remove the link (scripts/install.sh --remove) to go back to the published package.
#   scripts/install.sh [--remove]
source "$(dirname "$0")/lib.sh"

case "$(uname -s)" in
  Darwin) DATA="$HOME/Library/Application Support" ;;
  MINGW*|MSYS*|CYGWIN*) DATA="${APPDATA:?}" ;;
  *) DATA="${XDG_DATA_HOME:-$HOME/.local/share}" ;;
esac
TARGET="$DATA/typst/packages/preview/epiphany/$VERSION"

if [[ "${1:-}" == "--remove" ]]; then
  [[ -L "$TARGET" ]] && rm "$TARGET" && echo "removed $TARGET"
  exit 0
fi
if [[ -e "$TARGET" && ! -L "$TARGET" ]]; then
  echo "$TARGET exists and is not a link (a downloaded package?); remove it first." >&2
  exit 1
fi
mkdir -p "$(dirname "$TARGET")"
ln -sfn "$ROOT" "$TARGET"
echo "@preview/epiphany:$VERSION -> $ROOT"
