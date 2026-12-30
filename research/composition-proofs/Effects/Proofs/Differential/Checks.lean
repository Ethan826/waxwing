/-
The differential's per-function comparisons (effects dossier §8, stage
1): for each function, how a case and the code's recorded verdict are
compared with the Lean transcription, and the unit-level statement.
Every comparison applies an existing Effects/Model definition, except
`groupedL`, which is new: it composes Rows.lean's `WellKeyed`, `keysOf`
and `group` into Rows.purs `grouped`'s answer, minus the key order (an
`Ord LabelKey` order the model does not transcribe; Rows.lean calls it
a reporting order).
-/
import Effects.Proofs.Differential.Agree
import Effects.Differential.DataMarks
import Effects.Differential.DataUnary
import Effects.Differential.DataRowEqual
import Effects.Differential.DataTypes
import Effects.Differential.DataConsume
import Effects.Differential.DataFramed
import Effects.Differential.DataWellKeyed
import Effects.Differential.DataRecorded

namespace Effects.Differential

open Effects

/-- Term.purs `holds`. -/
def holdsSame (c : Term × Term) (v : Bool) : Bool := holds c.1 c.2 == v
/-- Term.purs `sameTerm`. -/
def sameTermSame (c : Term × Term) (v : Bool) : Bool :=
  sameTerm c.1 c.2 == v

/-- Rows.purs `grouped` with labels as positions: `none` if a label is
keyless, else each key with its labels' positions in row order (`group`
over the indexed labels, keys in first-occurrence order), and the
tail. -/
def groupedL (r : ERow) : Option (List (LabelKey × List Nat) × Tail) :=
  if decide (WellKeyed keyW r) then
    some ((keysOf keyW r.labels).eraseDups.map (fun k =>
      (k, (group (fun p : Nat × Lab => keyW p.2)
        (r.labels.zipIdx.map fun p => (p.2, p.1)) k).map Prod.fst)),
      r.tail)
  else none

/-- Two lists of (key, positions) groups hold the same groups, in any
order. A set comparison: it is a multiset comparison only because it
also requires `xs`, the model's side, to have no repeated key (checked
here, not assumed; `groupedL` takes its keys through `eraseDups`). With
distinct entries on one side, equal lengths and inclusion both ways
leave no room for a repeat on the other. -/
def sameGroups (xs ys : List (LabelKey × List Nat)) : Bool :=
  (xs.map Prod.fst).eraseDups.length == xs.length &&
  xs.length == ys.length && xs.all (ys.contains ·) && ys.all (xs.contains ·)

/-- `grouped`: the same answer up to the order of keys. -/
def groupedSame (r : ERow) (v : Option (List (LabelKey × List Nat) × Tail)) :
    Bool :=
  match groupedL r, v with
  | none, none => true
  | some (gs, t), some (hs, u) => sameGroups gs hs && t == u
  | _, _ => false

/-- Sites.purs `deferCheck`. -/
def deferSame (r : ERow) (v : Bool) : Bool := decide (DeferOK r) == v
/-- Sites.purs `entryCheck`. -/
def entrySame (r : ERow) (v : Bool) : Bool := decide (EntryOK r) == v
/-- Sites.purs `handlerLitCheck` with one clause row. -/
def litSame (own : Term) (r : ERow) (v : Bool) : Bool :=
  decide (HandlerLitOK own r) == v
/-- Handler.purs `rowEqual` through Equal.purs `samePTy` on a wrapper. -/
def rowEqualSame (wrap : ERow → Ty) (c : ERow × ERow) (v : Bool) : Bool :=
  tyEqB (wrap c.1) (wrap c.2) == v
/-- Equal.purs `samePTy`. -/
def samePTySame (c : Ty × Ty) (v : Bool) : Bool := tyEqB c.1 c.2 == v
/-- Consume.purs `consumed` at a site, through `consumeCheck`. -/
def consumeSame (st : Site) (c : ERow × ERow) (v : Bool) : Bool :=
  decide (ConsumeOK (siteReading st) c.1 c.2) == v
/-- MalformedTerms.purs I3 (j): no keyless `Fail` in `keyedParts` (lines
65-70) by `keylessFail` (lines 89-93), on a package binding one type,
against Types.lean `wkTy` (amendment N8a). -/
def wellKeyedSame (x : Ty) (v : Bool) : Bool := wkTy x == v
/-- Sites.purs `framed`, through `installCheck`. -/
def framedSame (f own : Term) (handlerOf : Term → ERow → Ty)
    (c : ERow × ERow) (v : Bool) : Bool :=
  decide (InstallOK f (handlerOf own c.1) c.2) == v

/-- A recorded obligation's verdict in the model: read through the
shared package (Recorded.lean `oblOf`), then checked with every effect
hole filled by the empty row, which is how the package settles; an
obligation with no reading is refused, as the code refuses it (N9).
The refusal index is not compared here; the manifest records it. -/
def recordedOK (o : MObl) : Bool :=
  match oblOf Data.sharedPackage o with
  | some read => decide (OblOK (fun _ => emptyRow) read)
  | none => false
/-- Equal.purs `equalCheck`, on the shared package settled. -/
def equalSame (c : MTy × MTy) (v : Bool) : Bool :=
  recordedOK (.equal c.1 c.2) == v
/-- Sites.purs `failConcreteCheck`, on the shared package, settled or
as written: the check settles the payload itself. -/
def failConcreteSame (x : MTy) (v : Bool) : Bool :=
  recordedOK (.failConcrete x) == v

/-! Unit-level statements: `BitsExact` (or `AgreeExact`) on a generated
unit. -/

abbrev V := Nat × List Nat

abbrev HoldsExact (u : List (Term × Term) × V) :=
  BitsExact holdsSame u.1 u.2
abbrev SameTermExact (u : List (Term × Term) × V) :=
  BitsExact sameTermSame u.1 u.2
abbrev GroupedExact
    (u : List ERow × List (Option (List (LabelKey × List Nat) × Tail))) :=
  AgreeExact groupedSame u.1 u.2
abbrev DeferExact (u : List ERow × V) := BitsExact deferSame u.1 u.2
abbrev EntryExact (u : List ERow × V) := BitsExact entrySame u.1 u.2
abbrev LitExact (u : Term × List ERow × V) :=
  BitsExact (litSame u.1) u.2.1 u.2.2
abbrev RowEqualExact (u : (ERow → Ty) × List (ERow × ERow) × V) :=
  BitsExact (rowEqualSame u.1) u.2.1 u.2.2
abbrev SamePTyExact (u : List (Ty × Ty) × V) :=
  BitsExact samePTySame u.1 u.2
abbrev ConsumeExact (u : Site × List (ERow × ERow) × V) :=
  BitsExact (consumeSame u.1) u.2.1 u.2.2
abbrev WellKeyedExact (u : List Ty × V) :=
  BitsExact wellKeyedSame u.1 u.2
abbrev EqualExact (u : List (MTy × MTy) × V) :=
  BitsExact equalSame u.1 u.2
abbrev FailConcreteExact (u : List MTy × V) :=
  BitsExact failConcreteSame u.1 u.2
abbrev FramedExact (u : Term × Term × (Term → ERow → Ty) ×
    List (ERow × ERow) × V) :=
  BitsExact (framedSame u.1 u.2.1 u.2.2.1) u.2.2.2.1 u.2.2.2.2

/-- The positions where `same` fails: how mismatches are found (by
`#eval`, research/effects-differential/mismatches.lean); the theorems
then check the list by kernel `decide`. -/
def mismatchesOf {α β : Type} (same : α → β → Bool) (cases : List α)
    (verdicts : List β) : List Nat :=
  ((cases.zip verdicts).zipIdx.filter fun p => !same p.1.1 p.1.2).map
    Prod.snd

end Effects.Differential
