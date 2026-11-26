<!-- SPDX-License-Identifier: CC-BY-4.0
Licensed under Creative Commons Attribution 4.0 International; https://creativecommons.org/licenses/by/4.0/ . See LICENSE-CC-BY-4.0 at repository root. -->
# The Cyclic framework reference

Read [cyclic.pdf](cyclic.pdf) or start from [cyclic.tex](cyclic.tex). This manual
follows the modular mathematical style and local build workflow of
[`LPL/tex`](../../LPL/tex/README.md). Its notation, sources, and tooling are
self-contained in this directory.

It covers both generic modules, `Relations.v` and `Framework.v`: the object-logic
interface, semantic rule obligations, graph builders and scripts, relation and
path closure, structural checks, liveness, finite trace witnesses, semantic
certificates, and the complete well-founded descent argument. It distinguishes
raw Boolean acceptance from the semantic evidence required by the generic
soundness theorem. No raw-check reflection or completeness theorem is assumed.

## Build

```sh
cd Rocq-copy/Cyclic/tex
make
```

Requirements: Python 3, Make, pdfLaTeX, and the standard LaTeX packages listed
in [setup.tex](setup.tex). No network, bibliography processor, shell escape,
external notation package, or LPL build is needed. The build uses three LaTeX
passes, stores auxiliary files and `compile.log` in `build/`, and copies the
final PDF to `cyclic.pdf`, where relative source links resolve.

If your default `pdflatex` selects MiKTeX with an unwritable configuration and
TeX Live is available, use:

```sh
make PDFLATEX=/usr/bin/pdflatex
```

An optional `make loop` uses `latexmk` for continuous preview. There is no
deleting cleanup target.

## Compile the example

[quickstart.v](quickstart.v) defines a one-judgment object logic, constructs a
two-node cyclic graph, supplies all semantic certificate fields, and proves
`forall n : nat, n + 0 = n` using `certificate_sound`. The counterstep handles
the zero case and decreases the world at a successor; it does not invoke a
prior proof of the global theorem. Negative checks cover a flat witness, an
open root, a self-backlink, and sticky script failure.

```sh
make check-rocq
```

This requires Rocq (validated with 9.1.0). It builds only the two generic modules
through the parent Makefile, then compiles the example with
`-Q ../.. CyclistRocq`. Example compilation artifacts and `quickstart.log` stay
in `build/`; the core build uses its existing artifact locations. The log also
contains `Print Assumptions addition_zero_from_cycle` output. The documentation
checks and PDF build do not implicitly compile Rocq.

## Source correspondence

```sh
make check
```

Every `\rocq{file}{declaration}` reference is checked against the local source.
[DECLARATIONS.md](DECLARATIONS.md) provides declaration links and recorded line
numbers. [sources.json](sources.json) stores SHA-256 hashes of the two core
modules and the example. The checker also validates section inclusion, labels,
cross-references, and unfinished text markers. These checks detect drift and
broken links; they do not prove mathematical equivalence or typecheck Rocq.

After reviewing theory changes against the exposition, update the snapshot
explicitly and rebuild:

```sh
make refresh
make check-rocq
make
```

## Layout

| File | Contents |
| --- | --- |
| `cyclic.tex` | Master document, abstract, reading guide, contents |
| `setup.tex`, `cyclic.sty` | Typography, theorem environments, notation |
| `overview.tex` | Scope, conventions, evidence levels, limitations |
| `theory.tex` | `THEORY`, ranks, edges, local rule and axiom obligations |
| `graphs.tex` | Nodes, builders, backlinks, scripts, sticky failure |
| `relations.tex` | Slopes, list representation, composition, closures, loop test |
| `checking.tex` | Structural, relational, liveness, and witness checks |
| `certificates.tex` | Semantic fields, integration obligations, proof dependencies |
| `soundness.tex` | Measure, well-foundedness, descent lemma, root validity |
| `examples.tex`, `quickstart.v` | Relation calculations, complete cyclic example, negative checks |
| `source-map.tex` | Source responsibilities, entry points, maintenance |

The existing Rocq modules and their explanation notes are left in place.

## License

This manual is licensed under [CC BY 4.0](../../LICENSE-CC-BY-4.0).
Rocq examples, Python checkers and Makefiles use LGPL-2.1-only.
See [LICENSE](LICENSE) for the scope and attribution information.
