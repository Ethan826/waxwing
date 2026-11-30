/-
Agent D's refutation of H3 and the non-vacuity controls for H2 (dossier
§5: a hole-in-source instance with b ≠ ⟨⟩ that passes, and H3's
counterexamples), each closed by kernel `decide`. H3b's controls are
the interface's own (Effects/Examples/Forcing.lean).
-/
import Effects.Statements.Defaults

namespace Effects
namespace DefaultsD

/-- `Log`, effect 0, no arguments, mark N, as a label of P_cu. -/
def logH' : HLab := ⟨.eff 0, [], .n⟩
/-- `Ask`, effect 1, as a label of P_cu. -/
def askH' : HLab := ⟨.eff 1, [], .n⟩
/-- `⟨Log⟩` as a binding. -/
def logB' : ERow := ⟨[⟨.eff 0, [], .n⟩], .closed⟩
/-- `⟨Ask⟩` as a binding. -/
def askB' : ERow := ⟨[⟨.eff 1, [], .n⟩], .closed⟩
/-- Every hole bound to ⟨⟩. -/
def none0' : Nat → ERow := fun _ => emptyRow
/-- The call-site reading. -/
def callRd' : CReading := siteReading .atCall

/-- H3's target counterexample: `consume ⟨Log⟩ ⟨h⟩`. -/
def targetOs : List Obl := [.consume callRd' ⟨[logH'], .closed⟩ ⟨[], .hole 0⟩]

/-- The target counterexample: hole 0 is not source-only; the
consumption passes at h = ⟨Log⟩ and fails at h = ⟨⟩. -/
theorem target_ctrl :
    ¬ SourceOnly 0 targetOs ∧ Pass targetOs (upd none0' 0 logB') ∧
      ¬ Pass targetOs (upd none0' 0 emptyRow) := by decide

/-- H3's equality counterexample: `Unit -⟨h⟩→ Unit = Unit -⟨Log⟩→
Unit`. -/
def equalOs : List Obl :=
  [.equal (.arrow (.base .unit) ⟨[], .hole 0⟩ (.base .unit))
    (.arrow (.base .unit) ⟨[logH'], .closed⟩ (.base .unit))]

/-- The equality counterexample: not source-only; passes at ⟨Log⟩,
fails at ⟨⟩. -/
theorem equal_ctrl :
    ¬ SourceOnly 0 equalOs ∧ Pass equalOs (upd none0' 0 logB') ∧
      ¬ Pass equalOs (upd none0' 0 emptyRow) := by decide

/-- A hole in a source: `consume ⟨h⟩ ⟨Log⟩`. -/
def sourceOs : List Obl :=
  [.consume callRd' ⟨[], .hole 0⟩ ⟨[logH'], .closed⟩,
   .handlerLit .n [⟨[], .hole 0⟩], .defer ⟨[], .hole 0⟩]

/-- H2's premises are inhabited with b ≠ ⟨⟩ (b has a label): hole 0 is
source-only, and the obligations pass at h = ⟨Log⟩ and at h = ⟨⟩. -/
theorem source_ctrl :
    SourceOnly 0 sourceOs ∧ logB'.labels ≠ [] ∧
      Pass sourceOs (upd none0' 0 logB') ∧
      Pass sourceOs (upd none0' 0 emptyRow) := by decide

/-- H1's table example over a hole: `consume ⟨Log | h⟩ ⟨Log⟩` is
source-only, passes at h = ⟨⟩ and fails at h = ⟨Ask⟩. -/
theorem gain_ctrl :
    let os := [Obl.consume callRd' ⟨[logH'], .hole 0⟩ ⟨[logH'], .closed⟩]
    SourceOnly 0 os ∧ Pass os (upd none0' 0 emptyRow) ∧
      ¬ Pass os (upd none0' 0 askB') := by decide

end DefaultsD

open DefaultsD in
/-- H3, refuted: binding a target hole to ⟨⟩ loses an acceptance
(`consume ⟨Log⟩ ⟨h⟩` passes at h = ⟨Log⟩, not at h = ⟨⟩). -/
theorem H3_refuted_holds : H3_refuted := fun h =>
  target_ctrl.2.2 (h 0 targetOs none0' logB' target_ctrl.2.1)

end Effects
