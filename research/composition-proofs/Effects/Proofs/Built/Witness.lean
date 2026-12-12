/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): H5b. Reading a binding back at the sort it was made for gives
the image it was made from, and completion binds every flexible
variable in one of the two maps that `eraseSub` reads, so the witness
never falls back to a fresh `free` binding on a completed package.
-/
import Effects.Statements.Built
import Effects.Proofs.Defaults.Complete

namespace Effects
namespace BuiltH

open DefaultsD

/-- A binding made at a sort, read back at that sort, is its image. -/
theorem readB_bindingOf (s : VSort) (img : RT) : readB s (bindingOf s img) = img := by
  unfold bindingOf
  split <;> simp_all [readB]

/-- In a list with no key twice, a listed pair is what `lookup` finds. -/
theorem lookup_of_mem_nodup {β : Type} :
    ∀ {l : List (Nat × β)} {v : Nat} {s : β},
      (l.map (·.1)).Nodup → (v, s) ∈ l → l.lookup v = some s
  | [], _, _, _, h => nomatch h
  | (k, b) :: rest, v, s, hd, h => by
    simp only [List.map_cons, List.nodup_cons, List.mem_map] at hd
    rcases List.mem_cons.1 h with h | h
    · cases h; simp [List.lookup]
    · have hne : v ≠ k := fun e => hd.1 ⟨(v, s), h, e⟩
      have hb : (v == k) = false := by simpa using hne
      simp [List.lookup, hb, lookup_of_mem_nodup hd.2 h]

/-- A key of a list is found by `lookup`. -/
theorem lookup_isSome_of_mem {β : Type} :
    ∀ {l : List (Nat × β)} {v : Nat} {s : β}, (v, s) ∈ l → (l.lookup v).isSome
  | [], _, _, h => nomatch h
  | (k, b) :: rest, v, s, h => by
    unfold List.lookup
    cases e : (v == k) with
    | true => rfl
    | false =>
      rcases List.mem_cons.1 h with h | h
      · cases h; simp at e
      · exact lookup_isSome_of_mem h

/-- A type-sorted variable of `L` has a fresh type binding. -/
theorem freshT_isSome {L : List (Nat × VSort)} {v : Nat} :
    ∀ {k : Nat}, (v, .type) ∈ L → ((freshT k L).lookup v).isSome := by
  induction L with
  | nil => intro k h; nomatch h
  | cons p rest ih =>
    intro k h
    obtain ⟨u, s⟩ := p
    rcases List.mem_cons.1 h with h' | h'
    · cases h'; simp [freshT]
    · cases s with
      | row => exact ih h'
      | type =>
        simp only [freshT, List.lookup]
        split
        · rfl
        · exact ih h'

/-- A row-sorted variable of `L` has a fresh record-row binding. -/
theorem freshR_isSome {L : List (Nat × VSort)} {v : Nat} :
    ∀ {k : Nat}, (v, .row) ∈ L → ((freshR k L).lookup v).isSome := by
  induction L with
  | nil => intro k h; nomatch h
  | cons p rest ih =>
    intro k h
    obtain ⟨u, s⟩ := p
    rcases List.mem_cons.1 h with h' | h'
    · cases h'; simp [freshR]
    · cases s with
      | type => exact ih h'
      | row =>
        simp only [freshR, List.lookup]
        split
        · rfl
        · exact ih h'

/-- `eraseSub` finds a variable bound in either map. -/
theorem eraseSub_isSome (Q : Pkg) (v : Nat)
    (h : (Q.types.lookup v).isSome ∨ (Q.rows.lookup v).isSome) :
    (eraseSub Q v).isSome := by
  unfold eraseSub
  cases ht : Q.types.lookup v with
  | some _ => rfl
  | none =>
    rcases h with h | h
    · simp [ht] at h
    · simpa using h

/-- A lookup in an appended list is found if it is found in the
second part. -/
theorem lookup_append_isSome {β : Type} (A B : List (Nat × β)) (v : Nat)
    (h : (B.lookup v).isSome) : ((A ++ B).lookup v).isSome := by
  rw [List.lookup_append]
  cases A.lookup v <;> simp [h]

/-- A lookup in an appended list is found if it is found in the first
part. -/
theorem lookup_append_isSome' {β : Type} (A B : List (Nat × β)) (v : Nat)
    (h : (A.lookup v).isSome) : ((A ++ B).lookup v).isSome := by
  rw [List.lookup_append]
  cases e : A.lookup v <;> simp_all

/-- Completion binds every flexible variable, in one map or the other:
its erasure has an image. -/
theorem complete_eraseSub_isSome (pr : Problem) (P : Pkg) {v : Nat} {s : VSort}
    (h : (v, s) ∈ pr.flex) : (eraseSub (complete pr P) v).isSome := by
  apply eraseSub_isSome
  obtain ⟨ht, hr⟩ := complete_maps pr P
  rw [ht, hr]
  cases hb : boundAt P (v, s)
  · have hm : (v, s) ∈ pr.flex.filter fun vs => !boundAt P vs :=
      List.mem_filter.2 ⟨h, by simp [hb]⟩
    cases s
    · exact .inl (lookup_append_isSome _ _ _ (freshT_isSome hm))
    · exact .inr (lookup_append_isSome _ _ _ (freshR_isSome hm))
  · cases s
    · exact .inl (lookup_append_isSome' _ _ _ (by simpa [boundAt] using hb))
    · exact .inr (lookup_append_isSome' _ _ _ (by simpa [boundAt] using hb))

/-- The witness of a flexible variable, read back at the sort `lookup`
finds for it, is the completed package's erasure. -/
theorem witness_readB (pr : Problem) (P : Pkg) (v : Nat) (s : VSort)
    (hs : pr.flex.lookup v = some s) :
    (witnessSub pr (complete pr P) v).map (readB s) = eraseSub (complete pr P) v := by
  have hsome := complete_eraseSub_isSome pr P (lookup_mem' hs)
  unfold witnessSub
  rw [hs]
  cases e : eraseSub (complete pr P) v with
  | none => simp [e] at hsome
  | some img => simp [readB_bindingOf]

/-- H5b, with the hypotheses it uses: each flexible variable listed
once, and `v` listed at `s`. Sort separation is not needed. -/
theorem H5b_holds' (pr : Problem) (P : Pkg) (v : Nat) (s : VSort)
    (hd : (pr.flex.map (·.1)).Nodup) (hm : (v, s) ∈ pr.flex) :
    (witnessSub pr (complete pr P) v).map (readB s) = eraseSub (complete pr P) v :=
  witness_readB pr P v s (lookup_of_mem_nodup hd hm)

end BuiltH

/-- H5b holds: the witness, read back, is the completed package's
erasure, for every flexible variable, when each variable is listed once
in `pr.flex`. The hypothesis `FlexSortsApart`
is not used. -/
theorem H5b_holds : H5b := fun pr P v s hd hm _ => BuiltH.H5b_holds' pr P v s hd hm

end Effects
