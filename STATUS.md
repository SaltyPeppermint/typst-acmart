# Status (`acmart` v2.12 target)

## Resolved Issues
- **Author's Contact Information ordering (`affiliation` vs `email`)**: Iterating `author.pairs()` preserves Typst dictionary insertion order, matching LaTeX's sequential `\addresses` token list.
- **Page-1 footnote & copyright block ordering**: The `thanks`, Authors' Contact Information, and copyright/permission blocks now render inside the page-1 footnote container after any `title-note`, `subtitle-note`, `author.note`, or page-1 body footnotes (replacing the earlier bottom float).

## Implemented (`acmsmall` — `acmart` v2.12 target)
- Package manifest (`typst.toml`) and modular architecture under `src/` (`data/{colors,copyright,formats,journals}.typ`, `authors.typ`, `config.typ`, `floats.typ`, `footnotes.typ`, `headings.typ`, `helpers.typ`, `links.typ`, `page.typ`, `state.typ`, `theorems.typ`, `topmatter.typ`, `typography.typ`).
- Complete 73-journal lookup table and all 16 ACM copyright modes extracted from `acmart-primary/acmart-tagged.cls` (v2.12).
- Uses Typst builtins (`numbering("*")`, `datetime.display(...)`, `par.line(numbering: ...)`, `par.justification-limits`, `"association-for-computing-machinery"` CSL) and native theorem/definition/proof environments with per-section numbering and cross-referencing (zero `@preview` dependencies).
- Systematic `amsart` type scale (`10pt` / `9pt` base sizes), TeX-point conversion (`72 / 72.27`), `heightrounded` page calculation, and `tex-vspace` without scattered magic numbers.
- Core options: `screen`, `anonymous` (+ `anon`), `review` (marginal line numbers), `nonacm`, `authorversion`, `authordraft`, `timestamp`, `start-page`, `print-ccs`, `print-acmref`, `print-folios`, `citestyle` (`acmnumeric` & `acmauthoryear`), `acks`, `received`, theorem/definition/proof environments, and multi-line caption handling.

## TODO (from `samples/descend-pldi` diff against LaTeX, 2026-12-08)

Rule of thumb: derive values from `acmart-tagged.cls` / `amsart.cls` / LaTeX kernel parameters (cite the line) instead of tuning magic constants.

Measure with `just pagesync` (per-page first words, word drift, matching line breaks).
State after this round: 24 vs 24 pages (every page aligned 1-to-1), 22/24 page starts in sync, 90.8% of line breaks match.

### P0 — make the diff meaningful (sample parity)
- [x] Port the remaining Descend content (§4.3 Typing Rules, §5, §6, §7) and `received-dates`.
- [x] Code listings: "Listing N" figures; the listing box follows the tcolorbox/listings settings in `tex/listings-*.sty` (title box, frame insets, line pitch, margins, numbers); LaTeX-source spacing hacks (`\\[<skip>]`, `\vspace`, `enlarge … by`) are ported literally instead of tuned `#v(...)`.
- [x] `cite(form: "prose")` where the source uses `\citet`; cleveref names in references ("Figure 3").
- [x] `just pagesync` (`scripts/pagesync.py`): per-page first words, drift and line-break agreement.

### P1 — template fixes identified in the diff
- [x] Line breaking: hyphenation cost derived from TeX's `\hyphenpenalty` (`acm-text-costs`); tracking/spacing limits from microtype (`±0.02em` matching `stretch=20, shrink=20`, resolving the page 3 overflow).
- [x] Run-in `\paragraph` and `\subsubsection`: `\paragraph` (no double indent, `\hskip 3.5pt`, beforeskip dropped right after a heading); `#subsubsection` (flush-left `\z@`, level-3 counter step, `\@subsubsecfont` `\sffamily\itshape`, trailing period, `\hskip 3.5pt`).
- [x] Page 1 footnote stack derived from `\skip\footins`, `\footnotesep`, `\footnoterule`, `\@finalstrut`; one full-width rule per manyfoot class.
- [x] Bold-italic Biolinum: fonts come from TeX Live's `libertine` (has LinBiolinum_RBO).
- [x] References: only the number is linked/coloured.
- [x] Floats/captions: `\textfloatsep`, `\intextsep`, `\abovecaptionskip` and caption struts; text area/`\topskip` geometry; display-math skips; `\bigskipamount` family from amsart.
- [x] Premature page breaks: caused by the sample's listing/figure port, fixed there.
- [x] Bibliography CSL: expanded page ranges, no forced title case, removed `subsequent-author-substitute` (fixes `———, , and .` bug), volume year without issue (`CoRR abs/... (2019)`), trailing periods before DOI/URL, LNCS/ACM conference series & publisher order, `note` field (version/revision notes), removed duplicate year on `@misc`.
- [x] Page 1 topmatter spacing: `\mktitle@bx` (`\@mktitle@i` L2454, `\@mkauthors@i` L2633) ends with glue (`prevdepth = 0pt`), so TeX adds a full `\baselineskip` below `descender + skip`; page-1 abstract offset reduced from 3.7pt to 0.46pt.
- [x] Math font: stays Libertinus Math (newtxmath's Type 1 fonts have no OpenType MATH table; Typst 0.15 could take glyphs from a converted font, but Libertinus is derived from Libertine). Consequences are small: `\footnotesep` 6.87 vs 6.60pt, overlines ~0.9pt lower. The former typing-rule gap was mathpartir spacing, not the font (see below).
- [x] Inline raw at the current size: Typst's built-in 0.8em raw scaling undone (`\texttt` = zi4, unscaled).
- [x] Run-in `\paragraph` title is `\itshape` (L3221), not `\emph`: italic text inside stays italic.

### Sample port (Descend), second pass
- [x] Listing figures `kind: raw` ("Listing N"; wrapping the code in `context` had hidden the raw from kind detection).
- [x] `\Descend`: italic correction of LinBiolinum_RI "d" (0.081em, measured 0.81pt in the reference), omitted before "." and "," (`\nocorrlist`), word joiner so the box cannot start a line.
- [x] Inline code is `\code` = `\mathtt` (Latin Modern Mono at text size) as in the source; `LetterSpace=-2.0` tweaks ported as `tracking: -0.02em`; literal `$\texttt{in}$` in a listing removed.
- [x] Grammar figures (Figs. 1, 2, 4, 5): one `grammar-box`/`tentries` helper modelling the tcolorbox (`left=-1em`, boxsep) and `tabular` (`\tabcolsep`, `p{w}` columns, `\@arstrut`, 0.4pt rule, xcolor gray, `\Coloneqq`, math cells, non-wrapping `l`/`r` cells).
- [x] tcolorbox `after skip balanced=0.5\baselineskip` before captions (listing and grammar figures); listing title box `xshift=-1em` from the frame edge in the text font.
- [x] Fig. 3: two minipages (`.37`/`.6\textwidth`, interword gap, vertically centred), image `.9` of the minipage.
- [x] mathpartir: `\lineskip=.2em` between premise lines and before the rule, rule names `\small\textsc`, lines as high/deep as their content (`\boxed`), `\fbox` geometry. Fraction bars of Fig. 6 within 0.6pt.

### Options (verified against LaTeX with a 2-page PACMPL test document)
- [x] `review`: line numbers are acmart's fixed page grid (`\ACM@mk@linecount`, 49 per page in acmsmall), not per text line; positions match LaTeX exactly.
- [x] `authordraft` implies `review` and `timestamp`; watermark regular weight at 0.5in; overlay `\large\bfseries`, 2ex below the first permission baseline.
- [x] `screen` is forced for IMWUT, PACMCGIT, PACMHCI, PACMPL, PACMSE, POMACS; footnote marks coloured.
- [x] Body footnotes: no indent (`\@makefntext` = `\noindent\@makefnmark`).
- [x] Running head/foot: no hanging punctuation.
- [x] `anonymous`, `nonacm`: content matches.

### Known limitations
- `\flushbottom`: TeX stretches page glue (topmatter skips, `\skip\footins` plus 11pt, float/section skips); Typst cannot. Page 1 differs by up to ~9pt; other pages show 1–3pt per gap.
- LaTeX never puts floats on page 1 (`\@topnum`/`\@botnum` = 0); Typst may (visible with `nonacm`).
- `\nonfrenchspacing`: TeX widens the space after a period (e.g. running foot is 4pt wider).
- Timestamp prints 00:00: Typst cannot read the current time.
- One `\floatsep` vs single `place` clearance; float content depth.
- CSL / hayagriva BibTeX import: `articleno`, `numpages`, arXiv `eprint`, and distinct conference `location` vs publisher `address` are not exposed separately by hayagriva's BibTeX importer.
- `review` in two-column formats: second grid (`\ACM@linecountR`) implemented and smoke-tested for `sigconf`/`acmtog`; full LaTeX PDF diff deferred to P2.
- The Descend reference PDF was built with acmart v2.10 (template targets v2.12).
- Line breaking: microtype font expansion scales glyphs (~2% on tight lines) whereas Typst's `par.justification-limits.tracking` (`±0.02em`) adjusts inter-character tracking, so ~9.2% of line breaks still differ slightly.
- Code highlighting differs from the listings keyword classes (would need a custom syntax/theme).

### P2
- [ ] Generate LaTeX references for the other formats from `acmart-primary/samples/samples.dtx` and diff them (including two-column `review` grid).
- [ ] Missing formats: `sigplan`, `sigchi`, `sigchi-a` (`\@mktitle@iv`/`\@mkauthors@iv`, `sidebar`/`marginfigure`/`margintable`), `siggraph`, `acmengage`, `acmcp` (`articletype`, `footrulewidth`).
- [ ] i18n & balancing: `french`/`german`/`spanish` localization & `\translatedtitle`/`\translatedabstract`/`\translatedkeywords`; two-column last-page balancing (`balance`/`pbalance` — likely engine-limited).
- [ ] Test coverage: add samples exercising `theorem`/`proof`, `#subsubsection`, `#appendix`, `#acks`, `#anon`, and non-`acmsmall` formats.
- [x] Two-column & conference layout (`sigconf`/`acmtog`/`acmlarge`/`manuscript`): spanning two-column topmatter (`\twocolumn[\box\mktitle@bx]`), centered title (`\@mktitle@iii`) & multi-column author grid (`\@mkauthors@iii` + `authors-per-row`), conference/journal running headers & footers, `\section*` Abstract/CCS/Keywords for proceedings, and `fmt.url-font`.
- [x] Verify options `review`, `anonymous`, `authordraft`, `screen`, `nonacm` against LaTeX output (see "Options").
- [x] Quick wins & docs: `columns(gutter: fmt.column-sep)`, `acm-editors` in conference ACM Reference Format, `terms` (`description`) list styling, `#appendix` & `#shortcite` helpers, `scripts/*` excluded in `typst.toml`, `README.md` updated.
