// Typst implementation of the ACM Master Article Template (acmart v2.12).

#import "src/data/colors.typ": *
#import "src/data/journals.typ": journals, lookup-journal
#import "src/typography.typ": (
  acm-justification-limits, acm-text-costs, baseline-metrics, bigskipamount,
  footnote-rule, footnote-struts, main-font, mainFont, math-font, math-tt-font,
  mathFont, mathTtFont, medskipamount, sf, sf-font, sfFont, size-scale-for,
  skip-footins, skips-for, smallskipamount, strut-depth-ratio,
  strut-height-ratio, tex-pt, tex-vspace, tt-font, ttFont, with-size,
)
#import "src/state.typ": (
  acm-after-heading, acm-config-state, acm-p1-anchor, acm-skips,
)
#import "src/data/formats.typ": formats, get-format
#import "src/data/copyright.typ": (
  copyright-modes, display-month, format-doi, render-copyright-block,
)
#import "src/theorems.typ": (
  acm-theorem-counter, apply-theorems, conjecture, corollary, definition,
  example, lemma, proof, proposition, theorem,
)
#import "src/authors.typ": join-andify, normalize-authors
#import "src/helpers.typ": (
  acks, anon, appendix, bigskip, grantnum, grantsponsor, mediumskip,
  noindentparagraph, parIndent, parIndentAmount, paragraph, received, shortcite,
  smallskip, subsubsection,
)
#import "src/config.typ": resolve-config
#import "src/links.typ": apply-links
#import "src/page.typ": apply-page
#import "src/footnotes.typ": apply-footnotes, build-p1-bottom-block
#import "src/headings.typ": apply-headings
#import "src/floats.typ": apply-floats
#import "src/topmatter.typ": render-topmatter

/// Main ACM article show-rule entry point.
#let acmart(
  // Supported formats: acmsmall (verified), acmlarge, acmtog, sigconf, manuscript (Phase 3)
  format: "acmsmall",

  // Title, subtitle, authors, abstract, CCS, keywords, teaser
  title: "Title",
  subtitle: none,
  short-title: none,
  title-note: none,
  subtitle-note: none,
  authors: (),
  short-authors: none,
  teaser: none,
  abstract: none,
  ccs: none,
  keywords: none,
  thanks: none,
  received-dates: none,

  // Journal / Conference venue metadata
  acm-journal: none,
  acm-volume: 1,
  acm-number: 1,
  acm-article: none,
  acm-month: 5,
  acm-year: 2023,
  acm-doi: none,
  acm-isbn: none,
  acm-conference: none,
  acm-booktitle: none,
  acm-editors: (),
  acm-submission-id: none,
  start-page: 1,
  badges-left: (),
  badges-right: (),

  // Copyright & license
  copyright: "acmlicensed",
  copyright-year: auto,
  cc-type: "by",
  cc-version: "4.0",

  // Class & topmatter options matching acmart.cls
  screen: false,
  anonymous: false,
  review: false,
  nonacm: false,
  authorversion: false,
  authordraft: false,
  timestamp: false,
  print-ccs: true,
  print-acmref: auto,
  print-folios: auto,
  authors-per-row: 0,
  citestyle: "acmnumeric",

  body,
) = {
  let cfg = resolve-config(
    format: format,
    title: title,
    subtitle: subtitle,
    short-title: short-title,
    title-note: title-note,
    subtitle-note: subtitle-note,
    authors: authors,
    short-authors: short-authors,
    teaser: teaser,
    abstract: abstract,
    ccs: ccs,
    keywords: keywords,
    thanks: thanks,
    received-dates: received-dates,
    acm-journal: acm-journal,
    acm-volume: acm-volume,
    acm-number: acm-number,
    acm-article: acm-article,
    acm-month: acm-month,
    acm-year: acm-year,
    acm-doi: acm-doi,
    acm-isbn: acm-isbn,
    acm-conference: acm-conference,
    acm-booktitle: acm-booktitle,
    acm-editors: acm-editors,
    acm-submission-id: acm-submission-id,
    start-page: start-page,
    badges-left: badges-left,
    badges-right: badges-right,
    copyright: copyright,
    copyright-year: copyright-year,
    cc-type: cc-type,
    cc-version: cc-version,
    screen: screen,
    anonymous: anonymous,
    review: review,
    nonacm: nonacm,
    authorversion: authorversion,
    authordraft: authordraft,
    timestamp: timestamp,
    print-ccs: print-ccs,
    print-acmref: print-acmref,
    print-folios: print-folios,
    authors-per-row: authors-per-row,
    citestyle: citestyle,
  )
  let fmt = cfg.fmt
  let foot-m = baseline-metrics(..fmt.scale.footnotesize)
  let norm-m = baseline-metrics(fmt.norm-size, fmt.norm-bs)

  // Save runtime configuration for helpers (acks, anon, paragraph, subsubsection, received)
  acm-skips.update(fmt.skips)
  acm-config-state.update((
    anonymous: cfg.anonymous,
    parindent: fmt.parindent,
    norm-bs: fmt.norm-bs,
    norm-size: fmt.norm-size,
    subsubsec-font: fmt.subsubsec-font,
    scale: fmt.scale,
    caption-size: fmt.caption-size,
    acks-name: "Acknowledgments",
  ))

  // Document PDF metadata
  set document(
    title: cfg.title,
    author: cfg.norm.flat.map(a => a.name),
  )

  // Links & number-only cross-references
  show: apply-links.with(cfg.screen, fmt.url-font)

  // Fonts & baseline metrics
  set text(
    font: main-font,
    costs: acm-text-costs,
    size: norm-m.size,
    top-edge: norm-m.top-edge,
    bottom-edge: norm-m.bottom-edge,
  )
  show math.equation: set text(
    font: math-font,
    top-edge: "cap-height",
    bottom-edge: "baseline",
  )
  // Display math: `\abovedisplayskip` = `\belowdisplayskip` = `\medskipamount`
  // (amsart.cls L185). TeX appends the display with interline glue, so neighbouring
  // baselines are `skip + max(\baselineskip, depth + height + \lineskip)` apart
  // (`\lineskip` = 1pt). Typst stacks the display's ink box instead, so pad by its ink
  // extent, split in strut proportion; for displays within `\baselineskip` this is exact.
  show math.equation.where(block: true): it => context {
    let ink = measure(text(
      top-edge: "bounds",
      bottom-edge: "bounds",
      math.equation(block: false, math.display(it.body)),
    )).height
    let height = strut-height-ratio * ink
    let depth = strut-depth-ratio * ink
    let lineskip = tex-pt(1)
    let prev-depth = strut-depth-ratio * norm-m.size
    let next-height = strut-height-ratio * norm-m.size
    block(
      above: fmt.skips.med
        + calc.max(fmt.norm-bs - prev-depth - height, lineskip),
      below: fmt.skips.med
        + calc.max(fmt.norm-bs - depth - next-height, lineskip),
      it,
    )
  }
  // `\texttt` is zi4 (Inconsolata) at the current size, unscaled; 1.25em undoes Typst's
  // built-in 0.8em for raw text.
  show raw: set text(
    font: tt-font,
    size: 1.25em,
    features: (ss03: 1),
    top-edge: "cap-height",
    bottom-edge: "baseline",
  )
  show raw.where(block: true): set text(size: foot-m.size)

  // Page geometry, headers/footers, watermark, review line-number grid
  show: apply-page.with(cfg)

  // Page-1 bottom block & footnote insert layout
  let p1-bottom = build-p1-bottom-block(cfg)
  show: apply-footnotes.with(cfg, p1-bottom)

  // Body paragraphs & lists
  let body-leading = norm-m.leading * fmt.line-spacing-factor
  set par(
    justify: true,
    leading: body-leading,
    spacing: body-leading,
    first-line-indent: (amount: fmt.parindent, all: false),
    justification-limits: acm-justification-limits,
  )
  // acmart-tagged.cls L950-976: labelsep = 4pt, leftmargini = parindent + 2*labelsep + 6.5pt,
  // topsep = smallskipamount, itemsep = 0pt (spacing = body-leading)
  set list(
    indent: fmt.parindent + 6.5pt,
    body-indent: 4pt,
    spacing: body-leading,
  )
  set enum(
    indent: fmt.parindent + 6.5pt,
    body-indent: 4pt,
    spacing: body-leading,
  )
  show list: set block(
    above: tex-vspace(body-leading, fmt.skips.small),
    below: tex-vspace(body-leading, fmt.skips.small),
  )
  show enum: set block(
    above: tex-vspace(body-leading, fmt.skips.small),
    below: tex-vspace(body-leading, fmt.skips.small),
  )
  // acmart-tagged.cls L988-994: `\descriptionlabel` = `\upshape\bfseries`, ACM list spacing
  set terms(
    separator: h(4pt),
    hanging-indent: fmt.parindent + 6.5pt,
    spacing: body-leading,
  )
  show terms: set block(
    above: tex-vspace(body-leading, fmt.skips.small),
    below: tex-vspace(body-leading, fmt.skips.small),
  )

  // Headings, theorems, floats & captions
  // (`apply-theorems` comes after `apply-headings` so its level-1 heading counter-reset
  // show rule runs before `apply-headings` replaces the heading element.)
  show: apply-headings.with(fmt, norm-m)
  show: apply-theorems
  show: apply-floats.with(fmt)

  // Bibliography (`acmart-tagged.cls` L302-395)
  set bibliography(style: cfg.bib-style, title: [References])
  show bibliography: it => {
    with-size(fmt.scale, "footnotesize", {
      set par(first-line-indent: 0pt)
      it
    })
  }

  // Render topmatter (page 1), paper body, and optional received dates
  render-topmatter(cfg, with-p1-anchor: p1-bottom != none)
  body
  if cfg.received-dates != none {
    received(cfg.received-dates)
  }
}
