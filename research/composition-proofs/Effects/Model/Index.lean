/-
Part of the owner's statements interface for the effect-validator proof
dossier, statements round 3 (records, approved 2026-12-12,
docs/plans/2026-12-12-effects-statements-records.md Part 2 (b)).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

The fast checker's definitions, kept apart from the model (X28: the
fast checker is not the model; W3 is proved for the model through an
equality theorem). The model's `oblsOf` and reading definitions are
unchanged (review 6); this file defines its own reader-parametrized
reading `oblsOfR`, connected to the model by IDX0.

- `NT`: a Braun-indexed binary trie (Okasaki, "Three Algorithms on
  Braun Trees", JFP 7(6), 1997; Knuth TAOCP vol. 3 §6.3): key 0 at the
  root, key k>0 in child (k−1) mod 2 at key (k−1)/2.
- `Idx`, `toPkg`: a package's four maps as tries; the element's
  package is `toPkg I` (keys distinct by construction).
- `Reader`, `listReader`, `trieReader`, `oblsOfR`: reading through
  lookup functions.
- `completeI`: completion on tries; `idxBEq`: the Boolean equality the
  one-time completion check decides; `chunkStatus`, `elemStatus`: the
  chunked gate statuses.
-/
import Effects.Model.Erased
import Effects.Model.Structural
import Effects.Model.Written

namespace Effects

/-- A Braun-indexed binary trie over `Nat` keys: a node holds the value
at its own key, if any. -/
inductive NT (α : Type) where
  | leaf
  | node (v : Option α) (l r : NT α)

namespace NT

variable {α : Type}

/-- The value at key `k`: key 0 at the root; key k>0 in the left child
at (k−1)/2 when (k−1) is even, else in the right child. Structural on
the trie. -/
def find : NT α → Nat → Option α
  | .leaf, _ => none
  | .node v l r, k =>
      if k = 0 then v
      else if (k - 1) % 2 = 0 then find l ((k - 1) / 2) else find r ((k - 1) / 2)

/-- The bindings in preorder: the root's at key 0, then the left
child's (key j there is 2j+1 here), then the right child's (2j+2). -/
def toList : NT α → List (Nat × α)
  | .leaf => []
  | .node v l r =>
      (v.map fun a => (0, a)).toList ++
        (toList l).map (fun p => (2 * p.1 + 1, p.2)) ++
        (toList r).map (fun p => (2 * p.1 + 2, p.2))

/-- The value at key `k` changed by `f`, with fuel; `upd` gives fuel
`k + 1`, which suffices since (k−1)/2 < k. -/
def updF (f : Option α → Option α) : Nat → NT α → Nat → NT α
  | 0, t, _ => t
  | fuel + 1, t, k =>
      match t with
      | .leaf =>
          if k = 0 then .node (f none) .leaf .leaf
          else if (k - 1) % 2 = 0 then .node none (updF f fuel .leaf ((k - 1) / 2)) .leaf
          else .node none .leaf (updF f fuel .leaf ((k - 1) / 2))
      | .node v l r =>
          if k = 0 then .node (f v) l r
          else if (k - 1) % 2 = 0 then .node v (updF f fuel l ((k - 1) / 2)) r
          else .node v l (updF f fuel r ((k - 1) / 2))

/-- The value at key `k` changed by `f`. -/
def upd (f : Option α → Option α) (t : NT α) (k : Nat) : NT α := updF f (k + 1) t k

/-- `Map.insert`: overwrite. -/
def insert (t : NT α) (k : Nat) (a : α) : NT α := upd (fun _ => some a) t k

/-- Insert if absent: an existing binding is kept (the model's
`bindFrom` appends, and the first match wins). -/
def insertIfAbsent (t : NT α) (k : Nat) (a : α) : NT α :=
  upd (fun o => o.orElse fun _ => some a) t k

/-- Structural equality of two tries under `eq`. -/
def beq (eq : α → α → Bool) : NT α → NT α → Bool
  | .leaf, .leaf => true
  | .node v l r, .node v' l' r' =>
      (match v, v' with
        | none, none => true
        | some a, some b => eq a b
        | _, _ => false) && beq eq l l' && beq eq r r'
  | _, _ => false

end NT

/-- A package's four maps as tries (the exporter's emitted index). -/
structure Idx where
  types : NT HTy
  rows : NT RecRow
  effects : NT HRow
  marks : NT Term

/-- The element's package: each trie's bindings as a list. -/
def toPkg (I : Idx) : Pkg :=
  ⟨I.types.toList, I.rows.toList, I.effects.toList, I.marks.toList⟩

/-- Lookup functions for the four maps. -/
structure Reader where
  types : Nat → Option HTy
  rows : Nat → Option RecRow
  effects : Nat → Option HRow
  marks : Nat → Option Term

/-- The model's lookups (`List.lookup`, first match). -/
def listReader (P : Pkg) : Reader :=
  ⟨fun k => P.types.lookup k, fun k => P.rows.lookup k, fun k => P.effects.lookup k,
    fun k => P.marks.lookup k⟩

/-- The trie lookups. -/
def trieReader (I : Idx) : Reader :=
  ⟨I.types.find, I.rows.find, I.effects.find, I.marks.find⟩

/-- `markUnder` through a reader. -/
def markUnderR (R : Reader) : MMark → Option Term
  | .written t => some t
  | .at pos => R.marks pos

/-- `srcImage` through a reader. -/
def srcImageR (R : Reader) : ESrc → Option HRow
  | .rigid k => some ⟨[], .rigid k⟩
  | .fresh n => R.effects n

/-- `tailUnder` through a reader. -/
def tailUnderR (R : Reader) : MVarT → Option RecRow
  | .rigid k => some ⟨[], [.rigid k]⟩
  | .flex v => R.rows v

mutual
/-- `underTy` (Effects.Model.Recorded) with every lookup through `R`;
arm for arm the same. -/
def underTyR (R : Reader) (x : MTy) : Option HTy :=
  match x with
  | .base b => some (.base b)
  | .var (.rigid k) => some (.var (.rigid k))
  | .var (.flex v) => R.types v
  | .arrow p e r => do
      pure (.arrow (← underTyR R p) (← underRowR R e) (← underTyR R r))
  | .data t as rs => do
      pure (.data t (← underTysR R as) (← underRowsR R rs))
  | .handler e as mk inf cl => do
      let as' ← underTysR R as
      let mk' ← markUnderR R mk
      let inf' ← underRowR R inf
      let cl' ← underOptR R cl
      pure (.handler e as' mk' inf' cl')
  | .record fs ts => do
      let own ← underFieldsR R fs
      let spliced ← ts.mapM (tailUnderR R)
      pure (.record (sortFields (own ++ spliced.flatMap (·.fields)))
        (isort tvarLe (spliced.flatMap (·.tails))))
termination_by structural x
/-- `underFields` through `R`. -/
def underFieldsR (R : Reader) (fs : List (Nat × MTy)) :
    Option (List (Nat × HTy)) :=
  match fs with
  | [] => some []
  | f :: rest => do pure ((← underFieldR R f) :: (← underFieldsR R rest))
termination_by structural fs
/-- `underField` through `R`. -/
def underFieldR (R : Reader) (f : Nat × MTy) : Option (Nat × HTy) :=
  match f with
  | (l, t) => (underTyR R t).map fun t' => (l, t')
termination_by structural f
/-- `underTys` through `R`. -/
def underTysR (R : Reader) (xs : List MTy) : Option (List HTy) :=
  match xs with
  | [] => some []
  | p :: ps => do pure ((← underTyR R p) :: (← underTysR R ps))
termination_by structural xs
/-- `underRows` through `R`. -/
def underRowsR (R : Reader) (xs : List MRow) : Option (List HRow) :=
  match xs with
  | [] => some []
  | x :: rest => do pure ((← underRowR R x) :: (← underRowsR R rest))
termination_by structural xs
/-- `underOpt` through `R`. -/
def underOptR (R : Reader) (x : Option MRow) : Option (Option HRow) :=
  match x with
  | none => some none
  | some c => (underRowR R c).map some
termination_by structural x
/-- `underRow` through `R`. -/
def underRowR (R : Reader) (x : MRow) : Option HRow :=
  match x with
  | ⟨ls, t⟩ => do
      let ls' ← underLabsR R ls
      match t with
      | none => pure ⟨ls', .closed⟩
      | some e => (srcImageR R e).map fun img => ⟨ls' ++ img.labels, img.tail⟩
termination_by structural x
/-- `underLabs` through `R`. -/
def underLabsR (R : Reader) (ls : List MLab) : Option (List HLab) :=
  match ls with
  | [] => some []
  | a :: rest => do pure ((← underLabR R a) :: (← underLabsR R rest))
termination_by structural ls
/-- `underLab` through `R`. -/
def underLabR (R : Reader) (a : MLab) : Option HLab :=
  match a with
  | ⟨e, as, mk⟩ => do pure ⟨e, ← underTysR R as, ← markUnderR R mk⟩
termination_by structural a
end

/-- `varRow` through `R`. -/
def varRowR (R : Reader) (e : ESrc) : Option HRow := underRowR R ⟨[], some e⟩

/-- `oblOf` (Effects.Model.Recorded) through `R`. -/
def oblOfR (R : Reader) : MObl → Option Obl
  | .equal x y => do pure (.equal (← underTyR R x) (← underTyR R y))
  | .consume site _ _ s ρ => do
      pure (.consume (siteReading site) (← underRowR R s) (← underRowR R ρ))
  | .handlerLit m cs => do
      pure (.handlerLit (← R.marks m) (← cs.mapM (varRowR R)))
  | .install frame h ρ =>
      match h with
      | .handler .. => do
          pure (.install (← R.marks frame) (← underTyR R h) (← underRowR R ρ))
      | _ => none
  | .defer d => do pure (.defer (← varRowR R d))
  | .entry r => do pure (.entry (← underRowR R r))
  | .failConcrete t => do pure (.failConcrete (← underTyR R t))
  | .unsupported => none

/-- `oblsOf` through `R`. -/
def oblsOfR (R : Reader) (ms : List MObl) : Option (List Obl) := ms.mapM (oblOfR R)

/-- `boundAt` on the input index. -/
def boundAtI (I : Idx) : Nat × VSort → Bool
  | (v, .type) => (I.types.find v).isSome
  | (v, .row) => (I.rows.find v).isSome

/-- `bindFrom` on tries: insert-if-absent; the hole counter advances on
every listed variable, a skipped duplicate included (IDX3's second
separating example). -/
def bindFromI (I : Idx) : Nat → List (Nat × VSort) → Idx
  | _, [] => I
  | k, (v, .type) :: rest =>
      bindFromI { I with types := I.types.insertIfAbsent v (.var (.hole k)) } (k + 1) rest
  | k, (v, .row) :: rest =>
      bindFromI { I with rows := I.rows.insertIfAbsent v ⟨[], [.hole k]⟩ } (k + 1) rest

/-- `forceAll` on tries: overwrite in `foldl` order, each source read
from the input index `input` (IDX3's first and third separating
examples). -/
def forceAllI (pr : Problem) (input I : Idx) : Idx :=
  { I with effects := pr.forced.foldl step I.effects }
where
  /-- One forced tail. -/
  step (effs : NT HRow) (f : Nat × ESrc) : NT HRow :=
    match srcImageR (trieReader input) f.2 with
    | some img => effs.insert f.1 img
    | none => effs

/-- `complete` on tries: fresh holes numbered from `nextHole` of the
element's package, then forcing. -/
def completeI (pr : Problem) (I : Idx) : Idx :=
  forceAllI pr I
    (bindFromI I (nextHole (toPkg I)) (pr.flex.filter fun vs => !boundAtI I vs))

/-- The one-time completion check's Boolean equality of two indices. -/
def idxBEq (I J : Idx) : Bool :=
  I.types.beq tyBEq J.types && I.rows.beq (fun r s => tyBEq r.ty s.ty) J.rows &&
    I.effects.beq rowBEq J.effects && I.marks.beq (fun a b => decide (a = b)) J.marks

/-- A chunk's status: `none` when some obligation has no reading, else
whether every obligation read is Written (`wrObl`). -/
def chunkStatus (R : Reader) (c : List MObl) : Option Bool :=
  (oblsOfR R c).map (·.all wrObl)

instance (os : List Obl) : Decidable (Written os) :=
  inferInstanceAs (Decidable (∀ o ∈ os, wrObl o = true))

/-- An element's status from its chunks: `none` exactly when some chunk
is `none` (review 10); else whether every chunk is Written. -/
def elemStatus (R : Reader) (cs : List (List MObl)) : Option Bool :=
  (cs.mapM (chunkStatus R)).map (·.all id)

end Effects
