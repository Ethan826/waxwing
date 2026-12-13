/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

E1's type equality (Features/Check/Strategy/Effects/Equal.purs
`samePTy`, with Handler.purs `rowEqual` and `handlerEqual`), the
readings as pair relations (dossier §2), and Definition 4.1 as stated
(D-g) and as FX008's design gives it (U7).

Encoding of `samePTy`: the code passes the type comparator into
`rowEqual` as a closure (Handler.purs `Compare`). Lean's structural
recursion cannot see that a label found by grouping is a subterm, so
`labsC` pairs each left label with its comparison closure, built by
structural recursion on that label, and the row check is the generic
`RowEqualH` over those pairs. The comparison is on the left type only;
the right side is arbitrary. `pairEqual` is the code's key-free pair
relation; `R_full` and its relatives add the key conjunct (D-j).
-/
import Effects.Model.RowRelations
import Effects.Model.Types

namespace Effects

/-- Which parts of a label pair a row equality reads besides key and
count (Handler.purs:46-49). -/
structure Reading where
  arguments : Bool
  marks : Bool
  deriving DecidableEq, Repr

/-- Arguments and marks (Handler.purs:51-52). -/
def withMarks : Reading := ⟨true, true⟩
/-- R under Definition 4.1(d): arguments, no top-level mark
(Handler.purs:56-57). -/
def marksIgnored : Reading := ⟨true, false⟩
/-- A C row: marks only (Handler.purs:60-61). -/
def bare : Reading := ⟨false, true⟩

mutual
/-- Equal.purs `sameAt` (lines 49-66) as a Boolean on the left type:
bases and variables by equality; arrows by parameter, row (with marks)
and result; data by owner and shape, then arguments and rows (with
marks); handler types by `handlerEqual` (Handler.purs:73-100): effect
and argument count, mark, arguments, then (c) R with marks when neither
side owns a C, else (d) R with marks ignored and the clause rows bare,
a side without a C using R (rule J); records by `recordEqual`
(Equal.purs:68-75): both sides' fields sorted by label, equal label
lists, equal sorted tails, then the field types pairwise (each left
field carries its comparison closure, so that the recursion stays
structural; records §1.2). -/
def tyEqB (x y : Ty) : Bool :=
  match x, y with
  | .base b, .base b' => b == b'
  | .var v, .var v' => v == v'
  | .arrow p e r, .arrow p' e' r' =>
      tyEqB p p' && rowEqB withMarks e e' && tyEqB r r'
  | .data t as rs, .data t' as' rs' =>
      t == t' && as.length == as'.length && rs.length == rs'.length &&
        tysEqB as as' && rowsEqB rs rs'
  | .handler e as mk inf cl, .handler e' as' mk' inf' cl' =>
      e == e' && as.length == as'.length && sameTerm mk mk' &&
        tysEqB as as' &&
        match cl, cl' with
        | none, none => rowEqB withMarks inf inf'
        | some c, _ =>
            rowEqB marksIgnored inf inf' && rowEqB bare c (cl'.getD inf')
        | none, some c' =>
            rowEqB marksIgnored inf inf' && rowEqB bare inf c'
  | .record fs ts, .record fs' ts' =>
      let ls := sortFields (fieldsC fs)
      let rs := sortFields fs'
      ls.map (·.1) == rs.map (·.1) && isort tvarLe ts == isort tvarLe ts' &&
        (List.zipWith (fun a b => a.2 b.2) ls rs).all id
  | _, _ => false
termination_by structural x
/-- Each field with its comparison closure, in the order written. -/
def fieldsC (fs : List (Nat × Ty)) : List (Nat × (Ty → Bool)) :=
  match fs with
  | [] => []
  | f :: rest => fieldC f :: fieldsC rest
termination_by structural fs
/-- One field: its label and `tyEqB` of its type. -/
def fieldC (f : Nat × Ty) : Nat × (Ty → Bool) :=
  match f with
  | (l, t) => (l, tyEqB t)
termination_by structural f
/-- Pairwise `tyEqB`, truncating like `zipWith` (lengths are checked by
every caller first). -/
def tysEqB (xs ys : List Ty) : Bool :=
  match xs, ys with
  | p :: ps, q :: qs => tyEqB p q && tysEqB ps qs
  | _, _ => true
termination_by structural xs
/-- Pairwise row equality with marks (Equal.purs:62). -/
def rowsEqB (xs ys : List ERow) : Bool :=
  match xs, ys with
  | x :: rest, y :: rest' => rowEqB withMarks x y && rowsEqB rest rest'
  | _, _ => true
termination_by structural xs
/-- Handler.purs `rowEqual` (lines 102-111) under a reading: the generic
`RowEqualH` with each left label carrying its comparison closure. -/
def rowEqB (rd : Reading) (x y : ERow) : Bool :=
  match x with
  | ⟨ls, t⟩ =>
      decide (RowEqualH (fun c : Lab × (Lab → Bool) => keyW c.1) keyW
        (fun c b => c.2 b = true) ⟨labsC rd ls, t⟩ y)
termination_by structural x
/-- Each label with its comparison closure. -/
def labsC (rd : Reading) (ls : List Lab) : List (Lab × (Lab → Bool)) :=
  match ls with
  | [] => []
  | a :: rest => (a, labC rd a) :: labsC rd rest
termination_by structural ls
/-- Handler.purs `pairEqual` (lines 123-140) against a right label:
argument count and arguments if read, mark by `sameTerm` if read; no
key (grouping supplies it). -/
def labC (rd : Reading) (a : Lab) : Lab → Bool :=
  match a with
  | ⟨_, as, mk⟩ => fun b =>
      (!rd.arguments || (as.length == b.args.length && tysEqB as b.args)) &&
        (!rd.marks || sameTerm mk b.mark)
termination_by structural a
end

/-- E1 on settled types, Equal.purs `samePTy` (lines 46-47). -/
def TyEq (p q : Ty) : Prop := tyEqB p q = true

instance (p q : Ty) : Decidable (TyEq p q) :=
  inferInstanceAs (Decidable (tyEqB p q = true))

/-- Equal argument counts and TyEq rank by rank (dossier §2 `ArgsEq`;
Handler.purs:137-140, Consume.purs:136-140). -/
def ArgsEq (a b : Lab) : Prop := Pairwise2 TyEq a.args b.args

/-- withMarks as a pair relation, key conjunct explicit (D-j). -/
def R_full (a b : Lab) : Prop :=
  keyW a = keyW b ∧ ArgsEq a b ∧ SameTerm a.mark b.mark
/-- marksIgnored; also Consume's argument readings (Consume.purs:128-131). -/
def R_noMarks (a b : Lab) : Prop := keyW a = keyW b ∧ ArgsEq a b
/-- bare. -/
def R_bareEq (a b : Lab) : Prop := keyW a = keyW b ∧ SameTerm a.mark b.mark
/-- Consume readings with arguments false. -/
def R_key (a b : Lab) : Prop := keyW a = keyW b

/-- The code's key-free pair relation, Handler.purs `pairEqual` (lines
123-132), as a proposition. -/
def pairEqual (rd : Reading) (a b : Lab) : Prop :=
  (rd.arguments = true → ArgsEq a b) ∧
    (rd.marks = true → SameTerm a.mark b.mark)

/-- The three Equal-side readings by name. -/
inductive EqReading where
  | full
  | noMarks
  | bareEq
  deriving DecidableEq, Repr

/-- A named reading's pair relation (with the key conjunct). -/
def R_eq : EqReading → Lab → Lab → Prop
  | .full => R_full
  | .noMarks => R_noMarks
  | .bareEq => R_bareEq

/-- A named reading's code reading (Handler.purs:51-61). -/
def codeReading : EqReading → Reading
  | .full => withMarks
  | .noMarks => marksIgnored
  | .bareEq => bare

/-- Row equality under a named reading (dossier §2 `RowEqW`). -/
def RowEqW (rd : EqReading) (x y : ERow) : Prop := RowEqual keyW (R_eq rd) x y

/-- The mark edge: ρ's partner `b` below s's label `a`
(Consume.purs:132-134, `holds found.mark label.mark`). -/
def edgeW (a b : Lab) : Prop := holds b.mark a.mark = true
/-- No edge (a reading that does not read marks). -/
def EdgeTop (_ _ : Lab) : Prop := True

/-- Rule J: the owned C, else R (Handler.purs:100, Sites.purs:89). -/
def clauseRow (inf : ERow) (cl : Option ERow) : ERow := cl.getD inf

instance (a b : Lab) : Decidable (ArgsEq a b) :=
  inferInstanceAs (Decidable (Pairwise2 TyEq a.args b.args))
instance (a b : Lab) : Decidable (R_full a b) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))
instance (a b : Lab) : Decidable (R_noMarks a b) :=
  inferInstanceAs (Decidable (_ ∧ _))
instance (a b : Lab) : Decidable (R_bareEq a b) :=
  inferInstanceAs (Decidable (_ ∧ _))
instance (a b : Lab) : Decidable (R_key a b) :=
  inferInstanceAs (Decidable (keyW a = keyW b))
instance (rd : Reading) (a b : Lab) : Decidable (pairEqual rd a b) :=
  inferInstanceAs (Decidable (_ ∧ _))
instance (rd : EqReading) (a b : Lab) : Decidable (R_eq rd a b) :=
  match rd with
  | .full => inferInstanceAs (Decidable (R_full a b))
  | .noMarks => inferInstanceAs (Decidable (R_noMarks a b))
  | .bareEq => inferInstanceAs (Decidable (R_bareEq a b))
instance (rd : EqReading) (x y : ERow) : Decidable (RowEqW rd x y) :=
  inferInstanceAs (Decidable (RowEqual keyW (R_eq rd) x y))
instance (a b : Lab) : Decidable (edgeW a b) :=
  inferInstanceAs (Decidable (holds b.mark a.mark = true))
instance (a b : Lab) : Decidable (EdgeTop a b) :=
  inferInstanceAs (Decidable True)

end Effects
