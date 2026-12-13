/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Completion (Features/Check/Strategy/Effects/Complete.purs) on the
package model, and the hole-sort facts J5 reads. Amended 2026-11-30
(owner ruling on J5): fresh holes for absent record-row variables, and
type and record-row hole counts.
-/
import Effects.Model.Packages

namespace Effects

/-- A flexible variable's sort, of the two completion binds. -/
inductive VSort where
  | type
  | row
  deriving DecidableEq, Repr

/-- An effect variable a forced tail copies: rigid, or fresh. -/
inductive ESrc where
  | rigid (k : Nat)
  | fresh (n : Nat)

/-- The recorded problem's part completion reads: the flexible type and
record-row variables with their sorts, in `Ord Var` order, and the
forced tails (Forced.purs `forcedTails`), each a fresh effect variable
with its source. Neither distinctness nor order is enforced: they
change only hole numbering and which of two bindings of one variable
`lookup` sees, and J1 reads only bindings already in the input while
J5 reads only that every fresh number is new (see the report of
revision 3.3, M5). -/
structure Problem where
  flex : List (Nat × VSort)
  forced : List (Nat × ESrc)

/-- A hole number plus one, at a type or record-row hole. -/
def varHole1 : TVar → Nat
  | .hole n => n + 1
  | .rigid _ => 0
/-- A hole number plus one, at an effect hole. -/
def tailHole1 : HTail → Nat
  | .hole n => n + 1
  | _ => 0

/-- The largest hole number plus one in a type (0 if none), record-tail
holes at every depth included (Complete.purs:124, 130 `recordHoles`). -/
def tyHole1 : HTy → Nat := foldTy max tailHole1 varHole1 (fun _ _ => 0) varHole1

/-- Complete.purs `nextHole` (lines 99-104): one past the largest hole
number in the types, records and effects, or 0. -/
def nextHole (P : Pkg) : Nat :=
  max (P.types.foldr (fun b acc => max (tyHole1 b.2) acc) 0) <|
  max (P.rows.foldr (fun b acc => max (recHole1 b.2) acc) 0)
    (P.effects.foldr (fun b acc => max (rowHole1 b.2) acc) 0)
where
  /-- A record row's largest hole plus one. -/
  recHole1 (r : RecRow) : Nat :=
    max (r.fields.foldr (fun f acc => max (tyHole1 f.2) acc) 0)
      (r.tails.foldr (fun v acc => max (varHole1 v) acc) 0)
  /-- An effect row's largest hole plus one. -/
  rowHole1 (x : HRow) : Nat :=
    foldRow max tailHole1 varHole1 (fun _ _ => 0) varHole1 x

/-- Whether `P` binds a flexible variable at its sort. -/
def boundAt (P : Pkg) : Nat × VSort → Bool
  | (v, .type) => (P.types.lookup v).isSome
  | (v, .row) => (P.rows.lookup v).isSome

/-- Complete.purs `bindFresh` (lines 81-94), numbering from `k`: a type
variable to a type hole, a record-row variable to a record of one hole
tail. -/
def bindFrom (P : Pkg) : Nat → List (Nat × VSort) → Pkg
  | _, [] => P
  | k, (v, .type) :: rest =>
      bindFrom { P with types := P.types ++ [(v, .var (.hole k))] } (k + 1) rest
  | k, (v, .row) :: rest =>
      bindFrom { P with rows := P.rows ++ [(v, ⟨[], [.hole k]⟩)] } (k + 1) rest

/-- Complete.purs `freshHoles` (lines 63-75): the absent flexible
variables of both sorts, together, bound to fresh holes from
`nextHole`. -/
def freshHoles (pr : Problem) (P : Pkg) : Pkg :=
  bindFrom P (nextHole P) (pr.flex.filter fun vs => !boundAt P vs)

/-- A forced tail's source image in the input (Complete.purs:110-117): a
rigid source is itself, a fresh one its binding. -/
def srcImage (input : Pkg) : ESrc → Option HRow
  | .rigid k => some ⟨[], .rigid k⟩
  | .fresh n => input.effects.lookup n

/-- Complete.purs `forceAll` (lines 110-117): each forced tail bound to
an exact copy of its source's input image (`Map.insert`, so a prepend
that shadows); an absent source leaves it unbound. -/
def forceAll (pr : Problem) (input P : Pkg) : Pkg :=
  { P with effects := pr.forced.foldl step P.effects }
where
  /-- One forced tail. -/
  step (effs : List (Nat × HRow)) (f : Nat × ESrc) : List (Nat × HRow) :=
    match srcImage input f.2 with
    | some img => (f.1, img) :: effs
    | none => effs

/-- Complete.purs `complete` (lines 44-47): P_cu. -/
def complete (pr : Problem) (P : Pkg) : Pkg := forceAll pr P (freshHoles pr P)

/-- I3's separation of sorts, check (b) `wrongSort` (Malformed.purs:
97-108: each package key's recorded sort is its map's): a flexible type
variable has no record-row binding and a flexible record-row variable
no type binding. J1 needs only the first half. -/
def FlexSortsApart (pr : Problem) (P : Pkg) : Prop :=
  ∀ p ∈ pr.flex,
    (p.2 = .type → (P.rows.lookup p.1).isNone = true) ∧
    (p.2 = .row → (P.types.lookup p.1).isNone = true)

/-- 1 at type-variable hole `n`. -/
def tvHit (n : Nat) (v : TVar) : Nat := if v = .hole n then 1 else 0

/-- How often `n` occurs in `P` as a type hole: in the types, the
record fields and the effect rows' label arguments. -/
def typeHoleCount (n : Nat) (P : Pkg) : Nat :=
  P.types.foldr (fun b acc => ty b.2 + acc) 0 +
  P.rows.foldr (fun b acc => fields b.2 + acc) 0 +
  P.effects.foldr (fun b acc => row b.2 + acc) 0
where
  /-- Type holes `n` in one type. -/
  ty (x : HTy) : Nat :=
    foldTy (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) x
  /-- Type holes `n` in a record's fields. -/
  fields (r : RecRow) : Nat := r.fields.foldr (fun f a => ty f.2 + a) 0
  /-- Type holes `n` in an effect row's label arguments. -/
  row (x : HRow) : Nat :=
    foldRow (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) x

/-- How often `n` occurs in `P` as a record-row hole, a record's tail,
at every depth: the rows map's tails and the record tails nested in
the types, the rows map's fields and the effect rows' label arguments
(MalformedTerms.purs:95-113 over `recordParts`, lines 179-181; records
§1.2). A rows-map entry is read as its record type (`RecRow.ty`), so
its own tails are counted with its fields' nested ones. -/
def rowHoleCount (n : Nat) (P : Pkg) : Nat :=
  P.types.foldr (fun b acc => ty b.2 + acc) 0 +
  P.rows.foldr (fun b acc => ty b.2.ty + acc) 0 +
  P.effects.foldr (fun b acc => row b.2 + acc) 0
where
  /-- Record-tail holes `n` in one type. -/
  ty (x : HTy) : Nat :=
    foldTy (· + ·) (fun _ => 0) (fun _ => 0) (fun _ _ => 0) (tvHit n) x
  /-- Record-tail holes `n` in an effect row's label arguments. -/
  row (x : HRow) : Nat :=
    foldRow (· + ·) (fun _ => 0) (fun _ => 0) (fun _ _ => 0) (tvHit n) x

/-- No hole number is both a type hole and a record-row hole
(MalformedTerms.purs `twoSortHoles`, lines 95-113, I3 (h), at the
pair of sorts G0 reads). -/
def NoTypeRowHoles (P : Pkg) : Prop :=
  ∀ n, typeHoleCount n P ≠ 0 → rowHoleCount n P = 0

end Effects
