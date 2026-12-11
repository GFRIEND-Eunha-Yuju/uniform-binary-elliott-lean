import Mathlib
import Vendor.GoldbachLean.LeanLab.PNTPort.PsiChi.SiegelWalfisz
import ElliottAudit.ModFiveReduction
import AllScalesEPSElliott.Community.HarvestStatements

set_option autoImplicit false
set_option Elab.async false

namespace ElliottAudit

private theorem psi_eq_range (n q a : ℕ) :
    LeanLab.HeathBrown1985.psi (n : ℝ) q a =
      ∑ k ∈ (Finset.range (n + 1)).filter (fun k => k % q = a % q),
        ArithmeticFunction.vonMangoldt k := by
  classical
  unfold LeanLab.HeathBrown1985.psi
  rw [Nat.floor_natCast]
  apply Finset.sum_subset
  · intro k hk
    obtain ⟨hk, ha⟩ := Finset.mem_filter.mp hk
    exact Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (by have := (Finset.mem_Icc.mp hk).2; omega), ha⟩
  · intro k hk hmiss
    obtain ⟨hk, ha⟩ := Finset.mem_filter.mp hk
    have hz : k = 0 := by
      by_contra h
      apply hmiss
      exact Finset.mem_filter.mpr ⟨Finset.mem_Icc.mpr ⟨by omega, by have := Finset.mem_range.mp hk; omega⟩, ha⟩
    simp [hz]

/-- The mod-five prime input, using Siegel–Walfisz at exponent one. -/
theorem theta : AllScalesEPSElliott.Community.CommunityModFiveThetaStmt := by
  apply Conjectures.Erdos.ModFiveAux.reduction
  obtain ⟨c, hc, K, hK⟩ := LeanLab.PNTPort.PsiChi.siegelWalfisz 1 (by norm_num)
  refine ⟨max K 1, c, Real.exp 105, lt_of_lt_of_le zero_lt_one (le_max_right ..), hc, Real.exp_pos _, ?_⟩
  intro q a n hq hq' _hred hcop hn
  have hx : Real.exp 105 ≤ (n : ℝ) := (Nat.le_ceil ..).trans (by exact_mod_cast hn)
  have hn₂ : (2 : ℝ) ≤ n := by linarith [Real.add_one_le_exp (105 : ℝ)]
  have hn₀ : (0 : ℝ) < n := by linarith
  have hlog : (105 : ℝ) ≤ Real.log (n : ℝ) := (Real.le_log_iff_exp_le hn₀).mpr hx
  have hqlog : (q : ℝ) ≤ Real.log (n : ℝ) ^ (1 : ℝ) := by
    rw [Real.rpow_one]; exact (by exact_mod_cast hq' : (q : ℝ) ≤ 105).trans hlog
  have h := hK n hn₂ q a (by omega) hcop hqlog
  rw [psi_eq_range, neg_mul] at h
  exact h.trans (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_right (le_max_left K 1) hn₀.le)
    (Real.exp_pos _).le)

end ElliottAudit

#print axioms LeanLab.PNTPort.PsiChi.siegelWalfisz
#print axioms ElliottAudit.theta
