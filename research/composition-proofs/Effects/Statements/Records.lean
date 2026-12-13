/-
Part of the owner's statements interface for the effect-validator proof
dossier, statements round 3 (records, approved 2026-12-12,
docs/plans/2026-12-12-effects-statements-records.md). Statements only,
as `def … : Prop`; proofs live elsewhere. Nothing here may be edited by
a proof agent.

The records round's lemma statements that are not restatements of an
earlier statement: the agreement of the redefined `eraseRec` with
round 2's (§1.1) and the head of a record (N2). The restated H5c,
H5c-rec and H5-types are in Effects.Statements.Built, B1a in
Effects.Statements.Bridges; the fast checker's statements in
Effects.Statements.Index.
-/
import Effects.Model.Erased

namespace Effects

/-- eraseRec_agrees (derived, small; §1.1). `eraseRec`, now `eraseTy`
of the record type (Package.purs:63), equals round 2's definition:
fields erased one by one and sorted by label, tails sorted. -/
def eraseRec_agrees : Prop :=
  ∀ r : RecRow, eraseRec r =
    .record (sortFields (r.fields.map fun f => (f.1, eraseTy f.2))) (isort tvarLe r.tails)

/-- N2 (derived lemma feeding K1; §1.4). A closed record's head is its
labels sorted, duplicates kept; a record with a tail has none
(Package.purs:241-242). Nearest false variant, heads by unsorted
labels, fails K1 on `{a, b}` TyEq `{b, a}` (control `N2_unsorted`,
Effects/Statements/Controls/Records.lean). -/
def N2 : Prop :=
  (∀ fs : List (Nat × Ty),
    typeHead (.record fs []) = some (.record (isort natLe (fs.map (·.1))))) ∧
  (∀ (fs : List (Nat × Ty)) (t : TVar) (ts : List TVar), typeHead (.record fs (t :: ts)) = none)

end Effects
