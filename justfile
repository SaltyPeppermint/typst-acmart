[private]
default:
    just --list

default_sample := "descend-pldi"

# compile typst file
compile sample=default_sample:
    typst compile --root . samples/{{ sample }}/main.typ

# watch typst file
typst sample=default_sample:
    typst watch --root . samples/{{ sample }}/main.typ

# watch latex file
latex sample=default_sample:
    (cd samples/{{ sample }}/tex; latexmk -lualatex -pvc main.tex)

# diff the pdfs
diff sample=default_sample:
    watchexec --watch samples/{{ sample }}/main.pdf "diff-pdf --output-diff=samples/{{ sample }}/diff.pdf samples/{{ sample }}/tex/main.pdf samples/{{ sample }}/main.pdf || true"

# run `typst` and `diff` recipes in parallel
watch sample=default_sample:
    just parallog "typst {{ sample }}" "diff {{ sample }}"

# utility for running multiple recipes in parallel
[positional-arguments]
[private]
parallog +args:
    #!/usr/bin/env bash
    trap "kill 0" EXIT SIGINT SIGTERM
    align=$((1 + `printf "%s\n" "$@" | wc -L`))
    while (("$#")); do
        color=$((31 + ("$#" % 6)))
        prefix=`printf "\033[${color};m%+${align}s\033[0m" "$1"`
        FORCE_COLOR=1 just $1 2>&1 | sed "s/^/${prefix} │ /;" &
        shift
    done
    wait -n
