/-
Interface controls for statements round 3 (records, approved
2026-12-12, docs/plans/2026-12-12-effects-statements-records.md), part
2: non-vacuity instances of the restated statements (every hypothesis
met at once, and the conclusion computed, on a package with a record of
depth 3, an arrow field with an effect row and a record tail bound in
the rows map); the new `tyEqB`, `wrTy` and `typeHead` arms on the
inventory's shapes; and IDX3's three separating examples. Closed by
kernel `decide` and `rfl`; no proof of any statement.
-/
import Effects.Statements.Controls.Records

namespace Effects.Controls.Records

open Effects

/-! ### The instance -/

/-- `Log`, recorded, with a written N mark. -/
def logM : MLab := ⟨.eff 0, [], .written .n⟩

/-- `{1: {3: {5: Int}}, 2: x0 →⟨Log | e6⟩ Unit | x4}`: depth 3, an arrow
field with an effect row, tail x4 bound in the rows map. -/
def mI : MTy :=
  .record [(1, .record [(3, .record [(5, .base .int)] [])] []),
    (2, .arrow (.var (.flex 0)) ⟨[logM], some (.fresh 6)⟩ (.base .unit))] [.flex 4]

/-- Type 0 ↦ Int; rows 4 ↦ `{8: Bool, 9: {10: Unit →⟨Fail(Int)⟩ Unit} | r9}`
(a nested record with a keyed `Fail` in an arrow field); effect 6 ↦ ⟨⟩. -/
def pI : Pkg :=
  ⟨[(0, .base .int)],
    [(4, ⟨[(8, .base .bool), (9, .record [(10, .arrow (.base .unit)
      ⟨[⟨.fail, [.base .int], .n⟩], .closed⟩ (.base .unit))] [])], [.rigid 9]⟩)],
    [(6, ⟨[], .closed⟩)], []⟩

/-- Flexible 0 (type) and 4 (record row); nothing forced. -/
def prI : Problem := ⟨[(0, .type), (4, .row)], []⟩

/-- H5c and H5c-rec are not vacuous: `mI` (a record) meets both
hypotheses on `pI`, reads, and the conclusion holds. -/
theorem H5c_inhabited :
    RecTailsUntyped pI mI ∧ LabelsDisjointAt pI mI ∧
    ∃ x, underTy pI mI = some x ∧
      substRT (eraseSub pI) (eraseM mI) = some (eraseTy x) :=
  ⟨by unfold RecTailsUntyped; decide, by unfold LabelsDisjointAt; decide, _, rfl, rfl⟩

/-- H5-types is not vacuous: every hypothesis holds on `prI`, `pI`, `mI`
and the conclusion holds. -/
theorem H5_types_inhabited :
    FlexSortsApart prI pI ∧
    (∀ v ∈ flexVarsM mI, v ∈ prI.flex.map (·.1)) ∧
    (∀ v ∈ recTailsM mI, v ∈ prI.flex.map (·.1)) ∧
    RecTailsUntyped (settlePkg (complete prI pI)) mI ∧
    LabelsDisjointAt (settlePkg (complete prI pI)) mI ∧
    ∃ x, underTy (settlePkg (complete prI pI)) mI = some x ∧
      substRT (fun v => ((witnessSub prI (complete prI pI) v).map
        (readB (sortOf prI v))).map settleRT) (eraseM mI) = some (eraseTy x) :=
  ⟨by unfold FlexSortsApart; decide, by decide, by decide,
    by unfold RecTailsUntyped; decide, by unfold LabelsDisjointAt; decide, _, rfl, rfl⟩

/-- B1a is not vacuous: `i3j` (scanning the rows map) passes on `pI`,
and all three conclusions hold, the rows-map image included. -/
theorem B1a_inhabited :
    i3j pI = true ∧
    (∀ x ∈ imagesTy (settlePkg (complete prI pI)),
      wkTy (fillTy (fun _ => emptyRow) x) = true) ∧
    (∀ x ∈ imagesRow (settlePkg (complete prI pI)),
      wkRow (fillRow (fun _ => emptyRow) x) = true) ∧
    (∀ r ∈ imagesRec (settlePkg (complete prI pI)),
      wkTy (fillTy (fun _ => emptyRow) r.ty) = true) := by decide

/-- B1b is not vacuous: `equal mI mI` meets I3 (j) and record check 3,
reads, carries no FailConcrete, and every obligation read is keyed. -/
theorem B1b_inhabited :
    i3j pI = true ∧ rec3 [.equal mI mI] = true ∧
    (oblsOf (complete prI pI) [.equal mI mI]).isSome = true ∧
    ((oblsOf (complete prI pI) [.equal mI mI]).getD []).all
      (wkObl fun _ => emptyRow) = true := by decide

/-- N2 and `eraseRec_agrees` on the rows image of `pI`. -/
example : typeHead (.record [(9, .base .int), (8, .base .int)] []) = some (.record [8, 9]) ∧
    typeHead (.record [(8, .base .int)] [.rigid 0]) = none ∧
    (pI.rows.map fun b => rtCode (eraseRec b.2)) =
      pI.rows.map fun b => rtCode (.record
        (sortFields (b.2.fields.map fun f => (f.1, eraseTy f.2))) (isort tvarLe b.2.tails)) := by
  decide

/-! ### The new arms on the inventory's shapes -/

/-- `tyEqB`: closed (order ignored), open (tails sorted, compared),
empty, duplicate label (kept and compared in stable order), nested. -/
example :
    tyEqB (.record [(8, .base .int), (7, .base .bool)] [])
      (.record [(7, .base .bool), (8, .base .int)] []) = true ∧
    tyEqB (.record [(7, .base .int)] [.rigid 2, .rigid 1])
      (.record [(7, .base .int)] [.rigid 1, .rigid 2]) = true ∧
    tyEqB (.record [(7, .base .int)] [.rigid 1]) (.record [(7, .base .int)] []) = false ∧
    tyEqB (.record [] []) (.record [] []) = true ∧
    tyEqB (.record [] []) (.base .unit) = false ∧
    tyEqB (.record [(7, .base .int), (7, .base .bool)] [])
      (.record [(7, .base .int), (7, .base .bool)] []) = true ∧
    tyEqB (.record [(7, .base .int), (7, .base .bool)] [])
      (.record [(7, .base .bool), (7, .base .int)] []) = false ∧
    tyEqB (.record [(7, .base .int)] []) (.record [(7, .base .int), (7, .base .int)] []) = false ∧
    tyEqB (.record [(1, .record [(3, .base .int), (2, .base .text)] [])] [])
      (.record [(1, .record [(2, .base .text), (3, .base .int)] [])] []) = true ∧
    tyEqB (.record [(1, .record [(3, .base .int)] [])] [])
      (.record [(1, .record [(3, .base .bool)] [])] []) = false := by decide

/-- `typeHead`: closed sorted with duplicates, empty, open none. -/
example :
    typeHead (.record [(8, .base .int), (7, .base .int), (8, .base .bool)] []) =
      some (.record [7, 8, 8]) ∧
    typeHead (.record [] []) = some (.record []) ∧
    typeHead (.record [(7, .base .int)] [.rigid 0]) = none := by decide

/-- `wrTy`: fields sorted then paired; labels and tails not read. -/
example :
    wrTy (.record [(8, fLog), (7, .base .int)] [.hole 1])
      (.record [(7, .base .int), (8, fLog)] []) = true ∧
    wrTy (.record [(1, .record [(8, fOpen)] [])] [])
      (.record [(1, .record [(8, fLog)] [])] []) = false ∧
    wrTy (.record [] []) (.record [(7, fOpen)] []) = true := by decide

/-! ### IDX3: three separating examples -/

/-- `Option` equality under a Boolean equality. -/
def optB {α : Type} (eq : α → α → Bool) : Option α → Option α → Bool
  | none, none => true
  | some a, some b => eq a b
  | _, _ => false

/-- An index from a package's lists (keys inserted in order, first wins). -/
def idxOf (P : Pkg) : Idx :=
  ⟨P.types.foldl (fun t b => t.insertIfAbsent b.1 b.2) .leaf,
    P.rows.foldl (fun t b => t.insertIfAbsent b.1 b.2) .leaf,
    P.effects.foldl (fun t b => t.insertIfAbsent b.1 b.2) .leaf,
    P.marks.foldl (fun t b => t.insertIfAbsent b.1 b.2) .leaf⟩

/-- Variant (1): `forceAll` with insert-if-absent. -/
def forceIfAbsent (pr : Problem) (input I : Idx) : Idx :=
  { I with effects := pr.forced.foldl (fun effs f =>
      match srcImageR (trieReader input) f.2 with
      | some img => effs.insertIfAbsent f.1 img
      | none => effs) I.effects }

/-- Variant (2): the counter does not advance on a skipped duplicate. -/
def bindNoAdvance (I : Idx) : Nat → List (Nat × VSort) → Idx
  | _, [] => I
  | k, (v, .type) :: rest =>
      if (I.types.find v).isSome then bindNoAdvance I k rest
      else bindNoAdvance { I with types := I.types.insert v (.var (.hole k)) } (k + 1) rest
  | k, (v, .row) :: rest =>
      if (I.rows.find v).isSome then bindNoAdvance I k rest
      else bindNoAdvance { I with rows := I.rows.insert v ⟨[], [.hole k]⟩ } (k + 1) rest

/-- Variant (3): `forceAll` reading sources from the index being built. -/
def forceFromBuilt (pr : Problem) (I : Idx) : Idx :=
  { I with effects := pr.forced.foldl (fun effs f =>
      match srcImageR ⟨I.types.find, I.rows.find, effs.find, I.marks.find⟩ f.2 with
      | some img => effs.insert f.1 img
      | none => effs) I.effects }

/-- Effect rows A = ⟨Log⟩ and B = ⟨⟩. -/
def rowA : HRow := ⟨[logL], .closed⟩
def rowB : HRow := ⟨[], .closed⟩

/-- (1) Forced key 5 already bound to A, source 0 ↦ B: the model's
prepend shadows (5 ↦ B); insert-if-absent keeps A. -/
example :
    let pr : Problem := ⟨[], [(5, .fresh 0)]⟩
    let I := idxOf ⟨[], [], [(5, rowA), (0, rowB)], []⟩
    optB rowBEq ((completeI pr I).effects.find 5) ((complete pr (toPkg I)).effects.lookup 5) ∧
    !optB rowBEq ((forceIfAbsent pr I I).effects.find 5)
      ((complete pr (toPkg I)).effects.lookup 5) := by decide

/-- (2) `pr.flex = [(0, type), (0, type), (1, type)]`, empty input: the
model gives 1 ↦ hole 2; the non-advancing counter gives hole 1. -/
example :
    let pr : Problem := ⟨[(0, .type), (0, .type), (1, .type)], []⟩
    let I := idxOf ⟨[], [], [], []⟩
    optB tyBEq ((completeI pr I).types.find 1) ((complete pr (toPkg I)).types.lookup 1) ∧
    optB tyBEq ((complete pr (toPkg I)).types.lookup 1) (some (.var (.hole 2))) ∧
    !optB tyBEq ((bindNoAdvance I 0 pr.flex).types.find 1)
      ((complete pr (toPkg I)).types.lookup 1) := by decide

/-- (3) `forced [(1, fresh 9), (5, fresh 1)]`, input 9 ↦ A, 1 ↦ B: the
model gives 5 the input image of 1 (B); reading the built map gives A. -/
example :
    let pr : Problem := ⟨[], [(1, .fresh 9), (5, .fresh 1)]⟩
    let I := idxOf ⟨[], [], [(9, rowA), (1, rowB)], []⟩
    optB rowBEq ((completeI pr I).effects.find 5) ((complete pr (toPkg I)).effects.lookup 5) ∧
    optB rowBEq ((complete pr (toPkg I)).effects.lookup 5) (some rowB) ∧
    !optB rowBEq ((forceFromBuilt pr I).effects.find 5)
      ((complete pr (toPkg I)).effects.lookup 5) := by decide

end Effects.Controls.Records
