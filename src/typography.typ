// Fonts, amsart type scales, and TeX-to-Typst baseline helpers.
// Matches acmart-tagged.cls (v2.12 LuaLaTeX) and amsart size definitions.

/// Convert a number in TeX points (`1pt = 1/72.27 in`) into Typst points (`1pt = 1/72 in`).
/// Ensures exact physical equivalence with `acmart.cls` / `amsart.cls` dimensions.
#let tex-pt(n) = n * 1pt * (72 / 72.27)

#let main-font = "Linux Libertine O"
#let sf-font = "Linux Biolinum O"
#let tt-font = "Inconsolata"
#let math-font = "Libertinus Math"
#let math-tt-font = "Latin Modern Mono"

// Legacy camelCase aliases retained for compatibility
#let mainFont = main-font
#let sfFont = sf-font
#let ttFont = tt-font
#let mathFont = math-font
#let mathTtFont = math-tt-font

// Exact (size, baselineskip) pairs from amsart.cls 10pt and 9pt options.
#let sizes-10pt = (
  tiny: (5pt, 6pt),
  scriptsize: (7pt, 8pt),
  footnotesize: (8pt, 10pt),
  small: (9pt, 11pt),
  normalsize: (10pt, 12pt),
  large: (10.95pt, 13pt),
  Large: (12pt, 14pt),
  LARGE: (14.4pt, 17pt),
  huge: (17.28pt, 20pt),
  Huge: (20.74pt, 25pt),
)

#let sizes-9pt = (
  tiny: (5pt, 6pt),
  scriptsize: (6pt, 7pt),
  footnotesize: (7pt, 8.5pt),
  small: (8pt, 9.5pt),
  normalsize: (9pt, 11pt),
  large: (10pt, 12pt),
  Large: (11pt, 13pt),
  LARGE: (12pt, 14pt),
  huge: (14.4pt, 17pt),
  Huge: (17.28pt, 20pt),
)

#let size-scale-for(base-size) = {
  if base-size == 10pt {
    sizes-10pt
  } else if base-size == 9pt {
    sizes-9pt
  } else {
    panic("Unsupported base font size: " + repr(base-size))
  }
}

/// Convert TeX (size, baselineskip) into Typst `set text` / `set par` parameters.
/// TeX places the strut box at +0.7em above and -0.3em below the baseline
/// (total line-box height = 1.0em), so `leading = baselineskip - size` produces
/// exact baseline-to-baseline spacing without per-case magic decimals.
#let strut-height-ratio = 0.7
#let strut-depth-ratio = 0.3
#let baseline-metrics(sz, bs) = (
  size: sz,
  baselineskip: bs,
  top-edge: strut-height-ratio * 1em,
  bottom-edge: -strut-depth-ratio * 1em,
  leading: bs - sz,
)

/// Inline text style helper from an amsart named size (`tiny` .. `Huge`).
/// Use inside paragraphs without inserting paragraph breaks.
#let sized-text(scale, name, body, ..text-args) = {
  let (sz, _) = scale.at(name)
  text(size: sz, ..text-args, body)
}

// Line-breaking costs. TeX scores a line as `(\linepenalty + badness)^2 + \hyphenpenalty^2`
// (amsart/acmart: `\linepenalty` = 10, `\hyphenpenalty` = 50), Typst as
// `(1 + badness + hyph-cost)^2` with a default `hyph-cost` of 135
// (typst-layout `inline/linebreak.rs`, `DEFAULT_HYPH_COST`). Choosing `hyph-cost` so that a
// hyphen adds the same demerits as in TeX at zero badness, `(1 + h)^2 - 1 = 50^2`,
// gives `h = sqrt(1 + 50^2) - 1`, i.e. ~36% of Typst's default.
#let tex-hyphenpenalty = 50
#let typst-default-hyph-cost = 135
#let acm-text-costs = (
  hyphenation: (calc.sqrt(1 + calc.pow(tex-hyphenpenalty, 2)) - 1)
    / typst-default-hyph-cost
    * 100%,
)

// Justification limits matching TeX fontdimen (min 2/3, max 3/2) + microtype default
// expansion (`acmart-tagged.cls` L286: `stretch=20, shrink=20` = ±20/1000 em = ±0.02em)
#let acm-justification-limits = (
  spacing: (min: 66.7%, max: 150%),
  tracking: (min: -0.02em, max: 0.02em),
)

/// Block-level helper applying an amsart named size (`tiny` .. `Huge`) with exact TeX baselineskip.
#let with-size(scale, name, body, ..text-args) = {
  let (sz, bs) = scale.at(name)
  let m = baseline-metrics(sz, bs)
  set text(
    size: m.size,
    top-edge: m.top-edge,
    bottom-edge: m.bottom-edge,
    ..text-args,
  )
  set par(
    leading: m.leading,
    spacing: m.leading,
    justification-limits: acm-justification-limits,
  )
  body
}

/// `\bigskip`, `\medskip`, `\smallskip` amounts (amsart.cls L182-184):
/// `\bigskipamount = .7\baselineskip plus .7\baselineskip`, halved for med, halved again
/// for small (natural widths; Typst cannot stretch them).
/// acmsmall (12pt `\baselineskip`): big = 8.4pt, med = 4.2pt, small = 2.1pt.
#let skips-for(baselineskip) = {
  let big = 0.7 * baselineskip
  (big: big, med: big / 2, small: big / 4)
}

/// In TeX, `\par\vskip X` adds `X` on top of `\baselineskip`, whereas Typst's
/// `block(above: A)` replaces `par.spacing` (= leading). Adding `leading`
/// reproduces exact TeX baseline-to-baseline transitions between blocks.
#let tex-vspace(leading, skip) = leading + skip

/// The active format's skips; set by `acmart()`. Defaults to the 10pt formats.
#let acm-skips = state("acm-skips", skips-for(tex-pt(12)))

// Skip amounts for the 10pt formats (kept for compatibility) and format-aware helpers.
#let bigskipamount = skips-for(tex-pt(12)).big
#let medskipamount = skips-for(tex-pt(12)).med
#let smallskipamount = skips-for(tex-pt(12)).small

#let smallskip = context v(acm-skips.get().small)
#let mediumskip = context v(acm-skips.get().med)
#let bigskip = context v(acm-skips.get().big)

#let sf(body) = text(font: sf-font, body)

// --- Footnote insert geometry (LaTeX kernel + amsart + acmart) ---------------------------

/// `\skip\footins` (amsart.cls L237: `7pt plus11pt`). Typst cannot stretch it, so the
/// natural width is used; LaTeX's `\flushbottom` may add up to 11pt on a given page.
#let skip-footins = tex-pt(7)

/// `\footnotesep` (amsart.cls L236: `\settoheight{\footnotesep}{\footnotesize M$^1$}`): the
/// distance from the top of a footnote to its first baseline. Measured the same way;
/// needs `context`.
#let measure-footnotesep(foot-size) = {
  measure({
    // ink bounds, also inside math (the template's math rule uses "cap-height")
    show math.equation: set text(top-edge: "bounds", bottom-edge: "baseline")
    text(size: foot-size, top-edge: "bounds", bottom-edge: "baseline", $M^1$)
  }).height
}

/// `\footnoterule` (acmart-tagged.cls L720: `\kern-3\p@ \hrule \@width 4pc \kern 2.6\p@`) and
/// `\copyrightpermissionfootnoterule` (L713, full column width): a 0.4pt rule drawn 3pt
/// above the footnote's top that takes up no vertical space.
#let footnote-rule-kern = tex-pt(3)
#let footnote-rule-thickness = tex-pt(0.4)
// No vertical alignment: `place` then stays at the current position in the flow.
#let footnote-rule(width) = place(
  left,
  dy: -footnote-rule-kern + footnote-rule-thickness / 2,
  line(length: width, stroke: footnote-rule-thickness + black),
)

/// Wrap one footnote's text in TeX's struts: `\rule\z@\footnotesep` puts the first baseline
/// `\footnotesep` below its top, `\@finalstrut\strutbox` gives the last line a depth of
/// `.3\baselineskip`. Typst lines carry `strut-height-ratio`/`strut-depth-ratio` of the font
/// size (`baseline-metrics`), so only the differences are added. Needs `context`.
#let footnote-struts(foot-size, foot-bs, body) = {
  v(measure-footnotesep(foot-size) - strut-height-ratio * foot-size)
  body
  v(strut-depth-ratio * (foot-bs - foot-size))
}
