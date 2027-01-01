# Can a lattice filtration improve channel pruning?

**Pauli Rikula** · Working manuscript · 1 January 2027 · Version 1

[Paper](publication/guarded-lattice-pruning-lean-v1.pdf) · [Lean entry point](proof/LatticeFiltration/NeuralCertified.lean) · [Claim mappings](publication/guarded-lattice-pruning-lean-v1-claims.json) · [Experiments](experiment/README.md)

A lattice filtration proposes an order for removing groups of features.
A second order sorts the loss from removing one group and fitting the
remaining weights. The guard switches between orders where they have
deleted the same set. A proposed segment must pass the calibration loss
comparison at every intermediate budget. The paper gives four pseudocode
blocks on page 3 and a worked pruning decision on page 8.

The resulting hierarchy has no larger calibration loss than the score
order at any budget. If a baseline uniquely minimizes the loss at each
greedy step, any nested rule with this guarantee must follow it exactly.
On one pretrained MNIST classifier the guard kept the score order in all
five runs. At half width the mean held-out squared logit errors were
29.946 for the flag and 20.935 for both the guard and the score order.

## Publication files

| Download | Purpose |
| --- | --- |
| [guarded-lattice-pruning-lean-v1.pdf](publication/guarded-lattice-pruning-lean-v1.pdf) | Nine-page manuscript |
| [guarded-lattice-pruning-lean-v1.tex](publication/guarded-lattice-pruning-lean-v1.tex) | Complete source, including the plot |
| [guarded-lattice-pruning-lean-v1.bib](publication/guarded-lattice-pruning-lean-v1.bib) | Five primary references |
| [guarded-lattice-pruning-lean-v1-claims.json](publication/guarded-lattice-pruning-lean-v1-claims.json) | Fifteen verbatim passages and Lean theorem names |
| [guarded-lattice-pruning-lean-v1-zenodo.zip](publication/guarded-lattice-pruning-lean-v1-zenodo.zip) | Standalone deposit archive with paper, proofs, experiments and licenses |
| [guarded-lattice-pruning-lean-v1-SHA256SUMS.txt](publication/guarded-lattice-pruning-lean-v1-SHA256SUMS.txt) | SHA-256 digests of the five downloads |

The ZIP is ready for deposit. No Zenodo DOI or certXiv certification is claimed.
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

The checker replays the library root and twelve source modules.
[Claims.lean](proof/Claims.lean) prints the types of all 15 named results
and checks that they are theorems from the compiled project.
[Audit.lean](proof/Audit.lean) rejects new axioms and checks the dependencies
of all project theorems, including private declarations. The only allowed
foundational axioms are `propext`, `Classical.choice` and `Quot.sound`.

| Manuscript | Main Lean declarations under `LatticeFiltration` |
| --- | --- |
| Sections 2–3, exposed coordinate masks | [NeuralVolume.volume_submod](proof/LatticeFiltration/NeuralVolume.lean), [NeuralGroupFlag.group_flag](proof/LatticeFiltration/NeuralGroupFlag.lean) |
| Sections 3–4, reverse elimination and refitting | [NeuralRefit.schur, all_budgets, contraction, guarded_orders](proof/LatticeFiltration/NeuralRefit.lean) |
| Section 4, rigidity | [NeuralTransfer.rigid](proof/LatticeFiltration/NeuralTransfer.lean) |
| Section 5, conditional transfer | [NeuralTransfer.held_out](proof/LatticeFiltration/NeuralTransfer.lean) |
| Sections 5–6, operation counts | [NeuralCost](proof/LatticeFiltration/NeuralCost.lean) |
| Section 9, full algorithm | [NeuralCertified.prune](proof/LatticeFiltration/NeuralCertified.lean) |

The full theorem starts with sample columns, weights, scales, groups and
a positive rank unit. Scaled residuals must be positive. The logarithmic
map is nondecreasing on positive inputs and changes products into sums.
The arbitrary-order guard also works with dependent columns. The
held-out comparison additionally requires a uniform quadratic bound
between designs. Section 2 proves the relation between the pivot sum
and log covolume geometrically. The formalization does not check the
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

## certXiv review notes

- **Intended tier** is TCB-0 for the exact mathematical claims.
  [certxiv.json](certxiv.json) selects the Lean project. Supply
  [this public repository](https://github.com/kummahiih/guarded-lattice-pruning-lean)
  and its full reviewed commit hash. The archive is for preservation.
- **Manuscript inputs** are the PDF, TeX and separate BibTeX above.
  The abstract is on the first page. Paste the entire claims array in
  the claim import field and review the matches. Claim mappings record
  the author's proposed correspondence. The service determines the tier
  after its own replay.
- **Suggested subject** is machine learning. **Keywords** include
  structured pruning, Euclidean lattices, principal partitions,
  least squares and Lean 4.
- **Plain-language summary.** A procedure checks each proposed group
  removal against a simple baseline. It protects the fit on calibration
  data at every model size. In this experiment the procedure rejected
  all proposed changes.
- **References.** The bibliography audit matched four records with
  no mismatches. The remaining entry is a versioned ONNX model card
  checked manually against the checkpoint and publisher's example.
- **Contribution and tools for author review.** Pauli Rikula specified
  the research question, the comparison and the verification goal.
  OpenAI Codex assisted with the mathematical arguments, Lean proofs,
  experiments, manuscript and packaging. Author review of the final
  contribution statement and approval of any submission remain pending.

The code is provided under the [MIT license](LICENSE). Retain the
[additional copyright and permission notice](LICENSES/third-party-MIT.txt)
when redistributing the adapted sources.
