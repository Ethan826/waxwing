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

/-- A sum over record tails that is nonzero, with each nonzero term at
`n + 1` or above in `varHole1`, has its tails' largest hole plus one at
`n + 1` or above. -/
theorem tails_bound (fl : TVar → Nat) (hl : ∀ v, fl v ≠ 0 → n + 1 ≤ varHole1 v)
    (ts : List TVar) (h : ts.foldr (fun v a => fl v + a) 0 ≠ 0) :
    n + 1 ≤ ts.foldr (fun v a => max (varHole1 v) a) 0 := by
  obtain ⟨v, hv, hv'⟩ := (sum_ne fl ts).1 h
  have := le_max_of_mem varHole1 hv
  have := hl v hv'
  omega

/-- Every `v` at which `f` is nonzero is a hole at `n` or above. -/
def MarksAbove (f : TVar → Nat) : Prop := ∀ v, f v ≠ 0 → n + 1 ≤ varHole1 v

section General

variable (fv fl : TVar → Nat)

mutual
/-- A type whose sum of `fv` over its variables and `fl` over its
record tails is nonzero, where each nonzero term marks a hole at `n` or
above, has its largest hole plus one (record tails included, as
`tyHole1` counts them) at least `n + 1`. -/
theorem hbTy (hv : MarksAbove n fv) (hl : MarksAbove n fl) (x : HTy)
    (h : foldTy (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl x ≠ 0) :
    n + 1 ≤ foldTy max tailHole1 varHole1 (fun _ _ => 0) varHole1 x :=
  match x with
  | .base _ => by simp [foldTy] at h
  | .var v => by
    simp only [foldTy] at h ⊢; exact hv v h
  | .arrow p e r => by
    simp only [foldTy] at h ⊢
    by_cases h1 : foldTy (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl p = 0
    · by_cases h2 : foldRow (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl e = 0
      · have := hbTy hv hl r (by omega); omega
      · have := hbRow hv hl e h2; omega
    · have := hbTy hv hl p h1; omega
  | .data _ as rs => by
    simp only [foldTy] at h ⊢
    by_cases h1 : foldTys (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl as = 0
    · have := hbRows hv hl rs (by omega); omega
    · have := hbTys hv hl as h1; omega
  | .handler _ as _ inf cl => by
    simp only [foldTy] at h ⊢
    by_cases h1 : foldTys (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl as = 0
    · by_cases h2 : foldRow (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl inf = 0
      · have := hbOpt hv hl cl (by omega); omega
      · have := hbRow hv hl inf h2; omega
    · have := hbTys hv hl as h1; omega
  | .record fs ts => by
    simp only [foldTy] at h ⊢
    by_cases h1 : foldFields (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl fs = 0
    · have := tails_bound n fl hl ts (by omega); omega
    · have := hbFields hv hl fs h1; omega
termination_by structural x
/-- `hbTy` over each field's type. -/
theorem hbFields (hv : MarksAbove n fv) (hl : MarksAbove n fl) (fs : List (Nat × HTy))
    (h : foldFields (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl fs ≠ 0) :
    n + 1 ≤ foldFields max tailHole1 varHole1 (fun _ _ => 0) varHole1 fs :=
  match fs with
  | [] => by simp [foldFields] at h
  | f :: rest => by
    simp only [foldFields] at h ⊢
    by_cases h1 : foldField (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl f = 0
    · have := hbFields hv hl rest (by omega); omega
    · have := hbField hv hl f h1; omega
termination_by structural fs
/-- `hbTy` of one field's type. -/
theorem hbField (hv : MarksAbove n fv) (hl : MarksAbove n fl) (f : Nat × HTy)
    (h : foldField (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl f ≠ 0) :
    n + 1 ≤ foldField max tailHole1 varHole1 (fun _ _ => 0) varHole1 f :=
  match f with
  | (_, t) => by simp only [foldField] at h ⊢; exact hbTy hv hl t h
termination_by structural f
/-- `hbTy` over a list. -/
theorem hbTys (hv : MarksAbove n fv) (hl : MarksAbove n fl) (xs : List HTy)
    (h : foldTys (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl xs ≠ 0) :
    n + 1 ≤ foldTys max tailHole1 varHole1 (fun _ _ => 0) varHole1 xs :=
  match xs with
  | [] => by simp [foldTys] at h
  | p :: ps => by
    simp only [foldTys] at h ⊢
    by_cases h1 : foldTy (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl p = 0
    · have := hbTys hv hl ps (by omega); omega
    · have := hbTy hv hl p h1; omega
termination_by structural xs
/-- `hbRow` over a list. -/
theorem hbRows (hv : MarksAbove n fv) (hl : MarksAbove n fl) (xs : List HRow)
    (h : foldRows (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl xs ≠ 0) :
    n + 1 ≤ foldRows max tailHole1 varHole1 (fun _ _ => 0) varHole1 xs :=
  match xs with
  | [] => by simp [foldRows] at h
  | x :: rest => by
    simp only [foldRows] at h ⊢
    by_cases h1 : foldRow (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl x = 0
    · have := hbRows hv hl rest (by omega); omega
    · have := hbRow hv hl x h1; omega
termination_by structural xs
/-- `hbRow` on an optional row. -/
theorem hbOpt (hv : MarksAbove n fv) (hl : MarksAbove n fl) (x : Option HRow)
    (h : foldOpt (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl x ≠ 0) :
    n + 1 ≤ foldOpt max tailHole1 varHole1 (fun _ _ => 0) varHole1 x :=
  match x with
  | none => by simp [foldOpt] at h
  | some c => by simp only [foldOpt] at h ⊢; exact hbRow hv hl c h
termination_by structural x
/-- `hbTy` for a row's label arguments. -/
theorem hbRow (hv : MarksAbove n fv) (hl : MarksAbove n fl) (x : HRow)
    (h : foldRow (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl x ≠ 0) :
    n + 1 ≤ foldRow max tailHole1 varHole1 (fun _ _ => 0) varHole1 x :=
  match x with
  | ⟨ls, _⟩ => by
    simp only [foldRow] at h ⊢; have := hbLabs hv hl ls (by omega); omega
termination_by structural x
/-- `hbLab` over a list. -/
theorem hbLabs (hv : MarksAbove n fv) (hl : MarksAbove n fl) (ls : List HLab)
    (h : foldLabs (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl ls ≠ 0) :
    n + 1 ≤ foldLabs max tailHole1 varHole1 (fun _ _ => 0) varHole1 ls :=
  match ls with
  | [] => by simp [foldLabs] at h
  | a :: rest => by
    simp only [foldLabs] at h ⊢
    by_cases h1 : foldLab (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl a = 0
    · have := hbLabs hv hl rest (by omega); omega
    · have := hbLab hv hl a h1; omega
termination_by structural ls
/-- `hbTy` for a label's arguments. -/
theorem hbLab (hv : MarksAbove n fv) (hl : MarksAbove n fl) (a : HLab)
    (h : foldLab (· + ·) (fun _ => 0) fv (fun _ _ => 0) fl a ≠ 0) :
    n + 1 ≤ foldLab max tailHole1 varHole1 (fun _ _ => 0) varHole1 a :=
  match a with
  | ⟨_, as, _⟩ => by simp only [foldLab] at h ⊢; exact hbTys hv hl as h
termination_by structural a
end

end General

/-- At a type hole `n`, `tvHit n` marks a hole at `n`. -/
theorem tvHit_bound (v : TVar) (h : tvHit n v ≠ 0) : n + 1 ≤ varHole1 v := by
  unfold tvHit at h; split at h
  · next e => subst e; simp [varHole1]
  · simp at h

/-- Nothing is nonzero in the zero function. -/
theorem zero_bound (v : TVar) (h : (fun _ => 0 : TVar → Nat) v ≠ 0) :
    n + 1 ≤ varHole1 v := absurd rfl h

/-! The type-hole bounds. Statements round 3 inserted the record-tail
argument: `fun _ => 0` in the hypothesis, since `typeHoleCount` counts no
record tails, and `varHole1` in the conclusion, since `tyHole1` and
`nextHole` now count record-tail holes at every depth. -/

/-- A type using type hole `n` has its largest hole plus one at least
`n + 1`. -/
theorem bTy (x : HTy)
    (h : foldTy (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) x ≠ 0) :
    n + 1 ≤ foldTy max tailHole1 varHole1 (fun _ _ => 0) varHole1 x :=
  hbTy n _ _ (tvHit_bound n) (zero_bound n) x h
/-- `bTy` over a list. -/
theorem bTys (xs : List HTy)
    (h : foldTys (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) xs ≠ 0) :
    n + 1 ≤ foldTys max tailHole1 varHole1 (fun _ _ => 0) varHole1 xs :=
  hbTys n _ _ (tvHit_bound n) (zero_bound n) xs h
/-- `bRow` over a list. -/
theorem bRows (xs : List HRow)
    (h : foldRows (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) xs ≠ 0) :
    n + 1 ≤ foldRows max tailHole1 varHole1 (fun _ _ => 0) varHole1 xs :=
  hbRows n _ _ (tvHit_bound n) (zero_bound n) xs h
/-- `bRow` on an optional row. -/
theorem bOpt (x : Option HRow)
    (h : foldOpt (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) x ≠ 0) :
    n + 1 ≤ foldOpt max tailHole1 varHole1 (fun _ _ => 0) varHole1 x :=
  hbOpt n _ _ (tvHit_bound n) (zero_bound n) x h
/-- `bTy` for a row's label arguments. -/
theorem bRow (x : HRow)
    (h : foldRow (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) x ≠ 0) :
    n + 1 ≤ foldRow max tailHole1 varHole1 (fun _ _ => 0) varHole1 x :=
  hbRow n _ _ (tvHit_bound n) (zero_bound n) x h
/-- `bLab` over a list. -/
theorem bLabs (ls : List HLab)
    (h : foldLabs (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) ls ≠ 0) :
    n + 1 ≤ foldLabs max tailHole1 varHole1 (fun _ _ => 0) varHole1 ls :=
  hbLabs n _ _ (tvHit_bound n) (zero_bound n) ls h
/-- `bTy` for a label's arguments. -/
theorem bLab (a : HLab)
    (h : foldLab (· + ·) (fun _ => 0) (tvHit n) (fun _ _ => 0) (fun _ => 0) a ≠ 0) :
    n + 1 ≤ foldLab max tailHole1 varHole1 (fun _ _ => 0) varHole1 a :=
  hbLab n _ _ (tvHit_bound n) (zero_bound n) a h

/-- `foldFields` by `max` with `tyHole1`'s arguments is the fields'
largest `tyHole1`, as `nextHole.recHole1` computes it. -/
theorem fields_hole1 (fs : List (Nat × HTy)) :
    foldFields max tailHole1 varHole1 (fun _ _ => 0) varHole1 fs =
      fs.foldr (fun f acc => max (tyHole1 f.2) acc) 0 := by
  induction fs with
  | nil => simp [foldFields]
  | cons f rest ih => obtain ⟨_, _⟩ := f; simp [foldFields, foldField, tyHole1, ih]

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
        (fun _ _ => 0) varHole1 b.2) hb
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

/-- A package using `n` as a record-row hole, at any depth, has
`nextHole` above `n`. -/
theorem row_below (P : Pkg) (h : rowHoleCount n P ≠ 0) :
    n + 1 ≤ nextHole P := by
  unfold rowHoleCount at h
  unfold nextHole nextHole.recHole1 nextHole.rowHole1
  by_cases h1 : P.types.foldr (fun b acc => rowHoleCount.ty n b.2 + acc) 0 = 0
  · by_cases h2 : P.rows.foldr (fun b acc => rowHoleCount.ty n b.2.ty + acc) 0 = 0
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 (by omega : P.effects.foldr
        (fun b acc => rowHoleCount.row n b.2 + acc) 0 ≠ 0)
      have := hbRow n _ _ (zero_bound n) (tvHit_bound n) _ hb'
      have := le_max_of_mem (fun b => foldRow max tailHole1 varHole1
        (fun _ _ => 0) varHole1 b.2) hb
      omega
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h2
      have := hbTy n _ _ (zero_bound n) (tvHit_bound n) _ hb'
      have := le_max_of_mem (fun b => max (b.2.fields.foldr
        (fun f acc => max (tyHole1 f.2) acc) 0) (b.2.tails.foldr
        (fun v acc => max (varHole1 v) acc) 0)) hb
      simp only [RecRow.ty, foldTy, fields_hole1] at *; omega
  · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h1
    have := hbTy n _ _ (zero_bound n) (tvHit_bound n) _ hb'
    have := le_max_of_mem (fun b => tyHole1 b.2) hb
    simp only [tyHole1] at *; omega

end Bound

end DefaultsD
end Effects
