// The generator's checked tree for one unary minus (D001 plan, Task 5),
// read through a given `load`, so test/int-negate-r0.test.mjs and the
// `neg-generated-as-plus` probe (test/regression-arith.mjs) read it from
// their own builds. Modelled on test/int-times-generated.mjs: the
// declaration is fully annotated and E7's `Neg` row adds one `eq` atom
// between fixed types, so its problem has no flexible variable and
// `build` under the empty witness gives its checked form.
export const negateSource = 'fn f(x: Int): Int = -x;\n'
  + 'fn main(): Int = 0;\n';

const right = (result, phase) => {
  if (result.constructor.name !== 'Right')
    throw new Error(`${phase} refused: `
      + `${result.value0?.constructor?.name ?? String(result.value0)}`);
  return result.value0;
};

// `f`'s checked body node, built from its generation.
export const generatedNegate = async load => {
  const { parse } = await load('Format.Parse');
  const { resolve } = await load('Features.Resolve');
  const Generate = await load('Features.Check.Generate');
  const Inputs = await load('Features.Check.Generate.Inputs');
  const { build } = await load('Domain.Elaborating.Build');
  const { empty } = await load('Data.Map.Internal');
  const program = right(resolve(right(parse(negateSource), 'parse')),
    'resolve');
  const { tables, signatures } = Inputs.generationInputs(program);
  const decl = program.functions.find(found => found.name === 'f');
  const elaborating = right(Generate.generate(tables)(signatures)(decl),
    'generate');
  const checked = right(build(elaborating)({ bindings: empty, names: [] }),
    'build');
  return checked.body.value0.node;
};

// 'Negate' for a checked `Arith (Negate e)`, or "not Negate: " and the
// shape found instead (a Binary's operator included).
export const negateShapeOf = node => {
  if (node.constructor.name !== 'Arith')
    return `not Negate: ${node.constructor.name}`;
  const arith = node.value0;
  if (arith.constructor.name === 'Negate') return 'Negate';
  const operator = arith.value0?.constructor?.name;
  return `not Negate: ${arith.constructor.name}`
    + (operator === undefined ? '' : ` ${operator}`);
};
