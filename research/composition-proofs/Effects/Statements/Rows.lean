/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3,
statements approved by the owner 2026-11-30). Statements only, as
`def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

§4.2, the generic row statements over any label type `A` and key type
`K` (agent B): R0, R1-per, R1-conj, R1-gen, R2, R3, R4 and R5's generic
part.
-/
import Effects.Model.RowRelations

namespace Effects

/-- R0. For every symmetric R, Eqv is an equivalence. -/
def R0 : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K) (R : A → A → Prop),
    (∀ a b, R a b → R b a) → Equivalence (Eqv key R)

/-- R1-per. RowEqual inherits R's laws on the labels it reads: (a)
reflexivity on a well-keyed row, (b) symmetry, (c) transitivity, each
from the law on the rows' own labels. -/
def R1_per : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K) (R : A → A → Prop),
    (∀ x : Row A, WellKeyed key x → ReflOn R x → RowEqual key R x x) ∧
    (∀ x y : Row A,
      (∀ a ∈ x.labels, ∀ b ∈ y.labels, R a b → R b a) →
      RowEqual key R x y → RowEqual key R y x) ∧
    (∀ x y z : Row A,
      (∀ a ∈ x.labels, ∀ b ∈ y.labels, ∀ c ∈ z.labels,
        R a b → R b c → R a c) →
      RowEqual key R x y → RowEqual key R y z → RowEqual key R x z)

/-- R1-conj. RowEqual under a conjunction of relations is the
conjunction of RowEquals (rank pairing fixes one matching). -/
def R1_conj : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K)
    (R S : A → A → Prop) (x y : Row A),
    RowEqual key (fun a b => R a b ∧ S a b) x y ↔
      RowEqual key R x y ∧ RowEqual key S x y

/-- R1-gen. For a key-respecting PER reflexive on both rows, the code's
row equality is well-keyedness plus Eqv. -/
def R1_gen : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K) (R : A → A → Prop)
    (x y : Row A),
    KeyPER key R → ReflOn R x → ReflOn R y →
    (RowEqual key R x y ↔ WellKeyed key x ∧ WellKeyed key y ∧ Eqv key R x y)

/-- R2. Consumption from a closed source, or with the tail unread, is
Eqv of the source extended by some row, plus the edges. -/
def R2 : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K)
    (R Edge : A → A → Prop) (useTail : Bool) (s ρ : Row A),
    KeyPER key R → ReflOn R s → ReflOn R ρ →
    WellKeyed key s → WellKeyed key ρ →
    (s.tail = .closed ∨ useTail = false) →
    (E2Row key R Edge useTail s ρ ↔
      (∃ ε : Row A, Eqv key R ⟨s.labels ++ ε.labels, ε.tail⟩ ρ) ∧
      EdgesHold key Edge s ρ)

/-- R4 (item 5). From a rigid source: (a) consumption is Eqv plus the
edges; (b) for a preorder Edge, so is SubB. -/
def R4 : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K)
    (R Edge : A → A → Prop) (s ρ : Row A) (r : Nat),
    KeyPER key R → ReflOn R s → ReflOn R ρ →
    WellKeyed key s → WellKeyed key ρ → s.tail = .rigid r →
    (E2Row key R Edge true s ρ ↔ Eqv key R s ρ ∧ EdgesHold key Edge s ρ) ∧
    (EdgePre Edge →
      (SubB key R Edge s ρ ↔ Eqv key R s ρ ∧ EdgesHold key Edge s ρ))

/-- R3. On completed rows, consumption with the tail read is SubB. -/
def R3 : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K)
    (R Edge : A → A → Prop) (s ρ : Row A),
    KeyPER key R → EdgePre Edge → ReflOn R s → ReflOn R ρ →
    WellKeyed key s → WellKeyed key ρ →
    (E2Row key R Edge true s ρ ↔ SubB key R Edge s ρ)

/-- R5, generic part. Eqv on both sides gives a bijection between the
matched pairs relating them componentwise by R (a permutation of the
new pairs, paired in order with the old), so the edges hold on one
side iff on the other. Its instance for R_full with edgeW is
`R5_full` (Effects.Statements.Types). -/
def R5_gen : Prop :=
  ∀ (A K : Type) [DecidableEq K] (key : A → Option K)
    (R Edge : A → A → Prop) (s s' ρ ρ' : Row A),
    KeyPER key R → EdgeResp R Edge →
    Eqv key R s s' → Eqv key R ρ ρ' →
    WellKeyed key s → WellKeyed key s' → WellKeyed key ρ → WellKeyed key ρ' →
    ReflOn R s → ReflOn R s' → ReflOn R ρ → ReflOn R ρ' →
    (∃ l : List (A × A), l.Perm (Edges key s' ρ') ∧
      Pairwise2 (fun p q => R p.1 q.1 ∧ R p.2 q.2) (Edges key s ρ) l) ∧
    (EdgesHold key Edge s ρ ↔ EdgesHold key Edge s' ρ')

end Effects
