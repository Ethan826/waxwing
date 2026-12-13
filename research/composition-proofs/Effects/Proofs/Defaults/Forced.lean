/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
the counting facts behind `H3b_sourceOnly` (Effects/Proofs/Defaults/
SourceOnly.lean). A forced-handler hit of `f` with source `s` sits on
an R tail that is hole `s`, never a source position, so it is counted
by `NS (hit s)`; an `AtInstalledC` hit is a source occurrence; and a
tail that forcing renames to hole `h` was `h` or a forced hole whose
source is `h`. Records (statements round 3): the forced-handler count
passes `fun _ => 0` for record tails, as `forcedObl` does, and so do the
hole counts it is compared with, as `occTy` does.
-/
import Effects.Proofs.Defaults.Source

namespace Effects
namespace DefaultsD

/-- A forced-handler hit is at most a hit of the handler's R tail. -/
theorem forcedHit_le (f s : Nat) (ti : HTail) (tc : Option HTail) :
    forcedHit f s ti tc ≤ hit s ti := by
  unfold forcedHit hit; split <;> split <;> simp_all

/-- A row's fold is its labels' fold combined with its tail's value. -/
theorem foldRow_eq {T : Type} (c : Nat → Nat → Nat) (ft : T → Nat)
    (fv : TVar → Nat) (fh : T → Option T → Nat) (fl : TVar → Nat)
    (x : RowG (LabG (TyG T)) T) :
    foldRow c ft fv fh fl x = c (foldLabs c ft fv fh fl x.labels) (ft x.tail) := by
  cases x; simp [foldRow]

section Le

variable (f s : Nat)

/-- The forced-handler count of `f` with source `s` (no tail counted). -/
abbrev hTy : HTy → Nat :=
  foldTy (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0)

mutual
/-- Each forced-handler hit in a type sits on an R tail that is hole
`s`, so the count is at most the count of `s`'s occurrences. -/
theorem lTy (x : HTy) : hTy f s x ≤ fT (hit s) x :=
  match x with
  | .base _ => by simp [foldTy, fT]
  | .var _ => by simp [foldTy, fT]
  | .arrow p e r => by
    have := lTy p; have := lRow e; have := lTy r
    simp only [hTy, fT, fR, foldTy] at *; omega
  | .data _ as rs => by
    have := lTys as; have := lRows rs
    simp only [hTy, fT, fTs, foldTy] at *; omega
  | .handler _ as _ inf cl => by
    have := lTys as; have := lLabs inf.labels; have := lOpt cl
    have := forcedHit_le f s inf.tail (cl.map (·.tail))
    simp only [hTy, fT, fTs, fL, foldTy, foldRow_eq] at *; omega
  | .record fs ts => by
    have := lFields fs
    simp only [hTy, fT, foldTy] at *; omega
termination_by structural x
/-- `lTy` over each field's type. -/
theorem lFields (fs : List (Nat × HTy)) :
    foldFields (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) fs ≤
      foldFields (· + ·) (hit s) (fun _ => 0) (fun _ _ => 0) (fun _ => 0) fs :=
  match fs with
  | [] => by simp [foldFields]
  | g :: rest => by
    have := lField g; have := lFields rest
    simp only [foldFields] at *; omega
termination_by structural fs
/-- `lTy` of one field's type. -/
theorem lField (g : Nat × HTy) :
    foldField (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) g ≤
      foldField (· + ·) (hit s) (fun _ => 0) (fun _ _ => 0) (fun _ => 0) g :=
  match g with
  | (_, t) => by have := lTy t; simp only [hTy, fT, foldField] at *; omega
termination_by structural g
/-- `lTy` over a list. -/
theorem lTys (xs : List HTy) :
    foldTys (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) xs ≤
      fTs (hit s) xs :=
  match xs with
  | [] => by simp [foldTys, fTs]
  | p :: ps => by
    have := lTy p; have := lTys ps
    simp only [hTy, fT, fTs, foldTys] at *; omega
termination_by structural xs
/-- `lRow` over a list. -/
theorem lRows (xs : List HRow) :
    foldRows (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) xs ≤
      foldRows (· + ·) (hit s) (fun _ => 0) (fun _ _ => 0) (fun _ => 0) xs :=
  match xs with
  | [] => by simp [foldRows]
  | x :: rest => by
    have := lRow x; have := lRows rest
    simp only [fR, foldRows] at *; omega
termination_by structural xs
/-- `lRow` on an optional row. -/
theorem lOpt (x : Option HRow) :
    foldOpt (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) x ≤
      foldOpt (· + ·) (hit s) (fun _ => 0) (fun _ _ => 0) (fun _ => 0) x :=
  match x with
  | none => by simp [foldOpt]
  | some c => by have := lRow c; simp only [fR, foldOpt] at *; omega
termination_by structural x
/-- `lTy` on a row. -/
theorem lRow (x : HRow) :
    foldRow (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) x ≤
      fR (hit s) x :=
  match x with
  | ⟨ls, _⟩ => by
    have := lLabs ls; simp only [fR, fL, foldRow] at *; omega
termination_by structural x
/-- `lTy` over a row's labels. -/
theorem lLabs (ls : List HLab) :
    foldLabs (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) ls ≤
      fL (hit s) ls :=
  match ls with
  | [] => by simp [foldLabs, fL]
  | a :: rest => by
    have := lLab a; have := lLabs rest
    simp only [fL, foldLabs] at *; omega
termination_by structural ls
/-- `lTy` over a label's arguments. -/
theorem lLab (a : HLab) :
    foldLab (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0) a ≤
      foldLab (· + ·) (hit s) (fun _ => 0) (fun _ _ => 0) (fun _ => 0) a :=
  match a with
  | ⟨_, as, _⟩ => by have := lTys as; simp only [fTs, foldLab] at *; omega
termination_by structural a
end

/-- The forced-handler count of an obligation lies within its non-source
count of `s`: R tails are never source positions (§4.3). -/
theorem hc_le (o : Obl) :
    oblSum (hTy f s) (foldRow (· + ·) (fun _ => 0) (fun _ => 0)
      (forcedHit f s) (fun _ => 0)) o ≤ NS (hit s) o := by
  have hr : ∀ x : HRow, foldRow (· + ·) (fun _ => 0) (fun _ => 0)
      (forcedHit f s) (fun _ => 0) x ≤ fL (hit s) x.labels := fun x => by
    have := lLabs f s x.labels; simp only [foldRow_eq]; omega
  cases o with
  | equal x y => have := lTy f s x; have := lTy f s y; simp [oblSum, NS]; omega
  | consume rd x y =>
    have := hr x; have := lRow f s y; simp only [oblSum, NS]; omega
  | handlerLit own cs =>
    simp only [oblSum, NS]
    induction cs with
    | nil => simp
    | cons c rest ih => have := hr c; simp only [List.map_cons,
        List.foldr_cons] at *; omega
  | install g x ρ =>
    have := lRow f s ρ; have hx := lTy f s x; simp only [oblSum, NS]
    cases x with
    | handler e as mk inf cl =>
      have := lTys f s as; have := hr inf
      have := forcedHit_le f s inf.tail (cl.map (·.tail))
      have := fR_split (hit s) inf
      cases cl with
      | none => simp [foldTy, foldOpt, nsI, forcedHit] at *; omega
      | some c =>
        have := hr c
        simp only [hTy, foldTy, foldOpt, nsI, Option.map] at *; omega
    | _ => simp only [nsI]; omega
  | defer d => have := hr d; simp [oblSum, NS]; omega
  | entry r => have := hr r; simp [oblSum, NS]; omega
  | failConcrete t => have := lTy f s t; simp [oblSum, NS]; omega

end Le

/-- An `AtInstalledC` hit is a source occurrence. -/
theorem inst_le (f : Nat) (o : Obl) : installedCHit f o ≤ srcObl f o := by
  cases o <;> simp only [installedCHit, srcObl, Nat.zero_le]
  rename_i rd x y
  unfold hit; split <;> simp_all

/-- A tail renamed to hole `h` was hole `h` or a forced hole whose
source is `h`. -/
theorem force_inv (F : List (Nat × Nat)) (h : Nat) (t : HTail)
    (ht : forceTail F t = .hole h) :
    t = .hole h ∨ ∃ p ∈ F, p.2 = h ∧ t = .hole p.1 := by
  cases t with
  | hole n =>
    simp only [forceTail, HTail.hole.injEq] at ht
    cases hl : F.lookup n with
    | none => simp [hl] at ht; exact .inl (by rw [ht])
    | some s =>
      simp only [hl, Option.getD_some] at ht
      refine .inr ⟨(n, s), ?_, ht, rfl⟩
      exact lookup_mem' hl
  | _ => simp [forceTail] at ht

end DefaultsD
end Effects
