// ACM theorem and proof environments built on `@preview/great-theorems`
// and `@preview/rich-counters`, matching acmart-tagged.cls (v2.12, L3277-3395).

#import "@preview/great-theorems:0.1.2": (
  great-theorems-init, mathblock, proofblock,
)
#import "@preview/rich-counters:0.2.2": rich-counter

// Shared per-section counter (`\newtheorem{theorem}{Theorem}[section]`)
#let acm-theorem-counter = rich-counter(
  identifier: "acm-theorem",
  inherited_levels: 1,
)

#let _acm-plain-block(blocktitle, indent: 10pt) = mathblock(
  blocktitle: blocktitle,
  counter: acm-theorem-counter,
  prefix: count => [#h(indent)#smallcaps[#blocktitle #count.]],
  titlix: title => [(#title)],
  bodyfmt: emph,
  above: 6pt,
  below: 6pt,
)

#let _acm-def-block(blocktitle, indent: 10pt) = mathblock(
  blocktitle: blocktitle,
  counter: acm-theorem-counter,
  prefix: count => [#h(indent)#emph[#blocktitle #count.]],
  titlix: title => [(#title)],
  bodyfmt: body => body,
  above: 6pt,
  below: 6pt,
)

// `acmplain` style environments
#let theorem = _acm-plain-block("Theorem")
#let conjecture = _acm-plain-block("Conjecture")
#let proposition = _acm-plain-block("Proposition")
#let lemma = _acm-plain-block("Lemma")
#let corollary = _acm-plain-block("Corollary")

// `acmdefinition` style environments
#let example = _acm-def-block("Example")
#let definition = _acm-def-block("Definition")

// Proof environment (`\proof` with smallcaps heading + hollow QED square)
#let proof = proofblock(
  blocktitle: "Proof",
  prefix: [#h(10pt)#smallcaps[Proof.]],
  prefix_with_of: of => [#h(10pt)#smallcaps[Proof of #of.]],
  suffix: [#h(1fr)#box(sym.square.stroked)],
  above: 6pt,
  below: 6pt,
)
