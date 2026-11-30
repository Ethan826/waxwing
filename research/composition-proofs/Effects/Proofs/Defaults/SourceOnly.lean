/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
`H3b_sourceOnly`, SourceOnly on P_in survives a forcing of completion's
shape.
-/
import Effects.Proofs.Defaults.Forced
import Effects.Statements.Defaults

namespace Effects
namespace DefaultsD

/-- One obligation: if `h` occurs only at sources in `o` and every
forced hole occurs in `o` where completion places it, then `h` occurs
only at sources after forcing. A non-source position that forcing
turns into `h` was `h` (excluded by SourceOnly) or a forced hole `f`
with source `h`; `f` then sits at an `AtInstalledC` source (a source),
since its other placement, a C tail beside an R tail `h`, would put
`h` at a non-source position. -/
theorem so_force (F : List (Nat × Nat)) (h : Nat) (o : Obl)
    (hF : ∀ p ∈ F, p.1 ≠ p.2 ∧ occObl p.1 o = forcedObl p.1 p.2 o)
    (hS : occObl h o = srcObl h o) :
    occObl h (forceObl F o) = srcObl h (forceObl F o) := by
  have hns : NS (hit h) o = 0 := by have := occ_split h o; omega
  have hp : ∀ p ∈ F, p.2 = h → NS (hit p.1) o = 0 := by
    intro p hpF e
    have he := (hF p hpF).2
    have h1 := occ_split p.1 o
    have h2 := hc_le p.1 p.2 o
    have h3 := inst_le p.1 o
    have h4 : NS (hit p.2) o = 0 := e ▸ hns
    simp only [forcedObl, hTy] at he h2
    omega
  rw [occ_split h (forceObl F o)]
  suffices NS (hit h) (forceObl F o) = 0 by omega
  rw [ns_zero, nst_force]
  intro t ht
  obtain ⟨t0, ht0, rfl⟩ := List.mem_map.1 ht
  rw [ns_zero] at hns
  unfold hit
  split
  next he =>
    rcases force_inv F h t0 he with rfl | ⟨p, hpF, e, rfl⟩
    · have := hns _ ht0; simp [hit] at this
    · have := (ns_zero _ _).1 (hp p hpF e) _ ht0; simp [hit] at this
  next => rfl

end DefaultsD

open DefaultsD in
/-- H3b's first step: under a forcing of completion's shape, a hole
that occurs only at sources in P_in occurs only at sources after
forcing. Distinctness of the forced holes is not needed. -/
theorem H3b_sourceOnly_holds : H3b_sourceOnly := by
  intro F h os ⟨_, hF⟩ hS o' ho'
  obtain ⟨o, ho, rfl⟩ := List.mem_map.1 ho'
  exact so_force F h o (fun p hp => ⟨(hF p hp).1, (hF p hp).2 o ho⟩)
    (hS o ho)

end Effects
