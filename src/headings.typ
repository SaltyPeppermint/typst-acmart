// Section heading rules (`acmart-tagged.cls` L3184-3256) and `\if@nobreak` tracking.

#import "state.typ": acm-after-heading
#import "typography.typ": baseline-metrics, main-font, tex-vspace

/// Apply ACM heading styling and paragraph-after-heading (`\if@nobreak`) tracking.
#let apply-headings(fmt, norm-m, body) = {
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
  body
}
