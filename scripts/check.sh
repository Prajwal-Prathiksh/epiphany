#!/usr/bin/env bash
# Builds every document of the repository (the template and the gallery) as PDF, PNG pages and
# HTML into out/, fails on any Typst warning, checks that every `@preview/epiphany:` import names
# the version in typst.toml, and checks the JavaScript's syntax. On the Typst version in
# .typst-version it then compares the PNG pages and the HTML with the references in tests/ref/,
# byte for byte; other versions only build, since a new Typst may move a pixel without anything
# being wrong.
#   scripts/check.sh            check
#   scripts/check.sh --update   rewrite tests/ref/ from this build (look at the PNGs before committing)
source "$(dirname "$0")/lib.sh"

UPDATE=false
[[ "${1:-}" == "--update" ]] && UPDATE=true

# Documents to build, as name=path; the name is their folder under out/ and tests/ref/.
DOCS=(template=template/main.typ gallery=gallery/gallery.typ)
# A fixed creation date, so `datetime.today()` (the template's date) is the same on every run.
STAMP=1795000000
# Low enough to keep the references small, high enough that a moved line shows.
PPI=60

failed=0
fail() { echo "FAIL: $*" >&2; failed=1; }

# Runs a Typst build and fails on any warning except the notice that HTML export is experimental,
# which every HTML build prints.
build() {
  local log
  log="$(ep_typst compile --root . --creation-timestamp "$STAMP" "$@" 2>&1)" || { echo "$log" >&2; fail "typst compile $*"; return; }
  log="$(sed '/html export is under active development/,/^$/d' <<<"$log")"
  if grep -q 'warning:' <<<"$log"; then echo "$log" >&2; fail "warnings in typst compile $*"; fi
}

rm -rf out
for doc in "${DOCS[@]}"; do
  name="${doc%%=*}" src="${doc#*=}"
  mkdir -p "out/$name"
  build "$src" "out/$name/$name.pdf"
  build --ppi "$PPI" "$src" "out/$name/page-{0p}.png"
  build --features html --format html "$src" "out/$name/$name.html"
done

# The package as Universe receives it: the repository without what `exclude` in typst.toml leaves
# out. The template must build from that bundle alone, so nothing it needs is excluded.
rm -rf out/bundle
python3 - "$VERSION" <<'PY'
import fnmatch, pathlib, shutil, sys, tomllib
excluded = tomllib.loads(pathlib.Path("typst.toml").read_text())["package"].get("exclude", [])
target = pathlib.Path("out/bundle/preview/epiphany") / sys.argv[1]
skip = {".git", ".typst-packages", "out", "site", "scratch"}
for path in pathlib.Path(".").rglob("*"):
    parts = path.parts
    if not path.is_file() or parts[0] in skip:
        continue
    if any(fnmatch.fnmatch(str(path), pattern) or fnmatch.fnmatch(parts[0], pattern) for pattern in excluded):
        continue
    (target / path).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(path, target / path)
PY
typst compile --package-path out/bundle --ignore-system-fonts --creation-timestamp "$STAMP" \
  template/main.typ out/bundle-template.pdf 2>&1 || fail "the template does not build from the bundle"
echo "bundle: $(cd out/bundle/preview/epiphany/$VERSION && find . -type f | sort | tr '\n' ' ')"

# Every import of the package names the version being built.
while IFS= read -r hit; do
  [[ "$hit" == *"@preview/epiphany:$VERSION"* ]] || fail "import of another version: $hit"
done < <(grep -rn '@preview/epiphany:[0-9]' --include='*.typ' --include='*.md' . --exclude-dir=.typst-packages --exclude-dir=out --exclude-dir=site --exclude-dir=scratch | grep -v '^./CHANGELOG.md')

if command -v node >/dev/null; then
  for js in web/live.js gallery/binary-search.js; do node --check "$js" || fail "syntax of $js"; done
fi

if [[ "$(typst_version)" != "$PINNED" ]]; then
  echo "Typst $(typst_version), not the pinned $PINNED: built without comparing to tests/ref/."
elif $UPDATE; then
  rm -rf tests/ref
  for doc in "${DOCS[@]}"; do
    name="${doc%%=*}"
    mkdir -p "tests/ref/$name"
    cp out/"$name"/page-*.png "out/$name/$name.html" "tests/ref/$name/"
  done
  echo "tests/ref/ rewritten; look at the changed pages before committing them."
else
  for doc in "${DOCS[@]}"; do
    name="${doc%%=*}"
    [[ -d "tests/ref/$name" ]] || { fail "no references for $name (scripts/check.sh --update)"; continue; }
    for ref in "tests/ref/$name"/*; do
      [[ -f "out/$name/$(basename "$ref")" ]] || fail "$name: $(basename "$ref") is no longer produced"
    done
    for got in out/"$name"/page-*.png "out/$name/$name.html"; do
      ref="tests/ref/$name/$(basename "$got")"
      if [[ ! -f "$ref" ]]; then fail "$name: $(basename "$got") has no reference"
      elif ! cmp -s "$got" "$ref"; then fail "$name: $(basename "$got") differs from $ref"; fi
    done
  done
fi

if (( failed )); then echo "check failed" >&2; exit 1; fi
echo "check passed (Typst $(typst_version), epiphany $VERSION)"
