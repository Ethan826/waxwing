/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
every hole a package uses, as a type hole or a record-row hole, lies
below `nextHole` (Complete.purs `nextHole`), so completion's fresh
holes are new.
-/
import Effects.Proofs.Defaults.Complete

namespace Effects
namespace DefaultsD

/-- A sum over a list is nonzero exactly when some term is. -/
theorem sum_ne {α : Type} (g : α → Nat) (l : List α) :
    l.foldr (fun b acc => g b + acc) 0 ≠ 0 ↔ ∃ b ∈ l, g b ≠ 0 := by
  induction l with
  | nil => simp
  | cons a rest ih =>
    simp only [List.foldr_cons, List.mem_cons, exists_eq_or_imp, ← ih]
    constructor
    · intro h
      exact if h0 : g a = 0 then .inr (by omega) else .inl h0
    · rintro (h | h) <;> omega

/-- Each term lies below a list's maximum. -/
theorem le_max_of_mem {α : Type} (g : α → Nat) {l : List α} {b : α}
    (hb : b ∈ l) : g b ≤ l.foldr (fun b acc => max (g b) acc) 0 := by
  induction l with
  | nil => simp at hb
  | cons a rest ih =>
    rcases List.mem_cons.1 hb with rfl | hb
    · simp only [List.foldr_cons]; omega
    · have := ih hb; simp only [List.foldr_cons]; omega

section Bound

variable (n : Nat)

mutual
/-- A type using type hole `n` has its largest hole plus one at least
`n + 1`. -/
theorem bTy (x : HTy)
    (h : foldTy (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) x ≠ 0) :
    n + 1 ≤ foldTy max tailHole1 varHole1 (fun _ _ => 0) x :=
  match x with
  | .base _ => by simp [foldTy] at h
  | .var v => by
    simp only [foldTy, tvHit] at h ⊢
    split at h
    · next e => subst e; simp [varHole1]
    · simp at h
  | .arrow p e r => by
    simp only [foldTy] at h ⊢
    by_cases h1 : foldTy (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) p = 0
    · by_cases h2 : foldRow (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) e = 0
      · have := bTy r (by omega); omega
      · have := bRow e h2; omega
    · have := bTy p h1; omega
  | .data _ as rs => by
    simp only [foldTy] at h ⊢
    by_cases h1 : foldTys (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) as = 0
    · have := bRows rs (by omega); omega
    · have := bTys as h1; omega
  | .handler _ as _ inf cl => by
    simp only [foldTy] at h ⊢
    by_cases h1 : foldTys (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) as = 0
    · by_cases h2 :
          foldRow (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) inf = 0
      · have := bOpt cl (by omega); omega
      · have := bRow inf h2; omega
    · have := bTys as h1; omega
termination_by structural x
/-- `bTy` over a list. -/
theorem bTys (xs : List HTy)
    (h : foldTys (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) xs ≠ 0) :
    n + 1 ≤ foldTys max tailHole1 varHole1 (fun _ _ => 0) xs :=
  match xs with
  | [] => by simp [foldTys] at h
  | p :: ps => by
    simp only [foldTys] at h ⊢
    by_cases h1 : foldTy (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) p = 0
    · have := bTys ps (by omega); omega
    · have := bTy p h1; omega
termination_by structural xs
/-- `bRow` over a list. -/
theorem bRows (xs : List HRow)
    (h : foldRows (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) xs ≠ 0) :
    n + 1 ≤ foldRows max tailHole1 varHole1 (fun _ _ => 0) xs :=
  match xs with
  | [] => by simp [foldRows] at h
  | x :: rest => by
    simp only [foldRows] at h ⊢
    by_cases h1 : foldRow (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) x = 0
    · have := bRows rest (by omega); omega
    · have := bRow x h1; omega
termination_by structural xs
/-- `bRow` on an optional row. -/
theorem bOpt (x : Option HRow)
    (h : foldOpt (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) x ≠ 0) :
    n + 1 ≤ foldOpt max tailHole1 varHole1 (fun _ _ => 0) x :=
  match x with
  | none => by simp [foldOpt] at h
  | some c => by simp only [foldOpt] at h ⊢; exact bRow c h
termination_by structural x
/-- `bTy` for a row's label arguments. -/
theorem bRow (x : HRow)
    (h : foldRow (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) x ≠ 0) :
    n + 1 ≤ foldRow max tailHole1 varHole1 (fun _ _ => 0) x :=
  match x with
  | ⟨ls, _⟩ => by
    simp only [foldRow] at h ⊢; have := bLabs ls (by omega); omega
termination_by structural x
/-- `bLab` over a list. -/
theorem bLabs (ls : List HLab)
    (h : foldLabs (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) ls ≠ 0) :
    n + 1 ≤ foldLabs max tailHole1 varHole1 (fun _ _ => 0) ls :=
  match ls with
  | [] => by simp [foldLabs] at h
  | a :: rest => by
    simp only [foldLabs] at h ⊢
    by_cases h1 : foldLab (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) a = 0
    · have := bLabs rest (by omega); omega
    · have := bLab a h1; omega
termination_by structural ls
/-- `bTy` for a label's arguments. -/
theorem bLab (a : HLab)
    (h : foldLab (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) a ≠ 0) :
    n + 1 ≤ foldLab max tailHole1 varHole1 (fun _ _ => 0) a :=
  match a with
  | ⟨_, as, _⟩ => by simp only [foldLab] at h ⊢; exact bTys as h
termination_by structural a
end

/-- A package using `n` as a type hole has `nextHole` above `n`. -/
theorem type_below (P : Pkg) (h : typeHoleCount n P ≠ 0) :
    n + 1 ≤ nextHole P := by
  unfold typeHoleCount at h
  unfold nextHole nextHole.recHole1 nextHole.rowHole1
  by_cases h1 : P.types.foldr (fun b acc => typeHoleCount.ty n b.2 + acc) 0 = 0
  · by_cases h2 :
        P.rows.foldr (fun b acc => typeHoleCount.fields n b.2 + acc) 0 = 0
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 (by omega : P.effects.foldr
        (fun b acc => typeHoleCount.row n b.2 + acc) 0 ≠ 0)
      have := bRow n _ hb'
      have := le_max_of_mem (fun b => foldRow max tailHole1 varHole1
        (fun _ _ => 0) b.2) hb
      omega
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h2
      obtain ⟨f, hf, hf'⟩ := (sum_ne _ _).1 hb'
      have := bTy n _ hf'
      have := le_max_of_mem (fun f => tyHole1 f.2) hf
      have := le_max_of_mem (fun b => max (b.2.fields.foldr
        (fun f acc => max (tyHole1 f.2) acc) 0) (b.2.tails.foldr
        (fun v acc => max (varHole1 v) acc) 0)) hb
      simp only [tyHole1] at *; omega
  · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h1
    have := bTy n _ hb'
    have := le_max_of_mem (fun b => tyHole1 b.2) hb
    simp only [tyHole1] at *; omega

/-- A package using `n` as a record-row hole has `nextHole` above
`n`. -/
theorem row_below (P : Pkg) (h : rowHoleCount n P ≠ 0) :
    n + 1 ≤ nextHole P := by
  unfold rowHoleCount at h
  unfold nextHole nextHole.recHole1
  obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h
  obtain ⟨v, hv, hv'⟩ :=
    (sum_ne (tvHit n) b.2.tails).1 (by simpa [List.foldr_map] using hb')
  have h1 : n + 1 ≤ varHole1 v := by
    unfold tvHit at hv'; split at hv'
    · next e => subst e; simp [varHole1]
    · simp at hv'
  have := le_max_of_mem varHole1 hv
  have := le_max_of_mem (fun b => max (b.2.fields.foldr
    (fun f acc => max (tyHole1 f.2) acc) 0) (b.2.tails.foldr
    (fun v acc => max (varHole1 v) acc) 0)) hb
  omega

end Bound

end DefaultsD
end Effects
