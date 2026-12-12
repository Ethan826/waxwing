/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3,
statements approved by the owner 2026-11-30). Statements only, as
`def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

§4.2 on Waxwing labels: R5 (with its instance), R6, F1, R2's example
(iv), and the refutations R-dir, R4-R, R3-R and R5-R.
-/
import Effects.Statements.Rows
import Effects.Model.Sites

namespace Effects

/-- R5's instance: edgeW respects R_full (`holds` reads normal forms,
`SameTerm` compares them; Term.purs:21-35). -/
def R5_full : Prop := EdgeResp R_full edgeW

/-- R5: the generic statement and its instance at R_full with edgeW. -/
def R5 : Prop := R5_gen ∧ R5_full

/-- R5 without `EdgeResp`, at R_noMarks with edgeW. -/
def R5_noResp : Prop :=
  ∀ s s' ρ ρ' : ERow, KeyPER keyW R_noMarks →
    Eqv keyW R_noMarks s s' → Eqv keyW R_noMarks ρ ρ' →
    WellKeyed keyW s → WellKeyed keyW s' →
    WellKeyed keyW ρ → WellKeyed keyW ρ' →
    ReflOn R_noMarks s → ReflOn R_noMarks s' →
    ReflOn R_noMarks ρ → ReflOn R_noMarks ρ' →
    (EdgesHold keyW edgeW s ρ ↔ EdgesHold keyW edgeW s' ρ')

/-- R5-R, refuted (⟨Log^N⟩ ≡ ⟨Log^M⟩ into ⟨Log^M⟩). Needs D3 for
KeyPER. -/
def R5_R_refuted : Prop := ¬ R5_noResp

/-- The variant R-dir refutes: consumption with marks (the call
reading) is pairing by R_full on the matched labels, no edge. -/
def R_dir : Prop :=
  ∀ s ρ : ERow, E2Row keyW R_noMarks edgeW true s ρ ↔
    E2Row keyW R_full EdgeTop true s ρ

/-- R-dir, refuted (s = ⟨Log^M⟩ into ρ = ⟨Log^N⟩ is accepted). -/
def R_dir_refuted : Prop := ¬ R_dir

/-- The variant R4-R refutes, at the call reading: statements 3.4's
rigid rule (ρ ends in ϱ, counts at least) is E2Row. -/
def R4_R : Prop :=
  ∀ s ρ : ERow, E2RowGe keyW R_noMarks edgeW true s ρ ↔
    E2Row keyW R_noMarks edgeW true s ρ

/-- R4-R, refuted (p1: ⟨ϱ⟩ into ⟨Log | ϱ⟩). -/
def R4_R_refuted : Prop := ¬ R4_R

/-- R3 with BPPS18's unconditional swap, at one reading. -/
def R3_uncond (R Edge : Lab → Lab → Prop) : Prop :=
  ∀ s ρ : ERow, KeyPER keyW R → EdgePre Edge → ReflOn R s → ReflOn R ρ →
    WellKeyed keyW s → WellKeyed keyW ρ →
    (E2Row keyW R Edge true s ρ ↔ SubBU keyW R Edge s ρ)

/-- R3-R at bareEdge (R_key, edgeW), refuted; needs no D3 (agent B,
step 4). Split 2026-11-30 (fidelity review I3). -/
def R3_R_key_refuted : Prop := ¬ R3_uncond R_key edgeW

/-- R3-R at call (R_noMarks, edgeW) and noEdge (R_noMarks, ⊤), refuted;
needs D3 for KeyPER (agent C, step 7). -/
def R3_R_noMarks_refuted : Prop :=
  ¬ R3_uncond R_noMarks edgeW ∧ ¬ R3_uncond R_noMarks EdgeTop

/-- R3-R, refuted per reading: both parts. -/
def R3_R_refuted : Prop := R3_R_key_refuted ∧ R3_R_noMarks_refuted

/-- `Log`, `Ask` and `State`, three user effects for the examples. -/
def logE : ERef := .eff 0
/-- `Ask`. -/
def askE : ERef := .eff 1
/-- `State`. -/
def stateE : ERef := .eff 2
/-- `arrow Unit ⟨Fail(var 0)⟩ Unit`, whose row has a keyless label. -/
def starArg : Ty :=
  .arrow (.base .unit) ⟨[⟨.fail, [.var (.rigid 0)], .n⟩], .closed⟩ (.base .unit)
/-- a⋆ = `Log(arrow Unit ⟨Fail(var 0)⟩ Unit)` (dossier §4.2). -/
def aStar : Lab := ⟨logE, [starArg], .n⟩

/-- R2's example (iv): ReflOn ρ is needed for R2's ⇒. With R_noMarks,
s = ⟨State⟩ into ρ = ⟨a⋆, Ask(arrow Unit ⟨Fail(var 0)⟩ Unit), State⟩
is accepted at the call reading, both rows well keyed, yet no Eqv
derivation brings State to the front. -/
def R2_ex_iv : Prop :=
  let s : ERow := ⟨[⟨stateE, [], .n⟩], .closed⟩
  let ρ : ERow :=
    ⟨[aStar, ⟨askE, [starArg], .n⟩, ⟨stateE, [], .n⟩], .closed⟩
  WellKeyed keyW s ∧ WellKeyed keyW ρ ∧
  E2Row keyW R_noMarks edgeW true s ρ ∧
  ¬ ∃ ε : ERow, Eqv keyW R_noMarks ⟨s.labels ++ ε.labels, ε.tail⟩ ρ

/-- R2's conclusion at one (R, Edge, useTail). -/
def R2At (R Edge : Lab → Lab → Prop) (useTail : Bool) (s ρ : ERow) : Prop :=
  (s.tail = .closed ∨ useTail = false) →
  (E2Row keyW R Edge useTail s ρ ↔
    (∃ ε : ERow, Eqv keyW R ⟨s.labels ++ ε.labels, ε.tail⟩ ρ) ∧
    EdgesHold keyW Edge s ρ)

/-- R3's conclusion at one (R, Edge). -/
def R3At (R Edge : Lab → Lab → Prop) (s ρ : ERow) : Prop :=
  E2Row keyW R Edge true s ρ ↔ SubB keyW R Edge s ρ

/-- R4's conclusion, (a) and (b), at one (R, Edge). -/
def R4At (R Edge : Lab → Lab → Prop) (s ρ : ERow) : Prop :=
  ∀ r, s.tail = .rigid r →
    (E2Row keyW R Edge true s ρ ↔ Eqv keyW R s ρ ∧ EdgesHold keyW Edge s ρ) ∧
    (SubB keyW R Edge s ρ ↔ Eqv keyW R s ρ ∧ EdgesHold keyW Edge s ρ)

/-- The site instances' hypotheses: both rows keyed and, for a reading
of arguments, every label's arguments well keyed. I3 (j) alone gives
this only for labels inside package images; for every row an
obligation reads it is B1 (Effects.Statements.Bridges: I3 (j), record
check 3 and every E9), statements round 2 §1.1. -/
def R6Hyp (arguments : Bool) (s ρ : ERow) : Prop :=
  WellKeyed keyW s ∧ WellKeyed keyW ρ ∧
  (arguments = true →
    (∀ a ∈ s.labels, WellKeyedLab a) ∧ (∀ a ∈ ρ.labels, WellKeyedLab a))

/-- Which of R2, R3, R4 a site instantiates (dossier R6). -/
def R6At (site : Site) (s ρ : ERow) : Prop :=
  let rd := siteReading site
  let R := consumeR rd.arguments
  let E := consumeEdge rd.marks
  R6Hyp rd.arguments s ρ →
  match site with
  | .installR | .clauseIntoR => R2At R E rd.tail s ρ ∧ R4At R E s ρ
  | .clauseIntoC => R4At R E s ρ
  | .atInstalledC | .atDefer | .atDeferredRow => R2At R E rd.tail s ρ
  | _ => R2At R E rd.tail s ρ ∧ R3At R E s ρ ∧ R4At R E s ρ

/-- The sites whose reading reads no arguments (R_key). -/
def keySites : List Site := [.clauseIntoC, .atInstalledC]

/-- The sites whose reading reads arguments (R_noMarks). -/
def argSites : List Site :=
  [.atCall, .atPerform, .atApply, .atPipe, .atStage, .atCallback, .atFail,
    .atDefer, .atDeferredRow, .installR, .clauseIntoR]

/-- R6's R_key part (agent B, step 4; no D3): the site table's
readings; R_key a key-respecting PER; edgeW and ⊤ preorders; the
instances at ClauseIntoC and AtInstalledC. Split 2026-11-30 (fidelity
review I3). -/
def R6_key : Prop :=
  (∀ site ∈ [Site.atCall, .atPerform, .atApply, .atPipe, .atStage,
      .atCallback, .atFail], siteReading site = ⟨true, true, true⟩) ∧
  siteReading .installR = ⟨true, false, true⟩ ∧
  siteReading .clauseIntoR = ⟨true, false, true⟩ ∧
  siteReading .clauseIntoC = ⟨false, true, true⟩ ∧
  siteReading .atInstalledC = ⟨false, true, false⟩ ∧
  siteReading .atDefer = ⟨true, true, false⟩ ∧
  siteReading .atDeferredRow = ⟨true, true, false⟩ ∧
  KeyPER keyW R_key ∧ EdgePre edgeW ∧ EdgePre EdgeTop ∧
  ∀ site ∈ keySites, ∀ s ρ : ERow, R6At site s ρ

/-- R6's argument-reading part (agent C, step 7; needs D3): R_noMarks
a key-respecting PER, reflexive on WellKeyedLab labels; the instances
at the call sites, AtDefer, AtDeferredRow, InstallR and ClauseIntoR,
each under `R6Hyp`'s WellKeyedLab hypothesis. -/
def R6_args : Prop :=
  KeyPER keyW R_noMarks ∧ (∀ a : Lab, WellKeyedLab a → R_noMarks a a) ∧
  ∀ site ∈ argSites, ∀ s ρ : ERow, R6At site s ρ

/-- R6: both parts (`keySites ++ argSites` is every site). -/
def R6 : Prop := R6_key ∧ R6_args

instance (arguments : Bool) (s ρ : ERow) : Decidable (R6Hyp arguments s ρ) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- F1. Install's framing, restated: the handler's mark below the
frame; C and ρ keyed and every C label partnered; every partner's mark
below the frame; a rigid C tail ends ρ and needs M ⊑ f. -/
def F1 : Prop :=
  ∀ (f own : Term) (C ρ : ERow),
    Framed f own C ρ ↔
      holds own f = true ∧
      (WellKeyed keyW C ∧ WellKeyed keyW ρ ∧
        ∀ p ∈ partners keyW C ρ, p.2.isSome = true) ∧
      (∀ p ∈ Edges keyW C ρ, holds p.2.mark f = true) ∧
      (∀ r, C.tail = .rigid r → ρ.tail = .rigid r ∧ holds .m f = true)

end Effects
