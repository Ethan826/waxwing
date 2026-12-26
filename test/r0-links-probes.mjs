// Programs the corpus lacks, for the H5e checks (docs/plans/
// 2026-12-26-h5e-h5f-links.md; found by the review of 2026-12-26). Both
// reach lowering.
export const linkProbes = [
  // Only the function's own row mentions `a`, so the row makes it generic.
  { origin: 'inline:links-row-only-variable',
    source: 'effect State(a) { fn get(): a; };\n'
      + 'fn peek(): Unit with State(a) = { let x = State.get(); () };\n'
      + 'fn main(): Int = 0;\n' },
  // An unsolved record-sorted slot in a function that `main` calls.
  { origin: 'inline:links-record-slot',
    source: 'fn d2(whole: { ...u }): Int = 0;\n'
      + 'fn g(): Int = { let k = fn(x) => d2(x); 0 };\n'
      + 'fn main(): Int = g();\n' }
];
