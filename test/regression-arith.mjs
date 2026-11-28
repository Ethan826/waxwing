// D001 Int arithmetic regression probes (plan Task 3, binary `-`; Task 4,
// `*`), imported through test/regression-probes.mjs; the rows are in
// scripts/regression-arith.mjs. Each uses only the compiler under test,
// passed in the context.
import { generatedMinus, operatorOf } from './int-minus-generated.mjs';
import { generatedTimes } from './int-times-generated.mjs';

const fail = message => {
  console.error(message);
  process.exit(1);
};

const detected = context =>
  console.log(`${context.probe} regression detects the defect`);

const main = body => `fn main(): Int = ${body};`;

// A mutant may emit Go that fails to build; the reason is then printed.
const prints = (source, expected, failure) => context => {
  let output;
  try { output = context.printed(source); } catch (error) {
    output = error.message;
  }
  if (output !== expected) {
    fail(`${context.probe}: ${failure}: ${JSON.stringify(output)}`);
  }
  detected(context);
};

export const arithProbes = {
  'sub-operands': prints(main('7 - 10'), '-3\n', '`-` operands swapped'),
  'sub-inline': prints(main('-2147483648 - 1'), '2147483647\n',
    '`-` did not wrap'),
  'sub-helper-missing': prints(main('10 - 3'), '7\n',
    'a program using `-` did not build'),
  'sub-check-right': context => {
    const result = context.compile(main('1 - true'));
    const found = result instanceof context.Left
      ? context.wire(result.value0) : null;
    if (found === null) fail('sub-check-right: `1 - true` was accepted');
    if (found.code !== 'E_TYPE') {
      fail(`sub-check-right: \`1 - true\` rejected with ${found.code}`);
    }
    detected(context);
  },
  // The generator's checked `x - 1` (test/int-minus-generated.mjs).
  'sub-generated-as-plus': async context => {
    const operator = operatorOf(await generatedMinus(context.load));
    if (operator !== 'Minus') {
      fail(`sub-generated-as-plus: generated as ${operator}`);
    }
    detected(context);
  },
  // Task 4, `*`. With the levels swapped `2 + 3 * 4` prints 20.
  'mul-precedence': prints(main('2 + 3 * 4'), '14\n',
    '`*` did not bind tighter than `+`'),
  'mul-inline': prints(main('65536 * 65536'), '0\n', '`*` did not wrap'),
  'mul-check-right': context => {
    const result = context.compile(main('1 * true'));
    const found = result instanceof context.Left
      ? context.wire(result.value0) : null;
    if (found === null) fail('mul-check-right: `1 * true` was accepted');
    if (found.code !== 'E_TYPE') {
      fail(`mul-check-right: \`1 * true\` rejected with ${found.code}`);
    }
    detected(context);
  },
  // The generator's checked `x * 2` (test/int-times-generated.mjs).
  'mul-generated-as-plus': async context => {
    const operator = operatorOf(await generatedTimes(context.load));
    if (operator !== 'Times') {
      fail(`mul-generated-as-plus: generated as ${operator}`);
    }
    detected(context);
  }
};
