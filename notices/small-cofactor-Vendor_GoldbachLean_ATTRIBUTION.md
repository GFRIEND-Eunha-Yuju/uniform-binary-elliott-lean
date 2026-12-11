# Vendored: Bombieri–Vinogradov from sthubbar/goldbach-lean

Source: https://github.com/sthubbar/goldbach-lean, commit
`c213f6f704d158d9d5dffed820cc0a3f1a15aa0b` (2026-12-06), entry
`entries/bombierivinogradov1965`, folder `LeanLab/`. Licence Apache-2.0 (`LICENSE`, `NOTICE`
copied from the repository root). Upstream provenance notes: `PORTING-upstream.md` (the entry's
`PORTING.md`, unchanged). Parts of `LeanLab/PNTPort/StrongPNT/` are themselves ported from
PrimeNumberTheoremAnd (Apache-2.0), see that file.

Copied: the import closure of `LeanLab.PNTPort.BVMax.PiPi` (117 files), unmodified except as
listed below. The upstream code targets Lean/Mathlib v4.35.0-rc3; this project uses v4.36.0.

Main results (statements in `LeanLab/PNTPort/BVMax/*.lean`, unchanged):
`LeanLab.PNTPort.BVMax.bombieriVinogradovMax`, `bvTheta`, `bvPi`, `bvPiPi`.
`#print axioms` in this build: `[propext, Classical.choice, Quot.sound]` for all four.

## Changes

1. All files: `import LeanLab.X` redirected to `import Vendor.GoldbachLean.LeanLab.X`.
2. `LeanLab/PNTPort/StrongPNT/Tactic/LinearCombinationPrime.lean`: upstream this file only
   re-exports `Mathlib.Tactic.LinearCombinationPrime`, which Mathlib v4.36.0 no longer has. It is
   replaced by a verbatim copy of `Mathlib/Tactic/LinearCombinationPrime.lean` from Mathlib tag
   `v4.35.0-rc3` (commit `c55e6e786f49471c72fbddbec5415808896aec1e`, Apache-2.0).
3. Proof repairs for Mathlib v4.36.0 (one line each, statements untouched):
   - `StrongPNT/MellinCalculus.lean` l. 876: `Smeas` → `Smeas.nullMeasurableSet`;
     l. 879: `Measure.restrict_mono' SsubT.eventuallyLE le_rfl` → `Measure.restrict_mono SsubT le_rfl`.
   - `StrongPNT/ZetaBounds.lean` l. 891: `rw [Set.setOf_and];` inserted before
     `refine IsOpen.inter isOpen_ne ?_`.
   - `StrongPNT/MediumPNT.lean` l. 1268: `eventually_mem_of_tendsto_nhdsWithin fun ⦃U⦄ hU ↦ hU`
     → `eventually_mem_nhdsWithin`; l. 2002: `LE.le.eventuallyLE Ioo_subset_Ioi_self` →
     `Filter.EventuallySubset.of_subset Ioo_subset_Ioi_self`.
   - `DirichletZF/ZeroFreeAll.lean` l. 40: `simp only [hK, Set.setOf_and];` inserted before the
     first `refine IsClosed.inter ...`.
   - `BV/Vaughan.lean`: `mul_apply`, `one_apply` → `ArithmeticFunction.mul_apply`,
     `ArithmeticFunction.one_apply` (the unqualified names now resolve to generic lemmas).
   - `BV/Hyperbolic.lean`: `intervalIntegral.integral_finset_sum` →
     `intervalIntegral.integral_finsetSum` (renamed in Mathlib).

Nothing else was changed. The file `StrongPNT/Tactic/AdditiveCombination.lean` mentions
`axiom qc` only inside a documentation comment.
