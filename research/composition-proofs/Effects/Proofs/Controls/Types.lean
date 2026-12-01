/-
Controls for Definition 4.1 and D3 (dossier §5, "K1, K2, D1-D4"), added
in the completed-dossier review (revision 4): the D3 mutant "(d) ignores
marks on C", and statements §12.2's attempts A and B and spec §12's C13
as cases, each read at its `Equal` obligations on the completed,
settled types (test/r0-a2-equal.test.mjs). Closed by kernel `decide`.
A written `Log` is read as `Log^M`, `nofail Log` as `Log^N`.
-/
import Effects.Proofs.Types
import Effects.Examples

namespace Effects.Controls

open Effects Effects.Examples

/-- The D3 mutant: Definition 4.1 with (d) ignoring marks on C (C
compared by key only, R_key, in place of bareEq). -/
def mutB (h h' : Ty) : Bool :=
  match h, h' with
  | .handler e as mk inf cl, .handler e' as' mk' inf' cl' =>
      decide (e = e') && decide (Pairwise2 TyEq as as') && sameTerm mk mk' &&
      match cl, cl' with
      | none, none => decide (RowEqW .full inf inf')
      | _, _ => decide (RowEqW .noMarks inf inf') &&
          decide (RowEqual keyW R_key (clauseRow inf cl) (clauseRow inf' cl'))
  | _, _ => false

/-- An unowned handler type whose R is ⟨Log^k⟩. -/
def unowned (k : Term) : Ty := .handler logE [] .n (row [lab0 logE k]) none

/-- An owned handler type, R = ⟨Log^N⟩ and C = ⟨Log^k⟩. -/
def owned (k : Term) : Ty :=
  .handler logE [] .n (row [lab0 logE .n]) (some (row [lab0 logE k]))

/-- §5, the D3 mutant breaks transitivity: H1 = `Log^N` unowned, H2
owned, H3 = `Log^M` unowned. The mutant relates H1 to H2 and H2 to H3
but not H1 to H3. Definition 4.1 (TyEq, by K3) never relates both
pairs, whichever mark H2's C carries. -/
theorem D3_mutant :
    mutB (unowned .n) (owned .n) = true ∧
    mutB (owned .n) (unowned .m) = true ∧
    mutB (unowned .n) (unowned .m) = false ∧
    ∀ k ∈ [Term.n, .m],
      ¬ (TyEq (unowned .n) (owned k) ∧ TyEq (owned k) (unowned .m)) := by
  decide

/-- `Handler(nofail Ask with R)`, owning C if `cl` is given. -/
def askH (r : ERow) (cl : Option ERow) : Ty := .handler askE [] .n r cl

/-- ⟨Log^k | ϱ0⟩. -/
def logTail (k : Term) : ERow := ⟨[lab0 logE k], .rigid 0⟩

/-- §5, attempt A (statements §12.2): f's `Handler(nofail Ask with Log)`
against g's `Handler(nofail Ask with nofail Log)`. Neither owns a C, so
R is compared with marks (Definition 4.1 (c)) and the pair is refused;
with g's `Log` unmarked it is accepted. Ignoring R's marks, the
mutant of the decision packet's E11, would accept. -/
theorem attempt_A :
    ¬ TyEq (askH (logTail .m) none) (askH (logTail .n) none) ∧
    TyEq (askH (logTail .m) none) (askH (logTail .m) none) ∧
    RowEqW .noMarks (logTail .m) (logTail .n) := by decide

/-- ⟨ϱ0⟩, g's rigid R tail and the forced copy of it. -/
def alias0 : ERow := ⟨[], .rigid 0⟩

/-- §5, attempt B (statements §12.2): obligations 4 (mk()'s ResultC, R
= ⟨ϱ⟩, against x) and 5 (g's type, no C, against x). Unforced, the
ResultC's C settles to ⟨⟩, and for each choice of x's C (⟨⟩, ⟨ϱ⟩, none)
one obligation refuses. With the forced copy ⟨ϱ⟩, both hold for x
owning ⟨ϱ⟩ or no C. -/
theorem attempt_B :
    (∀ cl ∈ [some (row []), some alias0, none],
      ¬ (TyEq (askH alias0 (some (row []))) (askH alias0 cl) ∧
        TyEq (askH alias0 none) (askH alias0 cl))) ∧
    (∀ cl ∈ [some alias0, none],
      TyEq (askH alias0 (some alias0)) (askH alias0 cl) ∧
        TyEq (askH alias0 none) (askH alias0 cl)) := by decide

/-- ⟨Log^k⟩. -/
def logged (k : Term) : ERow := row [lab0 logE k]

/-- §5, C13 (spec §12, N2): the then-branch's ResultC, owning C =
⟨Log^M⟩, against x through one `Equal`. Accepted when x owns ⟨Log^M⟩;
refused when x owns ⟨⟩ (C's `Log` count); accepted when x owns no C
(its R stands in, rule J); refused when that R is ⟨Log^N⟩ (C's marks
are compared). -/
theorem C13 :
    let res := askH (logged .m) (some (logged .m))
    TyEq res (askH (logged .m) (some (logged .m))) ∧
    ¬ TyEq res (askH (logged .m) (some (row []))) ∧
    TyEq res (askH (logged .m) none) ∧
    ¬ TyEq res (askH (logged .n) none) := by decide

end Effects.Controls
