/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

B3's and B4's definitions (round 2 §1.3, §1.4): the validator's
judgment of one recorded obligation (`judgeB`), record check 0
(`flagsOK`), splicing a row at a hole of every image (`bindHole`,
`bindAll`), and E12's mark conditions with the package's fixed marks
(`markConds`, `E12`; owner ruling 4).
-/
import Effects.Model.Recorded
import Effects.Model.ForcedRows

namespace Effects

/-- Consume.purs `readingAt` (lines 75-83) on the RECORDED flags:
`AtInstalledC` reads no arguments and no tail; `AtDefer` and
`AtDeferredRow` no tail; every other site the tail; the arguments
unless bare; the marks as recorded. -/
def readingAt (site : Site) (marks bare : Bool) : CReading :=
  match site with
  | .atInstalledC => ⟨false, marks, false⟩
  | .atDefer => ⟨!bare, marks, false⟩
  | .atDeferredRow => ⟨!bare, marks, false⟩
  | _ => ⟨!bare, marks, true⟩

/-- A recorded obligation as the code reads it: `oblOf` with a
consumption read under its recorded flags (Consume.purs:66-73). -/
def codeOblOf (P : Pkg) : MObl → Option Obl
  | .consume site marks bare s ρ => do
      pure (.consume (readingAt site marks bare) (← underRow P s)
        (← underRow P ρ))
  | m => oblOf P m

/-- A consumption whose read source ends in a hole, which `consumed`
refuses (Consume.purs:94-98). -/
def holeSource : Obl → Bool
  | .consume rd s _ => rd.tail && match s.tail with
      | .hole _ => true
      | _ => false
  | _ => false

/-- Validate.purs `judgeOne` (lines 79-89) on the context `Pc`: an
unreadable obligation is refused (check 0), a consumption source ending
in a hole is refused, and otherwise each kind's check (`OblOK`) on the
read rows. `fillTy ∅` only converts the read types: on a settled
package they have no hole, and there this is the code's judgment
(fidelity note F3 on unsettled packages). -/
def judgeB (Pc : Pkg) (m : MObl) : Bool :=
  match codeOblOf Pc m with
  | none => false
  | some o => !holeSource o && decide (OblOK (fun _ => emptyRow) o)

/-- Record check 0 (Record.purs:108-124, 137-139): every consumption's
recorded flags are its site's. -/
def flagsOK (ms : List MObl) : Bool :=
  ms.all fun
    | .consume site marks bare _ _ => siteFlags site == (marks, bare)
    | _ => true

/-- Every image of a package rebuilt by a tail function (types, record
fields, effect rows); record tails and marks unchanged. -/
def mapImages (fr : List HLab → HTail → HRow) (P : Pkg) : Pkg :=
  { P with
    types := P.types.map fun b => (b.1, mapTy TyG.var fr id b.2)
    rows := P.rows.map fun b =>
      (b.1, ⟨b.2.fields.map fun f => (f.1, mapTy TyG.var fr id f.2),
        b.2.tails⟩)
    effects := P.effects.map fun b => (b.1, mapRow TyG.var fr id b.2) }

/-- `b` spliced at every tail hole `h` of every image of `P`. -/
def bindHole (h : Nat) (b : HRow) (P : Pkg) : Pkg :=
  mapImages (substTail [(h, b)]) P

/-- A tail hole `h` replaced by `g h`, spliced. -/
def bindTail (g : Nat → HRow) (ls : List HLab) : HTail → HRow
  | .hole h => ⟨ls ++ (g h).labels, (g h).tail⟩
  | t => ⟨ls, t⟩

/-- `g h` spliced at every tail hole `h` of every image of `P`
(round 2 §2.3, W2). -/
def bindAll (g : Nat → HRow) (P : Pkg) : Pkg := mapImages (bindTail g) P

/-- A consumption's source as read: closed unless the tail is read
(Consume.purs:93-96). -/
def readSrc (rd : CReading) (s : ERow) : ERow :=
  if rd.tail then s else ⟨s.labels, .closed⟩

/-- Install's conditions on a filled handler type (Sites.purs:171-199):
`own ⊑ f`, each found C partner's mark `⊑ f`, and `M ⊑ f` for a rigid
C tail; nothing for a type that is not a handler. -/
def installConds (f : Term) (ρ : ERow) : Ty → List (Term × Term)
  | .handler _ _ mk inf cl =>
      let c := clauseRow inf cl
      (mk, f) :: ((partners keyW c ρ).filterMap fun p => p.2.map fun b =>
        (b.mark, f)) ++ (if c.tail.rigidOf.isSome then [(.m, f)] else [])
  | _ => []

/-- E12's conditions with the package's marks fixed (round 2 §1.4):
`(x, y)` means `holds x y` is required. A consumption reading marks:
each matched pair's edge (Consume.purs:132-134); HandlerLit: `M ⊑ own`
per aborting clause row (Sites.purs:69); Install: `installConds`;
Defer: each non-`Fail` label's mark `⊑ N` (Sites.purs:103-105). -/
def markConds (fill : Nat → ERow) : Obl → List (Term × Term)
  | .consume rd s ρ =>
      if rd.marks then
        (Edges keyW (readSrc rd (fillRow fill s)) (fillRow fill ρ)).map
          fun p => (p.2.mark, p.1.mark)
      else []
  | .handlerLit own cs =>
      (cs.filter fun c => aborts (fillRow fill c)).map fun _ => (.m, own)
  | .install f h ρ => installConds f (fillRow fill ρ) (fillTy fill h)
  | .defer d =>
      ((fillRow fill d).labels.filter fun a => !failing a).map
        fun a => (a.mark, .n)
  | _ => []

/-- E12: every mark condition holds. -/
def E12 (os : List Obl) (fill : Nat → ERow) : Prop :=
  ∀ o ∈ os, ∀ c ∈ markConds fill o, holds c.1 c.2 = true

instance (os : List Obl) (fill : Nat → ERow) : Decidable (E12 os fill) :=
  inferInstanceAs (Decidable (∀ o ∈ os, ∀ c ∈ markConds fill o, _))

end Effects
