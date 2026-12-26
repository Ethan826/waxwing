// Regression rows for the H5e and H5f checks (docs/plans/
// 2026-12-26-h5e-h5f-links.md), spread into allRows; probes in
// test/regression-r0-links.mjs. Each restores one defect in a whole,
// compiling form.
const lower = 'src/Features/Specialize/Lower.purs';
export const r0LinksRows = [
  {
    // L1: lowering reads an effect row: an arrow whose first two rows
    // differ is lowered as Int.
    name: 'r0-links-lowering-reads-row',
    file: lower,
    needle: '  arrow@(TFun _ _ _) → lowerSpine recur (spine arrow)\n',
    replacement: '  TFun _ first (TFun _ second _) | first /= second →\n'
      + '    pure IR.TInt\n'
      + '  arrow@(TFun _ _ _) → lowerSpine recur (spine arrow)\n',
    probe: 'r0-links-lowering-reads-row',
    message: /blanking effect rows changed the Go/
  },
  {
    // L2: lowering makes a type hole Unit, while the validator judges it
    // as Int.
    name: 'r0-links-hole-default',
    file: lower,
    needle: '  TVar (Hole _) → lowerType env [] span'
      + ' (rename absurd env.representative)\n',
    replacement: '  TVar (Hole _) → pure IR.TUnit\n',
    probe: 'r0-links-hole-default',
    message: /settling the holes first changed the Go/
  },
  {
    // L2: an unsolved record-sorted slot lowered as a type hole, Int, not
    // as the empty record the validator reads.
    name: 'r0-links-record-slot',
    file: 'src/Features/Specialize/Values.purs',
    needle: '  RecordSort, TVar hole@(Hole _) → TRecord'
      + ' (recordRow [] [ hole ])\n',
    replacement: '',
    probe: 'r0-links-record-slot',
    message: /settling a record slot first changed the Go|does not lower/
  },
  {
    // L4: a function's instance is marked at the body's root, not at its
    // call's path, so two calls share their variables.
    name: 'r0-links-call-path',
    file: 'src/Features/Check/Generate/Callee.purs',
    needle: '    (atUse context path signature.parameters signature.row'
      + ' signature.result)\n',
    replacement: '    (atUse context (path { steps = [] })'
      + ' signature.parameters signature.row\n        signature.result)\n',
    probe: 'r0-links-call-path',
    message: /a call's marked type names another call's variables/
  },
  {
    // L4: at a use, a type variable is marked as the declaration's own
    // variable, so one side of the generator link renames it.
    name: 'r0-links-renamed-variable',
    file: 'src/Features/Check/Generate/Marked.purs',
    needle: '  TVar variable → pure (MVar (typeVar naming variable))\n',
    replacement:
      '  TVar variable → pure (MVar (typeVar Declared variable))\n',
    probe: 'r0-links-renamed-variable',
    message: /the marked type names other variables than the plain one/
  }
];
