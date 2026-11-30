/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
H1 (dropping labels and closing the tail of a source never loses an
acceptance) and the refutation H1-R.
-/
import Effects.Proofs.Rows.Consume

namespace Effects

open RowsB

namespace RowsB

variable {A K : Type} [DecidableEq K] {key : A → Option K}

/-- The partners of a prefix of the source are a prefix of the
partners of the whole source. -/
theorem pgo_append (ρ : List A) : ∀ (l l' : List A) (seen : List K),
    ∃ rest, partnersGo key ρ seen (l ++ l') =
      partnersGo key ρ seen l ++ rest
  | [], l', seen => ⟨partnersGo key ρ seen l', rfl⟩
  | a :: l, l', seen => by
    cases hk : key a with
    | none =>
      obtain ⟨rest, h⟩ := pgo_append ρ l l' seen
      exact ⟨rest, by simp only [List.cons_append, partnersGo, hk, h]⟩
    | some k =>
      obtain ⟨rest, h⟩ := pgo_append ρ l l' (k :: seen)
      exact ⟨rest, by simp only [List.cons_append, partnersGo, hk, h]⟩

/-- A pair of a prefix's partners is a pair of the whole source's. -/
theorem partners_sub {l l' : List A} {t t' : Tail} {ρ : Row A}
    {p : A × Option A} (h : p ∈ partners key (⟨l, t⟩ : Row A) ρ) :
    p ∈ partners key (⟨l ++ l', t'⟩ : Row A) ρ := by
  obtain ⟨rest, he⟩ := pgo_append (key := key) ρ.labels l l' []
  simp only [partners] at h ⊢
  rw [he]; exact List.mem_append_left _ h

omit [DecidableEq K] in
/-- A prefix of a well-keyed source is well keyed, whatever its tail. -/
theorem wk_sub {l l' : List A} {t t' : Tail}
    (h : WellKeyed key (⟨l ++ l', t⟩ : Row A)) :
    WellKeyed key (⟨l, t'⟩ : Row A) :=
  fun a ha => h a (List.mem_append_left _ ha)

end RowsB

/-- H1: dropping labels and closing the tail of a source never loses an
acceptance: (a) consumption, with the matched pairs a prefix; (b) Defer;
(c) Entry; (d) HandlerLit; (e) Install's framing. A closed tail makes
every rigid-tail condition vacuous, and a prefix of the source keeps
its partners. -/
theorem H1_holds : H1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro A K _ key R Edge useTail l l' t ρ
    refine ⟨?_, ?_⟩
    · rintro ⟨hw, hwr, hp, -⟩
      refine ⟨wk_sub hw, hwr, fun p hp' => hp p (partners_sub hp'), ?_⟩
      intro _ r hr
      simp [Tail.rigidOf] at hr
    · obtain ⟨rest, he⟩ := pgo_append (key := key) ρ.labels l l' []
      simp only [Edges, partners, he, List.filterMap_append]
      exact List.prefix_append _ _
  · rintro l l' t ⟨h1, -, h3⟩
    exact ⟨fun a ha => h1 a (List.mem_append_left _ ha), rfl,
      fun a ha => h3 a (List.mem_append_left _ ha)⟩
  · rintro l l' t ⟨h1, -⟩
    exact ⟨fun a ha => h1 a (List.mem_append_left _ ha), rfl⟩
  · rintro own l l' t (h | h)
    · refine Or.inl fun ha => h ?_
      simp only [aborts, Tail.rigidOf, Option.isSome_none, Bool.or_false,
        List.any_eq_true] at ha
      obtain ⟨a, ha, hf⟩ := ha
      simp only [aborts, List.any_eq_true, Bool.or_eq_true]
      exact Or.inl ⟨a, List.mem_append_left _ ha, hf⟩
    · exact Or.inr h
  · rintro f own l l' t ρ ⟨h1, hw, hwr, hp, -⟩
    refine ⟨h1, wk_sub hw, hwr, fun p hp' => hp p (partners_sub hp'), ?_⟩
    intro r hr
    simp [Tail.rigidOf] at hr

/-- H1-R, refuted: with l = [], l′ = [Fail(Int)] and a closed tail, the
big row aborts and the small one does not. -/
theorem H1_R_refuted_holds : H1_R_refuted := by
  intro h
  have := h [] [⟨.fail, [.base .int], .n⟩] .closed (by decide)
  revert this
  decide

end Effects
