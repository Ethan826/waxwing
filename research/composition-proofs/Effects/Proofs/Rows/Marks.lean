/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
the facts about `holds` and `sameTerm` that the row statements need
(reflexivity, transitivity, `sameTerm` giving `holds` both ways), hence
`EdgePre edgeW` and R5's instance `R5_full`, and R5. These overlap agent
A's marks statements in subject, not in name; they are proved here by
case analysis on normal forms and depend on no other agent.
-/
import Effects.Proofs.Rows.Edges

namespace Effects

namespace RowsB

/-- `subsetB` is list inclusion. -/
theorem subsetB_iff {xs ys : List Rigid} :
    subsetB xs ys = true ↔ ∀ x ∈ xs, x ∈ ys := by
  simp [subsetB, List.all_eq_true]

/-- `holds` is reflexive. -/
theorem holds_refl (x : Term) : holds x x = true := by
  unfold holds
  generalize norm x = a
  cases a <;> simp [subsetB_iff]

/-- `holds` is transitive: case analysis on the three normal forms, with
subset transitivity for three joins. -/
theorem holds_trans {x y z : Term} (h1 : holds x y = true)
    (h2 : holds y z = true) : holds x z = true := by
  unfold holds at *
  generalize norm x = a at *
  generalize norm y = b at *
  generalize norm z = c at *
  cases a <;> cases b <;> cases c <;> simp_all [subsetB_iff]

/-- Terms `sameTerm` relates are below each other. -/
theorem holds_of_same {x y : Term} (h : sameTerm x y = true) :
    holds x y = true ∧ holds y x = true := by
  unfold sameTerm at h
  unfold holds
  generalize norm x = a at *
  generalize norm y = b at *
  cases a <;> cases b <;> simp_all [subsetB_iff]

/-- The mark edge is a preorder. -/
theorem edgePre_edgeW : EdgePre edgeW :=
  ⟨fun a => holds_refl a.mark,
    fun _ _ _ h1 h2 => holds_trans h2 h1⟩

end RowsB

open RowsB

/-- R5's instance: edgeW respects R_full, since `holds` respects
`sameTerm` on both sides. -/
theorem R5_full_holds : R5_full := by
  intro a a' b b' ha hb
  have ha' := holds_of_same ha.2.2
  have hb' := holds_of_same hb.2.2
  exact ⟨fun h => holds_trans hb'.2 (holds_trans h ha'.1),
    fun h => holds_trans hb'.1 (holds_trans h ha'.2)⟩

/-- R5: the generic statement and its instance. -/
theorem R5_holds : R5 := ⟨R5_gen_holds, R5_full_holds⟩

end Effects
