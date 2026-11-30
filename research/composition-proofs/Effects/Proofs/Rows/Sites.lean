/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
R6's R_key part (the site table and the instances at ClauseIntoC and
AtInstalledC), F1 (Install's framing restated), and the refutations
R-dir, R4-R and R3-R's R_key part, each by kernel `decide` on one
counterexample.
-/
import Effects.Proofs.Rows.SubB
import Effects.Proofs.Rows.Marks

namespace Effects

open RowsB

namespace RowsB

/-- R_key is a key-respecting PER (key equality itself). -/
theorem keyPER_key : KeyPER keyW R_key :=
  ⟨fun _ _ h => h.symm, fun _ _ _ h1 h2 => h1.trans h2, fun _ _ h => h⟩

/-- R_key is reflexive on every row. -/
theorem reflOn_key (x : ERow) : ReflOn R_key x := fun _ _ => rfl

end RowsB

/-- R6's R_key part: the site table's readings; R_key a key-respecting
PER; edgeW and ⊤ preorders; the instances at ClauseIntoC (R4 at
(R_key, edgeW)) and AtInstalledC (R2 at (R_key, edgeW), tail unread). -/
theorem R6_key_holds : R6_key := by
  refine ⟨by decide, rfl, rfl, rfl, rfl, rfl, rfl, keyPER_key,
    edgePre_edgeW, ⟨fun _ => trivial, fun _ _ _ _ _ => trivial⟩, ?_⟩
  intro site hs s ρ
  simp only [keySites, List.mem_cons, List.not_mem_nil, or_false] at hs
  rcases hs with rfl | rfl
  · show R6Hyp false s ρ → R4At R_key edgeW s ρ
    intro hyp r ht
    have h4 := R4_holds _ _ keyW R_key edgeW s ρ r keyPER_key
      (reflOn_key s) (reflOn_key ρ) hyp.1 hyp.2.1 ht
    exact ⟨h4.1, h4.2 edgePre_edgeW⟩
  · show R6Hyp false s ρ → R2At R_key edgeW false s ρ
    intro hyp htail
    exact R2_holds _ _ keyW R_key edgeW false s ρ keyPER_key
      (reflOn_key s) (reflOn_key ρ) hyp.1 hyp.2.1 htail

/-- F1: Install's framing is the handler's mark below the frame; both
rows keyed with every C label partnered; every partner's mark below the
frame; a rigid C tail ending ρ with M below the frame. The per-label
condition splits into the partner's presence and the matched pairs. -/
theorem F1_holds : F1 := by
  intro f own C ρ
  constructor
  · rintro ⟨h1, hwc, hwr, hp, ht⟩
    refine ⟨h1, ⟨hwc, hwr, fun p hp' => (hp p hp').1⟩, ?_, ?_⟩
    · intro p hp'
      exact (hp _ (mem_edges.mp hp')).2 p.2 (by simp)
    · intro r hr
      exact ht r (by simp [hr, Tail.rigidOf])
  · rintro ⟨h1, ⟨hwc, hwr, hp⟩, he, ht⟩
    refine ⟨h1, hwc, hwr, fun p hp' => ⟨hp p hp', ?_⟩, ?_⟩
    · intro b hb
      simp only [Option.mem_toList] at hb
      have : (p.1, b) ∈ Edges keyW C ρ := by
        apply mem_edges.mpr
        have hp2 : p = (p.1, some b) := by rw [← hb]
        rwa [← hp2]
      exact he _ this
    · intro r hr
      exact ht r (rigidOf_mem hr)

/-- R-dir, refuted: ⟨Log^M⟩ into ⟨Log^N⟩ is accepted (edge N ⊑ M) at the
call reading, but pairing by R_full refuses it (M and N differ). -/
theorem R_dir_refuted_holds : R_dir_refuted := by
  intro h
  have := (h ⟨[⟨logE, [], .m⟩], .closed⟩ ⟨[⟨logE, [], .n⟩], .closed⟩).mp
    (by decide)
  revert this
  decide

/-- R4-R, refuted (p1): ⟨ϱ⟩ into ⟨Log | ϱ⟩ passes statements 3.4's
counts-at-least rule, and E2Row refuses it. -/
theorem R4_R_refuted_holds : R4_R_refuted := by
  intro h
  have := (h ⟨[], .rigid 0⟩ ⟨[⟨logE, [], .n⟩], .rigid 0⟩).mp (by decide)
  revert this
  decide

/-- R3-R at bareEdge (R_key, edgeW), refuted: ⟨Log^N, Log^M⟩ ≤
⟨Log^M, Log^N⟩ by the unconditional swap, but E2Row refuses at the
first edge (M ⊑ N fails). No D3 is needed: R_key is key equality. -/
theorem R3_R_key_refuted_holds : R3_R_key_refuted := by
  intro h
  let s : ERow := ⟨[⟨logE, [], .n⟩, ⟨logE, [], .m⟩], .closed⟩
  let ρ : ERow := ⟨[⟨logE, [], .m⟩, ⟨logE, [], .n⟩], .closed⟩
  have := (h s ρ keyPER_key edgePre_edgeW (reflOn_key s) (reflOn_key ρ)
    (by decide) (by decide)).mpr SubBU.swap
  revert this
  decide

end Effects
