// Footnote insert geometry and page-1 bottom block (thanks + Authors' Contact Information
// + copyright/permission) matching acmart-tagged.cls (L496, L713-718, L2129-2154).

#import "authors.typ": render-authors-addresses
#import "data/colors.typ": ACMPurple
#import "data/copyright.typ": render-copyright-block
#import "state.typ": acm-p1-anchor
#import "typography.typ": (
  acm-justification-limits, baseline-metrics, footnote-rule, footnote-struts,
  skip-footins, tex-pt, tex-vspace,
)

/// Build the unified page-1 bottom block (thanks + addresses + copyright/permission).
/// Rendered inside the footnote container after any page-1 footnotes (`STATUS.md`).
#let build-p1-bottom-block(cfg) = {
  let fmt = cfg.fmt
  let (foot-sz, foot-bs) = fmt.scale.footnotesize
  let foot-m = baseline-metrics(foot-sz, foot-bs)

  // Section 1: thanks + Authors' Contact Information
  let addr-parts = ()
  if cfg.thanks != none {
    let t-items = if type(cfg.thanks) == array { cfg.thanks } else {
      (cfg.thanks,)
    }
    for t in t-items {
      addr-parts.push(if cfg.anonymous { [A note.] } else { t })
    }
  }
  if fmt.journal-bibstrip-or-tog and not cfg.anonymous {
    let addrs = render-authors-addresses(cfg.norm)
    if addrs != none {
      addr-parts.push(addrs)
    }
  }

  // Section 2: copyright & permission
  let copy-block = render-copyright-block(
    mode: cfg.copyright,
    cc-type: cfg.cc-type,
    cc-version: cfg.cc-version,
    copyright-year: cfg.copyright-year,
    acm-year: cfg.acm-year,
    acm-month: cfg.acm-month,
    acm-article: cfg.acm-article,
    acm-doi: cfg.acm-doi,
    acm-isbn: cfg.acm-isbn,
    journal: cfg.journal,
    conference: cfg.conference,
    booktitle: cfg.booktitle,
    is-manuscript: fmt.name == "manuscript",
    is-journal-bibstrip: fmt.journal-bibstrip,
    nonacm: cfg.nonacm,
    authorversion: cfg.authorversion,
    authordraft: cfg.authordraft,
    large-size: fmt.scale.large.at(0),
  )

  if addr-parts.len() == 0 and copy-block == none {
    return none
  }

  // Each part is its own footnote in a manyfoot class (acmart-tagged.cls L713-718,
  // L2129-2148): `authorsaddresses` (one footnote per `thanks` and one for the addresses),
  // then `copyrightpermission`. Every class starts with `\skip\footins` and the
  // full-width rule; the first class's skip is the footnote clearance below.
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

/// Apply TeX footnote insert layout and page-1 footnote container stacking.
#let apply-footnotes(cfg, p1-bottom, body) = {
  let (foot-sz, foot-bs) = cfg.fmt.scale.footnotesize
  let foot-m = baseline-metrics(foot-sz, foot-bs)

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
  show footnote: it => if it.body == acm-p1-anchor { none } else if cfg.screen {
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

  body
}
