/-
Facts about mark problems used by M4-M6 (dossier §4.1, agent A): term
solutions are exactly the term assignments whose every Bool reading is
a two-point solution, two-point solutions respect classes and reaching,
and reaching is closed under edges and classes.
-/
import Effects.Proofs.Marks.Terms

namespace Effects
namespace MarkProofs

/-- A constant's two-point value is its term's value. -/
theorem nodeBool_const (v : Rigid → Bool) (σ : Nat → Bool) (c : Const) :
    nodeBool v σ (.const c) = evalB v (constTerm c) := by
  cases c <;> simp [nodeBool, constTerm, evalB]

/-- Reading a term assignment at a valuation commutes with taking a
node's term. -/
theorem nodeBool_eval (v : Rigid → Bool) (τ : Nat → Term) (u : Node) :
    nodeBool v (fun i => evalB v (τ i)) u = evalB v (nodeTerm τ u) := by
  cases u with
  | pos i => rfl
  | const c => exact nodeBool_const _ _ c

/-- `τ` is a term solution exactly when, at every valuation, reading
each position's term gives a two-point solution (from M1 and M3). -/
theorem termSol_iff (P : MarkProblem) (τ : Nat → Term) :
    TermSol P τ ↔ ∀ v, TwoSol P v (fun i => evalB v (τ i)) := by
  unfold TermSol TwoSol
  simp only [nodeBool_eval]
  constructor
  · intro ⟨he, hq⟩ v
    refine ⟨fun e he' => (M1_holds _ _).1 (he e he') v, fun e hq' => ?_⟩
    exact (M3_holds _ _).1 (hq e hq') v
  · intro h
    refine ⟨fun e he => (M1_holds _ _).2 fun v => (h v).1 e he,
      fun e hq => (M3_holds _ _).2 fun v => (h v).2 e hq⟩

/-- A two-point solution gives every node of a class the same value. -/
theorem twoSol_same {P : MarkProblem} {v : Rigid → Bool}
    {σ : Nat → Bool} (h : TwoSol P v σ) {u w : Node}
    (hs : SameClass P u w) : nodeBool v σ u = nodeBool v σ w := by
  induction hs with
  | base he => exact h.2 _ he
  | refl => rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

/-- Under a two-point solution, a true node makes every node it
reaches true. -/
theorem twoSol_reach {P : MarkProblem} {v : Rigid → Bool}
    {σ : Nat → Bool} (h : TwoSol P v σ) {u w : Node}
    (hr : Reaches P u w) :
    nodeBool v σ u = true → nodeBool v σ w = true := by
  induction hr with
  | same hs => intro hu; rw [← twoSol_same h hs]; exact hu
  | step hs he _ ih =>
    intro hu
    rw [twoSol_same h hs] at hu
    exact ih (h.1 _ he hu)

/-- Reaching extends by one edge at the end. -/
theorem reach_edge {P : MarkProblem} {x u w : Node}
    (hr : Reaches P x u) (he : (u, w) ∈ P.edges) : Reaches P x w := by
  induction hr with
  | same hs =>
    exact .step hs he (.same (.refl _))
  | step hs he' _ ih => exact .step hs he' (ih he)

/-- Reaching extends by a class at the end. -/
theorem reach_class {P : MarkProblem} {x u w : Node}
    (hr : Reaches P x u) (hs : SameClass P u w) : Reaches P x w := by
  induction hr with
  | same hs' => exact .same (.trans hs' hs)
  | step hs' he _ ih => exact .step hs' he (ih hs)

/-- A node is mentioned when it is an endpoint of an edge or an
equality. -/
def Mentioned (P : MarkProblem) (u : Node) : Prop :=
  ∃ e ∈ P.edges ++ P.eqs, e.1 = u ∨ e.2 = u

/-- A class relates a node only to itself unless both are mentioned. -/
theorem sameClass_mentioned {P : MarkProblem} {u w : Node}
    (hs : SameClass P u w) :
    u = w ∨ (Mentioned P u ∧ Mentioned P w) := by
  induction hs with
  | base he =>
    exact .inr ⟨⟨_, List.mem_append_right _ he, .inl rfl⟩,
      ⟨_, List.mem_append_right _ he, .inr rfl⟩⟩
  | refl => exact .inl rfl
  | symm _ ih =>
    rcases ih with h | ⟨h1, h2⟩
    · exact .inl h.symm
    · exact .inr ⟨h2, h1⟩
  | trans _ _ ih1 ih2 =>
    rcases ih1 with h1 | ⟨h1, _⟩
    · subst h1; exact ih2
    · rcases ih2 with h2 | ⟨_, h2⟩
      · subst h2; exact .inr ⟨h1, ‹_›⟩
      · exact .inr ⟨h1, h2⟩

/-- A node reaches only itself unless it is mentioned. -/
theorem reach_mentioned {P : MarkProblem} {u w : Node}
    (hr : Reaches P u w) : u = w ∨ Mentioned P u := by
  cases hr with
  | same hs =>
    rcases sameClass_mentioned hs with h | ⟨h, _⟩
    · exact .inl h
    · exact .inr h
  | step hs he _ =>
    rcases sameClass_mentioned hs with h | ⟨h, _⟩
    · subst h
      exact .inr ⟨_, List.mem_append_left _ he, .inl rfl⟩
    · exact .inr h

/-- A mentioned rigid constant's mark is among the problem's rigid
marks. -/
theorem rigid_mem {P : MarkProblem} {k : Rigid}
    (h : Mentioned P (.const (.r k))) : k ∈ rigidsOf P := by
  obtain ⟨e, he, h1 | h2⟩ := h
  · unfold rigidsOf
    rw [List.mem_flatMap]
    exact ⟨e, he, by simp [h1, rigidsOf.nodeRigids]⟩
  · unfold rigidsOf
    rw [List.mem_flatMap]
    exact ⟨e, he, by simp [h2, rigidsOf.nodeRigids]⟩

end MarkProofs
end Effects
