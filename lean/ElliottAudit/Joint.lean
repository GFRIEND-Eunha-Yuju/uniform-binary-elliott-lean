import AllScalesEPSElliott.Community.HarvestAssembly
import ElliottAudit.Theta
import Conjectures.Erdos.EpsMrtShortExponential
import Conjectures.Erdos.EpsOai007WordwiseTrace

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option Elab.async false

namespace ElliottAudit
open AllScalesEPSElliott AllScalesEPSElliott.Community

/-- MRT with the exact normalization used by the assembly theorem. -/
theorem mrt : CommunityMRTShortExpStmt := Conjectures.Erdos.EpsMrtShortExponential

/-- The absolute-expectation moment for each word, before summing over words. -/
theorem trace : CommunityOAI007WordwiseTraceStmt := Conjectures.Erdos.EpsOai007WordwiseTrace

/-- The conclusion of `harvest_binary_elliott_joint`, with its three inputs supplied. -/
theorem binary_elliott_joint :
    ∃ A ≥ (1000 : ℝ), ∃ lam > (0 : ℝ), ∃ C > (0 : ℝ), ∀ X : ℝ, 3 ≤ X →
      ∀ f g : ℕ → ℂ, ElliottMultiplicative f → ElliottMultiplicative g →
      ∀ (h l : ℕ) (b : ℤ), let L := elliottScaleL A (1 / 40) f X
      1 ≤ h → (h : ℝ) ≤ L ^ (1 / 100 : ℝ) → 1 ≤ l →
      (1 / X) * ‖elliottProgressionSum f g X h l b‖ ≤ C * elliottError A (1 / 40) lam f X ∧
      ((l : ℝ) ≤ L ^ (lam / 4) → (l / X) * ‖elliottProgressionSum f g X h l b‖ ≤
        C * elliottError A (1 / 40) (lam / 2) f X) :=
  harvest_binary_elliott_joint theta mrt trace

end ElliottAudit

#check ElliottAudit.binary_elliott_joint
#print axioms ElliottAudit.mrt
#print axioms ElliottAudit.trace
#print axioms AllScalesEPSElliott.Community.proved_oai007_deleted_envelope
#print axioms AllScalesEPSElliott.Community.proved_oai007_truncated_site_weight
#print axioms ElliottAudit.binary_elliott_joint
