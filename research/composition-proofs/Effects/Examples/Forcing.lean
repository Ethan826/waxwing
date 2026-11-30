/-
Sanity checks of the interface's forcing model and site table, each
closed by kernel `decide` (revision 3.3). They prove no statement of
§4. Written by the interface owner, with the interface; not to be
edited by a proof agent.
-/
import Effects.Examples

namespace Effects.Examples

open Effects

/-- The ambient row `⟨Log⟩`. -/
def rhoH : HRow := ⟨[logH], .closed⟩
/-- An instance result with a forced ResultC: R ends in hole 0 (the
source), the owned C in hole 1 (the forced tail). -/
def resH : HTy := .handler logE [] .n ⟨[], .hole 0⟩ (some ⟨[], .hole 1⟩)
/-- `⟨Log⟩` as a binding. -/
def logB : ERow := row [lab0 logE .n]

-- The dossier's revision-3.1 witness (C1/C14's shape), compared by
-- Definition 4.1: forcing has completion's shape and the forced package
-- passes at ⟨Log⟩ and fails at ⟨⟩, but hole 0 is also the result's R
-- tail, not a source, so SourceOnly fails on P_in: H3b's hypothesis
-- does not hold.
example :
    let ann : HTy :=
      .handler logE [] .n ⟨[], .hole 0⟩ (some ⟨[logH], .closed⟩)
    let os := [Obl.consume (siteReading .installR) ⟨[], .hole 0⟩ rhoH,
      Obl.equal resH ann]
    ForcedOK [(1, 0)] os ∧ ¬ SourceOnly 0 os ∧
      Pass (os.map (forceObl [(1, 0)])) (upd none0 0 logB) ∧
      ¬ Pass (os.map (forceObl [(1, 0)])) (upd none0 0 emptyRow) := by
  decide

-- The real installed shape (recheck I1): Install with its InstallR and
-- AtInstalledC companions (RecordCompanions.purs:150-154). The widened
-- ForcedOK accepts it; hole 0 is not SourceOnly (the result's R tail),
-- hole 1 is, before and after forcing, as `H3b_sourceOnly` says.
example :
    let os := [Obl.install .n resH rhoH,
      Obl.consume (siteReading .installR) ⟨[], .hole 0⟩ rhoH,
      Obl.consume (siteReading .atInstalledC) ⟨[], .hole 1⟩ rhoH]
    ForcedOK [(1, 0)] os ∧ ¬ SourceOnly 0 os ∧ SourceOnly 1 os ∧
      SourceOnly 1 (os.map (forceObl [(1, 0)])) := by decide

-- The companions alone: hole 0 is SourceOnly on P_in and stays so after
-- forcing (the AtInstalledC source's tail becomes hole 0, a source),
-- and ⟨⟩ loses nothing.
example :
    let os := [Obl.consume (siteReading .installR) ⟨[], .hole 0⟩ rhoH,
      Obl.consume (siteReading .atInstalledC) ⟨[], .hole 1⟩ rhoH]
    let fos := os.map (forceObl [(1, 0)])
    ForcedOK [(1, 0)] os ∧ SourceOnly 0 os ∧ SourceOnly 0 fos ∧
      Pass fos (upd none0 0 logB) ∧ Pass fos (upd none0 0 emptyRow) := by
  decide

-- Why the restriction matters: an arbitrary renaming (`consume ⟨Log⟩
-- ⟨f⟩`, F = [(f, h)]) is not a forcing; P_in has no `h`, so SourceOnly
-- holds there, yet forcing makes `h` a target and ⟨⟩ loses the
-- acceptance.
example :
    let os := [Obl.consume callRd ⟨[logH], .closed⟩ ⟨[], .hole 1⟩]
    let fos := os.map (forceObl [(1, 0)])
    ¬ ForcedOK [(1, 0)] os ∧ SourceOnly 0 os ∧ ¬ SourceOnly 0 fos ∧
      Pass fos (upd none0 0 logB) ∧ ¬ Pass fos (upd none0 0 emptyRow) := by
  decide

/-- Deciding a predicate on every `Site` by its thirteen constructors.
Both matches list every constructor and have no wildcard, so a new
`Site` constructor fails to compile here until it is covered. -/
instance siteDecForall (P : Site → Prop) [DecidablePred P] :
    Decidable (∀ s, P s) :=
  if h : P .atCall ∧ P .atPerform ∧ P .atApply ∧ P .atPipe ∧ P .atStage ∧
      P .atCallback ∧ P .atFail ∧ P .atDefer ∧ P .atDeferredRow ∧
      P .clauseIntoR ∧ P .installR ∧ P .clauseIntoC ∧ P .atInstalledC then
    match h with
    | ⟨h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12⟩ =>
      isTrue fun s =>
        match s with
        | .atCall => h0 | .atPerform => h1 | .atApply => h2
        | .atPipe => h3 | .atStage => h4 | .atCallback => h5
        | .atFail => h6 | .atDefer => h7 | .atDeferredRow => h8
        | .clauseIntoR => h9 | .installR => h10 | .clauseIntoC => h11
        | .atInstalledC => h12
  else
    isFalse fun all => h ⟨all _, all _, all _, all _, all _, all _, all _,
      all _, all _, all _, all _, all _, all _⟩

-- R6's split covers every site.
example : ∀ site : Site, site ∈ keySites ++ argSites := by decide

end Effects.Examples
