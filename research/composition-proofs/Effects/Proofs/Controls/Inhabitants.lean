/-
Inhabitants of the hypotheses of D3, R1-gen, R1-W, R6's argument-reading
part and R5 (dossier §5, "Hypotheses": each hypothesis set gets a
constructed inhabitant with a non-trivial carrier), added in the
completed-dossier review (revision 4). The rows carry nested argument
types, rigid tails and swaps, and each control applies the proved
`_holds` theorem to them, so the theorem is used, not only stated.
-/
import Effects.Proofs.Rows
import Effects.Proofs.Types
import Effects.Examples

namespace Effects.Controls

open Effects Effects.Examples

/-- `Int`. -/
def intT : Ty := .base .int
/-- `Log(Int)`. -/
def logInt : Lab := lab1 logE intT
/-- `Ask` with mark N. -/
def askN : Lab := lab0 askE .n
/-- A nested, well-keyed argument: `arrow Int ⟨Ask, Fail(Int)⟩ Int`. -/
def nestArg : Ty := .arrow intT ⟨[askN, ⟨.fail, [intT], .n⟩], .closed⟩ intT
/-- `Log(arrow Int ⟨Ask, Fail(Int)⟩ Int)`. -/
def logNest : Lab := lab1 logE nestArg

/-- A handler type with a nested argument, a rigid mark, a rigid R tail
and an owned C. -/
def handlerT : Ty :=
  .handler logE [nestArg] (.j [0]) ⟨[logNest, askN], .rigid 3⟩
    (some ⟨[logInt], .closed⟩)

/-- §5 hypotheses, D3: `WellKeyedTy` holds on a non-trivial handler type,
and D3's reflexivity applies to it. -/
theorem D3_inhabited : WellKeyedTy handlerT ∧ TyEq handlerT handlerT :=
  ⟨by decide, D3_holds.2.2 handlerT (by decide)⟩

/-- ⟨Log(nested), Ask | ϱ1⟩. -/
def swapX : ERow := ⟨[logNest, askN], .rigid 1⟩
/-- ⟨Ask, Log(nested) | ϱ1⟩. -/
def swapY : ERow := ⟨[askN, logNest], .rigid 1⟩

/-- §5 hypotheses, R1-W: every label's arguments are well keyed, and the
rows are equal under noMarks and full although their labels are
swapped. -/
theorem R1_W_inhabited :
    (∀ a ∈ swapX.labels, WellKeyedLab a) ∧
    (∀ a ∈ swapY.labels, WellKeyedLab a) ∧
    RowEqW .noMarks swapX swapY ∧ RowEqW .full swapX swapY := by decide

/-- §5 hypotheses, R1-gen at R_noMarks: KeyPER (from R6_args), ReflOn on
both rows, and R1-gen then yields the Eqv derivation for the swap. -/
theorem R1_gen_inhabited :
    ReflOn R_noMarks swapX ∧ ReflOn R_noMarks swapY ∧
    Eqv keyW R_noMarks swapX swapY := by
  have hx : ReflOn R_noMarks swapX := by
    unfold ReflOn R_noMarks ArgsEq TyEq; decide
  have hy : ReflOn R_noMarks swapY := by
    unfold ReflOn R_noMarks ArgsEq TyEq; decide
  exact ⟨hx, hy, ((R1_gen_holds Lab LabelKey keyW R_noMarks swapX swapY
    R6_args_holds.1 hx hy).1 (by decide)).2.2⟩

/-- ⟨Log(nested)⟩. -/
def srcC : ERow := ⟨[logNest], .closed⟩
/-- ⟨Ask, Log(nested), Log(Int) | ϱ2⟩. -/
def tgtC : ERow := ⟨[askN, logNest, logInt], .rigid 2⟩
/-- ⟨Log(nested), Ask | ϱ2⟩. -/
def srcR : ERow := ⟨[logNest, askN], .rigid 2⟩
/-- ⟨Ask, Log(nested) | ϱ2⟩. -/
def tgtR : ERow := ⟨[askN, logNest], .rigid 2⟩

/-- §5 hypotheses, R6's argument-reading part at the call site, closed
source: `R6Hyp` holds, the consumption is accepted, and R6_args yields
R2's extension ε. -/
theorem R6_args_closed_inhabited :
    R6Hyp true srcC tgtC ∧ E2Row keyW R_noMarks edgeW true srcC tgtC ∧
    ∃ ε : ERow, Eqv keyW R_noMarks ⟨srcC.labels ++ ε.labels, ε.tail⟩ tgtC :=
  ⟨by decide, by decide,
    (((R6_args_holds.2.2 .atCall (by decide) srcC tgtC (by decide)).1
      (.inl rfl)).1 (by decide)).1⟩

/-- §5 hypotheses, R6's argument-reading part at the call site, rigid
source: R6_args yields R4's Eqv and edges for a swap. -/
theorem R6_args_rigid_inhabited :
    R6Hyp true srcR tgtR ∧ E2Row keyW R_noMarks edgeW true srcR tgtR ∧
    Eqv keyW R_noMarks srcR tgtR ∧ EdgesHold keyW edgeW srcR tgtR :=
  ⟨by decide, by decide,
    (((R6_args_holds.2.2 .atCall (by decide) srcR tgtR (by decide)).2.2
      2 rfl).1.1 (by decide))⟩

/-- ⟨Log(Int), Ask⟩. -/
def r5S : ERow := ⟨[logInt, askN], .closed⟩
/-- ⟨Ask, Log(Int)⟩. -/
def r5S' : ERow := ⟨[askN, logInt], .closed⟩

/-- `ReflOn R_full` on a row, by deciding its unfolded form. -/
theorem reflFull_r5S : ReflOn R_full r5S := by
  unfold ReflOn R_full ArgsEq TyEq SameTerm; decide
/-- `ReflOn R_full` on the swapped row. -/
theorem reflFull_r5S' : ReflOn R_full r5S' := by
  unfold ReflOn R_full ArgsEq TyEq SameTerm; decide

/-- §5 hypotheses, R5 at R_full with edgeW: all twelve hypotheses hold
with a real swap on both sides, and R5 transfers the edges. -/
theorem R5_inhabited :
    Eqv keyW R_full r5S r5S' ∧
    (EdgesHold keyW edgeW r5S r5S ↔ EdgesHold keyW edgeW r5S' r5S') :=
  ⟨.swap (by decide),
    (R5_holds.1 Lab LabelKey keyW R_full edgeW r5S r5S' r5S r5S'
      TypesC.keyPER_full R5_holds.2 (.swap (by decide)) (.swap (by decide))
      (by decide) (by decide) (by decide) (by decide)
      reflFull_r5S reflFull_r5S' reflFull_r5S reflFull_r5S').2⟩

end Effects.Controls
