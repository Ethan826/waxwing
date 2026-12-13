/-
Soundness of the Boolean structural equalities (statements round 3,
records, Part 2 (b)): `tyBEq` and its companions return `true` only on
equal arguments, and so does `NT.beq` under a sound element equality.
CC uses these to turn the kernel's decision `idxBEq … = true` into an
equality of indices (reflection, Boutin, TACS 1997).
-/
import Effects.Statements.Index

namespace Effects

namespace Ix

section Sound

variable {T : Type} [DecidableEq T]

mutual
/-- `tyBEq` is sound: it returns `true` only on equal types. -/
theorem tyBEq_sound (x y : TyG T) (h : tyBEq x y = true) : x = y :=
  match x with
  | .base b => by
      cases y <;> simp only [tyBEq, decide_eq_true_eq, reduceCtorEq] at h ⊢
      rw [h]
  | .var v => by
      cases y <;> simp only [tyBEq, decide_eq_true_eq, reduceCtorEq] at h ⊢
      rw [h]
  | .arrow p e r => by
      cases y with
      | arrow p' e' r' =>
        simp only [tyBEq, Bool.and_eq_true] at h
        obtain ⟨⟨h1, h2⟩, h3⟩ := h
        rw [tyBEq_sound p p' h1, rowBEq_sound e e' h2, tyBEq_sound r r' h3]
      | _ => simp [tyBEq] at h
  | .data t as rs => by
      cases y with
      | data t' as' rs' =>
        simp only [tyBEq, Bool.and_eq_true, decide_eq_true_eq] at h
        obtain ⟨⟨h1, h2⟩, h3⟩ := h
        rw [h1, tysBEq_sound as as' h2, rowsBEq_sound rs rs' h3]
      | _ => simp [tyBEq] at h
  | .handler e as mk inf cl => by
      cases y with
      | handler e' as' mk' inf' cl' =>
        simp only [tyBEq, Bool.and_eq_true, decide_eq_true_eq] at h
        obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
        rw [h1, tysBEq_sound as as' h2, h3, rowBEq_sound inf inf' h4,
          optBEq_sound cl cl' h5]
      | _ => simp [tyBEq] at h
  | .record fs ts => by
      cases y with
      | record fs' ts' =>
        simp only [tyBEq, Bool.and_eq_true, decide_eq_true_eq] at h
        obtain ⟨h1, h2⟩ := h
        rw [fieldsBEq_sound fs fs' h1, h2]
      | _ => simp [tyBEq] at h
termination_by structural x
/-- `fieldsBEq` is sound. -/
theorem fieldsBEq_sound (fs gs : List (Nat × TyG T)) (h : fieldsBEq fs gs = true) :
    fs = gs :=
  match fs with
  | [] => by cases gs <;> simp_all [fieldsBEq]
  | f :: rest => by
      cases gs with
      | nil => simp [fieldsBEq] at h
      | cons g rest' =>
        simp only [fieldsBEq, Bool.and_eq_true] at h
        rw [fieldBEq_sound f g h.1, fieldsBEq_sound rest rest' h.2]
termination_by structural fs
/-- `fieldBEq` is sound. -/
theorem fieldBEq_sound (f g : Nat × TyG T) (h : fieldBEq f g = true) : f = g :=
  match f with
  | (l, t) => by
      obtain ⟨l', t'⟩ := g
      simp only [fieldBEq, Bool.and_eq_true, decide_eq_true_eq] at h
      rw [h.1, tyBEq_sound t t' h.2]
termination_by structural f
/-- `tysBEq` is sound. -/
theorem tysBEq_sound (xs ys : List (TyG T)) (h : tysBEq xs ys = true) : xs = ys :=
  match xs with
  | [] => by cases ys <;> simp_all [tysBEq]
  | p :: ps => by
      cases ys with
      | nil => simp [tysBEq] at h
      | cons q qs =>
        simp only [tysBEq, Bool.and_eq_true] at h
        rw [tyBEq_sound p q h.1, tysBEq_sound ps qs h.2]
termination_by structural xs
/-- `rowsBEq` is sound. -/
theorem rowsBEq_sound (xs ys : List (RowG (LabG (TyG T)) T)) (h : rowsBEq xs ys = true) :
    xs = ys :=
  match xs with
  | [] => by cases ys <;> simp_all [rowsBEq]
  | x :: rest => by
      cases ys with
      | nil => simp [rowsBEq] at h
      | cons y rest' =>
        simp only [rowsBEq, Bool.and_eq_true] at h
        rw [rowBEq_sound x y h.1, rowsBEq_sound rest rest' h.2]
termination_by structural xs
/-- `optBEq` is sound. -/
theorem optBEq_sound (x y : Option (RowG (LabG (TyG T)) T)) (h : optBEq x y = true) :
    x = y :=
  match x with
  | none => by cases y <;> simp_all [optBEq]
  | some c => by
      cases y with
      | none => simp [optBEq] at h
      | some c' =>
        simp only [optBEq] at h
        rw [rowBEq_sound c c' h]
termination_by structural x
/-- `rowBEq` is sound. -/
theorem rowBEq_sound (x y : RowG (LabG (TyG T)) T) (h : rowBEq x y = true) : x = y :=
  match x with
  | ⟨ls, t⟩ => by
      obtain ⟨ls', t'⟩ := y
      simp only [rowBEq, Bool.and_eq_true, decide_eq_true_eq] at h
      rw [labsBEq_sound ls ls' h.1, h.2]
termination_by structural x
/-- `labsBEq` is sound. -/
theorem labsBEq_sound (ls ms : List (LabG (TyG T))) (h : labsBEq ls ms = true) :
    ls = ms :=
  match ls with
  | [] => by cases ms <;> simp_all [labsBEq]
  | a :: rest => by
      cases ms with
      | nil => simp [labsBEq] at h
      | cons b rest' =>
        simp only [labsBEq, Bool.and_eq_true] at h
        rw [labBEq_sound a b h.1, labsBEq_sound rest rest' h.2]
termination_by structural ls
/-- `labBEq` is sound. -/
theorem labBEq_sound (a b : LabG (TyG T)) (h : labBEq a b = true) : a = b :=
  match a with
  | ⟨e, as, mk⟩ => by
      obtain ⟨e', as', mk'⟩ := b
      simp only [labBEq, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨⟨h1, h2⟩, h3⟩ := h
      rw [h1, tysBEq_sound as as' h2, h3]
termination_by structural a
end

end Sound

/-- `NT.beq` is sound under a sound element equality. -/
theorem nt_beq_sound {α : Type} (eq : α → α → Bool)
    (heq : ∀ a b, eq a b = true → a = b) :
    ∀ (s t : NT α), NT.beq eq s t = true → s = t
  | .leaf, .leaf, _ => rfl
  | .leaf, .node _ _ _, h => by simp [NT.beq] at h
  | .node _ _ _, .leaf, h => by simp [NT.beq] at h
  | .node v l r, .node v' l' r', h => by
      simp only [NT.beq, Bool.and_eq_true] at h
      obtain ⟨⟨hv, hl⟩, hr⟩ := h
      rw [nt_beq_sound eq heq l l' hl, nt_beq_sound eq heq r r' hr]
      cases v <;> cases v' <;> simp_all
      exact heq _ _ hv

/-- A record row is determined by its record type. -/
theorem recRow_ty_inj (r s : RecRow) (h : r.ty = s.ty) : r = s := by
  cases r; cases s
  simp only [RecRow.ty, TyG.record.injEq] at h
  rw [h.1, h.2]

/-- `idxBEq` is sound: when it returns `true`, the indices are equal. -/
theorem idxBEq_sound (I J : Idx) (h : idxBEq I J = true) : I = J := by
  simp only [idxBEq, Bool.and_eq_true] at h
  obtain ⟨⟨⟨ht, hr⟩, he⟩, hm⟩ := h
  cases I; cases J
  simp only [Idx.mk.injEq]
  refine ⟨nt_beq_sound _ tyBEq_sound _ _ ht, ?_, nt_beq_sound _ rowBEq_sound _ _ he,
    nt_beq_sound _ (fun a b h => of_decide_eq_true h) _ _ hm⟩
  exact nt_beq_sound _ (fun a b h => recRow_ty_inj a b (tyBEq_sound _ _ h)) _ _ hr

end Ix

end Effects
