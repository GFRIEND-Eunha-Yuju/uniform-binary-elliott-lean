# Rebuild of the public proof revision

On December 11, 2026 we rebuilt the published proof tree at `98d94156e3178a2550b5e0e77e49fb67c6e4b326` with the pinned Lean 4.36.0 toolchain and the same library caches as the release build. The build started with a separate empty directory for the project's compiled modules. The source manifest pins all 351 project modules, including the 197 fetched from the Elliott repository. [Rebuild instructions](../../README.md)

Both builds compiled 351 modules. For each build, the log of `#print axioms ElliottAudit.binary_elliott_full` lists `propext`, `Classical.choice`, and `Quot.sound`. The export of the target and its dependencies had SHA-256 `de496898eb7add724c18f75d763d547582882caaed70fc83e4f64c21808b2c5b` on both runs. [Full target and axioms](ElliottAudit.Full.log) · [Module build log](public-rebuild.txt) · [Rebuild digest](target.sha256) · [Release digest](../target.sha256)

The independent kernel checker `nanoda_bin` 0.4.17 checked 95,906 declarations with zero typechecking errors. It exited successfully and reported one diagnostic while printing its axiom summary. The checker configuration treats an unpermitted axiom as a hard error. [Rebuild checker output](nanoda.log) · [Release checker output](../nanoda.log) · [Checker configuration](../target.json) · [Checker exit status](check.time)
