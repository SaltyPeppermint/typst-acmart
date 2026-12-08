// Topmatter rendering (title, subtitle, authors, teaser, abstract, CCS, keywords,
// ACM Reference Format) matching acmart-tagged.cls (v2.12).

#import "authors.typ": (
  format-orcid-name, format-title-affiliation, join-andify,
  render-author-note-marks,
)
#import "data/copyright.typ": display-month, format-doi
#import "state.typ": acm-p1-anchor
#import "typography.typ": (
  acm-justification-limits, baseline-metrics, sized-text, strut-depth-ratio,
  strut-height-ratio, tex-vspace, with-size,
)

/// Render CCS Concepts matching `@ccsdesc` (acmart-tagged.cls L1797-1820).
/// Supports nested tuples: `(([General], ((500, [Specific]), ...)), ...)`
/// as well as flat triples: `((500, [General], [Specific]), ...)`.
#let render-ccs(ccs) = {
  let parts = ()
  for item in ccs {
    if type(item.at(0)) == int {
      // Flat triple: (significance, general, specific)
      let sig = item.at(0)
      let gen = item.at(1)
      let spec = item.at(2)
      let styled-spec = if sig >= 500 {
        strong(spec)
      } else if sig >= 300 {
        emph(spec)
      } else {
        spec
      }
      parts.push([#box(baseline: -20%, circle(radius: 1.25pt, fill: black))#h(
          0.25em,
        )#strong(gen) #sym.arrow.r #styled-spec])
    } else {
      // Nested tuple: (general, ((sig, spec), ...))
      let gen = item.at(0)
      let specs = item.at(1)
      let formatted-specs = specs
        .map(s => {
          let sig = s.at(0)
          let label = s.at(1)
          if sig >= 500 { strong(label) } else if sig >= 300 {
            emph(label)
          } else { label }
        })
        .join("; ")
      let punct = if specs.len() > 0 { [ #sym.arrow.r #formatted-specs] } else {
        none
      }
      parts.push([#box(baseline: -20%, circle(radius: 1.25pt, fill: black))#h(
          0.25em,
        )#strong(gen)#punct])
    }
  }
  parts.join("; ") + [.]
}

/// Render single-column title + authors (`@mktitle@i` + `@mkauthors@i`).
#let _render-title-authors-single(cfg, with-p1-anchor: false) = {
  let fmt = cfg.fmt
  let sk = fmt.skips
  let (title-sz, title-bs) = fmt.scale.at(fmt.title-size)
  let (auth-sz, auth-bs) = fmt.scale.at(fmt.author-size)
  let auth-m = baseline-metrics(auth-sz, auth-bs)
  let (small-sz, small-bs) = fmt.scale.small
  let small-m = baseline-metrics(small-sz, small-bs)

  // In `acmart-tagged.cls` L2454 (`\@mktitle@i`) and L2633 (`\@mkauthors@i`), `\mktitle@bx`
  // is a `\vbox` ending with `\par\bigskip` / `\par\medskip`. A `\vbox` ending in glue has
  // depth 0pt (`prevdepth = 0pt`), so TeX places the next baseline a full `\baselineskip`
  // below `last_line_depth + skip` rather than subtracting `prevdepth`. Since Typst's block
  // ends at `strut-depth-ratio * prev_sz` instead of the font's descender depth, adjust by
  // `(next_strut_depth) - (prev_strut_depth - prev_descender)`.
  context {
    let title-desc = measure(
      text(
        font: fmt.title-font,
        weight: fmt.title-weight,
        size: title-sz,
        top-edge: "baseline",
        bottom-edge: "descender",
      )[p],
    ).height
    let aff-desc = measure(
      text(
        font: fmt.affiliation-font,
        size: fmt.scale.at(fmt.affiliation-size).at(0),
        top-edge: "baseline",
        bottom-edge: "descender",
      )[p],
    ).height
    let title-below = (
      tex-vspace(auth-m.leading, sk.big)
        + strut-depth-ratio * auth-sz
        - (strut-depth-ratio * title-sz - title-desc)
    )
    let authors-below = (
      tex-vspace(small-m.leading, sk.med)
        + strut-depth-ratio * small-sz
        - (strut-depth-ratio * auth-sz - aff-desc)
    )

    // Title + Subtitle (`@mktitle@i`)
    // Hidden footnote anchor sits inside the title block so it adds zero flow spacing.
    block(width: 100%, above: 0pt, below: title-below, {
      if with-p1-anchor {
        place(top + left, footnote(numbering: _ => "")[#acm-p1-anchor])
        counter(footnote).update(0)
      }
      with-size(
        fmt.scale,
        fmt.title-size,
        font: fmt.title-font,
        weight: fmt.title-weight,
        {
          set par(justify: false, first-line-indent: 0pt)
          [#cfg.title#if cfg.title-note != none {
              let msg = if cfg.anonymous { [Title note] } else {
                cfg.title-note
              }
              footnote(numbering: "*", msg)
            }]
        },
      )
      if cfg.subtitle != none {
        parbreak()
        with-size(
          fmt.scale,
          "normalsize",
          font: fmt.affiliation-font,
          weight: "regular",
          {
            set par(justify: false, first-line-indent: 0pt)
            [#cfg.subtitle#if cfg.subtitle-note != none {
                let msg = if cfg.anonymous { [Subtitle note] } else {
                  cfg.subtitle-note
                }
                footnote(numbering: "*", msg)
              }]
          },
        )
      }
    })

    // Authors + Affiliations (`@mkauthors@i`)
    block(width: 100%, above: 0pt, below: authors-below, {
      let display-author(a) = {
        let name-content = sized-text(
          fmt.scale,
          fmt.author-size,
          font: fmt.author-font,
          {
            upper(if cfg.anonymous { a.name } else { format-orcid-name(a) })
          },
        )
        [#name-content#render-author-note-marks(a, anonymous: cfg.anonymous)]
      }

      set text(top-edge: auth-m.top-edge, bottom-edge: auth-m.bottom-edge)
      set par(
        justify: true,
        first-line-indent: 0pt,
        leading: auth-m.leading,
        spacing: 0pt,
      )

      let lines = ()
      for g in cfg.norm.groups {
        let auth-part = g.authors.map(display-author).join(", ", last: " and ")
        let aff-part = if g.affiliations.len() > 0 {
          let aff-texts = g
            .affiliations
            .map(a => format-title-affiliation(a, is-journal: fmt.journal))
            .filter(s => s != "")
            .join(" and ")
          if aff-texts != "" {
            [, #sized-text(fmt.scale, fmt.affiliation-size, font: fmt.affiliation-font, aff-texts)]
          } else {
            none
          }
        } else {
          none
        }
        lines.push([#auth-part#aff-part])
      }
      lines.join(linebreak())
    })
  }
}

/// Render the topmatter (title, subtitle, authors, teaser, abstract, CCS, keywords, ACM Ref).
#let render-topmatter(cfg, with-p1-anchor: false) = {
  let fmt = cfg.fmt
  let sk = fmt.skips
  let (title-sz, _) = fmt.scale.at(fmt.title-size)
  let small-m = baseline-metrics(..fmt.scale.small)
  let norm-m = baseline-metrics(..fmt.scale.normalsize)

  // The text area starts `fmt.topskip-shift` below TeX's (see `formats.typ`), which puts
  // ordinary first lines at `\topskip`. TeX places the first baseline at
  // max(\topskip, line height), and the title line is taller than `\topskip`, so undo the
  // part of the shift that TeX would not apply.
  let title-height = strut-height-ratio * title-sz
  let title-pullup = (
    fmt.topskip-shift + title-height - calc.max(fmt.topskip, title-height)
  )
  v(-title-pullup)

  // Title + Authors (dispatches on `fmt.title-layout` for P2 multi-column layouts)
  _render-title-authors-single(cfg, with-p1-anchor: with-p1-anchor)

  // Reset footnote counter before body footnotes (`\setcounter{footnote}{0}` in \maketitle)
  counter(footnote).update(0)

  // Optional teaser figure (`@mkteasers`)
  if cfg.teaser != none {
    block(
      width: 100%,
      above: tex-vspace(small-m.leading, sk.big),
      below: tex-vspace(small-m.leading, sk.med),
      cfg.teaser,
    )
  }

  // Abstract (`@mkabstract`: `\small`, first paragraph unindented, subsequent indented)
  if cfg.abstract != none {
    block(width: 100%, above: 0pt, below: 0pt, {
      set text(
        size: small-m.size,
        top-edge: small-m.top-edge,
        bottom-edge: small-m.bottom-edge,
      )
      set par(
        justify: true,
        first-line-indent: (amount: fmt.parindent, all: false),
        leading: small-m.leading,
        spacing: small-m.leading,
        justification-limits: acm-justification-limits,
      )
      cfg.abstract
    })
  }

  // CCS Concepts (`@specialsection{CCS Concepts}`)
  if cfg.print-ccs and cfg.ccs != none and cfg.ccs.len() > 0 {
    block(width: 100%, above: tex-vspace(small-m.leading, sk.med), below: 0pt, {
      with-size(fmt.scale, "small", {
        set par(justify: true, first-line-indent: 0pt)
        [CCS Concepts: #render-ccs(cfg.ccs)]
      })
    })
  }

  // Keywords (`@specialsection{\keywordsname}`)
  if cfg.keywords != none and cfg.keywords.len() > 0 {
    let kw-label = if fmt.journal { "Additional Key Words and Phrases:" } else {
      "Keywords:"
    }
    let kw-body = if type(cfg.keywords) == array {
      cfg.keywords.join(", ")
    } else {
      cfg.keywords
    }
    block(width: 100%, above: tex-vspace(small-m.leading, sk.med), below: 0pt, {
      with-size(fmt.scale, "small", {
        set par(justify: true, first-line-indent: 0pt)
        [#kw-label #kw-body]
      })
    })
  }

  // ACM Reference Format (`@mkbibcitation`)
  if cfg.print-acmref {
    block(width: 100%, above: tex-vspace(small-m.leading, sk.med), below: 0pt, {
      with-size(fmt.scale, "small", {
        set par(justify: true, first-line-indent: 0pt)
        strong[ACM Reference Format:]
        linebreak()
        context {
          let author-names = join-andify(cfg.norm.flat.map(a => a.name))
          let full-title = if cfg.subtitle != none {
            [#cfg.title: #cfg.subtitle.]
          } else {
            [#cfg.title.]
          }
          let venue-part = if cfg.nonacm {
            none
          } else if fmt.journal-bibstrip {
            let j-short = if cfg.journal != none { cfg.journal.short } else {
              ""
            }
            let art-str = if cfg.acm-article != none {
              [, Article #cfg.acm-article]
            } else { none }
            let tot = counter(page).final().first() - cfg.start-page + 1
            let pages-word = if tot == 1 { "page" } else { "pages" }
            let pub-date = [#display-month(cfg.acm-month) #cfg.acm-year]
            [ #emph(j-short) #cfg.acm-volume, #cfg.acm-number#art-str (#pub-date), #link((page: tot, x: 0pt, y: 0pt))[#tot] #pages-word.]
          } else {
            let tot = counter(page).final().first() - cfg.start-page + 1
            let pages-word = if tot == 1 { "page" } else { "pages" }
            let bt = if cfg.booktitle != none { cfg.booktitle } else { "" }
            let bt-and-eds = if cfg.editors.len() == 0 {
              emph[#bt.]
            } else {
              let ed-abbrev = if cfg.editors.len() == 1 { "(Ed.)" } else {
                "(Eds.)"
              }
              [#emph[#bt,] #join-andify(cfg.editors)~#ed-abbrev.]
            }
            let art-str = if cfg.acm-article != none {
              [, Article #cfg.acm-article]
            } else { none }
            [ In #bt-and-eds ACM, New York, NY, USA#art-str, #tot #pages-word.]
          }
          let doi-part = if cfg.acm-doi != none and cfg.acm-doi != "" {
            [ #format-doi(cfg.acm-doi)]
          } else { none }
          [#author-names. #cfg.acm-year. #full-title#venue-part#doi-part]
        }
      })
    })
  }

  // End of topmatter (`\@printendtopmatter`: `\par\bigskip`)
  v(tex-vspace(norm-m.leading, sk.big), weak: true)
}
