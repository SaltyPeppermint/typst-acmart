// Link, citation, and cross-reference rules matching acmart's hyperref setup.

#import "data/colors.typ": ACMDarkBlue, ACMPurple
#import "theorems.typ": format-theorem-number

/// Apply link/cite colors (`screen: true` vs `hidelinks`), `url-font` on external URLs,
/// and number-only `\ref` links.
#let apply-links(screen, url-font, body) = {
  show link: it => {
    if type(it.dest) == str {
      // `\urlstyle` applies `url-font` to bare URLs, not `\href{url}{styled text}` (e.g. ORCID author names).
      let is-bare-url = it.body == [#it.dest]
      if is-bare-url {
        set text(font: url-font)
        if screen {
          set text(fill: ACMDarkBlue)
          it
        } else {
          it
        }
      } else if screen {
        set text(fill: ACMDarkBlue)
        it
      } else {
        it
      }
    } else if screen {
      set text(fill: ACMPurple)
      it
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
  // figures, theorems, and equations that way; leave citations alone.
  show ref: it => {
    let el = it.element
    let rebuild = (
      el != none
        and el.func() in (heading, figure, math.equation)
        and el.numbering != none
    )
    if not rebuild { return it }
    let num = if el.func() == figure and el.kind == "acm-theorem" {
      format-theorem-number(el.location())
    } else {
      let key = if el.func() == figure { figure.where(kind: el.kind) } else {
        el.func()
      }
      numbering(el.numbering, ..counter(key).at(el.location()))
    }
    let num-link = link(el.location(), num)
    let supplement = if it.supplement == auto { el.supplement } else if (
      type(it.supplement) == function
    ) { (it.supplement)(el) } else { it.supplement }
    if supplement == none or supplement == [] { num-link } else {
      [#supplement~#num-link]
    }
  }
  body
}
