# The Uniform Quantitative Binary Elliott Theorem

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
<p align="center">11 December 2026</p>

[Read the paper (PDF)](main.pdf) · [LaTeX source](main.tex)

The paper proves an ordinary two-point correlation estimate in arithmetic progressions. For shifts up to the permitted scale, the estimate for the sum divided by the length holds for every positive modulus. A modulus at most $L^\sigma$ gives a density-normalized estimate with exponent $\lambda-\sigma$. For each fixed shift and modulus, the estimate holds for every real $X\ge 3$.

Zhengwang Luo proposed the analytic proof. An [earlier manuscript signed Anon.](https://github.com/Visio-Vanitas/all-scales-eps-elliott/blob/9c96d9e6c965f45ed619282d6a56b16301c3eaa8/paper/main.tex) gives the analytic argument and states the three estimates in its Theorem 1.1. The present paper derives the full modulus tradeoff and gives a complete Lean proof of the joint theorem. [Main Lean declaration](../lean/ElliottAudit/Full.lean) · [Rebuild instructions](../README.md#rebuild) · [Verification records](../evidence/replication/)

To typeset the paper, run `latexmk -pdf main.tex` in this directory. The bibliography is included in the source file.
