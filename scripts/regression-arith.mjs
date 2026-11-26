// D001 Int arithmetic regression rows (plan Task 3, binary `-`), imported
// by scripts/regression.mjs; their probes are in test/regression-arith.mjs.
// Each replacement is a whole defect that still compiles.
const expression = 'src/Format/Go/Expression.purs';
const subtraction = 'subtraction left right = "waxwingSub(" <> left <> ", " '
  + '<> right <> ")"';

export const arithRows = [
  {
    // The helper's operands swapped: `7 - 10` would print 3.
    name: 'sub-operands', file: expression, needle: subtraction,
    replacement: 'subtraction left right = "waxwingSub(" <> right <> ", " '
      + '<> left <> ")"',
    probe: 'sub-operands', message: /sub-operands: `-` operands swapped/
  },
  {
    // `-` emitted inline: Go folds the constant `INT_MIN - 1` and
    // rejects it as an overflow instead of wrapping (design §2).
    name: 'sub-inline', file: expression, needle: subtraction,
    replacement: 'subtraction left right = "(" <> left <> " - " <> right '
      + '<> ")"',
    probe: 'sub-inline', message: /sub-inline: `-` did not wrap/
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
    message: /sub-helper-missing: a program using `-` did not build/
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
  }
];
