/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): H5-types, a corollary of H5a, H5b's lemma and H5c. Candidate's
substitution on an erased recorded type reads the substitution only at
the type's flexible variables and record tails (records round 3); there
the witness read back at lowering's
defaults is the settled package's erasure (H5a and `witness_readB`), and
H5c on the settled package finishes.
-/
import Effects.Proofs.Built.Settle
import Effects.Proofs.Built.Witness
import Effects.Proofs.Built.Under

namespace Effects
namespace BuiltH

/-- `substFields` depends only on `substRT` at each field's type. -/
theorem substFields_congr (σ σ' : Nat → Option RT) :
    ∀ fs : List (Nat × RT), (∀ f ∈ fs, substRT σ f.2 = substRT σ' f.2) →
      substFields σ fs = substFields σ' fs
  | [], _ => rfl
  | (l, t) :: rest, h => by
    have ht := h (l, t) List.mem_cons_self
    simp only [substFields, substField] at *
    rw [ht, substFields_congr σ σ' rest fun f hf => h f (List.mem_cons_of_mem _ hf)]

/-- `mapM` of two functions that agree on a list's elements. -/
theorem mapM_congr {α β : Type} (f g : α → Option β) :
    ∀ l : List α, (∀ a ∈ l, f a = g a) → l.mapM f = l.mapM g
  | [], _ => rfl
  | a :: rest, h => by
    rw [List.mapM_cons, List.mapM_cons, h a List.mem_cons_self,
      mapM_congr f g rest fun x hx => h x (List.mem_cons_of_mem _ hx)]

mutual
/-- Candidate's substitution on an erased recorded type depends only on
the substitution at the type's flexible variables and record tails. -/
theorem subst_eraseM_congr (σ σ' : Nat → Option RT) (m : MTy)
    (h : ∀ v ∈ flexVarsM m, σ v = σ' v) (hr : ∀ v ∈ recTailsM m, σ v = σ' v) :
    substRT σ (eraseM m) = substRT σ' (eraseM m) :=
  match m with
  | .base _ => by simp [eraseM, substRT]
  | .var (.rigid _) => by simp [eraseM, mvarAsT, substRT]
  | .var (.flex v) => by simp [eraseM, mvarAsT, substRT, h v (by simp [flexVarsM])]
  | .arrow p e r => by
    have hp := subst_eraseM_congr σ σ' p (fun v hv => h v (by simp [flexVarsM, hv]))
      (fun v hv => hr v (by simp [recTailsM, hv]))
    have hr' := subst_eraseM_congr σ σ' r (fun v hv => h v (by simp [flexVarsM, hv]))
      (fun v hv => hr v (by simp [recTailsM, hv]))
    simp [eraseM, substRT, hp, hr']
  | .data _ as rs => by
    have has := subst_eraseMs_congr σ σ' as (fun v hv => h v (by simp [flexVarsM, hv]))
      (fun v hv => hr v (by simp [recTailsM, hv]))
    simp only [eraseM]
    split <;> simp [substRT, has]
  | .handler _ as _ _ _ => by
    have has := subst_eraseMs_congr σ σ' as (fun v hv => h v (by simp [flexVarsM, hv]))
      (fun v hv => hr v (by simp [recTailsM, hv]))
    simp [eraseM, substRT, has]
  | .record fs ts => by
    have hfs := subst_eraseFields_congr σ σ' fs (fun v hv => h v (by simp [flexVarsM, hv]))
      (fun v hv => hr v (by simp [recTailsM, hv]))
    have h1 : substFields σ (sortFields (eraseMFields fs)) =
        substFields σ' (sortFields (eraseMFields fs)) := by
      apply substFields_congr
      intro f hf
      rw [eraseMFields_eq] at hf
      obtain ⟨g, hg, rfl⟩ := List.mem_map.1 ((isort_perm _ _).mem_iff.1 hf)
      exact hfs g hg
    have h2 : (isort tvarLe (ts.map mvarAsT)).mapM (rowOfRT σ) =
        (isort tvarLe (ts.map mvarAsT)).mapM (rowOfRT σ') := by
      apply mapM_congr
      intro t ht
      obtain ⟨mt, hm, rfl⟩ := List.mem_map.1 ((isort_perm _ _).mem_iff.1 ht)
      cases mt with
      | rigid k => rfl
      | flex v =>
        simp only [mvarAsT, rowOfRT]
        rw [hr v (by simp [recTailsM]; exact .inl ⟨_, hm, rfl⟩)]
    simp only [eraseM, substRT]
    rw [h1, h2]
termination_by structural m
/-- `subst_eraseM_congr` at each field of a list. -/
theorem subst_eraseFields_congr (σ σ' : Nat → Option RT) (fs : List (Nat × MTy))
    (h : ∀ v ∈ flexVarsFields fs, σ v = σ' v)
    (hr : ∀ v ∈ recTailsFields fs, σ v = σ' v) :
    ∀ f ∈ fs, substRT σ (eraseM f.2) = substRT σ' (eraseM f.2) :=
  match fs with
  | [] => fun _ hf => nomatch hf
  | f :: rest => by
    have h1 := subst_eraseField_congr σ σ' f
      (fun v hv => h v (by simp [flexVarsFields, hv]))
      (fun v hv => hr v (by simp [recTailsFields, hv]))
    have h2 := subst_eraseFields_congr σ σ' rest
      (fun v hv => h v (by simp [flexVarsFields, hv]))
      (fun v hv => hr v (by simp [recTailsFields, hv]))
    intro g hg
    rcases List.mem_cons.1 hg with rfl | hg
    · exact h1
    · exact h2 g hg
termination_by structural fs
/-- `subst_eraseM_congr` at one field. -/
theorem subst_eraseField_congr (σ σ' : Nat → Option RT) (f : Nat × MTy)
    (h : ∀ v ∈ flexVarsField f, σ v = σ' v) (hr : ∀ v ∈ recTailsField f, σ v = σ' v) :
    substRT σ (eraseM f.2) = substRT σ' (eraseM f.2) :=
  match f with
  | (_, t) => subst_eraseM_congr σ σ' t (fun v hv => h v (by simpa [flexVarsField] using hv))
      (fun v hv => hr v (by simpa [recTailsField] using hv))
termination_by structural f
/-- `subst_eraseM_congr` on a list. -/
theorem subst_eraseMs_congr (σ σ' : Nat → Option RT) (ms : List MTy)
    (h : ∀ v ∈ flexVarsMs ms, σ v = σ' v) (hr : ∀ v ∈ recTailsMs ms, σ v = σ' v) :
    substRTs σ (eraseMs ms) = substRTs σ' (eraseMs ms) :=
  match ms with
  | [] => by simp [eraseMs, substRTs]
  | p :: ps => by
    have hp := subst_eraseM_congr σ σ' p (fun v hv => h v (by simp [flexVarsMs, hv]))
      (fun v hv => hr v (by simp [recTailsMs, hv]))
    have hps := subst_eraseMs_congr σ σ' ps (fun v hv => h v (by simp [flexVarsMs, hv]))
      (fun v hv => hr v (by simp [recTailsMs, hv]))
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

/-- H5-types, with the hypotheses it uses: every flexible variable and
every flexible record tail of `m` listed, N1 on the package read, and
`m` read through the settled completed package. Sort separation is not
needed. -/
theorem H5_types_holds' (pr : Problem) (P : Pkg) (m : MTy) (x : HTy)
    (hv : ∀ v ∈ flexVarsM m, v ∈ pr.flex.map (·.1))
    (ht : ∀ v ∈ recTailsM m, v ∈ pr.flex.map (·.1))
    (hT : RecTailsUntyped (settlePkg (complete pr P)) m)
    (hD : LabelsDisjointAt (settlePkg (complete pr P)) m)
    (hx : underTy (settlePkg (complete pr P)) m = some x) :
    substRT (fun v => ((witnessSub pr (complete pr P) v).map
        (readB (sortOf pr v))).map settleRT) (eraseM m) =
      some (eraseTy x) := by
  rw [← subst_eraseM _ m (nodeOK_of _ m hT hD) x hx]
  apply subst_eraseM_congr
  · intro v hm
    rw [witness_readB pr P v _ (lookup_sortOf pr (hv v hm)), H5a_holds']
  · intro v hm
    rw [witness_readB pr P v _ (lookup_sortOf pr (ht v hm)), H5a_holds']

end BuiltH

/-- H5-types holds: the erasure of the type the validator read is the
witness, read at lowering's defaults, substituted into the erased
recorded type. The hypothesis `FlexSortsApart` is not used. -/
theorem H5_types_holds : H5_types :=
  fun pr P m x _ hv ht hT hD hx => BuiltH.H5_types_holds' pr P m x hv ht hT hD hx

end Effects
