// The generator's checked tree for one `-` (D001 plan, Task 3), read
// through a given `load`, so test/int-minus-r0.test.mjs and the
// `sub-generated-as-plus` probe (test/regression-arith.mjs) read it from
// their own builds. The declaration is fully annotated and E7 adds only
// `eq` atoms between fixed types, so its problem has no flexible
// variable and `build` under the empty witness gives its checked form.
export const minusSource = 'fn f(x: Int): Int = x - 1;\n'
  + 'fn main(): Int = 0;\n';

const right = (result, phase) => {
  if (result.constructor.name !== 'Right')
    throw new Error(`${phase} refused: `
      + `${result.value0?.constructor?.name ?? String(result.value0)}`);
  return result.value0;
};

// `f`'s checked body node, built from its generation.
export const generatedMinus = async load => {
  const { parse } = await load('Format.Parse');
  const { resolve } = await load('Features.Resolve');
  const Generate = await load('Features.Check.Generate');
  const Inputs = await load('Features.Check.Generate.Inputs');
  const { build } = await load('Domain.Elaborating.Build');
  const { empty } = await load('Data.Map.Internal');
  const program = right(resolve(right(parse(minusSource), 'parse')),
    'resolve');
  const { tables, signatures } = Inputs.generationInputs(program);
  const decl = program.functions.find(found => found.name === 'f');
  const elaborating = right(Generate.generate(tables)(signatures)(decl),
    'generate');
  const checked = right(build(elaborating)({ bindings: empty, names: [] }),
    'build');
  return checked.body.value0.node;
};

// The operator's constructor name of a checked `Arith (Binary op l r)`,
// or a description of what was found instead.
export const operatorOf = node => {
  if (node.constructor.name !== 'Arith') return `not Arith: ${node}`;
  const arith = node.value0;
  if (arith.constructor.name !== 'Binary') return `not Binary: ${arith}`;
  return arith.value0.constructor.name;
};
