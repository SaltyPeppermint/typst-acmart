#import "/template.typ": *
#import "/src/typography.typ": skips-for

// `\textsf{\textit{Descend}}\xspace`. `\textit` appends the italic correction of the final
// "d" (LinBiolinum_RI: bbox xMax 574.7 - advance 494 = 0.081em), except before "." and ","
// (`\nocorrlist`), where `descend-word` is used. The correction is a box, not `h`, so that a
// following apostrophe is typeset as a closing quote.
#let descend-word = text(font: sfFont, style: "italic")[Descend]
#let Descend = [#descend-word#sym.wj#box(width: 0.081em)] // word joiner: no break before the box

#let fig(..args) = {
  figure(
    kind: "figure",
    ..args,
  )
}

#let code(content) = {
  show raw: set text(font: mathTtFont, weight: "regular")
  if content.func() == text {
    raw(content.text)
  } else {
    content
  }
}

// LaTeX `tabular` (the grammar figures) in an amsart size such as `\footnotesize`: every row
// holds an `\@arstrut`, .7/.3 of that size's \baselineskip high/deep (`\arraystretch` = 1),
// and rows add no gap.
#let tabular-size = state("tabular-size", "normalsize")
#let arstrut = context {
  let bs = acm-config-state.get().scale.at(tabular-size.get()).at(1)
  box(width: 0pt, height: bs, baseline: strut-depth-ratio * bs)
}
#let tabular-in(size-name) = body => {
  tabular-size.update(size-name)
  context {
    set text(size: acm-config-state.get().scale.at(size-name).at(0))
    body
  }
}

// `\\[<skip>]` ending a caption in the LaTeX source: the caption's closing `\strut` goes
// on an extra line, one caption \baselineskip further down, moved by <skip>.
#let caption-newline(skip) = context {
  let cfg = acm-config-state.get()
  v(cfg.scale.at(cfg.caption-size).at(1) + skip)
}

// tcolorbox's default `after skip balanced=0.5\baselineskip` (tcolorbox.sty L406, L2947):
// inside a float the caption follows the box after .5\baselineskip of the box's size.
// A Typst block's spacing below is dropped at the end of the figure body, so it is explicit.
#let tcb-after-skip(size-name: "normalsize") = context {
  v(0.5 * acm-config-state.get().scale.at(size-name).at(1))
}

// macros.tex helpers used in the grammar figures and the type system
#let tt(s) = text(font: mathTtFont, s) // `\code` = `\mathtt`
#let sp = h(0.25em) // `~` inside LaTeX math
#let gr(x) = text(fill: luma(50%), x) // xcolor `gray` = 50% black
#let sdef = gr($⩴$) // `\textcolor{gray}{\Coloneqq}`
#let opt = $#sp #gr($|$) #sp$ // `~\textcolor{gray}{|}~`
#let di = $cal(d)$

// The grammar figures: a tcolorbox (`boxrule=0.2mm`, `left=-1em`, other paddings 0, plus
// tcolorbox's default `boxsep=1mm`) around `\begin{tabular}{l|l}` holding two `[t]`
// tabulars of `\tentry` rows (macros.tex L260: `$#1$ & $#2$ & $#3$ & \color{gray}#4`, the
// last column `>{\em}r`). Every column has \tabcolsep (6pt) on both sides, a `p{w}` column
// is w wide plus those, `|` is an \arrayrulewidth (0.4pt) rule, every row an \@arstrut.
#let tabcolsep = tex-pt(6)
#let arrayrulewidth = tex-pt(0.4)
#let tentries(
  columns: (auto, auto, auto, auto),
  comment-shift: 0pt,
  ..rows,
) = grid(
  columns: columns.map(c => if c == auto { auto } else { c + 2 * tabcolsep }),
  inset: (x: tabcolsep, y: 0pt),
  align: (left, center, left, right),
  ..rows
    .pos()
    .map(((a, b, c, comment)) => (
      [#arstrut#a],
      b,
      // `l` cells never break; `p{w}` cells are paragraphs of width w
      if columns.at(2) == auto {
        context box(width: measure(c).width, c)
      } else { c },
      // `>{\em\hspace{<comment-shift>}}r`
      // an `r` cell keeps its natural width (a Typst box would wrap in a narrow column)
      context {
        let it = gr(emph[#h(comment-shift)#comment])
        box(width: measure(it).width, it)
      },
    ))
    .flatten(),
)
#let grammar-box(
  centered: false,
  align-right: left,
  left-table,
  right-table,
) = {
  let boxrule = 0.2mm
  let boxsep = 1mm
  block(
    width: 100%,
    stroke: black + boxrule,
    inset: (
      left: boxrule / 2 + boxsep - 1em,
      right: boxrule / 2 + boxsep,
      y: boxrule / 2 + boxsep,
    ),
    align(
      if centered { center } else { left },
      grid(
        columns: 2,
        inset: (x: tabcolsep, y: 0pt),
        align: (top + left, top + align-right),
        left-table,
        grid.vline(x: 1, stroke: arrayrulewidth),
        right-table,
      ),
    ),
  )
  context tcb-after-skip(size-name: tabular-size.get())
}

#let codeListing(
  // `auto`: as in the LaTeX reference, where listing lines advance by the \baselineskip of
  // their amsart size plus `\lineskip` (1pt): 11pt in `\footnotesize`, 9pt in `\scriptsize`
  line-pitch: auto,
  numbering: true,
  radius: 3pt,
  stroke: 0.1mm + rgb("#BBBBBB"),
  fill: rgb("#F9F9F9"),
  text-style: (font: ttFont, size: tex-pt(8), spacing: 100%),
  width: 100%,
  lines: auto,
  lang: none,
  newline-skip: none,
  vspace: 0pt,
  lang-box: (
    radius: 3pt,
    outset: 5pt,
    fill: rgb("#F9F9F9"),
    stroke: 0.1mm + rgb("#a0a0a0"),
  ),
  source,
) = {
  show raw.line: set text(..text-style)
  show raw: set text(..text-style)

  set par(justify: false, leading: 0pt)

  let number-style(number) = text(
    fill: rgb("#404040"),
    size: tex-pt(7),
    font: sfFont,
    str(number),
  )

  show raw.where(block: true): it => context {
    let lines = lines

    if lines == auto {
      lines = (auto, auto)
    }

    if lines.at(0) == auto {
      lines.at(0) = 1
    }

    if lines.at(1) == auto {
      lines.at(1) = it.lines.len()
    }

    lines = (lines.at(0) - 1, lines.at(1))

    let line-pitch = if line-pitch == auto {
      let scale = acm-config-state.get().scale
      let (_, bs) = scale
        .values()
        .sorted(key: p => calc.abs((p.at(0) - text-style.size).pt()))
        .first()
      bs + tex-pt(1)
    } else { line-pitch }

    // Geometry of the tcolorbox listings in tex/listings-*.sty: `boxrule=.1mm`, tcolorbox's
    // default `boxsep=1mm` and `top=2mm`, `bottom=0mm`. Strokes are centred on a Typst
    // block's edge, so the rule's inner half is added to the insets.
    let rule = 0.1mm
    let boxsep = 1mm
    let pad-top = 2mm
    let pad-bottom = 0mm
    let title = box(
      fill: lang-box.fill,
      stroke: rule + lang-box.stroke.paint,
      radius: radius,
      inset: (x: boxsep + rule / 2 + 0.5em, y: boxsep + rule / 2),
      lang,
    )
    // `attach boxed title to top right={yshift=-\tcboxedtitleheight/2, xshift=-1em}`: the
    // title box is centred on the frame's top rule, and its upper half counts towards the
    // listing's height.
    let title-height = measure(title).height + rule
    // `width=.98\linewidth, enlarge left by=.02\linewidth`: the frame ends at the right
    // margin. Code starts `left=.5em` (of the surrounding text) inside the frame, moved by
    // listings' `xleftmargin=-5pt`, and may run `xrightmargin=-5pt` past it on the right.
    let cfg = acm-config-state.get()
    let pad-left = 0.5 * cfg.norm-size
    let xmargin = -tex-pt(5)
    // `numbersep=2ex` in the number font
    let numbersep = (
      2
        * measure(text(
          font: sfFont,
          size: tex-pt(7),
          top-edge: "x-height",
          bottom-edge: "baseline",
          "x",
        )).height
    )
    stack(dir: ttb, v(title-height / 2), block(
      width: width,
      align(right, block(
        fill: fill,
        radius: radius,
        stroke: stroke,
        width: 98%,
        inset: (
          top: rule / 2 + boxsep + pad-top,
          bottom: rule / 2 + boxsep + pad-bottom,
          left: rule / 2 + boxsep + pad-left + xmargin,
          right: rule / 2 + boxsep + xmargin,
        ),
        {
          // `xshift=-1em` from the frame's right edge, in the surrounding text's font; `place`
          // aligns to the content edge, which the right inset moved
          place(
            top + right,
            dx: (rule / 2 + boxsep + xmargin) - cfg.norm-size,
            dy: -(rule / 2 + boxsep + pad-top) - title-height / 2,
            title,
          )
          // each line is a strut of `line-pitch`, like a TeX line at that \baselineskip
          set text(
            top-edge: strut-height-ratio * line-pitch,
            bottom-edge: -strut-depth-ratio * line-pitch,
          )
          align(left, stack(
            dir: ttb,
            ..it
              .lines
              .slice(..lines)
              .map(line => block(width: 100%, {
                // `numbers=left`: the number hangs `numbersep` left of the code
                if numbering {
                  let number = number-style(line.number)
                  place(
                    top + left,
                    dx: -numbersep - measure(number).width,
                    number,
                  )
                }
                line
              }))
              .flatten(),
          ))
        },
      )),
    ))
  }

  // tcolorbox `beforeafter skip balanced=0.5\baselineskip` (tcolorbox.sty): the box
  // starts .5\baselineskip + .3\baselineskip below the previous baseline, and the
  // next baseline follows .5\baselineskip + .7\baselineskip below the box.
  //
  // The LaTeX source ends the paragraph before most listings with `\\[<skip>]`. That adds
  // an empty line (one \baselineskip) moved by <skip>; its depth is 0, which tcolorbox's
  // balanced skip compensates, so the box moves by \baselineskip + <skip>
  // (`newline-skip`). A `\vspace{<skip>}` instead moves it by <skip> (`vspace`).
  context {
    let cfg = acm-config-state.get()
    let tcb-skip = 0.5 * cfg.norm-bs
    let shift = (
      vspace
        + if newline-skip != none { cfg.norm-bs + newline-skip } else { 0pt }
    )
    block(
      above: tcb-skip
        + strut-depth-ratio * (cfg.norm-bs - cfg.norm-size)
        + shift,
      below: tcb-skip + strut-height-ratio * (cfg.norm-bs - cfg.norm-size),
      raw(block: true, lang: source.lang, source.text),
    )
  }
}

#let cudaCode(numbering: true, ..args, source) = codeListing(
  numbering: numbering,
  ..args,
  lang: text(font: ttFont, fill: rgb(208, 140, 0), size: tex-pt(7), "CUDA"),
  source,
)

#let descendCode(
  source,
  numbering: true,
  text-style: (font: ttFont, size: tex-pt(8), spacing: 100%),
  ..args,
) = codeListing(
  numbering: numbering,
  ..args,
  text-style: text-style,
  lang: text(font: ttFont, fill: rgb(10, 84, 175), size: tex-pt(7), "Descend"),
  source,
)

#show: acmart.with(
  format: "acmsmall",
  title: [#Descend: A Safe GPU Systems Programming Language],
  authors: {
    let uniMuenster = (
      institution: "University of Münster",
      city: "Münster",
      country: "Germany",
    )
    let tuBerlin = (
      institution: "Technische Universität Berlin",
      city: "Berlin",
      country: "Germany",
    )
    (
      (
        name: "Bastian Köpcke",
        orcid: "0000-0001-5271-6893",
        affiliation: uniMuenster,
        email: "bastian.koepcke@uni-muenster.de",
      ),
      (
        name: "Sergei Gorlatch",
        orcid: "0000-0003-3857-9380",
        affiliation: uniMuenster,
        email: "gorlatch@uni-muenster.de",
      ),
      (
        name: "Michel Steuwer",
        orcid: "0000-0001-5048-0741",
        affiliation: tuBerlin,
        email: "michel.steuwer@tu-berlin.de",
      ),
    )
  },
  abstract: [
    Graphics Processing Units (GPU) offer tremendous computational power by following a throughput oriented paradigm where many thousand computational units operate in parallel.
    Programming such massively parallel hardware is challenging.
    Programmers must correctly and efficiently coordinate thousands of threads and their accesses to various shared memory spaces.
    Existing mainstream GPU programming languages, such as CUDA and OpenCL, are based on C/C++ inheriting their fundamentally unsafe ways to access memory via raw pointers.
    This facilitates easy to make, but hard to detect bugs, such as _data races_ and _deadlocks_.

    In this paper, we present #Descend: a safe GPU programming language.
    In contrast to prior safe high-level GPU programming approaches, #Descend is an imperative GPU _systems programming language_ in the spirit of Rust, enforcing safe CPU and GPU memory management in the type system by tracking _Ownership_ and _Lifetimes_.
    #Descend introduces a new _holistic GPU programming_ model where computations are hierarchically scheduled over the GPU's _execution resources_: grid, blocks, warps, and threads.
    #Descend's extended _Borrow_ checking ensures that execution resources safely access memory regions without data races.
    For this, we introduced _views_ describing safe parallel access patterns of memory regions, as well as _atomic_ variables.
    // `{\addfontfeatures{LetterSpace=-2.0} ...}` in the LaTeX source: fontspec's LetterSpace is
    // a percentage of the font size; it does not reach the `$\code{unsafe}$` math.
    #text(tracking: -0.02em)[For memory accesses that can't be checked by our type system, users can annotate limited code sections as] #code[`unsafe`].

    We discuss the memory safety guarantees offered by #Descend and evaluate our implementation using multiple benchmarks, demonstrating that #Descend is capable of expressing real-world GPU programs showing competitive performance compared to manually written CUDA programs lacking #Descend's safety guarantees.
  ],
  ccs: (
    (
      [Software and its engineering],
      (
        (500, [Parallel programming languages]),
        (300, [Imperative languages]),
      ),
    ),
    (
      [Theory of computation],
      (
        (300, [Logic and verification]),
      ),
    ),
  ),
  keywords: (
    "GPU programming",
    "language design",
    "memory safety",
    "type systems",
  ),
  copyright: "rightsretained",
  citestyle: "acmauthoryear",
  screen: true,

  acm-journal: "PACMPL",
  acm-volume: 8,
  acm-number: [PLDI],
  acm-article: 181,
  acm-month: 6,

  acm-year: 2024,
  acm-doi: "10.1145/3656411",
  received-dates: ("Received 2023-11-16", "accepted 2024-03-31"),
)

// Inline code is `\code{...}` = `$\mathtt{...}$` throughout the LaTeX source: Latin Modern
// Mono at the current size, not acmart's `\texttt` (Inconsolata).
#show raw.where(block: false): set text(font: mathTtFont)

// `\usepackage[noabbrev,capitalise]{cleveref}`: references read "Figure 3", while the
// captions keep acmart's "Fig. 3".
#set ref(supplement: el => if el.func() == figure and el.kind == "figure" {
  [Figure]
} else { el.supplement })

= Introduction
Graphics Processing Units (GPUs) are massively parallel hardware devices with a throughput oriented design that prioritizes the runtime of the overall computation performed in parallel by thousands of collaborating threads over single thread performance, as classical CPUs do #cite(label("DBLP:journals/cacm/GarlandK10")).
This has made GPUs attractive devices in many domains where high performance is crucial, such as in scientific simulations, medical imaging, and most prominently, machine learning.

Writing correct and efficient software for GPUs is challenging even for advanced programmers.
The predominant languages for general purpose GPU programming, CUDA and OpenCL, are low-level imperative _systems programming languages_, giving programmers great control to precisely influence how each thread accesses memory and when it performs which computational instructions.
This control is needed to extract the expected high performance from GPUs, where the difference between an unoptimized naive implementation and a fully optimized implementation can be up to two orders of magnitude #cite(label("10.1145/3570638"))--- often significantly more than on CPUs.

Unfortunately, in CUDA and OpenCL, this level of control comes with significant challenges for GPU programmers.
As both languages are based on C/C++ they inherit their fundamentally unsafe ways to access memory via raw pointers.
Furthermore, to coordinate threads and ensure a consistent view of the memory, manual synchronization primitives must be used correctly.
This leads to easy-to-make, but often hard to detect bugs, particularly race conditions when accessing the same memory from multiple threads and deadlocks when using synchronization incorrectly.

#figure(
  kind: raw,
  placement: top,
  caption: [A CUDA matrix transposition GPU kernel. A subtle indexing bug in line 4 leads to a data race.],
  {
    cudaCode(```cpp
    __global__ void transpose(const double *input, double *output) {
        __shared__ float tmp[1024];
        for (int j = 0; j < 32; j += 8) {
            tmp[threadIdx.y+j *32+threadIdx.x] =
                input[(blockIdx.y*32+threadIdx.y+j)*2048 + blockIdx.x*32+threadIdx.x]; }
        __syncthreads();
        for (int j = 0; j < 32; j += 8) {
            output[(blockIdx.x*32+threadIdx.y+j)*2048 + blockIdx.y*32+threadIdx.x] =
                tmp[threadIdx.x*32+threadIdx.y+j]; } }
    ```)
    tcb-after-skip()
    v(-0.5cm) // `\vspace{-0.5cm}` before the caption in the LaTeX source
  },
) <lst:cuda-transpose-example>

@lst:cuda-transpose-example shows a CUDA kernel function, executed in parallel on the GPU to transpose a matrix.
In lines 4--5, each thread copies four matrix elements into a buffer and then---after a synchronization---copies the transposed elements to the output.
The correctness of this function depends on correct indexing which is notoriously tricky.
In fact, @lst:cuda-transpose-example contains a subtle bug:
In line 4, #code[`threadIdx.y+j`] should be enclosed by parenthesis, so that both terms are multiplied by 32.
As a result, a data race occurs as multiple threads will write uncoordinated into the same memory location.

Rust has demonstrated that a systems programming language can be designed in a memory safe way without losing low-level control.
It prevents data races, by forbidding the concurrent access of threads to a memory resource if at least one thread is allowed to mutate it #cite(label("DBLP:journals/cacm/JungJKD21")).
Rust enforces this with its type system, specifically with _borrow_ checking, that interacts with the concepts of _ownership_ and _lifetimes_ which primarily ensure safe memory management.
Could Rust have prevented the bug in @lst:cuda-transpose-example?
Clearly, #code[`tmp`] is shared among the parallel executing threads and, clearly, we mutate its content in line 5.
Therefore, Rust would reject this kernel, without even attempting to investigate if the indexing is safe, as Rust's type system has no capabilities of reasoning about safely accessing an array in parallel by multiple threads.

In this paper, we introduce #descend-word, a safe GPU programming language adapting and extending the ideas of Rust towards GPU systems.
In contrast to prior safe GPU programming approaches, such as Futhark #cite(label("DBLP:conf/pldi/HenriksenSEHO17")), #Descend is an imperative systems programming language empowering programmers to exercise low-level control with a safety net.

@lst:descend-transpose-example shows the matrix transposition function in #descend-word.
In contrast to CUDA, this function is not implicitly executed by thousands of GPU threads, instead this function is executed by the (_one_) GPU grid.
Programmers describe the hierarchical scheduling of the computation over the _grid_, first by describing the scheduling of _blocks_ (line~4) and then the nested _threads_ (line~5).
Each #code[`block`] has access to its own shared memory that is passed into the function in line~2.
Each #code[`thread`] performs the same copies as in CUDA, first from the input into the temporary buffer, and then---after a synchronization--- back into the output.
Instead of raw indexing, in #Descend programmers use memory _views_ to describe parallel accesses into memory.
#Descend statically ensures that accesses into views are safe, and treats them specially in the type system.
This restricts memory accesses to safe parallel access patterns.
Compositions of views allow for describing complex memory accesses.
For the example, the borrow checking of #Descend is capable to statically determine that the parallel write access into the shared temporary buffer and the output are safe.
Similarly, #Descend statically enforces the correct use of the synchronization, that cannot be forgotten or placed incorrectly.

#figure(
  kind: raw,
  placement: top,
  caption: [A #Descend function performing a memory safe matrix transposition.],
  {
    descendCode(```rust
    fn transpose(input:  &gpu.global [[f64;2048];2048], output: &uniq gpu.global [[f64;2048];2048],
                 [grid.blocks.forall(X).forall(Y)] tmp: &uniq gpu.shared [[f64;32];32]
    ) -[grid: gpu.grid<XY<64,64>,XY<32,8>>]-> () {
      sched(Y,X) block in grid {
        sched(Y,X) thread in block {
          for i in 0..4 {
            tmp.group_by_row::<32,4>[[thread]][i] =
              input.group_by_tile::<32,32>.transpose[[block]].group_by_row::<32,4>[[thread]][i] };
          sync(block);
          for i in 0..4 {
            output.group_by_tile::<32,32>[[block]].group_by_row::<32,4>[[thread]][i] =
              tmp.group_by_row::<32,4>[[thread]][i] } } } }
    ```)
    tcb-after-skip()
    v(-0.5cm) // `\vspace{-0.5cm}` before the caption in the LaTeX source
  },
) <lst:descend-transpose-example>

#Descend is a holistic programming language for heterogeneous systems comprised of CPU and GPU.
The physically separated memories of CPU and GPU are reflected in the types of references for which #Descend enforces that they are only dereferenced in the correct execution context.
Functions are annotated with an _execution resource_ (as seen in the function signature in line~3) indicating how a function is executed.
These annotations make important assumptions, that are implicit in CUDA, about how many threads and blocks execute a kernel, explicit and enforceable by the type system.

With #descend-word, we explore one new point in the design space of GPU programming languages, aiming to uniquely combine the imperative nature and low-level control with the safety so-far only found in higher level GPU programming approaches.
As we will see in this paper, #Descend empowers programmers to safely control low-level details including memory layout and which thread accesses which memory location when.
This allows expressing GPU algorithms safely, that cannot be described natively by the user and are built-in in existing safe GPU approaches.

#smallskip

In summary, this paper makes the following contributions:
- we introduce #descend-word, a safe GPU systems programming language in the spirit of Rust;
- we identify the challenges of GPU programming and discuss how #Descend assists in addressing them (@sec:gpu-programming-difficult);
- we discuss how the concepts of _execution resources_, _place expressions_, and memory _views_ provide the bases for enforcing memory safety, and how _atomics_ and _unsafe_ enable escaping the restrictive safe #Descend code when required (@sec:descend);
- we present #Descend's formal type system and extended borrow checking (@sec:descend-types);
- and show in an experimental evaluation that programs written in #Descend achieve the same performance as equivalent programs written in CUDA, that lack #Descend's safety guarantees (@sec:eval).

We discuss related work and conclude in sections @sec:relatedWork[] and @sec:conclusion[].
#pagebreak()

= Challenges of GPU Programming <sec:gpu-programming-difficult>

#text(
  spacing: 70%,
)[GPU programming brings a number of challenges, that we group in two areas:
  _1)_ challenges from working with the execution and memory hierarchies of GPUs, such as thousands of threads grouped in blocks accessing various GPU memories; and
  _2)_ challenges from coordinating the heterogeneous system, such as transferring data between CPU and GPU memory.
  Before we discuss each area, we give a brief overview of the traditional GPU programming model established by CUDA.]

CUDA is a sophisticated programming language with many advanced features that have been added over years to keep pace with evolving hardware capabilities.
In this paper, we focus on a subset of the CUDA features to capture the core essence of CUDA and model it in #descend-word.
Therefore, we focus our discussion in this section on these core features and point out significant advanced features of CUDA, that we hope we will be able to model with #Descend in the future.

== The CUDA GPU Programming Model
In CUDA, programmers write _kernel_ functions that are executed in parallel on the GPU.
These functions are executed by many thousands of threads, all executing the same code.
Therefore, on a first view, the CUDA programming model resembles traditional data-parallel programming models, where a single instruction is applied to multiple data elements in lock-step.
However, in CUDA this strict requirement is relaxed as code can branch based on the _thread index_ that identifies the individual thread.
It is usually used for indexing into arrays so that each thread processes a different array element.
Thread indices are integers used to index plain C-style arrays, making statically checking the safety of parallel memory accesses challenging and leading to data races being introduced easily.
Furthermore, kernels are often written with implicit assumptions about how many threads execute them, making kernels hard to understand without knowing these assumptions which are an additional source of bugs, when CPU and GPU code diverge over time.

GPUs are comprised of multiple Streaming Multiprocessors (SM), each capable of executing groupings of 32 parallel _threads_, called _warps_, simultaneously.
Threads are hierarchically organized into groups, that are executed independently by the SMs.
In CUDA, such groups of threads are called _blocks_.
The collection of all blocks is called the _grid_.

Similarly, memory is organized hierarchically as well and closely connected to the execution hierarchy.
In software, separate _address spaces_ reflect the different kinds of GPU memory.
The slowest and largest memory is _global memory_, which is accessible by each thread in the entire grid.
Each block provides the fast _shared memory_ which is accessible only by each thread in the block.
Lastly, each thread has exclusive access to its own and fastest _private memory_.
Data transferred from the host to the GPU is always stored in global memory.
In order to exploit the faster memories, data has to be copied explicitly between address spaces.

== Challenges of the Execution & Memory Hierarchies
The CUDA programming model with its execution and memory hierarchies, resembles closely the GPU hardware and enables scalability of GPU programs, but it comes with two major challenges:
how to avoid _data races_ and how to correctly _synchronize_ the threads of a block.

#paragraph[Data Races]
Data races occur when multiple threads simultaneously access the same memory location and at least one performs a write.
It is easy to create a data race in CUDA:

#cudaCode(newline-skip: -2em, ```cpp
__global__ void rev_per_block(double *array) {
  double *block_part = &array[blockIdx.x * blockDim.x];
  block_part[threadIdx.x] = block_part[blockDim.x-1 - threadIdx.x]; }
```)

#parIndent In this example, that is inspired by a bug in a real-world kernel described by #cite(label("DBLP:conf/icse/WuOZZ0Z20"), form: "prose"), the input #code[`array`] is split into independent parts for each block.
Then the threads in each block access a single element in the reverse order of their thread index and write the value back into the array at their thread index.
This creates a data race:
a thread may still be reading a value from an index that another thread is already writing to.
In #descend-word, the compiler recognizes the possibility of a data race and would reject the program with an error message:

#descendCode(newline-skip: -1em, ```rust
error: conflicting memory access
  | arr[[thread]] = arr.rev[[thread]];
  |                 ^^^^^^^^^^^^^^^^^-------------------
  | ^^^^^^^^^^^^^ cannot select memory because of a conflicting prior selection here
```)

#parIndent We will explain in @sec:descend, that for this check #Descend performs an extended _borrow (or access) checking_ similar to Rust, tracing which memory location (formalized as _place expressions_) is accessed by which thread (formalized as _execution resources_).
To make this check feasible, in #Descend parallel memory accesses are performed via _views_, which are safe parallel access patterns, such as #code[`rev`] for reverse in this example.
Views can be composed to enable complex parallel access patterns that are still known to be safe.

#paragraph[Synchronization]
To avoid data races, CUDA provides various forms of barriers.
Originally, CUDA provided only barriers for synchronizing threads within the same warp or block.
We will focus on modelling these barriers in this paper.
More recent versions of CUDA have added support for grid-wide and partial barriers and
the underlying GPU supports even more sophisticated barriers, such as named and producer-consumer barriers #cite(label("DBLP:conf/ppopp/BauerTA14")).
To avoid undefined behavior, when using a barrier, each participating thread must reach that barrier.
Unfortunately, it is easy to violate this requirement, such as for this block-wide barrier:

#cudaCode(newline-skip: -1em, numbering: false, ```cpp
__global__ kernel(...) { if (threadIdx.x < 32) { __syncthreads() } }
```)

#parIndent In this CUDA kernel, the #code[`__syncthreads`] barrier is executed only by threads that have an index smaller than $32$ within each block.
When launched with more than $32$ threads per block, the behavior of the program is undefined.
In #descend-word, a program such as this would not compile, if there are more than $32$ threads per block, failing with an error message:

#descendCode(newline-skip: -1em, ```rust
error: barrier not allowed here
  | first_32_threads => { sync }
  |                       ^^^^ `sync` not performed by all threads in the block ------
  |    split(X) block at 32 {
  |    ^^^^^^^^^^^^^^^^^^^^ `block` is split here
```)

#parIndent We will discuss in @sec:descend, how the compiler checks that synchronizations are performed correctly.
In #descend-word, either all threads in a block perform the same instructions (when using the #code[`sched`] syntax seen before), or the threads in a block must be split using the syntax shown in the error message above.
A synchronization performed on a split block or a conditional is forbidden.
#Descend also ensures that synchronizations are not forgotten.
A synchronizations releases borrows of the synchronized memories which, if forgotten, are flagged by the borrow checker as seen above.

== Challenges of Heterogeneity
GPUs are not programmed only by writing kernels.
They are part of a heterogeneous system, with the CPU and GPU performing computations asynchronously and the CPU managing the computations on the GPU.
Two significant challenges arise from this:
the handling of the physically _separated memories_ on CPU and GPU,
and dealing with _shared assumptions_ between CPU and GPU that are often not explicitly encoded and can break correctness in subtle ways.

#paragraph[Separated Memories]
The CPU and GPU are physically distinct devices with separate memories.
Data can either be transferred explicitly or implicitly between these memories.
To enable implicit data transfers, CUDA 6 introduced CUDA Unified Memory that unifies the virtual address spaces of CPU and GPU pointers.
Multiple studies have investigated the performance of CUDA Unified Memory #cite(label("DBLP:journals/tjs/KnapC19")) #cite(label("DBLP:conf/ccgrid/LiJCS15")) #cite(label("DBLP:conf/hpec/LandaverdeZCH14")) and found that it can result in performance overheads (and sometimes performance benefits) depending on the application's memory access patterns.
Controlling data transfers explicitly remains an important and widely used method until today.
We are focusing on modelling explicit memory transfers in this paper, adding implicit memory transfers to #Descend is left for future work.

When transferring data between the CPU and GPU explicitly, a _host_ thread that is running on the CPU uses an API to initiate the memory transfer.
The host program only accesses CPU memory, while a GPU program only accesses its various GPU memories.
Programmers are responsible for keeping track of which pointers point into the CPU or GPU memory.
This makes it easy for programmers to make mistakes that are not caught by the compiler, such as misusing the provided API for copying data to the GPU:
#cudaCode(newline-skip: -1.5em, numbering: false, ```cpp
cudaMemcpy(d_vec, h_vec, size, cudaMemcpyDeviceToHost);
```)

#parIndent Function #code[`cudaMemcpy`] copies #code[`size`] many bytes to the destination in the first argument from the source in the second argument.
The last argument specifies whether the destination and source are on the device or host.
In the above call, destination and source pointers are swapped, which leads to the address in the host pointer being used to access memory on the device, with undefined behavior.
In #descend-word, reference types carry additional information and correct usage is strictly enforced.
Making the same mistake as above, leads to a compile-time error message:
#descendCode(newline-skip: -1.5em, ```rust
error: mismatched types
  | copy_mem_to_host(d_vec, h_vec);
  |                  ^^^^^ expected reference to `gpu.global`, found reference to `cpu.mem`
```)

#parIndent In CUDA, without using Unified Memory, special allocation APIs, or a CUDA-aware allocator in the operating system, it is possible to allocate memory in CPU memory and pass the CPU pointer to the GPU.
The GPU kernel may then accidentally attempt to access CPU memory directly, as in the following code:

#cudaCode(newline-skip: -1.5em, ```cpp
void host_fun() { double *vec = malloc(sizeof(double) * N * N);  init_kernel<<<N, N>>>(vec); }
__global__ void init_kernel(double *vec) { vec[globalIdx.x] = 1.0; }
```)

#parIndent In this example, the host allocates space for an array in the CPU main memory and passes the resulting pointer to the GPU.
The GPU program then attempts to initialize the memory, but it has no access to the separated main memory, leading to undefined behavior.
With full support of CUDA Unified Memory, this program is well-defined, as the GPU would directly access the CPU main memory, resulting in an implicit memory transfer.
In the initial version of #descend-word, a program such as this would be rejected by the compiler because it recognizes that we are attempting to access CPU memory on the GPU.
The equivalent Descend program fails like this:

#descendCode(newline-skip: -1.5em, ```rust
error: cannot dereference `*vec` pointing to `cpu.mem`
  |  (*vec)[[thread]] = 1.0
  |   ^^^^ dereferencing pointer in `cpu.mem' memory --------------------
  |    sched(X) thread in grid.to_threads {
  |             ^^^^^^ executed by `gpu.Thread`
```)

#parIndent In @sec:descend, we introduce _execution resources_ that identify _who_ executes a piece of code with a focus on the GPU.
However, these also extend to CPU threads.
The formal type system, introduced in @sec:descend-types, extends references with _memory annotations_  that strictly enforce that memory is only dereferenced in the correct execution context.

#paragraph[Shared Assumptions between CPU and GPU]
In CUDA---and #{ Descend }---when launching a function on the GPU, the host thread specifies the launch configuration, i.e., the number of threads executing the kernel and their grouping into blocks.
For GPU functions, there are often implicit assumptions about the number of threads that are going to execute the function as well as the amount of memory that is allocated via the host's memory API.
But these assumptions are easily violated on either the CPU or GPU side, such as for this GPU function scaling a vector:

#cudaCode(newline-skip: -1.5em, numbering: false, ```cpp
__global__ scale_vec_kernel(double *vec) { vec[globalIdx.x] = vec[globalIdx.x] * 3.0; }
```)

#parIndent Each GPU thread accesses a single element of the vector at its index within the entire grid.
The assumption made here, is that the grid contains as many threads as there are elements in the vector.
For example, the following launch of the GPU function from the CPU is erroneous:

#cudaCode(newline-skip: -1.5em, ```cpp
cudaMalloc(&d_ptr, SIZE);
...
scale_vec_kernel<<<1, SIZE>>>(d_ptr);
```)

#parIndent Instead of starting as many threads as there are vector elements, the function is executed by as many threads as there are _bytes_ in the vector.
By launching the GPU function with more threads than vector elements, out-of-bounds memory accesses are triggered.
In #descend-word, calling a GPU program with the wrong number of threads leads to an error message at compile time:

#descendCode(newline-skip: -1.5em, ```rust
error: mismatched types
  |  scale_vec<<<X<1>, X<SIZE>>>>(d_vec);
  |                               ^^^^^ expected `[f64; SIZE]`, found `[f64; ELEMS]`
```)

#parIndent We will see in @sec:descend, that all functions are annotated with an execution resource describing how the function expects to be executed.
This makes assumptions explicit.
The type system, presented in @sec:descend-types, enforces this at compile time.

= Safe GPU programming with #Descend <sec:descend>
In this section, we discuss the technical mechanism that #Descend uses to guarantee memory safety and produce the error messages seen in the previous section.
We first give explanations and intuitions, before we will present the most important aspects of the formal type system of #Descend in @sec:descend-types.
We start by introducing _execution resources_, _place expressions_, and _views_ as the central ingredients to formally reason about the execution and memory hierarchy, and to check that parallel memory accesses are performed safely.

== Execution Resources
As shown in the previous section, the correctness of a GPU program often depends on the specific grid of blocks and threads that executes it.
Depending on the number of threads that the kernel is executed with, a memory location may or may not be accessed by multiple threads at the same time, memory accesses may go out-of-bounds or the kernel may simply not compute a complete result.
Furthermore, some instructions are required to be executed by specific sets of threads.
For example, the barrier #code[`__syncthreads`] must be executed by all threads within a block, and the warp-shuffle instruction #code[`__shufl_sync`] that moves values between threads without using slow global or shared memory, must be executed by a subset of threads within the same warp.

In traditional GPU languages, the grid is specified when the GPU kernel is executed.
The kernel itself has no static knowledge about the grid and can only dynamically refer to its dimensions or blocks and threads.
In addition, a kernel is often not safe for many possible configurations of grids.

To enable reasoning statically about the execution of GPU functions, #Descend introduces _execution resources_, which represent groupings of blocks and threads.
The type system uses execution resources to track whether values are owned or instructions are executed by the entire grid, specific blocks, warps or individual threads.
For this, we need to be able to syntactically compare execution resources, which is the reason to define them with a formal syntax.

#[
  #fig(
    placement: bottom,
    caption: [Grammar for Execution Resources and Dimensions],
    {
      show: tabular-in("footnotesize")
      v(-0.5cm) // tcolorbox `enlarge top by=-0.5cm`
      let eta = sym.eta
      grammar-box(
        tentries(
          comment-shift: -3mm,
          ($e$, sdef, [], [Execution Resources:]),
          ([], [], $y$, [identifier]),
          ([], [], $tt("cpu.thread")$, [CPU Thread]),
          ([], [], $tt("gpu.grid") chevron.l di, di chevron.r$, [GPU Grid]),
          (
            [],
            [],
            $e.tt("blocks") chevron.l c; overline([eta..eta]_d) chevron.r$,
            [blocks],
          ),
          (
            [],
            [],
            $e.tt("warps") chevron.l c; overline([eta..eta]) chevron.r$,
            [warps],
          ),
          (
            [],
            [],
            $e.tt("threads") chevron.l c; overline([eta..eta]_d) chevron.r$,
            [threads],
          ),
          ([], [], $e.tt("forall")(d)$, [forall]),
          ([], [], $e[eta..eta]_d$, [sub-selection]),
          ($d$, sdef, $tt("x") #opt tt("y") #opt tt("z")$, [Dim-Selector]),
        ),
        tentries(
          comment-shift: -2mm,
          (di, sdef, [], [Dimensions:]),
          ([], [], $tt("xyz") chevron.l eta, eta, eta chevron.r$, [3-dim]),
          (
            [],
            [],
            $tt("xy") chevron.l eta, eta chevron.r #opt tt("xz") chevron.l eta, eta chevron.r #opt tt("yz") chevron.l eta, eta chevron.r$,
            [2-dim],
          ),
          (
            [],
            [],
            $tt("x") chevron.l eta chevron.r #opt tt("y") chevron.l eta chevron.r #opt tt("z") chevron.l eta chevron.r$,
            [1-dim],
          ),
          ($eta$, sdef, [], [Natural Numbers:]),
          ([], [], $n$, [identifier]),
          ([], [], $underline(eta)$, [literal]),
          ([], [], $eta plus.o eta$, [binary operation]),
          ($c$, sdef, $tt("cond") #opt tt("all")$, [conditional select]),
        ),
      )
      v(-0.5cm) // tcolorbox `enlarge bottom by=-0.5cm`
    },
  ) <syn:execs>
]

#let xy(x, y) = $#code[`xy`]#sym.chevron.l#x, #y#sym.chevron.r$

#paragraph[Formal Syntax of Execution Resources]
@syn:execs shows the formal grammar of execution resources.
Identifiers are abstract execution resources.
The execution resource #code[`cpu.thread`] represents a single thread on the CPU.
The #code[`gpu.grid`] stores two _dimensions_ $d$ that describe the up to three-dimensional shape of the blocks.
The size of a dimension is represented as a natural number $eta$ that can either be a constant, a variable, or simple mathematical expressions over natural numbers.
For example, a two-dimensional grid that consists of $2 times 2$ blocks, where each block consist of $4 times 4$ threads, is represented as: $#code[`gpu.grid`]#sym.chevron.l #xy(2, 2), #xy(4, 4) #sym.chevron.r$.
To refer to all blocks of the grid we write:
$
  #code[`gpu.grid`]#sym.chevron.l #xy(2, 2), #xy(4, 4)#sym.chevron.r#code[`.blocks`]#sym.chevron.l#code[`all;`] #code[`xy`]#sym.chevron.l [0..2], [0..2] #sym.chevron.r #sym.chevron.r
$

In case we select everything, we use a simplified notation: $e.#`blocks` = e.#`blocks`#sym.chevron.l#`all;` #`xy`#sym.chevron.l [..][..] #sym.chevron.r#sym.chevron.r$.

Analogously, we refer to collections of threads or a one-dimensional collection of warps (which in-turn consist of a one-dimensional collection of threads).
Using the _conditional selection_, we represent when only a subset of threads (or blocks, or warps) has been selected based on a runtime condition.
This is important when detecting if a synchronization is safe or might lead to a deadlock.

Using _forall_, we quantify over a dimension, representing, e.g., a slice of blocks sharing the same index in one dimension.
In a naive matrix-multiplication implementation, each row of blocks within the grid takes ownership over all the rows of the output matrix for which the block's threads compute a result.
In order to express this, we need a way of referring to each row of blocks separately.
Each row of blocks is represented by quantifying over the #code[`y`]-dimension of blocks:
$
  #code[`gpu.grid`]#sym.chevron.l #xy(2, 2), #xy(4, 4)#sym.chevron.r#`.blocks.forall(y)`
$

Lastly, the _sub-selection_ operator changes the amount of selected sub-execution resources in a given dimension.
This is useful in many scenarios.
For example, to perform a reduction in a single block, some data is accumulated iteratively.
With each iteration, the number of threads performing accumulations is halved.
This means that only a subset of threads within the block is active, which we can represent as: $#code[`block`] [0..(4\/2^i)]_#`x`$ where $i$ is the iteration index.

With _execution resources_ we have a simple yet powerful formal way of referring to collections of blocks and threads within a multidimensional grid.
Next, we have a look at how execution resources are managed in #descend-word.

#paragraph[Scheduling over Execution Resources]
In #Descend execution resources are not specified freely anywhere in the program.
Instead, users schedule computations over every dimension of the highest level in the execution hierarchy.
In the following example code, we execute a function with a two-dimensional GPU grid of $2 times 2$ blocks, each comprised of $4 times 4$ threads.

#descendCode(vspace: -1em, ```rust
fn f(...) -[grid: gpu.Grid<XY<2,2>,XY<4,4>>]-> (){
  sched(Y) blockRow in grid.blocks {
    sched(X) block in blockRow {
      split(Y) block.threads at 1 {
        fstThreadGroup => ...
        sndThreadGroup => ... } } } }
```)

#parIndent Here, #code[`grid`] is the execution resource that executes function #code[`f`].
The type annotation in line 1 specifies the shape of the grid.
The body of the function is executed by the function's execution resource, so in this case, the entire grid.
In line 2, we _schedule_ the nested computation over all groups of blocks in the grid with the same #code[`y`]-dimension (rows of blocks).
For that we specify the execution resource to schedule over (#code[`grid.blocks`]) and provide an identifier (#code[`blockRow`]) to refer to the sub-execution resources.
#Descend requires scheduling over the outer hierarchy levels completely before further scheduling computations within the inner levels.
This means, that rows of blocks are not allowed to schedule computations over threads.
Instead, a row of blocks must schedule the following computations over all blocks in the #code[`x`]-dimension.
The scheduled identifier #code[`block`] is equivalent to execution resource $#code[`gpu.grid`]#sym.chevron.l#xy(2, 2),#xy(4, 4)#sym.chevron.r#code[`.forall(y).forall(x)`]$.
Only when scheduling computations within a single block are we allowed to refer to the threads in the block.
In line 4, each block splits the collection of its threads into two execution resources at index $1$ along the #code[`y`]-dimension.
#code[`fstThreadGroup`] contains all threads with a thread index less than $1$ in #code[`y`]-dimension.
#code[`sndThreadGroup`] contains the rest.
The identifier #code[`fstThreadGroup`], is equivalent to the following execution resource:
$
  #`gpu.grid`#sym.chevron.l#xy(2, 2),#xy(4, 4)#sym.chevron.r#`.blocks.forall(y).forall(x).threads` [0..1]_#`y`
$

#parIndent The execution resources introduced here have three main purposes:
_1)_ they are used to checking what code is executed on the CPU and GPU;
_2)_ they are used to checking which instructions are executed by which part of the GPU hierarchy, such as barrier synchronization must be executed inside a block;
_3)_ they keep track of dimensions and sizes that are used in the code generation.

== Place Expressions and Views <sec:place-expressions>
// `{\addfontfeatures{LetterSpace=-2.0} ...}` in the LaTeX source (see the abstract).
#text(
  tracking: -0.02em,
)[To reason about memory locations and safe memory accesses we define _Place Expressions_ and _Views_.]

#fig(
  placement: top,
  caption: [Grammar for Place Expressions#caption-newline(1.5em)],
  {
    show: tabular-in("small")
    grammar-box(
      centered: true,
      tentries(
        ($p$, sdef, [], [Place Expressions:]),
        ([], [], $x$, [variable]),
        ([], [], $p.tt("fst") #opt p.tt("snd")$, [projections]),
        ([], [], $*p$, [dereference]),
        ([], [], $p[eta]$, [index]),
        ([], [], $p bracket.l.stroked e bracket.r.stroked$, [select]),
        ([], [], $p.v$, [view]),
      ),
      tentries(
        ($v$, sdef, [], [Views]),
        ([], [], $tt("group::") chevron.l eta chevron.r$, []),
        ([], [], $tt("take_left::") chevron.l eta chevron.r$, []),
        ([], [], $tt("take_right::") chevron.l eta chevron.r$, []),
        ([], [], $tt("transpose")$, []),
        ([], [], $tt("reverse")$, []),
        ([], [], $tt("map")(v)$, []),
      ),
    )
    v(-0.5cm) // tcolorbox `enlarge bottom by=-0.5cm`
  },
) <syn:pl-expr>

#paragraph[Place Expressions]
Rust introduces the concept of a _place expression_ as unique names for a memory object.
Aliases are resolved by substituting the referenced place expressions.
This allows them to be compared syntactically in Rust's type system to ensure that the same memory location is not (mutably) accessed simultaneously.
This guarantees data race freedom.

@syn:pl-expr shows #Descend's place expressions.
The simplest place expression is a variable naming a region of memory.
Projections `.fst` or `.snd` are applied to tuples referring to two non-overlapping regions of memory.
The dereference-operator accesses the memory that a reference refers to.
Single elements of an array are accessed by indexing.
These place expressions exist in Rust as well.

In #descend-word, we introduce two additional place expressions: #emph[select]s and #emph[view]s.
The select expression $p bracket.l.stroked e#`.forall`\(d) bracket.r.stroked$ distributes the ownership of elements within the array place expression $p$ over each sub-execution resource in dimension $d$.
This requires the execution resource (e.g., block) to consists of as many sub-execution resources (e.g., threads) as there are elements in the array.
Each sub-execution resource takes ownership over one element, ensuring a safe concurrent array access.

However, assigning ownership of single array elements to execution resources is very restricting.
In practice, it is often required to take ownership over multiple array elements with a single thread.
Similarly, the first element of an array would always be mapped to the first sub-execution resource.
We require a way of reshaping which sub-execution resource takes ownership over which elements.
To increase the flexibility of safe parallel memory accesses #Descend introduces _views_.

#smallskip

#paragraph[Views]
By applying a view $v$ to an array place expression $p$ with $p.v$, the underlying array is reshaped.
The result of applying a view to an array is a view-array.
View-arrays are very similar to ordinary arrays, but they are not guaranteed to be contiguous in memory.
The reason for this is, that reshaping and reordering is not performed directly in memory.
Instead, accesses to the resulting view-array are being transformed to create the impression of accessing data that has been reshaped and reordered in memory, while in fact, the original array's memory is being accessed.
The memory layout of the original array remains the same.
When generating code, views are compiled into indices following a process similar to the one taken in the Lift compiler~#cite(label("DBLP:conf/cgo/SteuwerRD17")) and DPIA~#cite(label("DBLP:journals/corr/abs-1710-08332")).

@syn:pl-expr shows the basic views in #descend-word, which can be combined to express more complex array accesses.
View `group` combines consecutive array elements into nested arrays of a given size.
This enables assigning ownership of groups of elements to an execution resource by using the select operator.
All groups must have the same size by requiring that  the group size perfectly divides the array size.
`take_left` splits the array into two non-overlapping partial arrays at a given position and returns its left-hand side, while `take_right` returns the right-hand side of the split.#linebreak(justify: true)
We ensure that the position of the split is within the size of the input array.
These views enable programmers to select only a part of an array to work on and do something else with the other part or discard it.
View `transpose` transposes a two-dimensional array and `reverse` reverses the order of elements.
Finally, `map` applies a view to each element of a multidimensional array.


#fig(
  placement: top,
  caption: [Data owned by threads during the upsweep phase of scan algorithm.#caption-newline(1em)],
  // Two minipages, `.37\textwidth` and `.6\textwidth`, vertically centred and separated by
  // the end-of-line space; inside a minipage `\textwidth` is the minipage's width.
  context grid(
    columns: (37%, 60%),
    align: horizon + left,
    column-gutter: measure[a b].width - measure[ab].width,
    {
      descendCode(
        text-style: (font: ttFont, size: tex-pt(7), spacing: 100%),
        ```rust
        for k in [4, 2, 1] {
          sync(block);
          split(X) k block.threads {
            active => sched thread in active {
              let myBorrow = &uniq
                (*arr).group::<8/k>[[thread]];
              (*myBorrow)[8/k-1] =
                  (*myBorrow)[8/k-1]
                + (*myBorrow)[4/k-1];
            },
            inactive => { () }
          }
        }
        ```,
      )
    },
    image(width: 90%, "tex/img/Upsweap.svg"),
  ),
) <fig:upsweep>

@fig:upsweep, shows an example of how views are used to control which thread in a block takes ownership over array elements during the upsweep phase of a work-efficient block-wide scan algorithm.
The code on the left shows an implementation of the upsweep phase in #descend-word.
The graphic on the right shows the individual loop iterations from the bottom to the top.
The dark shaded areas show which array elements each thread has access to in each iteration.
The arrows depict the data flow of the computation showing that each thread only performs reads and writes within the section of the array they have exclusive access to.

In each iteration, the number of active threads is halved using the `split` construct in line 3.
Each active thread is assigned a group of elements using the `group` view in line 6.
The size of the group increases with each iteration.
Two elements are added, and the last owned element is overwritten with the result (lines 7--9).
In between each iteration a synchronization is required (line 2) as we perform the writes to a shared array and change the memory access pattern in each iteration.

This example shows, how views are used to distribute ownership of array elements over many threads, while guaranteeing that there is a clear separation of elements between execution resources.
We can give this guarantee, because all views either group, remove or permute elements of an array and select always assigns threads to distinct elements.
However, redistributing elements that were already distributed previously, may still introduce the possibility of multiple execution resources sharing ownership of elements.
In order to guarantee that no memory location can be (mutably) accessed by more than one thread at the same time, we must guarantee that two place expressions aren't aliases for the same memory locations.
In Rust, this guarantee is achieved through borrow checking.
In #descend-word, we have extended borrow checking to guarantee alias freedom between memory accessed by different execution resources.

== Extended borrow checking in #Descend
Rust uses _ownership_, _borrowing_, and _lifetimes_ to statically guarantee that there are no data races, memory leaks, use-after-free errors and other memory related errors.
Ownership ensures that there is no aliasing of memory objects, as on assignment to a new variable the value can only be accessed via the new variable.
Attempts to access memory via the old variable lead to compile-time errors.

As ownership alone is too restrictive, with borrowing, a restricted notion of aliasing is reintroduced into the language.
The _borrow checker_ checks if a thread is allowed to create a (unique or shared) reference to a memory object, i.e., "borrow" it.
Multiple shared references can be used at the same time, for reading only.
A unique reference, guarantees that there are no other ways to access the same memory location.
It is, therefore, safe to mutate the underlying memory.

Finally, lifetimes ensure that the underlying memory of a reference hasn't been deallocated.
Attempting to dereference when the memory might have been freed results in a compiler error.

#paragraph[#Descend's extended borrow checker]
On the CPU, #Descend implements the same rules as Rust.
On the GPU side, the ownership, and borrowing rules are extended and diverge from Rust.
In Rust, ownership always belongs to a single thread.
In #descend-word, each execution resource, such as the grid or a block might take ownership of a memory object or create references, i.e., they might borrow.
This means that collections of blocks or threads, as well as single threads, own and borrow memory objects, formally represented as place expressions.
For a single thread to be able to write into a memory location by having exclusive access to it, the ownership and borrows must be _narrowed_ using #Descend's hierarchical scheduling, selections and views.

_Narrowing_ describes how ownership and borrows are refined when navigating the execution hierarchy from grid, to blocks and threads.
For example, the ownership of an array by a grid is narrowed to the grid's blocks by the blocks collectively borrowing the array, each block a distinct part.
This might be further narrowed to the block's threads.
But narrowing can be violated:
#descendCode(newline-skip: -1.5em, ```rust
fn kernel(arr: &uniq gpu.global [f32; 1024]) -[grd: gpu.Grid<X<32>,X<32>>]-> () {
  sched(X) block in grd {
    let in_borrow = &uniq *arr; // Narrowing violated
    sched(X) thread in block {
      let group = &uniq arr.group::<32>[[thread]]; // Narrowing violated
      arr.group::<32>[[block]][[thread]]; } } }
```)

#parIndent In the example, the parameter `arr` is owned by the grid.
Attempting to borrow `arr` in line 3 _after_ having scheduled the blocks of the grid violates narrowing, because each block in the grid would get unique write access to the entire array.

Another narrowing violation is shown in line 5.
The array is grouped so that there are as many groups as threads per block.
Then each thread selects a group and borrows that group uniquely.
However, the same selection is performed for each block, because there was no selection for `block`.
Therefore, threads from different blocks would gain access to the same memory location.

Line 6 shows correct narrowing.
The array is grouped, and each block exclusively borrows a part of the array, before each thread in each block selects an element from it.

#paragraph[Synchronization]
#Descend's narrowing ensures that no two threads have mutable access to the same memory location.
However, sometimes we do want to communicate with another thread via shared memory and then the other thread must be able to access the same memory location as well.
We, therefore, need a way to allow an subsequent access by another thread while guaranteeing that this access cannot lead to a data race.
By synchronizing threads at a barrier, we get the guarantee that all memory accesses before the barrier cannot conflict with memory accesses after the barrier.

== Shared Write Access through Atomics <subsec:atomics>
Up until this point, we have explained how #Descend enforces that two threads cannot (mutably) perform write access to the same memory location.
However, this requirement is often too strict.
Some applications, such as histograms, require threads to update memory locations concurrently.
This is achieved without race conditions by using atomic read-modify-write (RMW) operations.

#Descend supports a limited form of RMW operations via atomic types that resemble the atomic types in Rust:
RMW operations are performed on values with atomic types that are referred to by shared references.
This allows multiple threads to perform RMW operations through the same reference, without violating the extended borrow checking rules.
For example, operation `atomic_fetch_add_u32` has the following function signature:
#descendCode(newline-skip: -2.5em, numbering: false, ```rust
atomic_fetch_add_u32<r:prv, m:mem>(atom_ref:&r shrd m AtomicU32, val:u32) -[t:gpu.Thread]-> u32
```)

#parIndent The function takes two arguments: a shared reference to a memory location and a value to add to the memory location.
It must be called by a single thread and returns the value stored at the memory location before performing the RMW.

In the current version of #Descend RMW operations are performed with a relaxed memory ordering, which does not impose constraints on other reads and writes.
Implementations that require a more sophisticated use of atomics must resort to unsafe #Descend code, possibly using inlined CUDA code.
In future work, we would like to investigate weak memory models and other memory orderings such as sequential consistency and acquire-release.

== Escaping Restrictions Using Unsafe <subsec:unsafe>
For some algorithms, there is no statically known partitioning of the memory that #Descend's views can express.
Even when views can be used to express the general access pattern, indices and natural numbers must be statically guaranteed to be within array bounds or fulfill constraints such as a size being dividable by a specific number, e.g., the size of a `group` view must divide the size of the grouped array.
This can be a problem for such algorithms, for example for graph algorithms, where the nodes are often stored linearly in memory and referred to with an index that is read from memory or computed at runtime, depending on the shape of the graph.

#Descend offers programmers a way to escape these restrictions, enabling them to write programs that would otherwise not be expressible in #Descend -- at the cost of introducing unsafe blocks of code.
Preceding an expression with `unsafe` tells the type checker to not perform extended borrow checking as well as constraint checks.
For example, an optimized implementation of the Single-Source Shortest Path (SSSP) algorithm for GPU, chooses edges to process at runtime.
After choosing the edge, the index of the edge's destination node `dst` is read from memory and then the array `node_data` containing the data for all the graph's nodes is accessed as follows:
#descendCode(newline-skip: -2em, numbering: false, ```rust
unsafe &shrd (*(*graph).node_data)[dst]
```)

#parIndent Without `unsafe` the above line would not type check, as `dst` is not known statically when checking that the index is within the range of the array.
The SSSP implementation uses a highly optimized worklist to track nodes whose distances must be (re-)computed.
To avoid data races on this worklist while still being efficient, the implementation utilizes CUDA's weak memory model.
This use of atomics goes beyond what can currently be expressed in safe #descend-word.
Using `unsafe` we can write inline CUDA code to call directly into the existing worklist CUDA library.
`Unsafe` code lacks the strong safety guarantees and must be used with caution, but it greatly increases the usefulness of #Descend while we gradually work on increasing the expressiveness of safe code.

== Handling Separated Memories in #Descend <subsubsec:mem-and-borrow>
#parIndent #paragraph[Tracking Memory Spaces]
#Descend annotates all reference types with _address spaces_.
This is similarly done in CUDA, but CUDA does not have an address space for CPU pointers and generally does not strictly enforce their correct use.
In #descend-word, the `cpu.mem` address space comprises values stored in the CPU stack and heap.
For the GPU, we differentiate between the global `gpu.global`, shared memories `gpu.shared` and thread local memories `gpu.local`, which have separate address spaces.
Using execution resources, #Descend enforces that references are only dereferenced in the correct execution context, such as preventing dereferencing a GPU reference on the CPU.
#Descend also supports polymorphism over memory spaces, by introducing a type-level variable $m$ that is used in place for a concrete address space.

#paragraph[Allocating Memory]
Dynamic memory allocations, i.e., allocations on the CPU heap and in global GPU memory, are managed via unique smart pointers to ensure that they are freed safely without leaking memory.
We call their types \@-types, as they carry an annotation _at_ which address space they have been allocated.
The memory is freed when the smart pointer is destroyed at the end of a scope.
Therefore, our type `T @ cpu.mem` corresponds to `Box<T>` in Rust.
The following code shows how memory is allocated and initialized:
#descendCode(newline-skip: -2em, ```rust
{ let cpu_array: [i32,n] @ cpu.mem = CpuHeap::new([0;n]);
  { let global_array: [i32;n] @ gpu.global = GpuGlobal::alloc_copy(&cpu_array);
  } // free global_array
} // free heap_array
```)

#parIndent In the outer block, heap memory is allocated and initialized with an array of size `n` filled with $0$.
The smart pointer that manages the allocation is then stored in variable `cpu_array`.
In the inner block, GPU global memory is allocated for the data pointed to by `heap_array`, the data is copied to the GPU and the resulting smart pointer is stored in `global_array`.
The type annotations shown here are optional, but show the information stored in the type.

== Making Implicit Assumptions Explicit in #Descend <subsubsec:exec-gpu-program>
The CPU program is responsible for scheduling a GPU function for execution.
In #descend-word, this is a special function call, as in CUDA, where not just the function arguments are provided, but also the executing GPU grid is specified; here comprising 32 blocks with 32 threads each:
#descendCode(newline-skip: -2em, numbering: false, ```rust
scale_vec::<<<X<32>, X<32>>>>(&uniq vec);
```)

#parIndent In contrast to CUDA, in #descend-word, the GPU function signature carries the information on which grid configuration is allowed to execute the function:
#descendCode(newline-skip: -2em, numbering: false, ```rust
fn scale_vec(vec: &uniq gpu.global [i32; 1024]) -[grid: gpu.grid<X<32>, X<32>>]-> ();
```)

#parIndent #Descend checks that the call site and the function declaration matches, to ensure that the assumptions about how the function is written and how it is invoked do not diverge.
#Descend also supports polymorphism over grid sizes, allowing GPU functions to be written that, for example, launch as many threads as the size of the input array.
In this case, the call site specifies the concrete values that are used for instantiating the grid size variables.

The CPU thread waits for the GPU function call to finish, meaning there is an implicit synchronization of the GPU grid at the end of each GPU computation.


= The Type System of #Descend <sec:descend-types>
In this section, we present the formal foundations of #descend-word, including the syntax of terms and types, and the most important typing rules, explaining the formal reasoning behind ensuring safety.
Our type system is based on the formalization of Rust's type system in Oxide~#cite(label("DBLP:journals/corr/abs-1903-00982")).
A technical report with the full type system of #Descend is available at https://descend-lang.org.

== Syntax of Terms

#let Set(x) = ${space #x space}$
#let unop(x) = $minus.o #x$
#let binop(x, y) = $#x plus.o #y$
#let refop(x, y, z) = $\& #x space #y space #z$
#let idx(x, y) = $#x#`[`#y#`]`$
#let seq(x, y) = $#x space ; space #y$
#let forNat(n, ns, body) = {
  $#`for` space #n space #`in` space #ns space #Set(body)$
}
#let whileStmt(c, body) = $#`while` space #c space #Set(body)$
#let ifelseStmt(c, x, y) = $#`if` space #c space #Set(x) #`else` #Set(y)$

#[
  // LaTeX: `enlarge bottom by=-0.5cm` on the tcolorbox and `\\[-1em]` ending the caption
  #fig(
    placement: top,
    caption: [Formal syntax of #Descend terms#caption-newline(-1em)],
    {
      show: tabular-in("footnotesize")
      grammar-box(
        tentries(
          columns: (0.125cm, 0.125cm, 1.25cm, auto),
          ($t$, sdef, [], [Term:]),
          ([], [], $underline(l)$, [literal]),
          ([], [], $unop(t) | binop(t, t)$, [unary & binary operation]),
          ([], [], $p$, [place expression]),
          ([], [], $refop(r, omega, p)$, [reference/borrow]),
          ([], [], $p = t$, [assignment]),
          ([], [], $forNat(n, eta..eta, t)$, [static for-loop]),
          ([], [], $whileStmt(t, t)$, [while-loop]),
          ([], [], $ifelseStmt(t, t, t)$, [if-else]),
          ([], [], $seq(t, t)$, [sequence]),
        ),
        tentries(
          columns: (0.125cm, 0.125cm, 4.125cm, auto),
          ([], [], $""^r #`{` space overline(t) space #`}`$, [block]),
          ([], [], $#`let` space x: delta = t$, [definition]),
          ([], [], $#`let` (e) space x: delta$, [declaration]),
          (
            [],
            [],
            $f#`::`chevron.l overline(tau) chevron.r#`::`chevron.l e chevron.r#`(`overline(p)#`)`$,
            [function call],
          ),
          (
            [],
            [],
            $f#`::`chevron.l overline(tau) chevron.r#`::`#`<<<`cal(d), cal(d) ; overline(r), overline(delta)#`>>>` (overline(t))$,
            [kernel call],
          ),
          (
            [],
            [],
            $#`sched(`d#`)` space y space #`in` space e space #`{` space t space #`}`$,
            [schedule],
          ),
          (
            [],
            [],
            $#`split` (d) space e space #`at` space eta space {y => t#`,` space y => t}$,
            [split exec],
          ),
          ([], [], $#`sync` (e)$, [barrier]),
          ([], [], $#`unsafe` space t$, [unsafe]),
          ($omega$, sdef, $#`shrd` #opt #`uniq`$, [Borrowing Mode]),
        ),
      )
      v(-0.5cm) // tcolorbox `enlarge bottom by=-0.5cm`
    },
  ) <fig:syn-terms>
]


@fig:syn-terms shows the formal syntax of terms in #descend-word.
The entries in the left column are mostly standard.
Place expressions are terms that express memory accesses.
We discussed the grammar of place expressions already in @sec:place-expressions.
References are annotated to be either shared (the default) or unique.
There exist two kinds of loops: a statically evaluated for-loop over a range of natural numbers and a generic while-loop.
In the right column we start with blocks which introduce a new scope with a new lifetime under which to evaluate the nested terms.
Let-bindings introduce and initialize new variables.
New variables can also be declared without being initialized.
In this case, the variable can be annotated with an execution resource to enable declaring variables for a sub-execution resource that is scheduled over at a later point.
Function calls instantiate a polymorphic function $f$ with data types, lifetimes, memory spaces and statically evaluated natural numbers ($overline(tau)$), as well as an execution resource ($e$).
Kernel calls look similar to function calls, but no execution resource is provided.
Instead, we specify the dimensions of the grid that the kernel is executed with.
The #code[sched] operator takes a dimension and schedules the same computation over the sub-execution resources $y$ nested within execution resource $e$.
The #code[split] operator splits an execution resource into two independent parts along the given dimension at the provided position.
Within the block of the #code[split] each part can be referred to by the provided identifier and executes the given term.
It then specifies the computation each part performs within its body.
The barrier synchronization primitive synchronizes all threads within the provided execution resource.
#code[Unsafe] executes the nested term without the safety checks as explained in @subsec:unsafe.


== Syntax of Types

// Math helpers for the type system (macros.tex)
#let bsp = h(0.3em) // `~~` around `|` (visually measured from the reference PDF)
#let rsp = h(0.53em) // `~` next to a relation (explicit spacing replaces Typst's class spacing)
#let accA = math.upright("A")
#let Uniq = tt("uniq")
#let Shrd = tt("shrd")
#let UnitTy = tt("unit")
#let Bool = tt("bool")
#let tset(x) = $\{#sp #x #sp\}$
// amsmath `\boxed` = `\fbox`: `\fboxsep` (3pt) inside an `\fboxrule` (.4pt) frame; Typst
// centres the stroke on the box edge, so half the rule is added to the inset.
#let boxed(x) = box(
  stroke: tex-pt(0.4),
  inset: tex-pt(3) + tex-pt(0.4) / 2,
  $#x$,
)
#let loan(o, p) = $attach(#p, tl: #o)$
#let borrow(r, o, p) = $#tt("&")#r#sp#o#sp#p$
#let refty(r, o, m, d) = $#tt("&")#r#sp#o#sp#m#sp#d$
#let subst(x, y) = $\[#x colon.eq #y\]$
#let sched(d, y, e, t) = {
  $#tt("sched(")#d#tt(")")#sp#y#sp#tt("in")#sp#e#sp#tt("{")#sp#t#sp#tt("}")$
}
#let whilestmt(c, t) = $#tt("while")#sp#c#sp tset(#t)$
#let bold-op(x) = text(font: mainFont, weight: "bold", x)

// \typejudge{Δ}{Γ_g}{Γ}{Θ}{y:ε}{e}{A}{t}{δ}{Γ'}{A'}
#let typejudge(D, Gg, G, Th, Y, e, A, t, d, G2, A2) = {
  $#D thin ; #h(1em / 3) #G #bsp | #bsp #Y thin ; #h(1em / 3) #e #bsp | #bsp #A #rsp tack.r #h(0.2em) boxed(#t #rsp : #d) #rsp tack.l #rsp #G2 #bsp | #bsp #A2$
}
#let pljudge(D, Gg, G, Y, e, o, p, d) = {
  $#D thin ; #h(1em / 3) #G #bsp | #bsp #Y thin ; #h(1em / 3) #e #rsp attach(scripts(tack.r), t: #o, b: #tt("pl")) #p #rsp : #d$
}
#let accjudge(D, G, Th, Y, e, A, o, p, ps) = {
  $#D thin ; #h(1em / 3) #G #bsp | #bsp #Y thin ; #h(1em / 3) #e #bsp | #bsp #A #h(0.78em) scripts(tack.r)^#o #rsp #bold-op("borrow")^+ #sp #p => tset(#ps)$
}
#let borrowjudge(G, o, p, ps) = {
  $#G #rsp scripts(tack.r)^#o #rsp #bold-op("borrow") #sp #p => tset(#ps)$
}
#let rrjudge(D, G, m, a, b, G2) = {
  $#D thin ; #h(1em / 3) #G #rsp scripts(tack.r)^#m #rsp #a arrow.r.squiggly #b tack.l #G2$
}
#let execjudge(D, Y, e, eps) = $#D ; #sp #Y tack.r #e : #eps$

// mathpartir (mathpartir.sty v1.3.2) inference rules: `\inferrule[name]{premises}{conclusion}`.
// `premises` is an array of lines (`\\\\`); a line is an array of premises (`\\`).
#let strut = box(width: 0pt, height: 1em, baseline: 0.3em)
// `\mpr@inferrule`: every premise line is an `\hbox{\strut ...}` (`\mpr@htovlist`) stacked in a
// \vbox under `\mpr@rulelineskip` (`\lineskiplimit=.3em`, `\lineskip=.2em`, mathpartir.sty
// L54). Struts touch (.7 + .3 \baselineskip), so the interline glue would be <= 0 and TeX puts
// `\lineskip` between the lines instead. The same glue separates the name
// (`\TirNameStyle` = `\small\textsc`, L411) from the rule, a display-style fraction
// (`\mpr@@fraction`, `\over`).
#let inferrule(name: none, premises: (), conclusion) = context {
  let andskip = 2em.to-absolute() // `\mpr@andskip`, natural width
  let bs = par.leading + 1em.to-absolute()
  let line-strut = box(
    width: 0pt,
    height: bs,
    baseline: strut-depth-ratio * bs,
  )
  // A TeX line is as high and deep as its tallest item; a Typst line sizes inline math by the
  // text edges only, so a second strut carries the content's real extent (e.g. `\boxed`).
  let content-strut(body) = {
    let bounds(top, bottom) = {
      measure({
        set text(top-edge: top, bottom-edge: bottom)
        body
      }).height
    }
    let total = bounds("bounds", "bounds")
    let desc = total - bounds("bounds", "baseline")
    box(width: 0pt, height: total, baseline: desc)
  }
  let tex-line(body) = box(line-strut + content-strut(body) + body)
  let lines = premises.map(l => {
    let l = if type(l) == array { l } else { (l,) }
    tex-line(l.join(h(andskip)))
  })
  let lineskip = 0.2em.to-absolute()
  let num = stack(dir: ttb, spacing: lineskip, ..lines.map(l => align(
    center,
    l,
  )))
  let rule = math.equation(
    block: false,
    math.display(math.frac(num, tex-line(conclusion))),
  )
  if name == none { return box(rule) }
  // `\vbox{\hbox{name}\box0}`: the name sits at the rule's left edge
  let small-size = acm-config-state.get().scale.small.at(0)
  box(stack(
    dir: ttb,
    spacing: lineskip,
    align(left, text(
      size: small-size,
      top-edge: "bounds",
      bottom-edge: "bounds",
      smallcaps(name),
    )),
    rule,
  ))
}

// `mathpar`: rules flow into rows; leftskip/rightskip `0pt plus .5fil`, separation
// `\mpr@andskip` (`2em plus .5fil`). Rows are separated by `\MathparLineskip`
// (`\lineskip=1.2em`, also the `\lineskiplimit`). The environment is a display (`$$`)
// that opens a paragraph, so TeX emits an empty line, then the display with the short
// skips: `\abovedisplayshortskip` (0 in amsart) plus the interline `\lineskip` (1pt) above,
// `\belowdisplayshortskip` (amsart: `\smallskipamount`) below.
#let mathpar(gap: 2em, ..rules) = context {
  let gap = gap.to-absolute()
  let row-gap = 1.2em.to-absolute()
  v(tex-pt(1))
  layout(size => {
    let rows = ((),)
    let cur = 0pt
    for r in rules.pos() {
      let w = measure(r).width
      if rows.at(-1).len() > 0 and cur + gap + w > size.width {
        rows.push(())
        cur = 0pt
      }
      if rows.at(-1).len() > 0 { cur += gap }
      cur += w
      rows.at(-1).push(r)
    }
    stack(dir: ttb, spacing: row-gap, ..rows.map(row => {
      let cols = (0.5fr,)
      let cells = ([],)
      for (i, r) in row.enumerate() {
        if i > 0 {
          cols += (gap, 0.5fr)
          cells += ([], [])
        }
        cols += (auto,)
        cells.push(r)
      }
      cols.push(0.5fr)
      cells.push([])
      grid(columns: cols, align: bottom, ..cells)
    }))
  })
  v(skips-for(par.leading + 1em.to-absolute()).small)
}

#fig(
  placement: top,
  caption: [Formal syntax of kinds and types in #descend-word.],
  {
    show: tabular-in("footnotesize")
    grammar-box(
      centered: true,
      align-right: right, // `\begin{tabular}[t]{ l | r }`
      tentries(
        columns: (0.125cm, 0.125cm, 3.25cm, auto),
        (
          $kappa$,
          sdef,
          $#tt("dty") #opt #tt("rgn") #opt #tt("mem") #opt #tt("nat")$,
          [Kinds],
        ),
        (
          $cal(k)$,
          sdef,
          $alpha #opt cal(r) #opt cal(m) #opt cal(n)$,
          [Type identifier],
        ),
        ($tau$, sdef, $delta #opt rho #opt mu #opt eta$, [Types]),
        (
          [],
          [],
          $chevron.l overline(k : kappa) chevron.r chevron.l y : epsilon chevron.r \(overline(e #sp delta)\) limits(arrow.r)^e delta, A$,
          [Function Types],
        ),
        ($delta$, sdef, [], [Data Types:]),
        ([], [], $alpha$, [type variable]),
        (
          [],
          [],
          $#tt("bool") #opt #tt("int") #opt #tt("float") #opt #tt("AtomicU32")$,
          [base types],
        ),
        ([], [], $(delta_1, ..., delta_n)$, [tuple type]),
        (
          [],
          [],
          $[delta ; #sp eta] #opt bracket.l.stroked delta ; eta bracket.r.stroked$,
          [array & view type],
        ),
        ([], [], $#tt("&")rho #sp omega #sp mu #sp delta$, [reference type]),
        ([], [], $delta #sp @ #sp mu$, [at-type]),
        ($rho$, sdef, $cal(r) #sp #[|] #sp r$, [Lifetimes:]),
        (
          $eta$,
          sdef,
          $n #sp #[|] #sp underline(eta) #sp #[|] #sp eta plus.o eta$,
          [Natural Numbers:],
        ),
      ),
      tentries(
        columns: (0.125cm, 0.125cm, 1.75cm, auto),
        ($mu$, sdef, $#tt("cpu.mem")$, [Memory Spaces:]),
        (
          [],
          [],
          $#tt("gpu.global") #sp #[|] #sp #tt("gpu.shared") #sp #[|] #sp #tt("gpu.local")$,
          [],
        ),
        ([], [], $cal(m)$, []),
        ($epsilon$, sdef, $#tt("Any")$, [Execution Resource Types:]),
        ([], [], $#tt("cpu.Thread")$, []),
        ([], [], $#tt("gpu.Grid") #sp di #sp di$, []),
        ([], [], $#tt("gpu.BlockGrp") #sp di #sp di$, []),
        ([], [], $#tt("gpu.Block") #sp di$, []),
        ([], [], $#tt("gpu.ThreadGrp") #sp di$, []),
        ([], [], $#tt("gpu.WarpGrp") #sp eta$, []),
        ([], [], $#tt("gpu.Warp")$, []),
        ([], [], $#tt("gpu.Thread")$, []),
      ),
    )
    v(-0.5cm) // tcolorbox `enlarge bottom by=-0.5cm`
  },
) <fig:syn-types>

@fig:syn-types shows the formal syntax of kinds and types.
There are four different kinds: Data types, lifetimes, memory spaces and natural numbers.
We syntactically distinguish between identifiers that have one of these kinds for readability.

#Descend types are either one of these four kinds or function types.
Function types are polymorphic over types and execution resources, beginning with a list of type identifiers each annotated with their kind, followed by the identifier for an execution resource, annotated with its execution resource type.
Each parameter has a data type and belongs to an execution resource.
Execution resource types ($epsilon$) are used to annotate which execution resources a concrete function can be instantiated with.
The execution resource types model the runtime hierarchy and track dimensions of execution resources.
This allows for writing functions that must fulfill certain requirements such as being executed by a full block.
We currently restrict function parameters and return types to be data types, ruling out higher-order functions in #descend-word, as it is not straightforward to implement higher-order functions efficiently on the GPU.
The execution resource which must execute the function is written above the arrow.
An access context $accA$ tracks which place expressions were accessed within the function in order to allow checking for data races.

Data types contain the standard scalar and tuple types.
Array and View types are indexed by their size which is tracked symbolically in the type.
We model reference types similarly to Oxide.
The lifetime $rho$ keeps track of which place expression the reference possibly refers to.
They can either be concrete lifetimes ($r$), or abstract lifetime variables ($cal(r)$).
Lifetimes have been formalized and explained in Oxide~#cite(label("DBLP:journals/corr/abs-1903-00982")) and FR~#cite(label("DBLP:journals/toplas/Pearce21")).
The reference is marked as either $Uniq$ or $Shrd$.
We also track the memory space $mu$ the reference points to.
The possible memory address spaces are show on the right side of the figure.
They represent the address spaces of the GPU memory hierarchy together with an abstract memory referred to by an identifier.
At-types track which memory space their allocated value is stored in.

== Typing Rules <subsec:typing-rules>

#let ye = $y : epsilon$
#let isPlace = $"isPlace"$
#let isCopyable = $"isCopyable"$

#fig(
  placement: top,
  caption: [Important typing rules in #Descend for accessing memory for writing and reading and performing the extended borrow safety checks.],
  {
    set text(size: 8pt)
    mathpar(
      inferrule(
        name: [T-Write-Local],
        premises: (
          $isPlace(p)$,
          $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, t, delta_t, Gamma', accA')$,
          ($Gamma'(p) = \(delta_p, e_p\)$, $e = e_p$),
          $rrjudge(Delta, Gamma', =, delta_t, delta_p, Gamma')$,
          $borrowjudge(Gamma', Uniq, p, loan(Uniq, p))$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, p #rsp = #rsp t, UnitTy, Gamma'\[p arrow.r.bar delta_t\], accA')$,
      ),
      inferrule(
        name: [T-Write-SharedMem],
        premises: (
          ($not#h(0pt) isPlace(p)$, $ye tack.r e : #tt("gpu.Thread")$),
          $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, t, delta_t, Gamma', accA')$,
          $pljudge(Delta, Gamma_g, Gamma', ye, e, Uniq, p, delta_p)$,
          $rrjudge(Delta, Gamma', +, delta_t, delta_p, Gamma'')$,
          $accjudge(Delta, Gamma', Theta, ye, e, accA', Uniq, p, overline(loan(Uniq, p')))$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, p #rsp = #rsp t, UnitTy, Gamma'', accA'\, overline(ell))$,
      ),
      inferrule(
        name: [T-Read-By-Copy],
        premises: (
          ($isPlace(p)$, $isCopyable(delta)$),
          $pljudge(Delta, Gamma_g, Gamma, ye, e, Shrd, p, delta)$,
          $accjudge(Delta, Gamma, Theta, ye, e, accA, Shrd, p, overline(loan(omega, p')))$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, p, delta, Gamma, accA)$,
      ),
      inferrule(
        name: [T-Read-By-Move],
        premises: (
          ($isPlace(p)$, $not#h(0pt) isCopyable(delta)$),
          $pljudge(Delta, Gamma_g, Gamma, ye, e, Uniq, p, delta)$,
          $accjudge(Delta, Gamma, Theta, ye, e, accA, Uniq, p, loan(Uniq, p))$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, p, delta, Gamma\[p arrow.r.bar delta^dagger\], accA)$,
      ),
      inferrule(
        name: [T-Read-SharedMem],
        premises: (
          ($not#h(0pt) isPlace(p)$, $isCopyable(delta)$),
          $pljudge(Delta, Gamma_g, Gamma, ye, e, Shrd, p, delta)$,
          $accjudge(Delta, Gamma, Theta, ye, e, accA, Shrd, p, overline(loan(omega, p')))$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, p, delta, Gamma, accA\, overline(ell))$,
      ),
      inferrule(
        name: [T-Borrow],
        premises: (
          ($not#h(0pt) isPlace(p)$, $Gamma(r) = emptyset$),
          $pljudge(Delta, Gamma_g, Gamma, ye, e, omega, p, delta)\, #sp mu$,
          $accjudge(Delta, Gamma, Theta, ye, e, accA, omega, p, overline(loan(omega, p')))$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, borrow(r, omega, p), refty(r, omega, mu, delta), Gamma, accA)$,
      ),
    )
  },
) <fig:typing>

#paragraph[Typing judgement]
The main typing judgement is fairly involved with multiple environments tracking various kinds of information.
The typing judgement considers information about the kinds of type variables ($Delta$), the types of local variables inside functions and active borrows ($Gamma$), the execution resource $e$ executing the current term and possibly an execution resource identifier annotated with an execution resource type ($y : epsilon$).
The access environment $accA$ tracks which place expressions have been accessed previously and are not safe to access without a synchronization.
The typing judgement is flow-sensitive, meaning that the typing and access environments change during the typing process.
For example when accessing an owned value we are not allowed to access it again (as it has been moved) and, therefore, it is marked as moved in the resulting typing environment.
Therefore, the typing judgement looks like:
$
  typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, t, delta, Gamma', accA')
$
This says that term $t$ has data type $delta$ under the mentioned environments and produces the updated typing environment $Gamma'$ and access environment $accA'$.
For readability, we omit the global program environment $cal(P)$ containing all function definitions, required for type checking function calls.

#paragraph[Typing Rules]
We focus on the important typing rules shown in @fig:typing and #ref(<fig:typing2>, supplement: none).
They give an overview of the most important features for avoiding data races and undefined behavior in #descend-word.
The rules are based on Oxide and adjusted to the additional requirements of GPUs with our execution resources and extended place expression syntax.

The two rules in the first row type check the writing of a term $t$ to a place expression $p$.
The #smallcaps[T-Write-Local] applies if $p$ _is a place_, meaning that it does not contain dereferencing operators.
This implies that $p$ is in private memory and not a reference to addressable memory shared between threads, and, therefore, it is not possible to create a data race when writing to it.
When type checking that the term $t$ has type $delta_t$ we produce updated typing and access environments $Gamma'$ and $accA'$.
As $p$ must be a variable or projection we can directly access its type $delta_p$ from the typing enviroment $Gamma'$ rather than performing an additional type check.
We enforce that only the execution resource owning a place writes to it by checking that $e$ and $e_p$ are equivalent.
Next, we check that the types of the left $delta_p$ and right $delta_t$ side are equal except for their lifetimes, where we insist the that the lifetime in $delta_t$ outlives the lifetime in $delta_p$.
Finally, the rule requires that the place expression must be borrowable uniquely under $Gamma'$, i.e., after $t$ is evaluated.
The right-hand side of the borrowing judgement shows the set of all aliases for $p$, annotated with their borrowing mode.
In this case, since there are no references used in $p$, this set must not contain any place expressions besides $p$.
After performing all these checks, in the conclusion, the typing environment is updated such that $p$ is assigned data type $delta_t$, to reflect the change of the value in $p$.

Rule #smallcaps[T-Write-SharedMem] specifies when a term $t$ can be written through a reference to memory that is possibly shared between threads.
We must ensure that only singular threads write to a shared memory location.
This is formalized by requiring the current execution resource to have execution resource type $#tt("gpu.Thread")$.
We perform the same type check for $t$ and also check the type of the place expression $p$.
The place expression typing judgement $scripts(tack.r)_#tt("pl")$ assigns a type to every place expressions and makes sure that dereferencing does not violate the borrowing mode and that the value in $p$ was not moved out.
Instead of performing a simple borrowing check, we perform the extended borrow check described before in section 3.
This judgement makes sure that the ownership of $p$ can be narrowed to the current execution resource and that an access to the shared memory does not conflict with a previous access that was tracked in $accA'$.
Like the normal borrow checking judgement, the extended borrow judgement specifies all existing aliases for $p$ (the place expression itself included) in $overline(loan(omega, p'))$.
When all checks succeed, all aliases are appended in the conclusion to the access environment to remember the shared memory access.

There are three rules that check whether memory can be read through a place expression.
Rule #smallcaps[T-Read-By-Copy] checks that the value in $p$ can be read if $p$ does not refer to shared memory and its value is copyable, as indicated by its data type.
The extended borrow check makes sure that the ownership of $p$ can be narrowed to the current execution resource.
The next rule, #smallcaps[T-Read-By-Move], is very similar, however it applies when the value in $p$ is only movable.
In this case the typing environment resulting from the type check is updated to reflect that the value of $p$ was moved out.
The third rule #smallcaps[T-Read-SharedMem] checks whether it is possible to read from shared memory through references.
If the rule succeeds, the access environment is updated to reflect that $p$ was accessed sharedly.
The #smallcaps[T-Borrow] rule makes sure that only memory locations that are safe to access are borrowed.

#fig(
  placement: top,
  caption: [Typing rules for barrier synchronization, scheduling computations over the execution hierarchy, and conditional execution with a while loop.],
  {
    set text(size: 8pt)
    mathpar(
      inferrule(
        name: [T-Sync],
        premises: (
          ($e approx e'$, $execjudge(Delta, ye, e', epsilon')$),
          $epsilon' in tset(#tt("gpu.Block") #sp di\, #sp #tt("gpu.Warp"))$,
          $accA' = tset(attach("removeSelectAfter", tl: omega)(e', p) #sp | #sp loan(omega, p) in accA)$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, y#[:]epsilon, e, accA, #tt("sync")\(e'\), UnitTy, Gamma, accA')$,
      ),
      inferrule(
        name: [T-Sched],
        premises: (
          (
            $execjudge(Delta, ye, e', epsilon')$,
            $e approx e'$,
            $e'' = e.#tt("forall")\(d\)$,
          ),
          $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e'', accA, tset(t subst(y', e'')), UnitTy, Gamma', accA')$,
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, y#[:]#sp epsilon, e, accA, sched(d, y', e', t), UnitTy, Gamma', accA')$,
      ),
      inferrule(
        name: [T-While],
        premises: (
          (
            $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, t_c, Bool, Gamma', accA')$,
            $typejudge(Delta, Gamma_g, Gamma', Theta, ye, e.#tt("cond"), accA', t, UnitTy, Gamma'', accA'')$,
          ),
          (
            $typejudge(Delta, Gamma_g, Gamma'', Theta, ye, e, accA'', t_c, Bool, Gamma'', accA'')$,
            $typejudge(Delta, Gamma_g, Gamma'', Theta, ye, e.#tt("cond"), accA'', t, UnitTy, Gamma'', accA'')$,
          ),
        ),
        $typejudge(Delta, Gamma_g, Gamma, Theta, ye, e, accA, whilestmt(t_c, t), UnitTy, Gamma'', accA'')$,
      ),
    )
  },
) <fig:typing2>

Rule #smallcaps[T-Sync] in @fig:typing2 checks whether the synchronization of execution resource $e'$ can be performed under current execution resource $e$.
If this is the case, it updates the access environment $accA'$ to reflect that accesses that would lead to a data race before the synchronization are safe again.

Rule #smallcaps[T-Sched] shows the requirements for scheduling terms over sub-execution resources.
The execution resource $e'$ to schedule over must be well-typed and equivalent to the current execution resource $e$.
This execution resource is then quantified by a $#tt("forall")\(d\)$ forming $e''$, to indicate that each sub-execution resource in the given dimension $d$ is scheduled over.
Term $t$ with every $y'$ subsituted by $e''$ is then type checked under the same execution resource.

Rule #smallcaps[T-While] shows how the system tracks that a term is evaluated within a conditional branch, in this case a loop body.
First a standard check makes sure that the term containing the condition has type $Bool$.
Then the body of the loop is is checked under the current execution resource that is marked as being within a conditional branch (using the $e.#tt("cond")$ notation), producing updated typing and access environments.
Under these updated environments the loop condition and body are checked again, to reflect the fact that there are memory accesses happening in the loop body that may affect later iterations.

#smallskip
A technical report with the full type system of #Descend is available at https://descend-lang.org.

// Evaluation
= Code Generation and Evaluation <sec:eval>
In this section, we give a brief overview of #Descend's code generator and show that our code generator translates programs written in #Descend's holistic programming model into CUDA programs using the kernel programming model, without sacrificing performance.

#paragraph[Code Generation]
The #Descend compiler translates #Descend code into CUDA C++ code.
#Descend CPU functions are translated into C++.
Functions that are run on the GPU are translated into CUDA kernels.
Before generating code, we inline function calls for functions whose execution resources are not a full grid on the GPU or thread on the CPU, e.g. functions executed by GPU blocks.

In CUDA's kernel programming model, all blocks and threads work concurrently.
This is exactly what the nested schedule primitives in #Descend are expressing.
Therefore, $#tt("sched")$ does not appear in generated CUDA code, except for a scope that is introduced for its body.
The bound execution resource variable is compiled into the equivalent index identifying the thread or block in CUDA.
Block and thread indices are used when translating selections over place expressions into raw memory indices.
When selecting from or indexing into a view, these indices are transformed to express the access patterns these views describe.
This process is performed in reversed order, starting with the view that was applied last.
Each view takes the previous index and transforms it until the resulting index expresses a combination of all views.
The remaining #Descend syntax is translated straightforwardly, dropping static information that is not required in CUDA C++, such as memory annotations on reference types.

#paragraph[Experimental Setup]
We performed an experimental evaluation under CentOS 7 and CUDA 12.2.0 in combination with GCC 10.2.0 on an NVIDIA A100 and a 2080 Ti GPU.
We compare seven common GPU benchmarks: transpose, reduction, scan, histogram, Jacobi SVD, a naive matrix multiplication and a more sophisticated general matrix multiplication.
Each algorithm was implemented in #Descend from which we generated CUDA kernels that we call from handwritten benchmarking code.
All experiments except Jacobi SVD were run for three different memory sizes: small, medium and large.
We ran each benchmark 100 times, and report the median kernel runtimes.

We additionally implemented an SSSP kernel by calling functions in an existing CUDA artifact.
In order to get the artifact to run, we had to use CUDA 10.1.243 and GCC 8.3.0 with the 2080 Ti.
We ran the benchmark 1000 times for each input graph.

#fig(
  placement: top,
  caption: [Relative runtimes of benchmarks in CUDA and Descend. A higher bar indicates better performance.],
  image("tex/img/plot.pdf", width: 88%),
) <fig:measures>

#paragraph[Experimental Evaluation of Benchmarks]
@fig:measures shows the performance comparison for our first seven benchmarks.
The simple matrix _Transpose_ benchmark was shown in the introduction in @lst:descend-transpose-example.
The _Reduce_ benchmark performs a block-wide tree-reduction.
The _Scan_ benchmark is based on the implementations by #cite(label("scan"), form: "prose") and #cite(label("DBLP:conf/europar/PizzutiSD22"), form: "prose") performing iterative upsweep and downsweep phases, as briefly discussed in @sec:descend, in which the memory that each thread owns changes between iterations and the amount of active threads decreases and then increases again.
The _Histogram_ benchmark computes a GPU-wide histogram, showcasing the use of atomic RMW operations in #descend-word.
The _JacobiSVD_ benchmark is taken from the ArrayFire project #cite(label("Yalamanchili2015")) and computes a block-wide single value decomposition of a matrix in shared memory.
This benchmark is interesting because an earlier implementation of the benchmark contained a data race, as shown by #cite(label("DBLP:conf/icse/WuOZZ0Z20"), form: "prose"), that #Descend successfully prevents from being introduced.
The kernel is written for a fixed input size and executed by only a single block, which is why it was benchmarked using only one memory size.
_Matrix Multiply_ is a naive implementation of matrix multiplication and _GEMM_ is a more complex tiled matrix multiplication, based on code generated from Lift #cite(label("DBLP:conf/cases/SteuwerRD16")), using shared memory.
We believe that these benchmarks show that we are able to express a reasonably diverse set of applications in #descend-word.

@fig:measures shows that the code generated from #Descend implementations is on par with CUDA code.
The GEMM implementation of #Descend is consistently 20--30% faster than the CUDA implementation.
We closely investigated the differences between the generated #Descend code and the CUDA version.
While both versions implement the exact same tiling optimization and access memory in exactly the same way, the differences are due to the fact that loops are unrolled manually in the CUDA version whereas #Descend generates structured loops, with statically known loop bounds, that the underlying CUDA compiler can decide to unroll or not.

#fig(
  placement: top,
  caption: [Relative runtimes of SSSP in CUDA and Descend. A higher bar indicates better performance.],
  image("tex/img/sssp.pdf", width: 88%),
) <fig:sssp>

#smallskip
_Experimental Evaluation of the SSSP Application_
Graph algorithms such as the single-source shortest path (SSSP) are challenging to express in #descend-word, as we already described in @subsec:unsafe.
An efficient worklist implementation by #cite(label("Wang2021"), form: "prose") is long and complex with almost 2k lines of code and exploiting advanced features of CUDA's weak memory model.
Nonetheless, we implemented the SSSP algorithm in #Descend making direct use of the CUDA worklist implementation.
For that we introduce $10$ helper functions performing operations on the worklist and abstracting the use of other third party CUDA libraries such as CUB.
Within these helper functions we use unsafe inline CUDA code to call the existing CUDA implementations, which gave us a quick way of introducing a #Descend API for them.
We also had to use $#tt("unsafe")$ every time (14 times) we access graph data, because the indices used for the accesses are read from memory at runtime.
This approach is helpful for implementing complex programs that we can express in safe #Descend in order to translate them gradually or for applications such as SSSP for which safe #Descend is not expressive enough, yet.
Additionally, the algorithm makes use of warp-level shuffle instructions that we introduced in safe #descend-word.
@fig:sssp shows that the code we generate from our #Descend implementation has performance on par with the reference CUDA implementation.

= Related Work <sec:relatedWork>

#paragraph[Unsafe GPU Programming Systems]
CUDA~#cite(label("DBLP:journals/queue/NickollsBGS08")) from NVIDIA is most likely the most popular GPU programming language.
OpenCL~#cite(label("opencl")) and more recently SYCL~#cite(label("sycl")) are vendor independent languages following very similar designs, but lacking some of the more recent features of CUDA.

Many language bindings for other languages have been built, such as PyCUDA/PyOpenCL~#cite(label("DBLP:journals/pc/KlocknerPLCIF12")) in Python, exposing the CUDA programming model unchanged.
For Rust, #cite(label("DBLP:conf/ipps/HolkPCLM13"), form: "prose") propose an initial solution to express GPU programs.
However, GPU programs written in this extension are inherently unsafe.
GPU kernels are written in unrestricted Rust, which can result in programs that cannot be compiled for the GPU.
Furthermore, GPU kernels are implemented in the traditional CUDA kernel programming model, maintaining all the problems identified in @sec:gpu-programming-difficult.
For example, dynamic indexing is the only way of expressing data accesses for different threads and therefore depends on dynamically determined thread indices.
In order to guarantee memory safety, thisc would require dynamic index out-of-bounds checks, which are explicitly disabled for GPU kernels.
Additionally, the GPU memory hierarchy is not exposed, meaning that there is no way to use the fast on-chip shared memory.

X10 #cite(label("workshop/x10/IBM11")) is a parallel research language following the Asynchronous Partitioned Global Address Space (APGAS) programming model.
It was designed without a specific focus on GPU computing, with a broader goal to facilitate parallel distributed programming on heterogeneous hardware.
The fundamental concept in APGAS is a _place_ which contains activities that operate on state.
Places are mapped to hardware, e.g. an x86 core, a cluster node or a GPU.
Places are hierarchically structured, and have access to a copy of their ancestor's memory.
For GPU programs in X10, a place that is mapped to a GPU creates places for each block which create places that are mapped to each thread.
This leads to a holistic top-down hierarchical description of a GPU program, similar to #descend-word.
However, in contrast to #descend-word, X10 focuses on a general programming model that works across distributed heterogeneous hardware.
In #descend-word, we specifically focus on providing safety for GPU programming, which X10 does not provide.
For example, X10 allows explicit indexing from threads into shared memory locations, which may lead to data races.

Sequoia #cite(label("fatahalian2006sequoia")) is a programming model focusing on abstractly exposing memory hierarchies, enabling programmers to write portable programs that still focus on the different levels of the memory hierarchy.
Communication between memory modules is described in an abstract way, such that it is possible to generate different implementations for it.
Parallel computations are expressed in the form of independent tasks that work on their own isolated address spaces.
Tasks are mapped to the hardware using predefined parallel mapping constructs and data is passed from calling tasks to subtasks, thereby forming an execution and memory hierarchy.
Tasks can have multiple implementations to choose from for the different contexts in which they are being used.
While Sequoia was originally developed for the Cell processor, it supports compiling to CUDA #cite(label("bauer2010sequoia++")), but to generate efficient programs using shared memory, tasks operate on shared memory, enabling the possibility of data races and making Sequoia unsafe.

#paragraph[Safe GPU Programming Systems]
There is a group of array languages with the goal of providing safe abstractions for high-performance GPU programming following functional ideas.
In these languages, programs are safe by construction and are based on predefined patterns such as _map_ and _reduce_ to describe computations at a high level, from which they generate low-level GPU code.

Futhark~#cite(label("DBLP:conf/pldi/HenriksenSEHO17")) is a functional Haskell-like language that focuses on expressing practical high-performance GPU programs in a functional style.
Because of its functional nature, Futhark programs do not express memory accesses explicitly.
The compiler lowers the functional programs into different IRs, introducing explicit memory accesses and imperative programming constructs.
The IRs are used to determine access patterns and other optimizations.

Lift~#cite(label("DBLP:conf/cgo/SteuwerRD17")) and its spiritual successor Rise~#cite(label("DBLP:journals/pacmpl/HagedornLKQGS20"))#cite(label("DBLP:journals/corr/abs-2201-03611")) consist of a high- and low-level functional language.
High-level programs are automatically rewritten into equivalent low-level programs that specify how to map computation to the GPU, enabling automatic exploration of implementations for high-level programs.
Low-level programs are then executed to find the fastest performing one.
Accelerate~#cite(label("DBLP:conf/icfp/McDonellCKL13")) enables expressing and executing parallel programs, including for the GPU, from within Haskell programs.

In comparison to all these approaches, #Descend is more explicit about memory accesses, giving the user control about which thread accesses which memory location at which time.

#paragraph[GPU Verification Tools]
One of the main goals of #Descend is to avoid data races.
There is previous work on static data race detection tools for GPUs like GPUVerify~#cite(label("DBLP:conf/oopsla/BettsCDQT12")) and Faial~#cite(label("DBLP:conf/cav/CogumbreiroLRZ21")).
These tools analyze CUDA C code attempting to detect data races.
Of course, the analyzed code may still contain other problems that we mentioned in this paper and #Descend is capable to prevent statically.
GKLEE~#cite(label("DBLP:conf/ppopp/LiLSGGR12")) and SESA~#cite(label("DBLP:conf/sc/LiLG14")) perform symbolic execution to find correctness and performance problems within GPU kernels.

#paragraph[Formalizations of Rust]
Rust's ownership, borrowing and lifetimes have been formalized in the FR Language~#cite(label("DBLP:journals/toplas/Pearce21")) and Oxide~#cite(label("DBLP:journals/corr/abs-1903-00982")).
FR focuses on the core ideas of borrowing and lifetimes, and the way they are implemented for current Rust versions, while maintaining a maximally simple language with possible extensions.
Some practical features of Rust are not modelled in FR.
Oxide, which was a major basis for our work, focuses on borrowing rules of a new version of the borrow checker that is currently in development.
Furthermore, it formalizes other language features of Rust, such as polymorphic functions, slices, which can be seen as an early inspiration for #Descend's views and loops which are required for most practical applications.
Like Rust, these languages are not able to target GPUs.

= Conclusion <sec:conclusion>
GPU programming is notoriously challenging, but with #descend-word, we have demonstrated that it is possible to achieve the same performance as CUDA while guaranteeing memory safety and statically rejecting programs with data races and incorrect synchronizations.
#Descend assists programmers in managing CPU and GPU memory and enforcing previously implicit assumptions about the parallel execution of GPU code.
#Descend extends Rust's formal type system with _execution resource_ and _views_ to implement an _extended borrow checking_ for ensuring safe memory accesses on the GPU.

Our evaluation shows that #Descend is expressive enough to write programs that achieve performance on-par with the handwritten CUDA implementations while providing strong static safety guarantees.
Using limited $#tt("unsafe")$ code expands the expressiveness to applications for which guaranteeing safety statically is currently not possible.

Of course, #Descend is only one point in the design space of GPU programming languages.
It uniquely combines the imperative nature and low-level control of languages like CUDA and OpenCL with the safety of higher level languages like Rise and Futhark.
We believe that this is a particularly interesting point in the design space that deserves more attention, as we can (largely) maintain the familiar imperative programming style that gives programmers low-level control, while guaranteeing data race freedom.
We hope that #Descend will spark interest in exploring alternative GPU programming language designs.

#bibliography("tex/bib.bib")
