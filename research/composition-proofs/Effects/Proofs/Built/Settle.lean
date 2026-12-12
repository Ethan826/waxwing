/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): H5a and H5d. Erasure drops every effect row, keeping only how
many rows a data type carries, so it does not see how effect holes are
filled (H5d); and settling a package then erasing it is erasing then
settling the erased type at lowering's defaults (H5a).
-/
import Effects.Statements.Built
import Effects.Proofs.Built.Sort

namespace Effects
namespace BuiltH

section Rebuild

variable {T U U' : Type}

/-- `mapTys` keeps whether a list is empty. -/
theorem mapTys_isEmpty (fv : TVar → TyG U)
    (fr : List (LabG (TyG U)) → T → RowG (LabG (TyG U)) U) (xs : List (TyG T)) :
    (mapTys fv fr xs).isEmpty = xs.isEmpty := by
  cases xs <;> simp [mapTys]

/-- `mapRows` keeps whether a list is empty. -/
theorem mapRows_isEmpty (fv : TVar → TyG U)
    (fr : List (LabG (TyG U)) → T → RowG (LabG (TyG U)) U)
    (xs : List (RowG (LabG (TyG T)) T)) :
    (mapRows fv fr xs).isEmpty = xs.isEmpty := by
  cases xs <;> simp [mapRows]

variable (fv : TVar → TyG U) (fr : List (LabG (TyG U)) → T → RowG (LabG (TyG U)) U)
  (fv' : TVar → TyG U') (fr' : List (LabG (TyG U')) → T → RowG (LabG (TyG U')) U')

mutual
/-- Two rebuilds of a type whose variable images erase alike erase
alike, whatever they do to rows. -/
theorem erase_mapTy (h : ∀ v, eraseTy (fv v) = eraseTy (fv' v)) (x : TyG T) :
    eraseTy (mapTy fv fr x) = eraseTy (mapTy fv' fr' x) :=
  match x with
  | .base _ => by simp [mapTy, eraseTy]
  | .var v => by simp [mapTy, h v]
  | .arrow p _ r => by simp [mapTy, eraseTy, erase_mapTy h p, erase_mapTy h r]
  | .data _ as rs => by
    simp only [mapTy, eraseTy, mapTys_isEmpty, mapRows_isEmpty, erase_mapTys h as]
  | .handler _ as _ _ _ => by simp [mapTy, eraseTy, erase_mapTys h as]
termination_by structural x
/-- `erase_mapTy` on a list. -/
theorem erase_mapTys (h : ∀ v, eraseTy (fv v) = eraseTy (fv' v))
    (xs : List (TyG T)) :
    eraseTys (mapTys fv fr xs) = eraseTys (mapTys fv' fr' xs) :=
  match xs with
  | [] => by simp [mapTys, eraseTys]
  | p :: ps => by simp [mapTys, eraseTys, erase_mapTy h p, erase_mapTys h ps]
termination_by structural xs
end

end Rebuild

/-- A settled type variable and a type variable read through a filling
erase alike. -/
theorem erase_settleVar (v : TVar) : eraseTy (settleVar v) = eraseTy (settleHVar v) := by
  cases v <;> rfl

/-- H5d: what is built does not depend on how effect holes are filled. -/
theorem H5d_holds' (fill fill' : Nat → ERow) (x : HTy) :
    eraseTy (fillTy fill x) = eraseTy (fillTy fill' x) ∧
      eraseTy (fillTy fill x) = eraseTy (settleTy x) :=
  ⟨erase_mapTy _ _ _ _ (fun _ => rfl) x, erase_mapTy _ _ _ _ erase_settleVar x⟩

mutual
/-- Settling then erasing a type is erasing then settling. -/
theorem erase_settleTy (x : HTy) :
    eraseTy (mapTy settleHVar settleRowTail x) = settleRT (eraseTy x) :=
  match x with
  | .base _ => by simp [mapTy, eraseTy, settleRT]
  | .var v => by cases v <;> simp [mapTy, eraseTy, settleHVar, settleRT]
  | .arrow p _ r => by
    simp [mapTy, eraseTy, settleRT, erase_settleTy p, erase_settleTy r]
  | .data _ as rs => by
    simp only [mapTy, eraseTy, mapTys_isEmpty, mapRows_isEmpty]
    split <;> simp [settleRT, erase_settleTys as]
  | .handler _ as _ _ _ => by simp [mapTy, eraseTy, settleRT, erase_settleTys as]
termination_by structural x
/-- `erase_settleTy` on a list. -/
theorem erase_settleTys (xs : List HTy) :
    eraseTys (mapTys settleHVar settleRowTail xs) = settleRTs (eraseTys xs) :=
  match xs with
  | [] => by simp [mapTys, eraseTys, settleRTs]
  | p :: ps => by
    simp [mapTys, eraseTys, settleRTs, erase_settleTy p, erase_settleTys ps]
termination_by structural xs
end

/-- `settleFields` settles each field's type. -/
theorem settleFields_eq :
    ∀ fs : List (Nat × RT), settleFields fs = fs.map fun f => (f.1, settleRT f.2)
  | [] => by simp [settleFields]
  | (l, t) :: rest => by simp [settleFields, settleField, settleFields_eq rest]

/-- `eraseRec`, with its field order written as `sortFields`. -/
theorem eraseRec_eq (r : RecRow) :
    eraseRec r = .record (sortFields (r.fields.map fun f => (f.1, eraseTy f.2)))
      (isort tvarLe r.tails) := rfl

/-- Filtering a sorted list of type variables is sorting the filtered
list. -/
theorem filter_isort (p : TVar → Bool) (ts : List TVar) :
    (isort tvarLe ts).filter p = isort tvarLe (ts.filter p) :=
  tvar_eq_of_perm (((isort_perm _ ts).filter p).trans (isort_perm _ _).symm)
    ((tvar_sorted ts).filter p) (tvar_sorted _)

/-- Settling then erasing a record row is erasing then settling. -/
theorem erase_settleRec (r : RecRow) : eraseRec (settleRec r) = settleRT (eraseRec r) := by
  rw [eraseRec_eq, eraseRec_eq]
  simp only [settleRec, settleRT, settleFields_eq, filter_isort]
  congr 1
  rw [sortFields_map (fun f => (f.1, settleRT f.2)) (fun _ => rfl)]
  simp [List.map_map, Function.comp_def, settleTy, erase_settleTy]

/-- Looking up in a list whose values are mapped is mapping the lookup. -/
theorem lookup_map_snd {γ δ : Type} (f : γ → δ) (v : Nat) :
    ∀ l : List (Nat × γ),
      (l.map fun b => (b.1, f b.2)).lookup v = (l.lookup v).map f
  | [] => rfl
  | (k, b) :: rest => by
    simp only [List.map_cons, List.lookup]
    split <;> simp [lookup_map_snd f v rest]

/-- H5a: settling a package then erasing it is settling the erasure at
lowering's defaults. -/
theorem H5a_holds' (P : Pkg) (v : Nat) :
    eraseSub (settlePkg P) v = (eraseSub P v).map settleRT := by
  simp only [eraseSub, settlePkg, lookup_map_snd]
  cases P.types.lookup v with
  | some t => simp [settleTy, erase_settleTy]
  | none => cases P.rows.lookup v <;> simp [erase_settleRec]

end BuiltH

/-- H5a holds: the defaults the obligations judge are lowering's, on
packages. -/
theorem H5a_holds : H5a := BuiltH.H5a_holds'

/-- H5d holds: what is built does not depend on how effect holes are
filled. -/
theorem H5d_holds : H5d := BuiltH.H5d_holds'

end Effects
