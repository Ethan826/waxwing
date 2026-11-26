# ADR 016: binary minus breaks `with h -1`

Status: accepted by the author 2026-10-24 (design
docs/plans/2026-10-23-int-arithmetic-design.md, section 9, Open decision
3); implemented 2026-11-26 with D001 Task 3 (plan
docs/plans/2026-10-24-int-arithmetic-plan.md), not yet landed on main.

## Context

D001 adds binary `-` on Int at the level of `+` and `++`. The parser
decides what a `-` means by its position, not the lexer: after a complete
operand it is binary; where an operand is expected, `-` and digits stay
one integer literal (design section 4). So `5 -1` and `5-1` are `5 - 1`,
and `5 - -1` and `5 --1` are 6.

Before Task 3 a `-` after a complete operand had no production, so every
such program was rejected, with one exception. `with H B` reads two
juxtaposed expressions (Format.Parse.Handler `withExpr`). `with h -1` was
handler `h`, body `-1`. Under binary minus the first expression reads
`h - 1`, and the body is missing. The same reading already applied to `(`:
`with h (x)` reads `h(x)` as the handler.

No tracked program wrote `with` followed by an operand and a `-` (design
section 4 records the search).

## Options considered

1. **Accept the break (chosen).** Keep one rule: a minus after an operand
   is binary everywhere, including inside `with`. `with h -1` becomes
   E_SYNTAX `Expected an expression` at the token after `1`.
2. **Special-case `with`.** Read a `-` after the handler expression as
   the start of the body. Adds an exception to the position rule that
   differs from every other context and from how `(` already behaves
   there.
3. **Require a block body for `with`.** Removes the ambiguity for all
   operators. A larger break than this one, outside D001's scope.

## Decision

Option 1. A minus after an operand is binary wherever it appears. The
break is pinned by test/int-minus.test.mjs (`with h -1` and `with h (-1)`
are E_SYNTAX at the missing body).

## Migration

Write the body as a block:

```text
with h -1        (before: handler h, body -1; now E_SYNTAX)
with h { -1 }    (handler h, body -1)
```

The design's ruling also named `with h (-1)` as a migration. It is not
one: postfix application binds the parenthesized group to `h`, so it reads
`h(-1)` as the handler and the body is missing, as for `with h (x)`.
test/int-minus.test.mjs pins this, and docs/findings.md records the
correction.

## Consequences

- docs/language.md states the position rule and the migration.
- Unary minus (plan Task 5) applies the same position rule. It does not
  restore the old reading of `with h -1`, because `-` after `h` is still
  binary.
