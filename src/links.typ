// Link, citation, and cross-reference rules matching acmart's hyperref setup.

#import "colors.typ": ACMDarkBlue, ACMPurple

/// Apply link/cite colors (`screen: true` vs `hidelinks`) and number-only `\ref` links.
#let apply-links(screen, body) = {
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
  body
}
