/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Mark problems (dossier §2 "P3", §4.1 M4-M6, M-R2): constraint graphs
over positions and constants, their term and two-point solutions, and
FX008's path criterion as research/amin-mark-oracle/oracle.mjs
`pathVerdict` computes it.
-/
import Effects.Model.Marks

namespace Effects

/-- A P3 constant: N, M, or one rigid mark. One rigid mark per constant
is the owner's ruling X3 (2026-11-30: `nofail` carries at most one). -/
inductive Const where
  | n
  | m
  | r (k : Rigid)
  deriving DecidableEq, Repr

/-- A graph node: a flexible position or a constant. -/
inductive Node where
  | pos (i : Nat)
  | const (c : Const)
  deriving DecidableEq, Repr

/-- A mark problem: edges `(u, w)` mean u ⊑ w; `eqs` are equalities. -/
structure MarkProblem where
  edges : List (Node × Node)
  eqs : List (Node × Node)

/-- A constant's term: `n`, `m`, or the join of its one rigid mark. -/
def constTerm : Const → Term
  | .n => .n
  | .m => .m
  | .r k => .j [k]

/-- A node's term under a term assignment of the positions. -/
def nodeTerm (τ : Nat → Term) : Node → Term
  | .pos i => τ i
  | .const c => constTerm c

/-- `τ` solves `P` with terms: `holds` on every edge and `SameTerm` on
every equality (on normal forms, as oracle.mjs `leastVerdict` checks). -/
def TermSol (P : MarkProblem) (τ : Nat → Term) : Prop :=
  (∀ e ∈ P.edges, holds (nodeTerm τ e.1) (nodeTerm τ e.2) = true) ∧
  (∀ e ∈ P.eqs, SameTerm (nodeTerm τ e.1) (nodeTerm τ e.2))

/-- A node's two-point value under a valuation `v` of the rigid marks
and an assignment `σ` of the positions (false is N, true is M). -/
def nodeBool (v : Rigid → Bool) (σ : Nat → Bool) : Node → Bool
  | .pos i => σ i
  | .const .n => false
  | .const .m => true
  | .const (.r k) => v k

/-- `σ` is a two-point solution of `P` under `v`: every edge ordered,
every equality equal (oracle.mjs `semVerdict`, lines 72-88). -/
def TwoSol (P : MarkProblem) (v : Rigid → Bool) (σ : Nat → Bool) : Prop :=
  (∀ e ∈ P.edges,
    nodeBool v σ e.1 = true → nodeBool v σ e.2 = true) ∧
  (∀ e ∈ P.eqs, nodeBool v σ e.1 = nodeBool v σ e.2)

/-- The equivalence closure of `P.eqs` (oracle.mjs `classesOf`, lines
28-33: union-find over the equalities). -/
inductive SameClass (P : MarkProblem) : Node → Node → Prop where
  | base {u w : Node} : (u, w) ∈ P.eqs → SameClass P u w
  | refl (u : Node) : SameClass P u u
  | symm {u w : Node} : SameClass P u w → SameClass P w u
  | trans {u v w : Node} :
      SameClass P u v → SameClass P v w → SameClass P u w

/-- Two different constants in one class (oracle.mjs `constantOf`,
lines 35-43, returning null). -/
def Clash (P : MarkProblem) : Prop :=
  ∃ c c' : Const, c ≠ c' ∧ SameClass P (.const c) (.const c')

/-- `u` reaches `w` through classes along edges (oracle.mjs `reaching`,
lines 44-58: an atom's class reaches the classes its edges lead to). -/
inductive Reaches (P : MarkProblem) : Node → Node → Prop where
  | same {u w : Node} : SameClass P u w → Reaches P u w
  | step {u u' w' w : Node} :
      SameClass P u u' → (u', w') ∈ P.edges → Reaches P w' w →
      Reaches P u w

/-- FX008 step 5 as oracle.mjs `pathVerdict` (lines 59-69) decides it:
no clash, and no constant `a` other than N reaches a constant `b` other
than M in another class. The same-class exclusion (`find(a) !==
find(b)`, line 67) is kept to transcribe the oracle literally; with no
clash it is redundant (dossier M5). -/
def PathOK (P : MarkProblem) : Prop :=
  ¬ Clash P ∧
  ∀ a b : Const, a ≠ b → a ≠ .n → b ≠ .m →
    ¬ SameClass P (.const a) (.const b) →
    ¬ Reaches P (.const a) (.const b)

/-- The rigid marks a problem mentions, in its edges and equalities. -/
def rigidsOf (P : MarkProblem) : List Rigid :=
  (P.edges ++ P.eqs).flatMap fun e => nodeRigids e.1 ++ nodeRigids e.2
where
  /-- A node's rigid mark, if it is a rigid constant. -/
  nodeRigids : Node → List Rigid
    | .const (.r k) => [k]
    | _ => []

open Classical in
/-- The least term per position (oracle.mjs `leastTerms`, lines 89-101):
a position whose class holds a constant gets that constant's term; else
`m` if M reaches it; else the join of the rigid marks that reach it
(the empty join is N under `norm`). Classical (D-b), so
`Classical.choice` is expected in M6. -/
noncomputable def leastTerms (P : MarkProblem) (i : Nat) : Term :=
  if h : ∃ c, SameClass P (.pos i) (.const c) then
    constTerm (Classical.choose h)
  else if Reaches P (.const .m) (.pos i) then
    .m
  else
    .j ((rigidsOf P).filter fun k => Reaches P (.const (.r k)) (.pos i))

end Effects
