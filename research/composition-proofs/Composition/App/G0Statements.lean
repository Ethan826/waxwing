/-
P-G0's statements (docs/plans/2026-12-29-pg0-statements.md; BACKLOG
PG001). Definitions and named propositions, no proofs. Changing one goes
back to the author for approval.

`G0Accepts` models `checkSubstitution`
(src/Features/Check/Strategy/Substitution.purs) on `B`, and
`AsksAccepted` models it on `BQ`. Unlike `CheckAc` (CanonStatements),
nothing about `defined` and the row tests is left abstract.
-/
import Composition.App.CanonStatements

namespace Composition.App

open Classical Composition Composition.Syntax

variable {Label B : Type}

/-! ## The check -/

def FieldsA.labels : FieldsA Label B → List Label
  | .nil => []
  | .cons l _ rest => l :: rest.labels

/-- Atoms.purs `listedLacks`: `D` lists the atom. -/
def ListsLacks (D : ProblemA Label B) (r : Nat) (l : Label) : Prop :=
  .lacks r l ∈ D

/-- Atoms.purs `listedApart`: `D` lists the pair, in either order, and
the two rows are different variables. -/
def ListsApart (D : ProblemA Label B) (r s : Nat) : Prop :=
  r ≠ s ∧ (.disjoint r s ∈ D ∨ .disjoint s r ∈ D)

mutual
  /-- Atoms.purs `defined` and `rowDefined`. -/
  def DefinedA (D : ProblemA Label B) : TExprA Label B → Prop
    | .base _ => True
    | .arrow t u => DefinedA D t ∧ DefinedA D u
    | .tvar _ => True
    | .record fs tails => fs.labels.Nodup ∧
        (∀ r ∈ tails, ∀ l ∈ fs.labels, ListsLacks D r l) ∧
        tails.Pairwise (ListsApart D) ∧ DefinedFA D fs
    | .app _ as => DefinedArgsA D as

  def DefinedFA (D : ProblemA Label B) : FieldsA Label B → Prop
    | .nil => True
    | .cons _ t rest => DefinedA D t ∧ DefinedFA D rest

  def DefinedArgsA (D : ProblemA Label B) : ArgsA Label B → Prop
    | .nil => True
    | .cons t rest => DefinedA D t ∧ DefinedArgsA D rest
end

/-- Atoms.purs `rowLacks`. -/
def RowLacks (D : ProblemA Label B) (w : FieldsA Label B × List Nat)
    (l : Label) : Prop :=
  l ∉ w.1.labels ∧ ∀ r ∈ w.2, ListsLacks D r l

/-- Atoms.purs `rowsApart`. -/
def RowsApart (D : ProblemA Label B)
    (w v : FieldsA Label B × List Nat) : Prop :=
  (∀ l ∈ w.1.labels, RowLacks D v l) ∧
  (∀ l ∈ v.1.labels, RowLacks D w l) ∧
  ∀ r ∈ w.2, ∀ s ∈ v.2, ListsApart D r s

/-- Atoms.purs `atomUnder`. -/
def AtomAccepted (o : Orders Label B) (D : ProblemA Label B)
    (σ : SubstA Label B) : AtomA Label B → Prop
  | .eq t u => DefinedA D (canonA o (substTA σ t)) ∧
      DefinedA D (canonA o (substTA σ u)) ∧
      canonA o (substTA σ t) = canonA o (substTA σ u)
  | .lacks r l => DefinedA D (.record (rowOfA σ r).1 (rowOfA σ r).2) ∧
      RowLacks D (rowOfA σ r) l
  | .disjoint r s =>
      DefinedA D (.record (rowOfA σ r).1 (rowOfA σ r).2) ∧
      DefinedA D (.record (rowOfA σ s).1 (rowOfA σ s).2) ∧
      RowsApart D (rowOfA σ r) (rowOfA σ s)
  | .ff => False

mutual
  /-- No type variable in `kt` and no row variable in `kr` occurs. -/
  def AvoidsA (kt kr : List Nat) : TExprA Label B → Prop
    | .base _ => True
    | .arrow t u => AvoidsA kt kr t ∧ AvoidsA kt kr u
    | .tvar n => n ∉ kt
    | .record fs tails => AvoidsFA kt kr fs ∧ ∀ r ∈ tails, r ∉ kr
    | .app _ as => AvoidsArgsA kt kr as

  def AvoidsFA (kt kr : List Nat) : FieldsA Label B → Prop
    | .nil => True
    | .cons _ t rest => AvoidsA kt kr t ∧ AvoidsFA kt kr rest

  def AvoidsArgsA (kt kr : List Nat) : ArgsA Label B → Prop
    | .nil => True
    | .cons t rest => AvoidsA kt kr t ∧ AvoidsArgsA kt kr rest
end

def SubstA.tyKeys (σ : SubstA Label B) : List Nat := σ.ty.map (·.1)
def SubstA.rowKeys (σ : SubstA Label B) : List Nat := σ.row.map (·.1)

/-- Candidate.purs `generic`: keys are flexible, each bound once (the
compiler's map), and no image mentions a key. That a row variable's image
is a row is `SubstA`'s type. -/
def GenericA (P : SigProblemA Label B) (σ : SubstA Label B) : Prop :=
  σ.tyKeys.Nodup ∧ σ.rowKeys.Nodup ∧
  (∀ n ∈ σ.tyKeys, n ∉ P.rigidTy) ∧ (∀ r ∈ σ.rowKeys, r ∉ P.rigidRow) ∧
  (∀ p ∈ σ.ty, AvoidsA σ.tyKeys σ.rowKeys p.2) ∧
  ∀ p ∈ σ.row, AvoidsA σ.tyKeys σ.rowKeys (.record p.2.1 p.2.2)

/-- What generation puts in `D`: `lacks` and `disjoint` on rigid rows
(Generate/Signature.purs). An assumption about generation. -/
def RigidD (P : SigProblemA Label B) : Prop :=
  ∀ a ∈ P.D, match a with
    | .lacks r _ => r ∈ P.rigidRow
    | .disjoint r s => r ∈ P.rigidRow ∧ s ∈ P.rigidRow
    | .eq _ _ => False
    | .ff => False

/-- `checkSubstitution` on `B`. -/
def G0Accepts (o : Orders Label B) (P : SigProblemA Label B)
    (σ : SubstA Label B) : Prop :=
  GenericA P σ ∧ ∀ a ∈ P.B, AtomAccepted o P.D σ a

variable [DecidableEq Label]

/-! ## The assignment a candidate gives -/

/-- Each bound variable takes its image's value under `θ`; every other
variable keeps its value in `θ`. A binding whose image has no value also
keeps `θ`'s: G0 does not look at a binding that no atom uses. -/
noncomputable def through (σ : SubstA Label B) (θ : AssignA Label B) :
    AssignA Label B where
  ty n := match σ.ty.lookup n with
    | some t => (evalA θ t).getD (θ.ty n)
    | none => θ.ty n
  row r := match σ.row.lookup r with
    | some w => match evalA θ (.record w.1 w.2) with
      | some (.record f) => f
      | _ => θ.row r
    | none => θ.row r

/-! ## Statements -/

/-- PG1. A term the check calls defined has a value under every
assignment that satisfies `D`. -/
def PG1 : Prop :=
  ∀ (D : ProblemA Label B) (θ : AssignA Label B) (t : TExprA Label B),
    SatA θ D → DefinedA D t → (evalA θ t).isSome

/-- PG2. If the check accepts, then whatever values the unbound variables
take, as long as `D` holds, the candidate's own assignment satisfies every
atom of `B` and leaves every rigid variable alone. -/
def PG2 : Prop :=
  ∀ (o : Orders Label B) (P : SigProblemA Label B) (σ : SubstA Label B),
    G0Accepts o P σ → ∀ θ : AssignA Label B, SatA θ P.D →
      SatA (through σ θ) P.B ∧
      (∀ n ∈ P.rigidTy, (through σ θ).ty n = θ.ty n) ∧
      ∀ r ∈ P.rigidRow, (through σ θ).row r = θ.row r

/-- PG3: an accepted problem is valid. For every finite choice of the
rigid variables that satisfies `D`, at every injective extension of the
bases, some finite choice of the flexible ones satisfies `B`. -/
def PG3 : Prop :=
  ∀ (o : Orders Label B) (P : SigProblemA Label B) (σ : SubstA Label B),
    RigidD P → G0Accepts o P σ → ValidOpenA P

/-- PG4. Under the candidate's assignment every binding equation holds,
if every image is defined. This is what S5′ and S5′c assume. -/
def PG4 : Prop :=
  ∀ (P : SigProblemA Label B) (σ : SubstA Label B), GenericA P σ →
    (∀ p ∈ σ.ty, DefinedA P.D p.2) →
    (∀ p ∈ σ.row, DefinedA P.D (.record p.2.1 p.2.2)) →
    ∀ θ : AssignA Label B, SatA θ P.D → SatA (through σ θ) (eqsA σ)

/-! ## Requirements (`BQ`) -/

mutual
  /-- GroundRule.purs `judge` answering `Holds`, on an expression. Under
  the check's view a remaining variable never holds, as a type or as a
  tail (Asked.purs `candidateView`). -/
  def JudgedHolds (T : Table Label B) (kind : B → BaseKind) :
      TExprA Label B → Prop
    | .base b => kind b = .prim ∨
        ∃ t, kind b = .data t ∧ (T t).isSome ∧ ¬ Holder T t
    | .arrow _ _ => False
    | .tvar _ => False
    | .record fs tails => JudgedHoldsF T kind fs ∧ tails = []
    | .app t as => (T t).isSome ∧ ¬ Holder T t ∧ JudgedHoldsArgs T kind as

  def JudgedHoldsF (T : Table Label B) (kind : B → BaseKind) :
      FieldsA Label B → Prop
    | .nil => True
    | .cons _ t rest => JudgedHolds T kind t ∧ JudgedHoldsF T kind rest

  def JudgedHoldsArgs (T : Table Label B) (kind : B → BaseKind) :
      ArgsA Label B → Prop
    | .nil => True
    | .cons t rest => JudgedHolds T kind t ∧ JudgedHoldsArgs T kind rest
end

mutual
  /-- An `app` node somewhere: Asked.purs's `applied`, removed when BACKLOG
  PG002 was fixed. -/
  def AppliedA : TExprA Label B → Prop
    | .base _ => False
    | .arrow t u => AppliedA t ∨ AppliedA u
    | .tvar _ => False
    | .record fs _ => AppliedFA fs
    | .app _ _ => True

  def AppliedFA : FieldsA Label B → Prop
    | .nil => False
    | .cons _ t rest => AppliedA t ∨ AppliedFA rest
end

/-- Asked.purs `requirementUnder` accepting a requirement on type `t`
that is not in §3.2(a)'s open set. An open one is passed over there and
blocks Solved by rule 1, so nothing is claimed of it here. -/
def AskAccepted (T : Table Label B) (kind : B → BaseKind)
    (o : Orders Label B) (D : ProblemA Label B) (σ : SubstA Label B)
    (t : TExprA Label B) : Prop :=
  JudgedHolds T kind (canonA o (substTA σ t)) ∧
  (AppliedA (canonA o (substTA σ t)) →
    DefinedA D (canonA o (substTA σ t)))

/-- PG5. An accepted requirement holds of its type's value, if the type
is defined under the candidate. S6 then gives all three readings of the
requirement. -/
def PG5 : Prop :=
  ∀ (T : Table Label B) (kind : B → BaseKind) (o : Orders Label B)
    (D : ProblemA Label B) (σ : SubstA Label B) (t : TExprA Label B),
    AskAccepted T kind o D σ t → DefinedA D (canonA o (substTA σ t)) →
    ∀ θ : AssignA Label B, SatA θ D →
      ∃ g, evalA (through σ θ) t = some g ∧ JHolds T kind g

/-- PG6, the headline: one choice for everything. PG3 with requirements:
the same finite choice of the flexible variables satisfies `B` and gives
every accepted, defined requirement a type of which the ground rule
holds, at every injective extension of the bases. `T₁` and `kind₁` are
the declared types and base kinds at the extension; they agree with `T`
and `kind` on what the problem can name. -/
def PG6 : Prop :=
  ∀ (T : Table Label B) (kind : B → BaseKind) (o : Orders Label B)
    (P : SigProblemA Label B) (asks : List (TExprA Label B))
    (σ : SubstA Label B), RigidD P → G0Accepts o P σ →
    (∀ t ∈ asks, AskAccepted T kind o P.D σ t ∧
      DefinedA P.D (canonA o (substTA σ t))) →
    ∀ (B₁ : Type) (i : B → B₁), Function.Injective i →
    ∀ (T₁ : Table Label B₁) (kind₁ : B₁ → BaseKind),
      (∀ t, (T₁ t).isSome = (T t).isSome ∧ (Holder T₁ t ↔ Holder T t)) →
      (∀ b, kind₁ (i b) = kind b) →
    ∀ θR : AssignA Label B₁, (∀ n ∈ P.rigidTy, FinGA (θR.ty n)) →
      (∀ r ∈ P.rigidRow, FinGA (.record (θR.row r))) →
      SatA θR (P.mapBase i).D →
      ∃ θF, FinAssignA θF ∧
        SatA (combineA (P.mapBase i) θR θF) (P.mapBase i).B ∧
        ∀ t ∈ asks, ∃ g,
          evalA (combineA (P.mapBase i) θR θF) (t.mapBase i) = some g ∧
          JHolds T₁ kind₁ g

/-! ## False neighbors, refuted in G0Examples.lean -/

/-- PG5 without its definedness condition. -/
def PG5Bare : Prop :=
  ∀ (T : Table Label B) (kind : B → BaseKind) (o : Orders Label B)
    (D : ProblemA Label B) (σ : SubstA Label B) (t : TExprA Label B),
    AskAccepted T kind o D σ t → ∀ θ : AssignA Label B, SatA θ D →
      ∃ g, evalA (through σ θ) t = some g ∧ JHolds T kind g

/-- PG3 without `GenericA`: a candidate may bind a rigid variable. -/
def PG3AnyKeys : Prop :=
  ∀ (o : Orders Label B) (P : SigProblemA Label B) (σ : SubstA Label B),
    RigidD P → (∀ a ∈ P.B, AtomAccepted o P.D σ a) → ValidOpenA P

/-- PG3 with equations compared but not asked to be defined. -/
def PG3Undefined : Prop :=
  ∀ (o : Orders Label B) (P : SigProblemA Label B) (σ : SubstA Label B),
    RigidD P → GenericA P σ →
    (∀ a ∈ P.B, ∃ t u, a = .eq t u ∧
      canonA o (substTA σ t) = canonA o (substTA σ u)) → ValidOpenA P

/-- PG3's converse: every valid problem has an accepted candidate. So a
refusal by G0 does not by itself show that a problem is invalid. -/
def PG3Converse : Prop :=
  ∀ (o : Orders Label B) (P : SigProblemA Label B),
    RigidD P → ValidOpenA P → ∃ σ, G0Accepts o P σ

/-- PG4 without definedness of the images. -/
def PG4Bare : Prop :=
  ∀ (P : SigProblemA Label B) (σ : SubstA Label B), GenericA P σ →
    ∀ θ : AssignA Label B, SatA θ P.D → SatA (through σ θ) (eqsA σ)

end Composition.App
