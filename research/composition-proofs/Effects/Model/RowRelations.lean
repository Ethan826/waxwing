/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

The reference relations on rows (dossier §2): Eqv, adapted from L05
Fig. 1 (waxwing-papers/l05.txt:129-161), and SubB, adapted from BPPS18
Fig. 4 (waxwing-papers/bpps18.txt:409-422), with SubBU, BPPS18's
unconditional swap, for refutation R3-R. Also the decidability
instances §8's kernel `decide` checks need.
-/
import Effects.Model.Rows

namespace Effects

section Generic

variable {A B K T : Type} [DecidableEq K]

/-- Row equivalence adapted from L05 Fig. 1. `refl` is a rule on rows
(D-i: L05 has no eq-refl and derives reflexivity structurally); `head`
is eq-head with labels related by `R`; `swap` is eq-swap, adjacent
labels of different keys (`l05.txt:155-158`). With `Option` keys a
keyless label passes a keyed one (D-d). -/
inductive Eqv (key : A → Option K) (R : A → A → Prop) :
    Row A → Row A → Prop where
  | refl (x : Row A) : Eqv key R x x
  | trans {x y z : Row A} :
      Eqv key R x y → Eqv key R y z → Eqv key R x z
  | head {a b : A} {l l' : List A} {t t' : Tail} :
      R a b → Eqv key R ⟨l, t⟩ ⟨l', t'⟩ →
      Eqv key R ⟨a :: l, t⟩ ⟨b :: l', t'⟩
  | swap {a b : A} {l : List A} {t : Tail} :
      key a ≠ key b → Eqv key R ⟨a :: b :: l, t⟩ ⟨b :: a :: l, t⟩

/-- Row inclusion adapted from BPPS18 Fig. 4: refl, trans, the empty
closed row below any row, head congruence with `R` and the directional
`Edge` on the pair, and swap with L05's key condition. -/
inductive SubB (key : A → Option K) (R Edge : A → A → Prop) :
    Row A → Row A → Prop where
  | refl (x : Row A) : SubB key R Edge x x
  | trans {x y z : Row A} :
      SubB key R Edge x y → SubB key R Edge y z → SubB key R Edge x z
  | empty (ε : Row A) : SubB key R Edge ⟨[], .closed⟩ ε
  | head {a b : A} {l l' : List A} {t t' : Tail} :
      R a b → Edge a b → SubB key R Edge ⟨l, t⟩ ⟨l', t'⟩ →
      SubB key R Edge ⟨a :: l, t⟩ ⟨b :: l', t'⟩
  | swap {a b : A} {l : List A} {t : Tail} :
      key a ≠ key b → SubB key R Edge ⟨a :: b :: l, t⟩ ⟨b :: a :: l, t⟩

/-- SubB with BPPS18's unconditional swap (`bpps18.txt:411`), the
variant R3-R refutes. `key` is unused and kept so the two relations
take the same arguments. -/
inductive SubBU (key : A → Option K) (R Edge : A → A → Prop) :
    Row A → Row A → Prop where
  | refl (x : Row A) : SubBU key R Edge x x
  | trans {x y z : Row A} :
      SubBU key R Edge x y → SubBU key R Edge y z → SubBU key R Edge x z
  | empty (ε : Row A) : SubBU key R Edge ⟨[], .closed⟩ ε
  | head {a b : A} {l l' : List A} {t t' : Tail} :
      R a b → Edge a b → SubBU key R Edge ⟨l, t⟩ ⟨l', t'⟩ →
      SubBU key R Edge ⟨a :: l, t⟩ ⟨b :: l', t'⟩
  | swap {a b : A} {l : List A} {t : Tail} :
      SubBU key R Edge ⟨a :: b :: l, t⟩ ⟨b :: a :: l, t⟩

/-! Decidability, for §8's kernel `decide` against exported verdicts. -/

instance {key : A → Option K} {x : RowG A T} :
    Decidable (WellKeyed key x) :=
  inferInstanceAs (Decidable (∀ a ∈ x.labels, (key a).isSome = true))

instance {R : A → B → Prop} [∀ a b, Decidable (R a b)]
    {l : List A} {l' : List B} : Decidable (Pairwise2 R l l') :=
  inferInstanceAs (Decidable (_ ∧ ∀ p ∈ l.zip l', R p.1 p.2))

instance [DecidableEq T] {keyL : A → Option K} {keyR : B → Option K}
    {R : A → B → Prop} [∀ a b, Decidable (R a b)]
    {x : RowG A T} {y : RowG B T} :
    Decidable (RowEqualH keyL keyR R x y) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _ ∧ _))

instance {key : A → Option K} {R : A → A → Prop}
    [∀ a b, Decidable (R a b)] {x y : Row A} :
    Decidable (RowEqual key R x y) :=
  inferInstanceAs (Decidable (RowEqualH key key R x y))

instance {R Edge : A → A → Prop} [∀ a b, Decidable (R a b)]
    [∀ a b, Decidable (Edge a b)] {p : A × Option A} :
    Decidable (PartnerOK R Edge p) :=
  inferInstanceAs (Decidable (_ ∧ ∀ b ∈ p.2.toList, R p.1 b ∧ Edge p.1 b))

instance {key : A → Option K} {Edge : A → A → Prop}
    [∀ a b, Decidable (Edge a b)] {s ρ : RowG A T} :
    Decidable (EdgesHold key Edge s ρ) :=
  inferInstanceAs (Decidable (∀ p ∈ Edges key s ρ, Edge p.1 p.2))

instance {key : A → Option K} {R Edge : A → A → Prop}
    [∀ a b, Decidable (R a b)] [∀ a b, Decidable (Edge a b)]
    {useTail : Bool} {s ρ : Row A} :
    Decidable (E2Row key R Edge useTail s ρ) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

instance {key : A → Option K} {R Edge : A → A → Prop}
    [∀ a b, Decidable (R a b)] [∀ a b, Decidable (Edge a b)]
    {useTail : Bool} {s ρ : Row A} :
    Decidable (E2RowGe key R Edge useTail s ρ) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

end Generic

end Effects
