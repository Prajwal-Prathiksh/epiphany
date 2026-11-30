# Shared setup for the scripts: run from the repository root, link this checkout as
# @preview/epiphany:<version> under .typst-packages/, and compile with that package path, so the
# template and the gallery import the package exactly as a user's document does. Sourced, not run.

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

ROOT="$PWD"
VERSION="$(sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)"
PINNED="$(cat .typst-version)"

mkdir -p .typst-packages/preview/epiphany
ln -sfn "$ROOT" ".typst-packages/preview/epiphany/$VERSION"

# Typst with the local package path and no system fonts, so every machine sets the same type: the
# fonts embedded in Typst, plus any in fonts/ of the document's folder.
#   ep_typst compile <input> <output> [more arguments]
ep_typst() {
  local cmd="$1"; shift
  typst "$cmd" --package-path "$ROOT/.typst-packages" --ignore-system-fonts "$@"
}

# The installed Typst's version number (e.g. 0.15.1).
typst_version() { typst --version | awk '{print $2}'; }
