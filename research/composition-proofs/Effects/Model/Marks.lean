/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3,
statements approved 2026-11-30). Definitions and statements only; the
proofs live elsewhere. Nothing in Effects/Model or Effects/Statements
may be edited by a proof agent: a statement believed false is reported
with a counterexample, never changed.

Marks (dossier §2 "Marks", §4.1): mark terms, `holds` and `sameTerm` as
Term.purs computes them, and their two readings, over Bool valuations
and over any bounded join-semilattice.
-/

namespace Effects

/-- A rigid mark's name. The code uses `String`
(Domain/Verdict/EffectPackage/Types.purs:30); any type with decidable
equality serves, and `Nat` keeps examples short. -/
abbrev Rigid := Nat

/-- A mark term: `n` (cannot fail), `m` (may fail), or `j s`, the join
of the rigid marks in `s`. Types.purs:30 (`TermN | TermM | TermJ (Set
String)`). The list `s` is read as a set (D-a): order and duplicates
never matter to `holds` or `sameTerm`. -/
inductive Term where
  | n
  | m
  | j (s : List Rigid)
  deriving DecidableEq, Repr

/-- Normal form: the empty join is `n`; everything else is itself.
Term.purs:21-25. -/
def norm : Term → Term
  | .j [] => .n
  | other => other

/-- `xs ⊆ ys` as sets, decided by membership. -/
def subsetB (xs ys : List Rigid) : Bool :=
  xs.all fun x => ys.contains x

/-- `holds lower upper`: lower ⊑ upper at every valuation, decided on
normal forms (`n` below anything, anything below `m`, a join below a
join exactly when its marks are a subset, nothing else). Term.purs:27-32
(`Set.subset`). -/
def holds (lower upper : Term) : Bool :=
  match norm lower, norm upper with
  | .n, _ => true
  | _, .m => true
  | .j held, .j bound => subsetB held bound
  | _, _ => false

/-- The code's `sameTerm`: `norm left == norm right` with `TermJ`'s
`Set` equality, so two joins are equal when each list's marks are a
subset of the other's. Term.purs:34-35. -/
def sameTerm (x y : Term) : Bool :=
  match norm x, norm y with
  | .n, .n => true
  | .m, .m => true
  | .j s, .j s' => subsetB s s' && subsetB s' s
  | _, _ => false

/-- `sameTerm` as a proposition (dossier §2 `SameTerm`). -/
def SameTerm (x y : Term) : Prop := sameTerm x y = true

instance (x y : Term) : Decidable (SameTerm x y) :=
  inferInstanceAs (Decidable (sameTerm x y = true))

/-- `holds` without `norm`: the variant M1-R refutes (`j [] ⊑ n` is
valid but this answers false). -/
def holdsRaw (lower upper : Term) : Bool :=
  match lower, upper with
  | .n, _ => true
  | _, .m => true
  | .j held, .j bound => subsetB held bound
  | _, _ => false

/-- A term's value under a two-point valuation of the rigid marks
(false is N, true is M): `n` is false, `m` true, a join the `or` of its
marks. -/
def evalB (v : Rigid → Bool) : Term → Bool
  | .n => false
  | .m => true
  | .j s => s.any v

/-- Validity over Bool: x ⊑ y under every valuation (the two-point
order false ⊑ true). -/
def ValidBool (x y : Term) : Prop :=
  ∀ v : Rigid → Bool, evalB v x = true → evalB v y = true

/-- A bounded join-semilattice, with its laws as fields (no Mathlib,
owner ruling). `le` is a partial order, `sup` the least upper bound,
`bot` least and `top` greatest. -/
structure BJSL (L : Type) where
  le : L → L → Prop
  sup : L → L → L
  bot : L
  top : L
  le_refl : ∀ a, le a a
  le_trans : ∀ a b c, le a b → le b c → le a c
  le_antisymm : ∀ a b, le a b → le b a → a = b
  le_sup_left : ∀ a b, le a (sup a b)
  le_sup_right : ∀ a b, le b (sup a b)
  sup_le : ∀ a b c, le a c → le b c → le (sup a b) c
  bot_le : ∀ a, le bot a
  le_top : ∀ a, le a top

/-- A term's value in a bounded join-semilattice: `n` is ⊥, `m` is ⊤,
a join the `sup` of its marks' values (⊥ for the empty join). -/
def evalL {L : Type} (B : BJSL L) (v : Rigid → L) : Term → L
  | .n => B.bot
  | .m => B.top
  | .j s => s.foldr (fun k acc => B.sup (v k) acc) B.bot

/-- Validity over every bounded join-semilattice and valuation, with N
read as ⊥ and M as ⊤ (a modeling choice, M2). -/
def ValidAll (x y : Term) : Prop :=
  ∀ (L : Type) (B : BJSL L) (v : Rigid → L),
    B.le (evalL B v x) (evalL B v y)

end Effects
