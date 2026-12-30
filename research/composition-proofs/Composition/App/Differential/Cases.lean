/-
P-G0 Part B: how an exported case is read (research/pg0/export-lean.mjs
writes it) and when the model agrees with the compiled answer in it.

An atom is a five-digit number: 1ttuu is `types[tt] = types[uu]`, 2rrll
says that row rr lacks label ll, 3rrss that rows rr and ss are disjoint,
and 4tttt and 5tttt ask that `types[tttt]` be printable and comparable.
A case's head is ddcca: assumptions dd, candidate cc, compiled answer a.
-/
import Composition.App.Differential.ModelProofs
import Composition.App.Differential.DataVocabulary

namespace Composition.App.Differential

open Composition Composition.Syntax

/-- Entry `n` of a list written in rows of ten. -/
def entryAt {α : Type} (rows : List (List α)) (n : Nat) (missing : α) : α :=
  (rows.getD (n / 10) []).getD (n % 10) missing

def typeAt (n : Nat) : Ty := entryAt types n (.base 4)

/-- The equations and row atoms among a case's atoms. -/
def equationsOf : List Nat → Atoms
  | [] => []
  | n :: rest =>
    let more := equationsOf rest
    match n / 10000 with
    | 1 => .eq (typeAt (n / 100 % 100)) (typeAt (n % 100)) :: more
    | 2 => .lacks (n / 100 % 100) (n % 100) :: more
    | 3 => .disjoint (n / 100 % 100) (n % 100) :: more
    | 4 => more
    | 5 => more
    | _ => .ff :: more

/-- The types of the requirements among them. The model judges printable
and comparable alike: they differ only in what is open. -/
def asksOf : List Nat → List Ty
  | [] => []
  | n :: rest =>
    let more := asksOf rest
    match n / 10000 with
    | 4 => typeAt (n % 10000) :: more
    | 5 => typeAt (n % 10000) :: more
    | _ => more

/-- `p` and the rows `r`, `s` and `w` are rigid. -/
def problemOf (head : Nat) (atoms : List Nat) : SigProblemA Nat Nat :=
  ⟨[0], [0, 1, 4], entryAt assumptions (head / 1000) [.ff], equationsOf atoms⟩

def candidateOf (head : Nat) : SubstA Nat Nat :=
  entryAt candidates (head / 10 % 100) ⟨[], []⟩

/-- The model gives the compiled answer. -/
def agrees (case : Nat × List Nat) : Bool :=
  answer (problemOf case.1 case.2) (candidateOf case.1) (asksOf case.2) ==
    case.1 % 10

/-- A case of one atom: the atom's digits, then the head's. -/
def single (n : Nat) : Nat × List Nat := (n % 100000, [n / 100000])

/-- A case that both sides accept is one of which PG1 to PG6 speak. -/
theorem agrees_accepted (head : Nat) (atoms : List Nat)
    (h : agrees (head, atoms) = true) (accepted : head % 10 = 0) :
    G0Accepts order (problemOf head atoms) (candidateOf head) ∧
      ∀ t ∈ asksOf atoms, AskAccepted table kind order
        (problemOf head atoms).D (candidateOf head) t := by
  rw [← answer_accepted]
  simpa [agrees, accepted] using h

/-- PG3 and PG6 also ask that `D` speak of rigid rows only. -/
theorem assumptions_rigid : ∀ rows ∈ assumptions, ∀ D ∈ rows,
    RigidD (⟨[0], [0, 1, 4], D, []⟩ : SigProblemA Nat Nat) := by
  simp [assumptions, RigidD]

end Composition.App.Differential
