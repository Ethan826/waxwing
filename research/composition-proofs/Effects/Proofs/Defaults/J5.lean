/-
Agent D's proof of J5 for the effect-validator proof dossier (revision
3.3): after completion no hole number is both a type hole and a
record-row hole, given I3's two-sort check on the input. Completion's
fresh holes start at `nextHole`, above every hole of the input, and
are numbered by position, one sort each; its effect images are input
images or rigid rows, which add no new hole.
-/
import Effects.Proofs.Defaults.Holes
import Effects.Statements.Joint

namespace Effects
namespace DefaultsD

/-- The absent flexible variables completion binds. -/
abbrev absent (pr : Problem) (P : Pkg) : List (Nat × VSort) :=
  pr.flex.filter fun vs => !boundAt P vs

/-- A type hole of the completed package is a type hole of the input or
the fresh hole of the `i`-th absent variable, of type sort. -/
theorem type_src (pr : Problem) (P : Pkg) (n : Nat)
    (h : typeHoleCount n (complete pr P) ≠ 0) :
    typeHoleCount n P ≠ 0 ∨
      ∃ i v, (absent pr P)[i]? = some (v, .type) ∧ n = nextHole P + i := by
  obtain ⟨eT, eR⟩ := complete_maps pr P
  unfold typeHoleCount at h; rw [eT, eR] at h
  by_cases h1 : (P.types ++ freshT (nextHole P)
      (pr.flex.filter fun vs => !boundAt P vs)).foldr
      (fun b acc => typeHoleCount.ty n b.2 + acc) 0 = 0
  · by_cases h2 : (P.rows ++ freshR (nextHole P)
        (pr.flex.filter fun vs => !boundAt P vs)).foldr
        (fun b acc => typeHoleCount.fields n b.2 + acc) 0 = 0
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 (by omega :
        (complete pr P).effects.foldr
          (fun b acc => typeHoleCount.row n b.2 + acc) 0 ≠ 0)
      rcases complete_effects pr P b hb with ⟨e, he, e2⟩ | ⟨k, e2⟩
      · refine .inl fun h0 => ?_
        have := (sum_ne (fun b : Nat × HRow => typeHoleCount.row n b.2)
          _).2 ⟨e, he, (e2 ▸ hb' : typeHoleCount.row n e.2 ≠ 0)⟩
        unfold typeHoleCount at h0; omega
      · simp [e2, typeHoleCount.row, foldRow, foldLabs] at hb'
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h2
      rcases List.mem_append.1 hb with hb | hb
      · refine .inl fun h0 => ?_
        have := (sum_ne (fun b : Nat × RecRow =>
          typeHoleCount.fields n b.2) _).2 ⟨b, hb, hb'⟩
        unfold typeHoleCount at h0; omega
      · obtain ⟨i, -, e2⟩ := mem_freshR hb
        simp [e2, typeHoleCount.fields] at hb'
  · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h1
    rcases List.mem_append.1 hb with hb | hb
    · refine .inl fun h0 => ?_
      have := (sum_ne (fun b : Nat × HTy => typeHoleCount.ty n b.2)
        _).2 ⟨b, hb, hb'⟩
      unfold typeHoleCount at h0; omega
    · obtain ⟨i, e1, e2⟩ := mem_freshT hb
      simp only [e2, typeHoleCount.ty, foldTy, tvHit] at hb'
      split at hb'
      · next e => exact .inr ⟨i, b.1, e1, by injection e with e; omega⟩
      · simp at hb'

/-- A record-row hole of the completed package, at any depth, is one of
the input or the fresh hole of the `i`-th absent variable, of row sort.
Completion's fresh type images are holes and its new effect images
rigid rows, so neither adds a record tail. -/
theorem row_src (pr : Problem) (P : Pkg) (n : Nat)
    (h : rowHoleCount n (complete pr P) ≠ 0) :
    rowHoleCount n P ≠ 0 ∨
      ∃ i v, (absent pr P)[i]? = some (v, .row) ∧ n = nextHole P + i := by
  obtain ⟨eT, eR⟩ := complete_maps pr P
  unfold rowHoleCount at h; rw [eT, eR] at h
  by_cases h1 : (P.types ++ freshT (nextHole P)
      (pr.flex.filter fun vs => !boundAt P vs)).foldr
      (fun b acc => rowHoleCount.ty n b.2 + acc) 0 = 0
  · by_cases h2 : (P.rows ++ freshR (nextHole P)
        (pr.flex.filter fun vs => !boundAt P vs)).foldr
        (fun b acc => rowHoleCount.ty n b.2.ty + acc) 0 = 0
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 (by omega :
        (complete pr P).effects.foldr
          (fun b acc => rowHoleCount.row n b.2 + acc) 0 ≠ 0)
      rcases complete_effects pr P b hb with ⟨e, he, e2⟩ | ⟨k, e2⟩
      · refine .inl fun h0 => ?_
        have := (sum_ne (fun b : Nat × HRow => rowHoleCount.row n b.2)
          _).2 ⟨e, he, (e2 ▸ hb' : rowHoleCount.row n e.2 ≠ 0)⟩
        unfold rowHoleCount at h0; omega
      · simp [e2, rowHoleCount.row, foldRow, foldLabs] at hb'
    · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h2
      rcases List.mem_append.1 hb with hb | hb
      · refine .inl fun h0 => ?_
        have := (sum_ne (fun b : Nat × RecRow =>
          rowHoleCount.ty n b.2.ty) _).2 ⟨b, hb, hb'⟩
        unfold rowHoleCount at h0; omega
      · obtain ⟨i, e1, e2⟩ := mem_freshR hb
        simp only [e2, rowHoleCount.ty, RecRow.ty, foldTy, foldFields,
          List.foldr_cons, List.foldr_nil, tvHit] at hb'
        split at hb'
        · next e => exact .inr ⟨i, b.1, e1, by injection e with e; omega⟩
        · simp at hb'
  · obtain ⟨b, hb, hb'⟩ := (sum_ne _ _).1 h1
    rcases List.mem_append.1 hb with hb | hb
    · refine .inl fun h0 => ?_
      have := (sum_ne (fun b : Nat × HTy => rowHoleCount.ty n b.2)
        _).2 ⟨b, hb, hb'⟩
      unfold rowHoleCount at h0; omega
    · obtain ⟨i, -, e2⟩ := mem_freshT hb
      simp [e2, rowHoleCount.ty, foldTy] at hb'

end DefaultsD

open DefaultsD in
/-- J5: after completion no hole number is both a type hole and a
record-row hole, given I3's two-sort check on the input. -/
theorem J5_holds : J5 := by
  intro pr P hP n hT
  refine Decidable.byContradiction fun hR => ?_
  rcases type_src pr P n hT with h1 | ⟨i, v, e1, n1⟩ <;>
    rcases row_src pr P n hR with h2 | ⟨j, w, e2, n2⟩
  · exact h2 (hP n h1)
  · have := type_below n P h1; omega
  · have := row_below n P h2; omega
  · have : i = j := by omega
    subst this; rw [e1] at e2; simp at e2

end Effects
