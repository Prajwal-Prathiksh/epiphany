# AGENTS.md

Guidance for coding agents working in this repository: **epiphany**, a Typst package for
explanatory technical documents. A document written with it explains every idea the way a good
lecture or a 3Blue1Brown video does: a picture of a running example first, then the idea in plain
words, then the same idea in symbols. Every primitive renders twice, as a paged PDF and as HTML for
the web, where figures can come alive.

## What the package is for

Read this before adding or changing a primitive: every primitive exists to serve this way of
explaining, and a primitive that does not is out of scope.

- **Picture, words, symbols, in that order.** One running example recurs in every picture. The
  words explain what the picture shows; the formal statement (definition, lemma, theorem) says the
  same thing in symbols, so a reader can check either against the other.
- **Questions before answers.** A section opens with the question it answers (`question`) and
  closes with its idea in one sentence (`takeaway`).
- **Never make the reader turn back.** An algorithm is written once as data and shown again beside
  each picture with the lines that picture is about highlighted (`step`); a colour named in the
  text is shown inline (`swatch`).
- **Live where it helps.** On the web a figure can run (`live`): the reader drives the example and
  watches the idea happen. In the PDF the same figure is a still picture with a link to the live
  one. Draw the still picture from the same data the live figure starts from.
- **Modern, not dry.** Plain sentences, short paragraphs, generous pictures. The package's job is
  to make that the easy path.

## Commands

Run from the repository root. Needs the Typst CLI at the version in `.typst-version`.

| Command | What it does |
| --- | --- |
| `scripts/check.sh` | Builds the template and the gallery as PDF, PNG pages and HTML, fails on any Typst warning, builds the template from the package as Universe receives it (without what `exclude` leaves out), checks that every `@preview/epiphany:` import names the current version, and compares the output with the references in `tests/ref/` (only on the pinned Typst version). Run before every commit. |
| `scripts/check.sh --update` | Rewrites the references after an intended change to the output. Look at the new PNGs before committing them. |
| `scripts/site.sh` | Builds the gallery website (`site/`): the gallery as standalone HTML with its PDF and live-figure demo. Open `site/index.html`, or serve the folder. |
| `scripts/thumbnail.sh` | Renders `thumbnail.png`, the template preview Typst Universe requires, from the template's first page. |
| `scripts/install.sh` | Links this checkout into the machine's Typst package directory as `@preview/epiphany:<version>`, so other projects can import it before (or instead of) the published version. |

Every script that compiles passes `--package-path .typst-packages`, where `scripts/lib.sh` links
the checkout as `preview/epiphany/<version>`: the template and the gallery import the package
exactly as a user does, `@preview/epiphany:<version>`.

## The two outputs

Every primitive must work in both outputs. Check `web()` (from `src/theme.typ`, inside `context`)
and emit, for HTML, plain elements with `ep-` classes and no colours or layout of their own:
`web/epiphany.css` styles them. Keep the HTML semantic (`<section>`, `<aside>`, `<figure>`), and
give the hooks a script needs as attributes (`data-n` on pseudocode lines, `data-label` on an
algorithm).

- A Typst drawing in HTML needs `html.frame` (the `drawing` helper does it) and absolute sizes:
  a relative width has no container to resolve against.
- Layout functions (`place`, `align`, `grid`, `block` fills) are ignored by HTML export; never
  rely on them for the web.
- The web side is the package's: `web/epiphany.css` (every class, as CSS custom properties a host
  page can override) and `web/live.js` (the `<ep-live>` element and the registry pages use to plug
  in their figures). A standalone document inlines both; a host page imports them instead.
- New HTML features arrive with Typst releases. Read the changelog's HTML section when the pinned
  version moves: it often makes a workaround here unnecessary.

## Versions and releases

This package is published on Typst Universe as `@preview/epiphany`, and documents pin a version
in their import. That makes the published surface a contract:

- **A version never changes once anyone may use it.** Fix forward with a new version.
- **Semantic versioning**: a patch for fixes that change no primitive's signature or meaning, a
  minor version for new primitives, new parameters or a higher minimum Typst, a major version
  (after 1.0) for anything that changes or removes what existing documents use. Before 1.0, a
  breaking change is a minor version, and the changelog says how to migrate.
- **Typst versions.** `compiler` in `typst.toml` is the oldest Typst the package supports;
  `.typst-version` is the version references are made with and CI pins. CI also builds with the
  latest Typst, so a new release's effects show up here first, and a weekly workflow
  (`.github/workflows/typst-release.yml`) opens an issue for each new Typst release with the
  check's result on it. Raising `compiler` is a minor version. To use a feature only some versions
  have, compare `sys.version`.
- **Release steps**: update `CHANGELOG.md` and `version` in `typst.toml` (and the version in every
  `@preview/epiphany:` import in `template/`, `gallery/` and the README), run
  `scripts/check.sh --update`, review, commit, tag `vX.Y.Z`, then submit the package directory
  (without what `exclude` in `typst.toml` leaves out) to `typst/packages` as
  `packages/preview/epiphany/X.Y.Z/`.
- **Universe rules** ([manifest docs](https://github.com/typst/packages/blob/main/docs/manifest.md)):
  the template needs a `thumbnail.png`, outside `template/` (which `typst init` copies); everything not needed to use the package stays out of the
  bundle (`exclude`); the README is the package's page, so it documents every public primitive.

## Scratch directory

Put everything temporary in `scratch/` at the repository root: experiments, one-off documents,
outputs, downloads. It is git-ignored. Never use the operating system's temporary directory.
Create a subfolder per task, and delete it when the task is done. Build outputs of the scripts go
to `out/` and `site/`, also git-ignored.

## Code documentation style

Apply to all Typst, JavaScript and CSS you create, and to existing code you edit once you
understand it.

Doc comments are written for the reader who sees one definition without the rest: in an editor's
hover, in the generated docs, or as an agent reading one file. They say what the signature and the
name cannot.

- **Files:** every file starts with a short comment saying what it is for and who uses it.
- **Public primitives:** every exported definition gets a `///` doc comment (the form Typst's
  documentation tools read). One useful sentence is best; add more only when the contract needs
  it: what each output (PDF, HTML) shows, what a parameter's unit or convention is, what `none`
  means.
- **Parameters:** describe a parameter only when its name and default do not say everything (a
  unit, a range, which side, what happens in HTML).
- **Skip** the comment when the name and a short body already say everything.
- **Say what the code cannot:** contracts, invariants, design reasons, failure behaviour, what
  each output does.
- **Inline comments** (`//`) go only where a local decision would otherwise be easy to misread or
  "fix" wrongly, and explain why, not what the next line does.
- Keep documentation next to the behaviour it governs, and update it when the behaviour changes.

```typst
// Bad: repeats the name
/// Makes a takeaway.
#let takeaway(body) = ...

// Good: what a caller needs and cannot see
/// The section's idea in one sentence, to close it: a tinted box in the PDF, an
/// `<aside class="ep-takeaway">` on the web.
#let takeaway(body) = ...
```

### Committed documentation stands on its own

Rewrite every comment, doc comment, README and changelog entry so that it describes the package as
it is, readable without knowing how it was built. History belongs in commit messages and in the
changelog's version entries, never in code comments.

- No working names or experiment labels ("v2", "the new layout").
- No change narrative in code comments ("now", "previously", "used to", "kept for compatibility").
- No pointers to conversations or reviews ("per the review"): state the reason itself.
- When a reason depends on a past state, make it self-contained: name the alternative and why it
  fails.
