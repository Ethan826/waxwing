// D001 Int arithmetic regression rows (plan Task 3, binary `-`; Task 4,
// `*`), imported by scripts/regression.mjs; their probes are in
// test/regression-arith.mjs. Each replacement is a whole defect that
// still compiles.
const expression = 'src/Format/Go/Expression.purs';
const subtraction = 'subtraction left right = "waxwingSub(" <> left <> ", " '
  + '<> right <> ")"';
const multiplication = 'multiplication left right = "waxwingMul(" <> left '
  + '<> ", " <> right <> ")"';
const parser = 'src/Format/Parse/Expression.purs';
const infer = 'src/Features/Check/Infer.purs';
const generated = 'src/Features/Check/Generate/Expr.purs';
const arithmeticOf = 'arithmeticOf operator one other = '
  + 'Checked.Arith (Binary operator one other)';

export const arithRows = [
  {
    // The helper's operands swapped: `7 - 10` would print 3.
    name: 'sub-operands', file: expression, needle: subtraction,
    replacement: 'subtraction left right = "waxwingSub(" <> right <> ", " '
      + '<> left <> ")"',
    probe: 'sub-operands',
    message: /sub-operands: `-` operands swapped: "3\\n"/
  },
  {
    // `-` emitted inline: Go folds the constant `INT_MIN - 1` and
    // rejects it as an overflow instead of wrapping (design §2).
    name: 'sub-inline', file: expression, needle: subtraction,
    replacement: 'subtraction left right = "(" <> left <> " - " <> right '
      + '<> ")"',
    probe: 'sub-inline',
    message: /sub-inline: `-` did not wrap: ".*overflows/
  },
  {
    // The helper never emitted, though calls to it are: Go cannot build.
    // The condition keeps its references, so the defect still compiles
    // without an unused import.
    name: 'sub-helper-missing', file: 'src/Format/Go.purs',
    needle: '    <> (if usesOperator Minus program\' then subtractionHelper'
      + ' else "")\n',
    replacement: '    <> (if usesOperator Minus program\' && false then'
      + ' subtractionHelper else "")\n',
    probe: 'sub-helper-missing',
    message: new RegExp('sub-helper-missing: a program using `-` did not '
      + 'build: ".*undefined: waxwingSub')
  },
  {
    // The right operand's Int requirement skipped for `-` only, in the
    // check both operators share (Infer.purs `checkArithmetic`).
    name: 'sub-check-right',
    edits: [
      { file: 'src/Features/Check/Infer.purs',
        needle: 'import Domain.Arithmetic (Arithmetic(..))\n',
        replacement: 'import Domain.Arithmetic (Arithmetic(..), '
          + 'BinaryOp(Minus))\n' },
      { file: 'src/Features/Check/Infer.purs',
        needle: '  checked ← require env added TInt second.value\n',
        replacement: '  checked ←\n'
          + '    if operator == Minus then pure added\n'
          + '    else require env added TInt second.value\n' }
    ],
    probe: 'sub-check-right',
    message: /sub-check-right: `1 - true` was accepted/
  },
  {
    // The generator builds `+` for every Int operator (the pre-Task 3
    // `added`), so a checked `-` would add.
    name: 'sub-generated-as-plus',
    file: 'src/Features/Check/Generate/Expr.purs',
    needle: 'arithmeticOf operator one other = '
      + 'Checked.Arith (Binary operator one other)',
    replacement: 'arithmeticOf _ one other = '
      + 'Checked.Arith (Binary Plus one other)',
    probe: 'sub-generated-as-plus',
    message: /sub-generated-as-plus: generated as Plus/
  },
  {
    // The levels swapped: comparison reads `*` chains whose items are
    // `+` chains, so `2 + 3 * 4` is `(2 + 3) * 4` and prints 20. Edits
    // apply in order, so the `*` chain's item changes before the `+`
    // chain's item becomes the second `  (atom inner)`.
    name: 'mul-precedence',
    edits: [
      { file: parser,
        needle: 'comparison inner = (#) <$> additive inner\n',
        replacement: 'comparison inner = (#) <$> multiplicative inner\n' },
      { file: parser,
        needle: '  (compareTo <$ infixed token <*> nested (additive inner)'
          + ' <* unchained)\n',
        replacement: '  (compareTo <$ infixed token <*> nested '
          + '(multiplicative inner) <* unchained)\n' },
      { file: parser, needle: '  (atom inner)\n',
        replacement: '  (additive inner)\n' },
      { file: parser, needle: '  (multiplicative inner)\n',
        replacement: '  (atom inner)\n' }
    ],
    probe: 'mul-precedence',
    // Only the defect's own output, exactly `20\n`: a build error or an
    // exception reports some other text inside the quotes.
    message: /mul-precedence: `\*` did not bind tighter than `\+`: "20\\n"/
  },
  {
    // `*` emitted inline: Go folds the constant `65536 * 65536` and
    // rejects it as an overflow instead of wrapping (design §2).
    name: 'mul-inline', file: expression, needle: multiplication,
    replacement: 'multiplication left right = "(" <> left <> " * " <> right '
      + '<> ")"',
    // Only Go's constant-overflow rejection: the failed build's output
    // (test/regression.mjs `printed`) is what the probe reports.
    probe: 'mul-inline',
    message: /mul-inline: `\*` did not wrap: ".*(overflows int32|4294967296)/
  },
  {
    // The right operand's Int requirement skipped for `*` only, in the
    // check every operator shares (Infer.purs `checkArithmetic`).
    name: 'mul-check-right',
    edits: [
      { file: infer,
        needle: 'import Domain.Arithmetic (Arithmetic(..))\n',
        replacement: 'import Domain.Arithmetic (Arithmetic(..), '
          + 'BinaryOp(Times))\n' },
      { file: infer,
        needle: '  checked ← require env added TInt second.value\n',
        replacement: '  checked ←\n'
          + '    if operator == Times then pure added\n'
          + '    else require env added TInt second.value\n' }
    ],
    probe: 'mul-check-right',
    // Only acceptance: a rejection with another code reports
    // "rejected with <code>" instead.
    message: /mul-check-right: `1 \* true` was accepted/
  },
  {
    // The same defect as `sub-generated-as-plus`: `arithmeticOf` is
    // generic over the operator, so building `+` for every Int operator
    // makes a checked `*` add too. This row probes it on `x * 2`.
    name: 'mul-generated-as-plus', file: generated, needle: arithmeticOf,
    replacement: 'arithmeticOf _ one other = '
      + 'Checked.Arith (Binary Plus one other)',
    probe: 'mul-generated-as-plus',
    message: /mul-generated-as-plus: generated as Plus/
  }
];
