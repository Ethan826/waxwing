/-
Proofs of M4, M5, M6 and the refutation M-R2 (dossier §4.1, agent A).

The argument: at each valuation `v`, the least terms read as "some
constant other than N that is true under `v` reaches this node"
(`least_value`). That reading is a two-point solution under PathOK, so
the least terms solve the problem (M1, M3), and it is forced in every
two-point solution, so they are least. A PathOK violation gives a
valuation with no two-point solution.
-/
import Effects.Proofs.Marks.Graph

namespace Effects
namespace MarkProofs

/-- At valuation `v`, some constant other than N that is true under `v`
reaches node `u`. -/
def TrueReach (P : MarkProblem) (v : Rigid → Bool) (u : Node) : Prop :=
  ∃ a : Const, a ≠ .n ∧ evalB v (constTerm a) = true ∧
    Reaches P (.const a) u

/-- Under PathOK, a node in the class of constant `c` is reached by a
true constant exactly when `c` is true. -/
theorem class_value {P : MarkProblem} (hP : PathOK P)
    (v : Rigid → Bool) {u : Node} {c : Const}
    (h : SameClass P u (.const c)) :
    TrueReach P v u ↔ evalB v (constTerm c) = true := by
  constructor
  · intro ⟨a, ha, hv, hr⟩
    have hr' := reach_class hr h
    by_cases hac : a = c
    · exact hac ▸ hv
    by_cases hcm : c = .m
    · subst hcm; rfl
    by_cases hs : SameClass P (.const a) (.const c)
    · exact absurd ⟨a, c, hac, hs⟩ hP.1
    · exact absurd hr' (hP.2 a c hac ha hcm hs)
  · intro hv
    refine ⟨c, ?_, hv, .same (.symm h)⟩
    intro hc
    subst hc
    cases hv

/-- Under PathOK, a position's least term is true under `v` exactly
when a true constant other than N reaches the position. -/
theorem least_value {P : MarkProblem} (hP : PathOK P)
    (v : Rigid → Bool) (i : Nat) :
    evalB v (leastTerms P i) = true ↔ TrueReach P v (.pos i) := by
  unfold leastTerms
  split
  · next h => exact (class_value hP v (Classical.choose_spec h)).symm
  · next h =>
    split
    · next hm =>
      exact ⟨fun _ => ⟨.m, by decide, rfl, hm⟩, fun _ => rfl⟩
    · next hm =>
      simp only [evalB, List.any_eq_true, List.mem_filter,
        decide_eq_true_eq]
      constructor
      · intro ⟨k, ⟨_, hr⟩, hk⟩
        exact ⟨.r k, nofun, by simp [constTerm, evalB, hk], hr⟩
      · intro ⟨a, ha, hv, hr⟩
        cases a with
        | n => exact absurd rfl ha
        | m => exact absurd hr hm
        | r k =>
          refine ⟨k, ⟨?_, hr⟩, by simpa [constTerm, evalB] using hv⟩
          rcases reach_mentioned hr with he | he
          · cases he
          · exact rigid_mem he

/-- Under PathOK, every node's value in the least terms' reading at `v`
is whether a true constant other than N reaches it. -/
theorem node_value {P : MarkProblem} (hP : PathOK P)
    (v : Rigid → Bool) (u : Node) :
    nodeBool v (fun i => evalB v (leastTerms P i)) u = true ↔
      TrueReach P v u := by
  cases u with
  | pos i => exact least_value hP v i
  | const c =>
    rw [nodeBool_const]
    exact (class_value hP v (.refl _)).symm

/-- Under PathOK, the least terms are a term solution. -/
theorem least_sol {P : MarkProblem} (hP : PathOK P) :
    TermSol P (leastTerms P) := by
  rw [termSol_iff]
  intro v
  refine ⟨fun e he hu => ?_, fun e he => ?_⟩
  · rw [node_value hP] at hu ⊢
    obtain ⟨a, ha, hv, hr⟩ := hu
    exact ⟨a, ha, hv, reach_edge hr he⟩
  · rw [bool_eq_iff, node_value hP, node_value hP]
    have hs : SameClass P e.1 e.2 := .base he
    exact ⟨fun ⟨a, ha, hv, hr⟩ => ⟨a, ha, hv, reach_class hr hs⟩,
      fun ⟨a, ha, hv, hr⟩ => ⟨a, ha, hv, reach_class hr (.symm hs)⟩⟩

/-- Under PathOK, each least term lies below the matching term of every
term solution. -/
theorem least_le {P : MarkProblem} (hP : PathOK P) {τ : Nat → Term}
    (hτ : TermSol P τ) (i : Nat) :
    holds (leastTerms P i) (τ i) = true := by
  rw [M1_holds]
  intro v h
  obtain ⟨a, _, hv, hr⟩ := (least_value hP v i).1 h
  have h2 := (termSol_iff P τ).1 hτ v
  have := twoSol_reach h2 hr (by rw [nodeBool_const]; exact hv)
  exact this

/-- Two different constants differ at some valuation. -/
theorem const_sep {c c' : Const} (h : c ≠ c') :
    ∃ v : Rigid → Bool, evalB v (constTerm c) ≠ evalB v (constTerm c') := by
  cases c <;> cases c'
  all_goals first
    | exact absurd rfl h
    | (refine ⟨fun _ => false, ?_⟩; simp [constTerm, evalB]; done)
    | (refine ⟨fun _ => true, ?_⟩; simp [constTerm, evalB]; done)
    | skip
  next k k' =>
    refine ⟨fun x => decide (x = k), ?_⟩
    have : k' ≠ k := fun e => h (e ▸ rfl)
    simp [constTerm, evalB, this]

/-- A constant other than N and a constant other than M, if different,
are true and false respectively at some valuation. -/
theorem const_sep2 {a b : Const} (hab : a ≠ b) (ha : a ≠ .n)
    (hb : b ≠ .m) : ∃ v : Rigid → Bool,
      evalB v (constTerm a) = true ∧ evalB v (constTerm b) = false := by
  cases a <;> cases b
  all_goals first
    | exact absurd rfl ha
    | exact absurd rfl hb
    | (refine ⟨fun _ => false, ?_⟩; simp [constTerm, evalB]; done)
    | (refine ⟨fun _ => true, ?_⟩; simp [constTerm, evalB]; done)
    | skip
  next k k' =>
    refine ⟨fun x => decide (x = k), ?_⟩
    have : k ≠ k' := fun e => hab (e ▸ rfl)
    simp [constTerm, evalB, Ne.symm this]

/-- If every valuation has a two-point solution, PathOK holds. -/
theorem two_pathOK {P : MarkProblem}
    (h : ∀ v, ∃ σ, TwoSol P v σ) : PathOK P := by
  refine ⟨fun ⟨c, c', hne, hs⟩ => ?_, fun a b hab ha hb _ hr => ?_⟩
  · obtain ⟨v, hv⟩ := const_sep hne
    obtain ⟨σ, hσ⟩ := h v
    have := twoSol_same hσ hs
    rw [nodeBool_const, nodeBool_const] at this
    exact hv this
  · obtain ⟨v, hva, hvb⟩ := const_sep2 hab ha hb
    obtain ⟨σ, hσ⟩ := h v
    have := twoSol_reach hσ hr (by rw [nodeBool_const]; exact hva)
    rw [nodeBool_const, hvb] at this
    cases this

/-- M4: a term solution exists exactly when every valuation of the
rigid marks has a two-point solution. -/
theorem M4_holds : M4 := fun _ =>
  ⟨fun ⟨τ, h⟩ v => ⟨_, (termSol_iff _ τ).1 h v⟩,
    fun h => ⟨_, least_sol (two_pathOK h)⟩⟩

/-- M5: a term solution exists exactly when the path criterion
accepts. -/
theorem M5_holds : M5 := fun _ =>
  ⟨fun ⟨τ, h⟩ => two_pathOK fun v => ⟨_, (termSol_iff _ τ).1 h v⟩,
    fun hP => ⟨_, least_sol hP⟩⟩

/-- M6: under the path criterion the least terms solve the problem and
lie below every term solution, position by position. -/
theorem M6_holds : M6 := fun _ hP =>
  ⟨least_sol hP, fun _ hτ i => least_le hP hτ i⟩

/-- The problem `J{0} ⊑ x₀ ⊑ J{0}`: solvable only by `x₀ = J{0}`. -/
def sandwich : MarkProblem where
  edges := [(.const (.r 0), .pos 0), (.pos 0, .const (.r 0))]
  eqs := []

/-- M-R2 refuted: `J{0} ⊑ x₀ ⊑ J{0}` has a term solution but none using
only N and M. -/
theorem M_R2_refuted_holds : M_R2_refuted := by
  intro h
  have hsol : TermSol sandwich (fun _ => .j [0]) := by
    refine ⟨fun e he => ?_, fun e he => by cases he⟩
    simp only [sandwich, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> rfl
  obtain ⟨τ, hnm, he, _⟩ := h sandwich ⟨_, hsol⟩
  have h1 := he (.const (.r 0), .pos 0) (by simp [sandwich])
  have h2 := he (.pos 0, .const (.r 0)) (by simp [sandwich])
  rcases hnm 0 with h0 | h0 <;>
    simp [h0, nodeTerm, constTerm, holds, norm] at h1 h2

end MarkProofs
end Effects
