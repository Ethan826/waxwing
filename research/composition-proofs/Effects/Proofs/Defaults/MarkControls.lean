/-
Agent D's non-vacuity controls for the marks statements (dossier §5,
owner ruling: the items agent A left). (1) The "least terms per
position" mutant (research/amin-mark-oracle/mutants.mjs `perPosition`:
reachability without equality classes) breaks M6. (2) PathOK⁻, PathOK
without its clash clause, accepts M5's clash graph, which PathOK
refuses and no term solves. (3) M1-M3 on concrete pairs that separate
each from its nearest variant; §5's 36-pair `decide` cannot run,
since `ValidBool` quantifies over functions.
-/
import Effects.Proofs.Marks

namespace Effects
namespace DefaultsD

open MarkProofs

open Classical in
/-- The mutant: as `leastTerms`, but M and the rigid marks reach a
position only along edges, its equality class ignored (a constant in
the class still fixes it). -/
noncomputable def leastPerPos (P : MarkProblem) (i : Nat) : Term :=
  if h : ∃ c, SameClass P (.pos i) (.const c) then
    constTerm (Classical.choose h)
  else if Reaches ⟨P.edges, []⟩ (.const .m) (.pos i) then
    .m
  else
    .j ((rigidsOf P).filter fun k =>
      Reaches ⟨P.edges, []⟩ (.const (.r k)) (.pos i))

/-- `M ⊑ x₀` and `x₀ = x₁`: the class {x₀, x₁} is reached by M. -/
def ppGraph : MarkProblem where
  edges := [(.const .m, .pos 0)]
  eqs := [(.pos 0, .pos 1)]

/-- In `ppGraph` a position's class holds only positions. -/
theorem pp_class {u w : Node} (h : SameClass ppGraph u w) :
    (u = .pos 0 ∨ u = .pos 1) ↔ (w = .pos 0 ∨ w = .pos 1) := by
  induction h with
  | base he => simp [ppGraph] at he; obtain ⟨rfl, rfl⟩ := he; simp
  | refl => exact .rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

/-- With no equalities, a class is a single node. -/
theorem class_none {E : List (Node × Node)} {u w : Node}
    (h : SameClass ⟨E, []⟩ u w) : u = w := by
  induction h with
  | base he => simp at he
  | refl => rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

/-- Along `ppGraph`'s edges alone, M reaches only itself and x₀. -/
theorem pp_reach {u w : Node} (h : Reaches ⟨ppGraph.edges, []⟩ u w)
    (hu : u = .const .m ∨ u = .pos 0) : w = .const .m ∨ w = .pos 0 := by
  induction h with
  | same hs => exact class_none hs ▸ hu
  | step hs he _ ih =>
    simp [ppGraph] at he; obtain ⟨rfl, rfl⟩ := he
    exact ih (.inr rfl)

/-- The mutant breaks M6 on `ppGraph`: the path criterion accepts, the
least terms solve it, and the mutant's terms (M at x₀, an empty join at
x₁) do not, since x₀ = x₁ needs equal terms. -/
theorem perPos_breaks_M6 :
    PathOK ppGraph ∧ TermSol ppGraph (leastTerms ppGraph) ∧
      ¬ TermSol ppGraph (leastPerPos ppGraph) := by
  have hP : PathOK ppGraph := (M5_holds _).1 ⟨fun _ => .m,
    fun e he => by simp [ppGraph] at he; subst he; rfl,
    fun e he => by simp [ppGraph] at he; subst he; rfl⟩
  refine ⟨hP, (M6_holds _ hP).1, fun ⟨_, he⟩ => ?_⟩
  have nc : ∀ i, i = 0 ∨ i = 1 →
      ¬ ∃ c, SameClass ppGraph (.pos i) (.const c) := by
    rintro i hi ⟨c, hc⟩
    have := (pp_class hc).1 (by rcases hi with rfl | rfl <;> simp)
    simp at this
  have r0 : Reaches ⟨ppGraph.edges, []⟩ (.const .m) (.pos 0) :=
    .step (.refl _) (by simp [ppGraph]) (.same (.refl _))
  have r1 : ¬ Reaches ⟨ppGraph.edges, []⟩ (.const .m) (.pos 1) :=
    fun h => by simpa using pp_reach h (.inl rfl)
  have := he (.pos 0, .pos 1) (by simp [ppGraph])
  simp only [nodeTerm, leastPerPos, nc 0 (.inl rfl), nc 1 (.inr rfl), r0,
    r1, dite_false, ite_true, ite_false] at this
  revert this; generalize List.filter _ _ = l
  cases l <;> simp [SameTerm, sameTerm, norm]

/-- PathOK without its clash clause (dossier §4.1, M5's variant). -/
def PathOKMinus (P : MarkProblem) : Prop :=
  ∀ a b : Const, a ≠ b → a ≠ .n → b ≠ .m →
    ¬ SameClass P (.const a) (.const b) →
    ¬ Reaches P (.const a) (.const b)

/-- M5's clash graph (x₀ = J{0}, x₀ = J{1}, no edges): PathOK⁻ accepts,
since with no edges reaching stays in a class; PathOK refuses by the
clash, and no term solution exists (agent A's `clashGraph_unsat`). -/
theorem clash_minus :
    PathOKMinus clashGraph ∧ ¬ PathOK clashGraph ∧
      ¬ ∃ τ, TermSol clashGraph τ := by
  refine ⟨fun a b _ _ _ hs hr => ?_, clashGraph_unsat.2⟩
  cases hr with
  | same h => exact hs h
  | step _ he _ => simp [clashGraph] at he

/-- M1 separated from its variants: `J{0,1} ⊑ J{0}` is refused by
`holds` and invalid (by M1), yet the one-ground-valuation mutant
(every rigid mark N) accepts it; `J{0} ⊑ J{0,1}` holds and is valid. -/
theorem m1_ctrl :
    holds (.j [0, 1]) (.j [0]) = false ∧ ¬ ValidBool (.j [0, 1]) (.j [0]) ∧
      (evalB (fun _ => false) (.j [0, 1]) = true →
        evalB (fun _ => false) (.j [0]) = true) ∧
      ValidBool (.j [0]) (.j [0, 1]) := by
  refine ⟨by decide, fun h => ?_, by decide,
    (M1_holds _ _).1 (by decide)⟩
  have := (M1_holds _ _).2 h
  revert this; decide

/-- A term's value with M read as an arbitrary element `top'` rather
than ⊤: M2's nearest variant. -/
def evalLM {L : Type} (B : BJSL L) (v : Rigid → L) (top' : L) : Term → L
  | .m => top'
  | x => evalL B v x

/-- M2 separated from its variant: `J{0} ⊑ M` holds and is valid in
every bounded join-semilattice (by M2), but fails in Bool when M is
read as false and mark 0 as true. -/
theorem m2_ctrl :
    holds (.j [0]) .m = true ∧ ValidAll (.j [0]) .m ∧
      ¬ boolBJSL.le (evalLM boolBJSL (fun _ => true) false (.j [0]))
        (evalLM boolBJSL (fun _ => true) false .m) := by
  refine ⟨by decide, (M2_holds _ _).1 (by decide), fun h => ?_⟩
  have := h rfl
  simp [evalLM] at this

/-- M3 separated from its variants: `J{0}` and `J{0,1}` are not
`SameTerm`, and (by M3) differ at some valuation; `J{0,1}` and
`J{1,0}`, different lists, are `SameTerm` (D-a's set reading), as are
`J{}` and N (normal forms), and agree everywhere. -/
theorem m3_ctrl :
    ¬ SameTerm (.j [0]) (.j [0, 1]) ∧
      (¬ ∀ v : Rigid → Bool, evalB v (.j [0]) = evalB v (.j [0, 1])) ∧
      (Term.j [0, 1] ≠ .j [1, 0] ∧ SameTerm (.j [0, 1]) (.j [1, 0])) ∧
      (∀ v : Rigid → Bool, evalB v (.j [0, 1]) = evalB v (.j [1, 0])) ∧
      (∀ v : Rigid → Bool, evalB v (.j []) = evalB v .n) := by
  refine ⟨by decide, fun h => ?_, by decide,
    (M3_holds _ _).1 (by decide), (M3_holds _ _).1 (by decide)⟩
  have := (M3_holds _ _).2 h
  revert this; decide

end DefaultsD
end Effects
