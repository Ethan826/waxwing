/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Packages for J1 and J5 (dossier §4.5): an effect package's type,
record-row and effect maps, `settle` and `erase`
(Features/Check/Strategy/Effects/Package.purs). Completion is in
Effects.Model.Completion. Amended 2026-11-30 (owner ruling on J5): the
record-row map is modeled, its rows' fields and tails, so record-row
holes exist. Records nested inside types are modeled since statements
round 3 (records §1.1; X6 lifted). Maps are
association lists read by first match.
-/
import Effects.Model.Holes

namespace Effects

/-- A record row in the package's `rows` map (`PRecordRow`,
Types.purs:40-41): fields by label (`Nat` for the code's `String`)
and tails, each a declared rigid or a hole. -/
structure RecRow where
  fields : List (Nat × HTy)
  tails : List TVar

/-- An erased type's application head (Domain.Recorded.Atom `Head`). -/
inductive RHead where
  | data (t : Nat)
  | handler (e : ERef)
  deriving DecidableEq, Repr

/-- An erased type, the substitution G0 judges (`RTExpr`); `record` is
a record row's image (fields sorted by label, tails sorted). -/
inductive RT where
  | base (b : Base)
  | var (v : TVar)
  | app (h : RHead) (as : List RT)
  | arrow (p r : RT)
  | record (fs : List (Nat × RT)) (tails : List TVar)

mutual
/-- Package.purs `eraseTy` (lines 67-81): effect rows and marks
dropped; nullary data is its base; a handler type is its label's
application; an arrow spine erases stage by stage; a record its fields
erased and sorted by label, its tails sorted (line 71). -/
def eraseTy {T : Type} (x : TyG T) : RT :=
  match x with
  | .base b => .base b
  | .var v => .var v
  | .arrow p _ r => .arrow (eraseTy p) (eraseTy r)
  | .data t as rs =>
      if as.isEmpty && rs.isEmpty then .base (.data t)
      else .app (.data t) (eraseTys as)
  | .handler e as _ _ _ => .app (.handler e) (eraseTys as)
  | .record fs ts => .record (sortFields (eraseFields fs)) (isort tvarLe ts)
termination_by structural x
/-- `eraseTy` on a list. -/
def eraseTys {T : Type} (xs : List (TyG T)) : List RT :=
  match xs with
  | [] => []
  | p :: ps => eraseTy p :: eraseTys ps
termination_by structural xs
/-- `eraseTy` on each field's type, labels kept. -/
def eraseFields {T : Type} (fs : List (Nat × TyG T)) : List (Nat × RT) :=
  match fs with
  | [] => []
  | f :: rest => eraseField f :: eraseFields rest
termination_by structural fs
/-- `eraseTy` on one field's type. -/
def eraseField {T : Type} (f : Nat × TyG T) : Nat × RT :=
  match f with
  | (l, t) => (l, eraseTy t)
termination_by structural f
end

/-- A record row as a type (`PRecord row`, Types.purs:36). -/
def RecRow.ty (r : RecRow) : HTy := .record r.fields r.tails

/-- A record row's image, `eraseTy <<< PRecord` (Package.purs:63, 71):
fields sorted by label, tails sorted. Records §1.1 redefines it through
`eraseTy`; `eraseRec_agrees` (Effects.Statements.Records) states that
it equals round 2's definition. -/
def eraseRec (r : RecRow) : RT := eraseTy r.ty

/-- An effect package (Types.purs:49-54). -/
structure Pkg where
  types : List (Nat × HTy)
  rows : List (Nat × RecRow)
  effects : List (Nat × HRow)
  marks : List (Nat × Term)

/-- An effect tail after settling: a hole closes the row
(Package.purs:136-141). -/
def settleTail : HTail → HTail
  | .hole _ => .closed
  | t => t

/-- A type variable after settling, in P_cu's types. -/
def settleHVar : TVar → HTy
  | .hole _ => .base .int
  | .rigid k => .var (.rigid k)

/-- A row rebuilt with its tail settled. -/
def settleRowTail (ls : List HLab) (t : HTail) : HRow := ⟨ls, settleTail t⟩

/-- Package.purs `settleTy` (lines 110-128): a record keeps its fields,
settled, and drops its hole tails (lines 116, 130-132). -/
def settleTy : HTy → HTy := mapTy settleHVar settleRowTail (·.filter notHole)

/-- Package.purs `settleRecord` (lines 130-134): fields settled, hole
tails dropped. -/
def settleRec (r : RecRow) : RecRow :=
  ⟨r.fields.map (fun f => (f.1, settleTy f.2)), r.tails.filter notHole⟩

/-- Package.purs `settle` (lines 101-106). -/
def settlePkg (P : Pkg) : Pkg :=
  { P with
    types := P.types.map fun b => (b.1, settleTy b.2)
    rows := P.rows.map fun b => (b.1, settleRec b.2)
    effects := P.effects.map fun b =>
      (b.1, mapRow settleHVar settleRowTail (·.filter notHole) b.2) }

/-- Package.purs `erase` (lines 59-63): the types and rows maps merged,
`Map.union` taking a type binding first. I3 keeps their keys apart by
sort (Package.purs:59-60; Malformed.purs:97-108). -/
def eraseSub (P : Pkg) (v : Nat) : Option RT :=
  match P.types.lookup v with
  | some t => some (eraseTy t)
  | none => (P.rows.lookup v).map eraseRec

end Effects
