/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

H5c's and H5c-rec's definitions (round 2 §3.2; restated at every depth
by statements round 3, records N1): the erasure of a recorded type
(`eraseM`), Candidate's substitution (`substRT`, `canonicalRT`,
`rowOfRT`), the record nodes `eraseM` keeps (`keptRecs`,
`keptRecTailsM`) with N1's hypotheses on them (`LabelsDisjointAt`,
`RecTailsUntyped`), `flexVarsM` (fix-check C) and `recTailsM`. Round
2's one-level `underRec` is now `underTy`'s record arm
(Effects.Model.Recorded).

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
type its label's application; a flexible variable `hole v` (F6); a
record its fields erased and sorted by label, its tails through
`mvarAsT` and sorted, as `recordedWith` (Generate/Elab/Recorded.purs:
34-35). -/
def eraseM (x : MTy) : RT :=
  match x with
  | .base b => .base b
  | .var v => .var (mvarAsT v)
  | .arrow p _ r => .arrow (eraseM p) (eraseM r)
  | .data t as rs =>
      if as.isEmpty && rs.isEmpty then .base (.data t)
      else .app (.data t) (eraseMs as)
  | .handler e as _ _ _ => .app (.handler e) (eraseMs as)
  | .record fs ts =>
      .record (sortFields (eraseMFields fs)) (isort tvarLe (ts.map mvarAsT))
termination_by structural x
/-- `eraseM` on a list. -/
def eraseMs (xs : List MTy) : List RT :=
  match xs with
  | [] => []
  | p :: ps => eraseM p :: eraseMs ps
termination_by structural xs
/-- `eraseM` on each field's type, labels kept. -/
def eraseMFields (fs : List (Nat × MTy)) : List (Nat × RT) :=
  match fs with
  | [] => []
  | f :: rest => eraseMField f :: eraseMFields rest
termination_by structural fs
/-- `eraseM` on one field's type. -/
def eraseMField (f : Nat × MTy) : Nat × RT :=
  match f with
  | (l, t) => (l, eraseM t)
termination_by structural f
end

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

/-- A recorded variable's flexible number, if it is one. -/
def MVarT.flexOf : MVarT → Option Nat
  | .rigid _ => none
  | .flex v => some v

mutual
/-- The record nodes `eraseM` keeps, each as (own fields, tails): a
record and the records in its fields, data and handler arguments, arrow
parameters and results; not records inside effect-row label arguments,
which `eraseM` drops and G0 never sees (records N1, revised, review 2).
Preorder, the node before its fields' nodes. -/
def keptRecs (x : MTy) : List (List (Nat × MTy) × List MVarT) :=
  match x with
  | .base _ => []
  | .var _ => []
  | .arrow p _ r => keptRecs p ++ keptRecs r
  | .data _ as _ => keptRecsMs as
  | .handler _ as _ _ _ => keptRecsMs as
  | .record fs ts => (fs, ts) :: keptRecsFields fs
termination_by structural x
/-- `keptRecs` over a list. -/
def keptRecsMs (xs : List MTy) : List (List (Nat × MTy) × List MVarT) :=
  match xs with
  | [] => []
  | p :: ps => keptRecs p ++ keptRecsMs ps
termination_by structural xs
/-- `keptRecs` over each field's type. -/
def keptRecsFields (fs : List (Nat × MTy)) :
    List (List (Nat × MTy) × List MVarT) :=
  match fs with
  | [] => []
  | f :: rest => keptRecsField f ++ keptRecsFields rest
termination_by structural fs
/-- `keptRecs` of one field's type. -/
def keptRecsField (f : Nat × MTy) : List (List (Nat × MTy) × List MVarT) :=
  match f with
  | (_, t) => keptRecs t
termination_by structural f
end

/-- The flexible record tails of the nodes `eraseM` keeps (records N1). -/
def keptRecTailsM (m : MTy) : List Nat :=
  (keptRecs m).flatMap fun n => n.2.filterMap MVarT.flexOf

/-- N1 (i): at every record node `eraseM` keeps, no label occurs twice
among the node's own fields and the fields of every `tailUnder` image
of its tails (round 2's `LabelsDisjoint`, fix-check A, lifted to every
depth; records N1). -/
def LabelsDisjointAt (P : Pkg) (m : MTy) : Prop :=
  ∀ n ∈ keptRecs m,
    (n.1.map (·.1) ++
      (n.2.filterMap (tailUnder P)).flatMap fun r => r.fields.map (·.1)).Nodup

/-- N1 (ii): no flexible record tail of a node `eraseM` keeps is a key
of the types map (the tail half of I3 (b) `wrongSort`, Malformed.purs:
97-108, at every depth; records N1). -/
def RecTailsUntyped (P : Pkg) (m : MTy) : Prop :=
  ∀ v ∈ keptRecTailsM m, (P.types.lookup v).isNone = true

mutual
/-- Every flexible variable of a recorded type, at every depth (label
arguments in rows and record fields included; fidelity note F9); record
tails are not type variables and are collected by `recTailsM`. -/
def flexVarsM (x : MTy) : List Nat :=
  match x with
  | .base _ => []
  | .var (.rigid _) => []
  | .var (.flex v) => [v]
  | .arrow p e r => flexVarsM p ++ flexVarsRow e ++ flexVarsM r
  | .data _ as rs => flexVarsMs as ++ flexVarsRows rs
  | .handler _ as _ inf cl =>
      flexVarsMs as ++ flexVarsRow inf ++ flexVarsOpt cl
  | .record fs _ => flexVarsFields fs
termination_by structural x
/-- `flexVarsM` over each field's type. -/
def flexVarsFields (fs : List (Nat × MTy)) : List Nat :=
  match fs with
  | [] => []
  | f :: rest => flexVarsField f ++ flexVarsFields rest
termination_by structural fs
/-- `flexVarsM` of one field's type. -/
def flexVarsField (f : Nat × MTy) : List Nat :=
  match f with
  | (_, t) => flexVarsM t
termination_by structural f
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

mutual
/-- Every flexible record-tail variable of a recorded type, at every
depth, label arguments in rows included, as `flexVarsM` (records §1.2;
H5-types' `pr.flex` hypothesis, review 1). -/
def recTailsM (x : MTy) : List Nat :=
  match x with
  | .base _ => []
  | .var _ => []
  | .arrow p e r => recTailsM p ++ recTailsRow e ++ recTailsM r
  | .data _ as rs => recTailsMs as ++ recTailsRows rs
  | .handler _ as _ inf cl => recTailsMs as ++ recTailsRow inf ++ recTailsOpt cl
  | .record fs ts => ts.filterMap MVarT.flexOf ++ recTailsFields fs
termination_by structural x
/-- `recTailsM` over a list. -/
def recTailsMs (xs : List MTy) : List Nat :=
  match xs with
  | [] => []
  | p :: ps => recTailsM p ++ recTailsMs ps
termination_by structural xs
/-- `recTailsM` over each field's type. -/
def recTailsFields (fs : List (Nat × MTy)) : List Nat :=
  match fs with
  | [] => []
  | f :: rest => recTailsField f ++ recTailsFields rest
termination_by structural fs
/-- `recTailsM` of one field's type. -/
def recTailsField (f : Nat × MTy) : List Nat :=
  match f with
  | (_, t) => recTailsM t
termination_by structural f
/-- `recTailsRow` over a list. -/
def recTailsRows (xs : List MRow) : List Nat :=
  match xs with
  | [] => []
  | x :: rest => recTailsRow x ++ recTailsRows rest
termination_by structural xs
/-- `recTailsRow` on an optional row. -/
def recTailsOpt (x : Option MRow) : List Nat :=
  match x with
  | none => []
  | some c => recTailsRow c
termination_by structural x
/-- The record tails in a row's labels' arguments. -/
def recTailsRow (x : MRow) : List Nat :=
  match x with
  | ⟨ls, _⟩ => recTailsLabs ls
termination_by structural x
/-- `recTailsLab` over a list. -/
def recTailsLabs (ls : List MLab) : List Nat :=
  match ls with
  | [] => []
  | a :: rest => recTailsLab a ++ recTailsLabs rest
termination_by structural ls
/-- A label's arguments' record tails. -/
def recTailsLab (a : MLab) : List Nat :=
  match a with
  | ⟨_, as, _⟩ => recTailsMs as
termination_by structural a
end

end Effects
