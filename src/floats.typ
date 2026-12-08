// Figures, tables, code listings, float clearances, and captions (`acmart-tagged.cls` L853-886).

#import "typography.typ": (
  baseline-metrics, strut-depth-ratio, strut-height-ratio, tex-pt,
)

/// Apply ACM figure/table/listing placement and caption rules.
#let apply-floats(fmt, body) = {
  // Spacing follows LaTeX's float and caption parameters (natural widths; Typst cannot
  // stretch them):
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
  body
}
