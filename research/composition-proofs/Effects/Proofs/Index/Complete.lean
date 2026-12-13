/-
Completion on tries (statements round 3, records, Part 2 (b)).

Proves IDX3: `completeI pr I` agrees with the model's
`complete pr (toPkg I)` on all four lookups. The invariant is that a
trie index and a package agree on every key of all four maps
(`Ix.IdxAgree`). Insert-if-absent keeps it across the model's append
(first match wins), overwrite keeps it across the model's prepend, the
hole counter advances once per listed variable on both sides, and
`forceAll` reads its sources from the input on both sides.
-/
import Effects.Proofs.Index.Trie

namespace Effects

namespace Ix

/-- A trie index and a package agree on every key of all four maps. -/
def IdxAgree (I : Idx) (P : Pkg) : Prop :=
  ∀ k, I.types.find k = P.types.lookup k ∧ I.rows.find k = P.rows.lookup k ∧
    I.effects.find k = P.effects.lookup k ∧ I.marks.find k = P.marks.lookup k

/-- An index agrees with its own package (IDX1 on each map). -/
theorem idxAgree_toPkg (I : Idx) : IdxAgree I (toPkg I) := fun k =>
  ⟨(NT.lookup_toList _ k).symm, (NT.lookup_toList _ k).symm,
    (NT.lookup_toList _ k).symm, (NT.lookup_toList _ k).symm⟩

/-- Looking up in a one-binding list. -/
theorem lookup_single {β : Type} (v : Nat) (a : β) (j : Nat) :
    [(v, a)].lookup j = if j = v then some a else none := by
  by_cases h : j = v
  · simp [List.lookup, h]
  · have h' : (j == v) = false := by simp [h]
    simp [List.lookup, h, h']

/-- Insert-if-absent on a trie matches appending to a list that it
agrees with, since the list's lookup takes the first match. -/
theorem find_insertIfAbsent_append {β : Type} (t : NT β) (l : List (Nat × β))
    (h : ∀ k, t.find k = l.lookup k) (v : Nat) (a : β) (j : Nat) :
    (t.insertIfAbsent v a).find j = (l ++ [(v, a)]).lookup j := by
  rw [NT.find_insertIfAbsent, lookup_append, lookup_single]
  by_cases hj : j = v
  · subst hj; simp [h]
  · simp [hj, h]

/-- `bindFromI` matches `bindFrom` from agreeing starts, with the same
hole counter. -/
theorem bindFrom_agree :
    ∀ (vs : List (Nat × VSort)) (n : Nat) (I : Idx) (P : Pkg),
      IdxAgree I P → IdxAgree (bindFromI I n vs) (bindFrom P n vs)
  | [], _, _, _, h => h
  | (v, .type) :: rest, n, I, P, h => by
      simp only [bindFromI, bindFrom]
      apply bindFrom_agree rest (n + 1)
      intro k
      exact ⟨find_insertIfAbsent_append _ _ (fun k => (h k).1) v _ k, (h k).2⟩
  | (v, .row) :: rest, n, I, P, h => by
      simp only [bindFromI, bindFrom]
      apply bindFrom_agree rest (n + 1)
      intro k
      exact ⟨(h k).1, find_insertIfAbsent_append _ _ (fun k => (h k).2.1) v _ k,
        (h k).2.2⟩

/-- A forced tail's source read through the trie reader of `I` is its
image in `toPkg I`. -/
theorem srcImageR_trie (I : Idx) (e : ESrc) :
    srcImageR (trieReader I) e = srcImage (toPkg I) e := by
  cases e with
  | rigid k => rfl
  | fresh n => exact (NT.lookup_toList I.effects n).symm

/-- `forceAllI`'s fold matches `forceAll`'s from agreeing effect maps:
overwrite on the trie, prepend on the list. -/
theorem foldl_step_agree (I : Idx) :
    ∀ (fs : List (Nat × ESrc)) (t : NT HRow) (l : List (Nat × HRow)),
      (∀ k, t.find k = l.lookup k) →
      ∀ k, (fs.foldl (forceAllI.step I) t).find k =
        (fs.foldl (forceAll.step (toPkg I)) l).lookup k
  | [], _, _, h => h
  | f :: rest, t, l, h => by
      simp only [List.foldl]
      apply foldl_step_agree I rest
      intro k
      simp only [forceAllI.step, forceAll.step, srcImageR_trie]
      cases srcImage (toPkg I) f.2 with
      | none => exact h k
      | some img =>
        simp only [NT.find_insert]
        by_cases hk : k = f.1
        · subst hk; simp [List.lookup]
        · have hk' : (k == f.1) = false := by simp [hk]
          simp [List.lookup, hk, hk', h k]

/-- `forceAllI` with input `I` matches `forceAll` with input `toPkg I`
from agreeing starts. -/
theorem forceAll_agree (pr : Problem) (I J : Idx) (P : Pkg) (h : IdxAgree J P) :
    IdxAgree (forceAllI pr I J) (forceAll pr (toPkg I) P) := fun k =>
  ⟨(h k).1, (h k).2.1,
    foldl_step_agree I pr.forced J.effects P.effects (fun k => (h k).2.2.1) k,
    (h k).2.2.2⟩

/-- `boundAtI` on an index is `boundAt` on its package. -/
theorem boundAtI_toPkg (I : Idx) : boundAtI I = boundAt (toPkg I) := by
  funext vs
  obtain ⟨v, s⟩ := vs
  cases s <;> simp [boundAtI, boundAt, toPkg, NT.lookup_toList]

/-- Completion on tries agrees with the model's completion of the
index's package on every key of all four maps. -/
theorem completeI_agree (pr : Problem) (I : Idx) :
    IdxAgree (completeI pr I) (complete pr (toPkg I)) := by
  unfold completeI complete freshHoles
  rw [boundAtI_toPkg]
  exact forceAll_agree pr I _ _ (bindFrom_agree _ _ _ _ (idxAgree_toPkg I))

end Ix

/-- IDX3: completion on tries agrees with the model's completion of the
element's package on all four lookups. -/
theorem IDX3_holds : IDX3 := fun pr I k => Ix.completeI_agree pr I k

end Effects
