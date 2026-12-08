# Status (`acmart` v2.12 target)

Rule of thumb: derive values from `acmart-tagged.cls` / `amsart.cls` / LaTeX kernel parameters (cite the line) instead of tuning magic constants.

**Descend PLDI (`acmsmall`) parity (`just pagesync`):** 24 vs 24 pages (1-to-1 aligned), 22/24 page starts in sync, 90.8% of line breaks match.

## Remaining Work

- [ ] **Multi-format LaTeX diffs**: generate reference PDFs from `acmart-primary/samples/samples.dtx` for `acmlarge`, `acmtog`, `sigconf`, and `manuscript`, and diff them (including the two-column `review` grid `\ACM@linecountR`).
- [ ] **Missing formats**: `sigplan`, `sigchi`, `sigchi-a` (`\@mktitle@iv`/`\@mkauthors@iv`, `sidebar`, `marginfigure`, `margintable`), `siggraph`, `acmengage`, and `acmcp` (`articletype`, `footrulewidth`).
- [ ] **i18n & column balancing**: `french`/`german`/`spanish` localization and `\translatedtitle`/`\translatedabstract`/`\translatedkeywords`; two-column last-page balancing (`balance`/`pbalance` — likely engine-limited).
- [ ] **Test coverage**: add samples exercising `theorem`/`proof`, `#subsubsection`, `#appendix`, `#acks`, `#anon`, and non-`acmsmall` formats.

## Implemented

### Architecture & Data
- Package manifest (`typst.toml`, zero `@preview` dependencies) and modular `src/` layout: `data/{colors,copyright,formats,journals}.typ`, `config.typ`, `state.typ`, `typography.typ`, `authors.typ`, `topmatter.typ`, `page.typ`, `footnotes.typ`, `headings.typ`, `floats.typ`, `links.typ`, `helpers.typ`, `theorems.typ`.
- Complete 73-journal lookup table and all 16 ACM copyright modes from `acmart-tagged.cls` (v2.12).

### Formats & Layout
- **`acmsmall`** (diff-verified against 24-page Descend PLDI LaTeX PDF), plus **`acmlarge`**, **`acmtog`**, **`sigconf`**, and **`manuscript`** (implemented, pending LaTeX diff):
  - Systematic `amsart` type scale (`10pt`/`9pt`), TeX-point conversion (`72 / 72.27`), `heightrounded` page geometry, `topskip` shift, and `tex-vspace`.
  - Spanning two-column topmatter (`\twocolumn[\box\mktitle@bx]`), centered title (`\@mktitle@iii`) & multi-column author grid (`\@mkauthors@iii` + `authors-per-row`), and `fmt.column-sep` (`24pt`) gutter.
  - Journal and conference running headers/footers (no hanging punctuation) and `\section*` Abstract/CCS/Keywords for proceedings.
- **Topmatter & page-1 footnotes**:
  - Authors' Contact Information preserves dictionary key order (`affiliation` vs `email`); `thanks`, addresses, and copyright/permission stack inside the page-1 footnote container after any `title-note`/`subtitle-note`/`author.note`/body footnotes (`\skip\footins`, `\footnotesep`, `\footnoterule`, `\@finalstrut`).
  - `\mktitle@bx` `prevdepth = 0pt` adjustment (`\@mktitle@i` L2454, `\@mkauthors@i` L2633) keeps page-1 abstract within 0.46pt of LaTeX.
- **Typography, headings, floats & links**:
  - Line breaking: `\hyphenpenalty`-derived `acm-text-costs` and microtype `±0.02em` tracking limits; TeX Live `libertine` fonts (includes bold-italic Biolinum); Libertinus Math; unscaled Inconsolata inline `raw`.
  - Run-in `#paragraph`, `#noindentparagraph`, and `#subsubsection` (`\if@nobreak` tracking, `\hskip 3.5pt`, `\itshape` titles); `list`, `enum`, and `terms` (`description`) styling.
  - Floats & captions (`\textfloatsep`, `\intextsep`, `\abovecaptionskip`, caption struts, multi-line left-alignment, `Listing N` code figures) and display-math skips.
  - Number-only colored cross-references (`show ref`) and `fmt.url-font` on bare URLs.
- **Options (verified against LaTeX on a 2-page PACMPL test document)**:
  - `review` (fixed page grid `\ACM@mk@linecount`, 49/page in `acmsmall`; `\ACM@linecountR` smoke-tested for `sigconf`/`acmtog`), `authordraft` (implies `review` + `timestamp`, 0.5in watermark, `\large\bfseries` overlay), `screen` (forced for PACM/IMWUT/POMACS journals, colored footnote marks), `anonymous` (+ `#anon`), `nonacm`, `authorversion`, `timestamp`, `start-page`, `print-ccs`, `print-acmref`, `print-folios`, `acm-editors`.
- **Bibliography & helpers**:
  - `acmnumeric` (Typst built-in CSL) and `acmauthoryear` (`csl/ACM-Reference-Format-author-year.csl`: expanded page ranges, no forced title case, no `subsequent-author-substitute`, volume year without issue, trailing periods, LNCS/ACM conference series & publisher order, `note` field).
  - Native `#theorem`/`#lemma`/`#proposition`/`#corollary`/`#conjecture`/`#definition`/`#example`/`#proof` (per-section & appendix `A.1` numbering + cross-references), `#acks`, `#received`, `#appendix`, `#shortcite`, `#grantsponsor`, `#grantnum`.
- **Tooling & sample**: `scripts/pagesync.py` (`just pagesync` / `just diff`), full Descend PLDI sample port (listings, grammar boxes, Fig. 3 minipages, mathpartir rules, `\Descend` italic correction).

## Known Limitations

- **Typst engine limits**:
  - `\flushbottom`: Typst cannot stretch vertical glue (`\skip\footins`, topmatter/float/section skips), causing up to ~9pt difference on page 1 and 1–3pt per gap elsewhere.
  - Page-1 floats: LaTeX suppresses floats on page 1 (`\@topnum`/`\@botnum` = 0); Typst may place them there (visible with `nonacm`).
  - `\nonfrenchspacing`: Typst does not widen post-period spaces (e.g., running foot is ~4pt narrower).
  - Timestamp prints `00:00`: Typst has no wall-clock time API.
  - `\floatsep` vs single `place` clearance; float content depth.
  - Line breaking: microtype scales glyphs (~2%) whereas Typst adjusts inter-character tracking (`±0.02em`), so ~9.2% of line breaks still differ.
- **Hayagriva BibTeX import**: `articleno`, `numpages`, arXiv `eprint`, and distinct conference `location` vs publisher `address` are not exposed separately to CSL.
- **Math font**: Libertinus Math (derived from Libertine) is used instead of `newtxmath`'s Type 1 fonts (no OpenType MATH table); `\footnotesep` differs by 0.27pt and overlines sit ~0.9pt lower.
- **Sample-specific**: the Descend reference PDF was built with `acmart` v2.10 (template targets v2.12); listing syntax highlighting differs from `listings` keyword classes (would need a custom syntax/theme).
