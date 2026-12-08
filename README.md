# typst-acmart

Typst template mimicking the `acmart` LaTeX class.

# Repository Layout

- `template.typ` — main Typst template
- `samples/<name>/` — sample papers for visual comparison against LaTeX
  - `main.typ` — Typst version of the sample
  - `tex/` — LaTeX reference sources (optional)

# Development

To acquire all dependencies (including fonts, `typst`, `diff-pdf`, `just`, `watchexec`, and `prek`), enter the Nix dev shell:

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
- `just diff [sample]` — compile and generate `samples/<sample>/diff.pdf`
- `just watch [sample]` — watch sources and regenerate `samples/<sample>/diff.pdf`
