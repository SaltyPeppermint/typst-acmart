// Native Typst ACM theorem and proof environments matching acmart-tagged.cls (v2.12, L3277-3395).
// No external @preview dependencies.

/// Shared per-section theorem counter (`\newtheorem{theorem}{Theorem}[section]`).
#let acm-theorem-counter = counter(figure.where(kind: "acm-theorem"))

/// Format a theorem number at `loc` as `<section>.<n>` (or `<n>` before Section 1).
/// Uses the nearest preceding level-1 heading's numbering so appendices format as `A.1`.
#let format-theorem-number(loc) = {
  let sec = counter(heading).at(loc).at(0, default: 0)
  let thm = acm-theorem-counter.at(loc).first()
  if sec > 0 {
    let prev-secs = query(selector(heading.where(level: 1)).before(loc))
    let sec-fmt = if (
      prev-secs.len() > 0 and prev-secs.last().numbering != none
    ) {
      prev-secs.last().numbering
    } else {
      "1"
    }
    numbering(sec-fmt, sec) + "." + str(thm)
  } else {
    str(thm)
  }
}

/// Apply theorem figure rendering and per-section counter reset.
#let apply-theorems(body) = {
  // Reset theorem counter at each level-1 section (`[section]`).
  show heading.where(level: 1): it => {
    acm-theorem-counter.update(0)
    it
  }
  // Render theorem figures inline as left-aligned blocks without figure chrome.
  show figure.where(kind: "acm-theorem"): it => {
    set align(left)
    it.body
  }
  body
}

#let _acm-theorem-block(
  blocktitle,
  head-fmt,
  body-fmt,
  indent: 10pt,
) = (title: none, body) => figure(
  kind: "acm-theorem",
  supplement: blocktitle,
  numbering: "1",
  outlined: false,
  block(
    width: 100%,
    above: 6pt,
    below: 6pt,
    breakable: true,
    context {
      let num = format-theorem-number(here())
      let title-part = if title != none { [ (#title)] } else { none }
      set par(first-line-indent: 0pt)
      [#h(indent)#head-fmt[#blocktitle #num#title-part.] #body-fmt(body)]
    },
  ),
)

// `acmplain` style environments
#let theorem = _acm-theorem-block("Theorem", smallcaps, emph)
#let conjecture = _acm-theorem-block("Conjecture", smallcaps, emph)
#let proposition = _acm-theorem-block("Proposition", smallcaps, emph)
#let lemma = _acm-theorem-block("Lemma", smallcaps, emph)
#let corollary = _acm-theorem-block("Corollary", smallcaps, emph)

// `acmdefinition` style environments
#let example = _acm-theorem-block("Example", emph, x => x)
#let definition = _acm-theorem-block("Definition", emph, x => x)

/// Proof environment (`\proof` with smallcaps heading + hollow QED square).
#let proof(title: none, of: none, body) = block(
  width: 100%,
  above: 6pt,
  below: 6pt,
  breakable: true,
  {
    let head = if of != none {
      smallcaps[Proof of #of.]
    } else if title != none {
      smallcaps[#title.]
    } else {
      smallcaps[Proof.]
    }
    set par(first-line-indent: 0pt)
    [#h(10pt)#head #body#h(1fr)#box(sym.square.stroked)]
  },
)
