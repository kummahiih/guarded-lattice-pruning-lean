# Can a lattice filtration improve channel pruning?

**Pauli Rikula** · 1 January 2027 · *certXiv: Journal of Certified and Reproducible Science* · Vol. 2, No. 1

[certXiv:2701.00007v1](https://certxiv.org/abs/certxiv:2701.00007v1) · [Journal PDF](https://certxiv.org/pdf/certxiv:2701.00007v1.pdf) · [Cite this article](https://certxiv.org/cite/certxiv:2701.00007v1.bib) · [TCB-0 replay](https://certxiv.org/objects/verifications/job-f9d866b177b5/RHQDIYPEEDHOICEASQ73BXN75O/report.json) · [Claim evidence](https://certxiv.org/api/v1/papers/certxiv:2701.00007/editions/1/evidence)

certXiv awarded **TCB-0** after its Lean 4.34.0 kernel replay at
[`866414764a23`](https://github.com/kummahiih/guarded-lattice-pruning-lean/tree/866414764a239ce77de14ea8d86f237bea8d4f58).
All 43 declarations in the author's claim map passed. The numerical
experiments are separate evidence.

[PDF mirror](publication/guarded-lattice-pruning-lean-v1.pdf) · [Lean entry point](proof/LatticeFiltration/NeuralCertified.lean) · [Claim mappings](publication/guarded-lattice-pruning-lean-v1-claims.json) · [Experiments](experiment/README.md)

**A flag can propose a better joint deletion, even when the singleton
scores are all different.** The same flag and scores can also favor
opposite decisions. The paper gives two exact layers with this property
on page 6. Their full and coordinate polygons agree at every rank.

Given the two orders and their refitted calibration losses, Algorithm 5
finds one nested path that does as well at **every budget** as any path
choosing between those two masks per budget and respecting the score
baseline. Two linear scans suffice after the orders and curves are
known. The theorem leaves open what can be achieved with other masks
or on new data. A strictly greedy baseline precludes any change.

[Algorithms 1–4](publication/guarded-lattice-pruning-lean-v1.pdf#page=4)
construct the orders, fit models and switch at common cuts.
[Algorithm 5](publication/guarded-lattice-pruning-lean-v1.pdf#page=7)
can switch between adjacent ranks even inside those segments. In an
exact three-channel example it reduces the rank-two loss from 23 to 38/9.
In the five final-layer fits and the earlier-layer probe on MNIST-8,
the only safe sequence of masks was the score path. At half width on
the final layer the mean held-out squared logit errors were 29.946
for the flag and 20.935 for the score path and both guards.

Run the [two-pass check](experiment/reachability.py) on the saved
curves, the exact example and 7,199 synthetic comparison patterns.

```bash
python3 -I -S -B experiment/reachability.py
```

## What complexity is proved?

[Theorem 8](publication/guarded-lattice-pruning-lean-v1.pdf#page=9)
bounds the dense arithmetic and comparison cost of either schedule
between $B/24$ and $12B$ for

```math
B=(N+m)d^2+d^3 2^n+md\sum_{r\in\mathcal B} b(n-r).
```

Here $N$ counts calibration rows, $m$ outputs and $d=nb$ columns in
$n$ groups of width $b$. Each budget in $\mathcal B$ is exported once.
The bound covers both Grams, exhaustive search, scores, both loss
curves, guard comparisons and requested refits. It counts prescribed
loops. It excludes indexing, memory traffic, Boolean control, bit
costs and elapsed time. The exponential term comes from enumerating
all masks. The paper discusses an alternative oracle model on page 9.

## Publication files

| Download | Purpose |
| --- | --- |
| [guarded-lattice-pruning-lean-v1.pdf](publication/guarded-lattice-pruning-lean-v1.pdf) | 14-page paper |
| [guarded-lattice-pruning-lean-v1.tex](publication/guarded-lattice-pruning-lean-v1.tex) | Complete source, including the plot |
| [guarded-lattice-pruning-lean-v1.bib](publication/guarded-lattice-pruning-lean-v1.bib) | 13 references cited by the paper |
| [guarded-lattice-pruning-lean-v1-claims.json](publication/guarded-lattice-pruning-lean-v1-claims.json) | 43 verbatim passages and Lean theorem names |
| [guarded-lattice-pruning-lean-v1-zenodo.zip](publication/guarded-lattice-pruning-lean-v1-zenodo.zip) | Standalone deposit archive with paper, proofs, experiments and licenses |
| [guarded-lattice-pruning-lean-v1-SHA256SUMS.txt](publication/guarded-lattice-pruning-lean-v1-SHA256SUMS.txt) | SHA-256 digests of the five downloads |

To cite the paper, use the [journal BibTeX](https://certxiv.org/cite/certxiv:2701.00007v1.bib).
The downloadable `.bib` above supplies the paper’s own bibliography.

The ZIP preserves the files from the verified revision, including its
original README and packaging script. The publication links above
were added after the replay.
The archive contains no nested copy of itself, build caches, model weights
or training images. The proofs work directly from the extracted directory.

## Replay the mathematical claims

Use Lean 4.34.0, pinned in [lean-toolchain](proof/lean-toolchain).
The Lake project has no third-party packages. From the project root run

```bash
cd proof
lake build
lake env leanchecker -v
lake env lean Claims.lean
lake env lean Audit.lean
```

The checker replays the library root and 15 source modules.
[Claims.lean](proof/Claims.lean) prints the types of all 43 named results
and checks that they are theorems from the compiled project.
[Audit.lean](proof/Audit.lean) rejects new axioms and checks the dependencies
of all project theorems, including private declarations. The only allowed
foundational axioms are `propext`, `Classical.choice` and `Quot.sound`.

| Manuscript | Main Lean declarations under `LatticeFiltration` |
| --- | --- |
| Sections 2–3, exposed coordinate masks | [NeuralVolume.volume_submod](proof/LatticeFiltration/NeuralVolume.lean), [NeuralGroupFlag.group_flag](proof/LatticeFiltration/NeuralGroupFlag.lean) |
| Sections 3–4, reverse elimination and refitting | [NeuralRefit.schur, all_budgets, contraction, guarded_orders](proof/LatticeFiltration/NeuralRefit.lean) |
| Section 4, rigidity | [NeuralTransfer.rigid](proof/LatticeFiltration/NeuralTransfer.lean) |
| Section 4, full exposure and opposite decisions | [NeuralWitness.exposed, exterior_bound, pair, paths](proof/LatticeFiltration/NeuralWitness.lean) |
| Section 4, optimal safe selection and strict improvement | [NeuralReach.reachable_iff, optimal, dominates_splice, Example.strict](proof/LatticeFiltration/NeuralReach.lean) |
| Section 5, conditional transfer | [NeuralTransfer.held_out](proof/LatticeFiltration/NeuralTransfer.lean) |
| Sections 5–6, operation counts | [NeuralCost](proof/LatticeFiltration/NeuralCost.lean) |
| Section 5, complete dense schedules | [NeuralScan.full_bounds, reach_bounds, exports_all](proof/LatticeFiltration/NeuralScan.lean) |
| Section 9, selection from layer data | [NeuralCertified.prune, pruneBest](proof/LatticeFiltration/NeuralCertified.lean) |

The full theorem starts with sample columns, weights, scales, groups and
a positive rank unit. Scaled residuals must be positive. The logarithmic
map is nondecreasing on positive inputs and changes products into sums.
The arbitrary-order guard also works with dependent columns. The
held-out comparison additionally requires a uniform quadratic bound
between designs. Section 2 proves the relation between the pivot sum
and log covolume geometrically. The Cauchy–Binet interpretation in Proposition 4 is also a written argument. The formalization does not check the
real logarithm, floating-point implementation, model or test statistics.

## Check the files and rebuild

In a checkout, use only Python's standard library to compare the
publication sources, claim passages, dependencies, Lean names, ZIP
contents and hashes. The external datasets are unnecessary.

```bash
python3 -I -S -B tools/publication.py
(cd publication && sha256sum --check guarded-lattice-pruning-lean-v1-SHA256SUMS.txt)
```

To rebuild, use a TeX installation with PGFPlots 1.18, Palatino and
Helvetica. The paper needs no external figure, code listing or network
access. From the project root run

```bash
cd publication
export SOURCE_DATE_EPOCH=1798761600 FORCE_SOURCE_DATE=1
paper=guarded-lattice-pruning-lean-v1
pdflatex -halt-on-error "$paper.tex"
bibtex "$paper"
pdflatex -halt-on-error "$paper.tex"
pdflatex -halt-on-error "$paper.tex"
cd ..
python3 -I -S -B tools/publication.py --build
```

After extracting a deposit ZIP, use `--build` once if you need to
regenerate the outer archive and checksum list. TeX and compression
versions can affect binary digests. The experiment programs and their
separate environment are described in [experiment/README.md](experiment/README.md).

## What certXiv checked

The [replay report](https://certxiv.org/objects/verifications/job-f9d866b177b5/RHQDIYPEEDHOICEASQ73BXN75O/report.json)
identifies the exact commit, toolchain and kernel checks.
The [version 1 evidence record](https://certxiv.org/api/v1/papers/certxiv:2701.00007/editions/1/evidence)
lists 58 checked declarations, including all 43 mapped to passages by
the author. The mapping explains how each formal result relates to
the paper. Section 9 describes the assumptions and the written arguments.

The reference check matched 12 of 13 entries in bibliographic registries.
The remaining entry is the [ONNX model card](https://github.com/onnx/models/tree/c5cae0f1942c8d7727372c7b1f6b485aa39e4421/validated/vision/classification/mnist).
The experiment checks the pinned model and example against recorded hashes.

Pauli Rikula specified the research question, comparison and verification
goal. OpenAI Codex assisted with the mathematical arguments, Lean proofs,
experiments, manuscript and packaging. The [article](https://certxiv.org/abs/certxiv:2701.00007v1)
records the author’s statement and the paper’s CC BY 4.0 licence.

The code is provided under the [MIT license](LICENSE). Retain the
[additional copyright and permission notice](LICENSES/third-party-MIT.txt)
when redistributing the adapted sources.
