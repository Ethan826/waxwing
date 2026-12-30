# P-G0: what the substitution check guarantees (statements)

Status: statements PG1-PG6 approved by the author on 2026-12-29 (BACKLOG
PG001, Part A). The same day, after BACKLOG PG002 was fixed, the author
approved an amendment: PG5 and PG6 lose the condition that the type is
defined, because the check now asks. The author also approved proving all
six (Part C, cap 330k tokens with a review). All six are proved, as `pg1` to
`pg6` (section 9). The comparison with the compiled check (Part B) is in
docs/plans/2026-12-29-pg0-comparison.md: no disagreement on a fixed list of
cases.

Lean: research/composition-proofs/Composition/App/G0Statements.lean
(definitions and propositions) and G0Examples.lean (refutations and
examples). Probe of the compiled check: research/pg0/probe.mjs.

## 1. The question

The new checker searches for types that solve a declaration's recorded
problem. The search is not trusted. `checkSubstitution`
(Features.Check.Strategy.Substitution) judges its answer, and every Solved
verdict rests on that judgment. P-G0 (`genericSubstitutionSound`) is the
claim that the judgment is right. It has been argued and tested, and never
stated formally.

Words used below:

- A problem has rigid variables (the signature's own, which stand for any
  type) and flexible ones (which the checker may choose). `D` lists what
  may be assumed of the rigid rows. `B` lists the equations and row facts
  that must hold. `BQ` lists the types that must be printable or
  comparable.
- A candidate binds some flexible variables to types.
- A type is defined if no record in it repeats a label, given `D`.

## 2. Statements

All are derived and proved here (section 9).

| Id | Claim | Separated from its neighbor by |
| --- | --- | --- |
| PG1 | A type the check calls defined has a value whenever `D` holds. | Its converse is false: with `D` = `r` disjoint from itself, `{...r, ...r}` has a value and the check refuses it (argued). |
| PG2 | If the check accepts a candidate, then for every choice of the variables it left open that satisfies `D`, giving each bound variable its image's value satisfies every atom of `B`, and no rigid variable moves. A variable whose image has no value keeps the value chosen for it; the check has then seen no atom that uses it. | `PG3AnyKeys`, below. |
| PG3 | If the check accepts a candidate, the problem is valid: for every finite choice of the rigid variables satisfying `D`, at every injective extension of the base types, some finite choice of the flexible ones satisfies `B`. | `PG3AnyKeys`, `PG3Undefined`, `PG3Converse`, below. |
| PG4 | If each variable is bound once, no image mentions a bound variable and every image is defined, then whenever `D` holds the assignment of PG2 satisfies every binding equation. | `PG4Bare`, below; and `x := x -> x`, defined and not generic (reviewer, checked in Lean). |
| PG5 | If the check accepts a requirement, its type has a value and the ground rule holds of that value. With S6 (proved), all three readings of the requirement follow, if S6's own conditions on the table and the bases hold; PG6 does not supply those at an extension. | `PG5Bare`, below. |
| PG6 | The headline: PG3 and PG5 with one choice for both. If the check accepts the candidate and every requirement outside the open set, a single finite choice of the flexible variables satisfies `B` and every such requirement, at every injective extension of the base types. | PG3 and PG5 side by side, which give two choices that need not agree. Nothing is said of the open requirements. |

The plan before the proof, which held. PG2 needs PG1, S9 (reordering a
record changes nothing, proved) and a version of S3 (the substitution lemma,
proved from the binding equations) that starts from the substituted term's
value instead. PG3 follows from PG2 by giving open flexible variables a
finite default, and PG6 repeats that with PG5's argument at the extended
bases. That checking a proposed unifier by substituting and comparing is
sound for ordinary terms is textbook unification theory; what has to be
proved here is the part about partial records and `D`. No new literature
search was made for this draft.

## 3. The four questions this round had to settle

1. **Variables the candidate leaves open.** PG2 quantifies over them: any
   values that satisfy `D` will do.
2. **Whether a solution exists.** S5′ and S5′c assume an assignment that
   satisfies the candidate's binding equations. PG2 and PG3 do not. They
   build the assignment from the candidate. The assumption is not
   harmless: the check accepts a candidate with a malformed binding that
   no atom uses, and its equations cannot hold (`PG4Bare`, probe row 6).
3. **Record order.** `G0Accepts` compares canonical forms, as the compiler
   does, for any ordering that only permutes.
4. **Printable and comparable.** They get a statement of their own, PG5,
   because PG3's claim is about `B` alone. PG5 needed a condition that the
   compiled check did not enforce until PG002 was fixed (section 5).

## 4. False neighbors

Each is refuted by a named theorem in G0Examples.lean, `not_pg3AnyKeys` and
so on, which the axioms report lists.

| Variant | Counterexample |
| --- | --- |
| `PG3AnyKeys`: the candidate may bind rigid variables | `x = Int` with `x` rigid, `x := Int` |
| `PG3Undefined`: compare the two sides, do not ask that they are defined | `{a: Int, a: Int} = {a: Int, a: Int}` |
| `PG3Converse`: every valid problem has an accepted candidate | `{...r} = {}` where `D` makes `r` disjoint from itself, so empty. A refusal by G0 does not by itself show that a problem is invalid |
| `PG4Bare`: PG4 without defined images | `x := {a: Int, a: Int}`, used by no atom |
| `PG5Bare`: PG5 for a check that does not ask for definedness | printable `{a: Int, a: Int}` |

One accepted problem and one refused beside it show that the hypotheses of
PG2 and PG3 can be met: `{b: Int, ...r} = {b: Int, a: Int}` with
`r := {a: Int}`, and with `r := {b: Int}`.

## 5. Finding: a requirement can be accepted on a malformed type

Fixed on 2026-12-29 by the first way below (BACKLOG PG002): the check now
asks for definedness on every requirement outside the open set, which it
passes over and rule 1 blocks. `AskAccepted` in Lean was changed to match,
and PG5 and PG6 were amended. The rest of this section describes the
compiler as it was.

`requirementUnder` (Strategy/Asked.purs) asks whether a type is defined
only when the type contains an applied data type. For any other type it
accepts "printable" even if a label repeats. The compiled check does so on
hand-built problems (probe rows 2 and 4, hosted run 52599954186, where all
eight rows gave the answer written down beforehand). Row 3 puts the same
record inside an applied type and is refused; row 5 adds an equation that
mentions the type and is refused.

Generation does emit requirements with no equation that mentions their
type. For `fn f(): Int = { let g = fn(y) => show(y); 0 }` the problem's
only equation is `Int = Int`, and its requirement is that `y`'s type is
printable. The check accepts `y := {a: Int, a: Int}` there (found in
review, probe rows 9 and 10). So for such a program only the search stands
between the user and a wrong Solved, and the search is not trusted. No
program is known for which the search proposes a malformed type. The
limited condition was chosen in November so that no earlier refusal
changed (dossier §18.198).

Two ways to close it, for a later decision:

- Ask for definedness on every requirement. It is a small change to a
  trusted module, and PG5's condition then disappears. Its effect on the
  corpus would be measured first.
- Keep the code and show that the search never proposes a malformed type.
  That is a claim about untrusted code, so the first way is better.

## 6. What the model leaves out

| Restriction | Consequence |
| --- | --- |
| Type variables and row variables are numbered separately, so neither can be used as the other | The compiled check accepts an equation that reads a row variable as a type, and one that uses a type variable as a record's tail (probe rows 8 and 11). PG1-PG6 say nothing of such a problem: here the code accepts what the model refuses. The site table gives each variable one sort; that generation and read-back respect it is not checked here. |
| A key need only be non-rigid; the compiler also requires it in the site table | The model accepts more candidates, so soundness of the model covers the compiler's |
| `under` is applied to a bound row once; the compiler applies it twice for `lacks` and `disjoint` | The same for a generic candidate, since no image mentions a key (argued) |
| Heads of applied types are plain numbers | Handler types fit only as heads that the table does not declare; their effect rows are erased before this check and are the effect validator's concern |
| `RigidD`: `D` holds only `lacks` and `disjoint` on rigid rows | An assumption about generation (Generate/Signature.purs). PG2 does not use it |
| The declared types and the holder set are a `Table` and `Holder` | S6's assumptions, unchanged; see Statements.lean |
| The bound row is not put in canonical form for `lacks` and `disjoint` | None: those tests ignore order (argued) |
| The check judges the settled candidate, and also names the outside kinds it exposes | The model starts from the settled candidate and leaves the kinds out; rule 1 uses them to block Solved |
| A requirement is accepted only if no variable remains in its type under the candidate | PG5 and PG6 cover closed types only. They say nothing of a type that must be printable for every choice of the signature's own variables; the compiled check refuses those |
| Requirements in the open set (§3.2(a)) are left out of `AskAccepted` | The compiled check passes over them, and rule 1 blocks Solved |

## 7. What the proofs do not show

- That the PureScript code is the model. Part B compares the two on
  a fixed list of cases and finds no disagreement
  (docs/plans/2026-12-29-pg0-comparison.md); that is evidence, not a proof.
- That the recorded problem says what the program means, or that the
  witness, defaults and lowering agree with the candidate
  (`certifySound`, `certifyPackageSound`, both still pending).
- Anything about effects.
- That `D` holds only facts about rigid rows, or that generation and
  read-back use each variable at its own sort. Neither was traced here.

A Solved verdict is still labeled pending until those links exist.

## 8. Review

A fresh Claude reviewer, of 2dcdb11d: no counterexample to PG1-PG5 as
written in Lean, and four places where this document claimed more than the
Lean said (PG2, PG3, PG4, and what a refusal shows). It also found the
program in section 5, the second half of the sort gap in section 6, and
that no statement covered `B` and the requirements together, which is now
PG6. The author's session reproduced the Lean and compiled findings. All
are fixed above.

A second fresh Claude reviewer, of 5a100d73, after the proofs: no false or
vacuous statement, and no requirement outside the open set that the
compiled check accepts and the model refuses, apart from the sort gap in
section 6. Nine findings, all about wording and examples, fixed here and
in G0Inhabited.lean. The fixes were not reviewed again.

## 9. The proofs (2026-12-29)

`pg1` is in Composition/App/Proofs/G0Eval.lean, `pg2` to `pg6` in G0.lean
beside it, and the finiteness lemmas in G0Fin.lean. They hold for any
labels with decidable equality and any bases. Each depends on `propext`,
`Classical.choice` and `Quot.sound` only; evaluation is defined
classically, so every theorem about it is classical.

Hypotheses the proofs do not use, so the claims are a little stronger than
stated:

- PG3 and PG6 do not use that the map of the bases is injective. PG6 is
  empty where the map merges bases of different kinds.
- PG3 and PG6 use only that keys are not rigid. PG2 needs that for the
  rigid variables to stay put, and nothing of the kind for `B`. That each
  key is bound once and that no image mentions a key matter to PG4 alone. The
  compiled check applies a binding twice in `lacks` and `disjoint` atoms,
  where the model applies it once, so there the second condition still
  matters (section 6).
- Asking that both sides of an equation are defined is redundant: the
  canonical forms are equal, so either would do.

G0Inhabited.lean meets every hypothesis of PG6 at once in a case that uses
each of them, and shows that its conditions on the extended table and base
kinds can be met at every injective extension.
