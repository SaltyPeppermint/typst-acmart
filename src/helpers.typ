// Public user-facing helpers for ACM articles:
// run-in headings (\subsubsection, \paragraph, \noindentparagraph), skips,
// anonymization (\anon), acknowledgments (acks), received dates, and grants.

#import "data/colors.typ": ACMOrange
#import "state.typ": acm-after-heading, acm-config-state, acm-skips
#import "typography.typ": skips-for, tex-pt

// Legacy compatibility constants
#let parIndentAmount = 10pt
#let parIndent = h(parIndentAmount)

// Format-aware vertical skips (`\smallskip`, `\medskip`, `\bigskip`)
#let smallskip = context v(acm-skips.get().small)
#let mediumskip = context v(acm-skips.get().med)
#let bigskip = context v(acm-skips.get().big)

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

/// Year-only citation helper (`\shortcite`, acmart-tagged.cls L580).
#let shortcite(key, ..args) = cite(key, form: "year", ..args)

/// Appendix show-rule (`\appendix`): switches section numbering to `A`, `A.1`, `A.1.1`
/// and resets heading and theorem counters.
#let appendix(body) = {
  counter(heading).update(0)
  counter(figure.where(kind: "acm-theorem")).update(0)
  set heading(numbering: "A.1.1")
  body
}
