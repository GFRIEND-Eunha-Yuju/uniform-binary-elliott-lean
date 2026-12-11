import ElliottAudit.Joint

set_option autoImplicit false
set_option Elab.async false

namespace ElliottAudit
open AllScalesEPSElliott Real

/-- Multiplication by a nonnegative power of the minimum scale costs at most
that much decay in each of the two error terms. -/
theorem scale_mul_error_le {X A γ σ : ℝ} (hX : 1 < X) (hσ : 0 ≤ σ) (f : ℕ → ℂ) :
    elliottScaleL A (1/40) f X ^ σ * elliottError A (1/40) γ f X ≤
      elliottError A (1/40) (γ-σ) f X := by
  let u := (log X)^(1/A)
  let m := elliottMStar f X
  let v := exp ((1/40:ℝ)*m)
  have hx := log_pos hX
  have hu : 0 ≤ u := rpow_nonneg hx.le _
  have hv : 0 ≤ v := (exp_pos _).le
  have hL : 0 ≤ min u v := le_min hu hv
  have hb₁ := rpow_le_rpow hL (min_le_right u v) hσ
  have hb₂ := rpow_le_rpow hL (min_le_left u v) hσ
  change (min u v)^σ * (exp (-(1/40:ℝ)*γ*m) + (log X)^(-γ/A)) ≤ _
  unfold elliottError
  rw [mul_add]
  apply add_le_add
  · refine (mul_le_mul_of_nonneg_right hb₁ (exp_pos _).le).trans_eq ?_
    dsimp only [v,m]
    rw [← exp_mul, ← exp_add]
    congr 1 <;> ring
  · refine (mul_le_mul_of_nonneg_right hb₂ (rpow_nonneg hx.le _)).trans_eq ?_
    dsimp only [u]
    rw [← rpow_mul hx.le, ← rpow_add hx]
    congr 1 <;> ring

/-- A modulus allowed to grow as L^σ costs σ in the decay exponent. -/
theorem binary_elliott_modulus_tradeoff :
    ∃ A ≥ (1000 : ℝ), ∃ lam > (0 : ℝ), ∃ C > (0 : ℝ), ∀ X : ℝ, 3 ≤ X →
      ∀ f g : ℕ → ℂ, ElliottMultiplicative f → ElliottMultiplicative g →
      ∀ (h l : ℕ) (b : ℤ), let L := elliottScaleL A (1/40) f X
      1 ≤ h → (h : ℝ) ≤ L ^ (1/100 : ℝ) → 1 ≤ l →
      ∀ σ : ℝ, 0 ≤ σ → σ ≤ lam → (l : ℝ) ≤ L ^ σ →
        (l / X) * ‖elliottProgressionSum f g X h l b‖ ≤
          C * elliottError A (1/40) (lam-σ) f X := by
  obtain ⟨A,hA,lam,hlam,C,hC,H⟩ := binary_elliott_joint
  refine ⟨A,hA,lam,hlam,C,hC,?_⟩
  intro X hX f g hf hg h l b L hh hcap hl σ hσ _hσlam hlσ
  have hx : 1 < X := by linarith
  have hxlog := (log_pos hx).le
  have he : 0 ≤ elliottError A (1/40) lam f X := add_nonneg (exp_pos _).le (rpow_nonneg hxlog _)
  have H₁ := (H X hX f g hf hg h l b hh hcap hl).1
  calc
    _ = (l:ℝ) * ((1/X)*‖elliottProgressionSum f g X h l b‖) := by ring
    _ ≤ (l:ℝ) * (C * elliottError A (1/40) lam f X) :=
      mul_le_mul_of_nonneg_left H₁ (Nat.cast_nonneg _)
    _ ≤ L^σ * (C * elliottError A (1/40) lam f X) :=
      mul_le_mul_of_nonneg_right hlσ (mul_nonneg hC.le he)
    _ = C * (L^σ * elliottError A (1/40) lam f X) := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left (scale_mul_error_le hx hσ f) hC.le

end ElliottAudit

#check ElliottAudit.binary_elliott_modulus_tradeoff
#print axioms ElliottAudit.scale_mul_error_le
#print axioms ElliottAudit.binary_elliott_modulus_tradeoff
