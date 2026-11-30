/-
Agent C's proofs for the effect-validator proof dossier
(docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3): the
list-level bridge from the code's Boolean checks to the dossier's
relations. `tysEqB` at equal lengths is `Pairwise2 TyEq`; `labsC` pairs
each label with its closure, so the code's two-sided row check is the
one-sided RowEqual over `pairEqual`; RowEqual and E2Row read their pair
relation only on same-key pairs.
-/
import Effects.Proofs.Rows
import Effects.Proofs.Marks.Terms

namespace Effects.TypesC

open RowsB

/-- The empty list is shorter than a cons (stated without `simp`, whose
length arithmetic would bring in `Classical.choice`). -/
theorem len_ne {α β : Type} (b : β) (l : List β) :
    ([] : List α).length ≠ (b :: l).length := by
  simp only [List.length_nil, List.length_cons]
  omega

/-- `tysEqB` at equal lengths is `Pairwise2 TyEq`. -/
theorem tysEqB_iff : ∀ (xs ys : List Ty),
    (xs.length = ys.length ∧ tysEqB xs ys = true) ↔ Pairwise2 TyEq xs ys
  | [], [] => by simp [tysEqB, Pairwise2]
  | [], _ :: _ => ⟨fun h => absurd h.1 (len_ne _ _),
      fun h => absurd h.1 (len_ne _ _)⟩
  | _ :: _, [] => ⟨fun h => absurd h.1.symm (len_ne _ _),
      fun h => absurd h.1.symm (len_ne _ _)⟩
  | p :: ps, q :: qs => by
    have ih := tysEqB_iff ps qs
    rw [p2_iff] at ih ⊢
    simp only [List.length_cons, Nat.add_right_cancel_iff, tysEqB,
      Bool.and_eq_true]
    constructor
    · rintro ⟨hl, h1, h2⟩
      exact F2.cons h1 (ih.mp ⟨hl, h2⟩)
    · intro h
      cases h with
      | cons h1 h2 =>
        have := ih.mpr h2
        exact ⟨this.1, h1, this.2⟩

/-- `rowsEqB` at equal lengths is `Pairwise2` of the row check with
marks. -/
theorem rowsEqB_iff : ∀ (xs ys : List ERow),
    (xs.length = ys.length ∧ rowsEqB xs ys = true) ↔
      Pairwise2 (fun x y => rowEqB withMarks x y = true) xs ys
  | [], [] => by simp [rowsEqB, Pairwise2]
  | [], _ :: _ => ⟨fun h => absurd h.1 (len_ne _ _),
      fun h => absurd h.1 (len_ne _ _)⟩
  | _ :: _, [] => ⟨fun h => absurd h.1.symm (len_ne _ _),
      fun h => absurd h.1.symm (len_ne _ _)⟩
  | x :: xs, y :: ys => by
    have ih := rowsEqB_iff xs ys
    rw [p2_iff] at ih ⊢
    simp only [List.length_cons, Nat.add_right_cancel_iff, rowsEqB,
      Bool.and_eq_true]
    constructor
    · rintro ⟨hl, h1, h2⟩
      exact F2.cons h1 (ih.mp ⟨hl, h2⟩)
    · intro h
      cases h with
      | cons h1 h2 =>
        have := ih.mpr h2
        exact ⟨this.1, h1, this.2⟩

/-- `labsC` is the labels paired with their closures. -/
theorem labsC_eq (rd : Reading) :
    ∀ ls : List Lab, labsC rd ls = ls.map fun a => (a, labC rd a)
  | [] => by simp [labsC]
  | a :: ls => by simp [labsC, labsC_eq rd ls]

/-- A label's closure accepts exactly the `pairEqual` partners. -/
theorem labC_iff (rd : Reading) (a b : Lab) :
    labC rd a b = true ↔ pairEqual rd a b := by
  obtain ⟨e, as, mk⟩ := a
  obtain ⟨ar, mr⟩ := rd
  have h := tysEqB_iff as b.args
  cases ar <;> cases mr <;>
    simp [labC, pairEqual, ArgsEq, SameTerm, beq_iff_eq, h]

variable {A B C K T : Type} [DecidableEq K]

/-- `F2` against a mapped left list. -/
theorem f2_map_left {f : A → C} {RC : C → B → Prop} {R : A → B → Prop}
    (hr : ∀ a b, RC (f a) b ↔ R a b) :
    ∀ (l : List A) (m : List B), F2 RC (l.map f) m ↔ F2 R l m
  | [], m => by
    constructor <;> intro h <;> cases h <;> exact F2.nil
  | a :: l, m => by
    constructor
    · intro h
      cases h with
      | cons h1 h2 =>
        exact F2.cons ((hr _ _).mp h1) ((f2_map_left hr l _).mp h2)
    · intro h
      cases h with
      | cons h1 h2 =>
        exact F2.cons ((hr _ _).mpr h1) ((f2_map_left hr l _).mpr h2)

/-- The heterogeneous row check over a mapped left row is the check
over the original row, when the map keeps keys and the relation. -/
theorem rowEqualH_map (f : A → C) (keyC : C → Option K)
    (key : A → Option K) (keyB : B → Option K) (RC : C → B → Prop)
    (R : A → B → Prop) (hk : ∀ a, keyC (f a) = key a)
    (hr : ∀ a b, RC (f a) b ↔ R a b) (l : List A) (t : T)
    (y : RowG B T) :
    RowEqualH keyC keyB RC ⟨l.map f, t⟩ y ↔ RowEqualH key keyB R ⟨l, t⟩ y := by
  have hw : WellKeyed keyC (⟨l.map f, t⟩ : RowG C T) ↔
      WellKeyed key (⟨l, t⟩ : RowG A T) := by
    simp [WellKeyed, hk]
  have hks : keysOf keyC (l.map f) = keysOf key l := by
    simp [keysOf, List.filterMap_map, Function.comp_def, hk]
  have hg : ∀ k, group keyC (l.map f) k = (group key l k).map f := by
    intro k
    simp [group, List.filter_map, Function.comp_def, hk]
  unfold RowEqualH
  simp only [hks, hg, p2_iff, f2_map_left hr, hw]

/-- K3 (a)'s core: the code's row check `rowEqB` is RowEqual over the
code's key-free `pairEqual`. -/
theorem rowEqB_iff (rd : Reading) (x y : ERow) :
    rowEqB rd x y = true ↔ RowEqual keyW (pairEqual rd) x y := by
  obtain ⟨ls, t⟩ := x
  rw [rowEqB.eq_1, decide_eq_true_iff, labsC_eq]
  exact rowEqualH_map (fun a => (a, labC rd a)) (fun c => keyW c.1) keyW
    keyW (fun c b => c.2 b = true) (pairEqual rd) (fun _ => rfl)
    (fun a b => labC_iff rd a b) ls t y

/-- RowEqual reads its relation only on same-key pairs. -/
theorem rowEqual_congr {key : A → Option K} {R S : A → A → Prop}
    (h : ∀ a b, key a = key b → (R a b ↔ S a b)) {x y : Row A} :
    RowEqual key R x y ↔ RowEqual key S x y := by
  have hg : ∀ {R S : A → A → Prop},
      (∀ a b, key a = key b → (R a b ↔ S a b)) →
      RowEqual key R x y → RowEqual key S x y := by
    intro R S h hr
    obtain ⟨hx, hy, hg, ht⟩ := rowEqual_iff.mp hr
    refine rowEqual_iff.mpr ⟨hx, hy, fun ko => (hg ko).imp ?_, ht⟩
    intro a ha b hb hab
    exact (h a b ((mem_gO.mp ha).2.trans (mem_gO.mp hb).2.symm)).mp hab
  exact ⟨hg h, hg fun a b hk => (h a b hk).symm⟩

/-- A partner `partnersGo` gives has the label's key. -/
theorem pgo_key {key : A → Option K} (ρ : List A) :
    ∀ (s : List A) (seen : List K) (p : A × Option A),
      p ∈ partnersGo key ρ seen s → ∀ b ∈ p.2.toList, key p.1 = key b
  | [], _, _, h => by simp [partnersGo] at h
  | a :: s, seen, p, h => by
    cases hk : key a with
    | none =>
      simp only [partnersGo, hk, List.mem_cons] at h
      rcases h with rfl | h
      · simp
      · exact pgo_key ρ s seen p h
    | some k =>
      simp only [partnersGo, hk, List.mem_cons] at h
      rcases h with rfl | h
      · intro b hb
        simp only [Option.mem_toList] at hb
        rw [hk]
        exact ((mem_gO.mp (List.mem_of_getElem? hb)).2).symm
      · exact pgo_key ρ s (k :: seen) p h

/-- E2Row reads its pair relation only on same-key pairs. -/
theorem e2Row_congr {key : A → Option K} {R S E : A → A → Prop}
    (h : ∀ a b, key a = key b → (R a b ↔ S a b)) (u : Bool)
    (s ρ : Row A) : E2Row key R E u s ρ ↔ E2Row key S E u s ρ := by
  have hp : ∀ p ∈ partners key s ρ,
      (PartnerOK R E p ↔ PartnerOK S E p) := by
    intro p hp
    have hk := pgo_key ρ.labels s.labels [] p hp
    unfold PartnerOK
    constructor
    · rintro ⟨h1, h2⟩
      exact ⟨h1, fun b hb => ⟨(h _ _ (hk b hb)).mp (h2 b hb).1, (h2 b hb).2⟩⟩
    · rintro ⟨h1, h2⟩
      exact ⟨h1, fun b hb => ⟨(h _ _ (hk b hb)).mpr (h2 b hb).1, (h2 b hb).2⟩⟩
  unfold E2Row
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    exact ⟨h1, h2, fun p q => (hp p q).mp (h3 p q), h4⟩
  · rintro ⟨h1, h2, h3, h4⟩
    exact ⟨h1, h2, fun p q => (hp p q).mpr (h3 p q), h4⟩

end Effects.TypesC
