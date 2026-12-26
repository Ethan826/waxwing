// Programs the corpus lacks, for the H5e checks (docs/plans/
// 2026-12-26-h5e-h5f-links.md; found by the reviews of 2026-12-26).
export const linkProbes = [
  // Only the function's own row mentions `a`, so the row makes it generic.
  { origin: 'inline:links-own-row-variable',
    source: 'effect State(a) { fn get(): a; };\n'
      + 'fn peek(): Unit with State(a) = { let x = State.get(); () };\n'
      + 'fn main(): Int = 0;\n' },
  // Only a row inside a parameter's type does.
  { origin: 'inline:links-nested-row-variable',
    source: 'effect State(a) { fn get(): a; };\n'
      + 'fn f(g: Unit -> Unit with State(a)): Int = 0;\n'
      + 'fn main(): Int = 0;\n' },
  // A constructor field's type written with a marked row argument.
  { origin: 'inline:links-row-argument',
    source: 'effect Log { fn log(n: Int): Unit; };\n'
      + 'type Box(...e) = Box(Unit -> Unit with ...e);\n'
      + 'type W = W(Box(nofail Log));\n'
      + 'fn main(): Int = 0;\n' },
  // An unsolved record slot beside a real empty record: one copy of `d2`,
  // or two if the slot is not lowered as the empty record.
  { origin: 'inline:links-record-slot',
    source: 'fn d2(whole: { ...u }): Int = 0;\n'
      + 'fn g(): Int = { let k = fn(x) => d2(x); '
      + 'match { a: 1 } { { a: _, ...rest } => d2(rest) } };\n'
      + 'fn main(): Int = g();\n' }
];
