/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Generic rows (dossier §2 "Rows, generic"): labels of any type `A` with
a partial key, the code's grouped row equality (Handler.purs `rowEqual`)
and consumption (Consume.purs `consumed`) over arbitrary pair relations,
and the reference relations Eqv (L05 Fig. 1, adapted) and SubB (BPPS18
Fig. 4, adapted). Keys are `Option` (D-d): `none` is a keyless label,
which the code refuses.
-/

namespace Effects

/-- A row tail after completion and settling (D-c): closed or a rigid
row variable. `Maybe PTail` with no hole left
(Domain/Verdict/EffectPackage/Types.purs:45-47). -/
inductive Tail where
  | closed
  | rigid (r : Nat)
  deriving DecidableEq, Repr

/-- The rigid variable a tail ends in, if any. -/
def Tail.rigidOf : Tail → Option Nat
  | .closed => none
  | .rigid r => some r

/-- A row over labels `A` and tails `T`. `Row A` fixes completed tails;
rows with holes (`HTail`, Effects.Model.Holes) reuse the structure. -/
structure RowG (A : Type) (T : Type) where
  labels : List A
  tail : T

/-- A completed row (dossier §2 `Row`). -/
abbrev Row (A : Type) := RowG A Tail

section Generic

variable {A B K T : Type} [DecidableEq K]

/-- Every label of `x` has a key. -/
def WellKeyed (key : A → Option K) (x : RowG A T) : Prop :=
  ∀ a ∈ x.labels, (key a).isSome = true

/-- `R` is reflexive on every label of `x`. -/
def ReflOn (R : A → A → Prop) (x : RowG A T) : Prop :=
  ∀ a ∈ x.labels, R a a

/-- A partial equivalence relation that respects keys. -/
structure KeyPER (key : A → Option K) (R : A → A → Prop) : Prop where
  symm : ∀ a b, R a b → R b a
  trans : ∀ a b c, R a b → R b c → R a c
  keys : ∀ a b, R a b → key a = key b

/-- `Edge` is a preorder. -/
structure EdgePre (Edge : A → A → Prop) : Prop where
  refl : ∀ a, Edge a a
  trans : ∀ a b c, Edge a b → Edge b c → Edge a c

/-- `Edge` is invariant under `R` on both sides. -/
def EdgeResp (R Edge : A → A → Prop) : Prop :=
  ∀ a a' b b', R a a' → R b b' → (Edge a b ↔ Edge a' b')

/-- The labels of `l` with key `k`, in row order (Rows.purs:33-42:
`fromFoldableWith (flip append)` keeps row order within a key). -/
def group (key : A → Option K) (l : List A) (k : K) : List A :=
  l.filter fun a => decide (key a = some k)

/-- The keys of `l` with repetitions; the code's `nub` order is a
reporting order only (Handler.purs:111, Consume.purs:159-160). -/
def keysOf (key : A → Option K) (l : List A) : List K :=
  l.filterMap key

/-- Equal lengths, then `R` on the r-th with the r-th (Handler.purs
`keyEqual`, lines 113-121). -/
def Pairwise2 (R : A → B → Prop) (l : List A) (l' : List B) : Prop :=
  l.length = l'.length ∧ ∀ p ∈ l.zip l', R p.1 p.2

/-- Handler.purs `rowEqual` (lines 102-111) with sides of possibly
different label types: both rows grouped (a keyless label refuses,
line 104); for each key of the left row, equal counts and `R` rank by
rank; every key of the right row is a key of the left (line 108);
tails equal (line 109). The heterogeneous form lets Effects.Model.Equal
pass the left labels with their comparison closures, as the code's
`Compare` argument does. -/
def RowEqualH (keyL : A → Option K) (keyR : B → Option K)
    (R : A → B → Prop) (x : RowG A T) (y : RowG B T) : Prop :=
  WellKeyed keyL x ∧ WellKeyed keyR y ∧
  (∀ k ∈ keysOf keyL x.labels,
    Pairwise2 R (group keyL x.labels k) (group keyR y.labels k)) ∧
  (∀ k ∈ keysOf keyR y.labels, k ∈ keysOf keyL x.labels) ∧
  x.tail = y.tail

/-- Row equality over one label type (dossier §2 `RowEqual`). -/
def RowEqual (key : A → Option K) (R : A → A → Prop)
    (x y : Row A) : Prop :=
  RowEqualH key key R x y

/-- Each label of `s` in order, with its partner by key and rank: the
r-th label of its key in `s` takes the r-th label of that key in `ρ`
(Consume.purs `paired`, lines 121-126; Sites.purs `outer`, 194-198).
`seen` holds the keys already passed. A keyless label gets no partner;
the callers refuse such a row first. -/
def partnersGo (key : A → Option K) (ρ : List A) :
    List K → List A → List (A × Option A)
  | _, [] => []
  | seen, a :: rest =>
    match key a with
    | none => (a, none) :: partnersGo key ρ seen rest
    | some k =>
      (a, (group key ρ k)[seen.count k]?) :: partnersGo key ρ (k :: seen) rest

/-- `s`'s labels with their rank partners in `ρ`. -/
def partners (key : A → Option K) (s ρ : RowG A T) : List (A × Option A) :=
  partnersGo key ρ.labels [] s.labels

/-- The matched pairs (r-th κ of s, r-th κ of ρ), in `s` order. -/
def Edges (key : A → Option K) (s ρ : RowG A T) : List (A × A) :=
  (partners key s ρ).filterMap fun p => p.2.map fun b => (p.1, b)

/-- `Edge` holds on every matched pair. -/
def EdgesHold (key : A → Option K) (Edge : A → A → Prop)
    (s ρ : RowG A T) : Prop :=
  ∀ p ∈ Edges key s ρ, Edge p.1 p.2

/-- A label's partner exists, and `R` and `Edge` hold on the pair
(Consume.purs:127-134: `check true`, arguments, edge). -/
def PartnerOK (R Edge : A → A → Prop) (p : A × Option A) : Prop :=
  p.2.isSome = true ∧ ∀ b ∈ p.2.toList, R p.1 b ∧ Edge p.1 b

/-- How many labels of `l` have key `k`. -/
def countKey (key : A → Option K) (l : List A) (k : K) : Nat :=
  (group key l k).length

/-- Consume.purs `consumed` (lines 89-111) over a pair relation `R`
(the arguments condition) and `Edge` (the mark edge, ρ's partner ⊑ s's
label): both sides keyed (lines 91-100), every s label's partner with
`R` and `Edge` (105-106, 121-134); then, if the tail is read and s ends
in a rigid ϱ, ρ ends in ϱ (103, 149-150) and each key of ρ occurs in ρ
as often as in s (Definition 4.2, 104, 155-164: ρ's keys only). With
`useTail` false the source is read closed (94-96). -/
def E2Row (key : A → Option K) (R Edge : A → A → Prop) (useTail : Bool)
    (s ρ : Row A) : Prop :=
  WellKeyed key s ∧ WellKeyed key ρ ∧
  (∀ p ∈ partners key s ρ, PartnerOK R Edge p) ∧
  (useTail = true → ∀ r ∈ s.tail.rigidOf.toList,
    ρ.tail = .rigid r ∧
    ∀ k ∈ keysOf key ρ.labels,
      countKey key ρ.labels k = countKey key s.labels k)

/-- E2Row with statements 3.4's withdrawn rigid rule (ρ ends in ϱ,
counts at least), the variant R4-R refutes. -/
def E2RowGe (key : A → Option K) (R Edge : A → A → Prop) (useTail : Bool)
    (s ρ : Row A) : Prop :=
  WellKeyed key s ∧ WellKeyed key ρ ∧
  (∀ p ∈ partners key s ρ, PartnerOK R Edge p) ∧
  (useTail = true → ∀ r ∈ s.tail.rigidOf.toList,
    ρ.tail = .rigid r ∧
    ∀ k ∈ keysOf key ρ.labels,
      countKey key s.labels k ≤ countKey key ρ.labels k)

end Generic

end Effects
