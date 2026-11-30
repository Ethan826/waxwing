/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
what completion (Effects.Model.Completion) does to a package's maps.
`bindFrom` appends fresh bindings, the i-th absent variable getting hole
`k + i`; `forceAll` prepends copies of input effect images or rigid
rows, and touches nothing else.
-/
import Effects.Model.Completion
import Effects.Proofs.Defaults.Tails

namespace Effects
namespace DefaultsD

/-- The type bindings `bindFrom` appends, numbering from `k`. -/
def freshT : Nat → List (Nat × VSort) → List (Nat × HTy)
  | _, [] => []
  | k, (v, .type) :: rest => (v, .var (.hole k)) :: freshT (k + 1) rest
  | k, (_, .row) :: rest => freshT (k + 1) rest

/-- The record-row bindings `bindFrom` appends, numbering from `k`. -/
def freshR : Nat → List (Nat × VSort) → List (Nat × RecRow)
  | _, [] => []
  | k, (_, .type) :: rest => freshR (k + 1) rest
  | k, (v, .row) :: rest => (v, ⟨[], [.hole k]⟩) :: freshR (k + 1) rest

/-- `bindFrom` appends `freshT` to the types and `freshR` to the rows. -/
theorem bindFrom_eq (L : List (Nat × VSort)) :
    ∀ (P : Pkg) (k : Nat), bindFrom P k L =
      { P with types := P.types ++ freshT k L,
               rows := P.rows ++ freshR k L } := by
  induction L with
  | nil => intro P k; simp [bindFrom, freshT, freshR]
  | cons p rest ih =>
    intro P k
    obtain ⟨v, s⟩ := p
    cases s <;> simp [bindFrom, freshT, freshR, ih]

/-- A fresh type binding is the `i`-th variable of `L`, of type sort,
bound to hole `k + i`. -/
theorem mem_freshT {L : List (Nat × VSort)} :
    ∀ {k : Nat} {b : Nat × HTy}, b ∈ freshT k L →
      ∃ i, L[i]? = some (b.1, .type) ∧ b.2 = .var (.hole (k + i)) := by
  induction L with
  | nil => intro k b hb; simp [freshT] at hb
  | cons p rest ih =>
    intro k b hb
    obtain ⟨v, s⟩ := p
    cases s with
    | type =>
      simp only [freshT, List.mem_cons] at hb
      rcases hb with rfl | hb
      · exact ⟨0, by simp⟩
      · obtain ⟨i, h1, h2⟩ := ih hb
        exact ⟨i + 1, by simpa using h1, by rw [h2]; congr 2; omega⟩
    | row =>
      obtain ⟨i, h1, h2⟩ := ih (by simpa [freshT] using hb)
      exact ⟨i + 1, by simpa using h1, by rw [h2]; congr 2; omega⟩

/-- A fresh record-row binding is the `i`-th variable of `L`, of row
sort, bound to a record whose one tail is hole `k + i`. -/
theorem mem_freshR {L : List (Nat × VSort)} :
    ∀ {k : Nat} {b : Nat × RecRow}, b ∈ freshR k L →
      ∃ i, L[i]? = some (b.1, .row) ∧ b.2 = ⟨[], [.hole (k + i)]⟩ := by
  induction L with
  | nil => intro k b hb; simp [freshR] at hb
  | cons p rest ih =>
    intro k b hb
    obtain ⟨v, s⟩ := p
    cases s with
    | row =>
      simp only [freshR, List.mem_cons] at hb
      rcases hb with rfl | hb
      · exact ⟨0, by simp⟩
      · obtain ⟨i, h1, h2⟩ := ih hb
        exact ⟨i + 1, by simpa using h1, by rw [h2]; congr 3; omega⟩
    | type =>
      obtain ⟨i, h1, h2⟩ := ih (by simpa [freshR] using hb)
      exact ⟨i + 1, by simpa using h1, by rw [h2]; congr 3; omega⟩

/-- Completion's types and rows: the input's, then the fresh bindings
of the absent flexible variables. -/
theorem complete_maps (pr : Problem) (P : Pkg) :
    (complete pr P).types =
      P.types ++ freshT (nextHole P) (pr.flex.filter fun vs => !boundAt P vs)
    ∧ (complete pr P).rows =
      P.rows ++ freshR (nextHole P) (pr.flex.filter fun vs => !boundAt P vs)
    := by
  simp [complete, forceAll, freshHoles, bindFrom_eq]

/-- Each entry `forceAll` leaves in the effect map is an entry it was
given, a rigid row, or a copy of an input effect image. -/
theorem mem_forceAll (pr : Problem) (input : Pkg) :
    ∀ (fs : List (Nat × ESrc)) (effs : List (Nat × HRow)) b,
      b ∈ fs.foldl (forceAll.step input) effs →
      b ∈ effs ∨ (∃ k, b.2 = ⟨[], .rigid k⟩) ∨ ∃ e ∈ input.effects, e.2 = b.2
  | [], effs, b, hb => .inl hb
  | f :: fs, effs, b, hb => by
    rcases mem_forceAll pr input fs _ b hb with h | h | h
    · simp only [forceAll.step] at h
      split at h
      · next img himg =>
        rcases List.mem_cons.1 h with rfl | h
        · obtain ⟨n, src⟩ := f
          cases src with
          | rigid k =>
            simp [srcImage] at himg; exact .inr (.inl ⟨k, himg.symm⟩)
          | fresh m => exact .inr (.inr ⟨_, lookup_mem' himg, rfl⟩)
        · exact .inl h
      · exact .inl h
    · exact .inr (.inl h)
    · exact .inr (.inr h)

/-- Every entry of the completed effect map is an input entry, a rigid
row, or a copy of an input image. -/
theorem complete_effects (pr : Problem) (P : Pkg) (b : Nat × HRow)
    (hb : b ∈ (complete pr P).effects) :
    (∃ e ∈ P.effects, e.2 = b.2) ∨ ∃ k, b.2 = ⟨[], .rigid k⟩ := by
  simp only [complete, forceAll, freshHoles, bindFrom_eq] at hb
  rcases mem_forceAll pr P _ _ b hb with h | h | h
  · exact .inl ⟨b, h, rfl⟩
  · exact .inr h
  · exact .inl h

end DefaultsD
end Effects
