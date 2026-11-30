#!/usr/bin/env bash
# Builds the package's website into site/: the gallery as a standalone web page (index.html) inside
# the site's bar, introduction and footer (gallery/site/*.html, styled by gallery/site/site.css),
# its PDF, its live figure's script, and the site's fonts and icon. The Pages workflow publishes the
# folder as it is.
#   scripts/site.sh
source "$(dirname "$0")/lib.sh"

rm -rf site
mkdir -p site
ep_typst compile --root . gallery/gallery.typ site/epiphany-gallery.pdf
# HTML export warns that it is experimental on every build; any other warning is shown.
ep_typst compile --root . --features html --format html gallery/gallery.typ site/gallery.html 2>&1 \
  | sed '/html export is under active development/,/^$/d' >&2

# The page Typst exports, with the site's head entries, bar and introduction, and footer added.
python3 - <<'PY'
import pathlib
site, parts = pathlib.Path("site"), pathlib.Path("gallery/site")
page = (site / "gallery.html").read_text()
for marker, part, before in (("</head>", "head.html", True), ("<body>", "header.html", False), ("</body>", "footer.html", True)):
    if page.count(marker) != 1:
        raise SystemExit(f"site.sh: expected one {marker} in the exported page")
    html = (parts / part).read_text()
    page = page.replace(marker, html + marker if before else marker + html)
(site / "index.html").write_text(page)
(site / "gallery.html").unlink()
PY
cp gallery/binary-search.js gallery/site/site.css gallery/site/favicon.svg site/
cp -r gallery/site/fonts site/
echo "site/: $(ls site | tr '\n' ' ')"
