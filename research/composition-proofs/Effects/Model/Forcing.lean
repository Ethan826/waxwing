/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Forcing (Forced.purs; Complete.purs `forceAll`) on obligations, for
H3b: P_in's forced C tails become copies of their sources in P_cu.
Amended 2026-11-30 (fidelity review I1; widened by the recheck): a
forcing must have the shape completion and record check 2 give it,
`ForcedOK`.
-/
import Effects.Model.Holes

namespace Effects

/-- Each forced C tail, a hole of P_in, becomes a copy of its source R
tail: forced hole `f` renamed to source hole `s` for each `(f, s)` in
`F` (the first pair for `f`). This is exact only for a bare-hole image:
the code binds the forced tail to its source's whole input image,
labels included (Complete.purs:110-116), so in general forcing is the
row substitution `substObl` (Effects.Model.ForcedRows; round 2 B2, with
B2-R refuting the renaming). -/
def forceTail (F : List (Nat × Nat)) : HTail → HTail
  | .hole n => .hole ((F.lookup n).getD n)
  | t => t

/-- An obligation of P_in read in P_cu: every hole renamed by forcing. -/
def forceObl (F : List (Nat × Nat)) : Obl → Obl
  | .equal x y => .equal (ty x) (ty y)
  | .consume rd s ρ => .consume rd (row s) (row ρ)
  | .handlerLit own cs => .handlerLit own (cs.map row)
  | .install f h ρ => .install f (ty h) (row ρ)
  | .defer d => .defer (row d)
  | .entry r => .entry (row r)
  | .failConcrete t => .failConcrete (ty t)
where
  /-- A type with its holes renamed. -/
  ty : HTy → HTy := mapTy TyG.var (fun ls t => ⟨ls, forceTail F t⟩) id
  /-- A row with its holes renamed. -/
  row : HRow → HRow := mapRow TyG.var (fun ls t => ⟨ls, forceTail F t⟩) id

/-- 1 at a handler type whose R ends in hole `s` and whose owned C ends
in hole `f`: the shape of an instance result with a forced ResultC
(Forced.purs:29-36, `inference` tail the source, `clauses` tail the
forced variable). -/
def forcedHit (f s : Nat) (ti : HTail) (tc : Option HTail) : Nat :=
  if ti = .hole s ∧ tc = some (.hole f) then 1 else 0

/-- 1 at an `AtInstalledC` consumption whose source ends in hole `f`
(`siteReading .atInstalledC` is the only reading with arguments, tail
and marks false, true, false). -/
def installedCHit (f : Nat) : Obl → Nat
  | .consume rd src _ =>
      if rd = siteReading .atInstalledC ∧ src.tail = .hole f then 1 else 0
  | _ => 0

/-- How often hole `f` occurs in an obligation where record check 2
places a forced tail: the C tail of a handler type whose R tail is hole
`s`, or the tail of an `AtInstalledC` source. -/
def forcedObl (f s : Nat) (o : Obl) : Nat :=
  oblSum (foldTy (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0))
    (foldRow (· + ·) (fun _ => 0) (fun _ => 0) (forcedHit f s) (fun _ => 0)) o +
  installedCHit f o

/-- `F` is a forcing as completion makes one. Forced.purs:29-36 pairs
each forced tail with its source (distinct forced holes, none its own
source); record check 2 (Record.purs:17-20; RecordRefs.purs:5-8,
121-125) places it: every occurrence of a forced hole `f` in P_in is
the C tail of a handler type whose R tail is `f`'s source (an exact
copy of the forcing instance's result), or the tail of an
`AtInstalledC` source (a copy of that result's clause row, the
companion every Install emits, RecordCompanions.purs:150-154). The
model checks the tails, not that the copies are exact. -/
def ForcedOK (F : List (Nat × Nat)) (os : List Obl) : Prop :=
  (F.map (·.1)).Nodup ∧
  ∀ p ∈ F, p.1 ≠ p.2 ∧ ∀ o ∈ os, occObl p.1 o = forcedObl p.1 p.2 o

instance (F : List (Nat × Nat)) (os : List Obl) : Decidable (ForcedOK F os) :=
  inferInstanceAs (Decidable (_ ∧ _))

end Effects
