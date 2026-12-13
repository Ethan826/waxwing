/-
Part of the owner's statements interface for the effect-validator proof
dossier, statements round 3 (records, approved 2026-12-12,
docs/plans/2026-12-12-effects-statements-records.md Part 2 (b)).
Statements only, as `def … : Prop`; proofs live elsewhere and are
written against these names. Nothing here may be edited by a proof
agent.

The fast checker's statements (X28: the fast checker is not the model).
IDX0 connects the reader-parametrized reading to the model's `oblsOf`;
IDX1 the trie to its list; IDX2 readers that agree; IDX3 completion on
tries to the model's `complete`; CC the one-time completion check; CH
the chunked checks to W3. Method: computational reflection (Boutin,
TACS 1997; in-repo precedent `checkAll_validFin`). All derived; none
proved yet (plan step 3).
-/
import Effects.Model.Index
import Effects.Statements.Written

namespace Effects

/-- IDX0 (derived, small; Part 2 (b), revised (review 6)). Reading
through the model's own lookups is the model's reading: no model
definition changes for a proof-engineering reason. -/
def IDX0 : Prop := ∀ (P : Pkg) (ms : List MObl), oblsOfR (listReader P) ms = oblsOf P ms

/-- IDX1 (derived, small; Part 2 (b)). A trie's list, looked up (first
match), is the trie's lookup, for any value type. -/
def IDX1 : Prop := ∀ (α : Type) (t : NT α) (k : Nat), (NT.toList t).lookup k = NT.find t k

/-- IDX2 (derived, immediate; Part 2 (b)). Readers that agree pointwise
on all four maps give the same reading. -/
def IDX2 : Prop :=
  ∀ (R R' : Reader) (ms : List MObl),
    (∀ k, R.types k = R'.types k) → (∀ k, R.rows k = R'.rows k) →
    (∀ k, R.effects k = R'.effects k) → (∀ k, R.marks k = R'.marks k) →
    oblsOfR R ms = oblsOfR R' ms

/-- IDX3 (derived, medium; Part 2 (b), revised (review 5)). Completion
on tries agrees with the model's completion of the element's package
on all four lookups. Nearest false variants, each separated by a
control: `forceAll` with insert-if-absent; a hole counter that does not
advance on a skipped duplicate; `forceAll` reading sources from the
index being built. -/
def IDX3 : Prop :=
  ∀ (pr : Problem) (I : Idx) (k : Nat),
    (completeI pr I).types.find k = (complete pr (toPkg I)).types.lookup k ∧
    (completeI pr I).rows.find k = (complete pr (toPkg I)).rows.lookup k ∧
    (completeI pr I).effects.find k = (complete pr (toPkg I)).effects.lookup k ∧
    (completeI pr I).marks.find k = (complete pr (toPkg I)).marks.lookup k

/-- CC (derived, small given IDX3; Part 2 (b), revised (review 4)): the
completion check's soundness. When the kernel decides that completion
on the element's index equals the emitted completed index `Icu`, the
trie reader of `Icu` reads every obligation as the model reads it on
`complete pr (toPkg I)`. -/
def CC : Prop :=
  ∀ (pr : Problem) (I Icu : Idx) (ms : List MObl), idxBEq (completeI pr I) Icu = true →
    oblsOfR (trieReader Icu) ms = oblsOf (complete pr (toPkg I)) ms

/-- CH (derived, small; Part 2 (b), revised (review 10); corrected after
the stage 2 faithfulness review). On the checked completed index, the
element's status from its chunks is exactly the model's: `none` when
some obligation has no reading (some chunk is `none`), else whether
the whole reading is Written; so the verdict does not depend on chunk
boundaries. (b) is the gate's use: a status other than `some false`
gives W3 for the element. Control `CH_mixed`: one unread chunk and one
chunk not Written give `none` on both sides. -/
def CH : Prop :=
  ∀ (pr : Problem) (I Icu : Idx) (cs : List (List MObl)),
    idxBEq (completeI pr I) Icu = true →
    elemStatus (trieReader Icu) cs =
        (oblsOf (complete pr (toPkg I)) cs.flatten).map (fun os => decide (Written os)) ∧
    (elemStatus (trieReader Icu) cs ≠ some false → W3 [(pr, cs.flatten, toPkg I)])

end Effects
