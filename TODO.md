# TODO

Work planned for the repository, in order. Remove an item once it is done.

## The gallery website

The gallery (`gallery/`) builds into a website with `scripts/site.sh`, but is not published yet.
Until it is, the links to it are dead: "See the gallery" in the README, `homepage` in
`typst.toml`, and the gallery PDF's links under its live figure (`site` in `gallery/gallery.typ`).

1. Review the gallery's content and look (`scripts/site.sh`, then serve `site/`).
2. Set Pages to "GitHub Actions" in the repository's settings, and run the Pages workflow from
   the Actions tab once.
3. Add `push: branches: [main]` back to the triggers in `.github/workflows/pages.yml`, so every
   push publishes the site.

## Typst Universe

Publish 0.1.0 as `@preview/epiphany` once the gallery website is live (its links are in the README
and `typst.toml`, which reviewers follow).

1. Fork `typst/packages`, add `packages/preview/epiphany/0.1.0/` with the package as
   `scripts/check.sh` bundles it (`out/bundle/`) plus `template/thumbnail.png`, build the template
   from it, and open the pull request.
2. Answer the automated checks and the review on that pull request, mirroring every change here.
3. Once merged, tag the matching commit `v0.1.0` and make a GitHub Release from the changelog.
