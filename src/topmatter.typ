// Topmatter rendering, author normalization, contact info ordering,
// and page-1 footnote container stacking matching acmart-tagged.cls (v2.12).

#import "typography.typ": (
  acm-justification-limits, baseline-metrics, footnote-rule, footnote-struts,
  sized-text, skip-footins, strut-depth-ratio, strut-height-ratio, tex-vspace,
  with-size,
)
#import "copyright.typ": display-month, format-doi, render-copyright-block

/// Mirror LaTeX `\andify`: "A" (1), "A and B" (2), "A, B, and C" (3+).
#let join-andify(items) = {
  if items.len() == 0 {
    ""
  } else if items.len() == 1 {
    items.at(0)
  } else if items.len() == 2 {
    items.at(0) + " and " + items.at(1)
  } else {
    items.slice(0, -1).join(", ") + ", and " + items.last()
  }
}

#let acm-p1-anchor = metadata("acm-p1-anchor")

/// Normalize author input into groups (for display/addresses) and a flat list (for metadata/bibcitation).
#let normalize-authors(authors, anonymous: false, submission-id: none) = {
  if anonymous {
    let sub = if submission-id != none and submission-id != "" {
      [\ Submission Id: #submission-id]
    } else {
      none
    }
    let anon-label = [Anonymous Author(s)#sub]
    let short-anon = if submission-id != none and submission-id != "" {
      "Anon. Submission Id: " + str(submission-id)
    } else {
      "Anon."
    }
    return (
      groups: ((authors: ((name: anon-label),), affiliations: ()),),
      flat: ((name: "Anonymous Author(s)"),),
      short-anon: short-anon,
    )
  }

  let groups = ()
  let flat = ()

  for item in authors {
    let inner = item.at("authors", default: none)
    if inner != none {
      let group-aff = item.at("affiliation", default: item.at(
        "affiliations",
        default: (),
      ))
      let affs = if type(group-aff) == array { group-aff } else if (
        group-aff != none
      ) { (group-aff,) } else { () }
      let members = ()
      for a in inner {
        assert("name" in a, message: "Each author must specify a 'name'")
        let merged = a
        if (
          "affiliation" not in merged
            and "affiliations" not in merged
            and affs.len() > 0
        ) {
          merged.insert("affiliation", affs)
        }
        members.push(merged)
        flat.push(merged)
      }
      groups.push((authors: members, affiliations: affs, grouped: true))
    } else {
      assert("name" in item, message: "Each author must specify a 'name'")
      let raw-aff = item.at("affiliation", default: item.at(
        "affiliations",
        default: none,
      ))
      let affs = if type(raw-aff) == array { raw-aff } else if raw-aff != none {
        (raw-aff,)
      } else { () }
      flat.push(item)
      groups.push((authors: (item,), affiliations: affs, grouped: false))
    }
  }

  (groups: groups, flat: flat, short-anon: none)
}

#let format-orcid-name(author) = {
  let orcid = author.at("orcid", default: none)
  if orcid == none {
    [#author.name]
  } else if type(orcid) == str and orcid.starts-with("http") {
    link(orcid)[#author.name]
  } else {
    link("https://orcid.org/" + str(orcid))[#author.name]
  }
}

/// Format an affiliation for the title author line.
/// In journal formats (acmart-tagged.cls L2487-2497), only institution & country appear;
/// streetaddress and postcode are always ignored in v2.12.
#let format-title-affiliation(aff, is-journal: true) = {
  let parts = ()
  if is-journal {
    if aff.at("institution", default: none) != none {
      parts.push(aff.institution)
    }
    if aff.at("country", default: none) != none { parts.push(aff.country) }
  } else {
    for key in (
      "position",
      "institution",
      "department",
      "city",
      "state",
      "country",
    ) {
      let v = aff.at(key, default: none)
      if v != none and v != "" { parts.push(v) }
    }
  }
  parts.join(", ")
}

/// Format an affiliation for Authors' Contact Information (`@mkauthorsaddresses`, L2748-2764).
/// Ignores streetaddress, postcode, and position per v2.12.
#let format-contact-affiliation(aff) = {
  let parts = ()
  for key in ("institution", "department", "city", "state", "country") {
    let v = aff.at(key, default: none)
    if v != none and v != "" { parts.push(v) }
  }
  parts.join(", ")
}

/// Build the Authors' Contact Information line preserving each author dict's key order
/// (`affiliation` vs `email`) to match LaTeX's sequential `\addresses` token list (`STATUS.md`).
#let render-authors-addresses(norm) = {
  let entries = ()
  for g in norm.groups {
    if g.grouped {
      let names-str = g.authors.map(format-orcid-name).join("; ")
      let aff-str = g
        .affiliations
        .map(format-contact-affiliation)
        .filter(s => s != "")
        .join(" and ")
      let segs = (names-str,)
      if aff-str != "" { segs.push(aff-str) }
      // Check if any member in the group provided email(s)
      for a in g.authors {
        let em = a.at("email", default: none)
        if em != none {
          let ems = if type(em) == array { em } else { (em,) }
          for e in ems { segs.push([#e]) }
        }
      }
      entries.push(segs.join(", "))
    } else {
      let a = g.authors.first()
      let segs = (format-orcid-name(a),)
      for (k, v) in a.pairs() {
        if (k == "affiliation" or k == "affiliations") and v != none {
          let affs = if type(v) == array { v } else { (v,) }
          let formatted = affs
            .map(format-contact-affiliation)
            .filter(s => s != "")
            .join(" and ")
          if formatted != "" { segs.push(formatted) }
        } else if (k == "email" or k == "emails") and v != none {
          let ems = if type(v) == array { v } else { (v,) }
          for e in ems { segs.push([#e]) }
        }
      }
      let extra = a.at("additional-affiliation", default: none)
      if extra != none {
        let f = format-contact-affiliation(extra)
        if f != "" { segs.push([Also with #f]) }
      }
      entries.push(segs.join(", "))
    }
  }

  if entries.len() == 0 {
    return none
  }

  let prefix = if norm.flat.len() == 1 {
    [Author's Contact Information: ]
  } else {
    [Authors' Contact Information: ]
  }
  [#prefix#entries.join("; ").]
}

/// Emit author/title/subtitle notes inside the topmatter using fnsymbol numbering.
#let render-author-note-marks(author, anonymous: false) = {
  if anonymous { return none }
  let res = ()
  let note = author.at("note", default: none)
  if note != none {
    let notes = if type(note) == array { note } else { (note,) }
    for n in notes {
      res.push(footnote(numbering: "*", n))
    }
  }
  let mark = author.at("notemark", default: none)
  if mark != none {
    res.push(super(numbering("*", mark)))
  }
  let add-aff = author.at("additional-affiliation", default: none)
  if add-aff != none {
    let aff-text = format-contact-affiliation(add-aff)
    if aff-text != "" {
      res.push(footnote(numbering: "*")[Also with #aff-text.])
    }
  }
  if res.len() > 0 { res.join() } else { none }
}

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

/// Build the unified page-1 bottom block (thanks + addresses + copyright/permission).
/// Rendered inside the footnote container after any page-1 footnotes (`STATUS.md`).
#let build-p1-bottom-block(
  fmt,
  norm,
  journal: none,
  thanks: none,
  copyright: "acmlicensed",
  copyright-year: 2023,
  cc-type: "by",
  cc-version: "4.0",
  acm-year: 2023,
  acm-month: 5,
  acm-article: none,
  acm-doi: none,
  acm-isbn: none,
  conference: none,
  booktitle: none,
  nonacm: false,
  authorversion: false,
  authordraft: false,
  anonymous: false,
) = {
  let foot-sz = fmt.scale.footnotesize.at(0)
  let foot-bs = fmt.scale.footnotesize.at(1)
  let foot-m = baseline-metrics(foot-sz, foot-bs)

  // Section 1: thanks + Authors' Contact Information
  let addr-parts = ()
  if thanks != none {
    let t-items = if type(thanks) == array { thanks } else { (thanks,) }
    for t in t-items {
      addr-parts.push(if anonymous { [A note.] } else { t })
    }
  }
  if fmt.journal-bibstrip-or-tog and not anonymous {
    let addrs = render-authors-addresses(norm)
    if addrs != none {
      addr-parts.push(addrs)
    }
  }

  // Section 2: copyright & permission
  let copy-block = render-copyright-block(
    mode: copyright,
    cc-type: cc-type,
    cc-version: cc-version,
    copyright-year: copyright-year,
    acm-year: acm-year,
    acm-month: acm-month,
    acm-article: acm-article,
    acm-doi: acm-doi,
    acm-isbn: acm-isbn,
    journal: journal,
    conference: conference,
    booktitle: booktitle,
    is-manuscript: fmt.name == "manuscript",
    is-journal-bibstrip: fmt.journal-bibstrip,
    nonacm: nonacm,
    authorversion: authorversion,
    authordraft: authordraft,
    large-size: fmt.scale.large.at(0),
  )

  if addr-parts.len() == 0 and copy-block == none {
    return none
  }

  // Each part is its own footnote in a manyfoot class (acmart-tagged.cls L713-718,
  // L2129-2148): `authorsaddresses` (one footnote per `thanks` and one for the addresses),
  // then `copyrightpermission`. Every class starts with `\skip\footins` and the
  // full-width rule; the first class's skip is the footnote clearance (`template.typ`).
  let sections = ()
  if addr-parts.len() > 0 { sections.push(addr-parts) }
  if copy-block != none { sections.push((copy-block,)) }

  context block(width: 100%, above: 0pt, below: 0pt, {
    set text(
      size: foot-m.size,
      top-edge: foot-m.top-edge,
      bottom-edge: foot-m.bottom-edge,
      fill: black,
    )
    set par(
      justify: true,
      first-line-indent: 0pt,
      leading: foot-m.leading,
      // `\parskip0.1\baselineskip` inside the copyright footnote (L2154).
      spacing: tex-vspace(foot-m.leading, 0.1 * foot-bs),
      justification-limits: acm-justification-limits,
    )
    for (i, footnotes) in sections.enumerate() {
      if i > 0 { v(skip-footins) }
      footnote-rule(100%)
      for fn in footnotes {
        footnote-struts(foot-sz, foot-bs, block(above: 0pt, below: 0pt, fn))
      }
    }
  })
}

/// Render the topmatter (title, subtitle, authors, teaser, abstract, CCS, keywords, ACM Ref).
#let render-topmatter(
  fmt,
  norm,
  title: "Title",
  subtitle: none,
  title-note: none,
  subtitle-note: none,
  teaser: none,
  abstract: none,
  ccs: none,
  keywords: none,
  print-ccs: true,
  print-acmref: true,
  journal: none,
  conference: none,
  booktitle: none,
  editors: (),
  acm-volume: 1,
  acm-number: 1,
  acm-article: none,
  acm-month: 5,
  acm-year: 2023,
  acm-doi: none,
  nonacm: false,
  anonymous: false,
  start-page: 1,
  with-p1-anchor: false,
) = {
  let sk = fmt.skips
  let (title-sz, title-bs) = fmt.scale.at(fmt.title-size)
  let title-m = baseline-metrics(title-sz, title-bs)
  let (auth-sz, auth-bs) = fmt.scale.at(fmt.author-size)
  let auth-m = baseline-metrics(auth-sz, auth-bs)
  let (small-sz, small-bs) = fmt.scale.small
  let small-m = baseline-metrics(small-sz, small-bs)
  let (norm-sz, norm-bs) = fmt.scale.normalsize
  let norm-m = baseline-metrics(norm-sz, norm-bs)

  // The text area starts `fmt.topskip-shift` below TeX's (see `formats.typ`), which puts
  // ordinary first lines at `\topskip`. TeX places the first baseline at
  // max(\topskip, line height), and the title line is taller than `\topskip`, so undo the
  // part of the shift that TeX would not apply.
  let title-height = strut-height-ratio * title-sz
  let title-pullup = (
    fmt.topskip-shift + title-height - calc.max(fmt.topskip, title-height)
  )
  v(-title-pullup)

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

    // Title + Subtitle (`@mktitle@i` for single-column formats)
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
          [#title#if title-note != none {
              let msg = if anonymous { [Title note] } else { title-note }
              footnote(numbering: "*", msg)
            }]
        },
      )
      if subtitle != none {
        parbreak()
        with-size(
          fmt.scale,
          "normalsize",
          font: fmt.affiliation-font,
          weight: "regular",
          {
            set par(justify: false, first-line-indent: 0pt)
            [#subtitle#if subtitle-note != none {
                let msg = if anonymous { [Subtitle note] } else {
                  subtitle-note
                }
                footnote(numbering: "*", msg)
              }]
          },
        )
      }
    })

    // Authors + Affiliations (`@mkauthors@i` for single-column formats)
    block(width: 100%, above: 0pt, below: authors-below, {
      let display-author(a) = {
        let name-content = sized-text(
          fmt.scale,
          fmt.author-size,
          font: fmt.author-font,
          {
            upper(if anonymous { a.name } else { format-orcid-name(a) })
          },
        )
        [#name-content#render-author-note-marks(a, anonymous: anonymous)]
      }

      set text(top-edge: auth-m.top-edge, bottom-edge: auth-m.bottom-edge)
      set par(
        justify: true,
        first-line-indent: 0pt,
        leading: auth-m.leading,
        spacing: 0pt,
      )

      let lines = ()
      for g in norm.groups {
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

  // Reset footnote counter before body footnotes (`\setcounter{footnote}{0}` in \maketitle)
  counter(footnote).update(0)

  // Optional teaser figure (`@mkteasers`)
  if teaser != none {
    block(
      width: 100%,
      above: tex-vspace(small-m.leading, sk.big),
      below: tex-vspace(small-m.leading, sk.med),
      teaser,
    )
  }

  // Abstract (`@mkabstract`: `\small`, first paragraph unindented, subsequent indented)
  if abstract != none {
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
      abstract
    })
  }

  // CCS Concepts (`@specialsection{CCS Concepts}`)
  if print-ccs and ccs != none and ccs.len() > 0 {
    block(width: 100%, above: tex-vspace(small-m.leading, sk.med), below: 0pt, {
      with-size(fmt.scale, "small", {
        set par(justify: true, first-line-indent: 0pt)
        [CCS Concepts: #render-ccs(ccs)]
      })
    })
  }

  // Keywords (`@specialsection{\keywordsname}`)
  if keywords != none and keywords.len() > 0 {
    let kw-label = if fmt.journal { "Additional Key Words and Phrases:" } else {
      "Keywords:"
    }
    let kw-body = if type(keywords) == array { keywords.join(", ") } else {
      keywords
    }
    block(width: 100%, above: tex-vspace(small-m.leading, sk.med), below: 0pt, {
      with-size(fmt.scale, "small", {
        set par(justify: true, first-line-indent: 0pt)
        [#kw-label #kw-body]
      })
    })
  }

  // ACM Reference Format (`@mkbibcitation`)
  if print-acmref {
    block(width: 100%, above: tex-vspace(small-m.leading, sk.med), below: 0pt, {
      with-size(fmt.scale, "small", {
        set par(justify: true, first-line-indent: 0pt)
        strong[ACM Reference Format:]
        linebreak()
        context {
          let author-names = join-andify(norm.flat.map(a => a.name))
          let full-title = if subtitle != none { [#title: #subtitle.] } else {
            [#title.]
          }
          let venue-part = if nonacm {
            none
          } else if fmt.journal-bibstrip {
            let j-short = if journal != none { journal.short } else { "" }
            let art-str = if acm-article != none {
              [, Article #acm-article]
            } else { none }
            let tot = counter(page).final().first() - start-page + 1
            let pages-word = if tot == 1 { "page" } else { "pages" }
            let pub-date = [#display-month(acm-month) #acm-year]
            [ #emph(j-short) #acm-volume, #acm-number#art-str (#pub-date), #link((page: tot, x: 0pt, y: 0pt))[#tot] #pages-word.]
          } else {
            let tot = counter(page).final().first() - start-page + 1
            let pages-word = if tot == 1 { "page" } else { "pages" }
            let bt = if booktitle != none { booktitle } else { "" }
            let art-str = if acm-article != none {
              [, Article #acm-article]
            } else { none }
            [ In #emph(bt). ACM, New York, NY, USA#art-str, #tot #pages-word.]
          }
          let doi-part = if acm-doi != none and acm-doi != "" {
            [ #format-doi(acm-doi)]
          } else { none }
          [#author-names. #acm-year. #full-title#venue-part#doi-part]
        }
      })
    })
  }

  // End of topmatter (`\@printendtopmatter`: `\par\bigskip`)
  v(tex-vspace(norm-m.leading, sk.big), weak: true)
}
