/-
Controls for H5 (statements round 2, Part 3): non-vacuity of H5b, H5c,
H5c-rec (twice: the second where the splice orders differ) and
H5-types. Each exhibits a concrete instance that meets every
hypothesis, on a package with a type binding (to a type hole) and a
record-row binding (a field, a rigid tail and a hole tail), and applies
the proved theorem to it. H5a and H5d have no hypotheses. Closed by
kernel `decide` and `rfl`.
-/
import Effects.Proofs.Built

namespace Effects.Controls

open Effects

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

/-- `x0 → T7 r2`: a flexible variable, an effect row and a data type
with a rigid argument. -/
def mtyH : MTy := .arrow (.var (.flex 0)) ⟨[], none⟩ (.data 7 [.var (.rigid 2)] [])

/-- H5c is not vacuous: `pkgH` reads `mtyH`, and the conclusion holds. -/
theorem H5c_inhabited :
    ∃ x, underTy pkgH mtyH = some x ∧
      substRT (eraseSub pkgH) (eraseM mtyH) = some (eraseTy x) :=
  ⟨_, rfl, H5c_holds _ _ _ rfl⟩

/-- Own fields `{9: x0, 2: Text}`, out of label order. -/
def fieldsH : List (Nat × MTy) := [(9, .var (.flex 0)), (2, .base .text)]

/-- Tails: flexible variable 1 (bound to a record row) and rigid 7. -/
def tailsH : List MVarT := [.flex 1, .rigid 7]

/-- H5c-rec is not vacuous: the record `{9: x0, 2: Text | x1, r7}`
meets every hypothesis on `pkgH` (its tail image adds label 5), and the
conclusion holds. -/
theorem H5c_rec_inhabited :
    (∀ v, MVarT.flex v ∈ tailsH → (pkgH.types.lookup v).isNone = true) ∧
    LabelsDisjoint pkgH fieldsH tailsH ∧
    ∃ r, underRec pkgH fieldsH tailsH = some r ∧
      substRT (eraseSub pkgH)
          (.record (sortFields (fieldsH.map fun f => (f.1, eraseM f.2)))
            (isort tvarLe (tailsH.map mvarAsT))) = some (eraseRec r) :=
  have ht : ∀ v, MVarT.flex v ∈ tailsH → (pkgH.types.lookup v).isNone = true := by
    intro v hv
    simp only [tailsH, List.mem_cons, MVarT.flex.injEq, List.not_mem_nil,
      reduceCtorEq, or_false] at hv
    subst hv; rfl
  have hl : LabelsDisjoint pkgH fieldsH tailsH := by unfold LabelsDisjoint; decide
  ⟨ht, hl, _, rfl, H5c_rec_holds _ _ _ _ ht rfl hl⟩

/-- Variable 1 bound to the record row `{4: Int}`, variable 2 to `{3: Bool}`. -/
def pkgS : Pkg :=
  ⟨[], [(1, ⟨[(4, .base .int)], []⟩), (2, ⟨[(3, .base .bool)], []⟩)], [], []⟩

/-- Own fields `{9: Text}`; label 9 sorts after both tail labels. -/
def fieldsS : List (Nat × MTy) := [(9, .base .text)]

/-- Tails: flexible variables 2 and 1, recorded out of sorted order. -/
def tailsS : List MVarT := [.flex 2, .flex 1]

/-- H5c-rec is not vacuous where the splice orders differ: two flexible
tails that each add fields, recorded out of sorted order, so that
splicing in recorded order and in sorted order give the fields in
different orders before sorting. -/
theorem H5c_rec_inhabited_splice :
    (∀ v, MVarT.flex v ∈ tailsS → (pkgS.types.lookup v).isNone = true) ∧
    LabelsDisjoint pkgS fieldsS tailsS ∧
    ∃ r, underRec pkgS fieldsS tailsS = some r ∧
      substRT (eraseSub pkgS)
          (.record (sortFields (fieldsS.map fun f => (f.1, eraseM f.2)))
            (isort tvarLe (tailsS.map mvarAsT))) = some (eraseRec r) :=
  have ht : ∀ v, MVarT.flex v ∈ tailsS → (pkgS.types.lookup v).isNone = true := by
    intro v _; rfl
  have hl : LabelsDisjoint pkgS fieldsS tailsS := by unfold LabelsDisjoint; decide
  ⟨ht, hl, _, rfl, H5c_rec_holds _ _ _ _ ht rfl hl⟩

/-- `x0 → x2`: one flexible variable `pkgH` binds and one that only
completion binds. -/
def mtyT : MTy := .arrow (.var (.flex 0)) ⟨[], none⟩ (.var (.flex 2))

/-- H5-types is not vacuous: sorts are apart, every flexible variable of
`mtyT` is listed, the settled completed package reads it, and the
conclusion holds. -/
theorem H5_types_inhabited :
    FlexSortsApart probH pkgH ∧
    (∀ v ∈ flexVarsM mtyT, v ∈ probH.flex.map (·.1)) ∧
    ∃ x, underTy (settlePkg (complete probH pkgH)) mtyT = some x ∧
      substRT (fun v => ((witnessSub probH (complete probH pkgH) v).map
          (readB (sortOf probH v))).map settleRT) (eraseM mtyT) =
        some (eraseTy x) :=
  have hs : FlexSortsApart probH pkgH := by unfold FlexSortsApart; decide
  have hv : ∀ v ∈ flexVarsM mtyT, v ∈ probH.flex.map (·.1) := by decide
  ⟨hs, hv, _, rfl, H5_types_holds _ _ _ _ hs hv rfl⟩

end Effects.Controls
