/-
Agent C's proofs for the effect-validator proof dossier (revision 3.3):
a size on Waxwing types, for D3's induction. Structural recursion
cannot see that a label found inside a row is a subterm, so D3 runs a
strong induction on this size, and the lemmas here bound every type a
row or list holds by the size of what holds it.
-/
import Effects.Proofs.Types.Shape

namespace Effects.TypesC

mutual
/-- A type's size: one for itself, plus its parts. -/
def tsz (x : Ty) : Nat :=
  match x with
  | .base _ => 1
  | .var _ => 1
  | .arrow p e r => tsz p + rsz e + tsz r + 1
  | .data _ as rs => tszs as + rszs rs + 1
  | .handler _ as _ inf cl => tszs as + rsz inf + osz cl + 1
  | .record fs _ => fszs fs + 1
termination_by structural x
/-- The sizes of a record's field types, summed. -/
def fszs (fs : List (Nat × Ty)) : Nat :=
  match fs with
  | [] => 0
  | f :: rest => fsz f + fszs rest
termination_by structural fs
/-- A field's size: its type's. -/
def fsz (f : Nat × Ty) : Nat :=
  match f with
  | (_, t) => tsz t
termination_by structural f
/-- The sizes of a list of types, summed. -/
def tszs (xs : List Ty) : Nat :=
  match xs with
  | [] => 0
  | p :: ps => tsz p + tszs ps
termination_by structural xs
/-- The sizes of a list of rows, summed. -/
def rszs (xs : List ERow) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => rsz x + rszs rest
termination_by structural xs
/-- An optional row's size. -/
def osz (x : Option ERow) : Nat :=
  match x with
  | none => 0
  | some c => rsz c
termination_by structural x
/-- A row's size: its labels' arguments. -/
def rsz (x : ERow) : Nat :=
  match x with
  | ⟨ls, _⟩ => lszs ls
termination_by structural x
/-- The sizes of a list of labels, summed. -/
def lszs (ls : List Lab) : Nat :=
  match ls with
  | [] => 0
  | a :: rest => lsz a + lszs rest
termination_by structural ls
/-- A label's size: its arguments. -/
def lsz (a : Lab) : Nat :=
  match a with
  | ⟨_, as, _⟩ => tszs as
termination_by structural a
end

/-- A member of a list of types is no larger than the list. -/
theorem tsz_le : ∀ {xs : List Ty} {p : Ty}, p ∈ xs → tsz p ≤ tszs xs
  | q :: qs, p, h => by
    simp only [tszs]
    rcases List.mem_cons.mp h with rfl | h
    · omega
    · have := tsz_le h; omega

/-- A member of a list of rows is no larger than the list. -/
theorem rsz_le : ∀ {xs : List ERow} {x : ERow}, x ∈ xs → rsz x ≤ rszs xs
  | y :: ys, x, h => by
    simp only [rszs]
    rcases List.mem_cons.mp h with rfl | h
    · omega
    · have := rsz_le h; omega

/-- A member of a list of labels is no larger than the list. -/
theorem lsz_le : ∀ {ls : List Lab} {a : Lab}, a ∈ ls → lsz a ≤ lszs ls
  | b :: bs, a, h => by
    simp only [lszs]
    rcases List.mem_cons.mp h with rfl | h
    · omega
    · have := lsz_le h; omega

/-- A field of a record is no larger than its fields. -/
theorem fsz_le : ∀ {fs : List (Nat × Ty)} {f : Nat × Ty}, f ∈ fs → tsz f.2 ≤ fszs fs
  | (l, t) :: gs, f, h => by
    simp only [fszs, fsz]
    rcases List.mem_cons.mp h with rfl | h
    · simp
    · have := fsz_le h; omega

/-- An argument of a label of a row is no larger than the row. -/
theorem tsz_le_row {x : ERow} {a : Lab} {p : Ty} (ha : a ∈ x.labels)
    (hp : p ∈ a.args) : tsz p ≤ rsz x := by
  obtain ⟨ls, t⟩ := x
  obtain ⟨e, as, mk⟩ := a
  have h1 := lsz_le ha
  have h2 : tsz p ≤ tszs as := tsz_le hp
  simp only [rsz, lsz] at h1 ⊢
  omega

end Effects.TypesC
