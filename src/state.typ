// Shared reactive state and sentinel metadata for typst-acmart.

#import "typography.typ": sf-font, skips-for, tex-pt

/// Runtime configuration populated by `acmart()` for user helpers (`acks`, `anon`,
/// `paragraph`, `subsubsection`, `received`).
#let acm-config-state = state("acm-config", (
  anonymous: false,
  parindent: 10pt,
  norm-bs: 12pt,
  norm-size: 10pt,
  subsubsec-font: sf-font,
  acks-name: "Acknowledgments",
))

/// Whether the last block-level element was a heading (`\if@nobreak`); used by
/// `headings.typ` and run-in heading helpers.
#let acm-after-heading = state("acm-after-heading", false)

/// The active format's `\bigskip`/`\medskip`/`\smallskip` skips; set by `acmart()`.
#let acm-skips = state("acm-skips", skips-for(tex-pt(12)))

/// Sentinel payload for the hidden page-1 footnote anchor that reserves the footnote
/// container for `thanks` + Authors' Contact Information + copyright/permission.
#let acm-p1-anchor = metadata("acm-p1-anchor")
