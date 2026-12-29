# P-G0: what the substitution check guarantees (statements)

Status: draft for the author's approval (BACKLOG PG001, Part A, approved
2026-12-29 with a cap of 200k tokens). Statements only. Nothing here is
proved except the refutations in section 4. Approval would authorize
investigating and proving PG1-PG5, nothing more.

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

All are derived (to be proved here) and not started.

| Id | Claim | Separated from its neighbor by |
| --- | --- | --- |
| PG1 | A type the check calls defined has a value whenever `D` holds. | Its converse is false: with `D` = `r` disjoint from itself, `{...r, ...r}` has a value and the check refuses it (argued). |
| PG2 | If the check accepts a candidate, then for every choice of the variables it left open that satisfies `D`, giving each bound variable its image's value satisfies every atom of `B`, and no rigid variable moves. | `PG3AnyKeys`, below. |
| PG3 | The headline. If the check accepts a candidate, the problem is valid: for every choice of the rigid variables satisfying `D`, at every injective extension of the base types, some finite choice of the flexible ones satisfies `B`. | `PG3AnyKeys`, `PG3Undefined`, `PG3Converse`, below. |
| PG4 | If every image is defined, the assignment of PG2 satisfies every binding equation. | `PG4Bare`, below. |
| PG5 | If the check accepts a requirement on a type that is defined under the candidate, the type has a value and the ground rule holds of that value. With S6 (proved), all three readings of the requirement follow. | `PG5Bare`, below. |

Proof plan, not a promise. PG2 needs PG1, S9 (reordering a record changes
nothing, proved) and a version of S3 (the substitution lemma, proved from
the binding equations) that starts from the substituted term's value
instead. PG3 follows from PG2 by giving open flexible variables a finite
default. That checking a proposed unifier by substituting and comparing is
sound for ordinary terms is textbook unification theory; what has to be
proved here is the part about partial records and `D`. No new literature
search was made for this draft.

## 3. The four questions this round had to settle

1. **Variables the candidate leaves open.** PG2 quantifies over them: any
   values will do.
2. **Whether a solution exists.** S5′ and S5′c assume an assignment that
   satisfies the candidate's binding equations. PG2 and PG3 do not. They
   build the assignment from the candidate. The assumption is not
   harmless: the check accepts a candidate with a malformed binding that
   no atom uses, and its equations cannot hold (`PG4Bare`, probe row 6).
3. **Record order.** `G0Accepts` compares canonical forms, as the compiler
   does, for any ordering that only permutes.
4. **Printable and comparable.** They get a statement of their own, PG5,
   because PG3's claim is about `B` alone and PG5 needs a condition that
   the compiled check does not enforce (section 5).

## 4. False neighbors

Each is refuted in G0Examples.lean, checked by Lean on every build of that
file. They are unnamed `example`s, so the axioms report does not list
them; a proof round would name them, which moves its pins.

| Variant | Counterexample |
| --- | --- |
| `PG3AnyKeys`: the candidate may bind rigid variables | `x = Int` with `x` rigid, `x := Int` |
| `PG3Undefined`: compare the two sides, do not ask that they are defined | `{a: Int, a: Int} = {a: Int, a: Int}` |
| `PG3Converse`: every valid problem has an accepted candidate | `{...r} = {}` where `D` makes `r` disjoint from itself, so empty. A refusal by G0 therefore never shows that a problem is invalid |
| `PG4Bare`: PG4 without defined images | `x := {a: Int, a: Int}`, used by no atom |
| `PG5Bare`: PG5 without the definedness condition | printable `{a: Int, a: Int}` |

One accepted problem and one refused beside it show that the hypotheses of
PG2 and PG3 can be met: `{b: Int, ...r} = {b: Int, a: Int}` with
`r := {a: Int}`, and with `r := {b: Int}`.

## 5. Finding: a requirement can be accepted on a malformed type

`requirementUnder` (Strategy/Asked.purs) asks whether a type is defined
only when the type contains an applied data type. For any other type it
accepts "printable" even if a label repeats. The compiled check does so on
hand-built problems (probe rows 2 and 4, hosted run 52599954186, where all
eight rows gave the answer written down beforehand). Row 3 puts the same
record inside an applied type and is refused; row 5 adds an equation that
mentions the type and is refused.

Whether generation can emit such a requirement without also emitting an
equation that mentions the type, which the check would refuse, is not
known. No program is known to reach it. The limited condition was chosen in
November so that no earlier refusal changed (dossier §18.198).

Two ways to close it, for a later decision:

- Ask for definedness on every requirement. It is a small change to a
  trusted module, and PG5's condition then disappears. Its effect on the
  corpus would be measured first.
- Keep the code and show that generation always emits such an equation.

## 6. What the model leaves out

| Restriction | Consequence |
| --- | --- |
| Type variables and row variables are numbered separately, so a row variable cannot appear as a type | The compiled check accepts an equation that reads a row variable as a type (probe row 8). PG1-PG5 say nothing of such a problem. The site table gives each variable one sort; that generation and read-back respect it is not checked here. |
| A key need only be non-rigid; the compiler also requires it in the site table | The model accepts more candidates, so soundness of the model covers the compiler's |
| `under` is applied to a bound row once; the compiler applies it twice for `lacks` and `disjoint` | The same for a generic candidate, since no image mentions a key (argued) |
| Heads of applied types are plain numbers | Handler types fit only as opaque heads; their effect rows are erased before this check and are the effect validator's concern |
| `RigidD`: `D` holds only `lacks` and `disjoint` on rigid rows | An assumption about generation (Generate/Signature.purs). PG2 does not use it |
| The declared types and the holder set are a `Table` and `Holder` | S6's assumptions, unchanged; see Statements.lean |
| Requirements in the open set (§3.2(a)) are left out of `AskAccepted` | The compiled check passes over them, and rule 1 blocks Solved |

## 7. What proving these would not show

- That the PureScript code is the model. That link would be a comparison
  of the two on the same inputs (Part B, not approved).
- That the recorded problem says what the program means, or that the
  witness, defaults and lowering agree with the candidate
  (`certifySound`, `certifyPackageSound`, both still pending).
- Anything about effects.

A Solved verdict would still be labeled pending until those links exist.
