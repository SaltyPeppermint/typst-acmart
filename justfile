default_sample := "descend-pldi"

[private]
default:
    just --list

# compile typst sample
compile sample=default_sample:
    typst compile --root . samples/{{ sample }}/main.typ

# watch typst sample (without diff)
typst sample=default_sample:
    typst watch --root . samples/{{ sample }}/main.typ

# watch latex reference
latex sample=default_sample:
    cd samples/{{ sample }}/tex && latexmk -lualatex -pvc main.tex

# compile and diff typst sample against latex reference
diff sample=default_sample: (compile sample)
    diff-pdf --output-diff=samples/{{ sample }}/diff.pdf samples/{{ sample }}/tex/main.pdf samples/{{ sample }}/main.pdf || true
    python3 scripts/pagesync.py samples/{{ sample }}/tex/main.pdf samples/{{ sample }}/main.pdf

# report page-break drift between the latex reference and the typst output
pagesync sample=default_sample: (compile sample)
    python3 scripts/pagesync.py samples/{{ sample }}/tex/main.pdf samples/{{ sample }}/main.pdf

# watch sources and regenerate diff.pdf
watch sample=default_sample:
    watchexec -w template.typ -w csl -w samples/{{ sample }} -e typ,csl,bib,svg -- just diff {{ sample }}
