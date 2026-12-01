/-
A control for M5 and M6 (dossier §5, "M4-M6"), added in the
completed-dossier review (revision 4): a problem that passes the path
criterion through real reach (a rigid mark below a position, M above
it and M below a second position), beside agent A's `sandwich`.
-/
import Effects.Proofs.Marks

namespace Effects.Controls

open Effects

/-- J{0} ⊑ x₀ ⊑ M and M ⊑ x₁. -/
def reachProblem : MarkProblem :=
  ⟨[(.const (.r 0), .pos 0), (.pos 0, .const .m), (.const .m, .pos 1)], []⟩

/-- The term solution x₀ = J{0}, x₁ = M. -/
def reachSol (i : Nat) : Term := if i = 0 then .j [0] else .m

/-- §5, M4-M6 satisfiable control with reach: the problem has a term
solution, so by M5 it passes the path criterion, and M6 then gives
least terms that solve it and lie below the solution. -/
theorem M6_reach_inhabited :
    TermSol reachProblem reachSol ∧ PathOK reachProblem ∧
    TermSol reachProblem (leastTerms reachProblem) ∧
    ∀ i, holds (leastTerms reachProblem i) (reachSol i) = true :=
  have hs : TermSol reachProblem reachSol := ⟨by decide, by decide⟩
  have hp : PathOK reachProblem := (MarkProofs.M5_holds _).1 ⟨_, hs⟩
  ⟨hs, hp, (MarkProofs.M6_holds _ hp).1, (MarkProofs.M6_holds _ hp).2 _ hs⟩

end Effects.Controls
