/-
PG6's hypotheses met together in a case that uses each of them: a rigid
type variable, a rigid row with an assumption in `D`, a flexible row bound
to a record with a rigid tail, a `lacks` atom in `B`, and a requirement on
an applied declared type. Found by the review of the proofs.
-/
import Composition.App.Proofs.G0

namespace Composition.App.G0Inhabited

open Classical Composition Composition.Syntax

/-- PG6's conditions on `T₁` and `kind₁` can be met at every injective
extension, with every new base outside Waxwing's. -/
theorem extension_exists {Label B : Type} (T : Table Label B)
    (kind : B → BaseKind) (B₁ : Type) (i : B → B₁)
    (hi : Function.Injective i) :
    ∃ (T₁ : Table Label B₁) (kind₁ : B₁ → BaseKind),
      (∀ t, (T₁ t).isSome = (T t).isSome ∧ (Holder T₁ t ↔ Holder T t)) ∧
      (∀ b, kind₁ (i b) = kind b) ∧
      ∀ b, (¬ ∃ a, i a = b) → kind₁ b = .fresh := by
  let T₁ : Table Label B₁ := fun t => (T t).map fun d =>
    ⟨d.params, if Holder T t then [[.handler]] else []⟩
  refine ⟨T₁, fun b => if h : ∃ a, i a = b then kind h.choose else .fresh,
    fun t => ⟨by simp [T₁], ?_, fun h => ?_⟩, fun b => ?_,
    fun b h => by simp [h]⟩
  · rintro ⟨h1, h2, _, _⟩
    by_cases h : Holder T t
    · exact h
    · simp only [T₁, Option.map_eq_some_iff] at h1
      obtain ⟨d, _, rfl⟩ := h1
      simp [h] at h2
  · have h' := h
    cases h with
    | @mk _ d c f hd hc hf hh =>
      exact .mk (d := ⟨d.params, [[.handler]]⟩) (c := [.handler])
        (f := .handler) (by simp [T₁, hd, h']) (by simp) (by simp) .handler
  · have h : ∃ a, i a = i b := ⟨b, rfl⟩
    simp only [h, dite_true]
    exact congrArg kind (hi h.choose_spec)

def same : Orders Nat Nat := ⟨id, id, fun _ => .refl _, fun _ => .refl _⟩
def prims : Nat → BaseKind := fun _ => .prim

/-- One declared type, 7, with one parameter and no function inside. -/
def table : Table Nat Nat := fun t =>
  if t = 7 then some ⟨1, [[.param 0]]⟩ else none

private theorem not_holder : ¬ Holder table 7 := by
  rintro ⟨h1, h2, h3, h4⟩
  simp [table] at h1; subst h1
  simp at h2; subst h2
  simp at h3; subst h3
  cases h4

/-- `x3` and `r0` are rigid and `r0` lacks 0. `B` asks that
`{ 0: Int, ...r0 } = { ...r1 }`, that `x4 = x3` and that `r0` lacks 0. -/
def problem : SigProblemA Nat Nat := ⟨[3], [0], [.lacks 0 0],
  [.eq (.record (.cons 0 (.base 0) .nil) [0]) (.record .nil [1]),
   .eq (.tvar 4) (.tvar 3), .lacks 0 0]⟩

/-- `x4 := x3`, `x5 := T7(Int)`, `r1 := { 0: Int, ...r0 }`. -/
def candidate : SubstA Nat Nat :=
  ⟨[(4, .tvar 3), (5, .app 7 (.cons (.base 0) .nil))],
   [(1, (.cons 0 (.base 0) .nil, [0]))]⟩

/-- The check accepts `candidate`, and the requirement on `x5`. -/
theorem candidate_accepted : RigidD problem ∧
    G0Accepts same problem candidate ∧
    ∀ t ∈ [TExprA.tvar 5],
      AskAccepted table prims same problem.D candidate t := by
  simp [problem, candidate, RigidD, G0Accepts, GenericA, SubstA.tyKeys,
    SubstA.rowKeys, AvoidsA, AvoidsFA, AvoidsArgsA, AtomAccepted, substTA,
    substFA, expandTailsA, rowOfA, List.lookup, FieldsA.append, canonA,
    canonFA, canonArgsA, same, FieldsA.toList, FieldsA.ofList, DefinedA,
    DefinedFA, DefinedArgsA, FieldsA.labels, ListsLacks, RowLacks,
    AskAccepted, JudgedHolds, JudgedHoldsArgs, not_holder, prims]
  simp [table]

/-- PG6 applied to it, with one base added. -/
example : ∃ (T₁ : Table Nat (Option Nat)) (kind₁ : Option Nat → BaseKind),
    ∀ θR : AssignA Nat (Option Nat),
      (∀ n ∈ problem.rigidTy, FinGA (θR.ty n)) →
      (∀ r ∈ problem.rigidRow, FinGA (.record (θR.row r))) →
      SatA θR (problem.mapBase some).D → ∃ θF, FinAssignA θF ∧
        SatA (combineA (problem.mapBase some) θR θF)
          (problem.mapBase some).B ∧
        ∀ t ∈ [TExprA.tvar 5], ∃ g,
          evalA (combineA (problem.mapBase some) θR θF)
            (t.mapBase some) = some g ∧ JHolds T₁ kind₁ g := by
  have hi : Function.Injective (some : Nat → Option Nat) :=
    fun _ _ h => by simpa using h
  obtain ⟨T₁, k₁, h1, h2, _⟩ := extension_exists table prims _ some hi
  have ⟨hR, hG, hA⟩ := candidate_accepted
  exact ⟨T₁, k₁, pg6 table prims same problem _ candidate hR hG hA _ some hi
    T₁ k₁ h1 h2⟩

end Composition.App.G0Inhabited
