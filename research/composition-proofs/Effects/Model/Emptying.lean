/-
Part of the owner's statements interface for the effect-validator proof
dossier. Definitions only; proofs live elsewhere. Nothing here may be
edited by a proof agent.

Emptying one rigid effect-row variable (docs/plans/
2026-12-27-hprime-statements.md, D0 and D4), for HP4.
-/
import Effects.Model.Holes

namespace Effects

/-- D4: the tail `rigid ϱ` becomes closed; every other tail stays. -/
def cutTail (ϱ : Nat) : HTail → HTail
  | .closed => .closed
  | .rigid r => if r = ϱ then .closed else .rigid r
  | .hole h => .hole h

/-- D4 on a type: `cutTail` at every effect tail, at any depth,
label arguments included. No label is added or removed; marks, type
variables and record tails stay. -/
def cutTy (ϱ : Nat) : HTy → HTy :=
  mapTy .var (fun ls t => ⟨ls, cutTail ϱ t⟩) id
/-- D4 on a row. -/
def cutRow (ϱ : Nat) : HRow → HRow :=
  mapRow .var (fun ls t => ⟨ls, cutTail ϱ t⟩) id

/-- An obligation with its types and rows changed. -/
def mapObl (onTy : HTy → HTy) (onRow : HRow → HRow) : Obl → Obl
  | .equal x y => .equal (onTy x) (onTy y)
  | .consume rd s ρ => .consume rd (onRow s) (onRow ρ)
  | .handlerLit own cs => .handlerLit own (cs.map onRow)
  | .install f h ρ => .install f (onTy h) (onRow ρ)
  | .defer d => .defer (onRow d)
  | .entry r => .entry (onRow r)
  | .failConcrete t => .failConcrete (onTy t)

/-- D0's `cutObl`. -/
def cutObl (ϱ : Nat) : Obl → Obl := mapObl (cutTy ϱ) (cutRow ϱ)

/-- D0: no effect hole anywhere in the obligation, so `OblOK` does not
read the filling. Type holes are allowed: they settle to `Int` whatever
the filling is. -/
def EffHoleFree (o : Obl) : Prop := ∀ h, occObl h o = 0

/-- For HP4's control: `rigid ϱ` replaced by the labels and tail of `X`,
the labels spliced after the row's own. -/
def putEnd (ϱ : Nat) (X : HRow) (ls : List HLab) : HTail → HRow
  | .rigid r => if r = ϱ then ⟨ls ++ X.labels, X.tail⟩ else ⟨ls, .rigid r⟩
  | t => ⟨ls, t⟩

/-- `putEnd` at every effect tail of an obligation. -/
def putObl (ϱ : Nat) (X : HRow) : Obl → Obl :=
  mapObl (mapTy .var (putEnd ϱ X) id) (mapRow .var (putEnd ϱ X) id)

end Effects
