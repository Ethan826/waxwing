/-
Controls for CC and CH (statements round 3, records, Part 2 (b)):
non-vacuity. One concrete element, the depth-3 record `mI` on the
package `pI` (Effects.Statements.Controls.RecordsInhabited), with a
fresh type binding (flexible 7, absent from `pI`), a fresh record-row
binding (flexible 8) and a forced tail (11 copies the input image of
fresh 6). The emitted completed index is the model's completion of
`pI` built as a trie (`idxOf`), and the kernel decides `idxBEq` true.
The first obligation reads through bindings `pI` already has; the
second and third read only through completion: flexible 7 through its
fresh hole and the entry row through the forced tail. Closed by kernel
`decide`.
-/
import Effects.Proofs.Index
import Effects.Statements.Controls.RecordsInhabited

namespace Effects.Controls

open Effects
open Effects.Controls.Records (mI pI idxOf)

/-- Flexible 0 and 7 (types), 4 and 8 (record rows); forced tail 11
copies fresh 6. -/
def prIx : Problem := ⟨[(0, .type), (4, .row), (7, .type), (8, .row)], [(11, .fresh 6)]⟩

/-- The element's index: `pI` as tries. -/
def idxIx : Idx := idxOf pI

/-- The emitted completed index: the model's completion of the
element's package, as tries. -/
def idxCuIx : Idx := idxOf (complete prIx (toPkg idxIx))

/-- Two chunks: the record `mI` equal to itself and a fresh-hole type
equal to itself; the entry row of the forced tail. -/
def chunksIx : List (List MObl) :=
  [[.equal mI mI, .equal (.var (.flex 7)) (.var (.flex 7))], [.entry ⟨[], some (.fresh 11)⟩]]

/-- The one-time completion check succeeds on the control. -/
theorem idxBEq_ctrl : idxBEq (completeI prIx idxIx) idxCuIx = true := by decide

/-- Without completion, the second and third obligations have no
reading: the control depends on the fresh binding and the forced
tail. -/
theorem chunks_need_completion :
    (oblsOf (toPkg idxIx) [.equal (.var (.flex 7)) (.var (.flex 7))]).isNone = true ∧
    (oblsOf (toPkg idxIx) [.entry ⟨[], some (.fresh 11)⟩]).isNone = true := by decide

/-- CC is not vacuous: its hypothesis holds on the control, and the
trie reading of the emitted index reads every obligation. -/
theorem CC_ctrl :
    oblsOfR (trieReader idxCuIx) chunksIx.flatten =
        oblsOf (complete prIx (toPkg idxIx)) chunksIx.flatten ∧
      (oblsOf (complete prIx (toPkg idxIx)) chunksIx.flatten).isSome = true :=
  ⟨CC_holds prIx idxIx idxCuIx chunksIx.flatten idxBEq_ctrl, by decide⟩

/-- CH is not vacuous: the chunked status is `some true`, so part (b)
gives W3 for the element. -/
theorem CH_ctrl :
    elemStatus (trieReader idxCuIx) chunksIx = some true ∧
      W3 [(prIx, chunksIx.flatten, toPkg idxIx)] := by
  have hs : elemStatus (trieReader idxCuIx) chunksIx = some true := by decide
  exact ⟨hs, (CH_holds prIx idxIx idxCuIx chunksIx idxBEq_ctrl).2 (by rw [hs]; decide)⟩

end Effects.Controls
