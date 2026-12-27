/-
For HP4: at a type or row with no effect hole, filling after `cutTy` is
the completed-type cut after filling.
-/
import Effects.Proofs.Emptying.Plain

namespace Effects.Empty

/-- No effect hole in a tail: filling after `cutTail` cuts the filled
row's tail and leaves its labels. -/
private theorem fillTail_cut (ϱ : Nat) (fill : Nat → ERow)
    (ls : List Lab) {t : HTail} (h : ∀ k, hit k t = 0) :
    fillTail fill (ls.map (cutL ϱ)) (cutTail ϱ t) =
      cutR ϱ (fillTail fill ls t) := by
  cases t with
  | closed => rfl
  | rigid r =>
    by_cases hr : r = ϱ <;> simp [cutTail, fillTail, cutR, cutEnd, hr]
  | hole n => exact absurd (h n) (by simp [hit])

/-- A sum that is always 0 has both parts always 0. -/
private theorem split0 {f g : Nat → Nat} (h : ∀ k, f k + g k = 0) :
    (∀ k, f k = 0) ∧ ∀ k, g k = 0 :=
  ⟨fun k => (Nat.add_eq_zero_iff.mp (h k)).1,
    fun k => (Nat.add_eq_zero_iff.mp (h k)).2⟩

/-- `occTy`'s traversal, for the parts of a type. -/
local notation "occ" f:max k:max =>
  f (· + ·) (hit k) (fun _ => 0) (fun _ _ => 0) (fun _ => 0)

/-- `fillTy`'s traversal, for the parts of a type. -/
local notation "fil" f:max fill:max =>
  f settleVar (fillTail fill) (fun ts => List.filter notHole ts)

/-- `cutTy`'s traversal, for the parts of a type. -/
local notation "cut" f:max ϱ:max =>
  f TyG.var (fun ls t => RowG.mk ls (cutTail ϱ t)) id

variable (ϱ : Nat) (fill : Nat → ERow)

mutual
/-- Filling after the cut is the cut after filling, on a type. -/
private theorem fill_cutTy (x : HTy) (h : ∀ k, (occ foldTy k) x = 0) :
    (fil mapTy fill) ((cut mapTy ϱ) x) = cutT ϱ ((fil mapTy fill) x) :=
  match x with
  | .base _ => by simp [mapTy, cutT]
  | .var v => by cases v <;> simp [mapTy, settleVar, cutT]
  | .arrow p e r => by
    simp only [foldTy] at h
    obtain ⟨h1, h3⟩ := split0 h
    obtain ⟨h1, h2⟩ := split0 h1
    simp only [mapTy, cutT_arrow, fill_cutTy p h1, fill_cutRow e h2,
      fill_cutTy r h3]
  | .data t as rs => by
    simp only [foldTy] at h
    obtain ⟨h1, h2⟩ := split0 h
    simp only [mapTy, cutT_data, fill_cutTys as h1, fill_cutRows rs h2]
  | .handler e as mk inf cl => by
    simp only [foldTy] at h
    obtain ⟨h1, _⟩ := split0 h
    obtain ⟨h1, h3⟩ := split0 h1
    obtain ⟨h1, h2⟩ := split0 h1
    simp only [mapTy, cutT_handler, fill_cutTys as h1, fill_cutRow inf h2,
      fill_cutOpt cl h3]
  | .record fs ts => by
    simp only [foldTy] at h
    obtain ⟨h1, _⟩ := split0 h
    simp only [mapTy, cutT_record, fill_cutFields fs h1, id]
termination_by structural x
/-- `fill_cutTy` on each field. -/
private theorem fill_cutFields (fs : List (Nat × HTy))
    (h : ∀ k, (occ foldFields k) fs = 0) :
    (fil mapFields fill) ((cut mapFields ϱ) fs) =
      ((fil mapFields fill) fs).map fun f => (f.1, cutT ϱ f.2) :=
  match fs with
  | [] => by simp [mapFields]
  | f :: rest => by
    simp only [foldFields] at h
    obtain ⟨h1, h2⟩ := split0 h
    simp only [mapFields, List.map_cons, fill_cutField f h1,
      fill_cutFields rest h2]
termination_by structural fs
/-- `fill_cutTy` on one field. -/
private theorem fill_cutField (f : Nat × HTy)
    (h : ∀ k, (occ foldField k) f = 0) :
    (fil mapField fill) ((cut mapField ϱ) f) =
      (((fil mapField fill) f).1, cutT ϱ ((fil mapField fill) f).2) :=
  match f with
  | (_, t) => by
    simp only [foldField] at h
    simp only [mapField, fill_cutTy t h]
termination_by structural f
/-- `fill_cutTy` on a list. -/
private theorem fill_cutTys (xs : List HTy) (h : ∀ k, (occ foldTys k) xs = 0) :
    (fil mapTys fill) ((cut mapTys ϱ) xs) =
      ((fil mapTys fill) xs).map (cutT ϱ) :=
  match xs with
  | [] => by simp [mapTys]
  | p :: ps => by
    simp only [foldTys] at h
    obtain ⟨h1, h2⟩ := split0 h
    simp only [mapTys, List.map_cons, fill_cutTy p h1, fill_cutTys ps h2]
termination_by structural xs
/-- `fill_cutRow` on a list. -/
private theorem fill_cutRows (xs : List HRow)
    (h : ∀ k, (occ foldRows k) xs = 0) :
    (fil mapRows fill) ((cut mapRows ϱ) xs) =
      ((fil mapRows fill) xs).map (cutR ϱ) :=
  match xs with
  | [] => by simp [mapRows]
  | x :: rest => by
    simp only [foldRows] at h
    obtain ⟨h1, h2⟩ := split0 h
    simp only [mapRows, List.map_cons, fill_cutRow x h1,
      fill_cutRows rest h2]
termination_by structural xs
/-- `fill_cutRow` on an optional row. -/
private theorem fill_cutOpt (x : Option HRow) (h : ∀ k, (occ foldOpt k) x = 0) :
    (fil mapOpt fill) ((cut mapOpt ϱ) x) =
      ((fil mapOpt fill) x).map (cutR ϱ) :=
  match x with
  | none => by simp [mapOpt]
  | some c => by
    simp only [foldOpt] at h
    simp only [mapOpt, Option.map_some, fill_cutRow c h]
termination_by structural x
/-- Filling after the cut is the cut after filling, on a row. -/
private theorem fill_cutRow (x : HRow) (h : ∀ k, (occ foldRow k) x = 0) :
    (fil mapRow fill) ((cut mapRow ϱ) x) = cutR ϱ ((fil mapRow fill) x) :=
  match x with
  | ⟨ls, t⟩ => by
    simp only [foldRow] at h
    obtain ⟨h1, h2⟩ := split0 h
    simp only [mapRow, fill_cutLabs ls h1, fillTail_cut ϱ fill _ h2]
termination_by structural x
/-- `fill_cutLab` on a list. -/
private theorem fill_cutLabs (ls : List HLab)
    (h : ∀ k, (occ foldLabs k) ls = 0) :
    (fil mapLabs fill) ((cut mapLabs ϱ) ls) =
      ((fil mapLabs fill) ls).map (cutL ϱ) :=
  match ls with
  | [] => by simp [mapLabs]
  | a :: rest => by
    simp only [foldLabs] at h
    obtain ⟨h1, h2⟩ := split0 h
    simp only [mapLabs, List.map_cons, fill_cutLab a h1,
      fill_cutLabs rest h2]
termination_by structural ls
/-- `fill_cutTy` on a label's arguments. -/
private theorem fill_cutLab (a : HLab) (h : ∀ k, (occ foldLab k) a = 0) :
    (fil mapLab fill) ((cut mapLab ϱ) a) = cutL ϱ ((fil mapLab fill) a) :=
  match a with
  | ⟨_, as, _⟩ => by
    simp only [foldLab] at h
    simp only [mapLab, cutL, fill_cutTys as h]
termination_by structural a
end

/-- `fill_cutTy` on the named maps. -/
theorem fillTy_cutTy (x : HTy) (h : ∀ k, occTy k x = 0) :
    fillTy fill (cutTy ϱ x) = cutT ϱ (fillTy fill x) :=
  fill_cutTy ϱ fill x h

/-- `fill_cutRow` on the named maps. -/
theorem fillRow_cutRow (x : HRow) (h : ∀ k, occRow k x = 0) :
    fillRow fill (cutRow ϱ x) = cutR ϱ (fillRow fill x) :=
  fill_cutRow ϱ fill x h

end Effects.Empty
