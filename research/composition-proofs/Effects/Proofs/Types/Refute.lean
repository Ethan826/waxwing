/-
Agent C's proofs for the effect-validator proof dossier (revision 3.3):
the refutations D3-R, D3-R2, R1-R, R5-R and R3-R's R_noMarks parts,
each by kernel `decide` on one counterexample (with D3's KeyPER where
the variant assumes one), R3-R whole, and R2's example (iv), whose
negative half is an invariant of Eqv derivations.
-/
import Effects.Proofs.Types.Instances

namespace Effects.TypesC

open RowsB

/-- The row of `starArg`, whose one label (`Fail(var 0)`) is keyless. -/
def starRow : ERow := ⟨[⟨.fail, [.var (.rigid 0)], .n⟩], .closed⟩

/-- No type is E1-equal to `starArg`, on either side: any partner is an
arrow (a record, like the other non-arrows, is related only to a
record), and its row check needs `starRow` keyed. -/
theorem starArg_unrelated (q : Ty) : ¬ TyEq starArg q ∧ ¬ TyEq q starArg := by
  have hw : ¬ WellKeyed keyW starRow := by decide
  refine ⟨fun h => ?_, fun h => ?_⟩
  · obtain ⟨p', e', r', rfl⟩ := arrow_inv h
    exact hw ((tyEq_arrow ..).mp h).2.1.1.1
  · cases q with
    | arrow p e r => exact hw ((tyEq_arrow ..).mp h).2.1.1.2.1
    | base b => cases (tyEq_base b _).mp h
    | var v => cases (tyEq_var v _).mp h
    | data t as rs => obtain ⟨_, _, _, h'⟩ := data_inv h; cases h'
    | handler e as mk inf cl =>
      obtain ⟨_, _, _, _, _, h'⟩ := handler_inv h; cases h'
    | record fs ts => obtain ⟨_, _, h'⟩ := record_inv h; cases h'

/-- A label whose only argument is `starArg` is R_noMarks-related to no
label, on either side. -/
theorem star_lab_unrelated {a : Lab} (ha : a.args = [starArg]) (c : Lab) :
    ¬ R_noMarks a c ∧ ¬ R_noMarks c a := by
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have hf := (p2_iff _ _).mp h.2
    rw [ha] at hf
    obtain ⟨b, -, hb⟩ := hf.mem_left starArg (by simp)
    exact (starArg_unrelated b).1 hb
  · have hf := (p2_iff _ _).mp h.2
    rw [ha] at hf
    obtain ⟨b, -, hb⟩ := hf.flip.mem_left starArg (by simp)
    exact (starArg_unrelated b).2 hb

variable {A K : Type}

/-- A row whose first two labels are both `B`. -/
def TwoFront (B : A → Prop) (x : Row A) : Prop :=
  ∃ a b rest, x.labels = a :: b :: rest ∧ B a ∧ B b

/-- If labels `B` holds of are related by `R` to nothing, on either
side, then Eqv keeps "the first two labels are `B`": eq-head cannot
apply under such a front label, and eq-swap only exchanges the two. -/
theorem eqv_twoFront [DecidableEq K] {key : A → Option K}
    {R : A → A → Prop} {B : A → Prop}
    (hb : ∀ a c, B a → ¬ R a c ∧ ¬ R c a) {x y : Row A}
    (h : Eqv key R x y) : TwoFront B x ↔ TwoFront B y := by
  induction h with
  | refl => exact Iff.rfl
  | trans _ _ ih1 ih2 => exact ih1.trans ih2
  | head hab _ _ =>
    constructor
    · rintro ⟨a0, b0, rest, hl, ha, -⟩
      simp only [List.cons.injEq] at hl
      exact absurd (hl.1 ▸ hab) (hb _ _ ha).1
    · rintro ⟨a0, b0, rest, hl, ha, -⟩
      simp only [List.cons.injEq] at hl
      exact absurd (hl.1 ▸ hab) (hb _ _ ha).2
  | swap _ =>
    constructor
    · rintro ⟨a0, b0, rest, hl, ha, hb'⟩
      simp only [List.cons.injEq] at hl
      obtain ⟨rfl, rfl, rfl⟩ := hl
      exact ⟨_, _, _, rfl, hb', ha⟩
    · rintro ⟨a0, b0, rest, hl, ha, hb'⟩
      simp only [List.cons.injEq] at hl
      obtain ⟨rfl, rfl, rfl⟩ := hl
      exact ⟨_, _, _, rfl, hb', ha⟩

end Effects.TypesC

namespace Effects

open RowsB TypesC

/-- D3-R, refuted: `arrow Unit ⟨Fail(var 0)⟩ Unit` is not E1-equal to
itself (its row has a keyless label). -/
theorem D3_R_refuted_holds : D3_R_refuted :=
  fun h => absurd (h starArg) (by decide)

/-- D3-R2, refuted: the owned-C handler `handler Log [] N ⟨⟩ (some
⟨a⋆⟩)` is E1-equal to itself (C is compared bare), yet not
WellKeyedTy. -/
theorem D3_R2_refuted_holds : D3_R2_refuted := by
  intro h
  have := (h (.handler logE [] .n ⟨[], .closed⟩ (some ⟨[aStar], .closed⟩))).mp
    (by decide)
  revert this
  decide

/-- R1-R, refuted for R_full and R_noMarks: both are KeyPER (D3), and
⟨a⋆⟩ is keyed and Eqv to itself, yet not RowEqual to itself. -/
theorem R1_R_refuted_holds : R1_R_refuted := by
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have := (h ⟨[aStar], .closed⟩ ⟨[aStar], .closed⟩ keyPER_full).mpr
      ⟨by decide, by decide, Eqv.refl _⟩
    revert this; decide
  · have := (h ⟨[aStar], .closed⟩ ⟨[aStar], .closed⟩ keyPER_noMarks).mpr
      ⟨by decide, by decide, Eqv.refl _⟩
    revert this; decide

/-- R5-R, refuted: ⟨Log^N⟩ and ⟨Log^M⟩ are Eqv under R_noMarks (KeyPER
by D3); into ⟨Log^M⟩ the edge holds for Log^M and fails for Log^N. -/
theorem R5_R_refuted_holds : R5_R_refuted := by
  intro h
  let s : ERow := ⟨[⟨logE, [], .n⟩], .closed⟩
  let s' : ERow := ⟨[⟨logE, [], .m⟩], .closed⟩
  have hr : ∀ x : ERow, (∀ a ∈ x.labels, WellKeyedLab a) →
      ReflOn R_noMarks x := fun _ => reflOn_noMarks
  have := (h s s' s' s' keyPER_noMarks (Eqv.head (by decide) (Eqv.refl _))
    (Eqv.refl _) (by decide) (by decide) (by decide) (by decide)
    (hr s (by decide)) (hr s' (by decide)) (hr s' (by decide))
    (hr s' (by decide))).mpr (by decide)
  revert this
  decide

/-- R3-R at call (R_noMarks, edgeW) and noEdge (R_noMarks, ⊤), refuted:
⟨Log(Int), Log(Text)⟩ ≤ its swap by the unconditional swap, but E2Row
refuses at the first pair's arguments. -/
theorem R3_R_noMarks_refuted_holds : R3_R_noMarks_refuted := by
  let s : ERow := ⟨[⟨logE, [.base .int], .n⟩, ⟨logE, [.base .text], .n⟩],
    .closed⟩
  let ρ : ERow := ⟨[⟨logE, [.base .text], .n⟩, ⟨logE, [.base .int], .n⟩],
    .closed⟩
  have hs : ReflOn R_noMarks s := reflOn_noMarks (by decide)
  have hρ : ReflOn R_noMarks ρ := reflOn_noMarks (by decide)
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have := (h s ρ keyPER_noMarks edgePre_edgeW hs hρ (by decide)
      (by decide)).mpr SubBU.swap
    revert this; decide
  · have := (h s ρ keyPER_noMarks edgePre_top hs hρ (by decide)
      (by decide)).mpr SubBU.swap
    revert this; decide

/-- R3-R, refuted per reading: B's R_key part and the R_noMarks parts. -/
theorem R3_R_refuted_holds : R3_R_refuted :=
  ⟨R3_R_key_refuted_holds, R3_R_noMarks_refuted_holds⟩

/-- R2's example (iv): ⟨State⟩ into ⟨a⋆, Ask(…), State⟩ is accepted at
the call reading with both rows keyed, but no Eqv derivation from
⟨State | ε⟩ reaches ρ: ρ's first two labels relate to nothing, and Eqv
keeps that property, which ⟨State | ε⟩ lacks. Needs no D3. -/
theorem R2_ex_iv_holds : R2_ex_iv := by
  dsimp only [R2_ex_iv]
  refine ⟨by decide, by decide, by decide, ?_⟩
  rintro ⟨ε, hε⟩
  let B : Lab → Prop := fun c => c.args = [starArg]
  have hb : ∀ a c, B a → ¬ R_noMarks a c ∧ ¬ R_noMarks c a :=
    fun a c ha => star_lab_unrelated ha c
  obtain ⟨a0, b0, rest, hl, ha, -⟩ := (eqv_twoFront hb hε).mpr
    ⟨_, _, _, rfl, rfl, rfl⟩
  simp only [List.cons_append, List.nil_append, List.cons.injEq] at hl
  rw [← hl.1] at ha
  cases ha

end Effects
