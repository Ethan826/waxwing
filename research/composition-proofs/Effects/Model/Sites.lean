/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Consumption readings per site (Record.purs `siteFlags`, Consume.purs
`readingAt`), the site checks of Features/Check/Strategy/Effects/
Sites.purs (`framed`, `aborts`, HandlerLit, Defer, Entry, Install), and
Definition 4.1 (D-g) with FX008's design (U7).
-/
import Effects.Model.Equal

namespace Effects

/-- The consumption sites (Domain.Recorded.Effect `SiteKind`), their
payloads dropped (`AtStage _`, `ClauseIntoR _`, `ClauseIntoC _`). -/
inductive Site where
  | atCall | atPerform | atApply | atPipe | atStage | atCallback | atFail
  | atDefer | atDeferredRow
  | clauseIntoR | installR | clauseIntoC | atInstalledC
  deriving DecidableEq, Repr

/-- What a consumption reads (Consume.purs:61). -/
structure CReading where
  arguments : Bool
  marks : Bool
  tail : Bool
  deriving DecidableEq, Repr

/-- The site table, `marks` and `bare` (Record.purs:110-124). -/
def siteFlags : Site → Bool × Bool
  | .clauseIntoR => (false, false)
  | .installR => (false, false)
  | .clauseIntoC => (true, true)
  | .atInstalledC => (true, true)
  | _ => (true, false)

/-- Consume.purs `readingAt` (lines 75-83) on the site table's flags:
`AtInstalledC` reads no arguments and no tail; `AtDefer` and
`AtDeferredRow` read no tail; every other site reads the tail; the
arguments unless bare. -/
def siteReading (site : Site) : CReading :=
  let flags := siteFlags site
  match site with
  | .atInstalledC => ⟨false, flags.1, false⟩
  | .atDefer => ⟨!flags.2, flags.1, false⟩
  | .atDeferredRow => ⟨!flags.2, flags.1, false⟩
  | _ => ⟨!flags.2, flags.1, true⟩

/-- A consumption reading's pair relation in the dossier's form, with
the key conjunct: R_noMarks if it reads arguments, else R_key. -/
def consumeR : Bool → Lab → Lab → Prop
  | true => R_noMarks
  | false => R_key

/-- A consumption reading's edge: edgeW if it reads marks, else ⊤. -/
def consumeEdge : Bool → Lab → Lab → Prop
  | true => edgeW
  | false => EdgeTop

/-- The code's key-free consumption pair relation (Consume.purs:128-131,
136-140): the arguments by E1 if read, else nothing. -/
def consumePair (arguments : Bool) (a b : Lab) : Prop :=
  arguments = true → ArgsEq a b

/-- A consumption as the code judges it, Consume.purs `consumed` under
a reading. -/
def ConsumeOK (rd : CReading) (s ρ : ERow) : Prop :=
  E2Row keyW (consumePair rd.arguments) (consumeEdge rd.marks) rd.tail s ρ

/-- Sites.purs `framed`/`outer` (lines 171-199): the handler's mark `own`
below the frame mark `f`; C and ρ keyed; each C label's rank partner in
ρ exists with a mark below `f`; a rigid C tail: ρ ends in it, then
M ⊑ f. -/
def Framed (f own : Term) (C ρ : ERow) : Prop :=
  holds own f = true ∧ WellKeyed keyW C ∧ WellKeyed keyW ρ ∧
  (∀ p ∈ partners keyW C ρ,
    p.2.isSome = true ∧ ∀ b ∈ p.2.toList, holds b.mark f = true) ∧
  (∀ r ∈ C.tail.rigidOf.toList, ρ.tail = .rigid r ∧ holds .m f = true)

/-- A `Fail` label (Sites.purs:151-152). -/
def failing (a : Lab) : Bool := a.ref == .fail

/-- Sites.purs `aborts` (lines 154-162): a `Fail` label or a rigid
tail. -/
def aborts (c : ERow) : Bool := c.labels.any failing || c.tail.rigidOf.isSome

/-- Sites.purs:69, one clause row's HandlerLit check. -/
def HandlerLitOK (own : Term) (c : ERow) : Prop :=
  ¬ aborts c = true ∨ holds .m own = true

/-- Sites.purs `deferCheck` (lines 96-105): no `Fail` label, no rigid
tail, each non-`Fail` label's mark ⊑ N. -/
def DeferOK (d : ERow) : Prop :=
  (∀ a ∈ d.labels, failing a = false) ∧ d.tail.rigidOf = none ∧
  ∀ a ∈ d.labels, failing a = false → holds a.mark .n = true

/-- Sites.purs `entryCheck` (lines 109-116): every label `Console`, the
tail closed. -/
def EntryOK (r : ERow) : Prop :=
  (∀ a ∈ r.labels, a.ref = .console) ∧ r.tail = .closed

/-- Sites.purs `installCheck` (lines 75-89): a handler type is framed
by its own mark and its clause row (rule J); anything else is refused. -/
def InstallOK (f : Term) (h : Ty) (ρ : ERow) : Prop :=
  match h with
  | .handler _ _ mk inf cl => Framed f mk (clauseRow inf cl) ρ
  | _ => False

/-- Definition 4.1 as written (D-g), as a Boolean of decided parts:
head (effect and argument count, with the arguments by `Pairwise2
TyEq`), mark, then (c) R with marks when neither side owns a C, else
(d) R with marks ignored and the clause rows bare (rule J). Over the
named readings, so with the key conjunct; Handler.purs:73-100 is the
key-free code form (K2, K3). Anything but two handler types is
refused. -/
def def41B (h h' : Ty) : Bool :=
  match h, h' with
  | .handler e as mk inf cl, .handler e' as' mk' inf' cl' =>
      decide (e = e') && decide (Pairwise2 TyEq as as') && sameTerm mk mk' &&
      match cl, cl' with
      | none, none => decide (RowEqW .full inf inf')
      | _, _ => decide (RowEqW .noMarks inf inf') &&
          decide (RowEqW .bareEq (clauseRow inf cl) (clauseRow inf' cl'))
  | _, _ => false

/-- Definition 4.1 (dossier §2 `Def41`). -/
def Def41 (h h' : Ty) : Prop := def41B h h' = true

/-- FX008's design, §3.4 (quoted at research/amin-mark-oracle/u7.mjs:
4-6): a written handler type gets its own C, "a structural copy of R
with the same written marks and the same closed or rigid tail". The
copy keeps R's labels whole, type arguments included; then (d) alone.
This is the owner's reading of D4 (ruling 2026-11-30). u7.mjs's `bare`
(line 74) drops the copy's arguments, harmless in its grammar (no
`Fail`) but not in general: with it D4 is false at `handler Log [] N
⟨Fail(Int)⟩ none` against itself, whose copied `Fail` is keyless. -/
def designB (h h' : Ty) : Bool :=
  match h, h' with
  | .handler e as mk inf cl, .handler e' as' mk' inf' cl' =>
      decide (e = e') && decide (Pairwise2 TyEq as as') && sameTerm mk mk' &&
      decide (RowEqW .noMarks inf inf') &&
      decide (RowEqW .bareEq (cl.getD inf) (cl'.getD inf'))
  | _, _ => false

/-- FX008's design equality (dossier §2 `DesignEq`). -/
def DesignEq (h h' : Ty) : Prop := designB h h' = true

instance (h h' : Ty) : Decidable (Def41 h h') :=
  inferInstanceAs (Decidable (def41B h h' = true))
instance (h h' : Ty) : Decidable (DesignEq h h') :=
  inferInstanceAs (Decidable (designB h h' = true))

instance (b : Bool) (a a' : Lab) : Decidable (consumeR b a a') :=
  match b with
  | true => inferInstanceAs (Decidable (R_noMarks a a'))
  | false => inferInstanceAs (Decidable (R_key a a'))
instance (b : Bool) (a a' : Lab) : Decidable (consumeEdge b a a') :=
  match b with
  | true => inferInstanceAs (Decidable (edgeW a a'))
  | false => inferInstanceAs (Decidable (EdgeTop a a'))
instance (b : Bool) (a a' : Lab) : Decidable (consumePair b a a') :=
  inferInstanceAs (Decidable (b = true → ArgsEq a a'))
instance (rd : CReading) (s ρ : ERow) : Decidable (ConsumeOK rd s ρ) :=
  inferInstanceAs (Decidable (E2Row keyW _ _ rd.tail s ρ))
instance (f own : Term) (C ρ : ERow) : Decidable (Framed f own C ρ) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _ ∧ _))
instance (own : Term) (c : ERow) : Decidable (HandlerLitOK own c) :=
  inferInstanceAs (Decidable (_ ∨ _))
instance (d : ERow) : Decidable (DeferOK d) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))
instance (r : ERow) : Decidable (EntryOK r) :=
  inferInstanceAs (Decidable (_ ∧ _))

instance (f : Term) (h : Ty) (ρ : ERow) : Decidable (InstallOK f h ρ) :=
  match h with
  | .handler _ _ mk inf cl =>
      inferInstanceAs (Decidable (Framed f mk (clauseRow inf cl) ρ))
  | .base _ => isFalse id
  | .var _ => isFalse id
  | .arrow _ _ _ => isFalse id
  | .data _ _ _ => isFalse id
  | .record _ _ => isFalse id

end Effects
