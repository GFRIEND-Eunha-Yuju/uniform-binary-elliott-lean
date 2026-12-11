import ElliottAudit.Tradeoff

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option Elab.async false

namespace ElliottAudit
open AllScalesEPSElliott AllScalesEPSElliott.Community Real Finset

/-- Parts (i) and (ii), and the variable-exponent estimate, with fixed witnesses. -/
def MovingEstimates (A lam C : ℝ) : Prop :=
  ∀ X : ℝ, 3 ≤ X → ∀ f g : ℕ → ℂ, ElliottMultiplicative f → ElliottMultiplicative g →
    ∀ (h l : ℕ) (b : ℤ), let L := elliottScaleL A (1 / 40) f X
    1 ≤ h → (h : ℝ) ≤ L ^ (1 / 100 : ℝ) → 1 ≤ l →
      (1 / X) * ‖elliottProgressionSum f g X h l b‖ ≤ C * elliottError A (1 / 40) lam f X ∧
      ((l : ℝ) ≤ L ^ (lam / 4) → (l / X) * ‖elliottProgressionSum f g X h l b‖ ≤
        C * elliottError A (1 / 40) (lam / 2) f X) ∧
      ∀ σ : ℝ, 0 ≤ σ → σ ≤ lam → (l : ℝ) ≤ L ^ σ →
        (l / X) * ‖elliottProgressionSum f g X h l b‖ ≤ C * elliottError A (1 / 40) (lam - σ) f X

/-- Part (iii), with the same A and lam and a constant depending only on h and l. -/
def FixedEstimates (A lam : ℝ) : Prop :=
  ∀ h l : ℕ, 1 ≤ h → 1 ≤ l → ∃ K > (0 : ℝ),
    ∀ X : ℝ, 3 ≤ X → ∀ f g : ℕ → ℂ, ElliottMultiplicative f → ElliottMultiplicative g →
    ∀ b : ℤ, (l / X) * ‖elliottProgressionSum f g X h l b‖ ≤
      K * elliottError A (1 / 40) (lam / 2) f X

private theorem zero_or_normalized {X : ℝ} {h l : ℕ} {b : ℤ} {f g : ℕ → ℂ}
    (hf : ElliottMultiplicative f) (hg : ElliottMultiplicative g) :
    elliottProgressionSum f g X h l b = 0 ∨ IsOneBoundedMultiplicative f ∧ IsOneBoundedMultiplicative g := by
  rcases hf with hf | hf
  · rcases hg with hg | hg
    · exact Or.inr ⟨hf, hg⟩
    · left; apply sum_eq_zero; intro n hn
      simp [hg _ (Nat.add_pos_left (mem_Icc.mp hn).1 h)]
  · left; apply sum_eq_zero; intro n hn
    simp [hf n (mem_Icc.mp hn).1]

private theorem error_nonneg (A γ X : ℝ) (hX : 3 ≤ X) (f : ℕ → ℂ) :
    0 ≤ elliottError A (1 / 40) γ f X :=
  add_nonneg (exp_pos _).le (rpow_nonneg (log_nonneg (by linarith)) _)

/-- The three clauses of the upstream paper's Theorem 1.1 and the full modulus tradeoff
all hold for one choice of the absolute constants. -/
theorem binary_elliott_full :
    ∃ A ≥ (1000 : ℝ), ∃ lam > (0 : ℝ), ∃ C > (0 : ℝ),
      MovingEstimates A lam C ∧ FixedEstimates A lam := by
  obtain ⟨A, hA, lam, hlam, C, hC, hsmall, rate⟩ := stage2_unnormalized_rate
    (modFiveThetaInput_of_community theta) (mrtShortExponentialInput_of_community mrt)
    (oai007Input_of_wordwiseTrace trace)
  refine ⟨A, hA, lam, hlam, C, hC, ?_, ?_⟩
  · intro X hX f g hf hg h l b L hh hcap hl
    rcases zero_or_normalized (X := X) (h := h) (l := l) (b := b) hf hg with hz | ⟨hf, hg⟩
    · simp only [hz, norm_zero, mul_zero]
      exact ⟨mul_nonneg hC.le (error_nonneg _ _ _ hX _),
        fun _ => mul_nonneg hC.le (error_nonneg _ _ _ hX _),
        fun _ _ _ _ => mul_nonneg hC.le (error_nonneg _ _ _ hX _)⟩
    · have H := (rate X hX f g hf hg h l b hh hcap hl).trans
        (mul_le_mul_of_nonneg_left (elliott_scale_rhs (by linarith) hlam.le f) hC.le)
      refine ⟨H, fun hm => normalized_of_uniform_rate (by linarith only [hA]) hlam hC.le
        rate hX f g hf hg h l b hh hl hcap hm, ?_⟩
      intro σ hσ _ hlσ
      calc
        _ = (l : ℝ) * ((1 / X) * ‖elliottProgressionSum f g X h l b‖) := by ring
        _ ≤ (l : ℝ) * (C * elliottError A (1 / 40) lam f X) :=
          mul_le_mul_of_nonneg_left H (Nat.cast_nonneg _)
        _ ≤ L ^ σ * (C * elliottError A (1 / 40) lam f X) :=
          mul_le_mul_of_nonneg_right hlσ (mul_nonneg hC.le (error_nonneg _ _ _ hX _))
        _ = C * (L ^ σ * elliottError A (1 / 40) lam f X) := by ring
        _ ≤ _ := mul_le_mul_of_nonneg_left (scale_mul_error_le (by linarith) hσ f) hC.le
  · intro h l hh hl
    obtain ⟨K, hK, H⟩ := fixed_h_l_of_rate hA hlam hsmall hC rate h l hh hl
    refine ⟨K, hK, ?_⟩
    intro X hX f g hf hg b
    rcases zero_or_normalized (X := X) (h := h) (l := l) (b := b) hf hg with hz | ⟨hf, hg⟩
    · simpa only [hz, norm_zero, mul_zero] using mul_nonneg hK.le (error_nonneg A (lam / 2) X hX f)
    · exact H X hX f g hf hg b

end ElliottAudit

#check ElliottAudit.binary_elliott_full
#print ElliottAudit.MovingEstimates
#print ElliottAudit.FixedEstimates
#print axioms ElliottAudit.binary_elliott_full
