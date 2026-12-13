/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2 approved by the owner 2026-12-11,
docs/plans/2026-12-11-effects-statements-round2.md). Statements only,
as `def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

Round 2 Part 3, H5: judging at defaults judges what is built (soundness;
ruling (b): proved first; §3.2). They replace the withdrawn `H5`. Not
closed here: the generator link (differential H5f), `build` and
lowering (differential H5e, X21), J2 and J-sound. Statements round 3
(records, docs/plans/2026-12-12-effects-statements-records.md N1)
restates H5c, H5c-rec and H5-types at every depth of records.
-/
import Effects.Model.Built
import Effects.Model.Erased

namespace Effects

/-- H5a (derived, small; §3.2). The defaults the obligations judge are
lowering's, on packages: erasing the settled package is settling the
erasure at lowering's defaults. -/
def H5a : Prop :=
  ∀ (P : Pkg) (v : Nat), eraseSub (settlePkg P) v = (eraseSub P v).map settleRT

/-- H5b (derived, small; §3.2). The witness, read back, is the
completed package's erasure, for every flexible variable. Amended
2026-12-11/12, owner approval after the faithfulness review: the
hypothesis that `pr.flex` lists each variable once closes the
counterexample of a variable listed twice with two sorts
(`[(0, type), (0, row)]` on the empty package, fidelity2-Cx.lean). It
also settles fidelity note F8: with no duplicate, `witnessSub`'s first
binding and `Map.fromFoldable`'s last are the same. -/
def H5b : Prop :=
  ∀ (pr : Problem) (P : Pkg) (v : Nat) (s : VSort),
    (pr.flex.map (·.1)).Nodup → (v, s) ∈ pr.flex →
    FlexSortsApart pr P →
    (witnessSub pr (complete pr P) v).map (readB s) = eraseSub (complete pr P) v

/-- H5c (derived, medium; round 2 §3.2; restated at every depth by
statements round 3, records N1). Reading a recorded type through a
package and erasing it gives what Candidate's substitution gives, at
every depth, provided (i) at every record node `eraseM` keeps, no label
repeats across the node's own fields and its tails' images
(`LabelsDisjointAt`), and (ii) no record tail of such a node is bound in
the types map (`RecTailsUntyped`). Nearest false variant: the
hypotheses checked at the top only (records N1; control
`H5c_top_refuted`). -/
def H5c : Prop :=
  ∀ (P : Pkg) (m : MTy) (x : HTy), RecTailsUntyped P m →
    LabelsDisjointAt P m → underTy P m = some x →
    substRT (eraseSub P) (eraseM m) = some (eraseTy x)

/-- H5c-rec (derived; round 2 §3.2, fix 4, fix-check A; restated by
statements round 3, records N1): H5c's record case, as a lemma with
the same two hypotheses, at a record whose fields may hold records at
any depth. Package.purs `under` splices tail images in recorded order
then sorts fields stably; Candidate's `under` splices in sorted tail
order; they agree when no label repeats (round 2's `underRec` is now
`underTy`'s record arm). -/
def H5c_rec : Prop :=
  ∀ (P : Pkg) (fs : List (Nat × MTy)) (tails : List MVarT) (x : HTy),
    RecTailsUntyped P (.record fs tails) →
    LabelsDisjointAt P (.record fs tails) →
    underTy P (.record fs tails) = some x →
    substRT (eraseSub P) (eraseM (.record fs tails)) = some (eraseTy x)

/-- H5d (derived, small; §3.2). What is built does not depend on how
effect holes are filled. -/
def H5d : Prop :=
  ∀ (fill fill' : Nat → ERow) (x : HTy),
    eraseTy (fillTy fill x) = eraseTy (fillTy fill' x) ∧
    eraseTy (fillTy fill x) = eraseTy (settleTy x)

/-- H5-types (derived corollary of H5a-c, WEAKENED; fix 3, fix-check C;
round 2 §3.2; restated by statements round 3, records N1, revised
(review 1)). The erasure of the type the validator read is a function
of the witness (each binding read at lowering's defaults) and of the
erased recorded type. It does not say that `eraseM m` is the type
`build` gives that program point (the generator link, differential
H5f). Every flexible variable and every flexible record tail of `m`
must be in `pr.flex`, since H5b covers only those; rigid variables are
left as is by `substRT`. N1's two hypotheses are on the package
actually read, `settlePkg (complete pr P)`, since H5-types has no
`Nodup` on `pr.flex`. The draft's form (record tails not required in
`pr.flex`; hypotheses on `P`) is false: controls `H5_types_draft_tails`
and `H5_types_draft_input`. -/
def H5_types : Prop :=
  ∀ (pr : Problem) (P : Pkg) (m : MTy) (x : HTy), FlexSortsApart pr P →
    (∀ v ∈ flexVarsM m, v ∈ pr.flex.map (·.1)) →
    (∀ v ∈ recTailsM m, v ∈ pr.flex.map (·.1)) →
    RecTailsUntyped (settlePkg (complete pr P)) m →
    LabelsDisjointAt (settlePkg (complete pr P)) m →
    underTy (settlePkg (complete pr P)) m = some x →
    substRT (fun v => ((witnessSub pr (complete pr P) v).map
        (readB (sortOf pr v))).map settleRT) (eraseM m) =
      some (eraseTy x)

end Effects
