/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

H5's definitions (round 2 §3.2), first part: lowering's defaults on
erased types (`settleRT`) and the witness's bindings (`Binding`,
`bindingOf`, `readB`, `witnessSub`, `sortOf`). The erasure of recorded
types and Candidate's substitution are in Effects.Model.Erased. `build`
and lowering are not modeled; the statements stop at `RT` (X21).
-/
import Effects.Model.Recorded

namespace Effects

mutual
/-- ReadBack/Type.purs `settled` (lines 88-103), lowering's defaults: a
type hole is `Int`; a record keeps its fields, settled, and drops its
hole tails; structural otherwise. -/
def settleRT (x : RT) : RT :=
  match x with
  | .base b => .base b
  | .var (.hole _) => .base .int
  | .var v => .var v
  | .app h as => .app h (settleRTs as)
  | .arrow p r => .arrow (settleRT p) (settleRT r)
  | .record fs ts => .record (settleFields fs) (ts.filter notHole)
termination_by structural x
/-- `settleRT` on a list. -/
def settleRTs (xs : List RT) : List RT :=
  match xs with
  | [] => []
  | p :: ps => settleRT p :: settleRTs ps
termination_by structural xs
/-- `settleRT` on each field. -/
def settleFields (fs : List (Nat × RT)) : List (Nat × RT) :=
  match fs with
  | [] => []
  | f :: rest => settleField f :: settleFields rest
termination_by structural fs
/-- One field, settled. -/
def settleField (f : Nat × RT) : Nat × RT :=
  match f with
  | (l, t) => (l, settleRT t)
termination_by structural f
end

/-- A witness binding (Domain.Verdict.Witness): a fresh variable, or an
image. `Named` is uninhabited today and not modeled (X21). -/
inductive Binding where
  | free (n : Nat)
  | inline (t : RT)

/-- Witness.purs `binding`/`bareHole` (lines 179-194): a bare hole of
the variable's own sort (a type hole, or a record of one hole tail) is
`free`; anything else is inlined. -/
def bindingOf : VSort → RT → Binding
  | .type, .var (.hole n) => .free n
  | .row, .record [] [.hole n] => .free n
  | _, t => .inline t

/-- W §1.6: `free n` read back is hole `n` at the variable's sort. -/
def readB (s : VSort) : Binding → RT
  | .free n => match s with
    | .type => .var (.hole n)
    | .row => .record [] [.hole n]
  | .inline t => t

mutual
/-- The largest hole number plus one in an erased type (0 if none;
ReadBack/Type.purs `holesIn`). -/
def rtHole1 (x : RT) : Nat :=
  match x with
  | .base _ => 0
  | .var v => varHole1 v
  | .app _ as => rtHoles1 as
  | .arrow p r => max (rtHole1 p) (rtHole1 r)
  | .record fs ts =>
      max (fieldsHole1 fs) (ts.foldr (fun v a => max (varHole1 v) a) 0)
termination_by structural x
/-- `rtHole1` over a list. -/
def rtHoles1 (xs : List RT) : Nat :=
  match xs with
  | [] => 0
  | p :: ps => max (rtHole1 p) (rtHoles1 ps)
termination_by structural xs
/-- `rtHole1` over fields. -/
def fieldsHole1 (fs : List (Nat × RT)) : Nat :=
  match fs with
  | [] => 0
  | f :: rest => max (fieldHole1 f) (fieldsHole1 rest)
termination_by structural fs
/-- `rtHole1` of one field. -/
def fieldHole1 (f : Nat × RT) : Nat :=
  match f with
  | (_, t) => rtHole1 t
termination_by structural f
end

/-- A flexible variable's sort in the problem (the first binding; `type`
for a variable outside `pr.flex`, fidelity note F8). -/
def sortOf (pr : Problem) (v : Nat) : VSort := (pr.flex.lookup v).getD .type

/-- Witness.purs `bindingsOf` (lines 166-177) on the candidate `erase Q`
(Complete.purs:57-61 `witnessOf`): a domain variable with an image gets
`bindingOf` it; one without gets `free`, numbered past every hole of
the candidate's images in domain order; a variable outside the domain
has no binding. -/
def witnessSub (pr : Problem) (Q : Pkg) (v : Nat) : Option Binding :=
  match pr.flex.lookup v with
  | none => none
  | some s =>
      match eraseSub Q v with
      | some img => some (bindingOf s img)
      | none => some (.free (fresh + absent.idxOf v))
where
  /-- One past the largest hole of the candidate's images. -/
  fresh : Nat :=
    max (Q.types.foldr (fun b a => max (rtHole1 (eraseTy b.2)) a) 0)
      (Q.rows.foldr (fun b a => max (rtHole1 (eraseRec b.2)) a) 0)
  /-- The domain variables the candidate does not bind, in order. -/
  absent : List Nat :=
    (pr.flex.map (·.1)).filter fun u => (eraseSub Q u).isNone

end Effects
