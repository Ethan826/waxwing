/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

B2's definitions (round 2 §1.2; owner ruling 1: extraction at hole
level, images spliced, forcing a row substitution). Completion binds a
forced tail to its source's whole input image (Complete.purs:110-116).
`pseudo` binds each forced tail to a fresh hole instead, and `sigma`
maps that hole to the image, so P_cu's reading is `sigma` applied after
the pseudo package's: ordinary substitution composition (Leijen's
unifier property, waxwing-papers/l05.txt:397-401). `ForcedOK′` is
`ForcedOK` (Effects.Model.Forcing) for a substitution of images.
Round 2's Σ is written `Sg`: `Σ` is reserved syntax in Lean.
-/
import Effects.Model.Recorded
import Effects.Model.Structural

namespace Effects

/-- The fresh number of an effect variable, if it is fresh. -/
def ESrc.freshOf : ESrc → Option Nat
  | .rigid _ => none
  | .fresh n => some n

/-- The forced tails are as completion and I3 leave them: one per
instance path (Forced.purs:35); every source has an image in P_in
(Malformed.purs:5-12: a missing source is a missing key); a source is
never itself forced (RecordRefs.purs:94, 113-115; Record.purs:149-150);
P_in binds no forced tail (I3 BindsForced, Malformed.purs:89-91). The
third clause is round 2's `∀ n, p.2 = .fresh n → n ∉ …`, written over
`freshOf` so that it is decidable. -/
def WellForced (pr : Problem) (P : Pkg) : Prop :=
  (pr.forced.map (·.1)).Nodup ∧
  (∀ p ∈ pr.forced, (srcImage P p.2).isSome = true) ∧
  (∀ p ∈ pr.forced, ∀ n ∈ p.2.freshOf.toList,
    n ∉ pr.forced.map (·.1)) ∧
  (∀ p ∈ pr.forced, (P.effects.lookup p.1).isNone = true)

instance (pr : Problem) (P : Pkg) : Decidable (WellForced pr P) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

/-- The pseudo package: `freshHoles pr P`, plus each forced tail `f_i`
bound to the bare hole `nextHole (freshHoles pr P) + i`, prepended in
order as `forceAll` prepends. -/
def pseudo (pr : Problem) (P : Pkg) : Pkg :=
  let Q := freshHoles pr P
  { Q with
    effects := pr.forced.zipIdx.foldl
      (fun effs pi => (pi.1.1, ⟨[], .hole (nextHole Q + pi.2)⟩) :: effs)
      Q.effects }

/-- The substitution completion applies after `pseudo`: each pseudo hole
of `f_i` to `srcImage P src_i`. Total; under `WellForced` no entry is
dropped. -/
def sigma (pr : Problem) (P : Pkg) : List (Nat × HRow) :=
  pr.forced.zipIdx.filterMap fun (p, i) =>
    (srcImage P p.2).map fun img => (nextHole (freshHoles pr P) + i, img)

/-- A row rebuilt from its labels and tail, a hole bound by `Σ` spliced
(labels, then the image's labels and tail; the first binding). -/
def substTail (Sg : List (Nat × HRow)) (ls : List HLab) : HTail → HRow
  | .hole n =>
      match Sg.lookup n with
      | some σ => ⟨ls ++ σ.labels, σ.tail⟩
      | none => ⟨ls, .hole n⟩
  | t => ⟨ls, t⟩

/-- An obligation with `Σ` applied at every depth (as `forceObl`). -/
def substObl (Sg : List (Nat × HRow)) : Obl → Obl
  | .equal x y => .equal (ty x) (ty y)
  | .consume rd s ρ => .consume rd (row s) (row ρ)
  | .handlerLit own cs => .handlerLit own (cs.map row)
  | .install f h ρ => .install f (ty h) (row ρ)
  | .defer d => .defer (row d)
  | .entry r => .entry (row r)
  | .failConcrete t => .failConcrete (ty t)
where
  /-- A type with `Σ` applied. -/
  ty : HTy → HTy := mapTy TyG.var (substTail Sg) id
  /-- A row with `Σ` applied. -/
  row : HRow → HRow := mapRow TyG.var (substTail Sg) id

/-- `r = ⟨_ ++ σ.labels, σ.tail⟩`: `r` ends with `σ`. -/
def endsWith (σ r : HRow) : Bool :=
  decide (r.tail = σ.tail) &&
    labsBEq (r.labels.drop (r.labels.length - σ.labels.length)) σ.labels

/-- 1 at a handler type whose R ends with `σ` and whose C ends in hole
`n`. -/
def ownedAt (n : Nat) (σ : HRow) (inf : HRow) (cl : Option HRow) : Nat :=
  if endsWith σ inf = true ∧ cl.map (·.tail) = some (.hole n) then 1 else 0

/-- The occurrences of hole `n` that are the C tail of a handler type
whose R ends with `σ`, at any depth. -/
def ownedHit' (n : Nat) (σ : HRow) : Obl → Nat :=
  oblSum (foldTyR (· + ·) (fun _ => 0) (fun _ => 0) (ownedAt n σ) (fun _ => 0))
    (foldRowR (· + ·) (fun _ => 0) (fun _ => 0) (ownedAt n σ)
      (fun _ => 0))

/-- The occurrences of hole `n` where record check 2 places a forced
tail with image `σ`: (i) `ownedHit′`, or (ii) the top-level tail of a
consumption source read as `siteReading .atInstalledC`. -/
def forcedObl' (n : Nat) (σ : HRow) (o : Obl) : Nat :=
  ownedHit' n σ o + installedCHit n o

/-- `Σ` is a forcing as completion makes one, at the image level:
distinct keys; no key inside any image; every occurrence of a key is a
placed one; and an `AtInstalledC` occurrence comes with an owned
handler type for the same key (record check 2 with check 4,
RecordRefs.purs:95-100, RecordCompanions.purs:152-153). -/
def ForcedOK' (Sg : List (Nat × HRow)) (os : List Obl) : Prop :=
  (Sg.map (·.1)).Nodup ∧
  (∀ p ∈ Sg, ∀ q ∈ Sg, occRow p.1 q.2 = 0) ∧
  ∀ p ∈ Sg, (∀ o ∈ os, occObl p.1 o = forcedObl' p.1 p.2 o) ∧
    ((∃ o ∈ os, installedCHit p.1 o ≠ 0) →
      ∃ o ∈ os, ownedHit' p.1 p.2 o ≠ 0)

instance (Sg : List (Nat × HRow)) (os : List Obl) :
    Decidable (ForcedOK' Sg os) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- The renaming built from `Σ`: each bare-hole image `⟨[], hole s⟩`
gives `(key, s)`. -/
def renOf (Sg : List (Nat × HRow)) : List (Nat × Nat) :=
  Sg.filterMap fun p =>
    match p.2 with
    | ⟨[], .hole s⟩ => some (p.1, s)
    | _ => none

/-- Every image of `Σ` is a bare hole. -/
def Bare (Sg : List (Nat × HRow)) : Prop :=
  ∀ p ∈ Sg, p.2.labels = [] ∧ ∃ s, p.2.tail = .hole s

end Effects
