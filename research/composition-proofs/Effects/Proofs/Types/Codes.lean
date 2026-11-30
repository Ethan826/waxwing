/-
Agent C's proofs for the effect-validator proof dossier (revision 3.3):
K1, K2, K3 (the code's checks against the dossier's relations), and
D1, D2, D4 (Definition 4.1's readings), none of which needs D3.
-/
import Effects.Proofs.Types.Shape

namespace Effects

open RowsB TypesC

/-- K1: E1-equal types have the same head (bases and data by name, the
rest headless); so labels with the same effect and E1-equal arguments
have the same key (for `Fail`, the first payloads' heads agree). -/
theorem K1_holds : K1 := by
  have hd : ∀ p q : Ty, TyEq p q → typeHead p = typeHead q := by
    intro p q h
    cases p with
    | base b => rw [(tyEq_base b q).mp h]
    | var v => rw [(tyEq_var v q).mp h]
    | arrow p e r =>
      obtain ⟨_, _, _, rfl⟩ := arrow_inv h
      rfl
    | data t as rs =>
      obtain ⟨t', as', rs', rfl⟩ := data_inv h
      rw [(tyEq_data t t' as as' rs rs').mp h |>.1]
      rfl
    | handler e as mk inf cl =>
      obtain ⟨_, _, _, _, _, rfl⟩ := handler_inv h
      rfl
  refine ⟨hd, ?_⟩
  intro a b hr ha
  obtain ⟨ra, as, ma⟩ := a
  obtain ⟨rb, bs, mb⟩ := b
  simp only at hr
  subst hr
  have hf := (p2_iff as bs).mp ha
  unfold keyW
  cases ra with
  | fail =>
    cases hf with
    | nil => rfl
    | cons h _ => simp [hd _ _ h]
  | eff _ => rfl
  | console => rfl

/-- K2: inside the code's grouping and rank pairing every compared pair
has one key, so the key conjunct is redundant: RowEqual over each
named reading is RowEqual over the code's `pairEqual`, and E2Row over
`consumeR` is E2Row over the code's `consumePair`. -/
theorem K2_holds : K2 := by
  refine ⟨fun rd x y => rowEqual_congr fun a b hk => ?_,
    fun rd s ρ => e2Row_congr (fun a b hk => ?_) _ _ _⟩
  · cases rd <;> simp [R_eq, R_full, R_noMarks, R_bareEq, pairEqual,
      codeReading, withMarks, marksIgnored, bare, hk]
  · obtain ⟨ar, _, _⟩ := rd
    cases ar <;> simp [consumeR, consumePair, R_noMarks, R_key, hk]

/-- K3: (a) the code's row check is RowEqual over `pairEqual`; (b) on
handler types E1 is Definition 4.1 (both are head, arguments, mark,
arguments-only R and marks-only clause rows). -/
theorem K3_holds : K3 := by
  refine ⟨rowEqB_iff, ?_⟩
  intro h h' hh
  cases h with
  | handler e as mk inf cl =>
    cases h' with
    | handler e' as' mk' inf' cl' =>
      exact (tyEq_handler ..).trans (def41_handler ..).symm
    | _ => simp [TyEq, tyEqB, Def41, def41B]
  | _ => simp [isHandler] at hh

/-- D1: RowEqW full is RowEqW noMarks and RowEqW bareEq (R1-conj, since
R_full is R_noMarks ⊓ R_bareEq on same-key pairs). -/
theorem D1_holds : D1 := by
  intro x y
  rw [rowEqW_full, rowEqW_noMarks, rowEqW_bareEq]

/-- D2: Definition 4.1 is head, arguments, mark, R with marks ignored
and the clause rows bare, with no case split on ownership. -/
theorem D2_holds : D2 := by
  intro e e' as as' mk mk' inf inf' cl cl'
  rw [def41_handler, rowEqW_noMarks, rowEqW_bareEq]

/-- D4 (U7): Definition 4.1 with rule J is FX008's design equality:
both are the same five conjuncts on handler types, and both refuse
anything else. -/
theorem D4_holds : D4 := by
  intro h h'
  cases h with
  | handler e as mk inf cl =>
    cases h' with
    | handler e' as' mk' inf' cl' =>
      exact (def41_handler ..).trans (design_handler ..).symm
    | _ => simp [Def41, def41B, DesignEq, designB]
  | _ => simp [Def41, def41B, DesignEq, designB]

end Effects
