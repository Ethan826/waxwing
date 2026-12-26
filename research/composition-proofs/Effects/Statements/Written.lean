/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2 approved by the owner 2026-12-11,
docs/plans/2026-12-11-effects-statements-round2.md). Statements only,
as `def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

Round 2 Part 2, the target-position default (owner ruling 8, §2.3). No
unconditional theorem is true, so ruling 8 is met by an exact
characterization (W1, W1-nec, W-ign, W-sep) and a guarantee awaiting
proof (W3). `Written` is invented machinery (decision 5). These are
completeness statements; soundness is H5 (Effects.Statements.Built).
-/
import Effects.Model.Written
import Effects.Model.Judge

namespace Effects

/-- W1 (derived; the main theorem; §2.3). Plain words, with W1-nec:
once some filling passes, the default passes exactly when Written
holds. -/
def W1 : Prop :=
  ∀ (os : List Obl) (fill : Nat → ERow),
    Pass os fill → Written os → Pass os (fun _ => emptyRow)

/-- W1-nec (derived; §2.3). Written is necessary. -/
def W1_nec : Prop := ∀ os, Pass os (fun _ => emptyRow) → Written os

/-- W-ign (derived; §2.3). What Written does not read: no mark, and
nothing of HandlerLit, Defer, Entry or FailConcrete. Without it,
`Written := Pass ∅` would satisfy W1 and W1-nec trivially. Plain words,
with W-sep: the default can wrongly refuse only for a missing written
partner, a rigid tail facing a hole, or unequal written counts under an
equality. -/
def W_ign : Prop :=
  (∀ o, wrObl (unmark o) = wrObl o) ∧
  (∀ own cs, wrObl (.handlerLit own cs) = true) ∧
  (∀ d, wrObl (.defer d) = true) ∧
  (∀ r, wrObl (.entry r) = true) ∧
  (∀ t, wrObl (.failConcrete t) = true)

/-- W-sep (derived, by `decide`; §2.3). Written is strictly weaker than
passing at ⟨⟩. Witness: `[consume call ⟨Log^N⟩ ⟨Log^M⟩]`: the partner
is written; the edge `holds M N` fails. -/
def W_sep : Prop := ∃ os, Written os ∧ ¬ Pass os (fun _ => emptyRow)

/-- W1-R (refutation; H3 restated with ∃, on the entry-tail shape
`[consume call ⟨Console⟩ ⟨|0⟩, entry ⟨|0⟩]`; §2.1, §2.3). -/
def W1_R : Prop :=
  ¬ ∀ os, (∃ fill, Pass os fill) → Pass os (fun _ => emptyRow)

/-- W1-src (derived, a control; §2.3). If every hole is SourceOnly,
Written follows from passing, so W1 contains the all-holes-at-once case
of H2. -/
def W1_src : Prop :=
  ∀ (os : List Obl) (fill : Nat → ERow),
    (∀ h, SourceOnly h os) → Pass os fill → Written os

/-- W2 (derived; restated on P_in, fix 2; §2.3). Plain words: if a
package's obligations pass at an admissible filling, then writing that
filling into P_in and completing again gives obligations that pass at
the default, and the new package still binds no forced tail. It does
not show that the rest of I3 accepts the new package (X23). -/
def W2 : Prop :=
  ∀ (pr : ProblemR) (P : Pkg) (ms : List MObl) (os : List Obl)
    (fill : Nat → ERow),
    WellForced pr.toProblem P → Admissible pr fill → flagsOK ms = true →
    oblsOf (complete pr.toProblem P) ms = some os → Pass os fill →
    WellForced pr.toProblem (bindAll (asH ∘ fill) P) ∧
    ∃ os', oblsOf (complete pr.toProblem (bindAll (asH ∘ fill) P)) ms =
        some os' ∧ Pass os' (fun _ => emptyRow)

/-- W3 (experimentally checked, AWAITING PROOF; ruling (a); §2.3), over
the corpus gate's input `C`: one (problem, recorded obligations, P_in)
for every corpus declaration whose read-back returns a package,
whether or not `validate` accepts it. A package that is not Written
refutes W3 and fails the gate; one whose obligations do not all read
(`oblsOf = none`) is outside the claim and counted separately
(fix-check B). The gate is research/effects-w3/check.mjs. `C` stays a
parameter because the corpus data is generated and is not in the
repository. -/
def W3 (C : List (Problem × List MObl × Pkg)) : Prop :=
  ∀ c ∈ C, ∀ os, oblsOf (complete c.1 c.2.2) c.2.1 = some os → Written os

end Effects
