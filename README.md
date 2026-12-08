# typst-acmart

Typst implementation of the ACM Master Article Template (`acmart` v2.12), with zero `@preview` dependencies.

## Usage

```typst
#import "template.typ": acmart, acks, anon, appendix, definition, paragraph, proof, shortcite, subsubsection, theorem

#show: acmart.with(
  format: "acmsmall", // "acmsmall", "acmlarge", "acmtog", "sigconf", "manuscript"
  title: [My ACM Paper],
  authors: (
    (
      name: "Jane Doe",
      orcid: "0000-0000-0000-0000",
      affiliation: (institution: "Example University", city: "Berlin", country: "Germany"),
      email: "jane@example.edu",
    ),
  ),
  acm-journal: "PACMPL",
  acm-volume: 8,
  acm-number: "PLDI",
  acm-article: 181,
  acm-month: 6,
  acm-year: 2024,
  acm-doi: "10.1145/0000000.0000000",
  copyright: "rightsretained",
  citestyle: "acmauthoryear", // or "acmnumeric"
  abstract: [Abstract text...],
  keywords: ("Typst", "ACM"),
)

= Introduction
...
```

Common options matching `acmart.cls`: `screen`, `anonymous`, `review`, `nonacm`, `authorversion`, `authordraft`, `timestamp`, `start-page`, `print-ccs`, `print-acmref`, `print-folios`, `authors-per-row`, `citestyle`, `received-dates`.

Helpers exported by `template.typ`:
- Run-in headings: `#subsubsection[...]`, `#paragraph[...]`, `#noindentparagraph[...]`
- Environments & structure: `#theorem`, `#lemma`, `#proposition`, `#corollary`, `#conjecture`, `#definition`, `#example`, `#proof`, `#acks[...]`, `#show: appendix`
- Utilities: `#anon[...]`, `#shortcite(<key>)`, `#grantsponsor`, `#grantnum`, `#smallskip`, `#mediumskip`, `#bigskip`

## Repository Layout

- `template.typ` — main entry point and public API re-exports
- `typst.toml` — Typst package manifest
- `src/` — modular template subsystems
  - `data/` — pure ACM tables & specs extracted from `acmart-tagged.cls` (`colors.typ`, `copyright.typ`, `formats.typ`, `journals.typ`)
  - `config.typ`, `state.typ`, `typography.typ` — option resolution, shared state, type scales & metrics
  - `authors.typ`, `topmatter.typ`, `page.typ`, `footnotes.typ`, `headings.typ`, `floats.typ`, `links.typ` — layout & show-rule modules
  - `helpers.typ`, `theorems.typ` — user-facing helpers and native theorem/proof environments
- `csl/` — ACM author-year CSL style (`ACM-Reference-Format-author-year.csl`)
- `scripts/pagesync.py` — per-page drift and line-break comparison against LaTeX reference PDFs
- `samples/<name>/` — sample papers for visual comparison against LaTeX (`main.typ`, optional `tex/`)
- `STATUS.md` — parity status, known limitations, and roadmap

## Development

To acquire all dependencies (including fonts, `typst`, `diff-pdf`, `poppler-utils`, `just`, `watchexec`, and `prek`), enter the Nix dev shell:

```sh
nix develop
```

If you also want to rebuild the LaTeX reference PDFs (`just latex`), use the `latex` shell:

```sh
nix develop .#latex
```

Use the provided `just` recipes (all accept an optional sample name, defaulting to `descend-pldi`):

- `just compile [sample]` — compile `samples/<sample>/main.typ`
- `just typst [sample]` — watch and recompile `samples/<sample>/main.typ`
- `just latex [sample]` — watch and recompile `samples/<sample>/tex/main.tex`
- `just pagesync [sample]` — compile and report page-break drift & line-break agreement vs. LaTeX
- `just diff [sample]` — compile, generate `samples/<sample>/diff.pdf`, and run `pagesync`
- `just watch [sample]` — watch sources and regenerate `samples/<sample>/diff.pdf`
