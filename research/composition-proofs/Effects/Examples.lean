/-
Sanity checks of the interface's transcriptions, each closed by kernel
`decide`: the dossier's worked examples compute as the dossier says on
the Lean definitions. They prove no statement of §4; they show the
definitions are not vacuous and the examples' premises hold. Written by
the interface owner, with the interface; not to be edited by a proof
agent.
-/
import Effects.Statements

namespace Effects.Examples

open Effects

/-- A label with no arguments and mark `m`. -/
def lab0 (e : ERef) (mk : Term) : Lab := ⟨e, [], mk⟩
/-- A label with one argument and mark N. -/
def lab1 (e : ERef) (p : Ty) : Lab := ⟨e, [p], .n⟩
/-- A closed row. -/
def row (ls : List Lab) : ERow := ⟨ls, .closed⟩

-- Non-vacuity of WellKeyedLab: `Log(Int)` satisfies it, a⋆ does not.
example : WellKeyedLab (lab1 logE (.base .int)) := by decide
example : ¬ WellKeyedLab aStar := by decide

-- D3-R: the keyless arrow is not TyEq to itself.
example : ¬ TyEq starArg starArg := by decide

-- D3-R2: the owned-C handler is TyEq to itself but not WellKeyedTy.
example :
    let h : Ty := .handler logE [] .n (row []) (some (row [aStar]))
    TyEq h h ∧ ¬ WellKeyedTy h := by decide

-- R1-R and R1-W's example: ⟨a⋆⟩ is not RowEqual to itself under R_full
-- or R_noMarks, but is under bareEq.
example : ¬ RowEqW .full (row [aStar]) (row [aStar]) := by decide
example : ¬ RowEqW .noMarks (row [aStar]) (row [aStar]) := by decide
example : RowEqW .bareEq (row [aStar]) (row [aStar]) := by decide

-- R1-gen examples (1) and (2): scoped labels of one key never commute,
-- labels of different keys do.
example :
    ¬ RowEqW .full (row [lab1 logE (.base .int), lab1 logE (.base .text)])
      (row [lab1 logE (.base .text), lab1 logE (.base .int)]) := by decide
example :
    RowEqW .full (row [lab0 logE .n, lab0 askE .n])
      (row [lab0 askE .n, lab0 logE .n]) := by decide

-- R-dir: ⟨Log^M⟩ into ⟨Log^N⟩ is accepted at the call reading, the
-- reverse refused, and the R_full reading refuses both.
example : E2Row keyW R_noMarks edgeW true (row [lab0 logE .m])
    (row [lab0 logE .n]) := by decide
example : ¬ E2Row keyW R_noMarks edgeW true (row [lab0 logE .n])
    (row [lab0 logE .m]) := by decide
example : ¬ E2Row keyW R_full EdgeTop true (row [lab0 logE .m])
    (row [lab0 logE .n]) := by decide

-- R2 (i): rank pairing: Log(Int) pairs with Log(Text) and is refused.
example : ¬ E2Row keyW R_noMarks edgeW true (row [lab1 logE (.base .int)])
    (row [lab1 logE (.base .text), lab1 logE (.base .int)]) := by decide

-- R4-R (p1): ⟨ϱ⟩ into ⟨Log | ϱ⟩ is refused by E2Row, accepted by the
-- withdrawn rule.
example : ¬ E2Row keyW R_noMarks edgeW true ⟨[], .rigid 0⟩
    ⟨[lab0 logE .n], .rigid 0⟩ := by decide
example : E2RowGe keyW R_noMarks edgeW true ⟨[], .rigid 0⟩
    ⟨[lab0 logE .n], .rigid 0⟩ := by decide

-- R2's example (iv), its decidable part: accepted, both rows keyed.
example :
    E2Row keyW R_noMarks edgeW true (row [lab0 stateE .n])
      (row [aStar, lab1 askE starArg, lab0 stateE .n]) := by decide

-- F1's rank example: C = ⟨Log⟩, ρ = ⟨Log^M, Log^N⟩, f = N is refused.
example : ¬ Framed .n .n (row [lab0 logE .n])
    (row [lab0 logE .m, lab0 logE .n]) := by decide

-- H1-R: the big row aborts, the small one does not.
example : aborts (row [lab1 .fail (.base .int)]) = true ∧
    aborts (row []) = false := by decide

-- K1: Log(Int) and Ask(Int) have equal arguments and different keys.
example : ArgsEq (lab1 logE (.base .int)) (lab1 askE (.base .int)) ∧
    keyW (lab1 logE (.base .int)) ≠ keyW (lab1 askE (.base .int)) := by
  decide

-- M1-R: `j [] ⊑ n` is refused without `norm`, accepted with it.
example : holdsRaw (.j []) .n = false ∧ holds (.j []) .n = true := by decide

-- R6's site table.
example : siteReading .clauseIntoC = ⟨false, true, true⟩ ∧
    siteReading .atInstalledC = ⟨false, true, false⟩ ∧
    siteReading .atDefer = ⟨true, true, false⟩ ∧
    siteReading .installR = ⟨true, false, true⟩ ∧
    siteReading .atStage = ⟨true, true, true⟩ := by decide

-- §5, H1-H3b. `none0` binds every hole to ⟨⟩; `logH` is `Log` in P_cu.
/-- Every hole bound to ⟨⟩. -/
def none0 : Nat → ERow := fun _ => emptyRow
/-- `Log` with mark N, as a label of P_cu. -/
def logH : HLab := ⟨logE, [], .n⟩
/-- The call reading. -/
def callRd : CReading := siteReading .atCall

-- A hole in a source with b ≠ ⟨⟩ that passes, and passes at ⟨⟩.
example :
    let os := [Obl.consume callRd ⟨[], .hole 0⟩ ⟨[logH], .closed⟩]
    SourceOnly 0 os ∧ Pass os (upd none0 0 (row [lab0 logE .n])) ∧
      Pass os (upd none0 0 emptyRow) := by decide

-- H3: a target hole (⟨Log⟩ into ⟨h⟩) and an equality hole
-- (⟨h⟩ = ⟨Log⟩) pass at ⟨Log⟩ and fail at ⟨⟩; neither is SourceOnly.
example :
    let os := [Obl.consume callRd ⟨[logH], .closed⟩ ⟨[], .hole 0⟩]
    ¬ SourceOnly 0 os ∧ Pass os (upd none0 0 (row [lab0 logE .n])) ∧
      ¬ Pass os (upd none0 0 emptyRow) := by decide
example :
    let u : HTy := .base .unit
    let os := [Obl.equal (.arrow u ⟨[], .hole 0⟩ u)
      (.arrow u ⟨[logH], .closed⟩ u)]
    ¬ SourceOnly 0 os ∧ Pass os (upd none0 0 (row [lab0 logE .n])) ∧
      ¬ Pass os (upd none0 0 emptyRow) := by decide

-- D2's example: H1 owns C = ⟨Log^M⟩ with R = ⟨Log^N⟩, H2 is unowned with
-- R = ⟨Log^N⟩. Rule J refuses; "compare C only when both own" would
-- read R alone, which agrees.
example :
    let h1 : Ty := .handler logE [] .n (row [lab0 logE .n])
      (some (row [lab0 logE .m]))
    let h2 : Ty := .handler logE [] .n (row [lab0 logE .n]) none
    ¬ Def41 h1 h2 ∧ ¬ DesignEq h1 h2 ∧
      RowEqW .noMarks (row [lab0 logE .n]) (row [lab0 logE .n]) := by decide

-- u7's mutant aliasIgnoresMarks: two written types whose R marks
-- differ; (c) with marks off would accept.
example :
    let w1 : Ty := .handler logE [] .n (row [lab0 askE .n]) none
    let w2 : Ty := .handler logE [] .n (row [lab0 askE .m]) none
    ¬ Def41 w1 w2 ∧ ¬ DesignEq w1 w2 ∧
      RowEqW .noMarks (row [lab0 askE .n]) (row [lab0 askE .m]) := by decide

-- u7's mutant aliasClosed: written R = ⟨ϱ⟩ against an owned type with
-- the same R and C = ⟨⟩; an alias dropping R's tail would accept.
example :
    let w : Ty := .handler logE [] .n ⟨[], .rigid 0⟩ none
    let o : Ty := .handler logE [] .n ⟨[], .rigid 0⟩ (some (row []))
    ¬ Def41 w o ∧ ¬ DesignEq w o ∧ RowEqW .bareEq (row []) (row []) := by
  decide

-- D4's reading: with the structural copy, `handler Log [] N ⟨Fail(Int)⟩
-- none` is equal to itself; u7's `bare` copy, `Fail` with its argument
-- dropped, is keyless, so the literal u7 design would refuse it.
example :
    let h : Ty := .handler logE [] .n (row [lab1 .fail (.base .int)]) none
    Def41 h h ∧ DesignEq h h ∧
      ¬ RowEqW .bareEq (row [lab0 .fail .n]) (row [lab0 .fail .n]) := by
  decide

end Effects.Examples
