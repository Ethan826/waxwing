/-
Proofs of the mark-term statements M1, M2, M3 and the refutation M1-R
(dossier §4.1, agent A). Statements in Effects/Statements/Marks.lean.
-/
import Effects.Statements.Marks

namespace Effects
namespace MarkProofs

/-- `subsetB xs ys` is true exactly when every mark of `xs` is in
`ys`. -/
theorem subsetB_iff (xs ys : List Rigid) :
    subsetB xs ys = true ↔ ∀ k ∈ xs, k ∈ ys := by
  simp [subsetB, List.all_eq_true]

/-- Set inclusion of two mark lists is the same as: every Bool
valuation that makes some mark of `xs` true makes some mark of `ys`
true. -/
theorem subsetB_iff_any (xs ys : List Rigid) :
    subsetB xs ys = true ↔
      ∀ v : Rigid → Bool, xs.any v = true → ys.any v = true := by
  rw [subsetB_iff]
  constructor
  · intro h v hx
    rw [List.any_eq_true] at hx ⊢
    obtain ⟨k, hk, hv⟩ := hx
    exact ⟨k, h k hk, hv⟩
  · intro h k hk
    have := h (fun x => decide (x = k)) (by
      rw [List.any_eq_true]; exact ⟨k, hk, by simp⟩)
    rw [List.any_eq_true] at this
    obtain ⟨x, hx, he⟩ := this
    simp at he
    exact he ▸ hx

/-- A false case of M1: `holds` answers false, and one valuation
makes the lower side true and the upper side false. -/
theorem m1_refute {x y : Term} (hh : holds x y = false)
    (v : Rigid → Bool) (hx : evalB v x = true)
    (hy : evalB v y = false) : holds x y = true ↔ ValidBool x y := by
  rw [hh]
  constructor
  · intro h
    cases h
  · intro h
    have := h v hx
    rw [hy] at this
    cases this

/-- M1: `holds` is validity over every Bool valuation. -/
theorem M1_holds : M1 := by
  intro x y
  cases x with
  | n => simp [holds, norm, evalB, ValidBool]
  | m =>
    cases y with
    | m => simp [holds, norm, evalB, ValidBool]
    | n => exact m1_refute rfl (fun _ => false) rfl (by simp [evalB])
    | j t =>
      cases t with
      | nil => exact m1_refute rfl (fun _ => false) rfl (by simp [evalB])
      | cons b t => exact m1_refute rfl (fun _ => false) rfl (by simp [evalB])
  | j s =>
    cases s with
    | nil => simp [holds, norm, evalB, ValidBool]
    | cons a s =>
      cases y with
      | n => exact m1_refute rfl (fun _ => true) (by simp [evalB]) rfl
      | m => simp [holds, norm, evalB, ValidBool]
      | j t =>
        cases t with
        | nil => exact m1_refute rfl (fun _ => true) (by simp [evalB]) rfl
        | cons b t =>
          simp only [holds, norm, evalB, ValidBool]
          exact subsetB_iff_any _ _

/-- `sameTerm` is `holds` in both directions. -/
theorem sameTerm_eq (x y : Term) :
    sameTerm x y = (holds x y && holds y x) := by
  cases x with
  | n =>
    cases y with
    | n => rfl
    | m => rfl
    | j t => cases t <;> rfl
  | m =>
    cases y with
    | n => rfl
    | m => rfl
    | j t => cases t <;> rfl
  | j s =>
    cases s with
    | nil =>
      cases y with
      | n => rfl
      | m => rfl
      | j t => cases t <;> rfl
    | cons a s =>
      cases y with
      | n => rfl
      | m => rfl
      | j t => cases t <;> rfl

/-- Two Bool values are equal when each implies the other. -/
theorem bool_eq_iff (a b : Bool) :
    a = b ↔ ((a = true → b = true) ∧ (b = true → a = true)) := by
  cases a <;> cases b <;> simp

/-- M3: `SameTerm` is equality at every Bool valuation. -/
theorem M3_holds : M3 := by
  intro x y
  unfold SameTerm
  rw [sameTerm_eq, Bool.and_eq_true, M1_holds, M1_holds]
  unfold ValidBool
  constructor
  · intro ⟨h1, h2⟩ v
    exact (bool_eq_iff _ _).2 ⟨h1 v, h2 v⟩
  · intro h
    exact ⟨fun v => ((bool_eq_iff _ _).1 (h v)).1,
      fun v => ((bool_eq_iff _ _).1 (h v)).2⟩

/-- The two-point lattice: Bool ordered by implication, `or` as join,
false at the bottom and true at the top. -/
def boolBJSL : BJSL Bool where
  le a b := a = true → b = true
  sup a b := a || b
  bot := false
  top := true
  le_refl _ h := h
  le_trans _ _ _ h1 h2 h := h2 (h1 h)
  le_antisymm a b h1 h2 := by
    cases a <;> cases b <;> simp_all
  le_sup_left a b h := by simp [h]
  le_sup_right a b h := by simp [h]
  sup_le a b c h1 h2 h := by
    cases a <;> cases b <;> simp_all
  bot_le _ h := by simp at h
  le_top _ _ := rfl

/-- In the two-point lattice, `evalL` is `evalB`. -/
theorem evalL_bool (v : Rigid → Bool) (x : Term) :
    evalL boolBJSL v x = evalB v x := by
  cases x with
  | n => rfl
  | m => rfl
  | j s =>
    simp only [evalL, evalB]
    induction s with
    | nil => rfl
    | cons a s ih =>
      simp only [List.foldr_cons, List.any_cons, ih]
      rfl

/-- In any bounded join-semilattice, a mark of a join lies below the
join's value. -/
theorem le_evalL_join {L : Type} (B : BJSL L) (v : Rigid → L)
    (t : List Rigid) (k : Rigid) (hk : k ∈ t) :
    B.le (v k) (t.foldr (fun k acc => B.sup (v k) acc) B.bot) := by
  induction t with
  | nil => cases hk
  | cons a t ih =>
    simp only [List.foldr_cons]
    rcases List.mem_cons.1 hk with h | h
    · subst h; exact B.le_sup_left _ _
    · exact B.le_trans _ _ _ (ih h) (B.le_sup_right _ _)

/-- A join lies below any value that lies above each of its marks. -/
theorem evalL_join_le {L : Type} (B : BJSL L) (v : Rigid → L)
    (s : List Rigid) (c : L) (h : ∀ k ∈ s, B.le (v k) c) :
    B.le (s.foldr (fun k acc => B.sup (v k) acc) B.bot) c := by
  induction s with
  | nil => exact B.bot_le c
  | cons a s ih =>
    simp only [List.foldr_cons]
    exact B.sup_le _ _ _ (h a (by simp))
      (ih fun k hk => h k (by simp [hk]))

/-- M2: `holds` is validity in every bounded join-semilattice (N as ⊥,
M as ⊤). -/
theorem M2_holds : M2 := by
  intro x y
  constructor
  · intro h L B v
    cases x with
    | n => exact B.bot_le _
    | m =>
      cases y with
      | m => exact B.le_refl _
      | n => simp [holds, norm] at h
      | j t => cases t <;> simp [holds, norm] at h
    | j s =>
      cases s with
      | nil => exact B.bot_le _
      | cons a s =>
        cases y with
        | m => exact B.le_top _
        | n => simp [holds, norm] at h
        | j t =>
          cases t with
          | nil => simp [holds, norm] at h
          | cons b t =>
            simp only [holds, norm] at h
            rw [subsetB_iff] at h
            exact evalL_join_le B v _ _ fun k hk =>
              le_evalL_join B v _ k (h k hk)
  · intro h
    rw [M1_holds]
    intro v
    have := h Bool boolBJSL v
    rw [evalL_bool, evalL_bool] at this
    exact this

/-- M1-R refuted: without `norm`, `j [] ⊑ n` is valid but `holdsRaw`
rejects it. -/
theorem M1_R_refuted_holds : M1_R_refuted := by
  intro h
  have := (h (.j []) .n).2 (fun v hv => by simp [evalB] at hv)
  simp [holdsRaw] at this

end MarkProofs
end Effects
