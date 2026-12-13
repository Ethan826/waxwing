/-
Reading through a reader (statements round 3, records, Part 2 (b)).

Proves IDX2 (readers that agree on all four maps give the same reading)
and IDX0 (reading through `listReader P` is the model's `oblsOf P`).
IDX0 is a mutual structural induction that follows `underTy` and
`underTyR` arm for arm.
-/
import Effects.Statements.Index

namespace Effects

namespace Ix

/-- Two readers that agree pointwise on all four maps are equal. -/
theorem reader_ext (R R' : Reader) (ht : ∀ k, R.types k = R'.types k)
    (hr : ∀ k, R.rows k = R'.rows k) (he : ∀ k, R.effects k = R'.effects k)
    (hm : ∀ k, R.marks k = R'.marks k) : R = R' := by
  cases R; cases R'
  simp only [Reader.mk.injEq]
  exact ⟨funext ht, funext hr, funext he, funext hm⟩

/-- `markUnderR` through the list reader is `markUnder`. -/
theorem markUnderR_list (P : Pkg) : markUnderR (listReader P) = markUnder P := by
  funext m; cases m <;> rfl

/-- `srcImageR` through the list reader is `srcImage`. -/
theorem srcImageR_list (P : Pkg) : srcImageR (listReader P) = srcImage P := by
  funext e; cases e <;> rfl

/-- `tailUnderR` through the list reader is `tailUnder`. -/
theorem tailUnderR_list (P : Pkg) : tailUnderR (listReader P) = tailUnder P := by
  funext v; cases v <;> rfl

mutual
/-- `underTyR` through the list reader is the model's `underTy`. -/
theorem underTyR_list (P : Pkg) (x : MTy) : underTyR (listReader P) x = underTy P x :=
  match x with
  | .base b => by simp [underTyR, underTy]
  | .var (.rigid k) => by simp [underTyR, underTy]
  | .var (.flex v) => by simp [underTyR, underTy, listReader]
  | .arrow p e r => by
      simp [underTyR, underTy, underTyR_list P p, underRowR_list P e, underTyR_list P r]
  | .data t as rs => by
      simp [underTyR, underTy, underTysR_list P as, underRowsR_list P rs]
  | .handler e as mk inf cl => by
      simp [underTyR, underTy, underTysR_list P as, markUnderR_list,
        underRowR_list P inf, underOptR_list P cl]
  | .record fs ts => by
      simp [underTyR, underTy, underFieldsR_list P fs, tailUnderR_list]
termination_by structural x
/-- `underFieldsR` through the list reader is `underFields`. -/
theorem underFieldsR_list (P : Pkg) (fs : List (Nat × MTy)) :
    underFieldsR (listReader P) fs = underFields P fs :=
  match fs with
  | [] => by simp [underFieldsR, underFields]
  | f :: rest => by
      simp [underFieldsR, underFields, underFieldR_list P f, underFieldsR_list P rest]
termination_by structural fs
/-- `underFieldR` through the list reader is `underField`. -/
theorem underFieldR_list (P : Pkg) (f : Nat × MTy) :
    underFieldR (listReader P) f = underField P f :=
  match f with
  | (l, t) => by simp [underFieldR, underField, underTyR_list P t]
termination_by structural f
/-- `underTysR` through the list reader is `underTys`. -/
theorem underTysR_list (P : Pkg) (xs : List MTy) :
    underTysR (listReader P) xs = underTys P xs :=
  match xs with
  | [] => by simp [underTysR, underTys]
  | p :: ps => by simp [underTysR, underTys, underTyR_list P p, underTysR_list P ps]
termination_by structural xs
/-- `underRowsR` through the list reader is `underRows`. -/
theorem underRowsR_list (P : Pkg) (xs : List MRow) :
    underRowsR (listReader P) xs = underRows P xs :=
  match xs with
  | [] => by simp [underRowsR, underRows]
  | x :: rest => by
      simp [underRowsR, underRows, underRowR_list P x, underRowsR_list P rest]
termination_by structural xs
/-- `underOptR` through the list reader is `underOpt`. -/
theorem underOptR_list (P : Pkg) (x : Option MRow) :
    underOptR (listReader P) x = underOpt P x :=
  match x with
  | none => by simp [underOptR, underOpt]
  | some c => by simp [underOptR, underOpt, underRowR_list P c]
termination_by structural x
/-- `underRowR` through the list reader is `underRow`. -/
theorem underRowR_list (P : Pkg) (x : MRow) :
    underRowR (listReader P) x = underRow P x :=
  match x with
  | ⟨ls, t⟩ => by
      cases t <;> simp [underRowR, underRow, underLabsR_list P ls, srcImageR_list]
termination_by structural x
/-- `underLabsR` through the list reader is `underLabs`. -/
theorem underLabsR_list (P : Pkg) (ls : List MLab) :
    underLabsR (listReader P) ls = underLabs P ls :=
  match ls with
  | [] => by simp [underLabsR, underLabs]
  | a :: rest => by
      simp [underLabsR, underLabs, underLabR_list P a, underLabsR_list P rest]
termination_by structural ls
/-- `underLabR` through the list reader is `underLab`. -/
theorem underLabR_list (P : Pkg) (a : MLab) :
    underLabR (listReader P) a = underLab P a :=
  match a with
  | ⟨e, as, mk⟩ => by
      simp [underLabR, underLab, underTysR_list P as, markUnderR_list]
termination_by structural a
end

/-- `varRowR` through the list reader is `varRow`. -/
theorem varRowR_list (P : Pkg) : varRowR (listReader P) = varRow P := by
  funext e; simp [varRowR, varRow, underRowR_list]

/-- The list reader's marks are the package's marks lookup. -/
theorem listReader_marks (P : Pkg) (k : Nat) : (listReader P).marks k = P.marks.lookup k :=
  rfl

/-- `oblOfR` through the list reader is the model's `oblOf`. -/
theorem oblOfR_list (P : Pkg) (m : MObl) : oblOfR (listReader P) m = oblOf P m := by
  cases m with
  | install frame h ρ =>
    cases h <;> simp [oblOfR, oblOf, underTyR_list, underRowR_list, listReader_marks]
  | _ => simp [oblOfR, oblOf, underTyR_list, underRowR_list, varRowR_list, listReader_marks]

end Ix

/-- IDX0: reading through the model's own lookups is the model's
reading. -/
theorem IDX0_holds : IDX0 := by
  intro P ms
  simp only [oblsOfR, oblsOf]
  exact congrArg (fun f => ms.mapM f) (funext (Ix.oblOfR_list P))

/-- IDX2: readers that agree pointwise on all four maps read every
obligation list alike. -/
theorem IDX2_holds : IDX2 := by
  intro R R' ms ht hr he hm
  rw [Ix.reader_ext R R' ht hr he hm]

end Effects
