/-
Proofs of statement HP4 and its two refuted neighbors
(Effects/Statements/Emptying.lean). With no effect hole, filling after
the cut is a cut on completed types and rows after filling
(Emptying/Fill); that cut keeps E1 (Emptying/Equal) and every site's
check (Emptying/Sites).
-/
import Effects.Proofs.Emptying.Fill
import Effects.Proofs.Emptying.Sites

namespace Effects

open _root_.Effects.Empty

/-- A sum of counts that is 0 has every count 0. -/
private theorem sum0 {α : Type} (f : α → Nat) : ∀ {l : List α},
    (l.map f).foldr (· + ·) 0 = 0 → ∀ a ∈ l, f a = 0
  | b :: l, h, a, ha => by
    simp only [List.map_cons, List.foldr_cons] at h
    obtain ⟨h1, h2⟩ := Nat.add_eq_zero_iff.mp h
    rcases List.mem_cons.mp ha with rfl | ha
    · exact h1
    · exact sum0 f h2 a ha

/-- Emptying ϱ keeps one hole-free obligation. -/
private theorem oblOK_cut (ϱ : Nat) (fill : Nat → ERow) (o : Obl)
    (h : EffHoleFree o) (hp : OblOK fill o) :
    OblOK fill (cutObl ϱ o) := by
  cases o with
  | equal x y =>
    have hx k := (Nat.add_eq_zero_iff.mp (h k)).1
    have hy k := (Nat.add_eq_zero_iff.mp (h k)).2
    simp only [cutObl, mapObl, OblOK, fillTy_cutTy ϱ fill x hx,
      fillTy_cutTy ϱ fill y hy]
    exact tyEq_cut ϱ hp
  | consume rd s ρ =>
    have hs k := (Nat.add_eq_zero_iff.mp (h k)).1
    have hρ k := (Nat.add_eq_zero_iff.mp (h k)).2
    simp only [cutObl, mapObl, OblOK, fillRow_cutRow ϱ fill s hs,
      fillRow_cutRow ϱ fill ρ hρ]
    exact consume_cut hp
  | handlerLit own cs =>
    intro c' hc
    obtain ⟨c, hm, rfl⟩ := List.mem_map.mp hc
    rw [fillRow_cutRow ϱ fill c fun k => sum0 (occRow k) (h k) c hm]
    exact handlerLit_cut (hp c hm)
  | install f t ρ =>
    have ht k := (Nat.add_eq_zero_iff.mp (h k)).1
    have hρ k := (Nat.add_eq_zero_iff.mp (h k)).2
    simp only [cutObl, mapObl, OblOK, fillTy_cutTy ϱ fill t ht,
      fillRow_cutRow ϱ fill ρ hρ]
    exact install_cut hp
  | defer d =>
    simp only [cutObl, mapObl, OblOK, fillRow_cutRow ϱ fill d h]
    exact defer_cut hp
  | entry r =>
    simp only [cutObl, mapObl, OblOK, fillRow_cutRow ϱ fill r h]
    exact entry_cut hp
  | failConcrete t =>
    simp only [cutObl, mapObl, OblOK, fillTy_cutTy ϱ fill t h]
    exact (congrArg Option.isSome
      (keyW_cut ϱ ⟨.fail, [fillTy fill t], .n⟩)).trans hp

/-- HP4 holds: emptying one rigid effect-row variable keeps hole-free
obligations true. -/
theorem HP4_holds : HP4 := by
  intro ϱ fill os hf hp o' ho
  obtain ⟨o, hm, rfl⟩ := List.mem_map.mp ho
  exact oblOK_cut ϱ fill o (hf o hm) (hp o hm)

/-- HP4-holes is false: the hole is filled by ⟨[], ϱ⟩ after the cut, so
the cut misses it, and two equal arrows become different. -/
theorem HP4_holes_refuted_holds : HP4_holes_refuted := by
  intro h
  have := h 0 (fun _ => ⟨[], .rigid 0⟩)
    [.equal (.arrow (.base .int) ⟨[], .rigid 0⟩ (.base .int))
      (.arrow (.base .int) ⟨[], .hole 0⟩ (.base .int))] (by decide)
  exact absurd this (by decide)

/-- HP4-label is false: a consumption that ignores its source's tail
passes at ⟨[], ϱ⟩ into the empty row, and fails once ϱ is a label. -/
theorem HP4_label_refuted_holds : HP4_label_refuted := by
  intro h
  have := h 0 ⟨.console, [], .n⟩ (fun _ => emptyRow)
    [.consume (siteReading .atDefer) ⟨[], .rigid 0⟩ ⟨[], .closed⟩]
    (by decide)
    (fun o ho k => by cases List.mem_singleton.mp ho; rfl) (by decide)
  exact absurd this (by decide)

end Effects
