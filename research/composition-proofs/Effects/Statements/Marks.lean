/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3,
statements approved by the owner 2026-11-30). Statements only, as
`def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

§4.1, V6 marks: M1-M6 and the refutations M1-R and M-R2 (agent A).
-/
import Effects.Model.MarkProblems

namespace Effects

/-- M1. `holds` is validity over every Bool valuation (raw terms). -/
def M1 : Prop := ∀ x y : Term, holds x y = true ↔ ValidBool x y

/-- M2. `holds` is validity in every bounded join-semilattice, N read as
⊥ and M as ⊤. -/
def M2 : Prop := ∀ x y : Term, holds x y = true ↔ ValidAll x y

/-- M3. `SameTerm` is equality at every Bool valuation. -/
def M3 : Prop :=
  ∀ x y : Term, SameTerm x y ↔ ∀ v : Rigid → Bool, evalB v x = evalB v y

/-- The variant M1-R refutes: `holds` without `norm` matches validity. -/
def M1_R : Prop := ∀ x y : Term, holdsRaw x y = true ↔ ValidBool x y

/-- M1-R, refuted (counterexample `j [] ⊑ n`). -/
def M1_R_refuted : Prop := ¬ M1_R

/-- M4. A P3 problem has a term solution iff every valuation of the
rigid marks has a two-point solution (X3: one rigid mark per
constant, built into `Const`). -/
def M4 : Prop :=
  ∀ P : MarkProblem,
    (∃ τ, TermSol P τ) ↔ ∀ v : Rigid → Bool, ∃ σ, TwoSol P v σ

/-- M5. A P3 problem has a term solution iff the oracle's path
criterion accepts it. -/
def M5 : Prop := ∀ P : MarkProblem, (∃ τ, TermSol P τ) ↔ PathOK P

/-- M6. Under the path criterion, the least terms solve the problem and
lie below every term solution, position by position. -/
def M6 : Prop :=
  ∀ P : MarkProblem, PathOK P →
    TermSol P (leastTerms P) ∧
    ∀ τ, TermSol P τ → ∀ i, holds (leastTerms P i) (τ i) = true

/-- The variant M-R2 refutes: whenever a term solution exists, one
using only N and M exists. -/
def M_R2 : Prop :=
  ∀ P : MarkProblem, (∃ τ, TermSol P τ) →
    ∃ τ, (∀ i, τ i = .n ∨ τ i = .m) ∧ TermSol P τ

/-- M-R2, refuted (counterexample `J{a} ⊑ x ⊑ J{a}`). -/
def M_R2_refuted : Prop := ¬ M_R2

end Effects
