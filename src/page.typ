// Page geometry, running headers/footers, draft watermark, timestamp, and review
// marginal line-number grid (`acmart-tagged.cls` L599-605, L2866-2934).

#import "data/copyright.typ": display-month
#import "typography.typ": (
  baseline-metrics, main-font, sf-font, strut-depth-ratio, tex-pt,
)

/// Optional draft watermark (`acmart-tagged.cls` L599-605).
#let _draft-watermark(authordraft) = if authordraft {
  place(
    center + horizon,
    rotate(
      -45deg,
      // draftwatermark: `\SetWatermarkFontSize{0.5in}`, `[gray]{.9}`, `\normalfont`
      text(size: 0.5in, fill: luma(90%), align(center)[
        Unpublished working draft.\
        Not for distribution.
      ]),
    ),
  )
} else { none }

/// Review line numbers (`acmart-tagged.cls` L2866-2916).
/// `\ACM@mk@linecount` stacks the numbers in red `\scriptsize` at the `\normalsize`
/// `\baselineskip` until they cover `\textheight`, plus one; the running head puts that
/// box at `\put(-26,-22)` from its left end (`\ACM@linecountL`) and, in two-column
/// formats, a second one at `\put(20,-22)` from its right end (`\ACM@linecountR`).
#let _review-numbers(fmt, review) = if review {
  context {
    let bs = fmt.norm-bs
    let per-box = calc.ceil(fmt.text-height / bs) + 1
    let boxes = fmt.columns
    let pg = here().page()
    let first = (pg - 1) * per-box * boxes + 1
    let head-strut-bs = if pg == 1 { fmt.norm-bs } else {
      fmt.scale.footnotesize.at(1)
    }
    let head-baseline = (
      fmt.margin-top
        - fmt.topskip-shift
        - fmt.head-sep
        - strut-depth-ratio * head-strut-bs
    )
    let number(n) = text(
      font: main-font,
      size: fmt.scale.scriptsize.at(0),
      fill: rgb(255, 0, 0), // xcolor `red`
      top-edge: "baseline",
      bottom-edge: "baseline",
      str(n),
    )
    let (left-margin, right-margin) = if calc.odd(pg) {
      (fmt.inner, fmt.outer)
    } else { (fmt.outer, fmt.inner) }
    let xs = (left-margin - tex-pt(26),)
    if boxes == 2 { xs.push(fmt.paper-width - right-margin + tex-pt(20)) }
    for (b, x) in xs.enumerate() {
      let n0 = first + b * per-box
      // height of the first line: its number's
      let first-height = measure(text(
        font: main-font,
        size: fmt.scale.scriptsize.at(0),
        top-edge: "bounds",
        bottom-edge: "baseline",
        str(n0),
      )).height
      let y0 = head-baseline + tex-pt(22) + first-height
      for i in range(per-box) {
        place(top + left, dx: x, dy: y0 + i * bs, number(n0 + i))
      }
    }
  }
} else { none }

/// Apply ACM page geometry, running headers/footers, watermark, and review line grid.
#let apply-page(cfg, body) = {
  let fmt = cfg.fmt
  let foot-m = baseline-metrics(..fmt.scale.footnotesize)

  let journal-footer-text = if cfg.nonacm {
    none
  } else if fmt.name == "manuscript" {
    [Manuscript submitted to ACM]
  } else if fmt.journal-bibstrip and cfg.journal != none {
    [#cfg.journal.short, Vol. #cfg.acm-volume, No. #cfg.acm-number, Article #cfg.acm-article. Publication date: #display-month(cfg.acm-month) #cfg.acm-year.]
  } else if fmt.name == "acmtog" and cfg.conference != none {
    [#cfg.conference.shortname, #cfg.conference.date, #cfg.conference.venue.]
  } else {
    none
  }

  let conf-header-text = if cfg.nonacm or cfg.conference == none {
    none
  } else {
    [#cfg.conference.shortname, #cfg.conference.date, #cfg.conference.venue]
  }

  let today = datetime.today()
  let timestamp-line(disp-pg, tot-pages) = {
    let sub = if cfg.acm-submission-id != none and cfg.acm-submission-id != "" {
      [Submission ID: #cfg.acm-submission-id. ]
    } else { none }
    let date-str = [#today.display("[year]-[month]-[day]") 00:00.]
    let end-pg = cfg.start-page + tot-pages - 1
    [#sub#date-str Page #disp-pg of #(cfg.start-page)#sym.dash.en#end-pg.]
  }

  let page-bg = _draft-watermark(cfg.authordraft)
  let review-numbers = _review-numbers(fmt, cfg.review)

  set columns(gutter: if fmt.columns > 1 { fmt.column-sep } else { 4% })

  set page(
    width: fmt.paper-width,
    height: fmt.paper-height,
    columns: fmt.columns,
    margin: (
      top: fmt.margin-top,
      bottom: fmt.margin-bottom,
      inside: fmt.inner,
      outside: fmt.outer,
    ),
    header-ascent: fmt.header-ascent,
    footer-descent: fmt.footer-descent,
    background: {
      page-bg
      review-numbers
    },
    // fancyhdr sets the running head and foot in boxes, outside microtype's protrusion.
    header: context {
      set text(overhang: false)
      let phys-pg = here().page()
      let disp-pg = counter(page).get().first()
      let is-even = calc.rem(disp-pg, 2) == 0

      if phys-pg == 1 {
        let render-badges(badges) = if badges.len() > 0 {
          stack(dir: ltr, spacing: 1pt, ..badges.map(b => box(width: 36pt, b)))
        } else { none }
        grid(
          columns: (1fr, 1fr),
          align(left, render-badges(cfg.badges-left)),
          align(right, render-badges(cfg.badges-right)),
        )
      } else {
        set text(
          font: sf-font,
          size: foot-m.size,
          top-edge: foot-m.top-edge,
          // fancyhdr ends the head with a `\strut`, whose depth (.3\baselineskip)
          // rests on the bottom of the head box (`formats.typ`).
          bottom-edge: -strut-depth-ratio * foot-m.baselineskip,
        )
        let page-label = if cfg.acm-article != none {
          if cfg.print-folios { [#cfg.acm-article:#disp-pg] } else {
            [#cfg.acm-article]
          }
        } else if cfg.print-folios {
          [#disp-pg]
        } else { none }

        let head-content = if fmt.name == "acmlarge" or fmt.name == "acmtog" {
          // acmart-tagged.cls L2972-2988: `page • authors` (LE), `title • page` (RO)
          let sep = [#h(1em)#sym.bullet#h(1em)]
          if is-even {
            let left = if page-label != none {
              [#page-label#sep#cfg.short-authors]
            } else { cfg.short-authors }
            align(left, left)
          } else {
            let right = if page-label != none {
              [#cfg.short-title#sep#page-label]
            } else { cfg.short-title }
            align(right, right)
          }
        } else if not fmt.journal-bibstrip-or-tog {
          // Proceedings (`sigconf`, L2999-3046):
          // LE = conference info, RE = short authors; LO = short title, RO = conference info
          if is-even [
            #conf-header-text#h(1fr)#cfg.short-authors
          ] else [
            #cfg.short-title#h(1fr)#conf-header-text
          ]
        } else if is-even [
          #page-label#h(1fr)#cfg.short-authors
        ] else [
          #cfg.short-title#h(1fr)#page-label
        ]

        block(height: fmt.head-height, width: 100%, align(bottom, head-content))
      }
    },
    footer: context {
      set text(overhang: false)
      let disp-pg = counter(page).get().first()
      let tot-pages = counter(page).final().first() - cfg.start-page + 1
      let is-even = calc.rem(disp-pg, 2) == 0
      set text(
        font: main-font,
        size: foot-m.size,
        top-edge: foot-m.top-edge,
        bottom-edge: foot-m.bottom-edge,
      )

      let ts = if cfg.timestamp { timestamp-line(disp-pg, tot-pages) } else {
        none
      }
      if fmt.journal-bibstrip-or-tog {
        if is-even {
          [#journal-footer-text#h(1fr)#ts]
        } else {
          [#ts#h(1fr)#journal-footer-text]
        }
      } else {
        let folio = if cfg.print-folios { [#disp-pg] } else { none }
        if ts == none {
          if folio != none { align(center, folio) }
        } else {
          // Proceedings with timestamp: `\fancyfoot[C]{folio}` + `\fancyfoot[LO,RE]{ts}`
          grid(
            columns: (1fr, auto, 1fr),
            align(left, if not is-even { ts } else { none }),
            align(center, folio),
            align(right, if is-even { ts } else { none }),
          )
        }
      }
    },
  )

  if cfg.start-page != 1 {
    counter(page).update(cfg.start-page)
  }

  body
}
