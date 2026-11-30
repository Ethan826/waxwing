/-
Non-vacuity controls for M4-M6 (dossier §5, agent A): a satisfiable
problem, an unsatisfiable one, M5's clash graph, and M6's close-to-M
example. M-R2's counterexample (`sandwich`) is in Least.lean.
-/
import Effects.Proofs.Marks.Least

namespace Effects
namespace MarkProofs

/-- Satisfiable control: `J{0} ⊑ x₀ ⊑ J{0}` passes the path criterion
(by M5, from its term solution `x₀ = J{0}`). -/
theorem sandwich_pathOK : PathOK sandwich := by
  refine (M5_holds sandwich).1 ⟨fun _ => .j [0], ?_⟩
  refine ⟨fun e he => ?_, fun e he => by cases he⟩
  simp only [sandwich, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> rfl

/-- The problem `M ⊑ x₀ ⊑ N`. -/
def mBelowN : MarkProblem where
  edges := [(.const .m, .pos 0), (.pos 0, .const .n)]
  eqs := []

/-- Unsatisfiable control: `M ⊑ x₀ ⊑ N` has no term solution, and so
(by M5) fails the path criterion. -/
theorem mBelowN_unsat :
    (¬ ∃ τ, TermSol mBelowN τ) ∧ ¬ PathOK mBelowN := by
  have h : ¬ ∃ τ, TermSol mBelowN τ := by
    intro ⟨τ, he, _⟩
    have h1 := (M1_holds _ _).1
      (he (.const .m, .pos 0) (by simp [mBelowN])) (fun _ => false) rfl
    have h2 := (M1_holds _ _).1
      (he (.pos 0, .const .n) (by simp [mBelowN])) (fun _ => false) h1
    cases h2
  exact ⟨h, fun hP => h ((M5_holds _).2 hP)⟩

/-- M5's clash graph: `x₀ = J{0}` and `x₀ = J{1}`, no edges. -/
def clashGraph : MarkProblem where
  edges := []
  eqs := [(.pos 0, .const (.r 0)), (.pos 0, .const (.r 1))]

/-- The clash graph fails the path criterion by `Clash` (the two marks
share a class) and has no term solution. -/
theorem clashGraph_unsat :
    Clash clashGraph ∧ ¬ PathOK clashGraph ∧
      ¬ ∃ τ, TermSol clashGraph τ := by
  have hc : Clash clashGraph :=
    ⟨.r 0, .r 1, by decide,
      .trans (v := .pos 0) (.symm (.base (by simp [clashGraph])))
        (.base (by simp [clashGraph]))⟩
  have hn : ¬ PathOK clashGraph := fun hP => hP.1 hc
  exact ⟨hc, hn, fun hs => hn ((M5_holds _).1 hs)⟩

/-- The problem `x₀ ⊑ N`. -/
def belowN : MarkProblem where
  edges := [(.pos 0, .const .n)]
  eqs := []

/-- M6's example: on `x₀ ⊑ N` the close-to-M answer `x₀ = M` fails,
while the least term passes and lies below N. -/
theorem belowN_least :
    ¬ TermSol belowN (fun _ => .m) ∧ TermSol belowN (leastTerms belowN) ∧
      holds (leastTerms belowN 0) .n = true := by
  have hn : TermSol belowN (fun _ => .n) :=
    ⟨fun e he => by simp [belowN] at he; subst he; rfl,
      fun e he => by cases he⟩
  have hP := (M5_holds belowN).1 ⟨_, hn⟩
  refine ⟨fun ⟨he, _⟩ => ?_, (M6_holds _ hP).1,
    (M6_holds _ hP).2 _ hn 0⟩
  have := he (.pos 0, .const .n) (by simp [belowN])
  cases this

end MarkProofs
end Effects
