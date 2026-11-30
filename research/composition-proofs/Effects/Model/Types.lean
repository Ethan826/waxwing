/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Waxwing types (dossier §2), mirroring Domain.Verdict.EffectPackage's
`PTy`, `PLabel` and `PRow` (Domain/Verdict/EffectPackage/Types.purs:
32-47), records omitted (X6); label keys and type heads as
Features/Check/Strategy/Effects/Package.purs computes them.

Encoding: `TyG T` is a nested inductive whose rows are `RowG (LabG (TyG
T)) T`, so a completed row of Waxwing labels is literally the generic
`Row Lab`. The tail type `T` is a parameter so that the same type
carries completed tails (`Tail`) and tails with holes (`HTail`,
Effects.Model.Holes). Lean 4.35 accepts the nesting through `RowG`,
`LabG`, `List` and `Option`; functions over it are structural mutual
recursions with `termination_by structural`, so the kernel can reduce
them under `decide`.
-/
import Effects.Model.Marks
import Effects.Model.Rows

namespace Effects

/-- An effect reference: a user effect, `Fail` or `Console`
(Domain/Row.purs:50). -/
inductive ERef where
  | eff (e : Nat)
  | fail
  | console
  deriving DecidableEq, Repr

/-- A base type (Domain/Recorded/Atom.purs:101). `data` is `DataBase`,
which I3 keeps out of packages (Types.purs:33) but `typeHead` reads. -/
inductive Base where
  | int
  | bool
  | text
  | unit
  | data (t : Nat)
  deriving DecidableEq, Repr

/-- A type variable: a declared rigid, or a hole (`PVar Var`,
Types.purs:34; holes as Domain/Recorded/Hole.purs:19-32). A settled
package has no type hole. -/
inductive TVar where
  | rigid (k : Nat)
  | hole (n : Nat)
  deriving DecidableEq, Repr

/-- A type's head (Domain.Row `TypeHead`), records omitted (X6). -/
inductive Head where
  | int
  | bool
  | unit
  | text
  | data (t : Nat)
  deriving DecidableEq, Repr

/-- A label's key (Domain/Row.purs:55): the effect, or for `Fail` its
payload's head. -/
inductive LabelKey where
  | eff (r : ERef)
  | fail (h : Head)
  deriving DecidableEq, Repr

/-- A label over argument types `Y` (`PLabel`, Types.purs:43). -/
structure LabG (Y : Type) where
  ref : ERef
  args : List Y
  mark : Term

/-- Waxwing types with row tails `T` (`PTy`, Types.purs:32-38), records
omitted (X6). A handler type carries its label's parts (effect,
arguments, mark), its inference row R and its optional owned clause
row C. -/
inductive TyG (T : Type) where
  | base (b : Base)
  | var (v : TVar)
  | arrow (p : TyG T) (e : RowG (LabG (TyG T)) T) (r : TyG T)
  | data (t : Nat) (as : List (TyG T)) (rs : List (RowG (LabG (TyG T)) T))
  | handler (e : ERef) (as : List (TyG T)) (mk : Term)
      (inf : RowG (LabG (TyG T)) T) (cl : Option (RowG (LabG (TyG T)) T))

/-- Completed, settled types. -/
abbrev Ty := TyG Tail
/-- Labels of completed types (`PLabel`). -/
abbrev Lab := LabG Ty
/-- Completed effect rows (`PRow`): the generic `Row` over `Lab`. -/
abbrev ERow := Row Lab

/-- A type's head. Package.purs:233-245: base types and data by their
names; variables, arrows and handlers have none. -/
def typeHead : Ty → Option Head
  | .base .int => some .int
  | .base .bool => some .bool
  | .base .unit => some .unit
  | .base .text => some .text
  | .base (.data t) => some (.data t)
  | .data t _ _ => some (.data t)
  | .var _ => none
  | .arrow _ _ _ => none
  | .handler _ _ _ _ _ => none

/-- A label's key. Package.purs:228-231: `Fail` is keyed by its first
argument's head (keyless with no argument or a headless payload); any
other effect by itself. -/
def keyW (a : Lab) : Option LabelKey :=
  match a.ref with
  | .fail => (a.args.head?.bind typeHead).map .fail
  | other => some (.eff other)

mutual
/-- Every label at every depth of a type is keyed, a handler type's own
label included. Structural on the type. -/
def wkTy (x : Ty) : Bool :=
  match x with
  | .base _ => true
  | .var _ => true
  | .arrow p e r => wkTy p && wkRow e && wkTy r
  | .data _ as rs => wkTys as && wkRows rs
  | .handler e as mk inf cl =>
      (keyW ⟨e, as, mk⟩).isSome && wkTys as && wkRow inf && wkOpt cl
termination_by structural x
/-- `wkTy` on each type of a list. -/
def wkTys (xs : List Ty) : Bool :=
  match xs with
  | [] => true
  | p :: ps => wkTy p && wkTys ps
termination_by structural xs
/-- `wkRow` on each row of a list. -/
def wkRows (xs : List ERow) : Bool :=
  match xs with
  | [] => true
  | x :: rest => wkRow x && wkRows rest
termination_by structural xs
/-- `wkRow` on an optional row. -/
def wkOpt (x : Option ERow) : Bool :=
  match x with
  | none => true
  | some c => wkRow c
termination_by structural x
/-- Every label of a row is keyed and well keyed inside. -/
def wkRow (x : ERow) : Bool :=
  match x with
  | ⟨ls, _⟩ => wkLabs ls
termination_by structural x
/-- `wkLab` on each label of a list. -/
def wkLabs (ls : List Lab) : Bool :=
  match ls with
  | [] => true
  | a :: rest => wkLab a && wkLabs rest
termination_by structural ls
/-- A label is keyed and its arguments are well keyed. -/
def wkLab (a : Lab) : Bool :=
  match a with
  | ⟨e, as, mk⟩ => (keyW ⟨e, as, mk⟩).isSome && wkTys as
termination_by structural a
end

/-- Every label at every depth of `p` is keyed (dossier §2). -/
def WellKeyedTy (p : Ty) : Prop := wkTy p = true

/-- Every argument of the label is WellKeyedTy (dossier §2); the label's
own key is not required. -/
def WellKeyedLab (a : Lab) : Prop := ∀ p ∈ a.args, WellKeyedTy p

instance (p : Ty) : Decidable (WellKeyedTy p) :=
  inferInstanceAs (Decidable (wkTy p = true))

instance (a : Lab) : Decidable (WellKeyedLab a) :=
  inferInstanceAs (Decidable (∀ p ∈ a.args, wkTy p = true))

end Effects
