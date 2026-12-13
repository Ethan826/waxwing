/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Holes, obligations and packages' judgment (dossier §2 "Holes,
obligations, packages", §4.3): rows whose tails may be effect holes,
the obligations E1-E9 over them, `Pass` under a filling of the holes,
the polarity `SourceOnly`, and forcing (Forced.purs) as a renaming of
holes, for H3b.
-/
import Effects.Model.Sites
import Effects.Model.Traverse

namespace Effects

/-- A tail in the completed package P_cu: closed, rigid, or an effect
hole (`PTailHole`, Types.purs:45). -/
inductive HTail where
  | closed
  | rigid (r : Nat)
  | hole (h : Nat)
  deriving DecidableEq, Repr

/-- Types of P_cu, whose rows may end in holes. -/
abbrev HTy := TyG HTail
/-- Labels of P_cu. -/
abbrev HLab := LabG HTy
/-- Rows of P_cu. -/
abbrev HRow := RowG HLab HTail

/-- The empty closed row ⟨⟩, the default an effect hole settles to
(Package.purs:136-141). -/
def emptyRow : ERow := ⟨[], .closed⟩

/-- `fill` with hole `h` bound to `b`. -/
def upd (fill : Nat → ERow) (h : Nat) (b : ERow) : Nat → ERow :=
  fun h' => if h' = h then b else fill h'

/-- A type variable after settling: a type hole is `Int`
(Package.purs:110-115), a rigid stays. -/
def settleVar : TVar → Ty
  | .hole _ => .base .int
  | .rigid k => .var (.rigid k)

/-- A row with its hole tail `h` replaced by `fill h`, labels then tail,
as `underRow` splices an image (Package.purs:200-210). -/
def fillTail (fill : Nat → ERow) (ls : List Lab) : HTail → ERow
  | .closed => ⟨ls, .closed⟩
  | .rigid r => ⟨ls, .rigid r⟩
  | .hole h => ⟨ls ++ (fill h).labels, (fill h).tail⟩

/-- A record tail kept by settling: not a hole. -/
def notHole : TVar → Bool
  | .hole _ => false
  | .rigid _ => true

/-- A type read through a filling of the effect holes, type holes
settled to `Int` and hole record tails dropped, as P_c is settled
(Package.purs:116, 130-132; records §1.2, N3). -/
def fillTy (fill : Nat → ERow) : HTy → Ty :=
  mapTy settleVar (fillTail fill) (·.filter notHole)
/-- A row read through a filling of the effect holes. -/
def fillRow (fill : Nat → ERow) : HRow → ERow :=
  mapRow settleVar (fillTail fill) (·.filter notHole)

/-- An obligation over P_cu (dossier §2 `Obl`): E1 `equal`; a
consumption under its reading; HandlerLit's mark and clause rows;
Install's frame mark, handler type and ambient row; Defer's row;
Entry's row; FailConcrete's payload. -/
inductive Obl where
  | equal (x y : HTy)
  | consume (rd : CReading) (s ρ : HRow)
  | handlerLit (own : Term) (cs : List HRow)
  | install (f : Term) (h : HTy) (ρ : HRow)
  | defer (d : HRow)
  | entry (r : HRow)
  | failConcrete (t : HTy)

/-- An obligation's check on the filled package: Equal.purs `samePTy`,
Consume.purs `consumed`, Sites.purs's checks; FailConcrete asks for the
key of a `Fail` label carrying the payload (Sites.purs:128-134). -/
def OblOK (fill : Nat → ERow) : Obl → Prop
  | .equal x y => TyEq (fillTy fill x) (fillTy fill y)
  | .consume rd s ρ => ConsumeOK rd (fillRow fill s) (fillRow fill ρ)
  | .handlerLit own cs => ∀ c ∈ cs, HandlerLitOK own (fillRow fill c)
  | .install f h ρ => InstallOK f (fillTy fill h) (fillRow fill ρ)
  | .defer d => DeferOK (fillRow fill d)
  | .entry r => EntryOK (fillRow fill r)
  | .failConcrete t => (keyW ⟨.fail, [fillTy fill t], .n⟩).isSome = true

/-- Every obligation passes under `fill`. -/
def Pass (os : List Obl) (fill : Nat → ERow) : Prop :=
  ∀ o ∈ os, OblOK fill o

/-- 1 if the tail is hole `h`. -/
def hit (h : Nat) (t : HTail) : Nat := if t = .hole h then 1 else 0

/-- Occurrences of effect hole `h` anywhere in a type. -/
def occTy (h : Nat) : HTy → Nat :=
  foldTy (· + ·) (hit h) (fun _ => 0) (fun _ _ => 0) (fun _ => 0)
/-- Occurrences of effect hole `h` anywhere in a row. -/
def occRow (h : Nat) : HRow → Nat :=
  foldRow (· + ·) (hit h) (fun _ => 0) (fun _ _ => 0) (fun _ => 0)

/-- A handler type's clause row in P_cu (rule J), if it is one. -/
def clauseRowH : HTy → Option HRow
  | .handler _ _ _ inf cl => some (cl.getD inf)
  | _ => none

/-- A count over every type and row an obligation carries, summed. -/
def oblSum (cTy : HTy → Nat) (cRow : HRow → Nat) : Obl → Nat
  | .equal x y => cTy x + cTy y
  | .consume _ s ρ => cRow s + cRow ρ
  | .handlerLit _ cs => (cs.map cRow).foldr (· + ·) 0
  | .install _ hty ρ => cTy hty + cRow ρ
  | .defer d => cRow d
  | .entry r => cRow r
  | .failConcrete t => cTy t

/-- Every occurrence of `h` in an obligation. -/
def occObl (h : Nat) : Obl → Nat := oblSum (occTy h) (occRow h)

/-- The source occurrences of `h` in an obligation (dossier §4.3): the
top-level tail of a consumption's source, of each HandlerLit clause
row, of Install's C (rule J), of Defer's row and of Entry's row. Target,
equality and unclassified positions count none. -/
def srcObl (h : Nat) : Obl → Nat
  | .equal _ _ => 0
  | .consume _ s _ => hit h s.tail
  | .handlerLit _ cs => (cs.map fun c => hit h c.tail).foldr (· + ·) 0
  | .install _ hty _ => ((clauseRowH hty).map fun c => hit h c.tail).getD 0
  | .defer d => hit h d.tail
  | .entry r => hit h r.tail
  | .failConcrete _ => 0

/-- Every occurrence of `h` in `os` is a source occurrence (dossier
§4.3). Positions §4.3 does not list count as not sources, which is
conservative: a handler type's R when it owns a C, and a handler type's
own arguments, at Install (both unread by `framed`). -/
def SourceOnly (h : Nat) (os : List Obl) : Prop :=
  ∀ o ∈ os, occObl h o = srcObl h o

instance (fill : Nat → ERow) (o : Obl) : Decidable (OblOK fill o) :=
  match o with
  | .equal x y =>
      inferInstanceAs (Decidable (TyEq (fillTy fill x) (fillTy fill y)))
  | .consume rd s ρ => inferInstanceAs
      (Decidable (ConsumeOK rd (fillRow fill s) (fillRow fill ρ)))
  | .handlerLit own cs =>
      inferInstanceAs (Decidable (∀ c ∈ cs, HandlerLitOK own (fillRow fill c)))
  | .install f h ρ => inferInstanceAs
      (Decidable (InstallOK f (fillTy fill h) (fillRow fill ρ)))
  | .defer d => inferInstanceAs (Decidable (DeferOK (fillRow fill d)))
  | .entry r => inferInstanceAs (Decidable (EntryOK (fillRow fill r)))
  | .failConcrete t => inferInstanceAs
      (Decidable ((keyW ⟨.fail, [fillTy fill t], .n⟩).isSome = true))

instance (os : List Obl) (fill : Nat → ERow) : Decidable (Pass os fill) :=
  inferInstanceAs (Decidable (∀ o ∈ os, OblOK fill o))

instance (h : Nat) (os : List Obl) : Decidable (SourceOnly h os) :=
  inferInstanceAs (Decidable (∀ o ∈ os, occObl h o = srcObl h o))

end Effects
