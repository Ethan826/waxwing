/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
an obligation's occurrences of a hole split into its source occurrences
(`srcObl`, dossier §4.3) and the rest, `NS`. `SourceOnly` is `NS` = 0,
and `NS` is zero exactly when no tail in the list `NST` counts. Forcing
renames `NST`'s tails. Records (statements round 3): the counts pass
`fun _ => 0` for record tails, as `occTy` does (record tails are type
variables, not effect tails), and the forcing maps pass `id`, as
`forceObl` does.
-/
import Effects.Proofs.Defaults.Maps

namespace Effects
namespace DefaultsD

/-- A count over every tail of a type. -/
def fT (ft : HTail → Nat) (x : HTy) : Nat :=
  foldTy (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) x
/-- A count over every tail of a list of types. -/
def fTs (ft : HTail → Nat) (xs : List HTy) : Nat :=
  foldTys (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) xs
/-- A count over every tail of a row, its own included. -/
def fR (ft : HTail → Nat) (x : HRow) : Nat :=
  foldRow (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) x
/-- A count over every tail inside a row's labels. -/
def fL (ft : HTail → Nat) (ls : List HLab) : Nat :=
  foldLabs (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) ls

/-- The count over an Install's handler type outside its C's top-level
tail (rule J: C is the owned row, else R). -/
def nsI (ft : HTail → Nat) : HTy → Nat
  | .handler _ as _ inf none => fTs ft as + fL ft inf.labels
  | .handler _ as _ inf (some c) => fTs ft as + fR ft inf + fL ft c.labels
  | x => fT ft x

/-- The count over an obligation's non-source positions (§4.3). -/
def NS (ft : HTail → Nat) : Obl → Nat
  | .equal x y => fT ft x + fT ft y
  | .consume _ s ρ => fL ft s.labels + fR ft ρ
  | .handlerLit _ cs => (cs.map fun c => fL ft c.labels).foldr (· + ·) 0
  | .install _ x ρ => nsI ft x + fR ft ρ
  | .defer d => fL ft d.labels
  | .entry r => fL ft r.labels
  | .failConcrete t => fT ft t

/-- The tails `nsI` counts. -/
def nsIT : HTy → List HTail
  | .handler _ as _ inf none => tlTys as ++ tlLabs inf.labels
  | .handler _ as _ inf (some c) =>
      tlTys as ++ tlRow inf ++ tlLabs c.labels
  | x => tlTy x

/-- The tails `NS` counts. -/
def NST : Obl → List HTail
  | .equal x y => tlTy x ++ tlTy y
  | .consume _ s ρ => tlLabs s.labels ++ tlRow ρ
  | .handlerLit _ cs => cs.flatMap fun c => tlLabs c.labels
  | .install _ x ρ => nsIT x ++ tlRow ρ
  | .defer d => tlLabs d.labels
  | .entry r => tlLabs r.labels
  | .failConcrete t => tlTy t

/-- A row's count is its labels' count plus its own tail's. -/
theorem fR_split (ft : HTail → Nat) (x : HRow) :
    fR ft x = fL ft x.labels + ft x.tail := by
  cases x; simp [fR, fL, foldRow]

/-- Every occurrence of `n` is a source occurrence or one `NS` counts. -/
theorem occ_split (n : Nat) (o : Obl) :
    occObl n o = NS (hit n) o + srcObl n o := by
  cases o with
  | equal x y => simp [occObl, oblSum, NS, srcObl, occTy, fT]
  | consume rd s ρ =>
    have := fR_split (hit n) s
    simp only [occObl, oblSum, NS, srcObl, occRow, fR] at *
    omega
  | handlerLit own cs =>
    simp only [occObl, oblSum, NS, srcObl]
    induction cs with
    | nil => rfl
    | cons c rest ih =>
      have := fR_split (hit n) c
      simp only [List.map_cons, List.foldr_cons, occRow, fR] at *
      omega
  | install f x ρ =>
    simp only [occObl, oblSum, NS, srcObl]
    cases x with
    | handler e as mk inf cl =>
      have h1 := fR_split (hit n) inf
      cases cl with
      | none =>
        simp only [occTy, occRow, foldTy, foldOpt, nsI, clauseRowH, Option.getD,
          Option.map, fR, fTs, fL] at *
        omega
      | some c =>
        have h2 := fR_split (hit n) c
        simp only [occTy, occRow, foldTy, foldOpt, nsI, clauseRowH, Option.getD,
          Option.map, fR, fTs, fL] at *
        omega
    | _ => simp [nsI, clauseRowH, occTy, occRow, fT, fR]
  | defer d =>
    have := fR_split (hit n) d
    simp only [occObl, oblSum, NS, srcObl, occRow, fR] at *
    omega
  | entry r =>
    have := fR_split (hit n) r
    simp only [occObl, oblSum, NS, srcObl, occRow, fR] at *
    omega
  | failConcrete t => simp [occObl, oblSum, NS, srcObl, occTy, fT]

/-- `NS` is zero exactly when every tail in `NST` counts zero. -/
theorem ns_zero (ft : HTail → Nat) (o : Obl) :
    NS ft o = 0 ↔ ∀ t ∈ NST o, ft t = 0 := by
  cases o with
  | handlerLit own cs =>
    simp only [NS, NST]
    induction cs with
    | nil => simp
    | cons c rest ih =>
      rw [List.map_cons, List.foldr_cons, Nat.add_eq_zero_iff, ih,
        List.flatMap_cons]
      simp only [fL, zLabs, List.mem_append, or_imp, forall_and]
  | install f x ρ =>
    cases x with
    | handler e as mk inf cl =>
      cases cl <;>
        simp [NS, NST, nsI, nsIT, fTs, fL, fR, zTys, zLabs, zRow, or_imp,
          forall_and, and_assoc]
    | _ => simp [NS, NST, nsI, nsIT, fT, fR, zTy, zRow, or_imp, forall_and]
  | _ => simp [NS, NST, fT, fL, fR, zTy, zLabs, zRow, or_imp, forall_and]

/-- `forceObl`'s type map is a tail renaming. -/
theorem force_ty (F : List (Nat × Nat)) :
    forceObl.ty F = mapTy TyG.var (ren (forceTail F)) id := rfl
/-- `forceObl`'s row map is a tail renaming. -/
theorem force_row (F : List (Nat × Nat)) :
    forceObl.row F = mapRow TyG.var (ren (forceTail F)) id := rfl

/-- A row's labels after renaming are its labels' renaming. -/
theorem labels_ren (g : HTail → HTail) (x : HRow) :
    (mapRow TyG.var (ren g) id x).labels =
      mapLabs TyG.var (ren g) id x.labels := by
  cases x; simp [mapRow, ren]

/-- Forcing renames the tails `NS` counts. -/
theorem nst_force (F : List (Nat × Nat)) (o : Obl) :
    NST (forceObl F o) = (NST o).map (forceTail F) := by
  cases o with
  | handlerLit own cs =>
    simp only [forceObl, NST, force_row]
    induction cs with
    | nil => rfl
    | cons c rest ih =>
      simp [List.flatMap_cons, labels_ren, rLabs] at *
      exact ih
  | install f x ρ =>
    cases x with
    | handler e as mk inf cl =>
      cases cl <;>
        simp [forceObl, NST, force_ty, force_row, nsIT, mapTy, mapOpt,
          rTys, rRow, rLabs, labels_ren]
    | _ => simp [forceObl, NST, force_ty, force_row, nsIT, mapTy, tlTy, rRow, rFields,
      rTy, rTys, rRows]
  | _ =>
    simp [forceObl, NST, force_ty, force_row, rTy, rRow, rLabs, labels_ren]

end DefaultsD
end Effects
