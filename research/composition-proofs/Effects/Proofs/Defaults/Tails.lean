/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
the row tails of a type, listed at every depth, and the fact that a sum
of counts over a type's tails is zero exactly when every tail counts
zero. Also: a pair `lookup` finds is in the list. Records (statements round
3): a record's fields are traversed; its tails are type variables, not
row tails, so every fold here passes `fun _ => 0` for them.
-/
import Effects.Model.Forcing

namespace Effects
namespace DefaultsD

section Tails

variable {T U : Type}

mutual
/-- Every row tail of a type, at every depth, in traversal order. -/
def tlTy (x : TyG T) : List T :=
  match x with
  | .base _ => []
  | .var _ => []
  | .arrow p e r => tlTy p ++ tlRow e ++ tlTy r
  | .data _ as rs => tlTys as ++ tlRows rs
  | .handler _ as _ inf cl => tlTys as ++ tlRow inf ++ tlOpt cl
  | .record fs _ => tlFields fs
termination_by structural x
/-- `tlTy` over each field's type (record tails are not row tails). -/
def tlFields (fs : List (Nat × TyG T)) : List T :=
  match fs with
  | [] => []
  | f :: rest => tlField f ++ tlFields rest
termination_by structural fs
/-- `tlTy` of one field's type. -/
def tlField (f : Nat × TyG T) : List T :=
  match f with
  | (_, t) => tlTy t
termination_by structural f
/-- `tlTy` over a list. -/
def tlTys (xs : List (TyG T)) : List T :=
  match xs with
  | [] => []
  | p :: ps => tlTy p ++ tlTys ps
termination_by structural xs
/-- `tlRow` over a list. -/
def tlRows (xs : List (RowG (LabG (TyG T)) T)) : List T :=
  match xs with
  | [] => []
  | x :: rest => tlRow x ++ tlRows rest
termination_by structural xs
/-- `tlRow` on an optional row. -/
def tlOpt (x : Option (RowG (LabG (TyG T)) T)) : List T :=
  match x with
  | none => []
  | some c => tlRow c
termination_by structural x
/-- A row's tails: its labels' arguments', then its own tail. -/
def tlRow (x : RowG (LabG (TyG T)) T) : List T :=
  match x with
  | ⟨ls, t⟩ => tlLabs ls ++ [t]
termination_by structural x
/-- `tlLab` over a list. -/
def tlLabs (ls : List (LabG (TyG T))) : List T :=
  match ls with
  | [] => []
  | a :: rest => tlLab a ++ tlLabs rest
termination_by structural ls
/-- A label's tails: those of its arguments. -/
def tlLab (a : LabG (TyG T)) : List T :=
  match a with
  | ⟨_, as, _⟩ => tlTys as
termination_by structural a
end

variable (ft : T → Nat)

/-- A fold of zeros over record tails is zero. -/
theorem foldr_skip_zero (ts : List TVar) :
    ts.foldr (fun (_ : TVar) (a : Nat) => a) 0 = 0 := by
  induction ts <;> simp_all

mutual
/-- A sum of tail counts over a type is zero exactly when every tail of
the type counts zero. Record tails are type variables, not row tails,
so they count zero (`fl := fun _ => 0`; statements round 3 added that
argument without changing what is summed). -/
theorem zTy (x : TyG T) :
    foldTy (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) x = 0 ↔
      ∀ t ∈ tlTy x, ft t = 0 :=
  match x with
  | .base _ => by simp [foldTy, tlTy]
  | .var _ => by simp [foldTy, tlTy]
  | .arrow p e r => by
    simp [foldTy, tlTy, zTy p, zRow e, zTy r, or_imp, forall_and,
      and_assoc]
  | .data _ as rs => by
    simp [foldTy, tlTy, zTys as, zRows rs, or_imp, forall_and]
  | .handler _ as _ inf cl => by
    simp [foldTy, tlTy, zTys as, zRow inf, zOpt cl, or_imp,
      forall_and, and_assoc]
  | .record fs ts => by simp [foldTy, tlTy, zFields fs, foldr_skip_zero]
termination_by structural x
/-- `zTy` over each field's type. -/
theorem zFields (fs : List (Nat × TyG T)) :
    foldFields (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) fs = 0 ↔
      ∀ t ∈ tlFields fs, ft t = 0 :=
  match fs with
  | [] => by simp [foldFields, tlFields]
  | f :: rest => by
    simp [foldFields, tlFields, zField f, zFields rest, or_imp, forall_and]
termination_by structural fs
/-- `zTy` of one field's type. -/
theorem zField (f : Nat × TyG T) :
    foldField (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) f = 0 ↔
      ∀ t ∈ tlField f, ft t = 0 :=
  match f with
  | (_, t) => by simp [foldField, tlField, zTy t]
termination_by structural f
/-- `zTy` over a list. -/
theorem zTys (xs : List (TyG T)) :
    foldTys (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) xs = 0 ↔
      ∀ t ∈ tlTys xs, ft t = 0 :=
  match xs with
  | [] => by simp [foldTys, tlTys]
  | p :: ps => by
    simp [foldTys, tlTys, zTy p, zTys ps, or_imp, forall_and]
termination_by structural xs
/-- `zRow` over a list. -/
theorem zRows (xs : List (RowG (LabG (TyG T)) T)) :
    foldRows (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) xs = 0 ↔
      ∀ t ∈ tlRows xs, ft t = 0 :=
  match xs with
  | [] => by simp [foldRows, tlRows]
  | x :: rest => by
    simp [foldRows, tlRows, zRow x, zRows rest, or_imp, forall_and]
termination_by structural xs
/-- `zRow` on an optional row. -/
theorem zOpt (x : Option (RowG (LabG (TyG T)) T)) :
    foldOpt (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) x = 0 ↔
      ∀ t ∈ tlOpt x, ft t = 0 :=
  match x with
  | none => by simp [foldOpt, tlOpt]
  | some c => by simp [foldOpt, tlOpt, zRow c]
termination_by structural x
/-- A row's tail sum is zero exactly when each of its tails counts zero. -/
theorem zRow (x : RowG (LabG (TyG T)) T) :
    foldRow (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) x = 0 ↔
      ∀ t ∈ tlRow x, ft t = 0 :=
  match x with
  | ⟨ls, t⟩ => by
    simp [foldRow, tlRow, zLabs ls, or_imp, forall_and]
termination_by structural x
/-- `zLab` over a list. -/
theorem zLabs (ls : List (LabG (TyG T))) :
    foldLabs (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) ls = 0 ↔
      ∀ t ∈ tlLabs ls, ft t = 0 :=
  match ls with
  | [] => by simp [foldLabs, tlLabs]
  | a :: rest => by
    simp [foldLabs, tlLabs, zLab a, zLabs rest, or_imp, forall_and]
termination_by structural ls
/-- A label's tail sum is zero exactly when its arguments' tails all
count zero. -/
theorem zLab (a : LabG (TyG T)) :
    foldLab (· + ·) ft (fun _ => 0) (fun _ _ => 0) (fun _ => 0) a = 0 ↔
      ∀ t ∈ tlLab a, ft t = 0 :=
  match a with
  | ⟨_, as, _⟩ => by simp [foldLab, tlLab, zTys as]
termination_by structural a
end

end Tails

/-- A pair found by `lookup` is in the list. -/
theorem lookup_mem' {β : Type} :
    ∀ {l : List (Nat × β)} {n : Nat} {x : β}, l.lookup n = some x → (n, x) ∈ l
  | [], _, _, h => nomatch h
  | (a, b) :: rest, n, x, h => by
    unfold List.lookup at h
    cases e : (n == a) with
    | true =>
      rw [e] at h
      have := eq_of_beq e; subst this
      cases h; exact List.mem_cons_self
    | false => rw [e] at h; exact List.mem_cons_of_mem _ (lookup_mem' h)

end DefaultsD
end Effects
