/-
Interface controls for statements round 3 (records), part 3: the
controls the stage 2 faithfulness review asked for. Closed by kernel
`decide` and `rfl`; no proof of any statement.
-/
import Effects.Statements.Controls.RecordsInhabited

namespace Effects.Controls.Records

open Effects

/-! ### N1 at depth without RecTailsUntyped -/

/-- `{| x0} →⟨⟩ Unit`: the record is an arrow parameter. -/
def mArg : MTy := .arrow (.record [] [.flex 0]) ⟨[], none⟩ (.base .unit)

/-- Key 0 bound to `Int` in the types map and to `{5: Int}` in the rows map. -/
def pBoth : Pkg := ⟨[(0, .base .int)], [(0, ⟨[(5, .base .int)], []⟩)], [], []⟩

/-- H5c without `RecTailsUntyped`. -/
def H5c_noUntyped : Prop :=
  ∀ (P : Pkg) (m : MTy) (x : HTy), LabelsDisjointAt P m → underTy P m = some x →
    substRT (eraseSub P) (eraseM m) = some (eraseTy x)

/-- The package reads `{5: Int}`; Candidate's substitution sees the type
binding and keeps the tail, `{| hole 0}`. -/
theorem H5c_noUntyped_refuted : ¬ H5c_noUntyped := fun h => by
  have := congrArg (Option.map rtCode)
    (h pBoth mArg _ (by unfold LabelsDisjointAt; decide) rfl)
  revert this; decide

/-- The restated hypothesis excludes it. -/
example : ¬ RecTailsUntyped pBoth mArg := by unfold RecTailsUntyped; decide

/-! ### keptRecs against recTailsM -/

/-- `Unit →⟨E0({| x3})⟩ Unit`: a record only inside an effect-label
argument, which `eraseM` drops. -/
def mLabRec : MTy :=
  .arrow (.base .unit) ⟨[⟨.eff 0, [.record [] [.flex 3]], .written .n⟩], none⟩ (.base .unit)

example : keptRecs mLabRec = [] ∧ keptRecTailsM mLabRec = [] ∧ recTailsM mLabRec = [3] := by
  decide

/-! ### N3 end to end -/

/-- `consume call ⟨Fail({a: Int | ?r})⟩ ⟨Fail({a: Int})⟩`, closed rows. -/
def oN3 : Obl :=
  .consume (siteReading .atCall) ⟨[failOpen], .closed⟩ ⟨[failClosed], .closed⟩

/-- It passes at ∅ (`OblOK ∅ oN3` unfolds to the `ConsumeOK` below) and
is Written; under the keep-tail key the left
label loses its partner. -/
example :
    ConsumeOK (siteReading .atCall) (fillRow (fun _ => emptyRow) ⟨[failOpen], .closed⟩)
      (fillRow (fun _ => emptyRow) ⟨[failClosed], .closed⟩) ∧ wrObl oN3 = true ∧
    (partners keyH (⟨[failOpen], .closed⟩ : HRow) ⟨[failClosed], .closed⟩).all
      (·.2.isSome) = true ∧
    (partners keyHKeep (⟨[failOpen], .closed⟩ : HRow) ⟨[failClosed], .closed⟩).all
      (·.2.isSome) = false := by
  decide

/-- The pass at ∅ stated as `OblOK` itself. -/
example : OblOK (fun _ => emptyRow) oN3 := by
  show ConsumeOK _ (fillRow _ _) (fillRow _ _); decide

/-! ### N6 (B3a) with nested record tails -/

/-- Rows 4 ↦ `{9: {10: Int | h2} | h3, r9}`; rows 6 ↦ `{| h7}`, a fresh
record binding. -/
def pN6 : Pkg :=
  ⟨[], [(4, ⟨[(9, .record [(10, .base .int)] [.hole 2])], [.hole 3, .rigid 9]⟩),
    (6, ⟨[], [.hole 7]⟩)], [], []⟩

/-- `{1: {| x4}, 2: {| x6} | x4}`. -/
def mN6 : MTy := .record [(1, .record [] [.flex 4]), (2, .record [] [.flex 6])] [.flex 4]

/-- Reading through the settled package is reading then settling. -/
example : optB tyBEq (underTy (settlePkg pN6) mN6) ((underTy pN6 mN6).map settleTy) = true ∧
    (underTy pN6 mN6).isSome = true := by decide

/-! ### wrTy with a duplicate label -/

/-- Stable sorting keeps a repeated label's fields in written order, so
the pairing depends on that order. -/
example :
    wrTy (.record [(7, fOpen), (7, .base .int)] []) (.record [(7, fLog), (7, .base .int)] [])
      = false ∧
    wrTy (.record [(7, fOpen), (7, .base .int)] []) (.record [(7, .base .int), (7, fLog)] [])
      = true := by decide

/-! ### CC and CH on a nonempty element -/

/-- The H5 instance's package as an index, and two chunks: `equal mI mI`
and a Consume reading the bound effect 6. -/
def iI : Idx := idxOf pI
def csI : List (List MObl) :=
  [[.equal mI mI], [.consume .atCall false false ⟨[logM], none⟩ ⟨[logM], some (.fresh 6)⟩]]

/-- The completion check passes; the chunked status equals the model's
status on the whole reading, `some true`. -/
example :
    idxBEq (completeI prI iI) (completeI prI iI) = true ∧
    elemStatus (trieReader (completeI prI iI)) csI = some true ∧
    (oblsOf (complete prI (toPkg iI)) csI.flatten).map (fun os => decide (Written os)) =
      some true := by decide

/-- `{f: fOpen}` against `{f: fLog}`, read: not Written. -/
def mNotW : MObl :=
  .equal (.record [(7, .arrow (.base .unit) ⟨[], some (.fresh 6)⟩ (.base .unit))] [])
    (.record [(7, .arrow (.base .unit) ⟨[logM], none⟩ (.base .unit))] [])

/-- CH_mixed: one unread chunk (`unsupported`) and one readable chunk
that is not Written. Both statuses are `none`, so the element is
outside W3's claim, whatever the chunk boundaries. -/
theorem CH_mixed :
    chunkStatus (trieReader (completeI prI iI)) [mNotW] = some false ∧
    elemStatus (trieReader (completeI prI iI)) [[.unsupported], [mNotW]] = none ∧
    (oblsOf (complete prI (toPkg iI)) [.unsupported, mNotW]).map
      (fun os => decide (Written os)) = none := by decide

end Effects.Controls.Records
