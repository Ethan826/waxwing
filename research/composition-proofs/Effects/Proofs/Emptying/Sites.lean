/-
For HP4: each site's check on completed rows survives the cut. A source
that ended in ϱ becomes closed, so its tail condition asks nothing; one
that ends in another rigid has a target the cut leaves alone.
-/
import Effects.Proofs.Emptying.Equal

namespace Effects.Empty

variable {ϱ : Nat}

/-- A tail still rigid after the cut was that rigid before, and any
tail equal to it is untouched. -/
private theorem cutEnd_rigid {t : Tail} {r : Nat}
    (h : r ∈ (cutEnd ϱ t).rigidOf.toList) :
    r ∈ t.rigidOf.toList ∧ cutEnd ϱ (.rigid r) = .rigid r := by
  cases t with
  | closed => simp [cutEnd, Tail.rigidOf] at h
  | rigid r' =>
    by_cases hr : r' = ϱ
    · simp [cutEnd, Tail.rigidOf, hr] at h
    · simp only [cutEnd, hr, ite_false, Tail.rigidOf, Option.toList_some,
        List.mem_singleton] at h
      subst h
      simp [Tail.rigidOf, cutEnd, hr]

/-- The cut of a keyed row is keyed. -/
private theorem wk_cut {x : ERow} (h : WellKeyed keyW x) :
    WellKeyed keyW (cutR ϱ x) := by
  simpa [WellKeyed, cutR, keyW_cut] using h

/-- The cut row's partners are the cuts of the row's partners. -/
private theorem partners_cut (s ρ : ERow) :
    partners keyW (cutR ϱ s) (cutR ϱ ρ) =
      (partners keyW s ρ).map fun p => (cutL ϱ p.1, p.2.map (cutL ϱ)) :=
  partnersGo_map (keyW_cut ϱ) ρ.labels s.labels []

/-- The cut keeps how often a key occurs. -/
private theorem count_cut (l : List Lab) (k : LabelKey) :
    countKey keyW (l.map (cutL ϱ)) k = countKey keyW l k := by
  simp [countKey, group_map (keyW_cut ϱ)]

/-- The cut keeps the arguments condition of a consumption. -/
private theorem pair_cut {b : Bool} {a c : Lab} (h : consumePair b a c) :
    consumePair b (cutL ϱ a) (cutL ϱ c) :=
  fun hb => tys_cut (fun _ _ _ hq => tyEq_cut ϱ hq) (h hb)

/-- The cut keeps the mark edge, which reads marks alone. -/
private theorem edge_cut {b : Bool} {a c : Lab} (h : consumeEdge b a c) :
    consumeEdge b (cutL ϱ a) (cutL ϱ c) := by
  cases b <;> exact h

/-- The cut keeps a consumption. -/
theorem consume_cut {rd : CReading} {s ρ : ERow} (h : ConsumeOK rd s ρ) :
    ConsumeOK rd (cutR ϱ s) (cutR ϱ ρ) := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  refine ⟨wk_cut h1, wk_cut h2, ?_, ?_⟩
  · intro p hp
    rw [partners_cut] at hp
    obtain ⟨⟨a, o⟩, hq, rfl⟩ := List.mem_map.mp hp
    obtain ⟨h5, h6⟩ := h3 _ hq
    cases o with
    | none => simp at h5
    | some b =>
      have := h6 b (by simp)
      refine ⟨rfl, fun c hc => ?_⟩
      simp only [Option.map_some, Option.toList_some,
        List.mem_singleton] at hc
      subst hc
      exact ⟨pair_cut this.1, edge_cut this.2⟩
  · intro hu r hr
    obtain ⟨hm, hc⟩ := cutEnd_rigid hr
    obtain ⟨h5, h6⟩ := h4 hu r hm
    refine ⟨(congrArg (cutEnd ϱ) h5).trans hc, fun k hk => ?_⟩
    simp only [cutR, keysOf_map (keyW_cut ϱ), count_cut] at hk ⊢
    exact h6 k hk

/-- The cut keeps a framed handler. -/
theorem framed_cut {f own : Term} {C ρ : ERow} (h : Framed f own C ρ) :
    Framed f own (cutR ϱ C) (cutR ϱ ρ) := by
  obtain ⟨h0, h1, h2, h3, h4⟩ := h
  refine ⟨h0, wk_cut h1, wk_cut h2, ?_, ?_⟩
  · intro p hp
    rw [partners_cut] at hp
    obtain ⟨⟨a, o⟩, hq, rfl⟩ := List.mem_map.mp hp
    obtain ⟨h5, h6⟩ := h3 _ hq
    cases o with
    | none => simp at h5
    | some b =>
      refine ⟨rfl, fun c hc => ?_⟩
      simp only [Option.map_some, Option.toList_some,
        List.mem_singleton] at hc
      subst hc
      exact h6 b (by simp)
  · intro r hr
    obtain ⟨hm, hc⟩ := cutEnd_rigid hr
    obtain ⟨h5, h6⟩ := h4 r hm
    exact ⟨(congrArg (cutEnd ϱ) h5).trans hc, h6⟩

/-- The cut keeps an install, whose clause row it cuts. -/
theorem install_cut {f : Term} {h : Ty} {ρ : ERow}
    (hi : InstallOK f h ρ) : InstallOK f (cutT ϱ h) (cutR ϱ ρ) := by
  cases h with
  | handler e as mk inf cl =>
    rw [cutT_handler]
    simp only [InstallOK, clauseRow_cut] at hi ⊢
    exact framed_cut hi
  | _ => exact hi.elim

/-- A row that aborts after the cut aborted before. -/
private theorem aborts_cut {c : ERow} (h : aborts (cutR ϱ c) = true) :
    aborts c = true := by
  obtain ⟨ls, t⟩ := c
  simp only [aborts, cutR, List.any_map, Bool.or_eq_true] at h ⊢
  refine h.imp id fun h => ?_
  cases t with
  | closed => exact h
  | rigid r => rfl

/-- The cut keeps a handler literal's check. -/
theorem handlerLit_cut {own : Term} {c : ERow} (h : HandlerLitOK own c) :
    HandlerLitOK own (cutR ϱ c) :=
  h.imp (fun hn ha => hn (aborts_cut ha)) id

/-- The cut keeps a defer's check. -/
theorem defer_cut {d : ERow} (h : DeferOK d) : DeferOK (cutR ϱ d) := by
  obtain ⟨ls, t⟩ := d
  obtain ⟨h1, h2, h3⟩ := h
  cases t with
  | rigid r => cases h2
  | closed =>
    refine ⟨?_, rfl, ?_⟩
    · intro a ha
      obtain ⟨b, hb, rfl⟩ := List.mem_map.mp ha
      exact h1 b hb
    · intro a ha hf
      obtain ⟨b, hb, rfl⟩ := List.mem_map.mp ha
      exact h3 b hb hf

/-- The cut keeps an entry's check. -/
theorem entry_cut {r : ERow} (h : EntryOK r) : EntryOK (cutR ϱ r) := by
  refine ⟨fun a ha => ?_, congrArg (cutEnd ϱ) h.2⟩
  obtain ⟨b, hb, rfl⟩ := List.mem_map.mp ha
  exact h.1 b hb

end Effects.Empty
