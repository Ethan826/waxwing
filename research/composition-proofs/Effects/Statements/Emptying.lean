/-
Part of the owner's statements interface for the effect-validator proof
dossier. Statements only, as `def … : Prop`; proofs live elsewhere and
are written against these names. Nothing here may be edited by a proof
agent.

Rule H′, statement HP4 (docs/plans/2026-12-27-hprime-statements.md,
approved by the author 2026-12-27): emptying one rigid effect-row
variable keeps a declaration's obligations true. HP4 says nothing about
runs, about uses in other declarations, or about H′ itself.
-/
import Effects.Model.Emptying

namespace Effects

/-- HP4. -/
def HP4 : Prop :=
  ∀ (ϱ : Nat) (fill : Nat → ERow) (os : List Obl),
    (∀ o ∈ os, EffHoleFree o) → Pass os fill →
    Pass (os.map (cutObl ϱ)) fill

/-- HP4 without `EffHoleFree`, the filling left as it was. -/
def HP4_holes : Prop :=
  ∀ (ϱ : Nat) (fill : Nat → ERow) (os : List Obl),
    Pass os fill → Pass (os.map (cutObl ϱ)) fill

/-- HP4-holes, refuted: two arrows with rows ⟨[], ϱ⟩ and ⟨[], hole h⟩, h
filled by ⟨[], ϱ⟩, are equal before and differ after. -/
def HP4_holes_refuted : Prop := ¬ HP4_holes

/-- HP4 with ϱ replaced by a closed row of one keyed label, which an
arbitrary caller may supply, in place of the empty row. -/
def HP4_label : Prop :=
  ∀ (ϱ : Nat) (a : HLab) (fill : Nat → ERow) (os : List Obl),
    (keyW ⟨a.ref, a.args.map (fillTy fill), a.mark⟩).isSome = true →
    (∀ o ∈ os, EffHoleFree o) → Pass os fill →
    Pass (os.map (putObl ϱ ⟨[a], .closed⟩)) fill

/-- HP4-label, refuted: an `atDefer` consumption of ⟨[], ϱ⟩ into
⟨[], closed⟩, whose reading ignores the tail. -/
def HP4_label_refuted : Prop := ¬ HP4_label

end Effects
