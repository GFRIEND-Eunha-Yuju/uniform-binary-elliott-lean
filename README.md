# Elliott’s Conjecture (1992)

**Question.** Take two multiplicative functions $f$ and $g$ bounded by 1 and a fixed positive shift $h$. When does the average of $f(n)g(n+h)$ tend to zero? For example, if $f(n)=n^{it}$ and $g(n)=n^{-it}$ for a fixed real $t$, the products tend to 1 instead.

**This work.** The paper and Lean proof treat the **two-point** case in arithmetic progressions. They bound the ordinary, unweighted sum in terms of how far $f$ is from functions of the form $\chi(n)n^{it}$, where $\chi$ is a Dirichlet character. This uses the [corrected formulation](https://arxiv.org/abs/1503.05121v3) of Elliott’s 1992 problem.

<p align="center">
  <strong>Taoyu Zhu</strong><sup>1,2</sup> &emsp; <strong>Zhengwang Luo</strong><sup>3</sup>
</p>
<p align="center">
  <em>With thanks from both authors to</em><br>
  Contributors from the Goldbach Open Conjecture Platform<br>
  and the Zhihu AI4S Community<br>
  <a href="https://www.goldbach.tech/">https://www.goldbach.tech/</a>
</p>
<p align="center">
  <sup>1</sup> Biomedical Pioneering Innovation Center (BIOPIC), Peking University,<br>
  Beijing 100871, China<br>
  <sup>2</sup> Ourproof<br>
  <sup>3</sup> Sichuan University
</p>
<p align="center">
  Taoyu Zhu &ensp; <a href="mailto:2601110715@stu.pku.edu.cn">2601110715@stu.pku.edu.cn</a><br>
  Zhengwang Luo &ensp; <a href="mailto:luozhengwang@stu.scu.edu.cn">luozhengwang@stu.scu.edu.cn</a>
</p>

[The Uniform Quantitative Binary Elliott Theorem (PDF)](paper/main.pdf) · [LaTeX source](paper/main.tex) · [Rebuild and kernel-check records](evidence/replication/)

## The two-point estimate

`ElliottAudit.binary_elliott_full` proves an ordinary, unweighted two-point estimate in arithmetic progressions. One choice of three absolute constants works for all scales, functions and residues. The theorem gives an unnormalized estimate for every positive modulus, a density-normalized estimate for growing moduli, and an all-scales estimate for each fixed shift and modulus.

Zhengwang Luo proposed the analytic proof presented in the paper. An [earlier manuscript signed Anon.](https://github.com/Visio-Vanitas/all-scales-eps-elliott/blob/9c96d9e6c965f45ed619282d6a56b16301c3eaa8/paper/main.tex) gives the analytic argument and the three estimates of its Theorem 1.1. The present theorem makes the modulus–exponent tradeoff explicit and gives all estimates with the same absolute constants. Its full Lean proof includes the short exponential sum, prime distribution and graph moment estimates. The definitions and final proof are in [Full.lean](lean/ElliottAudit/Full.lean). The expanded type and the axiom list appear in the [Lean log](evidence/ElliottAudit.Full.log).

## Rebuild

Use Git, Python 3.8 or later and Lean 4.36.0 with Lake. With elan installed, the `lean-toolchain` file selects the release. From the repository root, run

```sh
python3 scripts/fetch_sources.py
lake exe cache get
python3 scripts/rebuild.py --jobs 8
```

The first command fetches 197 modules from the pinned Elliott commit and verifies their Git object IDs and SHA-256 digests. The second obtains the pinned Mathlib dependencies and their standard compiled cache. The third verifies the revisions, checks the bytes of all 351 project sources, compiles their complete import graph into an empty directory, and tests the exact axiom list. Logs and objects are written under `verification/`. Choose a new directory with `--output` for a repeat build. `--packages` accepts a populated directory of the same pinned Lake dependencies. With an existing Git clone of the Elliott project, `fetch_sources.py --upstream-checkout PATH` verifies the same upstream objects offline. For IDE use, first materialize the sources, then run `lake build`.

## Independent kernel check

Lean reports `propext`, `Classical.choice` and `Quot.sound` for the target. The release check also exported the target and its dependencies with `leanexport` and ran `nanoda_bin` 0.4.17. It checked 95,906 declarations with zero typechecking errors. The original log records one diagnostic when printing the axiom summary. See the [checker output](evidence/nanoda.log), [configuration](evidence/target.json) and [export digest](evidence/target.sha256).

After the rebuild above, `lake env` supplies the library paths. Put the matching toolchain's `leanexport` and `nanoda_bin` on `PATH` and run from the repository root

```sh
lake env sh -c 'export LEAN_PATH="$PWD/verification/lib:$LEAN_PATH"; leanexport ElliottAudit.Full -- ElliottAudit.binary_elliott_full' > target.ndjson
nanoda_bin evidence/target.json
```

The export is approximately 971 MB. The checker is configured to reject axioms outside the three listed above. The recorded digest identifies the export used in the certificate. Equivalent rebuilds may serialize declarations in a different order.

## Sources and credits

`sources.json` gives module-level origins, revisions and digests. The 92 community modules come from [goldbach-proofs](https://github.com/CGandGameEngineLearner/goldbach-proofs/tree/2c3198ce6721003fdadeb4c36b0bcf45cbb7d38a). The 56 vendor modules are from the [GoldbachLean port distributed by sx349](https://github.com/sx349/goldbach-small-cofactor-asymptotic-lean/tree/f815085bd882047751d83ab8defa752b9bc86f86/Vendor/GoldbachLean). The argument uses its unconditional Siegel–Walfisz theorem. The six adaptation modules comprise a compatibility import, the fixed-modulus prime-power reduction extracted from the community file `EpsModFiveTheta.lean`, and four new modules `Theta`, `Joint`, `Tradeoff` and `Full`. Upstream attribution and Apache 2.0 notices accompany the distributed community and vendor files in `notices/`. The Elliott sources are fetched from the authors' repository on demand.
