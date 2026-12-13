/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

B1's definitions (round 2 §1.1): every label at every depth of a
package image (`labsTy`), I3 (j) (`i3j`), record check 3 with check 5's
`Fail` arity folded in (`rec3`, `payloadOK`; X15), and the keyedness of
every row and type an obligation carries (`wkObl`). Also `InstallOwned`
(§1.0), record check 4's Install row.
-/
import Effects.Model.Recorded

namespace Effects

section Labels

variable {T : Type}

mutual
/-- Every label at every depth of a type, a handler type's own label
included (MalformedTerms.purs `tyParts`/`labelWith`, lines 164-226). -/
def labsTy (x : TyG T) : List (LabG (TyG T)) :=
  match x with
  | .base _ => []
  | .var _ => []
  | .arrow p e r => labsTy p ++ labsRow e ++ labsTy r
  | .data _ as rs => labsTys as ++ labsRows rs
  | .handler e as mk inf cl =>
      ⟨e, as, mk⟩ :: (labsTys as ++ labsRow inf ++ labsOpt cl)
  | .record fs _ => labsFields fs
termination_by structural x
/-- `labsTy` over each field's type. -/
def labsFields (fs : List (Nat × TyG T)) : List (LabG (TyG T)) :=
  match fs with
  | [] => []
  | f :: rest => labsField f ++ labsFields rest
termination_by structural fs
/-- `labsTy` of one field's type. -/
def labsField (f : Nat × TyG T) : List (LabG (TyG T)) :=
  match f with
  | (_, t) => labsTy t
termination_by structural f
/-- `labsTy` over a list. -/
def labsTys (xs : List (TyG T)) : List (LabG (TyG T)) :=
  match xs with
  | [] => []
  | p :: ps => labsTy p ++ labsTys ps
termination_by structural xs
/-- `labsRow` over a list. -/
def labsRows (xs : List (RowG (LabG (TyG T)) T)) : List (LabG (TyG T)) :=
  match xs with
  | [] => []
  | x :: rest => labsRow x ++ labsRows rest
termination_by structural xs
/-- `labsRow` on an optional row. -/
def labsOpt (x : Option (RowG (LabG (TyG T)) T)) : List (LabG (TyG T)) :=
  match x with
  | none => []
  | some c => labsRow c
termination_by structural x
/-- Every label at every depth of a row. -/
def labsRow (x : RowG (LabG (TyG T)) T) : List (LabG (TyG T)) :=
  match x with
  | ⟨ls, _⟩ => labsLabs ls
termination_by structural x
/-- `labsLab` over a list. -/
def labsLabs (ls : List (LabG (TyG T))) : List (LabG (TyG T)) :=
  match ls with
  | [] => []
  | a :: rest => labsLab a ++ labsLabs rest
termination_by structural ls
/-- A label, then every label inside its arguments. -/
def labsLab (a : LabG (TyG T)) : List (LabG (TyG T)) :=
  match a with
  | ⟨e, as, mk⟩ => ⟨e, as, mk⟩ :: labsTys as
termination_by structural a
end

end Labels

/-- A label's key with its arguments settled (MalformedTerms.purs:89-93
`keylessFail`): `keyW` of the label whose arguments are `settleTy`'d;
`fillTy ∅` only converts the settled (hole-free) arguments to `Ty`. -/
def settledKey (a : HLab) : Option LabelKey :=
  keyW ⟨a.ref, a.args.map (fun x => fillTy (fun _ => emptyRow) (settleTy x)),
    a.mark⟩

/-- I3 (j) on one label: not `Fail`, or keyed once settled. -/
def i3jLab (a : HLab) : Bool := a.ref != .fail || (settledKey a).isSome

/-- I3 (j) (MalformedTerms.purs:89-93 over `keyedParts`, lines 65-70):
every `Fail` label at every depth of every image in `P.types`,
`P.effects` and `P.rows` is keyed once settled. The rows map is scanned
as the code does (MalformedTerms.purs:70, 179-181), each entry as its
record type (records §1.2, N4; X14 lifted). -/
def i3j (P : Pkg) : Bool :=
  (imagesTy P).all (fun x => (labsTy x).all i3jLab) &&
    (imagesRow P).all (fun r => (labsRow r).all i3jLab) &&
    P.rows.all (fun b => (labsTy b.2.ty).all i3jLab)

/-- Record.purs `payloadWrong` (lines 176-184), negated: a base or data
payload is fine; a flexible variable only if a `FailConcrete` names it
(`conc`); a rigid, an arrow or a handler type is a defect; a record
only when it has no tail (`MRecord _ tails → not (null tails)`,
Record.purs:182). Check 1's
"flexible type variable" membership is a hypothesis (X12). -/
def payloadOK (conc : List Nat) : MTy → Bool
  | .base _ => true
  | .data _ _ _ => true
  | .var (.flex v) => conc.contains v
  | .var (.rigid _) => false
  | .arrow _ _ _ => false
  | .handler _ _ _ _ _ => false
  | .record _ tails => tails.isEmpty

mutual
/-- Every recorded label at every depth of a recorded type, a handler
type's own label included (RecordRefs.purs `tyRefs`/`labelRefs`). -/
def mlabsTy (x : MTy) : List MLab :=
  match x with
  | .base _ => []
  | .var _ => []
  | .arrow p e r => mlabsTy p ++ mlabsRow e ++ mlabsTy r
  | .data _ as rs => mlabsTys as ++ mlabsRows rs
  | .handler e as mk inf cl =>
      ⟨e, as, mk⟩ :: (mlabsTys as ++ mlabsRow inf ++ mlabsOpt cl)
  | .record fs _ => mlabsFields fs
termination_by structural x
/-- `mlabsTy` over each field's type. -/
def mlabsFields (fs : List (Nat × MTy)) : List MLab :=
  match fs with
  | [] => []
  | f :: rest => mlabsField f ++ mlabsFields rest
termination_by structural fs
/-- `mlabsTy` of one field's type. -/
def mlabsField (f : Nat × MTy) : List MLab :=
  match f with
  | (_, t) => mlabsTy t
termination_by structural f
/-- `mlabsTy` over a list. -/
def mlabsTys (xs : List MTy) : List MLab :=
  match xs with
  | [] => []
  | p :: ps => mlabsTy p ++ mlabsTys ps
termination_by structural xs
/-- `mlabsRow` over a list. -/
def mlabsRows (xs : List MRow) : List MLab :=
  match xs with
  | [] => []
  | x :: rest => mlabsRow x ++ mlabsRows rest
termination_by structural xs
/-- `mlabsRow` on an optional row. -/
def mlabsOpt (x : Option MRow) : List MLab :=
  match x with
  | none => []
  | some c => mlabsRow c
termination_by structural x
/-- Every recorded label at every depth of a recorded row. -/
def mlabsRow (x : MRow) : List MLab :=
  match x with
  | ⟨ls, _⟩ => mlabsLabs ls
termination_by structural x
/-- `mlabsLab` over a list. -/
def mlabsLabs (ls : List MLab) : List MLab :=
  match ls with
  | [] => []
  | a :: rest => mlabsLab a ++ mlabsLabs rest
termination_by structural ls
/-- A recorded label, then every label inside its arguments. -/
def mlabsLab (a : MLab) : List MLab :=
  match a with
  | ⟨e, as, mk⟩ => ⟨e, as, mk⟩ :: mlabsTys as
termination_by structural a
end

/-- Every recorded label an obligation carries (RecordRefs.purs
`obligationRefs`, lines 61-74; HandlerLit and Defer carry none in the
model, §1.0). -/
def mlabsObl : MObl → List MLab
  | .equal x y => mlabsTy x ++ mlabsTy y
  | .consume _ _ _ s ρ => mlabsRow s ++ mlabsRow ρ
  | .install _ h ρ => mlabsTy h ++ mlabsRow ρ
  | .entry r => mlabsRow r
  | .failConcrete t => mlabsTy t
  | _ => []

/-- The variable of a `FailConcrete (MVar (flex v))` (RecordRefs.purs
`scopeOf.concrete`, Record.purs `concreteOn`). -/
def concOf : MObl → Option Nat
  | .failConcrete (.var (.flex v)) => some v
  | _ => none

/-- Record check 3 on one label: not `Fail`, or exactly one argument
(check 5's arity, X15) that `payloadOK` accepts. -/
def rec3Lab (conc : List Nat) (a : MLab) : Bool :=
  a.ref != .fail ||
    match a.args with
    | [p] => payloadOK conc p
    | _ => false

/-- Record check 3 (RecordRefs.purs:139-153; arity 1 from
Arity.purs:71-79): every `Fail` label at every depth of `ms` has one
argument and `payloadOK` on it, `conc` the flexible variables some
`FailConcrete (var (flex v))` of `ms` names. -/
def rec3 (ms : List MObl) : Bool :=
  (ms.flatMap mlabsObl).all (rec3Lab (ms.filterMap concOf))

/-- `wkTy`/`wkRow` of every filled type and row an obligation carries. -/
def wkObl (fill : Nat → ERow) : Obl → Bool
  | .equal x y => wkTy (fillTy fill x) && wkTy (fillTy fill y)
  | .consume _ s ρ => wkRow (fillRow fill s) && wkRow (fillRow fill ρ)
  | .handlerLit _ cs => cs.all fun c => wkRow (fillRow fill c)
  | .install _ h ρ => wkTy (fillTy fill h) && wkRow (fillRow fill ρ)
  | .defer d => wkRow (fillRow fill d)
  | .entry r => wkRow (fillRow fill r)
  | .failConcrete t => wkTy (fillTy fill t)

/-- Record check 4, Install row only (RecordCompanions.purs:148-155,
107-119): each `AtInstalledC` consumption `s` into `ρ` has an Install of
a recorded handler type into the same `ρ` whose clause row (rule J) is
`s`. -/
def InstallOwned (ms : List MObl) : Prop :=
  ∀ mk bare s ρ, MObl.consume .atInstalledC mk bare s ρ ∈ ms →
    ∃ frame e as hm inf cl,
      MObl.install frame (.handler e as hm inf cl) ρ ∈ ms ∧ s = cl.getD inf

end Effects
