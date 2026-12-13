/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3; restated at every depth by records round 3, N1): H5c and
H5c-rec. Reading a recorded type through a package and erasing it is
Candidate's substitution of the erased type, at every depth, when every
record node `eraseM` keeps satisfies N1. One structural induction over
the recorded type. Its record case uses `rec_case`
(Effects.Proofs.Built.Record), the lemma for one record node given H5c
at the node's fields. `H5c_rec_holds` is `H5c_holds` applied to a
record type.
-/
import Effects.Proofs.Built.Record

namespace Effects
namespace BuiltH

/-- Reading a list of types keeps whether it is empty. -/
theorem underTys_isEmpty (P : Pkg) :
    ∀ (as : List MTy) (as' : List HTy), underTys P as = some as' → as'.isEmpty = as.isEmpty
  | [], as', h => by simp [underTys] at h; subst h; rfl
  | p :: ps, as', h => by
    cases hp : underTy P p <;> cases hps : underTys P ps <;>
      simp [underTys, hp, hps] at h
    subst h; rfl

/-- Reading a list of rows keeps whether it is empty. -/
theorem underRows_isEmpty (P : Pkg) :
    ∀ (rs : List MRow) (rs' : List HRow), underRows P rs = some rs' → rs'.isEmpty = rs.isEmpty
  | [], rs', h => by simp [underRows] at h; subst h; rfl
  | p :: ps, rs', h => by
    cases hp : underRow P p <;> cases hps : underRows P ps <;>
      simp [underRows, hp, hps] at h
    subst h; rfl

mutual
/-- H5c, by structural recursion on the recorded type, with N1 as one
condition on each kept record node. -/
theorem subst_eraseM (P : Pkg) (m : MTy) (hN : ∀ n ∈ keptRecs m, NodeOK P n) :
    ∀ x, underTy P m = some x → substRT (eraseSub P) (eraseM m) = some (eraseTy x) :=
  match m with
  | .base _ => by intro x h; simp [underTy] at h; subst h; simp [eraseM, substRT, eraseTy]
  | .var (.rigid _) => by
    intro x h; simp [underTy] at h; subst h; simp [eraseM, mvarAsT, substRT, eraseTy]
  | .var (.flex v) => by
    intro x h
    simp only [underTy] at h
    simp [eraseM, mvarAsT, substRT, eraseSub, h, canonical_eraseTy]
  | .arrow p e r => by
    intro x h
    have hp' := subst_eraseM P p fun n hn => hN n (by simp [keptRecs, hn])
    have hr' := subst_eraseM P r fun n hn => hN n (by simp [keptRecs, hn])
    cases hp : underTy P p <;> cases he : underRow P e <;> cases hr : underTy P r <;>
      simp [underTy, hp, he, hr] at h
    subst h
    simp [eraseM, substRT, eraseTy, hp' _ hp, hr' _ hr]
  | .data t as rs => by
    intro x h
    have has' := subst_eraseMs P as fun n hn => hN n (by simpa [keptRecs] using hn)
    cases has : underTys P as <;> cases hrs : underRows P rs <;>
      simp [underTy, has, hrs] at h
    subst h
    rename_i as' rs'
    simp only [eraseM, eraseTy, underTys_isEmpty P as as' has, underRows_isEmpty P rs rs' hrs]
    split <;> simp [substRT, has' _ has]
  | .handler _ as mk inf cl => by
    intro x h
    have has' := subst_eraseMs P as fun n hn => hN n (by simpa [keptRecs] using hn)
    cases has : underTys P as <;> cases hmk : markUnder P mk <;>
      cases hinf : underRow P inf <;> cases hcl : underOpt P cl <;>
      simp [underTy, has, hmk, hinf, hcl] at h
    subst h
    simp [eraseM, eraseTy, substRT, has' _ has]
  | .record fs ts => fun x h =>
    rec_case P fs ts x
      (subst_eraseFields P fs fun n hn => hN n (by simp [keptRecs, hn]))
      (hN _ (by simp [keptRecs])) h
termination_by structural m
/-- `subst_eraseM` at each field of a list. -/
theorem subst_eraseFields (P : Pkg) (fs : List (Nat × MTy))
    (hN : ∀ n ∈ keptRecsFields fs, NodeOK P n) :
    ∀ f ∈ fs, ∀ y, underTy P f.2 = some y →
      substRT (eraseSub P) (eraseM f.2) = some (eraseTy y) :=
  match fs with
  | [] => fun _ hf => nomatch hf
  | f :: rest => by
    have h1 := subst_eraseField P f fun n hn => hN n (by simp [keptRecsFields, hn])
    have h2 := subst_eraseFields P rest fun n hn => hN n (by simp [keptRecsFields, hn])
    intro g hg
    rcases List.mem_cons.1 hg with rfl | hg
    · exact h1
    · exact h2 g hg
termination_by structural fs
/-- `subst_eraseM` at one field. -/
theorem subst_eraseField (P : Pkg) (f : Nat × MTy)
    (hN : ∀ n ∈ keptRecsField f, NodeOK P n) :
    ∀ y, underTy P f.2 = some y → substRT (eraseSub P) (eraseM f.2) = some (eraseTy y) :=
  match f with
  | (_, t) => subst_eraseM P t fun n hn => hN n (by simpa [keptRecsField] using hn)
termination_by structural f
/-- `subst_eraseM` on a list. -/
theorem subst_eraseMs (P : Pkg) (ms : List MTy) (hN : ∀ n ∈ keptRecsMs ms, NodeOK P n) :
    ∀ xs, underTys P ms = some xs → substRTs (eraseSub P) (eraseMs ms) = some (eraseTys xs) :=
  match ms with
  | [] => by intro xs h; simp [underTys] at h; subst h; simp [eraseMs, substRTs, eraseTys]
  | p :: ps => by
    intro xs h
    have hp' := subst_eraseM P p fun n hn => hN n (by simp [keptRecsMs, hn])
    have hps' := subst_eraseMs P ps fun n hn => hN n (by simp [keptRecsMs, hn])
    cases hp : underTy P p <;> cases hps : underTys P ps <;>
      simp [underTys, hp, hps] at h
    subst h
    simp [eraseMs, substRTs, eraseTys, hp' _ hp, hps' _ hps]
termination_by structural ms
end

/-- N1's two hypotheses give `NodeOK` at every kept record node. -/
theorem nodeOK_of (P : Pkg) (m : MTy) (hT : RecTailsUntyped P m)
    (hD : LabelsDisjointAt P m) : ∀ n ∈ keptRecs m, NodeOK P n :=
  fun n hn => ⟨hD n hn, fun v hv =>
    hT v (List.mem_flatMap.2 ⟨n, hn, hv⟩)⟩

end BuiltH

/-- H5c holds: erasure commutes with reading a recorded type through a
package, at every depth, under N1's two hypotheses. -/
theorem H5c_holds : H5c := fun P m x hT hD h =>
  BuiltH.subst_eraseM P m (BuiltH.nodeOK_of P m hT hD) x h

/-- H5c-rec holds: H5c's record case, a record whose fields hold records
at any depth. -/
theorem H5c_rec_holds : H5c_rec := fun P _ _ x hT hD h => H5c_holds P _ x hT hD h

end Effects
