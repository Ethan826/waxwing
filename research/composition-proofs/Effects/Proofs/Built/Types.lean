/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): H5-types, a corollary of H5a, H5b's lemma and H5c. Candidate's
substitution on an erased recorded type reads the substitution only at
the type's flexible variables; there the witness read back at lowering's
defaults is the settled package's erasure (H5a and `witness_readB`), and
H5c on the settled package finishes.
-/
import Effects.Proofs.Built.Settle
import Effects.Proofs.Built.Witness
import Effects.Proofs.Built.Under

namespace Effects
namespace BuiltH

mutual
/-- Candidate's substitution on an erased recorded type depends only on
the substitution at the type's flexible variables. -/
theorem subst_eraseM_congr (σ σ' : Nat → Option RT) (m : MTy)
    (h : ∀ v ∈ flexVarsM m, σ v = σ' v) :
    substRT σ (eraseM m) = substRT σ' (eraseM m) :=
  match m with
  | .base _ => by simp [eraseM, substRT]
  | .var (.rigid _) => by simp [eraseM, mvarAsT, substRT]
  | .var (.flex v) => by simp [eraseM, mvarAsT, substRT, h v (by simp [flexVarsM])]
  | .arrow p e r => by
    have hp := subst_eraseM_congr σ σ' p fun v hv => h v (by simp [flexVarsM, hv])
    have hr := subst_eraseM_congr σ σ' r fun v hv => h v (by simp [flexVarsM, hv])
    simp [eraseM, substRT, hp, hr]
  | .data _ as rs => by
    have has := subst_eraseMs_congr σ σ' as fun v hv => h v (by simp [flexVarsM, hv])
    simp only [eraseM]
    split <;> simp [substRT, has]
  | .handler _ as _ _ _ => by
    have has := subst_eraseMs_congr σ σ' as fun v hv => h v (by simp [flexVarsM, hv])
    simp [eraseM, substRT, has]
termination_by structural m
/-- `subst_eraseM_congr` on a list. -/
theorem subst_eraseMs_congr (σ σ' : Nat → Option RT) (ms : List MTy)
    (h : ∀ v ∈ flexVarsMs ms, σ v = σ' v) :
    substRTs σ (eraseMs ms) = substRTs σ' (eraseMs ms) :=
  match ms with
  | [] => by simp [eraseMs, substRTs]
  | p :: ps => by
    have hp := subst_eraseM_congr σ σ' p fun v hv => h v (by simp [flexVarsMs, hv])
    have hps := subst_eraseMs_congr σ σ' ps fun v hv => h v (by simp [flexVarsMs, hv])
    simp [eraseMs, substRTs, hp, hps]
termination_by structural ms
end

/-- A listed flexible variable's sort is what `lookup` finds. -/
theorem lookup_sortOf (pr : Problem) {v : Nat} (h : v ∈ pr.flex.map (·.1)) :
    pr.flex.lookup v = some (sortOf pr v) := by
  obtain ⟨⟨u, s⟩, hm, rfl⟩ := List.mem_map.1 h
  have := lookup_isSome_of_mem hm
  unfold sortOf
  cases e : pr.flex.lookup u <;> simp_all

/-- H5-types, with the hypotheses it uses: every flexible variable of
`m` listed, and `m` read through the settled completed package. Sort
separation is not needed. -/
theorem H5_types_holds' (pr : Problem) (P : Pkg) (m : MTy) (x : HTy)
    (hv : ∀ v ∈ flexVarsM m, v ∈ pr.flex.map (·.1))
    (hx : underTy (settlePkg (complete pr P)) m = some x) :
    substRT (fun v => ((witnessSub pr (complete pr P) v).map
        (readB (sortOf pr v))).map settleRT) (eraseM m) =
      some (eraseTy x) := by
  rw [← subst_eraseM _ m x hx]
  apply subst_eraseM_congr
  intro v hm
  rw [witness_readB pr P v _ (lookup_sortOf pr (hv v hm)), H5a_holds']

end BuiltH

/-- H5-types holds: the erasure of the type the validator read is the
witness, read at lowering's defaults, substituted into the erased
recorded type. The hypothesis `FlexSortsApart` is not used. -/
theorem H5_types_holds : H5_types :=
  fun pr P m x _ hv hx => BuiltH.H5_types_holds' pr P m x hv hx

end Effects
