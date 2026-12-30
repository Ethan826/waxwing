/-
P-G0 Part B (docs/plans/2026-12-29-pg0-comparison.md §2): G0Statements'
check as Boolean functions, so that the kernel can run it on the cases
exported from the compiled check. ModelProofs.lean proves that each is
true exactly when its proposition holds. Labels and bases are numbers;
the declared types are those of research/pg0/grammar.mjs.
-/
import Composition.App.G0Statements

namespace Composition.App.Differential

open Composition Composition.Syntax

abbrev Ty := TExprA Nat Nat
abbrev Fields := FieldsA Nat Nat
abbrev Args := ArgsA Nat Nat
abbrev RowT := Fields × List Nat
abbrev Atoms := ProblemA Nat Nat

/-! ## The order of canonical forms -/

def insertBy {α : Type} (key : α → Nat) (x : α) : List α → List α
  | [] => [x]
  | y :: ys => if (key x).ble (key y) then x :: y :: ys
    else y :: insertBy key x ys

/-- Insertion sort: stable, as the compiler's `sortWith` is. -/
def sortBy {α : Type} (key : α → Nat) : List α → List α
  | [] => []
  | x :: xs => insertBy key x (sortBy key xs)

private theorem insertBy_perm {α : Type} (key : α → Nat) (x : α) :
    ∀ l, (insertBy key x l).Perm (x :: l)
  | [] => .refl _
  | y :: ys => by
    unfold insertBy
    split
    · exact .refl _
    · exact ((insertBy_perm key x ys).cons y).trans (.swap x y ys)

private theorem sortBy_perm {α : Type} (key : α → Nat) :
    ∀ l, (sortBy key l).Perm l
  | [] => .refl _
  | x :: xs => (insertBy_perm key x _).trans ((sortBy_perm key xs).cons x)

/-- Fields by label, tails by number. -/
def order : Orders Nat Nat :=
  ⟨sortBy (·.1), sortBy id, sortBy_perm _, sortBy_perm _⟩

/-! ## The declared types -/

/-- N = 0 and H = 1 without parameters, L = 2 and F = 3 with one; H and F
hold a function. Z = 4 is not declared. -/
def table : Table Nat Nat
  | 0 => some ⟨0, [[.base 0]]⟩
  | 1 => some ⟨0, [[.arrow (.base 0) (.base 0)]]⟩
  | 2 => some ⟨1, [[.param 0]]⟩
  | 3 => some ⟨1, [[.arrow (.param 0) (.base 0)]]⟩
  | _ => none

/-- `Int` = 0, `Bool` = 1, then N and H as bases. -/
def kind : Nat → BaseKind
  | 0 => .prim
  | 1 => .prim
  | 2 => .data 0
  | 3 => .data 1
  | _ => .fresh

/-- The declared types that hold no function. -/
def plainHead (t : Nat) : Bool := t == 0 || t == 2

def plainBase (b : Nat) : Bool := b == 0 || b == 1 || b == 2

/-! ## The check -/

def listsLacks (D : Atoms) (r l : Nat) : Bool :=
  D.any fun
    | .lacks r' l' => r == r' && l == l'
    | _ => false

def listsApart (D : Atoms) (r s : Nat) : Bool :=
  r != s && D.any fun
    | .disjoint r' s' => (r == r' && s == s') || (s == r' && r == s')
    | _ => false

def pairwise (rel : Nat → Nat → Bool) : List Nat → Bool
  | [] => true
  | x :: xs => xs.all (rel x) && pairwise rel xs

mutual
  def defined (D : Atoms) : Ty → Bool
    | .base _ => true
    | .arrow t u => defined D t && defined D u
    | .tvar _ => true
    | .record fs tails => pairwise (· != ·) fs.labels &&
        tails.all (fun r => fs.labels.all (listsLacks D r)) &&
        pairwise (listsApart D) tails && definedF D fs
    | .app _ as => definedArgs D as

  def definedF (D : Atoms) : Fields → Bool
    | .nil => true
    | .cons _ t rest => defined D t && definedF D rest

  def definedArgs (D : Atoms) : Args → Bool
    | .nil => true
    | .cons t rest => defined D t && definedArgs D rest
end

def rowLacks (D : Atoms) (w : RowT) (l : Nat) : Bool :=
  w.1.labels.all (l != ·) && w.2.all (listsLacks D · l)

def rowsApart (D : Atoms) (w v : RowT) : Bool :=
  w.1.labels.all (rowLacks D v) && v.1.labels.all (rowLacks D w) &&
    w.2.all fun r => v.2.all (listsApart D r)

def sameNats : List Nat → List Nat → Bool
  | [], [] => true
  | x :: xs, y :: ys => x == y && sameNats xs ys
  | _, _ => false

mutual
  /-- Syntactic equality. -/
  def same : Ty → Ty → Bool
    | .base b, .base c => b == c
    | .arrow t u, .arrow t' u' => same t t' && same u u'
    | .tvar n, .tvar m => n == m
    | .record fs tails, .record gs others =>
      sameF fs gs && sameNats tails others
    | .app h as, .app k bs => h == k && sameArgs as bs
    | _, _ => false

  def sameF : Fields → Fields → Bool
    | .nil, .nil => true
    | .cons l t rest, .cons k u more => l == k && same t u && sameF rest more
    | _, _ => false

  def sameArgs : Args → Args → Bool
    | .nil, .nil => true
    | .cons t rest, .cons u more => same t u && sameArgs rest more
    | _, _ => false
end

mutual
  def avoids (kt kr : List Nat) : Ty → Bool
    | .base _ => true
    | .arrow t u => avoids kt kr t && avoids kt kr u
    | .tvar n => kt.all (n != ·)
    | .record fs tails => avoidsF kt kr fs &&
        tails.all fun r => kr.all (r != ·)
    | .app _ as => avoidsArgs kt kr as

  def avoidsF (kt kr : List Nat) : Fields → Bool
    | .nil => true
    | .cons _ t rest => avoids kt kr t && avoidsF kt kr rest

  def avoidsArgs (kt kr : List Nat) : Args → Bool
    | .nil => true
    | .cons t rest => avoids kt kr t && avoidsArgs kt kr rest
end

def generic (P : SigProblemA Nat Nat) (σ : SubstA Nat Nat) : Bool :=
  pairwise (· != ·) σ.tyKeys && pairwise (· != ·) σ.rowKeys &&
  σ.tyKeys.all (fun n => P.rigidTy.all (n != ·)) &&
  σ.rowKeys.all (fun r => P.rigidRow.all (r != ·)) &&
  σ.ty.all (fun p => avoids σ.tyKeys σ.rowKeys p.2) &&
  σ.row.all fun p => avoids σ.tyKeys σ.rowKeys (.record p.2.1 p.2.2)

mutual
  def judged : Ty → Bool
    | .base b => plainBase b
    | .arrow _ _ => false
    | .tvar _ => false
    | .record fs tails => judgedF fs && tails.isEmpty
    | .app t as => plainHead t && judgedArgs as

  def judgedF : Fields → Bool
    | .nil => true
    | .cons _ t rest => judged t && judgedF rest

  def judgedArgs : Args → Bool
    | .nil => true
    | .cons t rest => judged t && judgedArgs rest
end

/-! ## Answers: 0 accepted, 1 not generic, 2 undefined, 3 refused -/

/-- Definedness first, then the rest (Atoms.purs `equal`, `lacking`,
`apart`). -/
def twoStep (isDefined rest : Bool) : Nat :=
  if isDefined then (if rest then 0 else 3) else 2

def rowDefined (D : Atoms) (w : RowT) : Bool := defined D (.record w.1 w.2)

def atomAnswer (D : Atoms) (σ : SubstA Nat Nat) : AtomA Nat Nat → Nat
  | .eq t u =>
    twoStep (defined D (canonA order (substTA σ t)) &&
        defined D (canonA order (substTA σ u)))
      (same (canonA order (substTA σ t)) (canonA order (substTA σ u)))
  | .lacks r l =>
    twoStep (rowDefined D (rowOfA σ r)) (rowLacks D (rowOfA σ r) l)
  | .disjoint r s =>
    twoStep (rowDefined D (rowOfA σ r) && rowDefined D (rowOfA σ s))
      (rowsApart D (rowOfA σ r) (rowOfA σ s))
  | .ff => 3

/-- The judgement first, then definedness (Asked.purs). -/
def askAnswer (D : Atoms) (σ : SubstA Nat Nat) (t : Ty) : Nat :=
  if judged (canonA order (substTA σ t)) then
    (if defined D (canonA order (substTA σ t)) then 0 else 2) else 3

/-- The first answer that is not an acceptance. -/
def first : List Nat → Nat
  | [] => 0
  | 0 :: rest => first rest
  | n :: _ => n

def answer (P : SigProblemA Nat Nat) (σ : SubstA Nat Nat)
    (asks : List Ty) : Nat :=
  if generic P σ then
    first (P.B.map (atomAnswer P.D σ) ++ asks.map (askAnswer P.D σ))
  else 1

end Composition.App.Differential
