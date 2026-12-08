// Copyright, permission text, and bibstrip generation matching
// acmart-primary/acmart-tagged.cls (v2.12, lines 1833-2205).

#import "../typography.typ": strut-height-ratio

#let display-month(month) = {
  assert(
    month >= 1 and month <= 12,
    message: "acmMonth must be between 1 and 12",
  )
  datetime(year: 2000, month: month, day: 1).display("[month repr:long]")
}

#let format-doi(doi) = {
  let url = "https://doi.org/" + str(doi)
  link(url, text(url))
}

#let copyright-modes = (
  "none": (print-permission: false, print-copyright: false),
  "acmcopyright": (print-permission: true, print-copyright: true),
  "acmlicensed": (print-permission: true, print-copyright: true),
  "rightsretained": (print-permission: true, print-copyright: true),
  "usgov": (print-permission: true, print-copyright: false),
  "usgovmixed": (print-permission: true, print-copyright: true),
  "cagov": (print-permission: true, print-copyright: true),
  "cagovmixed": (print-permission: true, print-copyright: true),
  "licensedusgovmixed": (print-permission: true, print-copyright: true),
  "licensedcagov": (print-permission: true, print-copyright: true),
  "licensedcagovmixed": (print-permission: true, print-copyright: true),
  "othergov": (print-permission: true, print-copyright: true),
  "licensedothergov": (print-permission: true, print-copyright: true),
  "iw3c2w3": (print-permission: true, print-copyright: true),
  "iw3c2w3g": (print-permission: true, print-copyright: true),
  "cc": (print-permission: true, print-copyright: true),
)

#let copyright-owner(mode) = {
  if mode == "none" or mode == "usgov" {
    none
  } else if mode == "acmcopyright" {
    [ACM.]
  } else if (
    mode
      in (
        "acmlicensed",
        "licensedusgovmixed",
        "licensedcagovmixed",
        "licensedothergov",
      )
  ) {
    [Copyright held by the owner/author(s). Publication rights licensed to ACM.]
  } else if (
    mode
      in (
        "rightsretained",
        "usgovmixed",
        "cagovmixed",
        "licensedcagov",
        "othergov",
        "cc",
      )
  ) {
    [Copyright held by the owner/author(s).]
  } else if mode == "cagov" {
    [Copyright Crown in Right of Canada.]
  } else if mode == "iw3c2w3" {
    [IW3C2 (International World Wide Web Conference Committee), published under Creative Commons CC-BY~4.0 License.]
  } else if mode == "iw3c2w3g" {
    [IW3C2 (International World Wide Web Conference Committee), published under Creative Commons CC-BY-NC-ND~4.0 License.]
  } else {
    panic("Unknown copyright mode: " + str(mode))
  }
}

#let cc-description(cc-type, cc-version) = {
  let url = if cc-type == "zero" {
    "https://creativecommons.org/publicdomain/zero/1.0"
  } else {
    "https://creativecommons.org/licenses/" + cc-type + "/" + str(cc-version)
  }
  let name = if cc-type == "zero" {
    "CC0 1.0 Universal"
  } else {
    let kind = if cc-type == "by" {
      "Attribution"
    } else if cc-type == "by-sa" {
      "Attribution-ShareAlike"
    } else if cc-type == "by-nd" {
      "Attribution-NoDerivatives"
    } else if cc-type == "by-nc" {
      "Attribution-NonCommercial"
    } else if cc-type == "by-nc-sa" {
      "Attribution-NonCommercial-ShareAlike"
    } else if cc-type == "by-nc-nd" {
      "Attribution-NonCommercial-NoDerivatives"
    } else {
      panic("Unknown cc-type: " + str(cc-type))
    }
    let ver = if str(cc-version) == "4.0" {
      "4.0 International"
    } else {
      "3.0 Unported"
    }
    kind + "~" + ver
  }
  (
    url: url,
    text: "This work is licensed under a Creative Commons "
      + name
      + " License.",
  )
}

#let copyright-permission(mode, cc-type: "by", cc-version: "4.0") = {
  let base-grant = [Permission to make digital or hard copies of all or part of this work for personal or classroom use is granted without fee provided that copies are not made or distributed for profit or commercial advantage and that copies bear this notice and the full citation on the first page.]

  if mode == "none" {
    none
  } else if mode == "acmcopyright" {
    [#base-grant Copyrights for components of this work owned by others than ACM must be honored. Abstracting with credit is permitted. To copy otherwise, or republish, to post on servers or to redistribute to lists, requires prior specific permission and#h(0.5pt)/or a fee. Request permissions from permissions\@acm.org.]
  } else if mode == "acmlicensed" {
    [#base-grant Copyrights for components of this work owned by others than the author(s) must be honored. Abstracting with credit is permitted. To copy otherwise, or republish, to post on servers or to redistribute to lists, requires prior specific permission and#h(0.5pt)/or a fee. Request permissions from permissions\@acm.org.]
  } else if mode == "rightsretained" {
    [#base-grant Copyrights for third-party components of this work must be honored. For all other uses, contact the owner#h(0.5pt)/author(s).]
  } else if mode == "usgov" {
    [This paper is authored by an employee(s) of the United States Government and is in the public domain. Non-exclusive copying or redistribution is allowed, provided that the article citation is given and the authors and agency are clearly identified as its source. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "usgovmixed" {
    [ACM acknowledges that this contribution was authored or co-authored by an employee, contractor, or affiliate of the United States government. As such, the United States government retains a nonexclusive, royalty-free right to publish or reproduce this article, or to allow others to do so, for government purposes only. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "cagov" or mode == "licensedcagov" {
    [This article was authored by employees of the Government of Canada. As such, the Canadian government retains all interest in the copyright to this work and grants to ACM a nonexclusive, royalty-free right to publish or reproduce this article, or to allow others to do so, provided that clear attribution is given both to the authors and the Canadian government agency employing them. Permission to make digital or hard copies for personal or classroom use is granted. Copies must bear this notice and the full citation on the first page. Copyrights for components of this work owned by others than the Canadian Government must be honored. To copy otherwise, distribute, republish, or post, requires prior specific permission and/or a fee. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "cagovmixed" {
    [ACM acknowledges that this contribution was co-authored by an affiliate of the national government of Canada. As such, the Crown in Right of Canada retains an equal interest in the copyright. Reprints must include clear attribution to ACM and the author’s government agency affiliation. Permission to make digital or hard copies for personal or classroom use is granted. Copies must bear this notice and the full citation on the first page. Copyrights for components of this work owned by others than ACM must be honored. To copy otherwise, distribute, republish, or post, requires prior specific permission and/or a fee. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "licensedusgovmixed" {
    [Publication rights licensed to ACM. ACM acknowledges that this contribution was authored or co-authored by an employee, contractor or affiliate of the United States government. As such, the Government retains a nonexclusive, royalty-free right to publish or reproduce this article, or to allow others to do so, for Government purposes only. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "licensedcagovmixed" {
    [Publication rights licensed to ACM. ACM acknowledges that this contribution was authored or co-authored by an employee, contractor or affiliate of the national government of Canada. As such, the Government retains a nonexclusive, royalty-free right to publish or reproduce this article, or to allow others to do so, for Government purposes only. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "othergov" {
    [ACM acknowledges that this contribution was authored or co-authored by an employee, contractor or affiliate of a national government. As such, the Government retains a nonexclusive, royalty-free right to publish or reproduce this article, or to allow others to do so, for Government purposes only. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "licensedothergov" {
    [Publication rights licensed to ACM. ACM acknowledges that this contribution was authored or co-authored by an employee, contractor or affiliate of a national government. As such, the Government retains a nonexclusive, royalty-free right to publish or reproduce this article, or to allow others to do so, for Government purposes only. Request permissions from owner#h(0.5pt)/author(s).]
  } else if mode == "iw3c2w3" {
    [This paper is published under the Creative Commons Attribution~4.0 International (CC-BY~4.0) license. Authors reserve their rights to disseminate the work on their personal and corporate Web sites with the appropriate attribution.]
  } else if mode == "iw3c2w3g" {
    [This paper is published under the Creative Commons Attribution-NonCommercial-NoDerivs~4.0 International (CC-BY-NC-ND~4.0) license. Authors reserve their rights to disseminate the work on their personal and corporate Web sites with the appropriate attribution.]
  } else if mode == "cc" {
    let info = cc-description(cc-type, cc-version)
    link(info.url)[#info.text]
  } else {
    panic("Unknown copyright mode: " + str(mode))
  }
}

/// Render the bottom copyright & permission block matching acmart-tagged.cls L2142-2204.
#let render-copyright-block(
  mode: "acmlicensed",
  cc-type: "by",
  cc-version: "4.0",
  copyright-year: 2023,
  acm-year: 2023,
  acm-month: 5,
  acm-article: none,
  acm-doi: none,
  acm-isbn: none,
  journal: none,
  conference: none,
  booktitle: none,
  is-manuscript: false,
  is-journal-bibstrip: true,
  nonacm: false,
  authorversion: false,
  authordraft: false,
  // `\large` of the format, for the `authordraft` overlay
  large-size: 10.95pt,
) = {
  let effective-mode = if mode == none { "none" } else { mode }
  assert(
    effective-mode in copyright-modes,
    message: "Invalid copyright mode: " + str(effective-mode),
  )

  if nonacm {
    if effective-mode == "cc" {
      return copyright-permission(
        "cc",
        cc-type: cc-type,
        cc-version: cc-version,
      )
    }
    return none
  }

  let flags = copyright-modes.at(effective-mode)
  let parts = ()

  if not authorversion and flags.print-permission {
    let perm = copyright-permission(
      effective-mode,
      cc-type: cc-type,
      cc-version: cc-version,
    )
    if perm != none { parts.push(perm) }
  }

  if not is-manuscript and not is-journal-bibstrip and conference != none {
    parts.push(emph[#conference.shortname, #conference.venue])
  }

  let biblines = ()
  if flags.print-copyright {
    let owner = copyright-owner(effective-mode)
    biblines.push([#sym.copyright #copyright-year #owner])
  } else if copyright-year != none {
    biblines.push([#copyright-year.])
  }

  if is-manuscript {
    biblines.push([Manuscript submitted to ACM])
  } else if authorversion {
    let venue-name = if is-journal-bibstrip {
      if journal != none { journal.name } else { "" }
    } else {
      if booktitle != none { booktitle } else { "" }
    }
    let doi-part = if acm-doi != none and acm-doi != "" {
      [, #format-doi(acm-doi).]
    } else { [.] }
    biblines.push([
      This is the author's version of the work. It is posted here for
      your personal use. Not for redistribution. The definitive Version
      of Record was published in #emph(venue-name)#doi-part
    ])
  } else {
    if is-journal-bibstrip {
      let issn = if journal != none { journal.issn-electronic } else {
        "XXXX-XXXX"
      }
      let art = if acm-article != none { [-ART#acm-article] } else { [-ART] }
      biblines.push([ACM #issn/#acm-year/#acm-month#art])
    } else if acm-isbn != none and acm-isbn != "" {
      biblines.push([ACM ISBN #acm-isbn])
    }
    if acm-doi != none and acm-doi != "" {
      biblines.push(format-doi(acm-doi))
    }
  }

  if biblines.len() > 0 {
    parts.push(biblines.join(linebreak()))
  }

  if parts.len() == 0 {
    return none
  }

  let body = parts.join(parbreak())
  if authordraft {
    // acmart-tagged.cls L2149-2152: `\raisebox{-2ex}[\z@][\z@]{\makebox[0pt][l]{\large
    // \bfseries ...}}` at the start of the (footnote-size) permission text, which is then
    // set in `\color[gray]{0.9}`: the overlay's baseline is 2ex below the first one.
    context {
      let first-baseline = strut-height-ratio * 1em.to-absolute()
      let ex = measure(text(
        top-edge: "x-height",
        bottom-edge: "baseline",
        "x",
      )).height
      place(top + left, dy: first-baseline + 2 * ex, text(
        size: large-size,
        weight: "bold",
        top-edge: "baseline",
        bottom-edge: "baseline",
      )[Unpublished working draft. Not for distribution.])
      text(fill: luma(90%), body)
    }
  } else {
    body
  }
}
