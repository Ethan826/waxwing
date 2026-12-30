/-
P-G0 Part B: the Boolean model (Model.lean) says what G0Statements says.
So PG1 to PG6 apply to every exported case that both sides accept, and a
case that the model does not accept is one that G0Statements refuses.
-/
import Composition.App.Differential.TableProofs

namespace Composition.App.Differential

open Composition Composition.Syntax

/-! ## Rows and definedness -/

private theorem listsLacks_iff (D : Atoms) (r l : Nat) :
    listsLacks D r l = true ↔ ListsLacks D r l := by
  simp only [listsLacks, ListsLacks, List.any_eq_true]
  constructor
  · rintro ⟨a, ha, h⟩
    cases a <;> simp at h
    obtain ⟨rfl, rfl⟩ := h
    exact ha
  · exact fun h => ⟨_, h, by simp⟩

private theorem listsApart_iff (D : Atoms) (r s : Nat) :
    listsApart D r s = true ↔ ListsApart D r s := by
  simp only [listsApart, ListsApart, Bool.and_eq_true, bne_iff_ne,
    List.any_eq_true]
  refine and_congr_right fun _ => ⟨?_, ?_⟩
  · rintro ⟨a, ha, h⟩
    cases a <;> simp at h
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact .inl ha
    · exact .inr ha
  · rintro (h | h) <;> exact ⟨_, h, by simp⟩

private theorem pairwise_iff {rel : Nat → Nat → Bool}
    {R : Nat → Nat → Prop} (h : ∀ x y, rel x y = true ↔ R x y) :
    ∀ l, pairwise rel l = true ↔ l.Pairwise R
  | [] => by simp [pairwise]
  | x :: xs => by simp [pairwise, pairwise_iff h xs, h]

private theorem nodup_iff (l : List Nat) :
    pairwise (· != ·) l = true ↔ l.Nodup :=
  pairwise_iff (fun x y => by simp) l

mutual
  private theorem defined_iff (D : Atoms) : ∀ t : Ty,
      defined D t = true ↔ DefinedA D t
    | .base _ => by simp [defined, DefinedA]
    | .arrow t u => by
      simp [defined, DefinedA, defined_iff D t, defined_iff D u]
    | .tvar _ => by simp [defined, DefinedA]
    | .record fs _ => by
      simp [defined, DefinedA, nodup_iff, listsLacks_iff,
        pairwise_iff (listsApart_iff D), definedF_iff D fs, and_assoc]
    | .app _ as => by simp [defined, DefinedA, definedArgs_iff D as]

  private theorem definedF_iff (D : Atoms) : ∀ fs : Fields,
      definedF D fs = true ↔ DefinedFA D fs
    | .nil => by simp [definedF, DefinedFA]
    | .cons _ t rest => by
      simp [definedF, DefinedFA, defined_iff D t, definedF_iff D rest]

  private theorem definedArgs_iff (D : Atoms) : ∀ as : Args,
      definedArgs D as = true ↔ DefinedArgsA D as
    | .nil => by simp [definedArgs, DefinedArgsA]
    | .cons t rest => by
      simp [definedArgs, DefinedArgsA, defined_iff D t,
        definedArgs_iff D rest]
end

private theorem all_ne (l : List Nat) (x : Nat) :
    l.all (x != ·) = true ↔ x ∉ l := by
  simp only [List.all_eq_true, bne_iff_ne]
  exact ⟨fun h hx => h x hx rfl, fun h y hy e => h (e ▸ hy)⟩

private theorem rowLacks_iff (D : Atoms) (w : RowT) (l : Nat) :
    rowLacks D w l = true ↔ RowLacks D w l := by
  rw [rowLacks, Bool.and_eq_true, all_ne]
  simp [RowLacks, listsLacks_iff]

private theorem rowsApart_iff (D : Atoms) (w v : RowT) :
    rowsApart D w v = true ↔ RowsApart D w v := by
  simp [rowsApart, RowsApart, rowLacks_iff, listsApart_iff, and_assoc]

/-! ## Equality -/

private theorem sameNats_iff : ∀ l k, sameNats l k = true ↔ l = k
  | [], [] => by simp [sameNats]
  | [], _ :: _ => by simp [sameNats]
  | _ :: _, [] => by simp [sameNats]
  | x :: xs, y :: ys => by simp [sameNats, sameNats_iff xs ys]

mutual
  private theorem same_iff : ∀ t u : Ty, same t u = true ↔ t = u
    | .base _, u => by cases u <;> simp [same]
    | .arrow t t', u => by
      cases u <;> simp [same, same_iff t, same_iff t']
    | .tvar _, u => by cases u <;> simp [same]
    | .record fs _, u => by
      cases u <;> simp [same, sameF_iff fs, sameNats_iff]
    | .app _ as, u => by cases u <;> simp [same, sameArgs_iff as]

  private theorem sameF_iff : ∀ fs gs : Fields, sameF fs gs = true ↔ fs = gs
    | .nil, gs => by cases gs <;> simp [sameF]
    | .cons _ t rest, gs => by
      cases gs <;> simp [sameF, same_iff t, sameF_iff rest, and_assoc]

  private theorem sameArgs_iff : ∀ as bs : Args,
      sameArgs as bs = true ↔ as = bs
    | .nil, bs => by cases bs <;> simp [sameArgs]
    | .cons t rest, bs => by
      cases bs <;> simp [sameArgs, same_iff t, sameArgs_iff rest]
end

/-! ## Generic candidates -/

mutual
  private theorem avoids_iff (kt kr : List Nat) : ∀ t : Ty,
      avoids kt kr t = true ↔ AvoidsA kt kr t
    | .base _ => by simp [avoids, AvoidsA]
    | .arrow t u => by
      simp [avoids, AvoidsA, avoids_iff kt kr t, avoids_iff kt kr u]
    | .tvar n => by rw [avoids, all_ne, AvoidsA]
    | .record fs tails => by
      rw [avoids, Bool.and_eq_true, List.all_eq_true, avoidsF_iff kt kr fs]
      simp only [all_ne, AvoidsA]
    | .app _ as => by simp [avoids, AvoidsA, avoidsArgs_iff kt kr as]

  private theorem avoidsF_iff (kt kr : List Nat) : ∀ fs : Fields,
      avoidsF kt kr fs = true ↔ AvoidsFA kt kr fs
    | .nil => by simp [avoidsF, AvoidsFA]
    | .cons _ t rest => by
      simp [avoidsF, AvoidsFA, avoids_iff kt kr t, avoidsF_iff kt kr rest]

  private theorem avoidsArgs_iff (kt kr : List Nat) : ∀ as : Args,
      avoidsArgs kt kr as = true ↔ AvoidsArgsA kt kr as
    | .nil => by simp [avoidsArgs, AvoidsArgsA]
    | .cons t rest => by
      simp [avoidsArgs, AvoidsArgsA, avoids_iff kt kr t,
        avoidsArgs_iff kt kr rest]
end

private theorem all_apart (ks l : List Nat) :
    ks.all (fun n => l.all (n != ·)) = true ↔ ∀ n ∈ ks, n ∉ l := by
  simp only [List.all_eq_true (l := ks), all_ne]

private theorem generic_iff (P : SigProblemA Nat Nat) (σ : SubstA Nat Nat) :
    generic P σ = true ↔ GenericA P σ := by
  simp only [generic, GenericA, Bool.and_eq_true, all_apart, nodup_iff,
    and_assoc]
  simp only [List.all_eq_true, avoids_iff]

/-! ## Answers -/

private theorem twoStep_accepted (d r : Bool) :
    twoStep d r = 0 ↔ d = true ∧ r = true := by
  cases d <;> cases r <;> simp [twoStep]

private theorem twoStep_undefined (d r : Bool) :
    twoStep d r = 2 ↔ ¬ d = true := by
  cases d <;> cases r <;> simp [twoStep]

private theorem atomAnswer_accepted (D : Atoms) (σ : SubstA Nat Nat)
    (a : AtomA Nat Nat) :
    atomAnswer D σ a = 0 ↔ AtomAccepted order D σ a := by
  cases a <;> simp only [atomAnswer, AtomAccepted, twoStep_accepted,
    Bool.and_eq_true, rowDefined, defined_iff, same_iff, rowLacks_iff,
    rowsApart_iff, and_assoc]
  simp

/-- The part of `AtomAccepted` that asks for definedness. -/
def AtomDefined (D : Atoms) (σ : SubstA Nat Nat) : AtomA Nat Nat → Prop
  | .eq t u => DefinedA D (canonA order (substTA σ t)) ∧
      DefinedA D (canonA order (substTA σ u))
  | .lacks r _ => DefinedA D (.record (rowOfA σ r).1 (rowOfA σ r).2)
  | .disjoint r s => DefinedA D (.record (rowOfA σ r).1 (rowOfA σ r).2) ∧
      DefinedA D (.record (rowOfA σ s).1 (rowOfA σ s).2)
  | .ff => True

/-- An atom's answer is "undefined" exactly when that part fails. -/
theorem atomAnswer_undefined (D : Atoms) (σ : SubstA Nat Nat)
    (a : AtomA Nat Nat) :
    atomAnswer D σ a = 2 ↔ ¬ AtomDefined D σ a := by
  cases a <;> simp only [atomAnswer, AtomDefined, twoStep_undefined,
    Bool.and_eq_true, rowDefined, defined_iff]
  simp

private theorem askAnswer_accepted (D : Atoms) (σ : SubstA Nat Nat)
    (t : Ty) :
    askAnswer D σ t = 0 ↔ AskAccepted table kind order D σ t := by
  simp only [askAnswer, AskAccepted, ← judged_iff, ← defined_iff]
  split
  · split <;> simp_all
  · simp_all

/-- A requirement's answer is "undefined" exactly when it is judged to
hold and its type is not defined. -/
theorem askAnswer_undefined (D : Atoms) (σ : SubstA Nat Nat) (t : Ty) :
    askAnswer D σ t = 2 ↔
      JudgedHolds table kind (canonA order (substTA σ t)) ∧
        ¬ DefinedA D (canonA order (substTA σ t)) := by
  simp only [askAnswer, ← judged_iff, ← defined_iff]
  split
  · split <;> simp_all
  · simp_all

private theorem first_accepted : ∀ l : List Nat,
    first l = 0 ↔ ∀ n ∈ l, n = 0
  | [] => by simp [first]
  | 0 :: rest => by simp [first, first_accepted rest]
  | (n + 1) :: _ => by simp [first]

private theorem first_ne_one : ∀ l : List Nat, (∀ n ∈ l, n ≠ 1) →
    first l ≠ 1
  | [], _ => by simp [first]
  | 0 :: rest, h => by
    simpa [first] using first_ne_one rest fun n hn => h n (.tail _ hn)
  | (n + 1) :: _, h => by simpa [first] using h (n + 1) (.head _)

/-- The model accepts exactly the cases of which G0Statements' check and
its requirement clause hold, so PG1 to PG6 speak of them. -/
theorem answer_accepted (P : SigProblemA Nat Nat) (σ : SubstA Nat Nat)
    (asks : List Ty) : answer P σ asks = 0 ↔ G0Accepts order P σ ∧
      ∀ t ∈ asks, AskAccepted table kind order P.D σ t := by
  simp only [answer, G0Accepts, ← generic_iff, ← atomAnswer_accepted,
    ← askAnswer_accepted]
  split <;> simp_all [first_accepted, or_imp, forall_and]

/-- And it answers "not generic" exactly when the candidate is not. -/
theorem answer_notGeneric (P : SigProblemA Nat Nat) (σ : SubstA Nat Nat)
    (asks : List Ty) : answer P σ asks = 1 ↔ ¬ GenericA P σ := by
  have h : first (P.B.map (atomAnswer P.D σ) ++
      asks.map (askAnswer P.D σ)) ≠ 1 := by
    refine first_ne_one _ fun n hn => ?_
    simp only [List.mem_append, List.mem_map] at hn
    rcases hn with ⟨a, _, rfl⟩ | ⟨t, _, rfl⟩
    · cases a <;> simp only [atomAnswer, twoStep] <;> grind
    · simp only [askAnswer]; grind
  simp only [answer, ← generic_iff]
  split <;> simp_all

end Composition.App.Differential
