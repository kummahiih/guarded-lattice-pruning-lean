# Reproduce the MNIST-8 pruning experiments

[Grouped measurements](results.json) · [Scalar measurements](scalar.json) · [Model card](https://github.com/onnx/models/tree/c5cae0f1942c8d7727372c7b1f6b485aa39e4421/validated/vision/classification/mnist)

This optional appendix reproduces the empirical results on one pretrained
classifier. The Lean project runs independently. Its proofs concern the
exact mathematical algorithm. Inference and numerical results are
separate experimental evidence.

## Prepare a separate environment and inputs

Run from this directory. The reference environment is CPython 3.12.16
on Linux. The scripts check SHA-256 digests of the checkpoint, publisher's
example and three MNIST files before reading them. The reader supports
only the pinned checkpoint. Keep the temporary directory for offline reruns.

```bash
work=$(mktemp -d)
python3.12 -m venv "$work/venv"
. "$work/venv/bin/activate"
python -m pip install --only-binary=:all: numpy==2.3.5 sympy==1.14.0 mpmath==1.3.0
revision=c5cae0f1942c8d7727372c7b1f6b485aa39e4421
root=https://media.githubusercontent.com/media/onnx/models/$revision/validated/vision/classification/mnist/model
curl -fL "$root/mnist-8.onnx" -o "$work/mnist-8.onnx"
curl -fL "$root/mnist-8.tar.gz" -o "$work/sample.tar.gz"
for name in train-images-idx3-ubyte.gz t10k-images-idx3-ubyte.gz t10k-labels-idx1-ubyte.gz
do
  curl -fL "https://storage.googleapis.com/cvdf-datasets/mnist/$name" -o "$work/$name"
done
```

## Run offline

Write new reports outside the checkout. The last two commands check
byte equality. Floating-point details may vary with BLAS and hardware.

```bash
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
python -B experiment.py "$work" --out "$work/results.json"
python -B scalar.py "$work" --out "$work/scalar.json"
cmp results.json "$work/results.json"
cmp scalar.json "$work/scalar.json"
```

## Read the results

[experiment.py](experiment.py) deletes 0 through 16 final convolutional
maps. Each map supplies 16 classifier inputs. The five fits use successive
disjoint blocks of 4,096 training images, starting at image zero. All
rankings and refits are fixed before evaluating the same 10,000 test images.
Each method refits all retained classifier weights with fixed bias.
Squared weight changes are penalized with coefficient 0.0001 times the
mean diagonal of the input second moment. The reverse sweep is checked
against all 510 direct refit losses.

- `calibrations` records exposed ranks, orders and guard decisions. The
  six methods are the grouped coordinate filtration (`flag`), guard
  (`guard`), static refitted sensitivity (`score`), weight magnitude
  (`magnitude`), uncompensated error (`unrefitted`) and recomputed greedy
  (`greedy`).
- In `budgets[r][method]`, `loss` averages the sum of ten squared logit
  differences per image. `accuracy` and `disagree` are percentages relative
  to true labels and the original predictions respectively. `train` lists
  regularized and raw calibration losses. `minus_score` pairs observations
  against static sensitivity. Its `image_se` uses each image's difference
  averaged over the five fits before computing the standard error.
- The uncompressed network scores 98.90%. At eight deletions, mean logit
  error is 29.946 for the filtration and 20.935 for both guard and static
  sensitivity. The guard declined all nine proposed segments.

[scalar.py](scalar.py) uses [neural_pruning.py](neural_pruning.py) on
eight earlier maps and the first calibration block. It converts the
binary64 moment to exact rationals and compares all 256 masks for a local
objective that treats the kernel offsets separately. The oracle optimizes
that objective, which omits cross-site terms. Each `rows` entry reports
local calibration loss (`train`), local test loss (`local`), downstream
logit error (`loss`) and the count of correct test predictions (`correct`).

## Replay the two-path guard

Run `python3 -I -S -B reachability.py` here with the standard library alone.
The [script](reachability.py) checks 7,199 synthetic cases against exhaustive
nested selection through five channels. In a three-channel example it reduces
the rank-two loss from the segment guard's 23 to 38/9.

The replay uses each fit's own stored calibration losses. Among 71 grouped
fit–budget pairs with different deleted sets, the flag wins only at rank 11
in fits 1, 2, 3 and 5. Among three such scalar pairs it wins only at rank 4.
None of these wins belongs to a safe nested path. Both guards therefore
reproduce the score sets and their held-out results at every measured budget.
The smallest absolute gaps between distinct sets are 0.420865 (grouped)
and 1.40626 (scalar). These comparisons use stored decimals and carry no
roundoff certificate.
