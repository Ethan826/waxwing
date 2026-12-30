/-
Checks on P-G0's statements (G0Statements.lean): each false neighbor
refuted, and an accepted problem and requirement, each with a refused one
beside it.
-/
import Composition.App.G0Statements
import Composition.App.Proofs.G0

namespace Composition.App.G0Examples

open Classical Composition Composition.Syntax

/-- The identity order; any order would do. -/
def same : Orders Nat Nat := ⟨id, id, fun _ => .refl _, fun _ => .refl _⟩

abbrev int : TExprA Nat Nat := .base 0
/-- `{ 0: Int, 0: Int }`. -/
abbrev twice : TExprA Nat Nat := .record (.cons 0 int (.cons 0 int .nil)) []
abbrev noTypes : Table Nat Nat := fun _ => none
abbrev allPrim : Nat → BaseKind := fun _ => .prim

def someAssign : AssignA Nat Nat := ⟨fun _ => .base 0, fun _ => Row.empty⟩

/-- `twice` denotes nothing. -/
private theorem eval_twice (θ : AssignA Nat Nat) :
    evalA θ twice = none := by
  have h : ¬ Disjoint (singleA 0 (GA.base 0) : Row Nat (GA Nat Nat))
      (singleA 0 (GA.base 0)) := fun h => by simpa [singleA] using h 0
  have hc : compose (singleA 0 (GA.base 0) : Row Nat (GA Nat Nat))
      (singleA 0 (GA.base 0)) = none := by simp [compose, h]
  simp [evalA, evalFA, compose_empty, hc]

/-- PG5 needs definedness: the ground rule calls `twice` printable. -/
theorem not_pg5Bare : ¬ PG5Bare (Label := Nat) (B := Nat) := by
  intro h
  obtain ⟨g, hg, _⟩ := h noTypes allPrim same [] ⟨[], []⟩ twice
    (by simp [substTA, substFA, expandTailsA, FieldsA.append,
      canonA, canonFA, same, FieldsA.toList, FieldsA.ofList, JudgedHolds,
      JudgedHoldsF])
    someAssign (by simp [SatA])
  rw [eval_twice] at hg
  exact absurd hg (by simp)

/-- PG3 needs flexible keys: `x0 = Int` for a rigid `x0`. -/
theorem not_pg3AnyKeys : ¬ PG3AnyKeys (Label := Nat) (B := Nat) := by
  intro h
  have hv := h same ⟨[0], [], [], [.eq (.tvar 0) int]⟩ ⟨[(0, int)], []⟩
    (by simp [RigidD])
    (by simp [AtomAccepted, substTA, canonA, DefinedA, List.lookup])
  obtain ⟨θF, _, hs⟩ := hv Nat id (fun _ _ e => e) ⟨fun _ => .base 1,
    fun _ => Row.empty⟩ (by simp [FinGA])
    (by simp [SigProblemA.mapBase]) (by simp [SatA, SigProblemA.mapBase])
  obtain ⟨g, h1, h2⟩ := hs (.eq (.tvar 0) int)
    (by simp [SigProblemA.mapBase, AtomA.mapBase, TExprA.mapBase])
  simp [evalA, combineA, SigProblemA.mapBase] at h1 h2
  subst h1
  simp at h2

/-- PG3 needs definedness: `twice = twice`. -/
theorem not_pg3Undefined : ¬ PG3Undefined (Label := Nat) (B := Nat) := by
  intro h
  have hv := h same ⟨[], [], [], [.eq twice twice]⟩ ⟨[], []⟩
    (by simp [RigidD])
    (by simp [GenericA, SubstA.tyKeys, SubstA.rowKeys])
    (by intro a ha; exact ⟨twice, twice, by simpa using ha, rfl⟩)
  obtain ⟨θF, _, hs⟩ := hv Nat id (fun _ _ e => e) someAssign
    (by simp [SigProblemA.mapBase]) (by simp [SigProblemA.mapBase])
    (by simp [SatA, SigProblemA.mapBase])
  obtain ⟨g, h1, _⟩ := hs (.eq twice twice)
    (by simp [SigProblemA.mapBase, AtomA.mapBase, TExprA.mapBase,
      FieldsA.mapBase])
  rw [eval_twice] at h1
  exact absurd h1 (by simp)

/-- PG4 needs defined images: `x0 := twice`, used by no atom. G0 accepts
this candidate, and its binding equation cannot hold. -/
theorem not_pg4Bare : ¬ PG4Bare (Label := Nat) (B := Nat) := by
  intro h
  obtain ⟨g, _, h2⟩ := h ⟨[], [], [], []⟩ ⟨[(0, twice)], []⟩
    (by simp [GenericA, SubstA.tyKeys, SubstA.rowKeys, AvoidsA, AvoidsFA])
    someAssign (by simp [SatA]) (.eq (.tvar 0) twice) (by simp [eqsA])
  rw [eval_twice] at h2
  exact absurd h2 (by simp)

/-- `r0` is rigid and `D` says it is disjoint from itself, so it is
empty and `{ ...r0 } = {}` is valid. -/
abbrev selfApart : SigProblemA Nat Nat :=
  ⟨[], [0], [.disjoint 0 0], [.eq (.record .nil [0]) (.record .nil [])]⟩

/-- PG3's converse fails: `selfApart` is valid and G0 refuses every
candidate for it. -/
theorem not_pg3Converse : ¬ PG3Converse (Label := Nat) (B := Nat) := by
  intro h
  obtain ⟨σ, ⟨_, _, _, hr, _, _⟩, ha⟩ := h same selfApart
    (by simp [RigidD]) (by
      intro B₁ i _ θR _ _ hD
      refine ⟨⟨fun _ => .record Row.empty, fun _ => Row.empty⟩, ?_, ?_⟩
      · constructor <;> intro _ <;>
          exact ⟨⟨[], by simp [Row.empty]⟩, by simp [Row.empty, FinOA]⟩
      · have h0 : θR.row 0 = Row.empty := by
          funext l
          have := hD (.disjoint 0 0)
            (by simp [SigProblemA.mapBase, AtomA.mapBase]) l
          simpa [Row.empty] using this
        intro a ha
        simp [SigProblemA.mapBase, AtomA.mapBase, TExprA.mapBase,
          FieldsA.mapBase] at ha
        subst ha
        refine ⟨.record Row.empty, ?_, ?_⟩ <;>
          simp [evalA, evalFA, composeAll, combineA, h0, compose_empty,
            SigProblemA.mapBase])
  have hk : σ.row.lookup 0 = none := by
    rw [List.lookup_eq_none_iff]
    intro p hp
    have := hr p.1 (List.mem_map_of_mem hp)
    simp at this
    simpa using fun e => this e.symm
  have hb : AtomAccepted same selfApart.D σ
      (.eq (.record .nil [0]) (.record .nil [])) := ha _ (by simp)
  have := hb.2.2
  simp [substTA, substFA, expandTailsA, rowOfA, hk, FieldsA.append, canonA,
    same] at this

/-- `{ 1: Int, ...r1 } = { 1: Int, 0: Int }`, with `r1` flexible. -/
abbrev inhabited : SigProblemA Nat Nat :=
  ⟨[], [], [], [.eq (.record (.cons 1 int .nil) [1])
    (.record (.cons 1 int (.cons 0 int .nil)) [])]⟩

/-- PG2's and PG3's hypotheses are met: G0 accepts `r1 := { 0: Int }`. -/
theorem inhabited_accepted : RigidD inhabited ∧
    G0Accepts same inhabited ⟨[], [(1, (.cons 0 int .nil, []))]⟩ := by
  simp [RigidD, G0Accepts, GenericA, SubstA.tyKeys, SubstA.rowKeys, AvoidsA,
    AvoidsFA, AtomAccepted, substTA, substFA, expandTailsA, rowOfA,
    List.lookup, FieldsA.append, canonA, canonFA, same, FieldsA.toList,
    FieldsA.ofList, DefinedA, DefinedFA, FieldsA.labels]

/-- PG3 applied: `inhabited` is valid. -/
example : ValidOpenA inhabited :=
  pg3 _ _ _ inhabited_accepted.1 inhabited_accepted.2

/-- PG6's hypothesis on requirements is met with `inhabited`'s own type,
printable `{ 1: Int, ...r1 }`, under the same candidate. -/
example : AskAccepted noTypes allPrim same inhabited.D
    ⟨[], [(1, (.cons 0 int .nil, []))]⟩
    (.record (.cons 1 int .nil) [1]) := by
  simp [AskAccepted, substTA, substFA, expandTailsA, rowOfA, List.lookup,
    FieldsA.append, canonA, canonFA, same, FieldsA.toList, FieldsA.ofList,
    JudgedHolds, JudgedHoldsF, DefinedA, DefinedFA, FieldsA.labels]

/-- The control: the check refuses printable `twice`. -/
example : ¬ AskAccepted noTypes allPrim same [] ⟨[], []⟩ twice := by
  simp [AskAccepted, substTA, substFA, expandTailsA, FieldsA.append,
    canonA, canonFA, same, FieldsA.toList, FieldsA.ofList, DefinedA,
    FieldsA.labels]

/-- The control: `r1 := { 1: Int }` repeats a label and is refused. -/
example : ¬ G0Accepts same inhabited
    ⟨[], [(1, (.cons 1 int .nil, []))]⟩ := by
  intro h
  have hb : AtomAccepted same inhabited.D
      ⟨[], [(1, (.cons 1 int .nil, []))]⟩ (.eq
        (.record (.cons 1 int .nil) [1])
        (.record (.cons 1 int (.cons 0 int .nil)) [])) := h.2 _ (by simp)
  have := hb.1
  simp [substTA, substFA, expandTailsA, rowOfA, List.lookup, FieldsA.append,
    canonA, canonFA, same, FieldsA.toList, FieldsA.ofList, DefinedA,
    FieldsA.labels] at this

end Composition.App.G0Examples
