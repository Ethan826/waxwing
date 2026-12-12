/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

H5c's and H5c-rec's definitions (round 2 §3.2): the erasure of a
recorded type (`eraseM`), Candidate's substitution (`substRT`,
`canonicalRT`, `rowOfRT`), a recorded record read through a package
(`underRec`, `LabelsDisjoint`) and `flexVarsM` (fix-check C).

Encoding (fidelity note F6): `RT`'s variables are `TVar`s (rigid or
hole), and round 2 types `eraseM : MTy → RT`, so a recorded flexible
variable `flex v` erases to `.var (.hole v)`. A recorded type has no
hole, so in `eraseM`'s image a hole names a flexible variable, and
`substRT` reads it so.
-/
import Effects.Model.Recorded

namespace Effects

/-- A recorded variable as an `RT` variable (F6). -/
def mvarAsT : MVarT → TVar
  | .rigid k => .rigid k
  | .flex v => .hole v

mutual
/-- The erasure of a recorded marked type, as `eraseTy` (Package.purs:
67-81): rows and marks dropped; nullary data is its base; a handler
type its label's application; a flexible variable `hole v` (F6). -/
def eraseM (x : MTy) : RT :=
  match x with
  | .base b => .base b
  | .var v => .var (mvarAsT v)
  | .arrow p _ r => .arrow (eraseM p) (eraseM r)
  | .data t as rs =>
      if as.isEmpty && rs.isEmpty then .base (.data t)
      else .app (.data t) (eraseMs as)
  | .handler e as _ _ _ => .app (.handler e) (eraseMs as)
termination_by structural x
/-- `eraseM` on a list. -/
def eraseMs (xs : List MTy) : List RT :=
  match xs with
  | [] => []
  | p :: ps => eraseM p :: eraseMs ps
termination_by structural xs
end

/-- Sort fields by label, stably (`sortWith fst`). -/
def sortFields {α : Type} : List (Nat × α) → List (Nat × α) :=
  isort fun a b => decide (a.1 ≤ b.1)

mutual
/-- Candidate.purs `canonical` (lines 97-109): record fields by label
and tails sorted, at every depth. -/
def canonicalRT (x : RT) : RT :=
  match x with
  | .base b => .base b
  | .var v => .var v
  | .app h as => .app h (canonicalRTs as)
  | .arrow p r => .arrow (canonicalRT p) (canonicalRT r)
  | .record fs ts => .record (sortFields (canonFields fs)) (isort tvarLe ts)
termination_by structural x
/-- `canonicalRT` on a list. -/
def canonicalRTs (xs : List RT) : List RT :=
  match xs with
  | [] => []
  | p :: ps => canonicalRT p :: canonicalRTs ps
termination_by structural xs
/-- `canonicalRT` on each field. -/
def canonFields (fs : List (Nat × RT)) : List (Nat × RT) :=
  match fs with
  | [] => []
  | f :: rest => canonField f :: canonFields rest
termination_by structural fs
/-- One field, canonical. -/
def canonField (f : Nat × RT) : Nat × RT :=
  match f with
  | (l, t) => (l, canonicalRT t)
termination_by structural f
end

/-- Candidate.purs `rowOf` (lines 67-79): what a record tail adds. A
rigid stays; a flexible variable bound to a record adds its fields and
tails; one bound to a non-record stays; an unbound one is `none`
(fidelity note F7). -/
def rowOfRT (σ : Nat → Option RT) :
    TVar → Option (List (Nat × RT) × List TVar)
  | .rigid k => some ([], [.rigid k])
  | .hole v => (σ v).map fun
    | .record fs ts => (fs, ts)
    | _ => ([], [.hole v])

mutual
/-- Candidate.purs `under` (lines 48-80) on an erased recorded type: a
rigid stays; a flexible variable (`hole v`, F6) is its canonical image,
`none` when unbound (F7); a record is its fields, then each tail's
fields and tails, canonical. -/
def substRT (σ : Nat → Option RT) (x : RT) : Option RT :=
  match x with
  | .base b => some (.base b)
  | .var (.rigid k) => some (.var (.rigid k))
  | .var (.hole v) => (σ v).map canonicalRT
  | .app h as => (substRTs σ as).map (.app h)
  | .arrow p r => do pure (.arrow (← substRT σ p) (← substRT σ r))
  | .record fs ts => do
      let fs' ← substFields σ fs
      let added ← ts.mapM (rowOfRT σ)
      pure (canonicalRT (.record (fs' ++ added.flatMap (·.1))
        (added.flatMap (·.2))))
termination_by structural x
/-- `substRT` on a list. -/
def substRTs (σ : Nat → Option RT) (xs : List RT) : Option (List RT) :=
  match xs with
  | [] => some []
  | p :: ps => do pure ((← substRT σ p) :: (← substRTs σ ps))
termination_by structural xs
/-- `substRT` on each field. -/
def substFields (σ : Nat → Option RT) (fs : List (Nat × RT)) :
    Option (List (Nat × RT)) :=
  match fs with
  | [] => some []
  | f :: rest => do pure ((← substField σ f) :: (← substFields σ rest))
termination_by structural fs
/-- One field. -/
def substField (σ : Nat → Option RT) (f : Nat × RT) : Option (Nat × RT) :=
  match f with
  | (l, t) => (substRT σ t).map fun t' => (l, t')
termination_by structural f
end

/-- Package.purs `tailUnder` (lines 174-177): a rigid tail is a record of
itself; a flexible one its record-row image. -/
def tailUnder (P : Pkg) : MVarT → Option RecRow
  | .rigid k => some ⟨[], [.rigid k]⟩
  | .flex v => P.rows.lookup v

/-- Package.purs `under` on `MRecord fields tails` (lines 156-169): own
fields read, then each tail image's fields spliced in recorded order;
fields sorted stably by label, tails sorted. -/
def underRec (P : Pkg) (fields : List (Nat × MTy)) (tails : List MVarT) :
    Option RecRow := do
  let own ← fields.mapM fun f => (underTy P f.2).map fun t => (f.1, t)
  let spliced ← tails.mapM (tailUnder P)
  pure ⟨sortFields (own ++ spliced.flatMap (·.fields)),
    isort tvarLe (spliced.flatMap (·.tails))⟩

/-- No label occurs twice among the record's own fields and its tail
images' fields (fix-check A). -/
def LabelsDisjoint (P : Pkg) (fields : List (Nat × MTy)) (tails : List MVarT) :
    Prop :=
  (fields.map (·.1) ++
    (tails.filterMap (tailUnder P)).flatMap fun r => r.fields.map (·.1)).Nodup

mutual
/-- Every flexible variable of a recorded type, at every depth (label
arguments in rows included; fidelity note F9). -/
def flexVarsM (x : MTy) : List Nat :=
  match x with
  | .base _ => []
  | .var (.rigid _) => []
  | .var (.flex v) => [v]
  | .arrow p e r => flexVarsM p ++ flexVarsRow e ++ flexVarsM r
  | .data _ as rs => flexVarsMs as ++ flexVarsRows rs
  | .handler _ as _ inf cl =>
      flexVarsMs as ++ flexVarsRow inf ++ flexVarsOpt cl
termination_by structural x
/-- `flexVarsM` over a list. -/
def flexVarsMs (xs : List MTy) : List Nat :=
  match xs with
  | [] => []
  | p :: ps => flexVarsM p ++ flexVarsMs ps
termination_by structural xs
/-- `flexVarsRow` over a list. -/
def flexVarsRows (xs : List MRow) : List Nat :=
  match xs with
  | [] => []
  | x :: rest => flexVarsRow x ++ flexVarsRows rest
termination_by structural xs
/-- `flexVarsRow` on an optional row. -/
def flexVarsOpt (x : Option MRow) : List Nat :=
  match x with
  | none => []
  | some c => flexVarsRow c
termination_by structural x
/-- The flexible variables in a row's labels' arguments. -/
def flexVarsRow (x : MRow) : List Nat :=
  match x with
  | ⟨ls, _⟩ => flexVarsLabs ls
termination_by structural x
/-- `flexVarsLab` over a list. -/
def flexVarsLabs (ls : List MLab) : List Nat :=
  match ls with
  | [] => []
  | a :: rest => flexVarsLab a ++ flexVarsLabs rest
termination_by structural ls
/-- A label's arguments' flexible variables. -/
def flexVarsLab (a : MLab) : List Nat :=
  match a with
  | ⟨_, as, _⟩ => flexVarsMs as
termination_by structural a
end

end Effects
