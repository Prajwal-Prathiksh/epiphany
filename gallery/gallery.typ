// The gallery: one short explainer (binary search) that uses every primitive of the package, built
// as a PDF and as the standalone web page of the package's website (scripts/site.sh). It is also
// the document scripts/check.sh compares with the references in tests/ref/, so a change to any
// primitive shows up there.

#import "@preview/epiphany:0.1.0": *

#let site = "https://prajwal-prathiksh.github.io/epiphany/"

#show: report.with(
  title: [Binary search, explained],
  subtitle: [A gallery of epiphany: every primitive of the package, on one running example],
  authors: ((name: [Prajwal Prathiksh], affiliation: [epiphany]),),
  date: [November 2026],
  abstract: [
    Binary search finds a value in a sorted array by asking one question per step and throwing
    away half of what is left with each answer. This document explains it the way the package is
    meant to be used: a picture of one example first, then the idea in words, then in symbols.
  ],
  lists: ((image, [Figures]), (table, [Tables]), ("algorithm", [Algorithms])),
  url: site,
  web: (pdf: "epiphany-gallery.pdf", styles: ("site.css",), scripts: ("binary-search.js",)),
)

// ---- The running example, and its pictures ----

/// The sorted array every picture shows, and the value the example looks for.
#let values = (2, 5, 8, 12, 16, 23, 38, 56, 72, 91)
#let target = 23

// Text inside the cells stays dark on their light fills in both colour schemes; the markers under
// them are black, which the web stylesheet turns into the page's text colour.
#let ink = luma(40)
#let probe-colour = rgb("#e0a526")
#let found-colour = rgb("#3f9a54")
#let dropped-colour = luma(225)

/// The array with the range still searched (`lo` to `hi`, inclusive) in white, the rest greyed out,
/// the probe `mid` and the `found` cell coloured, and markers under `lo`, `mid` and `hi`.
#let array-picture(lo: 0, hi: 9, mid: none, found: none, markers: true, size: 0.62cm) = {
  let cells = values.enumerate().map(((i, v)) => {
    let inside = i >= lo and i <= hi
    let fill = if i == found { found-colour.lighten(55%) } else if i == mid { probe-colour.lighten(55%) } else if inside { white } else { dropped-colour }
    box(width: size, height: size, fill: fill, stroke: 0.6pt + luma(130),
      align(center + horizon, text(8pt, fill: if inside or i == found { ink } else { luma(150) }, str(v))))
  })
  let mark(i) = {
    let names = ()
    if i == lo { names.push("lo") }
    if i == mid { names.push("mid") }
    if i == hi { names.push("hi") }
    text(6.5pt, fill: black, names.join("\n"))
  }
  grid(
    columns: (size,) * values.len(),
    row-gutter: 3pt,
    ..cells,
    ..if markers { range(values.len()).map(i => align(center, mark(i))) },
  )
}

/// The probes binary search makes on `values` for `t`: each step's range and middle, in order.
#let trace(t) = {
  let (lo, hi) = (0, values.len() - 1)
  let steps = ()
  while lo <= hi {
    let mid = calc.quo(lo + hi, 2)
    steps.push((lo: lo, hi: hi, mid: mid))
    if values.at(mid) == t { break }
    if values.at(mid) < t { lo = mid + 1 } else { hi = mid - 1 }
  }
  steps
}
#let probes = trace(target)

// ---- The algorithm, written once ----

#let search = (
  require[a sorted array $a_0 <= a_1 <= dots <= a_(n-1)$ and a target $t$],
  ensure[an index $i$ with $a_i = t$, or *none*],
  ln(0, [$l <- 0$ and $h <- n - 1$]),
  ln(0, [*while* $l <= h$ *do*]),
  ln(1, [$m <- floor((l + h) \/ 2)$], note: [the middle of what is left]),
  ln(1, [*if* $a_m = t$ *then return* $m$]),
  ln(1, [*else if* $a_m < t$ *then* $l <- m + 1$], note: [drop the left half]),
  ln(1, [*else* $h <- m - 1$], note: [drop the right half]),
  ln(0, [*return* *none*]),
)

= Looking something up <sec:problem>

#question[How many questions does it take to find one value among a thousand, or a million?]

#scene(array-picture(markers: false))[
  Ten numbers, sorted, and one of them is #target. Checking them from the left finds it on the
  sixth try, and a value at the end would take ten. The order is wasted: a reader of a dictionary
  never starts at "a".
]

#scene(side: left, array-picture(lo: 0, hi: 9, mid: 4))[
  Ask about the middle instead. The #swatch(probe-colour) probe holds 16, which is less than
  #target, and because the array is sorted, so is everything to its left. One answer rules out
  half the array.
]

#translate(
  caption: brief([Notation], [The notation of this document, in words and in symbols.]),
  [the sorted array, and its length], $a_0 <= a_1 <= dots <= a_(n-1)$,
  [the value we look for], $t$,
  [the part still worth searching], $a_l, dots, a_h$,
  [the probe in its middle], $m = floor((l + h) \/ 2)$,
) <tab:notation>

#definition(title: [search range])[
  The *search range* is the index interval $[l, h]$ that still may hold $t$; it is *empty* when
  $l > h$.
] <def:range>

#invariant(title: [the target stays in range])[
  If $t$ occurs in $a$, then it occurs in $a_l, dots, a_h$.
] <inv:range>

#takeaway[In a sorted array, one comparison with the middle rules out half of what is left.]

= The algorithm <sec:algorithm>

#question[What, exactly, happens on each step?]

#algorithm(caption: brief([Binary search], [Binary search for $t$ in a sorted array $a$.]), pseudocode(search)) <alg:search>

#story()
#step([Start with everything], code: (label: <alg:search>, lines: search), focus: (1,),
  array-picture(lo: 0, hi: 9))[
  Nothing is ruled out yet, so the range is the whole array: $l = 0$ and $h = 9$.
]
#step([Probe the middle], code: (label: <alg:search>, lines: search), focus: (2, 3), window: 1,
  array-picture(lo: 0, hi: 9, mid: 4))[
  The middle of $[0, 9]$ is $m = 4$, and $a_4 = 16$.
]
#step([Keep the half that can hold it], code: (label: <alg:search>, lines: search), focus: (5,), window: 1,
  array-picture(lo: 5, hi: 9))[
  $16 < #target$, so the target can only be to the right: $l <- 5$. Half the array is gone.
]
#step([Repeat until it is found], code: (label: <alg:search>, lines: search), focus: (3, 4), window: 1,
  array-picture(lo: 5, hi: 6, mid: 5, found: 5))[
  $a_7 = 56$ is too large, so $h <- 6$; then $m = 5$ and $a_5 = #target$. Found, on the
  third probe.
]

#filmstrip(
  ..probes.map(p => (array-picture(lo: p.lo, hi: p.hi, mid: p.mid, found: if values.at(p.mid) == target { p.mid }, size: 0.42cm),
    [range $[#p.lo, #p.hi]$, probe $a_#p.mid = #values.at(p.mid)$])),
  caption: brief([The search for #target], [Every probe of the search for #target: the range shrinks to the one cell that holds it.]),
) <fig:trace>

#live("search", props: (values: values, target: target),
  caption: brief([Binary search, live], [Pick a target and step through the search; the lines of @alg:search that run light up.]),
  array-picture(lo: 0, hi: 9, mid: 4)) <fig:live>

#takeaway[Each pass through the loop either finds $t$ or halves the range; nothing else happens.]

= Why it works, and how fast <sec:proof>

#question[Why can the search never skip over the target, and how many probes can it need?]

#lemma(title: [the invariant holds])[
  Each pass of @alg:search keeps @inv:range.
] <lem:keeps>

#proof[
  A pass that does not return moves $l$ past $m$ only when $a_m < t$, and then every $a_i$ with
  $i <= m$ is at most $a_m < t$ because $a$ is sorted; the case $a_m > t$ is the mirror image.
]

#theorem(title: [binary search is correct and fast])[
  @alg:search returns an index of $t$ if $t$ occurs in $a$, and *none* otherwise, after at most
  $floor(log_2 n) + 1$ probes.
] <thm:main>

#proof[
  By @lem:keeps the target is never dropped, so the search returns *none* only once the range is
  empty. Each pass leaves at most half of the range, so after $k$ passes at most $n \/ 2^k$
  indices remain, which is less than one once $k > log_2 n$.
]

#proposition(title: [the example])[
  For the array of @fig:trace, every target takes at most $floor(log_2 10) + 1 = 4$ probes; #target
  takes #probes.len().
] <prop:example>

#filmstrip(arrows: false,
  (array-picture(lo: 0, hi: 9, mid: 5, markers: false, size: 0.42cm), [scanning: 6 probes]),
  (array-picture(lo: 5, hi: 6, mid: 5, markers: false, size: 0.42cm), [binary search: #probes.len() probes]),
  caption: brief([Scan against search], [Scanning from the left against binary search, for the same target.]),
) <fig:compare>

#note[A thousand sorted values need at most 10 probes, and a million at most 20: doubling the
array costs one more question.]

#takeaway[Halving the range on every probe makes the cost the logarithm of the length.]

= Variants <sec:variants>

#question[What if the target is missing, or appears more than once?]

#cards(columns: 3,
  ([Exact match], [Return any index of $t$, or *none*: @alg:search as written.]),
  ([Lower bound], [The first index with $a_i >= t$: where $t$ would be inserted.]),
  ([Upper bound], [The first index with $a_i > t$; with the lower bound, it counts the copies of $t$.]),
)

#pitfall[Moving $l <- m$ instead of $m + 1$ looks harmless, but when $h = l + 1$ the middle is $l$
again and the loop never ends.]

#takeaway[The variants differ only in which half keeps the probe.]

#show: appendix

= Implementation notes <sec:implementation>

#implementation[With fixed-width integers, $l + h$ can overflow before the halving;
$m <- l + floor((h - l) \/ 2)$ gives the same middle without it.]

#callout([Further reading], "result")[Binary search and its variants, with their history and
exact costs, are in §6.2.1 of @knuth1998.]

#heading(numbering: none)[Colophon] <sec:colophon>

This document is written in Typst, the programmable markup language for typesetting that Laurenz
Mädje and Martin Haug began at TU Berlin @maedje2022 @haug2022. Typst builds both of its versions
from the same source: the PDF, and the web page through its HTML export, where the live figure is a
script plugged into the page. Every picture is drawn with Typst's own shapes, from the data the live
figure starts from. The primitives come from epiphany, a Typst package under the MIT No Attribution license.

#bibliography("references.bib", title: [References], style: "ieee")
