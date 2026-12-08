// Author normalization, ORCID/affiliation formatting, and Authors' Contact Information
// matching acmart-tagged.cls (v2.12).

/// Mirror LaTeX `\andify`: "A" (1), "A and B" (2), "A, B, and C" (3+).
#let join-andify(items) = {
  if items.len() == 0 {
    ""
  } else if items.len() == 1 {
    items.at(0)
  } else if items.len() == 2 {
    items.at(0) + " and " + items.at(1)
  } else {
    items.slice(0, -1).join(", ") + ", and " + items.last()
  }
}

/// Normalize author input into groups (for display/addresses) and a flat list (for metadata/bibcitation).
#let normalize-authors(authors, anonymous: false, submission-id: none) = {
  if anonymous {
    let sub = if submission-id != none and submission-id != "" {
      [\ Submission Id: #submission-id]
    } else {
      none
    }
    let anon-label = [Anonymous Author(s)#sub]
    let short-anon = if submission-id != none and submission-id != "" {
      "Anon. Submission Id: " + str(submission-id)
    } else {
      "Anon."
    }
    return (
      groups: ((authors: ((name: anon-label),), affiliations: ()),),
      flat: ((name: "Anonymous Author(s)"),),
      short-anon: short-anon,
    )
  }

  let groups = ()
  let flat = ()

  for item in authors {
    let inner = item.at("authors", default: none)
    if inner != none {
      let group-aff = item.at("affiliation", default: item.at(
        "affiliations",
        default: (),
      ))
      let affs = if type(group-aff) == array { group-aff } else if (
        group-aff != none
      ) { (group-aff,) } else { () }
      let members = ()
      for a in inner {
        assert("name" in a, message: "Each author must specify a 'name'")
        let merged = a
        if (
          "affiliation" not in merged
            and "affiliations" not in merged
            and affs.len() > 0
        ) {
          merged.insert("affiliation", affs)
        }
        members.push(merged)
        flat.push(merged)
      }
      groups.push((authors: members, affiliations: affs, grouped: true))
    } else {
      assert("name" in item, message: "Each author must specify a 'name'")
      let raw-aff = item.at("affiliation", default: item.at(
        "affiliations",
        default: none,
      ))
      let affs = if type(raw-aff) == array { raw-aff } else if raw-aff != none {
        (raw-aff,)
      } else { () }
      flat.push(item)
      groups.push((authors: (item,), affiliations: affs, grouped: false))
    }
  }

  (groups: groups, flat: flat, short-anon: none)
}

#let format-orcid-name(author) = {
  let orcid = author.at("orcid", default: none)
  if orcid == none {
    [#author.name]
  } else if type(orcid) == str and orcid.starts-with("http") {
    link(orcid)[#author.name]
  } else {
    link("https://orcid.org/" + str(orcid))[#author.name]
  }
}

/// Format an affiliation for the title author line.
/// In journal formats (acmart-tagged.cls L2487-2497), only institution & country appear;
/// streetaddress and postcode are always ignored in v2.12.
#let format-title-affiliation(aff, is-journal: true) = {
  let parts = ()
  if is-journal {
    if aff.at("institution", default: none) != none {
      parts.push(aff.institution)
    }
    if aff.at("country", default: none) != none { parts.push(aff.country) }
  } else {
    for key in (
      "position",
      "institution",
      "department",
      "city",
      "state",
      "country",
    ) {
      let v = aff.at(key, default: none)
      if v != none and v != "" { parts.push(v) }
    }
  }
  parts.join(", ")
}

/// Format an affiliation for Authors' Contact Information (`@mkauthorsaddresses`, L2748-2764).
/// Ignores streetaddress, postcode, and position per v2.12.
#let format-contact-affiliation(aff) = {
  let parts = ()
  for key in ("institution", "department", "city", "state", "country") {
    let v = aff.at(key, default: none)
    if v != none and v != "" { parts.push(v) }
  }
  parts.join(", ")
}

/// Build the Authors' Contact Information line preserving each author dict's key order
/// (`affiliation` vs `email`) to match LaTeX's sequential `\addresses` token list (`STATUS.md`).
#let render-authors-addresses(norm) = {
  let entries = ()
  for g in norm.groups {
    if g.grouped {
      let names-str = g.authors.map(format-orcid-name).join("; ")
      let aff-str = g
        .affiliations
        .map(format-contact-affiliation)
        .filter(s => s != "")
        .join(" and ")
      let segs = (names-str,)
      if aff-str != "" { segs.push(aff-str) }
      // Check if any member in the group provided email(s)
      for a in g.authors {
        let em = a.at("email", default: none)
        if em != none {
          let ems = if type(em) == array { em } else { (em,) }
          for e in ems { segs.push([#e]) }
        }
      }
      entries.push(segs.join(", "))
    } else {
      let a = g.authors.first()
      let segs = (format-orcid-name(a),)
      for (k, v) in a.pairs() {
        if (k == "affiliation" or k == "affiliations") and v != none {
          let affs = if type(v) == array { v } else { (v,) }
          let formatted = affs
            .map(format-contact-affiliation)
            .filter(s => s != "")
            .join(" and ")
          if formatted != "" { segs.push(formatted) }
        } else if (k == "email" or k == "emails") and v != none {
          let ems = if type(v) == array { v } else { (v,) }
          for e in ems { segs.push([#e]) }
        }
      }
      let extra = a.at("additional-affiliation", default: none)
      if extra != none {
        let f = format-contact-affiliation(extra)
        if f != "" { segs.push([Also with #f]) }
      }
      entries.push(segs.join(", "))
    }
  }

  if entries.len() == 0 {
    return none
  }

  let prefix = if norm.flat.len() == 1 {
    [Author's Contact Information: ]
  } else {
    [Authors' Contact Information: ]
  }
  [#prefix#entries.join("; ").]
}

/// Emit author/title/subtitle notes inside the topmatter using fnsymbol numbering.
#let render-author-note-marks(author, anonymous: false) = {
  if anonymous { return none }
  let res = ()
  let note = author.at("note", default: none)
  if note != none {
    let notes = if type(note) == array { note } else { (note,) }
    for n in notes {
      res.push(footnote(numbering: "*", n))
    }
  }
  let mark = author.at("notemark", default: none)
  if mark != none {
    res.push(super(numbering("*", mark)))
  }
  let add-aff = author.at("additional-affiliation", default: none)
  if add-aff != none {
    let aff-text = format-contact-affiliation(add-aff)
    if aff-text != "" {
      res.push(footnote(numbering: "*")[Also with #aff-text.])
    }
  }
  if res.len() > 0 { res.join() } else { none }
}
