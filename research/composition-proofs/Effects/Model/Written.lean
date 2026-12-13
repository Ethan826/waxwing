/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

The target-position default (round 2 Part 2, §2.2; owner ruling 8):
`Written`, a syntactic condition on P_cu's obligations that reads only
which labels are written in front of each tail (their keys, and their
arguments recursively) and the tails. INVENTED: no published source
(round 2 §4.1, decision 5). Also `unmark` (W-ign), `asH` and
`Admissible` (W2).
-/
import Effects.Model.Recorded

namespace Effects

/-- A label's key read at ∅ (`keyW` of the label with its arguments
filled by ⟨⟩). Keys never depend on effect fillings: `typeHead` reads no
row (Package.purs:233-245; X20). -/
def keyH (a : HLab) : Option LabelKey :=
  keyW ⟨a.ref, a.args.map (fillTy fun _ => emptyRow), a.mark⟩

section Generic

variable {A B K : Type} [DecidableEq K]

/-- Two written label lists compared for equality, per key: for each key
of the left, equal counts and `R` rank by rank (`Pairwise2`); for each
key of the right, equal counts. Keyless labels are not grouped. -/
def WrLabels (keyL : A → Option K) (keyR : B → Option K)
    (R : A → B → Prop)
    (x : List A) (y : List B) : Prop :=
  (∀ k ∈ keysOf keyL x, Pairwise2 R (group keyL x k) (group keyR y k)) ∧
  (∀ k ∈ keysOf keyR y, countKey keyL x k = countKey keyR y k)

instance {keyL : A → Option K} {keyR : B → Option K} {R : A → B → Prop}
    [∀ a b, Decidable (R a b)] {x : List A} {y : List B} :
    Decidable (WrLabels keyL keyR R x y) :=
  inferInstanceAs (Decidable (_ ∧ _))

end Generic

/-- Not one tail a hole and the other rigid. -/
def tailsWr : HTail → HTail → Bool
  | .hole _, .rigid _ => false
  | .rigid _, .hole _ => false
  | _, _ => true

mutual
/-- Written for two types compared for equality, following `tyEqB`'s
recursion (Model/Equal.lean:49-104), on the left type: arrows by
parameter, result and row (arguments read); data by arguments and row
arguments; handler types by arguments, R against R (arguments read)
and, unless neither side owns a C, clause row against clause row
(arguments not read; rule J: a side without C uses its R); records by
`wrTy` on both sides' fields sorted by label, pairwise, truncating like
`zipWith` (labels and tails are not read: no filling changes them,
and `fillTy` drops hole record tails whatever the filling; records
§1.2, N5). Any other pair, different constructors included, is
true (no filling passes there anyway). -/
def wrTy (x y : HTy) : Bool :=
  match x, y with
  | .arrow p e r, .arrow p' e' r' => wrTy p p' && wrRow true e e' && wrTy r r'
  | .data _ as rs, .data _ as' rs' => wrTys as as' && wrRows rs rs'
  | .handler _ as _ inf cl, .handler _ as' _ inf' cl' =>
      wrTys as as' && wrRow true inf inf' &&
        match cl, cl' with
        | none, none => true
        | some c, _ => wrRow false c (cl'.getD inf')
        | none, some c' => wrRow false inf c'
  | .record fs _, .record fs' _ =>
      (List.zipWith (fun a b => a.2 b.2) (sortFields (wrFieldsC fs))
        (sortFields fs')).all id
  | _, _ => true
termination_by structural x
/-- Each field with its `wrTy` closure, in the order written. -/
def wrFieldsC (fs : List (Nat × HTy)) : List (Nat × (HTy → Bool)) :=
  match fs with
  | [] => []
  | f :: rest => wrFieldC f :: wrFieldsC rest
termination_by structural fs
/-- One field: its label and `wrTy` of its type. -/
def wrFieldC (f : Nat × HTy) : Nat × (HTy → Bool) :=
  match f with
  | (l, t) => (l, wrTy t)
termination_by structural f
/-- `wrTy` pairwise, truncating like `zipWith` (fidelity note F5). -/
def wrTys (xs ys : List HTy) : Bool :=
  match xs, ys with
  | p :: ps, q :: qs => wrTy p q && wrTys ps qs
  | _, _ => true
termination_by structural xs
/-- `wrRow true` pairwise, truncating. -/
def wrRows (xs ys : List HRow) : Bool :=
  match xs, ys with
  | x :: rest, y :: rest' => wrRow true x y && wrRows rest rest'
  | _, _ => true
termination_by structural xs
/-- Written for two rows compared for equality: (1) per key, the two
written label lists have equal counts; (2) not one tail a hole and the
other rigid; (3) if `args`, `wrTy` on the arguments of each rank pair.
Each left label carries its comparison closure, as `rowEqB` does. -/
def wrRow (args : Bool) (x y : HRow) : Bool :=
  match x with
  | ⟨ls, t⟩ =>
      decide (WrLabels (fun c : HLab × (HLab → Bool) => keyH c.1) keyH
        (fun c b => c.2 b = true) (wrLabsC args ls) y.labels) &&
        tailsWr t y.tail
termination_by structural x
/-- Each label with its comparison closure. -/
def wrLabsC (args : Bool) (ls : List HLab) : List (HLab × (HLab → Bool)) :=
  match ls with
  | [] => []
  | a :: rest => (a, wrLabC args a) :: wrLabsC args rest
termination_by structural ls
/-- A label against a right label: `wrTys` on the arguments if read. -/
def wrLabC (args : Bool) (a : HLab) : HLab → Bool :=
  match a with
  | ⟨_, as, _⟩ => fun b => !args || wrTys as b.args
termination_by structural a
end

/-- Every written label of `s` has its rank partner among `ρ`'s written
labels. -/
def allFound (s ρ : HRow) : Bool := (partners keyH s ρ).all (·.2.isSome)

/-- `s.tail = rigid r → ρ.tail = rigid r` (so ρ's tail is not a hole). -/
def rigidKept (s ρ : HRow) : Bool :=
  match s.tail with
  | .rigid r => decide (ρ.tail = .rigid r)
  | _ => true

/-- Written for one obligation (round 2 §2.2). -/
def wrObl : Obl → Bool
  | .equal x y => wrTy x y
  | .consume rd s ρ =>
      allFound s ρ && (!rd.tail || rigidKept s ρ) &&
        (!rd.arguments ||
          (Edges keyH s ρ).all fun p => wrTys p.1.args p.2.args)
  | .install _ h ρ =>
      match clauseRowH h with
      | some c => allFound c ρ && rigidKept c ρ
      | none => true
  | _ => true

/-- Written: every obligation is (round 2 §2.2). -/
def Written (os : List Obl) : Prop := ∀ o ∈ os, wrObl o = true

instance (os : List Obl) : Decidable (Written os) :=
  inferInstanceAs (Decidable (∀ o ∈ os, wrObl o = true))

mutual
/-- A type with every mark N: each label's, each handler type's. -/
def unmarkTy (x : HTy) : HTy :=
  match x with
  | .base b => .base b
  | .var v => .var v
  | .arrow p e r => .arrow (unmarkTy p) (unmarkRow e) (unmarkTy r)
  | .data t as rs => .data t (unmarkTys as) (unmarkRows rs)
  | .handler e as _ inf cl =>
      .handler e (unmarkTys as) .n (unmarkRow inf) (unmarkOpt cl)
  | .record fs ts => .record (unmarkFields fs) ts
termination_by structural x
/-- `unmarkTy` on each field's type, labels kept. -/
def unmarkFields (fs : List (Nat × HTy)) : List (Nat × HTy) :=
  match fs with
  | [] => []
  | f :: rest => unmarkField f :: unmarkFields rest
termination_by structural fs
/-- `unmarkTy` on one field's type. -/
def unmarkField (f : Nat × HTy) : Nat × HTy :=
  match f with
  | (l, t) => (l, unmarkTy t)
termination_by structural f
/-- `unmarkTy` on a list. -/
def unmarkTys (xs : List HTy) : List HTy :=
  match xs with
  | [] => []
  | p :: ps => unmarkTy p :: unmarkTys ps
termination_by structural xs
/-- `unmarkRow` on a list. -/
def unmarkRows (xs : List HRow) : List HRow :=
  match xs with
  | [] => []
  | x :: rest => unmarkRow x :: unmarkRows rest
termination_by structural xs
/-- `unmarkRow` on an optional row. -/
def unmarkOpt (x : Option HRow) : Option HRow :=
  match x with
  | none => none
  | some c => some (unmarkRow c)
termination_by structural x
/-- A row with every mark N. -/
def unmarkRow (x : HRow) : HRow :=
  match x with
  | ⟨ls, t⟩ => ⟨unmarkLabs ls, t⟩
termination_by structural x
/-- `unmarkLab` on a list. -/
def unmarkLabs (ls : List HLab) : List HLab :=
  match ls with
  | [] => []
  | a :: rest => unmarkLab a :: unmarkLabs rest
termination_by structural ls
/-- A label marked N, its arguments unmarked. -/
def unmarkLab (a : HLab) : HLab :=
  match a with
  | ⟨e, as, _⟩ => ⟨e, unmarkTys as, .n⟩
termination_by structural a
end

/-- An obligation with every label mark at every depth, every handler
type's mark, Install's frame and HandlerLit's own mark set to N. -/
def unmark : Obl → Obl
  | .equal x y => .equal (unmarkTy x) (unmarkTy y)
  | .consume rd s ρ => .consume rd (unmarkRow s) (unmarkRow ρ)
  | .handlerLit _ cs => .handlerLit .n (cs.map unmarkRow)
  | .install _ h ρ => .install .n (unmarkTy h) (unmarkRow ρ)
  | .defer d => .defer (unmarkRow d)
  | .entry r => .entry (unmarkRow r)
  | .failConcrete t => .failConcrete (unmarkTy t)

/-- A completed tail as a tail of P_cu. -/
def tailH : Tail → HTail
  | .closed => .closed
  | .rigid r => .rigid r

/-- A hole-free row as an `HRow`. -/
def asH : ERow → HRow := mapRow TyG.var (fun ls t => ⟨ls, tailH t⟩) id

/-- A filling W2 may write into P_in (round 2 §2.3): no undeclared rigid
tail (Witness.purs:161-164 `outsideTail`), and keyed at every depth, as
I3 (j) demands of images. -/
def Admissible (pr : ProblemR) (fill : Nat → ERow) : Prop :=
  ∀ h, (∀ r, (fill h).tail = .rigid r → r ∈ pr.effRigids) ∧
    wkRow (fill h) = true

end Effects
