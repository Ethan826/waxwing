/-
Controls for H5 (statements round 2, Part 3; restated at every depth by
statements round 3, records N1): non-vacuity of H5b, H5c, H5c-rec
(twice: the second where the splice orders differ) and H5-types. Each
exhibits a concrete instance that meets every hypothesis and applies the
proved theorem to it. The record instances are of depth 2 or more: the
depth-3 record `mI` on `pI` (Effects.Statements.Controls.RecordsInhabited)
and a depth-2 splice instance. H5a and H5d have no hypotheses. Closed by
kernel `decide` and `rfl`.
-/
import Effects.Proofs.Built
import Effects.Statements.Controls.RecordsInhabited

namespace Effects.Controls

open Effects
open Effects.Controls.Records (mI pI prI)
/-- Variable 0 bound to type hole 3; variable 1 bound to the record row
`{5: Bool | r0, h4}`. -/
def pkgH : Pkg :=
  ⟨[(0, .var (.hole 3))], [(1, ⟨[(5, .base .bool)], [.rigid 0, .hole 4]⟩)], [], []⟩

/-- Flexible variables 0 (type), 1 (record row) and 2 (type, unbound
in `pkgH`). -/
def probH : Problem := ⟨[(0, .type), (1, .row), (2, .type)], []⟩

/-- H5b is not vacuous: its hypotheses hold for a variable completion
binds to a fresh hole (2, read back as `free 5`) and for one bound to a
record row (1, inlined), and the conclusion holds for both. -/
theorem H5b_inhabited :
    (probH.flex.map (·.1)).Nodup ∧ (2, VSort.type) ∈ probH.flex ∧
    (1, VSort.row) ∈ probH.flex ∧ FlexSortsApart probH pkgH ∧
    witnessSub probH (complete probH pkgH) 2 = some (.free 5) ∧
    witnessSub probH (complete probH pkgH) 1 =
      some (.inline (.record [(5, .base .bool)] [.rigid 0, .hole 4])) ∧
    (witnessSub probH (complete probH pkgH) 2).map (readB .type) =
      eraseSub (complete probH pkgH) 2 ∧
    (witnessSub probH (complete probH pkgH) 1).map (readB .row) =
      eraseSub (complete probH pkgH) 1 :=
  have hd : (probH.flex.map (·.1)).Nodup := by decide
  have hs : FlexSortsApart probH pkgH := by unfold FlexSortsApart; decide
  ⟨hd, by decide, by decide, hs, rfl, rfl,
    H5b_holds _ _ _ _ hd (by decide) hs, H5b_holds _ _ _ _ hd (by decide) hs⟩

/-- H5b is not vacuous on records of depth 2: in `prI` and `pI`, the
row variable 4 is bound to a record holding a record, and its witness,
read back, is the completed package's erasure. -/
theorem H5b_inhabited_records :
    (prI.flex.map (·.1)).Nodup ∧ (4, VSort.row) ∈ prI.flex ∧ FlexSortsApart prI pI ∧
    (witnessSub prI (complete prI pI) 4).map (readB .row) =
      eraseSub (complete prI pI) 4 :=
  have hd : (prI.flex.map (·.1)).Nodup := by decide
  have hs : FlexSortsApart prI pI := by unfold FlexSortsApart; decide
  ⟨hd, by decide, hs, H5b_holds _ _ _ _ hd (by decide) hs⟩

/-- N1's hypotheses hold for `mI` on `pI`. -/
theorem mI_untyped : RecTailsUntyped pI mI := by unfold RecTailsUntyped; decide
/-- N1's hypotheses hold for `mI` on `pI`. -/
theorem mI_disjoint : LabelsDisjointAt pI mI := by unfold LabelsDisjointAt; decide

/-- H5c is not vacuous: the depth-3 record `mI` meets both hypotheses
on `pI`, reads, and the conclusion holds. -/
theorem H5c_inhabited :
    RecTailsUntyped pI mI ∧ LabelsDisjointAt pI mI ∧
    ∃ x, underTy pI mI = some x ∧
      substRT (eraseSub pI) (eraseM mI) = some (eraseTy x) :=
  ⟨mI_untyped, mI_disjoint, _, rfl, H5c_holds _ _ _ mI_untyped mI_disjoint rfl⟩

/-- The own fields and tails of `mI`. -/
def fieldsI : List (Nat × MTy) :=
  [(1, .record [(3, .record [(5, .base .int)] [])] []),
    (2, .arrow (.var (.flex 0)) ⟨[Records.logM], some (.fresh 6)⟩ (.base .unit))]

/-- `mI` is the record of `fieldsI` and the tail `x4`. -/
theorem mI_eq : mI = .record fieldsI [.flex 4] := rfl

/-- H5c-rec is not vacuous: `mI`, a record of depth 3 with a flexible
tail bound in the rows map to a record holding a record, meets both
hypotheses, reads, and the conclusion holds. -/
theorem H5c_rec_inhabited :
    RecTailsUntyped pI (.record fieldsI [.flex 4]) ∧
    LabelsDisjointAt pI (.record fieldsI [.flex 4]) ∧
    ∃ x, underTy pI (.record fieldsI [.flex 4]) = some x ∧
      substRT (eraseSub pI) (eraseM (.record fieldsI [.flex 4])) = some (eraseTy x) :=
  ⟨mI_untyped, mI_disjoint, _, rfl, H5c_rec_holds _ _ _ _ mI_untyped mI_disjoint rfl⟩

/-- Variable 1 bound to the record row `{4: Int}`, variable 2 to
`{3: {6: Bool}}`, a record holding a record. -/
def pkgS : Pkg :=
  ⟨[], [(1, ⟨[(4, .base .int)], []⟩),
    (2, ⟨[(3, .record [(6, .base .bool)] [])], []⟩)], [], []⟩

/-- `{9: {7: Text} | x2, x1}`: depth 2, own label 9 sorts after both
tail labels, and the flexible tails are recorded out of sorted order. -/
def mS : MTy := .record [(9, .record [(7, .base .text)] [])] [.flex 2, .flex 1]

/-- H5c-rec is not vacuous where the splice orders differ: two flexible
tails that each add fields, recorded out of sorted order, so that
splicing in recorded order and in sorted order give the fields in
different orders before sorting; the records are of depth 2. -/
theorem H5c_rec_inhabited_splice :
    RecTailsUntyped pkgS mS ∧ LabelsDisjointAt pkgS mS ∧
    ∃ x, underTy pkgS mS = some x ∧
      substRT (eraseSub pkgS) (eraseM mS) = some (eraseTy x) :=
  have ht : RecTailsUntyped pkgS mS := by unfold RecTailsUntyped; decide
  have hl : LabelsDisjointAt pkgS mS := by unfold LabelsDisjointAt; decide
  ⟨ht, hl, _, rfl, H5c_rec_holds _ _ _ _ ht hl rfl⟩

/-- The splice orders do differ in `H5c_rec_inhabited_splice`: Package's
recorded order splices label 3 before 4, Candidate's sorted order 4
before 3. -/
theorem splice_orders_differ :
    ([MVarT.flex 2, .flex 1].filterMap (tailUnder pkgS)).flatMap
        (fun r => r.fields.map (·.1)) = [3, 4] ∧
      (isort tvarLe [TVar.hole 2, .hole 1]) = [.hole 1, .hole 2] := by decide

/-- H5-types is not vacuous: on `prI`, `pI` and the depth-3 record `mI`,
every hypothesis holds and the conclusion holds. -/
theorem H5_types_inhabited :
    FlexSortsApart prI pI ∧
    (∀ v ∈ flexVarsM mI, v ∈ prI.flex.map (·.1)) ∧
    (∀ v ∈ recTailsM mI, v ∈ prI.flex.map (·.1)) ∧
    RecTailsUntyped (settlePkg (complete prI pI)) mI ∧
    LabelsDisjointAt (settlePkg (complete prI pI)) mI ∧
    ∃ x, underTy (settlePkg (complete prI pI)) mI = some x ∧
      substRT (fun v => ((witnessSub prI (complete prI pI) v).map
        (readB (sortOf prI v))).map settleRT) (eraseM mI) = some (eraseTy x) :=
  have hs : FlexSortsApart prI pI := by unfold FlexSortsApart; decide
  have hv : ∀ v ∈ flexVarsM mI, v ∈ prI.flex.map (·.1) := by decide
  have hr : ∀ v ∈ recTailsM mI, v ∈ prI.flex.map (·.1) := by decide
  have hT : RecTailsUntyped (settlePkg (complete prI pI)) mI := by
    unfold RecTailsUntyped; decide
  have hD : LabelsDisjointAt (settlePkg (complete prI pI)) mI := by
    unfold LabelsDisjointAt; decide
  ⟨hs, hv, hr, hT, hD, _, rfl, H5_types_holds _ _ _ _ hs hv hr hT hD rfl⟩

/-- `{1: {3: Int | x2}}`: the inner record node carries the flexible
tail x2. -/
def mN : MTy := .record [(1, .record [(3, .base .int)] [.flex 2])] []

/-- Row variable 2 bound to `{4: {6: Bool}}`, a record holding a record. -/
def pkgN : Pkg := ⟨[], [(2, ⟨[(4, .record [(6, .base .bool)] [])], []⟩)], [], []⟩

/-- Flexible 2, of row sort. -/
def probN : Problem := ⟨[(2, .row)], []⟩

/-- H5c is not vacuous where N1 holds non-trivially at an inner node:
the inner record of `mN` has a flexible tail bound in the rows map,
whose image adds label 4 beside the node's own label 3. -/
theorem H5c_inhabited_inner :
    RecTailsUntyped pkgN mN ∧ LabelsDisjointAt pkgN mN ∧
    keptRecTailsM mN = [2] ∧
    ∃ x, underTy pkgN mN = some x ∧
      substRT (eraseSub pkgN) (eraseM mN) = some (eraseTy x) :=
  have ht : RecTailsUntyped pkgN mN := by unfold RecTailsUntyped; decide
  have hl : LabelsDisjointAt pkgN mN := by unfold LabelsDisjointAt; decide
  ⟨ht, hl, by decide, _, rfl, H5c_holds _ _ _ ht hl rfl⟩

/-- H5-types is not vacuous where N1 holds non-trivially at an inner
node: x2, listed as a row variable, is the inner node's tail. -/
theorem H5_types_inhabited_inner :
    FlexSortsApart probN pkgN ∧
    (∀ v ∈ flexVarsM mN, v ∈ probN.flex.map (·.1)) ∧
    (∀ v ∈ recTailsM mN, v ∈ probN.flex.map (·.1)) ∧
    RecTailsUntyped (settlePkg (complete probN pkgN)) mN ∧
    LabelsDisjointAt (settlePkg (complete probN pkgN)) mN ∧
    ∃ x, underTy (settlePkg (complete probN pkgN)) mN = some x ∧
      substRT (fun v => ((witnessSub probN (complete probN pkgN) v).map
        (readB (sortOf probN v))).map settleRT) (eraseM mN) = some (eraseTy x) :=
  have hs : FlexSortsApart probN pkgN := by unfold FlexSortsApart; decide
  have hv : ∀ v ∈ flexVarsM mN, v ∈ probN.flex.map (·.1) := by decide
  have hr : ∀ v ∈ recTailsM mN, v ∈ probN.flex.map (·.1) := by decide
  have hT : RecTailsUntyped (settlePkg (complete probN pkgN)) mN := by
    unfold RecTailsUntyped; decide
  have hD : LabelsDisjointAt (settlePkg (complete probN pkgN)) mN := by
    unfold LabelsDisjointAt; decide
  ⟨hs, hv, hr, hT, hD, _, rfl, H5_types_holds _ _ _ _ hs hv hr hT hD rfl⟩

end Effects.Controls
