// Pure option resolution for `acmart()` matching acmart-tagged.cls v2.12 interactions.

#import "authors.typ": join-andify, normalize-authors
#import "data/formats.typ": get-format
#import "data/journals.typ": lookup-journal

/// Resolve format, journal, author normalization, and option interactions into a single
/// normalized configuration dictionary passed to page/footnote/topmatter modules.
#let resolve-config(
  format: "acmsmall",
  title: "Title",
  subtitle: none,
  short-title: none,
  title-note: none,
  subtitle-note: none,
  authors: (),
  short-authors: none,
  teaser: none,
  abstract: none,
  ccs: none,
  keywords: none,
  thanks: none,
  received-dates: none,
  acm-journal: none,
  acm-volume: 1,
  acm-number: 1,
  acm-article: none,
  acm-month: 5,
  acm-year: 2023,
  acm-doi: none,
  acm-isbn: none,
  acm-conference: none,
  acm-booktitle: none,
  acm-editors: (),
  acm-submission-id: none,
  start-page: 1,
  badges-left: (),
  badges-right: (),
  copyright: "acmlicensed",
  copyright-year: auto,
  cc-type: "by",
  cc-version: "4.0",
  screen: false,
  anonymous: false,
  review: false,
  nonacm: false,
  authorversion: false,
  authordraft: false,
  timestamp: false,
  print-ccs: true,
  print-acmref: auto,
  print-folios: auto,
  authors-per-row: 0,
  citestyle: "acmnumeric",
) = {
  let fmt = get-format(format)
  let journal = lookup-journal(acm-journal)
  // acmart-tagged.cls L154-157: `authordraft` turns on `timestamp` and `review`.
  let eff-review = review or authordraft
  let eff-timestamp = timestamp or authordraft
  // acmart-tagged.cls L1124 ff.: IMWUT, PACMCGIT, PACMHCI, PACMPL, PACMSE and POMACS
  // always use screen mode.
  let eff-screen = (
    screen or (journal != none and journal.at("screen", default: false))
  )
  let norm = normalize-authors(
    authors,
    anonymous: anonymous,
    submission-id: acm-submission-id,
  )

  let eff-copyright-year = if copyright-year == auto { acm-year } else {
    copyright-year
  }
  let eff-print-acmref = if print-acmref == auto { not nonacm } else {
    print-acmref
  }
  let eff-print-folios = if eff-review { true } else if print-folios == auto {
    fmt.default-folios
  } else { print-folios }
  let eff-short-title = if short-title == none { title } else { short-title }
  let eff-short-authors = if anonymous {
    norm.short-anon
  } else if short-authors != none {
    short-authors
  } else {
    join-andify(norm.flat.map(a => a.name))
  }

  let eff-conference = if acm-conference != none {
    acm-conference
  } else if not fmt.journal {
    (
      shortname: "Conference'17",
      name: "ACM Conference",
      date: "July 2017",
      venue: "Washington, DC, USA",
    )
  } else {
    none
  }
  let eff-booktitle = if acm-booktitle != none {
    acm-booktitle
  } else if eff-conference != none {
    if eff-conference.name == eff-conference.shortname {
      "Proceedings of " + eff-conference.name
    } else {
      (
        "Proceedings of "
          + eff-conference.name
          + " ("
          + eff-conference.shortname
          + ")"
      )
    }
  } else {
    none
  }

  let bib-style = if citestyle == "acmauthoryear" {
    "csl/ACM-Reference-Format-author-year.csl"
  } else if citestyle == "acmnumeric" {
    "association-for-computing-machinery"
  } else {
    panic(
      "Unknown citestyle '"
        + str(citestyle)
        + "'. Use 'acmnumeric' or 'acmauthoryear'.",
    )
  }

  (
    fmt: fmt,
    journal: journal,
    norm: norm,
    title: title,
    subtitle: subtitle,
    short-title: eff-short-title,
    title-note: title-note,
    subtitle-note: subtitle-note,
    short-authors: eff-short-authors,
    teaser: teaser,
    abstract: abstract,
    ccs: ccs,
    keywords: keywords,
    thanks: thanks,
    received-dates: received-dates,
    acm-volume: acm-volume,
    acm-number: acm-number,
    acm-article: acm-article,
    acm-month: acm-month,
    acm-year: acm-year,
    acm-doi: acm-doi,
    acm-isbn: acm-isbn,
    conference: eff-conference,
    booktitle: eff-booktitle,
    editors: acm-editors,
    acm-submission-id: acm-submission-id,
    start-page: start-page,
    badges-left: badges-left,
    badges-right: badges-right,
    copyright: copyright,
    copyright-year: eff-copyright-year,
    cc-type: cc-type,
    cc-version: cc-version,
    screen: eff-screen,
    anonymous: anonymous,
    review: eff-review,
    nonacm: nonacm,
    authorversion: authorversion,
    authordraft: authordraft,
    timestamp: eff-timestamp,
    print-ccs: print-ccs,
    print-acmref: eff-print-acmref,
    print-folios: eff-print-folios,
    authors-per-row: authors-per-row,
    citestyle: citestyle,
    bib-style: bib-style,
  )
}
