// Per-format geometry and styling specifications extracted from
// acmart-primary/acmart-tagged.cls (v2.12).

#import "typography.typ": (
  main-font, sf-font, size-scale-for, skips-for, strut-depth-ratio,
  strut-height-ratio,
)

// Base page geometry & typography specs for the 5 main ACM formats:
//   acmsmall, acmlarge, acmtog, sigconf, manuscript
// Note: acmsmall is fully implemented and verified in Phase 1+2;
// remaining formats will be activated and diff-verified in Phase 3.
#let formats = (
  acmsmall: (
    journal: true,
    journal-bibstrip: true,
    journal-bibstrip-or-tog: true,
    columns: 1,
    paper-width: 6.75in,
    paper-height: 10in,
    base-size: 10pt,
    parindent: 10pt,
    // geometry{includeheadfoot, head=13pt, foot=2pc, top=58pt, bottom=44pt, inner=46pt, outer=46pt}
    // amsart 10pt defaults: headsep = 14pt, foot-height ~ 8pt inside 2pc footskip
    top: 58pt,
    bottom: 44pt,
    inner: 46pt,
    outer: 46pt,
    head-height: 13pt,
    head-sep: 14pt,
    foot-skip: 24pt,
    include-head-foot: true,
    column-sep: 0pt,
    line-spacing-factor: 1.0,
    default-folios: true,
    figure-supplement: "Fig.",
    table-caption-position: top,
    title-layout: "single",
    title-size: "LARGE",
    title-font: sf-font,
    title-weight: "bold",
    author-size: "large",
    author-font: sf-font,
    affiliation-size: "small",
    affiliation-font: main-font,
    sec-font: sf-font,
    sec-size: "normalsize",
    sec-weight: "bold",
    subsec-font: sf-font,
    subsec-size: "normalsize",
    subsec-weight: "bold",
    subsubsec-font: sf-font,
    caption-font: sf-font,
    caption-size: "small",
    caption-weight: "regular",
    caption-sep: ".",
    url-font: main-font,
  ),
  acmlarge: (
    journal: true,
    journal-bibstrip: true,
    journal-bibstrip-or-tog: true,
    columns: 1,
    paper-width: 8.5in,
    paper-height: 11in,
    base-size: 10pt,
    parindent: 10pt,
    top: 78pt,
    bottom: 114pt,
    inner: 81pt,
    outer: 81pt,
    head-height: 13pt,
    head-sep: 14pt,
    foot-skip: 24pt,
    include-head-foot: true,
    column-sep: 0pt,
    line-spacing-factor: 1.0,
    default-folios: true,
    figure-supplement: "Fig.",
    table-caption-position: top,
    title-layout: "single",
    title-size: "LARGE",
    title-font: sf-font,
    title-weight: "bold",
    author-size: "Large",
    author-font: sf-font,
    affiliation-size: "normalsize",
    affiliation-font: main-font,
    sec-font: sf-font,
    sec-size: "large",
    sec-weight: "regular",
    subsec-font: sf-font,
    subsec-size: "large",
    subsec-weight: "regular",
    subsubsec-font: sf-font,
    caption-font: sf-font,
    caption-size: "small",
    caption-weight: "regular",
    caption-sep: ".",
    url-font: main-font,
  ),
  acmtog: (
    journal: true,
    journal-bibstrip: true,
    journal-bibstrip-or-tog: true,
    columns: 2,
    paper-width: 8.5in,
    paper-height: 11in,
    base-size: 9pt,
    parindent: 9pt,
    top: 52pt,
    bottom: 75pt,
    inner: 52pt,
    outer: 52pt,
    head-height: 13pt,
    head-sep: 14pt,
    foot-skip: 24pt,
    include-head-foot: true,
    column-sep: 24pt,
    line-spacing-factor: 1.0,
    default-folios: true,
    figure-supplement: "Fig.",
    table-caption-position: top,
    title-layout: "single",
    title-size: "Huge",
    title-font: sf-font,
    title-weight: "regular",
    author-size: "LARGE",
    author-font: sf-font,
    affiliation-size: "large",
    affiliation-font: main-font,
    sec-font: sf-font,
    sec-size: "large",
    sec-weight: "regular",
    subsec-font: sf-font,
    subsec-size: "large",
    subsec-weight: "regular",
    subsubsec-font: sf-font,
    caption-font: sf-font,
    caption-size: "small",
    caption-weight: "regular",
    caption-sep: ".",
    url-font: main-font,
  ),
  sigconf: (
    journal: false,
    journal-bibstrip: false,
    journal-bibstrip-or-tog: false,
    columns: 2,
    paper-width: 8.5in,
    paper-height: 11in,
    base-size: 9pt,
    parindent: 10pt,
    top: 57pt,
    bottom: 73pt,
    inner: 54pt,
    outer: 54pt,
    head-height: 13pt,
    head-sep: 14pt,
    foot-skip: 24pt,
    include-head-foot: true,
    column-sep: 24pt,
    line-spacing-factor: 1.0,
    default-folios: false,
    figure-supplement: "Figure",
    table-caption-position: top,
    title-layout: "centered",
    title-size: "Huge",
    title-font: sf-font,
    title-weight: "bold",
    author-size: "LARGE",
    author-font: main-font,
    affiliation-size: "large",
    affiliation-font: main-font,
    sec-font: main-font,
    sec-size: "Large",
    sec-weight: "bold",
    subsec-font: main-font,
    subsec-size: "Large",
    subsec-weight: "bold",
    subsubsec-font: sf-font,
    caption-font: main-font,
    caption-size: "normalsize",
    caption-weight: "bold",
    caption-sep: ":",
    url-font: main-font,
  ),
  manuscript: (
    journal: false,
    journal-bibstrip: false,
    journal-bibstrip-or-tog: true,
    columns: 1,
    paper-width: 8.5in,
    paper-height: 11in,
    base-size: 9pt,
    parindent: 10pt,
    // geometry{letterpaper, head=13pt, marginparwidth=6pc, heightrounded}
    // Standard LaTeX letterpaper geometry defaults: 1in (72.27pt) margins
    top: 72pt,
    bottom: 72pt,
    inner: 72pt,
    outer: 72pt,
    head-height: 13pt,
    head-sep: 14pt,
    foot-skip: 24pt,
    include-head-foot: false,
    column-sep: 0pt,
    line-spacing-factor: 1.5,
    default-folios: true,
    figure-supplement: "Figure",
    table-caption-position: top,
    title-layout: "single",
    title-size: "LARGE",
    title-font: sf-font,
    title-weight: "bold",
    author-size: "Large",
    author-font: sf-font,
    affiliation-size: "normalsize",
    affiliation-font: main-font,
    sec-font: sf-font,
    sec-size: "normalsize",
    sec-weight: "bold",
    subsec-font: sf-font,
    subsec-size: "normalsize",
    subsec-weight: "bold",
    subsubsec-font: sf-font,
    caption-font: main-font,
    caption-size: "normalsize",
    caption-weight: "bold",
    caption-sep: ":",
    url-font: main-font,
  ),
)

#let get-format(name) = {
  assert(
    name in formats,
    message: "Unsupported format '"
      + str(name)
      + "'. Supported formats: "
      + formats.keys().join(", "),
  )
  let raw-spec = formats.at(name)
  // Convert TeX-pt dimensions in format table into physical Typst pt (`1/72 in`)
  let to-phys(len) = len * (72 / 72.27)
  let spec = (
    raw-spec
      + (
        base-size: raw-spec.base-size,
        parindent: to-phys(raw-spec.parindent),
        top: to-phys(raw-spec.top),
        bottom: to-phys(raw-spec.bottom),
        inner: to-phys(raw-spec.inner),
        outer: to-phys(raw-spec.outer),
        head-height: to-phys(raw-spec.head-height),
        head-sep: to-phys(raw-spec.head-sep),
        foot-skip: to-phys(raw-spec.foot-skip),
        column-sep: to-phys(raw-spec.column-sep),
      )
  )

  let raw-scale = size-scale-for(spec.base-size)
  let scale = (:)
  for (k, pair) in raw-scale.pairs() {
    scale.insert(k, (to-phys(pair.at(0)), to-phys(pair.at(1))))
  }
  let (norm-sz, norm-bs) = scale.normalsize
  let foot-size = scale.footnotesize.at(0)
  // amsart.cls L230/L343: `\topskip=10pt` (`\normaltopskip`) for every base size.
  let topskip = to-phys(10pt)

  // Derive Typst page margins directly from LaTeX geometry parameters
  // including geometry's `heightrounded` calculation.
  let margin-top = if spec.include-head-foot {
    spec.top + spec.head-height + spec.head-sep
  } else {
    spec.top
  }
  let raw-bottom = if spec.include-head-foot {
    spec.bottom + spec.foot-skip
  } else {
    spec.bottom
  }
  // geometry's `heightrounded`: \textheight = \topskip + n * \baselineskip.
  let avail-h = spec.paper-height - margin-top - raw-bottom
  let rounded-lines = calc.round((avail-h - topskip) / norm-bs)
  let text-height = topskip + rounded-lines * norm-bs
  let margin-bottom = spec.paper-height - margin-top - text-height

  // TeX's page box vs. Typst's text area. TeX puts the first baseline `\topskip` below the
  // top of the text area and the last baseline *on* its bottom edge, letting the line's
  // depth hang below. Typst lines are boxes of strut height/depth (`baseline-metrics`), all
  // inside the area. So the Typst area starts `topskip-shift` lower and ends one strut depth
  // lower than TeX's; its height (and hence the number of lines per page) is unchanged.
  let strut-height = strut-height-ratio * norm-sz
  let strut-depth = strut-depth-ratio * norm-sz
  let topskip-shift = calc.max(0pt, topskip - strut-height)
  let typst-margin-top = margin-top + topskip-shift
  let typst-margin-bottom = margin-bottom - strut-depth

  // The running head sits on its baseline at `\headsep` above the TeX text area (the
  // header content aligns its baseline to the bottom of the head box), and the running
  // foot's baseline is `\footskip` below the TeX text bottom (the footer's first line
  // starts at its strut top, `strut-height-ratio * foot-size` above that baseline).
  let header-ascent = spec.head-sep + topskip-shift
  let footer-descent = (
    spec.foot-skip - strut-height-ratio * foot-size - strut-depth
  )

  (
    spec
      + (
        name: name,
        scale: scale,
        skips: skips-for(norm-bs),
        norm-size: norm-sz,
        norm-bs: norm-bs,
        text-height: text-height,
        topskip: topskip,
        topskip-shift: topskip-shift,
        margin-top: typst-margin-top,
        margin-bottom: typst-margin-bottom,
        header-ascent: header-ascent,
        footer-descent: footer-descent,
      )
  )
}
