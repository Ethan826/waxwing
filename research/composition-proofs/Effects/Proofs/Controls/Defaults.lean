/-
Controls for the empty-row default and the package statements (dossier
§5, "H1-H3b" and "Hypotheses"), added in the completed-dossier review
(revision 4): H2 at Install (unowned and owned C) and at Entry; an H3b
case with a nonempty forcing whose forced occurrence is read; and
inhabitants of J1's and J5's hypotheses, each with a case showing
the hypothesis is needed. Closed by kernel `decide`, `rfl`, or by
applying the proved `_holds` theorems.
-/
import Effects.Proofs.Defaults
import Effects.Examples.Forcing

namespace Effects.Controls

open Effects Effects.Examples

/-- ⟨Ask⟩ as a binding. -/
def askB : ERow := row [lab0 askE .n]

/-- Install of an unowned handler type whose R, its clause row by rule
J, is ⟨Log | h0⟩, into ⟨Log⟩. -/
def installUnowned : List Obl :=
  [.install .n (.handler logE [] .n ⟨[logH], .hole 0⟩ none) ⟨[logH], .closed⟩]

/-- §5, H2 at Install with no C: hole 0 is source-only, the obligation
passes at ⟨⟩, and fails at ⟨Ask⟩, so the source is read. -/
theorem H2_install_unowned :
    SourceOnly 0 installUnowned ∧ Pass installUnowned (upd none0 0 emptyRow) ∧
    ¬ Pass installUnowned (upd none0 0 askB) := by decide

/-- Install of a handler type owning C = ⟨h0⟩, R = ⟨Log⟩, into ⟨Log⟩. -/
def installOwned : List Obl :=
  [.install .n (.handler logE [] .n ⟨[logH], .closed⟩ (some ⟨[], .hole 0⟩))
    ⟨[logH], .closed⟩]

/-- §5, H2 at Install with an owned C: hole 0 (C's tail) is
source-only; the obligation passes at ⟨Log⟩ ≠ ⟨⟩ and fails at ⟨Ask⟩, and
H2 carries the acceptance at ⟨Log⟩ to ⟨⟩. -/
theorem H2_install_owned :
    SourceOnly 0 installOwned ∧ Pass installOwned (upd none0 0 logB) ∧
    ¬ Pass installOwned (upd none0 0 askB) ∧
    Pass installOwned (upd none0 0 emptyRow) :=
  have h : SourceOnly 0 installOwned ∧ Pass installOwned (upd none0 0 logB) ∧
      ¬ Pass installOwned (upd none0 0 askB) := by decide
  ⟨h.1, h.2.1, h.2.2, H2_holds 0 installOwned none0 logB h.1 h.2.1⟩

/-- Entry's row ⟨h0⟩. -/
def entryOs : List Obl := [.entry ⟨[], .hole 0⟩]

/-- §5, H2 at Entry: hole 0 is source-only; the obligation passes at
⟨Console⟩ ≠ ⟨⟩, fails at ⟨Ask⟩, and H2 carries the acceptance to ⟨⟩. -/
theorem H2_entry :
    SourceOnly 0 entryOs ∧ Pass entryOs (upd none0 0 (row [lab0 .console .n]))
      ∧ ¬ Pass entryOs (upd none0 0 askB) ∧
    Pass entryOs (upd none0 0 emptyRow) :=
  have h : SourceOnly 0 entryOs ∧
      Pass entryOs (upd none0 0 (row [lab0 .console .n])) ∧
      ¬ Pass entryOs (upd none0 0 askB) := by decide
  ⟨h.1, h.2.1, h.2.2, H2_holds 0 entryOs none0 _ h.1 h.2.1⟩

/-- The InstallR and AtInstalledC companions; hole 1, the AtInstalledC
source's tail, is forced to hole 0. -/
def companions : List Obl :=
  [.consume (siteReading .installR) ⟨[], .hole 0⟩ rhoH,
   .consume (siteReading .atInstalledC) ⟨[], .hole 1⟩ rhoH]

/-- The companions read in P_cu, hole 1 renamed to hole 0. -/
def forcedComp : List Obl := companions.map (forceObl [(1, 0)])

/-- §5 hypotheses, H3b: the forcing [(1, 0)] is nonempty and has
completion's shape, hole 0 is source-only on P_in, and forcing adds an
occurrence of hole 0. The forced package fails at ⟨Ask⟩, so the forced
occurrence is read; it passes at ⟨Log⟩, and H3b carries that to ⟨⟩. -/
theorem H3b_inhabited :
    ForcedOK [(1, 0)] companions ∧ SourceOnly 0 companions ∧
    companions.map (occObl 0) = [1, 0] ∧
    forcedComp.map (occObl 0) = [1, 1] ∧
    ¬ Pass forcedComp (upd none0 0 askB) ∧
    Pass forcedComp (upd none0 0 logB) ∧
    Pass forcedComp (upd none0 0 emptyRow) :=
  have h : ForcedOK [(1, 0)] companions ∧ SourceOnly 0 companions ∧
      companions.map (occObl 0) = [1, 0] ∧
      forcedComp.map (occObl 0) = [1, 1] ∧
      ¬ Pass forcedComp (upd none0 0 askB) ∧
      Pass forcedComp (upd none0 0 logB) := by decide
  ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2,
    H3b_holds [(1, 0)] 0 companions none0 logB h.1 h.2.1 h.2.2.2.2.2⟩

/-! J1 and J5. -/

/-- A package binding type variable 0 to `Int` and record-row variable
5 to a closed record with tail ϱ0. -/
def pkg7 : Pkg := ⟨[(0, .base .int)], [(5, ⟨[], [.rigid 0]⟩)], [], []⟩

/-- Flexible variables 1 (type), 2 (record row) and 0 (type, already
bound). -/
def prob7 : Problem := ⟨[(1, .type), (2, .row), (0, .type)], []⟩

/-- §5 hypotheses, J1: `FlexSortsApart` holds; `erase (settle P)` binds
0 and not 1; completion adds bindings for 1 and 2, and J1 keeps 0's. -/
theorem J1_inhabited :
    FlexSortsApart prob7 pkg7 ∧
    eraseSub (settlePkg pkg7) 0 = some (.base .int) ∧
    (eraseSub (settlePkg pkg7) 1).isNone = true ∧
    (eraseSub (settlePkg (complete prob7 pkg7)) 1).isSome = true ∧
    (eraseSub (settlePkg (complete prob7 pkg7)) 2).isSome = true ∧
    eraseSub (settlePkg (complete prob7 pkg7)) 0 = some (.base .int) :=
  ⟨by unfold FlexSortsApart; decide, rfl, by decide, by decide, by decide,
    J1_holds prob7 pkg7 0 _ (by unfold FlexSortsApart; decide) rfl⟩

/-- Variable 5, bound as a record row, recorded as a flexible type. -/
def probBad : Problem := ⟨[(5, .type)], []⟩

/-- §5, J1's hypothesis is needed: without the separation of sorts,
completion gives variable 5 a fresh type binding that `erase` reads
first, and its record image becomes `Int` (the settled type hole). -/
theorem J1_needs_sorts :
    ¬ FlexSortsApart probBad pkg7 ∧
    eraseSub (settlePkg pkg7) 5 = some (.record [] [.rigid 0]) ∧
    eraseSub (settlePkg (complete probBad pkg7)) 5 = some (.base .int) :=
  ⟨by unfold FlexSortsApart; decide, rfl, rfl⟩

/-- The empty package. -/
def pkg0 : Pkg := ⟨[], [], [], []⟩

/-- Flexible variables 1 (type) and 2 (record row). -/
def prob8 : Problem := ⟨[(1, .type), (2, .row)], []⟩

/-- §5 hypotheses, J5: the hypothesis holds, completion creates a fresh
type hole 0 and a fresh record-row hole 1, and J5 applies. -/
theorem J5_inhabited :
    typeHoleCount 0 (complete prob8 pkg0) = 1 ∧
    rowHoleCount 1 (complete prob8 pkg0) = 1 ∧
    NoTypeRowHoles (complete prob8 pkg0) :=
  ⟨by decide, by decide, J5_holds prob8 pkg0 fun _ h => absurd rfl h⟩

/-- Hole 0 both a type hole and a record-row hole. -/
def pkgBad : Pkg := ⟨[(0, .var (.hole 0))], [(5, ⟨[], [.hole 0]⟩)], [], []⟩

/-- §5, J5's hypothesis can fail: a package with hole 0 of both sorts. -/
theorem J5_hypothesis_fails :
    typeHoleCount 0 pkgBad = 1 ∧ rowHoleCount 0 pkgBad = 1 ∧
    ¬ NoTypeRowHoles pkgBad :=
  have h : typeHoleCount 0 pkgBad = 1 ∧ rowHoleCount 0 pkgBad = 1 := by
    decide
  ⟨h.1, h.2, fun hn => absurd (hn 0 (by omega)) (by omega)⟩

end Effects.Controls
