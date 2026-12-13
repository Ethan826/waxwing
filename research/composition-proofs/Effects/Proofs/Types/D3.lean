/-
Agent C's proofs for the effect-validator proof dossier (revision 3.3):
D3, E1 is symmetric and transitive on all types and reflexive on
WellKeyedTy. One strong induction on the left type's size. At each
constructor the laws pass to the parts: argument lists by `Pairwise2`,
rows by R1-per on `RA` (from the induction hypothesis on the left
row's argument types) and on `RM` (from `sameTerm`). Handler types need
no case split on ownership: E1 compares R by `RA` and the clause rows
(rule J) by `RM`, an equivalence on all keyed rows, so the three mixed
ownership transitivity cases are `rm_trans`. Records pass the laws to
their field types in sorted order (equal sorted labels and tails are
plain equalities).
-/
import Effects.Proofs.Types.Laws

namespace Effects.TypesC

open RowsB

/-- D3's laws at a base type. -/
theorem good_base (b : Base) : Good (.base b) := by
  refine ⟨fun q hq => ?_, fun q r hq hr => ?_, fun _ => ?_⟩
  · rw [(tyEq_base b q).mp hq]; exact (tyEq_base b _).mpr rfl
  · rw [(tyEq_base b q).mp hq] at hr; exact hr
  · exact (tyEq_base b _).mpr rfl

/-- D3's laws at a variable. -/
theorem good_var (v : TVar) : Good (.var v) := by
  refine ⟨fun q hq => ?_, fun q r hq hr => ?_, fun _ => ?_⟩
  · rw [(tyEq_var v q).mp hq]; exact (tyEq_var v _).mpr rfl
  · rw [(tyEq_var v q).mp hq] at hr; exact hr
  · exact (tyEq_var v _).mpr rfl

/-- D3's laws at an arrow, from its parameter, row and result. -/
theorem good_arrow {p r : Ty} {e : ERow} (hp : Good p) (he : GoodRow e)
    (hr : Good r) : Good (.arrow p e r) := by
  refine ⟨fun q hq => ?_, fun q s hq hs => ?_, fun hw => ?_⟩
  · obtain ⟨p', e', r', rfl⟩ := arrow_inv hq
    obtain ⟨h1, ⟨h2, h3⟩, h4⟩ := (tyEq_arrow ..).mp hq
    exact (tyEq_arrow ..).mpr
      ⟨hp.symm _ h1, ⟨ra_symm he h2, rm_symm h3⟩, hr.symm _ h4⟩
  · obtain ⟨p', e', r', rfl⟩ := arrow_inv hq
    obtain ⟨p'', e'', r'', rfl⟩ := arrow_inv hs
    obtain ⟨h1, ⟨h2, h3⟩, h4⟩ := (tyEq_arrow ..).mp hq
    obtain ⟨k1, ⟨k2, k3⟩, k4⟩ := (tyEq_arrow ..).mp hs
    exact (tyEq_arrow ..).mpr ⟨hp.trans _ _ h1 k1,
      ⟨ra_trans he h2 k2, rm_trans h3 k3⟩, hr.trans _ _ h4 k4⟩
  · simp only [WellKeyedTy, wkTy, Bool.and_eq_true] at hw
    exact (tyEq_arrow ..).mpr ⟨hp.refl hw.1.1,
      ⟨ra_refl he hw.1.2, rm_refl ((wkRow_iff e).mp hw.1.2).1⟩, hr.refl hw.2⟩

/-- The row pairs of a data type: arguments and marks. -/
def RR (x y : ERow) : Prop := RA x y ∧ RM x y

/-- D3's laws at a data type, from its arguments and rows. -/
theorem good_data {t : Nat} {as : List Ty} {rs : List ERow}
    (ha : ∀ p ∈ as, Good p) (hrs : ∀ x ∈ rs, GoodRow x) :
    Good (.data t as rs) := by
  refine ⟨fun q hq => ?_, fun q s hq hs => ?_, fun hw => ?_⟩
  · obtain ⟨t', as', rs', rfl⟩ := data_inv hq
    obtain ⟨h1, h2, h3⟩ := (tyEq_data ..).mp hq
    refine (tyEq_data ..).mpr ⟨h1.symm,
      p2_symm_of (fun p hp q => (ha p hp).symm q) h2, ?_⟩
    exact p2_symm_of (R := RR)
      (fun x hx y hxy => ⟨ra_symm (hrs x hx) hxy.1, rm_symm hxy.2⟩) h3
  · obtain ⟨t', as', rs', rfl⟩ := data_inv hq
    obtain ⟨t'', as'', rs'', rfl⟩ := data_inv hs
    obtain ⟨h1, h2, h3⟩ := (tyEq_data ..).mp hq
    obtain ⟨k1, k2, k3⟩ := (tyEq_data ..).mp hs
    refine (tyEq_data ..).mpr ⟨h1.trans k1,
      p2_trans_of (fun p hp q r => (ha p hp).trans q r) h2 k2, ?_⟩
    exact p2_trans_of (R := RR) (fun x hx y z hxy hyz =>
      ⟨ra_trans (hrs x hx) hxy.1 hyz.1, rm_trans hxy.2 hyz.2⟩) h3 k3
  · simp only [WellKeyedTy, wkTy, Bool.and_eq_true, wkTys_iff,
      wkRows_iff] at hw
    refine (tyEq_data ..).mpr ⟨rfl,
      p2_refl_of fun p hp => (ha p hp).refl (hw.1 p hp), ?_⟩
    exact p2_refl_of (R := RR) fun x hx =>
      ⟨ra_refl (hrs x hx) (hw.2 x hx),
        rm_refl ((wkRow_iff x).mp (hw.2 x hx)).1⟩

/-- A well-keyed R and C make the clause row (rule J) keyed. -/
theorem wk_clauseRow {inf : ERow} {cl : Option ERow}
    (hi : wkRow inf = true) (hc : wkOpt cl = true) :
    WellKeyed keyW (clauseRow inf cl) := by
  cases cl with
  | none => exact ((wkRow_iff inf).mp hi).1
  | some c =>
    simp only [wkOpt] at hc
    exact ((wkRow_iff c).mp hc).1

/-- D3's laws at a handler type, from its arguments and R; its clause
rows are compared by `RM` alone, an equivalence on keyed rows. -/
theorem good_handler {e : ERef} {as : List Ty} {mk : Term} {inf : ERow}
    {cl : Option ERow} (ha : ∀ p ∈ as, Good p) (hi : GoodRow inf) :
    Good (.handler e as mk inf cl) := by
  refine ⟨fun q hq => ?_, fun q s hq hs => ?_, fun hw => ?_⟩
  · obtain ⟨e', as', mk', inf', cl', rfl⟩ := handler_inv hq
    obtain ⟨h1, h2, h3, h4, h5⟩ := (tyEq_handler ..).mp hq
    exact (tyEq_handler ..).mpr ⟨h1.symm,
      p2_symm_of (fun p hp q => (ha p hp).symm q) h2, same_symm h3,
      ra_symm hi h4, rm_symm h5⟩
  · obtain ⟨e', as', mk', inf', cl', rfl⟩ := handler_inv hq
    obtain ⟨e'', as'', mk'', inf'', cl'', rfl⟩ := handler_inv hs
    obtain ⟨h1, h2, h3, h4, h5⟩ := (tyEq_handler ..).mp hq
    obtain ⟨k1, k2, k3, k4, k5⟩ := (tyEq_handler ..).mp hs
    exact (tyEq_handler ..).mpr ⟨h1.trans k1,
      p2_trans_of (fun p hp q r => (ha p hp).trans q r) h2 k2,
      same_trans h3 k3, ra_trans hi h4 k4, rm_trans h5 k5⟩
  · simp only [WellKeyedTy, wkTy, Bool.and_eq_true, wkTys_iff] at hw
    exact (tyEq_handler ..).mpr ⟨rfl,
      p2_refl_of fun p hp => (ha p hp).refl (hw.1.1.2 p hp), same_refl _,
      ra_refl hi hw.1.2, rm_refl (wk_clauseRow hw.1.2 hw.2)⟩

/-- A member of a record's sorted field types is some field's type. -/
theorem mem_sorted_snd {fs : List (Nat × Ty)} {p : Ty}
    (h : p ∈ (sortFields fs).map (·.2)) : ∃ f ∈ fs, f.2 = p := by
  obtain ⟨f, hf, rfl⟩ := List.mem_map.mp h
  exact ⟨f, (BuiltH.isort_perm _ fs).mem_iff.mp hf, rfl⟩

/-- `wkFields` is `WellKeyedTy` on every field's type. -/
theorem wkFields_iff : ∀ fs : List (Nat × Ty),
    wkFields fs = true ↔ ∀ f ∈ fs, WellKeyedTy f.2
  | [] => by simp [wkFields]
  | (l, t) :: fs => by simp [wkFields, wkField, wkFields_iff fs, WellKeyedTy]

/-- D3's laws at a record, from its field types. -/
theorem good_record {fs : List (Nat × Ty)} {ts : List TVar}
    (hf : ∀ f ∈ fs, Good f.2) : Good (.record fs ts) := by
  have hg : ∀ p ∈ (sortFields fs).map (·.2), Good p := fun p hp => by
    obtain ⟨f, hm, rfl⟩ := mem_sorted_snd hp
    exact hf f hm
  refine ⟨fun q hq => ?_, fun q s hq hs => ?_, fun hw => ?_⟩
  · obtain ⟨fs', ts', rfl⟩ := record_inv hq
    obtain ⟨h1, h2, h3⟩ := (tyEq_record ..).mp hq
    exact (tyEq_record ..).mpr ⟨h1.symm, h2.symm,
      p2_symm_of (fun p hp q => (hg p hp).symm q) h3⟩
  · obtain ⟨fs', ts', rfl⟩ := record_inv hq
    obtain ⟨fs'', ts'', rfl⟩ := record_inv hs
    obtain ⟨h1, h2, h3⟩ := (tyEq_record ..).mp hq
    obtain ⟨k1, k2, k3⟩ := (tyEq_record ..).mp hs
    exact (tyEq_record ..).mpr ⟨h1.trans k1, h2.trans k2,
      p2_trans_of (fun p hp q r => (hg p hp).trans q r) h3 k3⟩
  · simp only [WellKeyedTy, wkTy, wkFields_iff] at hw
    refine (tyEq_record ..).mpr ⟨rfl, rfl, p2_refl_of fun p hp => ?_⟩
    obtain ⟨f, hm, rfl⟩ := mem_sorted_snd hp
    exact (hg _ hp).refl (hw f hm)

/-- D3's laws at every type smaller than `n`, by induction on `n`: each
constructor's parts, and every argument of a label of its rows, are
smaller than it. -/
theorem good_lt : ∀ (n : Nat) (p : Ty), tsz p < n → Good p
  | 0, _, h => absurd h (Nat.not_lt_zero _)
  | n + 1, p, h => by
    have ih : ∀ q, tsz q < tsz p → Good q :=
      fun q hq => good_lt n q (by omega)
    have row : ∀ x, rsz x < tsz p → GoodRow x :=
      fun x hx a ha q hq => ih q (Nat.lt_of_le_of_lt (tsz_le_row ha hq) hx)
    cases p with
    | base b => exact good_base b
    | var v => exact good_var v
    | arrow p0 e r0 =>
      exact good_arrow (ih p0 (by simp only [tsz]; omega))
        (row e (by simp only [tsz]; omega)) (ih r0 (by simp only [tsz]; omega))
    | data t as rs =>
      refine good_data (fun q hq => ih q ?_) (fun x hx => row x ?_)
      · have := tsz_le hq; simp only [tsz]; omega
      · have := rsz_le hx; simp only [tsz]; omega
    | handler e as mk inf cl =>
      refine good_handler (fun q hq => ih q ?_) (row inf ?_)
      · have := tsz_le hq; simp only [tsz]; omega
      · simp only [tsz]; omega
    | record fs ts =>
      refine good_record fun f hf => ih f.2 ?_
      have := fsz_le hf; simp only [tsz]; omega

/-- D3's laws at every type. -/
theorem good (p : Ty) : Good p := good_lt (tsz p + 1) p (Nat.lt_succ_self _)

end Effects.TypesC

namespace Effects

/-- D3: E1 (`TyEq`) is symmetric and transitive on all types, and
reflexive on WellKeyedTy types. -/
theorem D3_holds : D3 :=
  ⟨fun p q => (TypesC.good p).symm q, fun p q r => (TypesC.good p).trans q r,
    fun p => (TypesC.good p).refl⟩

end Effects
