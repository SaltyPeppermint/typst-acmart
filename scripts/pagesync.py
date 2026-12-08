#!/usr/bin/env python3
"""Report page-break drift between a LaTeX reference PDF and the Typst output.

For every page of the reference, find where its first body word lands in the
Typst PDF (via a word-level alignment of both documents) and print the Typst
page and how many words into that page it is. A drift of 0 means both page
breaks happen at the same word; positive means Typst is behind (it needs more
space for the same text), negative means it is ahead.

Requires `pdftotext` (poppler-utils).

Usage: pagesync.py reference.pdf typst.pdf
"""

import difflib
import re
import subprocess
import sys
import unicodedata
import xml.etree.ElementTree as ET


class Word(str):
    """A word plus whether a line ends after it (or inside it, if hyphenated)."""

    def __new__(cls, text, line_end, hyphenated):
        w = super().__new__(cls, text)
        w.line_end, w.hyphenated = line_end, hyphenated
        return w

    @property
    def text(self):
        return str(self)


def page_lines(pdf):
    """Per page, the text lines as `pdftotext -bbox-layout` reports them.

    (Plain `pdftotext` silently re-joins hyphenated lines, hiding those breaks.)
    """
    xml = subprocess.run(
        ["pdftotext", "-enc", "UTF-8", "-bbox-layout", pdf, "-"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    ns = {"x": "http://www.w3.org/1999/xhtml"}
    root = ET.fromstring(xml)
    pages = []
    for page in root.iterfind(".//x:page", ns):
        lines = []
        for line in page.iterfind(".//x:line", ns):
            words = [w.text or "" for w in line.iterfind("x:word", ns)]
            if words:
                lines.append(" ".join(words))
        pages.append(lines)
    return pages


def page_words(pdf):
    pages = page_lines(pdf)
    # Running heads/feet: lines that recur (modulo digits) on many pages.
    def key(line):
        return re.sub(r"\d+", "#", line.strip())

    counts = {}
    for page in pages:
        for k in {key(l) for l in page}:
            counts[k] = counts.get(k, 0) + 1
    recurring = {k for k, n in counts.items() if n >= max(3, len(pages) // 3)}

    result = []
    for page in pages:
        lines = [l for l in page if key(l) not in recurring]
        text = "\n".join(lines)
        text = unicodedata.normalize("NFKC", text)
        text = text.translate(str.maketrans({"‘": "'", "’": "'", "“": "\"", "”": "\"", "–": "-", "—": "-", "\u00ad": "-", "\u2010": "-"}))
        words = []
        for line in text.split("\n"):
            toks = [w for w in line.split() if re.search(r"[A-Za-z]", w)]
            if not toks:
                continue
            if words and words[-1].text.endswith("-") and words[-1].line_end and toks[0][:1].islower():
                # undo end-of-line hyphenation; the break is inside this word
                prev = words.pop()
                toks[0] = prev.text[:-1] + toks[0]
                words.append(Word(toks[0], False, True))
                toks = toks[1:]
            for i, t in enumerate(toks):
                words.append(Word(t, i == len(toks) - 1, False))
        result.append(words)
    return result


def flatten(pages):
    words, starts, owner = [], [], []
    for i, page in enumerate(pages):
        starts.append(len(words))
        words.extend(page)
        owner.extend([i] * len(page))
    return words, starts, owner


def main(ref_pdf, typ_pdf):
    ref_pages, typ_pages = page_words(ref_pdf), page_words(typ_pdf)
    ref, ref_starts, _ = flatten(ref_pages)
    typ, typ_starts, typ_owner = flatten(typ_pages)

    matcher = difflib.SequenceMatcher(None, ref, typ, autojunk=False)
    mapping = {}
    for a, b, size in matcher.get_matching_blocks():
        for k in range(size):
            mapping[a + k] = b + k

    def map_index(i):
        # nearest aligned word at or after i
        for j in range(i, min(i + 200, len(ref))):
            if j in mapping:
                return mapping[j] - (j - i)
        return None

    print(f"pages: reference {len(ref_pages)}, typst {len(typ_pages)}; "
          f"aligned words {len(mapping)}/{len(ref)}")
    print(f"{'ref':>4} {'typ':>4} {'drift':>6}  first words")
    in_sync = 0
    for p, start in enumerate(ref_starts):
        if start >= len(ref):
            break
        t = map_index(start)
        first = " ".join(ref[start:start + 6])
        if t is None or t >= len(typ):
            print(f"{p + 1:>4} {'-':>4} {'-':>6}  {first}")
            continue
        tp = typ_owner[max(0, min(t, len(typ) - 1))]
        drift = t - typ_starts[tp]
        if drift > len(typ_pages[tp]) // 2 and tp + 1 < len(typ_starts):
            drift = t - typ_starts[tp + 1]  # closer to the next page break
            tp += 1
        in_sync += drift == 0
        print(f"{p + 1:>4} {tp + 1:>4} {drift:>+6}  {first}")
    print(f"page starts in sync: {in_sync}/{len(ref_pages)}")

    # Line-break agreement over aligned words (body text and code alike).
    ends = [i for i in mapping if ref[i].line_end or ref[i].hyphenated]
    same = sum(
        1 for i in ends
        if typ[mapping[i]].line_end == ref[i].line_end
        and typ[mapping[i]].hyphenated == ref[i].hyphenated
    )
    hyph_ref = sum(w.hyphenated for w in ref)
    hyph_typ = sum(w.hyphenated for w in typ)
    print(f"line breaks matching: {same}/{len(ends)} ({100 * same / max(1, len(ends)):.1f}%); "
          f"hyphenated breaks: reference {hyph_ref}, typst {hyph_typ}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
