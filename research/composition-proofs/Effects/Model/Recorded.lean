/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2 approved by the owner 2026-12-11,
docs/plans/2026-12-11-effects-statements-round2.md). Definitions only;
proofs live elsewhere. Nothing here may be edited by a proof agent.

The recorded problem (round 2 §1.0, the shared model extension for B1,
B2 and B3): recorded marked types and rows (Domain/Recorded/Effect.purs
`MTy`, `MRow`, `MLabel`, `MarkRef`), recorded obligations
(`Obligation`), and reading them through a package (Package.purs
`under`, `underRow`, `labelUnder`, `markUnder`). An effect variable is
an `ESrc` (X10); arrow spines are read structurally (X9). Records are
included (statements round 3, records §1.1-1.2; X9's record half
lifted).
-/
import Effects.Model.Completion
import Effects.Model.Forcing

namespace Effects

deriving instance DecidableEq for ESrc

/-- A recorded mark (`MarkRef`, Package.purs:218-223 `markUnder`): a
written term, or the package's mark at a position (positions as `Nat`). -/
inductive MMark where
  | written (t : Term)
  | at (pos : Nat)
  deriving DecidableEq, Repr

/-- A recorded type variable (`Var`): a declared rigid (`RigidVar`) or a
flexible variable (`FreshVar`), the latter numbered as the package's
`types` keys. -/
inductive MVarT where
  | rigid (k : Nat)
  | flex (v : Nat)
  deriving DecidableEq, Repr

/-- A recorded label over argument types `Y` (`MLabel`). -/
structure MLabG (Y : Type) where
  ref : ERef
  args : List Y
  mark : MMark

/-- Recorded marked types (`MTy`, Effect.purs:81-87). The nesting has
`TyG`'s shape; a row's tail is `Option ESrc`. A record is `MRecord`
(Effect.purs:85): fields and tails in source order, as generation
writes them (Generate/Marked.purs:101-102). -/
inductive MTy where
  | base (b : Base)
  | var (v : MVarT)
  | arrow (p : MTy) (e : RowG (MLabG MTy) (Option ESrc)) (r : MTy)
  | data (t : Nat) (as : List MTy) (rs : List (RowG (MLabG MTy) (Option ESrc)))
  | handler (e : ERef) (as : List MTy) (mk : MMark)
      (inf : RowG (MLabG MTy) (Option ESrc))
      (cl : Option (RowG (MLabG MTy) (Option ESrc)))
  | record (fs : List (Nat × MTy)) (tails : List MVarT)

/-- Recorded labels. -/
abbrev MLab := MLabG MTy
/-- Recorded rows (`MRow`): labels and an optional effect variable. -/
abbrev MRow := RowG MLab (Option ESrc)

/-- Recorded obligations (Domain/Recorded/Effect.purs `Obligation`,
lines 121-140) as round 2 §1.0 models them: a consumption keeps its
site and recorded flags; HandlerLit keeps its mark position and clause
row variables (its `inference` and `clauses` variables are dropped);
Defer keeps its `row` variable (`enclosing` is dropped). -/
inductive MObl where
  | equal (x y : MTy)
  | consume (site : Site) (marks bare : Bool) (s ρ : MRow)
  | handlerLit (m : Nat) (cs : List ESrc)
  | install (frame : Nat) (h : MTy) (ρ : MRow)
  | defer (d : ESrc)
  | entry (r : MRow)
  | failConcrete (t : MTy)
  | unsupported

/-- The recorded problem with the parts round 2 §4.1 adds ("`Problem`
gains `obls`, the instance results and `effRigids`"). A separate
structure extending `Problem`, so that `Problem`'s two-field
constructor, used by existing proofs, is unchanged (fidelity note F1).
`results` are the forcing instances' result types (RecordEntries.purs
`copiesOf`, lines 79-88); `effRigids` the declared rigid effect
variables (Effect.purs:205 `effectRigids`). `obls` is not a field: the
statements take the recorded obligations `ms` separately (cleanup,
amended 2026-12-11/12, owner approval after the faithfulness review). -/
structure ProblemR extends Problem where
  results : List MTy
  effRigids : List Nat

/-- Package.purs `markUnder` (lines 218-223). -/
def markUnder (P : Pkg) : MMark → Option Term
  | .written t => some t
  | .at pos => P.marks.lookup pos

/-- Package.purs `tailUnder` (lines 174-177): a rigid tail is a record of
itself; a flexible one its record-row image. -/
def tailUnder (P : Pkg) : MVarT → Option RecRow
  | .rigid k => some ⟨[], [.rigid k]⟩
  | .flex v => P.rows.lookup v

mutual
/-- Package.purs `under` (lines 151-172): a rigid is itself, a flexible
variable its image (`none` when unbound); arrows read structurally
(X9); a record (lines 156-169) reads its own fields, then `tailUnder`
each tail, concatenates own fields then the images' fields in recorded
tail order, sorts the fields stably by label and the tails. -/
def underTy (P : Pkg) (x : MTy) : Option HTy :=
  match x with
  | .base b => some (.base b)
  | .var (.rigid k) => some (.var (.rigid k))
  | .var (.flex v) => P.types.lookup v
  | .arrow p e r => do
      let p' ← underTy P p
      let e' ← underRow P e
      let r' ← underTy P r
      pure (.arrow p' e' r')
  | .data t as rs => do
      let as' ← underTys P as
      let rs' ← underRows P rs
      pure (.data t as' rs')
  | .handler e as mk inf cl => do
      let as' ← underTys P as
      let mk' ← markUnder P mk
      let inf' ← underRow P inf
      let cl' ← underOpt P cl
      pure (.handler e as' mk' inf' cl')
  | .record fs ts => do
      let own ← underFields P fs
      let spliced ← ts.mapM (tailUnder P)
      pure (.record (sortFields (own ++ spliced.flatMap (·.fields)))
        (isort tvarLe (spliced.flatMap (·.tails))))
termination_by structural x
/-- Each field read (`traverse field`, Package.purs:165), labels kept. -/
def underFields (P : Pkg) (fs : List (Nat × MTy)) : Option (List (Nat × HTy)) :=
  match fs with
  | [] => some []
  | f :: rest => do
      let f' ← underField P f
      let rest' ← underFields P rest
      pure (f' :: rest')
termination_by structural fs
/-- One field read (Package.purs:165 `field`). -/
def underField (P : Pkg) (f : Nat × MTy) : Option (Nat × HTy) :=
  match f with
  | (l, t) => (underTy P t).map fun t' => (l, t')
termination_by structural f
/-- `underTy` on a list (`traverse`). -/
def underTys (P : Pkg) (xs : List MTy) : Option (List HTy) :=
  match xs with
  | [] => some []
  | p :: ps => do
      let p' ← underTy P p
      let ps' ← underTys P ps
      pure (p' :: ps')
termination_by structural xs
/-- `underRow` on a list. -/
def underRows (P : Pkg) (xs : List MRow) : Option (List HRow) :=
  match xs with
  | [] => some []
  | x :: rest => do
      let x' ← underRow P x
      let rest' ← underRows P rest
      pure (x' :: rest')
termination_by structural xs
/-- `underRow` on an optional row. -/
def underOpt (P : Pkg) (x : Option MRow) : Option (Option HRow) :=
  match x with
  | none => some none
  | some c => (underRow P c).map some
termination_by structural x
/-- Package.purs `underRow` (lines 201-210): the recorded labels, then
the tail's image's labels and tail (`srcImage`); no tail is closed. -/
def underRow (P : Pkg) (x : MRow) : Option HRow :=
  match x with
  | ⟨ls, t⟩ => do
      let ls' ← underLabs P ls
      match t with
      | none => pure ⟨ls', .closed⟩
      | some e =>
          (srcImage P e).map fun img => ⟨ls' ++ img.labels, img.tail⟩
termination_by structural x
/-- `labelUnder` on a list. -/
def underLabs (P : Pkg) (ls : List MLab) : Option (List HLab) :=
  match ls with
  | [] => some []
  | a :: rest => do
      let a' ← underLab P a
      let rest' ← underLabs P rest
      pure (a' :: rest')
termination_by structural ls
/-- Package.purs `labelUnder` (lines 212-216): arguments and mark. -/
def underLab (P : Pkg) (a : MLab) : Option HLab :=
  match a with
  | ⟨e, as, mk⟩ => do
      let as' ← underTys P as
      let mk' ← markUnder P mk
      pure ⟨e, as', mk'⟩
termination_by structural a
end

/-- The row of an effect variable alone (Sites.purs `variableRow`,
lines 147-149). -/
def varRow (P : Pkg) (e : ESrc) : Option HRow := underRow P ⟨[], some e⟩

/-- A recorded obligation read through a package (round 2 §1.0;
Consume.purs:66-83, Sites.purs:62-134). A consumption reads under
`siteReading site`, whatever its recorded flags. Install is read only
for a recorded handler type (Sites.purs:76-82); `unsupported` has no
reading. -/
def oblOf (P : Pkg) : MObl → Option Obl
  | .equal x y => do pure (.equal (← underTy P x) (← underTy P y))
  | .consume site _ _ s ρ => do
      pure (.consume (siteReading site) (← underRow P s) (← underRow P ρ))
  | .handlerLit m cs => do
      pure (.handlerLit (← P.marks.lookup m) (← cs.mapM (varRow P)))
  | .install frame h ρ =>
      match h with
      | .handler .. => do
          pure (.install (← P.marks.lookup frame) (← underTy P h)
            (← underRow P ρ))
      | _ => none
  | .defer d => do pure (.defer (← varRow P d))
  | .entry r => do pure (.entry (← underRow P r))
  | .failConcrete t => do pure (.failConcrete (← underTy P t))
  | .unsupported => none

/-- Every recorded obligation read (`none` if any has no reading). -/
def oblsOf (P : Pkg) (ms : List MObl) : Option (List Obl) := ms.mapM (oblOf P)

/-- The package's type images. -/
def imagesTy (P : Pkg) : List HTy := P.types.map (·.2)
/-- The package's record-row images (the rows map). -/
def imagesRec (P : Pkg) : List RecRow := P.rows.map (·.2)
/-- The package's effect images. -/
def imagesRow (P : Pkg) : List HRow := P.effects.map (·.2)

end Effects
