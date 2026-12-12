/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): H5c. Candidate's substitution on an erased recorded type gives
the erasure of the type the package reads. Erased package types have no
records, so `canonicalRT` leaves them as they are, and reading drops
rows that erasure drops too.
-/
import Effects.Statements.Built

namespace Effects
namespace BuiltH

mutual
/-- An erased package type has no record, so it is canonical already. -/
theorem canonical_eraseTy {T : Type} (x : TyG T) : canonicalRT (eraseTy x) = eraseTy x :=
  match x with
  | .base _ => by simp [eraseTy, canonicalRT]
  | .var _ => by simp [eraseTy, canonicalRT]
  | .arrow p _ r => by simp [eraseTy, canonicalRT, canonical_eraseTy p, canonical_eraseTy r]
  | .data _ as rs => by
    simp only [eraseTy]
    split <;> simp [canonicalRT, canonical_eraseTys as]
  | .handler _ as _ _ _ => by simp [eraseTy, canonicalRT, canonical_eraseTys as]
termination_by structural x
/-- `canonical_eraseTy` on a list. -/
theorem canonical_eraseTys {T : Type} (xs : List (TyG T)) :
    canonicalRTs (eraseTys xs) = eraseTys xs :=
  match xs with
  | [] => by simp [eraseTys, canonicalRTs]
  | p :: ps => by simp [eraseTys, canonicalRTs, canonical_eraseTy p, canonical_eraseTys ps]
termination_by structural xs
end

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
/-- H5c, by structural recursion on the recorded type. -/
theorem subst_eraseM (P : Pkg) (m : MTy) :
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
    cases hp : underTy P p <;> cases he : underRow P e <;> cases hr : underTy P r <;>
      simp [underTy, hp, he, hr] at h
    subst h
    simp [eraseM, substRT, eraseTy, subst_eraseM P p _ hp, subst_eraseM P r _ hr]
  | .data t as rs => by
    intro x h
    cases has : underTys P as <;> cases hrs : underRows P rs <;>
      simp [underTy, has, hrs] at h
    subst h
    rename_i as' rs'
    simp only [eraseM, eraseTy, underTys_isEmpty P as as' has, underRows_isEmpty P rs rs' hrs]
    split <;> simp [substRT, subst_eraseMs P as _ has]
  | .handler _ as mk inf cl => by
    intro x h
    cases has : underTys P as <;> cases hmk : markUnder P mk <;>
      cases hinf : underRow P inf <;> cases hcl : underOpt P cl <;>
      simp [underTy, has, hmk, hinf, hcl] at h
    subst h
    simp [eraseM, eraseTy, substRT, subst_eraseMs P as _ has]
termination_by structural m
/-- `subst_eraseM` on a list. -/
theorem subst_eraseMs (P : Pkg) (ms : List MTy) :
    ∀ xs, underTys P ms = some xs → substRTs (eraseSub P) (eraseMs ms) = some (eraseTys xs) :=
  match ms with
  | [] => by intro xs h; simp [underTys] at h; subst h; simp [eraseMs, substRTs, eraseTys]
  | p :: ps => by
    intro xs h
    cases hp : underTy P p <;> cases hps : underTys P ps <;>
      simp [underTys, hp, hps] at h
    subst h
    simp [eraseMs, substRTs, eraseTys, subst_eraseM P p _ hp, subst_eraseMs P ps _ hps]
termination_by structural ms
end

end BuiltH

/-- H5c holds: erasure commutes with reading a recorded type through a
package. -/
theorem H5c_holds : H5c := fun P m x h => BuiltH.subst_eraseM P m x h

end Effects
