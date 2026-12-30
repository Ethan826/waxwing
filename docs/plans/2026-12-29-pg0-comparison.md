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
- Effects, the holes' defaults, the witness, and the search.

## 7. If they disagree

The work stops and the case goes to the author. Either the model does not
describe the compiler, or the compiler has a fault. The grammar is not
changed to make a disagreement go away.
