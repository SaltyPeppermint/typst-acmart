// Typst implementation of the ACM Master Article Template (acmart v2.12).

#import "src/colors.typ": *
#import "src/journals.typ": journals, lookup-journal
#import "src/typography.typ": (
  acm-justification-limits, acm-skips, acm-text-costs, baseline-metrics,
  bigskip, bigskipamount, footnote-rule, footnote-struts, main-font, mainFont,
  math-font, math-tt-font, mathFont, mathTtFont, mediumskip, medskipamount, sf,
  sf-font, sfFont, size-scale-for, skip-footins, skips-for, smallskip,
  smallskipamount, strut-depth-ratio, strut-height-ratio, tex-pt, tex-vspace,
  tt-font, ttFont, with-size,
)
#import "src/formats.typ": formats, get-format
#import "src/copyright.typ": (
  copyright-modes, display-month, format-doi, render-copyright-block,
)
#import "src/theorems.typ": (
  acm-theorem-counter, conjecture, corollary, definition, example,
  great-theorems-init, lemma, proof, proposition, theorem,
)
#import "src/topmatter.typ": (
  acm-p1-anchor, build-p1-bottom-block, join-andify, normalize-authors,
  render-topmatter,
)

#let parIndentAmount = 10pt
#let parIndent = h(parIndentAmount)

#let acm-config-state = state("acm-config", (
  anonymous: false,
  parindent: 10pt,
  norm-bs: 12pt,
  norm-size: 10pt,
  subsubsec-font: sf-font,
  acks-name: "Acknowledgments",
))

// Whether the last block-level element was a heading (`\if@nobreak`); see `show heading`.
#let acm-after-heading = state("acm-after-heading", false)

// `\@startsection{paragraph}{4}{indent}{-.5\baselineskip ...}{-3.5\p@}` (acmart-tagged.cls
// L3199-3208): a negative afterskip makes the heading run-in, followed by
// `\hskip 3.5pt` and `\ignorespaces`. A weak `h` swallows the adjacent source space the
// same way, and the `\parindent` indent comes from the paragraph's own first-line indent.
#let runin-afterskip = tex-pt(3.5)

#let _runin-paragraph(title, add-dot: true, indent: true) = context {
  let cfg = acm-config-state.get()
  // `\@startsection` uses `\addvspace`: after a heading's afterskip only the larger skip
  // counts. Weak spacing collapses the same way; it replaces the paragraph spacing
  // (leading), so that is included.
  if acm-after-heading.get() {
    // first-line indent does not apply after a heading, `\@startsection`'s does
    if indent { h(cfg.parindent) }
  } else {
    v(cfg.norm-bs - cfg.norm-size + 0.5 * cfg.norm-bs, weak: true)
  }
  // `\@parfont` = `\itshape` (L3221), not `\emph`: italic text in the title stays italic.
  text(style: "italic", if add-dot { [#title.] } else { title })
  h(runin-afterskip, weak: true)
}

/// ACM run-in subsubsection heading (`\subsubsection`, acmart-tagged.cls L3194-3198).
/// Steps the level-3 heading counter when `numbered: true`, sets flush-left (`\z@`),
/// renders in `\@subsubsecfont` (`\sffamily\itshape`) with a trailing period, and runs into
/// the following text with `\hskip 3.5pt`.
#let subsubsection(title, numbered: true) = {
  if numbered { counter(heading).step(level: 3) }
  context {
    let cfg = acm-config-state.get()
    let after-heading = acm-after-heading.get()
    if not after-heading {
      v(cfg.norm-bs - cfg.norm-size + 0.5 * cfg.norm-bs, weak: true)
    }
    let num-str = if numbered and heading.numbering != none {
      [#counter(heading).display(heading.numbering)#h(1em)]
    } else {
      none
    }
    if not after-heading { h(-cfg.parindent) }
    text(
      font: cfg.subsubsec-font,
      style: "italic",
      weight: "regular",
      [#num-str#title.],
    )
    h(runin-afterskip, weak: true)
  }
}

/// ACM run-in paragraph heading (`\paragraph`, acmart-tagged.cls L3199).
#let paragraph(title) = _runin-paragraph(title)

/// Unindented run-in paragraph heading (`\noindentparagraph`, acmart-tagged.cls L3204).
/// Note: no dot is added (`\@parfont` without `\@adddotafter`); the first-line indent still
/// applies when the previous element is a paragraph.
#let noindentparagraph(title) = _runin-paragraph(
  title,
  add-dot: false,
  indent: false,
)

/// Anonymize short spans when `anonymous: true` (`\anon`, acmart-tagged.cls L2088).
#let anon(placeholder: [ANONYMIZED], body) = context {
  let cfg = acm-config-state.get()
  if cfg.anonymous {
    text(fill: ACMOrange, placeholder)
  } else {
    body
  }
}

/// Acknowledgments section (`acks` environment, suppressed when `anonymous: true`).
#let acks(body) = context {
  let cfg = acm-config-state.get()
  if not cfg.anonymous {
    heading(level: 1, numbering: none, cfg.acks-name)
    body
  }
}

/// Render received/revised/accepted dates at end of paper (`\received`, L1737-1754).
#let received(items) = {
  let text-body = if type(items) == str {
    items
  } else if type(items) == array {
    items.join("; ")
  } else {
    items
  }
  context {
    let cfg = acm-config-state.get()
    v(skips-for(cfg.norm-bs).big)
    set par(first-line-indent: 0pt)
    set text(size: 9pt)
    text-body
  }
}

/// Grant sponsor & number helpers (`\grantsponsor`, `\grantnum`, L3459-3461).
#let grantsponsor(id, name, url) = name
#let grantnum(url: none, num) = {
  if url != none and url != "" { [#num (#link(url)[#url])] } else { [#num] }
}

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
  let fmt = get-format(format)
  let journal = lookup-journal(acm-journal)
  // acmart-tagged.cls L154-157: `authordraft` turns on `timestamp` and `review`.
  let review = review or authordraft
  let timestamp = timestamp or authordraft
  // acmart-tagged.cls L1124 ff.: IMWUT, PACMCGIT, PACMHCI, PACMPL, PACMSE and POMACS
  // always use screen mode.
  let screen = (
    screen or (journal != none and journal.at("screen", default: false))
  )
  let norm = normalize-authors(
    authors,
    anonymous: anonymous,
    submission-id: acm-submission-id,
  )

  let eff-copyright-year = if copyright-year == auto { acm-year } else {
    copyright-year
  }
  let eff-print-acmref = if print-acmref == auto { not nonacm } else {
    print-acmref
  }
  let eff-print-folios = if review { true } else if print-folios == auto {
    fmt.default-folios
  } else { print-folios }
  let eff-short-title = if short-title == none { title } else { short-title }
  let eff-short-authors = if anonymous {
    norm.short-anon
  } else if short-authors != none {
    short-authors
  } else {
    join-andify(norm.flat.map(a => a.name))
  }

  let eff-conference = if acm-conference != none {
    acm-conference
  } else if not fmt.journal {
    (
      shortname: "Conference'17",
      name: "ACM Conference",
      date: "July 2017",
      venue: "Washington, DC, USA",
    )
  } else {
    none
  }
  let eff-booktitle = if acm-booktitle != none {
    acm-booktitle
  } else if eff-conference != none {
    if eff-conference.name == eff-conference.shortname {
      "Proceedings of " + eff-conference.name
    } else {
      (
        "Proceedings of "
          + eff-conference.name
          + " ("
          + eff-conference.shortname
          + ")"
      )
    }
  } else {
    none
  }

  let foot-sz = fmt.scale.footnotesize.at(0)
  let foot-bs = fmt.scale.footnotesize.at(1)
  let foot-m = baseline-metrics(foot-sz, foot-bs)
  let norm-m = baseline-metrics(fmt.norm-size, fmt.norm-bs)

  // Save runtime configuration for helpers (acks, anon, paragraph, received)
  acm-skips.update(fmt.skips)
  acm-config-state.update((
    anonymous: anonymous,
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
    title: title,
    author: norm.flat.map(a => a.name),
  )

  // Links & citations (`screen: true` -> colored links; `screen: false` -> hidelinks)
  show link: it => {
    if screen {
      if type(it.dest) == str {
        set text(fill: ACMDarkBlue)
        it
      } else {
        set text(fill: ACMPurple)
        it
      }
    } else {
      it
    }
  }
  show cite: it => {
    if screen {
      set text(fill: ACMPurple)
      it
    } else {
      it
    }
  }
  // hyperref's `\ref` links (and, with `screen`, colors) only the number: "Section 3"
  // has a plain "Section" and a linked "3". Rebuild references to numbered headings,
  // figures and equations that way; leave others (citations, theorems) alone.
  show ref: it => {
    let el = it.element
    let rebuild = (
      el != none
        and el.func() in (heading, figure, math.equation)
        and el.numbering != none
        and not (
          el.func() == figure
            and type(el.kind) == str
            and el.kind.starts-with("great-theorem")
        )
    )
    if not rebuild { return it }
    let key = if el.func() == figure { figure.where(kind: el.kind) } else {
      el.func()
    }
    let num = numbering(el.numbering, ..counter(key).at(el.location()))
    let num-link = link(el.location(), num)
    let supplement = if it.supplement == auto { el.supplement } else if (
      type(it.supplement) == function
    ) { (it.supplement)(el) } else { it.supplement }
    if supplement == none or supplement == [] { num-link } else {
      [#supplement~#num-link]
    }
  }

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
  // extent. Typst cannot measure a display's height and depth separately, so its total
  // ink extent is split in strut proportion; for displays that fit within
  // `\baselineskip` the total distance is exact.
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

  // Build page-1 bottom block (thanks + contact info + copyright/permission)
  let p1-bottom = build-p1-bottom-block(
    fmt,
    norm,
    journal: journal,
    thanks: thanks,
    copyright: copyright,
    copyright-year: eff-copyright-year,
    cc-type: cc-type,
    cc-version: cc-version,
    acm-year: acm-year,
    acm-month: acm-month,
    acm-article: acm-article,
    acm-doi: acm-doi,
    acm-isbn: acm-isbn,
    conference: eff-conference,
    booktitle: eff-booktitle,
    nonacm: nonacm,
    authorversion: authorversion,
    authordraft: authordraft,
    anonymous: anonymous,
  )

  // Running journal/conference footer text
  let journal-footer-text = if nonacm or journal == none {
    none
  } else {
    [#journal.short, Vol. #acm-volume, No. #acm-number, Article #acm-article. Publication date: #display-month(acm-month) #acm-year.]
  }

  // Optional draft watermark (`L599-605`)
  let page-bg = if authordraft {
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

  // Review line numbers (acmart-tagged.cls L2866-2916). `\ACM@mk@linecount` stacks the
  // numbers in red `\scriptsize` at the `\normalsize` \baselineskip until they cover
  // `\textheight`, plus one; the running head puts that box at `\put(-26,-22)` from its
  // left end (`\ACM@linecountL`) and, in the two-column formats, a second one at
  // `\put(20,-22)` from its right end (`\ACM@linecountR`). They number the page grid, not
  // the text, and the count runs on across pages. `\put` is relative to the running head's
  // baseline, which sits a strut depth above the head box: `\footnotesize`
  // (`\@headfootfont`), but `\normalsize` on page 1 (badge fields). The `\parbox[t]` starts
  // with a `\color` whatsit, so the box's top, not the first baseline, is at -22pt.
  let review-numbers = if review {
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

  let today = datetime.today()
  let timestamp-line(disp-pg, tot-pages) = {
    let sub = if acm-submission-id != none and acm-submission-id != "" {
      [Submission ID: #acm-submission-id. ]
    } else { none }
    let date-str = [#today.display("[year]-[month]-[day]") 00:00.]
    let end-pg = start-page + tot-pages - 1
    [#sub#date-str Page #disp-pg of #(start-page)#sym.dash.en#end-pg.]
  }

  // Page geometry & running headers/footers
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
          align(left, render-badges(badges-left)),
          align(right, render-badges(badges-right)),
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
        let page-label = if acm-article != none {
          if eff-print-folios { [#acm-article:#disp-pg] } else {
            [#acm-article]
          }
        } else if eff-print-folios {
          [#disp-pg]
        } else { none }

        block(height: fmt.head-height, width: 100%, align(bottom, if is-even [
          #page-label#h(1fr)#eff-short-authors
        ] else [
          #eff-short-title#h(1fr)#page-label
        ]))
      }
    },
    footer: context {
      set text(overhang: false)
      let disp-pg = counter(page).get().first()
      let tot-pages = counter(page).final().first() - start-page + 1
      let is-even = calc.rem(disp-pg, 2) == 0
      set text(
        font: main-font,
        size: foot-m.size,
        top-edge: foot-m.top-edge,
        bottom-edge: foot-m.bottom-edge,
      )

      let ts = if timestamp { timestamp-line(disp-pg, tot-pages) } else { none }
      if fmt.journal-bibstrip-or-tog {
        if is-even {
          [#journal-footer-text#h(1fr)#ts]
        } else {
          [#ts#h(1fr)#journal-footer-text]
        }
      } else if eff-print-folios {
        align(center)[#disp-pg]
      }
    },
  )

  if start-page != 1 {
    counter(page).update(start-page)
  }

  // Footnotes, laid out as TeX's footnote insert (see `typography.typ`): `\skip\footins`
  // between body and footnotes, the 4pc `\footnoterule` taking no space, and each note in
  // `\footnotesep` / `\@finalstrut` struts, so notes need no extra gap between them.
  // Page 1 stacks title/author/body notes ABOVE thanks + addresses + copyright.
  let p1-real-notes() = query(footnote).filter(fn => (
    fn.location().page() == 1 and fn.body != acm-p1-anchor
  ))
  set footnote.entry(
    // acmart-tagged.cls L496: `\def\@makefntext{\noindent\@makefnmark}` (amsart indents)
    indent: 0pt,
    clearance: skip-footins,
    gap: 0pt,
    separator: context {
      if (
        here().page() == 1 and p1-bottom != none and p1-real-notes().len() == 0
      ) {
        return none // the page-1 block draws its own full-width rule
      }
      footnote-rule(tex-pt(48)) // 4pc
    },
  )

  // hyperref (`screen`) colours the footnote mark in the text like other internal links.
  show footnote: it => if it.body == acm-p1-anchor { none } else if screen {
    text(fill: ACMPurple, it)
  } else { it }

  show footnote.entry: it => {
    set text(
      fill: black,
      size: foot-m.size,
      top-edge: foot-m.top-edge,
      bottom-edge: foot-m.bottom-edge,
    )
    set par(leading: foot-m.leading, spacing: foot-m.leading)
    context {
      let note = footnote-struts(foot-sz, foot-bs, it)
      if here().page() != 1 or p1-bottom == none {
        return note
      }
      let real-notes = p1-real-notes()
      let is-anchor = (it.note.body == acm-p1-anchor)

      if real-notes.len() == 0 {
        if is-anchor { p1-bottom }
      } else if is-anchor {
        none
      } else if it.note.location() == real-notes.last().location() {
        note
        v(skip-footins)
        p1-bottom
      } else {
        note
      }
    }
  }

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

  // Initialize great-theorems reference & block rules
  show: great-theorems-init

  // Headings (`acmart-tagged.cls` L3184-3256)
  set heading(numbering: "1.1.1")
  // `\@startsection` skips its beforeskip while `\if@nobreak` is set, i.e. directly after
  // another heading (or a run-in `\paragraph` right after a heading): only the previous
  // heading's afterskip separates them. Track that: headings set the state, every
  // paragraph clears it.
  show par: it => {
    it
    acm-after-heading.update(false)
  }
  show heading: it => context {
    let nobreak = acm-after-heading.get()
    let beforeskip(factor) = if nobreak { 0pt } else {
      tex-vspace(norm-m.leading, factor * fmt.norm-bs)
    }
    let num-str = if it.numbering != none {
      [#counter(heading).display(it.numbering)#h(1em)]
    } else {
      none
    }
    let content-box = [#num-str#it.body]

    if it.level == 1 {
      let (sz, bs) = fmt.scale.at(fmt.sec-size)
      let m = baseline-metrics(sz, bs)
      set text(
        font: fmt.sec-font,
        size: m.size,
        weight: fmt.sec-weight,
        top-edge: m.top-edge,
        bottom-edge: m.bottom-edge,
      )
      set par(justify: false, leading: m.leading)
      block(
        above: beforeskip(0.75),
        below: tex-vspace(norm-m.leading, 0.25 * fmt.norm-bs),
        sticky: true,
        content-box,
      )
    } else if it.level == 2 {
      let (sz, bs) = fmt.scale.at(fmt.subsec-size)
      let m = baseline-metrics(sz, bs)
      set text(
        font: fmt.subsec-font,
        size: m.size,
        weight: fmt.subsec-weight,
        top-edge: m.top-edge,
        bottom-edge: m.bottom-edge,
      )
      set par(justify: false, leading: m.leading)
      block(
        above: beforeskip(0.75),
        below: tex-vspace(norm-m.leading, 0.25 * fmt.norm-bs),
        sticky: true,
        content-box,
      )
    } else if it.level == 3 {
      set text(
        font: fmt.subsubsec-font,
        size: norm-m.size,
        style: "italic",
        weight: "regular",
        top-edge: norm-m.top-edge,
        bottom-edge: norm-m.bottom-edge,
      )
      set par(justify: false)
      block(
        above: beforeskip(0.5),
        below: tex-vspace(norm-m.leading, 0.25 * fmt.norm-bs),
        sticky: true,
        [#content-box.],
      )
    } else {
      set text(
        font: main-font,
        size: norm-m.size,
        style: "italic",
        weight: "regular",
      )
      block(
        above: beforeskip(0.5),
        below: tex-vspace(norm-m.leading, 0.25 * fmt.norm-bs),
        sticky: true,
        [#h(fmt.parindent)#it.body.],
      )
    }
    acm-after-heading.update(true)
  }

  // Figures & tables (`acmart-tagged.cls` L853-886). Spacing follows LaTeX's float and
  // caption parameters (natural widths; Typst cannot stretch them):
  //   \textfloatsep = 15pt plus 8pt minus 5pt, \intextsep = 12pt plus 6pt minus 4pt
  //   (amsart.cls L1341-1342), \abovecaptionskip = 12pt (amsart.cls L1412).
  // The caption paragraph opens and closes with a `\strut` of its size; Typst's caption
  // lines only carry `strut-*-ratio` of the font size, so the differences are added.
  // `\floatsep` (12pt between two floats) has no Typst counterpart: stacked floats are
  // separated by the same clearance as float and text.
  let textfloatsep = tex-pt(15)
  let intextsep = tex-pt(12)
  let abovecaptionskip = tex-pt(12)
  let (cap-sz, cap-bs) = fmt.scale.at(fmt.caption-size)
  let cap-strut-extra-height = strut-height-ratio * (cap-bs - cap-sz)
  let cap-strut-extra-depth = strut-depth-ratio * (cap-bs - cap-sz)
  // Caption below the content: skip, then the caption's first baseline at its strut height.
  set figure(
    supplement: fmt.figure-supplement,
    gap: abovecaptionskip + cap-strut-extra-height,
  )
  show figure.where(kind: table): set figure(supplement: "Table")
  // Code figures (`listings`' `lstlisting` with a caption): "Listing N", own counter.
  show figure.where(kind: raw): set figure(supplement: "Listing")
  show figure.where(kind: table): set figure.caption(
    position: fmt.table-caption-position,
  )
  // Caption above (tables): caption.sty swaps the skips (L1109), so the skip follows the
  // caption's last line and its strut depth.
  show figure.where(kind: table): set figure(
    gap: abovecaptionskip + cap-strut-extra-depth,
  )
  // Top floats start at the TeX text top (above Typst's area by `topskip-shift`); the text
  // below starts `\textfloatsep` + `\topskip` under the float, which is `textfloatsep`
  // below the undisplaced float plus the first line's strut height.
  show figure.where(placement: top): set place(
    clearance: textfloatsep,
    dy: -fmt.topskip-shift,
  )
  // Bottom floats end on the TeX text bottom with the caption's strut depth inside the
  // float, i.e. `bottom-lift` above Typst's area bottom (`formats.typ`).
  let bottom-lift = strut-depth-ratio * fmt.norm-size + cap-strut-extra-depth
  show figure.where(placement: bottom): set place(
    clearance: textfloatsep + bottom-lift,
    dy: -bottom-lift,
  )
  show figure.where(placement: none): set block(
    above: intextsep,
    below: intextsep,
  )

  show figure.caption: it => context {
    let (cap-sz, cap-bs) = fmt.scale.at(fmt.caption-size)
    let m = baseline-metrics(cap-sz, cap-bs)
    set text(
      font: fmt.caption-font,
      size: m.size,
      weight: fmt.caption-weight,
      top-edge: m.top-edge,
      bottom-edge: m.bottom-edge,
    )
    set par(leading: m.leading, spacing: m.leading, first-line-indent: 0pt)
    let label = [#it.supplement~#it.counter.display(
        it.numbering,
      )#fmt.caption-sep#h(0.5em)]
    let full = [#label#it.body]
    layout(avail => {
      if measure(full).width <= avail.width {
        align(center, full)
      } else {
        align(left, full)
      }
    })
  }

  // Bibliography (`acmart-tagged.cls` L302-395)
  let bib-style = if citestyle == "acmauthoryear" {
    "csl/ACM-Reference-Format-author-year.csl"
  } else if citestyle == "acmnumeric" {
    "association-for-computing-machinery"
  } else {
    panic(
      "Unknown citestyle '"
        + str(citestyle)
        + "'. Use 'acmnumeric' or 'acmauthoryear'.",
    )
  }
  set bibliography(style: bib-style, title: [References])
  show bibliography: it => {
    with-size(fmt.scale, "footnotesize", {
      set par(first-line-indent: 0pt)
      it
    })
  }

  // Render topmatter (page 1)
  render-topmatter(
    fmt,
    norm,
    title: title,
    subtitle: subtitle,
    title-note: title-note,
    subtitle-note: subtitle-note,
    teaser: teaser,
    abstract: abstract,
    ccs: ccs,
    keywords: keywords,
    print-ccs: print-ccs,
    print-acmref: eff-print-acmref,
    journal: journal,
    conference: eff-conference,
    booktitle: eff-booktitle,
    editors: acm-editors,
    acm-volume: acm-volume,
    acm-number: acm-number,
    acm-article: acm-article,
    acm-month: acm-month,
    acm-year: acm-year,
    acm-doi: acm-doi,
    nonacm: nonacm,
    anonymous: anonymous,
    start-page: start-page,
    with-p1-anchor: p1-bottom != none,
  )

  // Paper body
  body

  // Optional received/revised/accepted dates at end of document (`acmart-tagged.cls` L1751-1754)
  if received-dates != none {
    received(received-dates)
  }
}
