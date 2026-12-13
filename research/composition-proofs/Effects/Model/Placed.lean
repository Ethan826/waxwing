/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Record check 2 on the obligations (`placed`, round 2 §1.2): no forced
tail is referenced outside a place the placement rule allows
(Record.purs:149-150; RecordRefs.purs:95-100, 122-126, 134-136). Only
obligations and the forcing instances' results are read (X11, X16);
the check's second half (`unforced`: a `ResultClauses` variable outside
F) is not modeled, since roles are dropped (X10).
-/
import Effects.Model.Recorded

namespace Effects

mutual
/-- Syntactic equality of recorded types (`Eq MTy`), structural on the
left. -/
def mtyEq (x y : MTy) : Bool :=
  match x, y with
  | .base b, .base b' => decide (b = b')
  | .var v, .var v' => decide (v = v')
  | .arrow p e r, .arrow p' e' r' => mtyEq p p' && mrowEq e e' && mtyEq r r'
  | .data t as rs, .data t' as' rs' =>
      decide (t = t') && mtysEq as as' && mrowsEq rs rs'
  | .handler e as mk inf cl, .handler e' as' mk' inf' cl' =>
      decide (e = e') && mtysEq as as' && decide (mk = mk') &&
        mrowEq inf inf' && moptEq cl cl'
  | .record fs ts, .record fs' ts' => mfieldsEq fs fs' && decide (ts = ts')
  | _, _ => false
termination_by structural x
/-- Equal fields in order: equal labels and `mtyEq` types. -/
def mfieldsEq (fs gs : List (Nat × MTy)) : Bool :=
  match fs, gs with
  | [], [] => true
  | f :: rest, g :: rest' => mfieldEq f g && mfieldsEq rest rest'
  | _, _ => false
termination_by structural fs
/-- One field: equal label and `mtyEq` type. -/
def mfieldEq (f g : Nat × MTy) : Bool :=
  match f with
  | (l, t) => decide (l = g.1) && mtyEq t g.2
termination_by structural f
/-- `mtyEq` on lists. -/
def mtysEq (xs ys : List MTy) : Bool :=
  match xs, ys with
  | [], [] => true
  | p :: ps, q :: qs => mtyEq p q && mtysEq ps qs
  | _, _ => false
termination_by structural xs
/-- `mrowEq` on lists. -/
def mrowsEq (xs ys : List MRow) : Bool :=
  match xs, ys with
  | [], [] => true
  | x :: rest, y :: rest' => mrowEq x y && mrowsEq rest rest'
  | _, _ => false
termination_by structural xs
/-- `mrowEq` on optional rows. -/
def moptEq (x y : Option MRow) : Bool :=
  match x, y with
  | none, none => true
  | some c, some c' => mrowEq c c'
  | _, _ => false
termination_by structural x
/-- Syntactic equality of recorded rows. -/
def mrowEq (x y : MRow) : Bool :=
  match x with
  | ⟨ls, t⟩ => mlabsEq ls y.labels && decide (t = y.tail)
termination_by structural x
/-- `mlabEq` on lists. -/
def mlabsEq (ls ms : List MLab) : Bool :=
  match ls, ms with
  | [], [] => true
  | a :: rest, b :: rest' => mlabEq a b && mlabsEq rest rest'
  | _, _ => false
termination_by structural ls
/-- Equal effect, arguments and mark. -/
def mlabEq (a b : MLab) : Bool :=
  match a with
  | ⟨e, as, mk⟩ =>
      decide (e = b.ref) && mtysEq as b.args && decide (mk = b.mark)
termination_by structural a
end

/-- The forcing instances' results and their clause rows (RecordRefs.purs
`Copies`; RecordEntries.purs `copiesOf`, lines 79-88). -/
structure Copies where
  results : List MTy
  clauses : List MRow

/-- A recorded handler type's clause row, if it owns one. -/
def ownedC : MTy → Option MRow
  | .handler _ _ _ _ cl => cl
  | _ => none

/-- The copies of a problem. -/
def copiesOf (pr : ProblemR) : Copies :=
  ⟨pr.results, pr.results.filterMap ownedC⟩

/-- A result is a forcing instance's (Forced.purs `forcedAt`, lines
29-36): a handler type whose C is `⟨[], some (fresh f)⟩` and whose R
tail is `some src`, with `(f, src)` in `pr.forced`. -/
def resultForced (pr : Problem) : MTy → Bool
  | .handler _ _ _ inf (some ⟨[], some (.fresh f)⟩) =>
      match inf.tail with
      | some src => pr.forced.contains (f, src)
      | none => false
  | _ => false

/-- `ProblemR.results` are the forcing instances' results, tied to
`pr.forced` (RecordEntries.purs `copiesOf`: `results` are the instance
results of `forcedTails`). Amended 2026-12-11/12, owner approval after
the faithfulness review: without it B2b is false (a result whose R tail
is not its forced C tail's source; fidelity2-Cx.lean, `hT`). -/
def ResultsForced (pr : ProblemR) : Prop :=
  ∀ t ∈ pr.results, resultForced pr.toProblem t = true

instance (pr : ProblemR) : Decidable (ResultsForced pr) :=
  inferInstanceAs (Decidable (∀ t ∈ pr.results, _ = true))

mutual
/-- The effect variables a recorded type references outside a placed
position (RecordRefs.purs `tyRefs`, `refs.effects`): a handler type's
C tail is placed when the type is an exact copy of a forcing instance's
result (`elem ty copies.results`, line 95). -/
def effRefsTy (cp : Copies) (x : MTy) : List ESrc :=
  match x with
  | .base _ => []
  | .var _ => []
  | .arrow p e r => effRefsTy cp p ++ effRefsRow cp false e ++ effRefsTy cp r
  | .data _ as rs => effRefsTys cp as ++ effRefsRows cp rs
  | .handler _ as _ inf cl =>
      effRefsTys cp as ++ effRefsRow cp false inf ++
        effRefsOpt cp (cp.results.any (mtyEq x)) cl
  | .record fs _ => effRefsFields cp fs
termination_by structural x
/-- `effRefsTy` over each field's type. -/
def effRefsFields (cp : Copies) (fs : List (Nat × MTy)) : List ESrc :=
  match fs with
  | [] => []
  | f :: rest => effRefsField cp f ++ effRefsFields cp rest
termination_by structural fs
/-- `effRefsTy` of one field's type. -/
def effRefsField (cp : Copies) (f : Nat × MTy) : List ESrc :=
  match f with
  | (_, t) => effRefsTy cp t
termination_by structural f
/-- `effRefsTy` over a list. -/
def effRefsTys (cp : Copies) (xs : List MTy) : List ESrc :=
  match xs with
  | [] => []
  | p :: ps => effRefsTy cp p ++ effRefsTys cp ps
termination_by structural xs
/-- Unplaced rows over a list. -/
def effRefsRows (cp : Copies) (xs : List MRow) : List ESrc :=
  match xs with
  | [] => []
  | x :: rest => effRefsRow cp false x ++ effRefsRows cp rest
termination_by structural xs
/-- An optional C row, placed or not. -/
def effRefsOpt (cp : Copies) (placedTail : Bool) (x : Option MRow) :
    List ESrc :=
  match x with
  | none => []
  | some c => effRefsRow cp placedTail c
termination_by structural x
/-- A row's labels' references, then its tail unless the tail is placed
(`rowRefs`, `clauseRowRefs`, `placedRefs`, lines 122-136). -/
def effRefsRow (cp : Copies) (placedTail : Bool) (x : MRow) : List ESrc :=
  match x with
  | ⟨ls, t⟩ => effRefsLabs cp ls ++ (if placedTail then [] else t.toList)
termination_by structural x
/-- `effRefsLab` over a list. -/
def effRefsLabs (cp : Copies) (ls : List MLab) : List ESrc :=
  match ls with
  | [] => []
  | a :: rest => effRefsLab cp a ++ effRefsLabs cp rest
termination_by structural ls
/-- A label's arguments (`labelRefs`; marks reference no variable). -/
def effRefsLab (cp : Copies) (a : MLab) : List ESrc :=
  match a with
  | ⟨_, as, _⟩ => effRefsTys cp as
termination_by structural a
end

/-- RecordRefs.purs `obligationRefs` (lines 61-74), unplaced effect
variables only. An `AtInstalledC` source that is an exact copy of a
result's clause row has its tail placed (`sourceRefs`). -/
def effRefsObl (cp : Copies) : MObl → List ESrc
  | .equal x y => effRefsTy cp x ++ effRefsTy cp y
  | .consume site _ _ s ρ =>
      effRefsRow cp (site == .atInstalledC && cp.clauses.any (mrowEq s)) s ++
        effRefsRow cp false ρ
  | .handlerLit _ cs => cs
  | .install _ h ρ => effRefsTy cp h ++ effRefsRow cp false ρ
  | .defer d => [d]
  | .entry r => effRefsRow cp false r
  | .failConcrete t => effRefsTy cp t
  | .unsupported => []

/-- Record check 2 (Record.purs:149-150): no obligation references a
forced tail outside a placed position. -/
def placed (pr : ProblemR) (ms : List MObl) : Bool :=
  ms.all fun m => (effRefsObl (copiesOf pr) m).all fun e =>
    !(pr.forced.map fun p => ESrc.fresh p.1).contains e

end Effects
