/-
The one-time completion check and the chunked checks (statements round
3, records, Part 2 (b)).

Proves CC: when the kernel decides `idxBEq (completeI pr I) Icu`, the
trie reader of `Icu` reads every obligation as the model reads it on
`complete pr (toPkg I)` (IDX3, then IDX2 and IDX0). Proves CH: on that
index an element's status from its chunks is the model's status of the
whole reading, whatever the chunk boundaries, and a status other than
`some false` gives W3 for the element.
-/
import Effects.Proofs.Index.Read
import Effects.Proofs.Index.Complete
import Effects.Proofs.Index.BEq

namespace Effects

namespace Ix

/-- When `idxBEq (completeI pr I) Icu` holds, the trie reader of `Icu`
is the list reader of the model's completion. -/
theorem trieReader_checked (pr : Problem) (I Icu : Idx)
    (h : idxBEq (completeI pr I) Icu = true) :
    trieReader Icu = listReader (complete pr (toPkg I)) := by
  rw [← idxBEq_sound _ _ h]
  have ha := completeI_agree pr I
  exact reader_ext _ _ (fun k => (ha k).1) (fun k => (ha k).2.1)
    (fun k => (ha k).2.2.1) (fun k => (ha k).2.2.2)

/-- Deciding `Written` is checking `wrObl` on every obligation. -/
theorem decide_written (os : List Obl) : decide (Written os) = os.all wrObl := by
  apply Bool.eq_iff_iff.mpr
  rw [decide_eq_true_iff, List.all_eq_true]
  rfl

/-- Reading chunk by chunk and combining the chunk statuses is reading
the flattened list and taking its status (option-valued `mapM`
distributes over `flatten`). -/
theorem chunks_flatten {α β : Type} (g : α → Option β) (w : β → Bool) :
    ∀ cs : List (List α),
      (cs.mapM fun (c : List α) => (c.mapM g).map (·.all w)).map (·.all id) =
        (cs.flatten.mapM g).map (·.all w)
  | [] => rfl
  | c :: rest => by
      have ih := chunks_flatten g w rest
      simp only [List.mapM_cons, List.flatten_cons, List.mapM_append]
      cases h1 : c.mapM g <;>
        cases h2 : rest.mapM (fun (c : List α) => (c.mapM g).map (·.all w)) <;>
        cases h3 : rest.flatten.mapM g <;> simp_all [List.all_append]

end Ix

/-- CC: when the kernel decides that completion on the element's index
equals the emitted completed index `Icu`, the trie reader of `Icu`
reads every obligation as the model reads it on the completed package. -/
theorem CC_holds : CC := by
  intro pr I Icu ms h
  rw [Ix.trieReader_checked pr I Icu h]
  exact IDX0_holds _ ms

/-- CH: on the checked completed index the element's status from its
chunks is the model's status of the whole reading, and a status other
than `some false` gives W3 for the element. -/
theorem CH_holds : CH := by
  intro pr I Icu cs h
  have ha : elemStatus (trieReader Icu) cs =
      (oblsOf (complete pr (toPkg I)) cs.flatten).map (fun os => decide (Written os)) := by
    rw [Ix.trieReader_checked pr I Icu h]
    have hc : chunkStatus (listReader (complete pr (toPkg I))) =
        fun c => (c.mapM (oblOf (complete pr (toPkg I)))).map (·.all wrObl) := by
      funext c
      simp only [chunkStatus]
      rw [IDX0_holds (complete pr (toPkg I)) c]
      rfl
    simp only [elemStatus, hc, Ix.decide_written]
    exact Ix.chunks_flatten _ _ cs
  refine ⟨ha, fun hs => ?_⟩
  intro c hc os hos
  simp only [List.mem_singleton] at hc
  subst hc
  rw [ha, hos] at hs
  simp only [Option.map_some, ne_eq, Option.some.injEq] at hs
  exact of_decide_eq_true (by cases hd : decide (Written os) <;> simp_all)

end Effects
