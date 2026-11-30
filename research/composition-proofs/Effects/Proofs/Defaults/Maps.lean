/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
how the interface's `mapTy` moves tails. Renaming tails renames the
tail list, and two row builders that agree on a type's tails rebuild it
the same way.
-/
import Effects.Proofs.Defaults.Tails

namespace Effects
namespace DefaultsD

section Rename

variable {T U : Type} (g : T → U)

/-- The row builder that renames a tail by `g`, as forcing does. -/
def ren (ls : List (LabG (TyG U))) (t : T) : RowG (LabG (TyG U)) U :=
  ⟨ls, g t⟩

mutual
/-- Renaming the tails of a type renames its tail list. -/
theorem rTy (x : TyG T) :
    tlTy (mapTy TyG.var (ren g) x) = (tlTy x).map g :=
  match x with
  | .base _ => by simp [mapTy, tlTy]
  | .var _ => by simp [mapTy, tlTy]
  | .arrow p e r => by simp [mapTy, tlTy, rTy p, rRow e, rTy r]
  | .data _ as rs => by simp [mapTy, tlTy, rTys as, rRows rs]
  | .handler _ as _ inf cl => by
    simp [mapTy, tlTy, rTys as, rRow inf, rOpt cl]
termination_by structural x
/-- `rTy` over a list. -/
theorem rTys (xs : List (TyG T)) :
    tlTys (mapTys TyG.var (ren g) xs) = (tlTys xs).map g :=
  match xs with
  | [] => by simp [mapTys, tlTys]
  | p :: ps => by simp [mapTys, tlTys, rTy p, rTys ps]
termination_by structural xs
/-- `rRow` over a list. -/
theorem rRows (xs : List (RowG (LabG (TyG T)) T)) :
    tlRows (mapRows TyG.var (ren g) xs) = (tlRows xs).map g :=
  match xs with
  | [] => by simp [mapRows, tlRows]
  | x :: rest => by simp [mapRows, tlRows, rRow x, rRows rest]
termination_by structural xs
/-- `rRow` on an optional row. -/
theorem rOpt (x : Option (RowG (LabG (TyG T)) T)) :
    tlOpt (mapOpt TyG.var (ren g) x) = (tlOpt x).map g :=
  match x with
  | none => by simp [mapOpt, tlOpt]
  | some c => by simp [mapOpt, tlOpt, rRow c]
termination_by structural x
/-- Renaming the tails of a row renames its tail list. -/
theorem rRow (x : RowG (LabG (TyG T)) T) :
    tlRow (mapRow TyG.var (ren g) x) = (tlRow x).map g :=
  match x with
  | ⟨ls, t⟩ => by simp [mapRow, tlRow, ren, rLabs ls]
termination_by structural x
/-- `rLab` over a list. -/
theorem rLabs (ls : List (LabG (TyG T))) :
    tlLabs (mapLabs TyG.var (ren g) ls) = (tlLabs ls).map g :=
  match ls with
  | [] => by simp [mapLabs, tlLabs]
  | a :: rest => by simp [mapLabs, tlLabs, rLab a, rLabs rest]
termination_by structural ls
/-- Renaming the tails of a label renames its tail list. -/
theorem rLab (a : LabG (TyG T)) :
    tlLab (mapLab TyG.var (ren g) a) = (tlLab a).map g :=
  match a with
  | ⟨_, as, _⟩ => by simp [mapLab, tlLab, rTys as]
termination_by structural a
end

end Rename

section Congr

variable {T U : Type} (fv : TVar → TyG U)
  (f1 f2 : List (LabG (TyG U)) → T → RowG (LabG (TyG U)) U)

mutual
/-- Two row builders that agree at every tail of a type rebuild it the
same way. -/
theorem cTy (x : TyG T) (h : ∀ t ∈ tlTy x, ∀ ls, f1 ls t = f2 ls t) :
    mapTy fv f1 x = mapTy fv f2 x :=
  match x with
  | .base _ => by simp [mapTy]
  | .var _ => by simp [mapTy]
  | .arrow p e r => by
    simp only [tlTy, List.mem_append] at h
    simp only [mapTy, cTy p fun t ht => h t (.inl (.inl ht)),
      cRow e fun t ht => h t (.inl (.inr ht)), cTy r fun t ht => h t (.inr ht)]
  | .data _ as rs => by
    simp only [tlTy, List.mem_append] at h
    simp only [mapTy, cTys as fun t ht => h t (.inl ht),
      cRows rs fun t ht => h t (.inr ht)]
  | .handler _ as _ inf cl => by
    simp only [tlTy, List.mem_append] at h
    simp only [mapTy, cTys as fun t ht => h t (.inl (.inl ht)),
      cRow inf fun t ht => h t (.inl (.inr ht)),
      cOpt cl fun t ht => h t (.inr ht)]
termination_by structural x
/-- `cTy` over a list. -/
theorem cTys (xs : List (TyG T)) (h : ∀ t ∈ tlTys xs, ∀ ls, f1 ls t = f2 ls t) :
    mapTys fv f1 xs = mapTys fv f2 xs :=
  match xs with
  | [] => by simp [mapTys]
  | p :: ps => by
    simp only [tlTys, List.mem_append] at h
    simp only [mapTys, cTy p fun t ht => h t (.inl ht),
      cTys ps fun t ht => h t (.inr ht)]
termination_by structural xs
/-- `cRow` over a list. -/
theorem cRows (xs : List (RowG (LabG (TyG T)) T))
    (h : ∀ t ∈ tlRows xs, ∀ ls, f1 ls t = f2 ls t) :
    mapRows fv f1 xs = mapRows fv f2 xs :=
  match xs with
  | [] => by simp [mapRows]
  | x :: rest => by
    simp only [tlRows, List.mem_append] at h
    simp only [mapRows, cRow x fun t ht => h t (.inl ht),
      cRows rest fun t ht => h t (.inr ht)]
termination_by structural xs
/-- `cRow` on an optional row. -/
theorem cOpt (x : Option (RowG (LabG (TyG T)) T))
    (h : ∀ t ∈ tlOpt x, ∀ ls, f1 ls t = f2 ls t) :
    mapOpt fv f1 x = mapOpt fv f2 x :=
  match x with
  | none => by simp [mapOpt]
  | some c => by
    simp only [tlOpt] at h
    simp only [mapOpt, cRow c h]
termination_by structural x
/-- Two row builders that agree at every tail of a row rebuild it the
same way. -/
theorem cRow (x : RowG (LabG (TyG T)) T)
    (h : ∀ t ∈ tlRow x, ∀ ls, f1 ls t = f2 ls t) :
    mapRow fv f1 x = mapRow fv f2 x :=
  match x with
  | ⟨ls, t⟩ => by
    simp only [tlRow, List.mem_append, List.mem_singleton] at h
    simp only [mapRow, cLabs ls fun t ht => h t (.inl ht), h t (.inr rfl)]
termination_by structural x
/-- `cLab` over a list. -/
theorem cLabs (ls : List (LabG (TyG T)))
    (h : ∀ t ∈ tlLabs ls, ∀ ls, f1 ls t = f2 ls t) :
    mapLabs fv f1 ls = mapLabs fv f2 ls :=
  match ls with
  | [] => by simp [mapLabs]
  | a :: rest => by
    simp only [tlLabs, List.mem_append] at h
    simp only [mapLabs, cLab a fun t ht => h t (.inl ht),
      cLabs rest fun t ht => h t (.inr ht)]
termination_by structural ls
/-- Two row builders that agree at every tail of a label's arguments
rebuild it the same way. -/
theorem cLab (a : LabG (TyG T)) (h : ∀ t ∈ tlLab a, ∀ ls, f1 ls t = f2 ls t) :
    mapLab fv f1 a = mapLab fv f2 a :=
  match a with
  | ⟨_, as, _⟩ => by
    simp only [tlLab] at h
    simp only [mapLab, cTys as h]
termination_by structural a
end

end Congr

end DefaultsD
end Effects
