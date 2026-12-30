# P-G0 Part B: the compiled check against the Lean model (design)

Status: approved by the author on 2026-12-29 (BACKLOG PG001, Part B, cap
260k tokens with a review). Written and committed before any comparison was
run. A change after that is labeled an amendment, with its reason.

## 1. The question

`pg1` to `pg6` are proved of a Lean model of `checkSubstitution`
(docs/plans/2026-12-29-pg0-statements.md). Does the compiled PureScript give
the model's answer? This is a test on a fixed list of cases. It is not a
proof about the code, and it says nothing of a case outside the list.

## 2. Method

As in the effects differential (research/effects-differential): node runs
the compiled check on each case and writes the case and its answer as Lean
data. One generated theorem per unit states that the model gives the same
answer on every case, proved by kernel `decide`.

- The compiled side is `substitutionOnly`. It judges the candidate with holes
  replaced by defaults, so no case has a hole.
- The model side is a Boolean version of `GenericA`, `AtomAccepted` and
  `AskAccepted`, with a proof that it is true exactly when they hold. The
  order for canonical forms is an executable sort with a proof that it
  permutes. The theorems of section 1 then apply to every accepted case.
- An answer is one of: accepted; not generic; undefined; refused otherwise.
  The model's four are read from the same definitions: not `GenericA`; the
  definedness part fails; the rest fails. The compiled refusals map as
  NotGeneric, Undefined, and all others. If the compiled judgment refuses a
  requirement before asking for definedness, "refused otherwise" comes
  first; the model's reading follows that order.
- Most cases have one atom, so that a disagreement names its atom. Whole
  problems are a family of their own.

## 3. Vocabulary

- Labels `a`, `b`. Bases `Int` and `Bool`, and declared types of no
  parameters: `N` (holds no function) and `H` (holds one).
- Rigid type `p`; flexible types `x`, `y`. Rigid rows `r`, `s`; flexible rows
  `u`, `v`. No variable is used at the other sort: section 6.
- Heads: `L` (one parameter, declared, holds no function), `F` (one
  parameter, holds one), `Z` (not declared).
- `D` sets: the sixteen subsets of { `r` lacks `a`; `r` lacks `b`; `s` lacks
  `a`; `r` disjoint from `s` }, and three more: `s` disjoint from `r`; `r`
  disjoint from `r`; and all of `r`, `s` lacking `a`, `b` with `r` disjoint
  from `s`.
- Rows W: field lists {}, {a}, {b}, {a, b}, {b, a}, {a, a}, each field `Int`,
  with each tail list of: none, [r], [s], [u], [v], [r, s], [s, r], [r, r],
  [u, v], [u, u], [r, u].
- Types T: `Int`, `Bool`, `N`, `H`, `p`, `x`, `y`; the records of W; `{a: x}`,
  `{a: p}`, `{a: {b: Int, ...u}}`; `L`, `F` and `Z` at `Int`, `x` and the
  record `{a: Int, ...u}`; `L(L(x))`; `Int -> x`, `x -> Int`,
  `{a: Int, ...u} -> Int`, and `Int -> Bool -> x`.
- Candidates S: none; `x` to each of `Int`, `p`, `{a: Int, a: Int}`,
  `{a: Int, ...r}`, `L(Int)`, `L({a: Int, ...r})`, `Int -> Int`, `H`; `u` to
  each of {}, {a}, {b}, {a, a}, {b, a}, {...r}, {a, ...r}, {b, ...s},
  {...r, ...s}, {...r, ...r}, {...v}; `u` and `v` to the pairs ({a}, {b}),
  ({a}, {a}), ({...r}, {...s}), ({a, ...r}, {b, ...s}); and `x` to `Int` with
  `u` to {a, ...r}.
- Candidates that are not generic: `p` to `Int`; `r` to {}; `x` to `x`; `x` to
  `L(x)`; `x` to `y` with `y` to `Int`; `u` to {...u}; `u` to {a, ...v} with
  `v` to {}; `x` to `{...u}` with `u` to {}.

## 4. Families

| Family | Cases |
| --- | --- |
| reflexive | `t = t` for every `t` in T, every `D`, and every candidate of S that binds a variable of `t`, and the empty one. It tests definedness |
| equal | `t = t'` for ordered pairs from a core of 24 types of T, with 3 `D` sets and every candidate of S that binds a variable of either |
| lacks | each row variable, each label, every `D`, every row candidate of S |
| disjoint | each ordered pair of row variables, every `D`, every row candidate |
| printable, comparable | every `t` in T, 4 `D` sets, every candidate of S that binds a variable of `t`, and the empty one |
| generic | an atom that holds, `Int = Int`, under every candidate |
| whole | 4,000 problems of 1 to 4 atoms and 0 to 2 requirements from the lists above, by a seeded generator |

An open requirement (§3.2(a)) is passed over by the compiled check and is
outside the model. The export asks the compiled `openAtom` and lists such
cases apart, with their number; it does not count them as agreements.

If the list proves too large for the Lean gate's time, it is cut by an
amendment that names the family and the rule, never by dropping cases that
disagree.

## 5. What has to be true of the list

- In each family other than generic, each answer that the family can give has
  at least 10% of the cases, or the shortfall is stated with its reason. An
  earlier differential had one answer in 91% of its cases (finding F1,
  docs/plans/2026-12-11-open-audit.md).
- Each planted fault below, put into a copy of the compiled check, changes at
  least one answer. A fault that changes none is a hole in the list and is
  reported.

Faults: (1) a repeated label allowed; (2) a tail not asked to lack a label;
(3) two tails not asked to be apart; (4) `r` counted as apart from itself;
(5) `disjoint` read in one order only; (6) definedness not asked inside
applied types; (7) nor inside field types; (8) nor in arrows; (9) only the
left side of an equation asked; (10) fields left unsorted; (11) tails left
unsorted; (12) a row's own labels ignored by `lacks`; (13) tails ignored by
`lacks`; (14) tails ignored by `disjoint`; (15) labels of the second row
ignored by `disjoint`; (16) a rigid key allowed; (17) an image that mentions
a key allowed; (18) definedness not asked of requirements; (19) a holder read
as printable; (20) an undeclared head read as printable; (21) a remaining
rigid variable read as printable. Fault 9 is expected to change nothing,
since equal canonical forms are defined together; it is kept as a control on
that claim. On the Lean side, one answer flipped in the data must fail the
build.

## 6. Kept out and listed apart

- A variable used at the other sort. The compiled check accepts some such
  problems and the model has no way to write them
  (docs/plans/2026-12-29-pg0-statements.md §6; probe rows 8 and 11).
- Handler types. The model has them only as undeclared heads.
- A key that the site table does not list, which the compiled check refuses
  and the model allows, and a row variable bound to something other than a
  record, which the compiled check refuses and the model cannot write. Both
  are on the safe side.
- Effects, the holes' defaults, the witness, and the search.

## 7. If they disagree

The work stops and the case goes to the author. Either the model does not
describe the compiler, or the compiler has a fault. The grammar is not
changed to make a disagreement go away.

## 8. Amendments (2026-12-29)

Readings chosen where the text above left room, and one correction. The agent
that built the comparison reports that it set A6's weights after counting
compiled answers and before any comparison with the Lean model.

- A1. The 24 core types of `equal` are listed in research/pg0/grammar.mjs,
  chosen so that two different ones can meet under some candidate.
- A2. `equal` uses three `D` sets: none, the four atoms, and the last of §3.
  `printable` and `comparable` add "`r` lacks `a`".
- A3. As its row says, `equal` leaves out the empty candidate, so a pair with
  no flexible variable has no case there. Such pairs occur in `whole`.
- A4. A row candidate is one that binds a row variable.
- A5. `generic` uses the empty `D` only.
- A6. `whole` is weighted: three problems in four assume all of the last `D`
  set, most equations are reflexive, and most requirements are on plain
  types. With even weights 5.3% were accepted. The generator reads no answer.
- A7. A whole problem with any open requirement is set apart whole.
- A8. Fault 9 was expected to change nothing. That was wrong for the kind of
  refusal: where the sides differ and only the right one is undefined, the
  answer moves from undefined to refused. It changes no acceptance, which is
  what §5's reason supports.
- A9, after the review. The review found faults in the check that no case saw,
  two of which wrongly accept. A ninth family, `added`, has 36 cases for them,
  at new positions, so no earlier case changed: a variable bound to a type
  whose fields or tails are out of order, alone and inside a field, an applied
  type and an arrow, compared with the ordered form; the same pairs with no
  candidate; `Int -> {a: Int, a: Int} -> Int`; three rigid tails `r`, `s`, `w`
  of which only neighbors are apart; and `L` given two arguments, the second
  undefined. No head has two parameters, and neither side checks the number.
  Seven faults join §5: (22) a variable's image left out of canonical form;
  canonical form not taken (23) inside field types, (24) inside applied types,
  (25) in arrows; (26) only an arrow's first parameter asked to be defined;
  (27) only neighboring tails asked to be apart; (28) only the first argument
  asked to be defined.

## 9. Results (2026-12-29)

**No disagreement.** The model gives the compiled answer on all 46,406 cases
compared. 893 more have an open requirement and are set apart.

| Family | Cases | Accepted | Not generic | Undefined | Refused | Open |
| --- | --- | --- | --- | --- | --- | --- |
| reflexive | 12,521 | 2,950 | 0 | 9,571 | 0 | 0 |
| equal | 18,141 | 502 | 0 | 10,681 | 6,958 | 0 |
| lacks | 2,432 | 667 | 0 | 226 | 1,539 | 0 |
| disjoint | 4,864 | 791 | 0 | 771 | 3,302 | 0 |
| printable | 2,636 | 204 | 0 | 388 | 1,928 | 116 |
| comparable | 2,636 | 204 | 0 | 388 | 1,392 | 652 |
| generic | 33 | 25 | 8 | 0 | 0 | 0 |
| whole | 4,000 | 499 | 921 | 1,721 | 734 | 125 |
| added | 36 | 20 | 0 | 7 | 9 | 0 |

Short of §5's 10%: accepted in `equal` (2.8%), because two different types
seldom become equal under one candidate; undefined in `lacks` (9.3%), which
§4 fixes; accepted in `printable` (7.7% of all its cases), because most types
of T keep a variable or hold a function.

Every fault changes an answer (research/pg0/mutants.mjs, run by hand):

| Fault | Changed | Fault | Changed | Fault | Changed | Fault | Changed |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 7,397 | 8 | 656 | 15 | 236 | 22 | 9 |
| 2 | 5,327 | 9 | 4,312 | 16 | 236 | 23 | 2 |
| 3 | 3,574 | 10 | 59 | 17 | 693 | 24 | 2 |
| 4 | 3,283 | 11 | 10 | 18 | 782 | 25 | 2 |
| 5 | 255 | 12 | 378 | 19 | 33 | 26 | 1 |
| 6 | 2,794 | 13 | 1,959 | 20 | 98 | 27 | 1 |
| 7 | 419 | 14 | 2,783 | 21 | 1,136 | 28 | 1 |

Every fault but 9 also changes an acceptance. Fault 19 moves 264 more cases
out of the open ones, which are not compared. The list is thin at faults 10
and 11 (fields or tails left unsorted; 59 and 10 cases) and at the seven of
A9, which only the cases written for them see. One flipped answer in the Lean
data fails the build; tried in `lacks` and in `whole`.

What it shows: on these cases the compiled check and the model agree on
which of §2's four answers is given. It does not compare which atom was
refused, or the reasons that §2 groups as "refused otherwise". What it does
not show: any other case, larger types, more variables, or anything in §6.
Solved stays labeled pending.

## 10. Review

A fresh Claude reviewer, of c11ea387: "land after fixes". It printed all
46,370 cases from both sides in one form and found them the same line by
line, found no lost case, and reran the 21 faults. Its seven findings: a
wrong count for fault 19, the holes that A9 closes, two exclusions missing
from §6, and wording. It noted that 8 of the `whole` cases repeat another.
All are fixed; the fixes and A9 were not reviewed again.
