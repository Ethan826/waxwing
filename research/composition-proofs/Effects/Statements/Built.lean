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
lowering (differential H5e, X21), J2 and J-sound.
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

/-- H5c (derived, medium; §3.2). Erasure commutes with reading a
recorded type through a package (record-free recorded types: `MTy` has
no record constructor, X22). -/
def H5c : Prop :=
  ∀ (P : Pkg) (m : MTy) (x : HTy), underTy P m = some x →
    substRT (eraseSub P) (eraseM m) = some (eraseTy x)

/-- H5c-rec (derived, small to medium; fix 4, fix-check A; §3.2). A
recorded record read through the package, one level, on the rows-map
record model: the one place where splicing and sorting meet erasure.
Package.purs `under` splices tail images in recorded order then sorts
fields stably; Candidate's `under` splices in sorted tail order; they
agree only when no label occurs twice, hence `LabelsDisjoint`.
Amended 2026-12-11/12, owner approval after the faithfulness review:
sort separation, no flexible tail of the record is a key of `P.types`
(the tail half of I3 (b) `wrongSort`, Malformed.purs:97-108). `eraseSub`
reads a type binding first, `underRec` a record-row binding; this
closes the counterexample of a key bound in both maps (`P1` in
fidelity2-Cx.lean: key 0 bound to `Int` and to `{5: Int}`). -/
def H5c_rec : Prop :=
  ∀ (P : Pkg) (fields : List (Nat × MTy)) (tails : List MVarT) (r : RecRow),
    (∀ v, MVarT.flex v ∈ tails → (P.types.lookup v).isNone = true) →
    underRec P fields tails = some r → LabelsDisjoint P fields tails →
    substRT (eraseSub P)
        (.record (sortFields (fields.map fun f => (f.1, eraseM f.2)))
          (isort tvarLe (tails.map mvarAsT))) =
      some (eraseRec r)

/-- H5d (derived, small; §3.2). What is built does not depend on how
effect holes are filled. -/
def H5d : Prop :=
  ∀ (fill fill' : Nat → ERow) (x : HTy),
    eraseTy (fillTy fill x) = eraseTy (fillTy fill' x) ∧
    eraseTy (fillTy fill x) = eraseTy (settleTy x)

/-- H5-types (derived corollary of H5a-c, WEAKENED; fix 3, fix-check C;
§3.2). The erasure of the type the validator read is a function of the
witness (each binding read at lowering's defaults) and of the erased
recorded type. It does not say that `eraseM m` is the type `build`
gives that program point (the generator link, differential H5f). Every
flexible variable of `m` must be in `pr.flex`, since H5b covers only
those; rigid variables are left as is by `substRT`. -/
def H5_types : Prop :=
  ∀ (pr : Problem) (P : Pkg) (m : MTy) (x : HTy), FlexSortsApart pr P →
    (∀ v ∈ flexVarsM m, v ∈ pr.flex.map (·.1)) →
    underTy (settlePkg (complete pr P)) m = some x →
    substRT (fun v => ((witnessSub pr (complete pr P) v).map
        (readB (sortOf pr v))).map settleRT) (eraseM m) =
      some (eraseTy x)

end Effects
