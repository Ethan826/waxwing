/-
The W3 gate's link from one element's kernel checks to `W3` on it
(fast-checker review 2026-12-13, items (a), (c) and (d)): the package's
index is checked once (`indexes`), its completion once (`idxBEq`), and
each chunk of recorded obligations on its own. `w3_of_chunks` puts them
together for the package the compiler read back. Gate.lean puts
elements together. W3 stays EXPERIMENTALLY CHECKED, AWAITING PROOF:
these say nothing about programs outside the checked data.
-/
import Effects.Proofs.W3.Package
import Effects.Proofs.W3.Gate

namespace Effects.W3Gate

open Effects

/-- What `indexes` gives: `I` looks up as `P` does, and both packages
have the same next fresh hole. -/
theorem indexes_sound (P : Pkg) (I : Idx) (h : indexes P I = true) :
    Ix.IdxAgree I P ∧ nextHole P = nextHole (toPkg I) := by
  simp only [indexes, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨ht, hr⟩, he⟩, _⟩, hI⟩ := h
  have hI := Ix.idxBEq_sound _ _ hI
  subst hI
  refine ⟨fun k => ⟨find_trieOf _ k, find_trieOf _ k, find_trieOf _ k,
    find_trieOf _ k⟩, ?_⟩
  simp only [nextHole, toPkg]
  rw [fold_eq (fun b => tyHole1 b.2) _ _ ht (find_trieOf _),
    fold_eq (fun b => nextHole.recHole1 b.2) _ _ hr (find_trieOf _),
    fold_eq (fun b => nextHole.rowHole1 b.2) _ _ he (find_trieOf _)]

/-- Completion on `P`'s index looks up as the model's completion of `P`
itself. -/
theorem complete_agree (pr : Problem) (P : Pkg) (I : Idx)
    (h : indexes P I = true) :
    Ix.IdxAgree (completeI pr I) (complete pr P) := by
  obtain ⟨ha, hn⟩ := indexes_sound P I h
  have hs : srcImage (toPkg I) = srcImage P := by
    funext e
    cases e with
    | rigid k => rfl
    | fresh n => exact (NT.lookup_toList _ n).trans (ha n).2.2.1
  have hb : boundAtI I = boundAt P := by
    funext vs
    obtain ⟨v, s⟩ := vs
    cases s
    · simp only [boundAtI, boundAt, (ha v).1]
    · simp only [boundAtI, boundAt, (ha v).2.1]
  have hf : ∀ X, forceAll pr (toPkg I) X = forceAll pr P X := by
    intro X
    have : forceAll.step (toPkg I) = forceAll.step P := by
      funext effs f
      simp only [forceAll.step, hs]
    simp only [forceAll, this]
  unfold completeI complete freshHoles
  rw [hb, ← hn, ← hf]
  exact Ix.forceAll_agree pr I _ _ (Ix.bindFrom_agree _ _ _ _ ha)

/-- The read-back package and its index's package read every recorded
obligation alike after completion. -/
theorem oblsOf_readBack (pr : Problem) (P : Pkg) (I : Idx) (ms : List MObl)
    (h : indexes P I = true) :
    oblsOf (complete pr P) ms = oblsOf (complete pr (toPkg I)) ms := by
  have hp := complete_agree pr P I h
  have hi := Ix.completeI_agree pr I
  rw [← IDX0_holds, ← IDX0_holds]
  exact IDX2_holds _ _ ms (fun k => (hp k).1.symm.trans (hi k).1)
    (fun k => (hp k).2.1.symm.trans (hi k).2.1)
    (fun k => (hp k).2.2.1.symm.trans (hi k).2.2.1)
    (fun k => (hp k).2.2.2.symm.trans (hi k).2.2.2)

/-- W3 for an index's package is W3 for the read-back package. -/
theorem w3_readBack (pr : Problem) (P : Pkg) (I : Idx) (ms : List MObl)
    (h : indexes P I = true) (w : W3 [(pr, ms, toPkg I)]) :
    W3 [(pr, ms, P)] := by
  intro c hc os hos
  cases List.mem_singleton.mp hc
  exact w _ (List.mem_singleton.mpr rfl) os
    ((oblsOf_readBack pr P I ms h).symm.trans hos)

/-- Every chunk was checked: each is Written, or has an obligation with
no reading (outside the claim). -/
inductive Checked (R : Reader) : List (List MObl) → Prop
  | nil : Checked R []
  | written {c : List MObl} {cs : List (List MObl)}
      (h : chunkStatus R c = some true) (rest : Checked R cs) :
      Checked R (c :: cs)
  | unread {c : List MObl} {cs : List (List MObl)}
      (h : chunkStatus R c = none) (rest : Checked R cs) :
      Checked R (c :: cs)

/-- Checked chunks never make an element not Written. -/
theorem elemStatus_of_checked {R : Reader} {cs : List (List MObl)}
    (h : Checked R cs) : elemStatus R cs ≠ some false := by
  induction h with
  | nil => simp [elemStatus]
  | unread h _ _ => simp [elemStatus, h]
  | @written c cs h _ ih =>
      simp only [elemStatus, List.mapM_cons, h] at ih ⊢
      cases hm : cs.mapM (chunkStatus R) with
      | none => simp
      | some bs => simpa [hm] using ih

/-- W3 on one element, for the package the compiler read back, from its
index check, its completion check and its chunk checks. -/
theorem w3_of_chunks {pr : Problem} {P : Pkg} {I Icu : Idx}
    {cs : List (List MObl)} (hP : indexes P I = true)
    (hI : idxBEq (completeI pr I) Icu = true)
    (hc : Checked (trieReader Icu) cs) : W3 [(pr, cs.flatten, P)] :=
  w3_readBack pr P I _ hP
    ((CH_holds pr I Icu cs hI).2 (elemStatus_of_checked hc))

end Effects.W3Gate
