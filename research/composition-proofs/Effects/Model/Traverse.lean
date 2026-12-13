/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Two structural traversals of `TyG`, written once: `mapTy` rebuilds a
type, replacing variables and rebuilding each row from its mapped
labels and its tail (filling holes, settling, renaming holes) and each
record's tails by a list function; `foldTy` combines a number over
every variable, tail, record tail and handler type (counting
occurrences, the largest hole). The record-tail arguments differ by use
site (records §1.2): settling and filling drop hole tails, substitution
keeps them; a single hard-wired choice is wrong somewhere. Both are
structural mutual recursions over the nested types.
-/
import Effects.Model.Types

namespace Effects

section Map

variable {T U : Type} (fv : TVar → TyG U)
  (fr : List (LabG (TyG U)) → T → RowG (LabG (TyG U)) U)
  (ftl : List TVar → List TVar)

mutual
/-- Rebuild a type: variables by `fv`, each row by `fr` from its mapped
labels and its tail, each record's fields mapped and its tails by
`ftl`. -/
def mapTy (x : TyG T) : TyG U :=
  match x with
  | .base b => .base b
  | .var v => fv v
  | .arrow p e r => .arrow (mapTy p) (mapRow e) (mapTy r)
  | .data t as rs => .data t (mapTys as) (mapRows rs)
  | .handler e as mk inf cl =>
      .handler e (mapTys as) mk (mapRow inf) (mapOpt cl)
  | .record fs ts => .record (mapFields fs) (ftl ts)
termination_by structural x
/-- `mapTy` on each field's type, labels kept. -/
def mapFields (fs : List (Nat × TyG T)) : List (Nat × TyG U) :=
  match fs with
  | [] => []
  | f :: rest => mapField f :: mapFields rest
termination_by structural fs
/-- `mapTy` on one field's type. -/
def mapField (f : Nat × TyG T) : Nat × TyG U :=
  match f with
  | (l, t) => (l, mapTy t)
termination_by structural f
/-- `mapTy` on a list. -/
def mapTys (xs : List (TyG T)) : List (TyG U) :=
  match xs with
  | [] => []
  | p :: ps => mapTy p :: mapTys ps
termination_by structural xs
/-- `mapRow` on a list. -/
def mapRows (xs : List (RowG (LabG (TyG T)) T)) :
    List (RowG (LabG (TyG U)) U) :=
  match xs with
  | [] => []
  | x :: rest => mapRow x :: mapRows rest
termination_by structural xs
/-- `mapRow` on an optional row. -/
def mapOpt (x : Option (RowG (LabG (TyG T)) T)) :
    Option (RowG (LabG (TyG U)) U) :=
  match x with
  | none => none
  | some c => some (mapRow c)
termination_by structural x
/-- A row: `fr` of the mapped labels and the tail. -/
def mapRow (x : RowG (LabG (TyG T)) T) : RowG (LabG (TyG U)) U :=
  match x with
  | ⟨ls, t⟩ => fr (mapLabs ls) t
termination_by structural x
/-- `mapLab` on a list. -/
def mapLabs (ls : List (LabG (TyG T))) : List (LabG (TyG U)) :=
  match ls with
  | [] => []
  | a :: rest => mapLab a :: mapLabs rest
termination_by structural ls
/-- A label: its arguments mapped, effect and mark kept. -/
def mapLab (a : LabG (TyG T)) : LabG (TyG U) :=
  match a with
  | ⟨e, as, mk⟩ => ⟨e, mapTys as, mk⟩
termination_by structural a
end

end Map

section Fold

variable {T : Type} (c : Nat → Nat → Nat) (ft : T → Nat) (fv : TVar → Nat)
  (fh : T → Option T → Nat) (fl : TVar → Nat)

mutual
/-- Combine by `c` the values `fv` gives every variable, `ft` every
tail, `fh` every handler type (from its R tail and its C's tail) and
`fl` every record tail, at every depth (0 for a base type and an empty
list). A record combines its fields, then its tails in order. -/
def foldTy (x : TyG T) : Nat :=
  match x with
  | .base _ => 0
  | .var v => fv v
  | .arrow p e r => c (c (foldTy p) (foldRow e)) (foldTy r)
  | .data _ as rs => c (foldTys as) (foldRows rs)
  | .handler _ as _ inf cl =>
      c (c (c (foldTys as) (foldRow inf)) (foldOpt cl))
        (fh inf.tail (cl.map (·.tail)))
  | .record fs ts => c (foldFields fs) (ts.foldr (fun v a => c (fl v) a) 0)
termination_by structural x
/-- `foldTy` over each field's type. -/
def foldFields (fs : List (Nat × TyG T)) : Nat :=
  match fs with
  | [] => 0
  | f :: rest => c (foldField f) (foldFields rest)
termination_by structural fs
/-- `foldTy` of one field's type. -/
def foldField (f : Nat × TyG T) : Nat :=
  match f with
  | (_, t) => foldTy t
termination_by structural f
/-- `foldTy` over a list. -/
def foldTys (xs : List (TyG T)) : Nat :=
  match xs with
  | [] => 0
  | p :: ps => c (foldTy p) (foldTys ps)
termination_by structural xs
/-- `foldRow` over a list. -/
def foldRows (xs : List (RowG (LabG (TyG T)) T)) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => c (foldRow x) (foldRows rest)
termination_by structural xs
/-- `foldRow` on an optional row. -/
def foldOpt (x : Option (RowG (LabG (TyG T)) T)) : Nat :=
  match x with
  | none => 0
  | some r => foldRow r
termination_by structural x
/-- A row: its labels' arguments, then its tail. -/
def foldRow (x : RowG (LabG (TyG T)) T) : Nat :=
  match x with
  | ⟨ls, t⟩ => c (foldLabs ls) (ft t)
termination_by structural x
/-- `foldLab` over a list. -/
def foldLabs (ls : List (LabG (TyG T))) : Nat :=
  match ls with
  | [] => 0
  | a :: rest => c (foldLab a) (foldLabs rest)
termination_by structural ls
/-- A label: its arguments. -/
def foldLab (a : LabG (TyG T)) : Nat :=
  match a with
  | ⟨_, as, _⟩ => foldTys as
termination_by structural a
end

end Fold

end Effects
