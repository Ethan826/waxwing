/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3,
statements approved by the owner 2026-11-30). Statements only, as
`def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

§4.3, V1, the empty-row default: H1-H5, H3b with its first step
`H3b_sourceOnly`, and the refutations H1-R and H3 (agents B and D). H4
and H5 are unresolved and not scheduled for proof; they are stated over
parameters standing for what has no model.
-/
import Effects.Model.Forcing

namespace Effects

/-- H1. Dropping labels and closing the tail of a source never loses an
acceptance: (a) consumption, with the matched pairs a prefix; (b)
Defer; (c) Entry; (d) HandlerLit; (e) Install's framing, C the source. -/
def H1 : Prop :=
  (∀ (A K : Type) [DecidableEq K] (key : A → Option K)
      (R Edge : A → A → Prop) (useTail : Bool) (l l' : List A) (t : Tail)
      (ρ : Row A),
    (E2Row key R Edge useTail ⟨l ++ l', t⟩ ρ →
      E2Row key R Edge useTail ⟨l, .closed⟩ ρ) ∧
    (Edges key (⟨l, .closed⟩ : Row A) ρ <+:
      Edges key (⟨l ++ l', t⟩ : Row A) ρ)) ∧
  (∀ (l l' : List Lab) (t : Tail),
    DeferOK ⟨l ++ l', t⟩ → DeferOK ⟨l, .closed⟩) ∧
  (∀ (l l' : List Lab) (t : Tail),
    EntryOK ⟨l ++ l', t⟩ → EntryOK ⟨l, .closed⟩) ∧
  (∀ (own : Term) (l l' : List Lab) (t : Tail),
    HandlerLitOK own ⟨l ++ l', t⟩ → HandlerLitOK own ⟨l, .closed⟩) ∧
  (∀ (f own : Term) (l l' : List Lab) (t : Tail) (ρ : ERow),
    Framed f own ⟨l ++ l', t⟩ ρ → Framed f own ⟨l, .closed⟩ ρ)

/-- The variant H1-R refutes: H1 (d) read as `aborts` being monotone. -/
def H1_R : Prop :=
  ∀ (l l' : List Lab) (t : Tail),
    aborts ⟨l ++ l', t⟩ = true → aborts ⟨l, .closed⟩ = true

/-- H1-R, refuted (l = [], l′ = [Fail(Int)], t closed). -/
def H1_R_refuted : Prop := ¬ H1_R

/-- H2. If every occurrence of hole `h` is a source occurrence, binding
`h` to ⟨⟩ loses no acceptance that binding it to `b` had. -/
def H2 : Prop :=
  ∀ (h : Nat) (os : List Obl) (fill : Nat → ERow) (b : ERow),
    SourceOnly h os → Pass os (upd fill h b) → Pass os (upd fill h emptyRow)

/-- The variant H3 refutes: ⟨⟩ never loses an acceptance, for any hole. -/
def H3 : Prop :=
  ∀ (h : Nat) (os : List Obl) (fill : Nat → ERow) (b : ERow),
    Pass os (upd fill h b) → Pass os (upd fill h emptyRow)

/-- H3, refuted (a target: ⟨Log⟩ into ⟨h⟩; an equality: ⟨h⟩ = ⟨Log⟩). -/
def H3_refuted : Prop := ¬ H3

/-- H3b's first step (owner ruling 2026-11-30): under completion's
forcing shape, SourceOnly on P_in survives forcing. Forcing renames a forced
hole only where record check 2 places it, so a source hole `h` gains
occurrences only at the top-level tail of an `AtInstalledC` source,
itself a source. -/
def H3b_sourceOnly : Prop :=
  ∀ (F : List (Nat × Nat)) (h : Nat) (os : List Obl),
    ForcedOK F os → SourceOnly h os → SourceOnly h (os.map (forceObl F))

/-- H3b (owner ruling 2026-11-30: a positive statement, derived from
H2 and `H3b_sourceOnly`; revisions 3.1-3.2 called it a refutation).
SourceOnly may be judged on P_in when the forcing has completion's
shape. The
restriction matters: under an arbitrary renaming, P_in's
`consume ⟨Log⟩ ⟨f⟩` with `F = [(f, h)]` has no occurrence of `h`, so
SourceOnly h holds, yet forcing makes `h` a target, where ⟨⟩ loses the
acceptance (Effects/Examples/Forcing.lean). -/
def H3b : Prop :=
  ∀ (F : List (Nat × Nat)) (h : Nat) (os : List Obl) (fill : Nat → ERow)
    (b : ERow),
    ForcedOK F os → SourceOnly h os →
    Pass (os.map (forceObl F)) (upd fill h b) →
    Pass (os.map (forceObl F)) (upd fill h emptyRow)

/-- H4, **unresolved, not scheduled for proof**: the honest read-back
leaves effect holes only in source positions. The read-back has no
model; `HonestReadBack` is the parameter for its obligation lists. -/
def H4 (HonestReadBack : List Obl → Prop) : Prop :=
  ∀ os, HonestReadBack os → ∀ h, SourceOnly h os

/-- H5, **unresolved, not scheduled for proof**: judging at defaults
(every effect hole ⟨⟩) judges what is built (effect rows erased before
Go). The built program's judgment has no model; `Built` is the
parameter. -/
def H5 (Built : List Obl → Prop) : Prop :=
  ∀ os, Pass os (fun _ => emptyRow) ↔ Built os

end Effects
