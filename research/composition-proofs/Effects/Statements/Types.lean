/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3,
statements approved by the owner 2026-11-30). Statements only, as
`def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

§4.2 and §4.4 on Waxwing types (agent C): K1, K2, K3, D1-D6, R1-W, and the
refutations D3-R, D3-R2 and R1-R. D5 and D6 are not scheduled for proof
and are stated over parameters standing for what has no model.
-/
import Effects.Model.Sites

namespace Effects

/-- K1. E1-equal types have the same head; so labels with the same
effect and E1-equal arguments have the same key. -/
def K1 : Prop :=
  (∀ p q : Ty, TyEq p q → typeHead p = typeHead q) ∧
  (∀ a b : Lab, a.ref = b.ref → ArgsEq a b → keyW a = keyW b)

/-- K2. The key conjunct is redundant inside the code's grouping: for
each Equal-side reading, RowEqual over the reading equals RowEqual over
the code's key-free `pairEqual` (Handler.purs:123-132); and for each
consumption reading, E2Row over the dossier's relation equals E2Row
over the code's `paired` relation (Consume.purs:121-134). -/
def K2 : Prop :=
  (∀ (rd : EqReading) (x y : ERow),
    RowEqual keyW (R_eq rd) x y ↔
      RowEqual keyW (pairEqual (codeReading rd)) x y) ∧
  (∀ (rd : CReading) (s ρ : ERow),
    E2Row keyW (consumeR rd.arguments) (consumeEdge rd.marks) rd.tail s ρ ↔
      E2Row keyW (consumePair rd.arguments) (consumeEdge rd.marks)
        rd.tail s ρ)

/-- A handler type. -/
def isHandler : Ty → Bool
  | .handler _ _ _ _ _ => true
  | _ => false

/-- K3 (added 2026-11-30, fidelity review I2): the bridge from the
code's checks to the dossier's relations. (a) The code's row check
`rowEqB` (Handler.purs `rowEqual`, with the comparison closures of
Effects.Model.Equal) is RowEqual over the code's key-free `pairEqual`;
(b) on handler types, E1 (`samePTy`, Handler.purs `handlerEqual`) is
Definition 4.1. Agent C, before or with D3. -/
def K3 : Prop :=
  (∀ (rd : Reading) (x y : ERow),
    rowEqB rd x y = true ↔ RowEqual keyW (pairEqual rd) x y) ∧
  (∀ h h' : Ty, isHandler h = true → (TyEq h h' ↔ Def41 h h'))

/-- D3. TyEq is symmetric and transitive on all types, and reflexive
on WellKeyedTy. -/
def D3 : Prop :=
  (∀ p q : Ty, TyEq p q → TyEq q p) ∧
  (∀ p q r : Ty, TyEq p q → TyEq q r → TyEq p r) ∧
  (∀ p : Ty, WellKeyedTy p → TyEq p p)

/-- The variant D3-R refutes: TyEq is reflexive. -/
def D3_R : Prop := ∀ p : Ty, TyEq p p

/-- D3-R, refuted (`arrow Unit ⟨Fail(var 0)⟩ Unit`). -/
def D3_R_refuted : Prop := ¬ D3_R

/-- The variant D3-R2 refutes: TyEq is reflexive exactly on
WellKeyedTy. -/
def D3_R2 : Prop := ∀ p : Ty, TyEq p p ↔ WellKeyedTy p

/-- D3-R2, refuted (the owned-C handler `handler e [] N ⟨⟩ (some
⟨a⋆⟩)`). -/
def D3_R2_refuted : Prop := ¬ D3_R2

/-- R1-W. For the readings full and noMarks, on labels whose arguments
are well keyed, RowEqW is well-keyedness plus Eqv; for bareEq, on all
rows. -/
def R1_W : Prop :=
  (∀ (rd : EqReading) (x y : ERow), (rd = .full ∨ rd = .noMarks) →
    (∀ a ∈ x.labels, WellKeyedLab a) → (∀ a ∈ y.labels, WellKeyedLab a) →
    (RowEqW rd x y ↔
      WellKeyed keyW x ∧ WellKeyed keyW y ∧ Eqv keyW (R_eq rd) x y)) ∧
  (∀ x y : ERow, RowEqW .bareEq x y ↔
    WellKeyed keyW x ∧ WellKeyed keyW y ∧ Eqv keyW R_bareEq x y)

/-- R1-gen without `ReflOn`, at one relation on Waxwing labels. -/
def R1_noRefl (R : Lab → Lab → Prop) : Prop :=
  ∀ x y : ERow, KeyPER keyW R →
    (RowEqual keyW R x y ↔
      WellKeyed keyW x ∧ WellKeyed keyW y ∧ Eqv keyW R x y)

/-- R1-R, refuted for R_full and for R_noMarks (x = ⟨a⋆⟩). Needs D3 for
KeyPER (dossier §10 step 7). -/
def R1_R_refuted : Prop := ¬ R1_noRefl R_full ∧ ¬ R1_noRefl R_noMarks

/-- D1. RowEqW full is RowEqW noMarks and RowEqW bareEq. -/
def D1 : Prop :=
  ∀ x y : ERow, RowEqW .full x y ↔ RowEqW .noMarks x y ∧ RowEqW .bareEq x y

/-- D2. Definition 4.1 is, uniformly, head, mark, arguments, R with
marks ignored and the clause rows bare (rule J), with no case split. -/
def D2 : Prop :=
  ∀ (e e' : ERef) (as as' : List Ty) (mk mk' : Term) (inf inf' : ERow)
    (cl cl' : Option ERow),
    Def41 (.handler e as mk inf cl) (.handler e' as' mk' inf' cl') ↔
      e = e' ∧ Pairwise2 TyEq as as' ∧ SameTerm mk mk' ∧
      RowEqW .noMarks inf inf' ∧
      RowEqW .bareEq (clauseRow inf cl) (clauseRow inf' cl')

/-- D4 (U7). Definition 4.1 with rule J agrees with FX008's design. -/
def D4 : Prop := ∀ h h' : Ty, Def41 h h' ↔ DesignEq h h'

/-- D5 (U7), **unresolved, not scheduled for proof**: on ground handler
types, today's THandler case of `unifyHeads` (Unify.purs:156-162 with
UnifyParts.purs) succeeds iff Definition 4.1 holds. Today's unifier has
no model here, so it is the parameter `unifyHandler`; `Ground` is the
parameter for the differential's ground handler types (§7's grammar). -/
def D5 (unifyHandler : Ty → Ty → Bool) (Ground : Ty → Prop) : Prop :=
  ∀ h h' : Ty, Ground h → Ground h' → (unifyHandler h h' = true ↔ Def41 h h')

/-- D6, **unresolved (X4), not scheduled for proof**: FX008 §5, m and C
are honest at every installation. Honesty is dynamic and has no model;
`Installed` and `Honest` are parameters. -/
def D6 (Installed Honest : Term → ERow → Prop) : Prop :=
  ∀ (own : Term) (C : ERow), Installed own C → Honest own C

end Effects
