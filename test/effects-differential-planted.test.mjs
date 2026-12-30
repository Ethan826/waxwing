import test from 'node:test'
import assert from 'node:assert/strict'
import { moduleText } from '../research/effects-differential/compiled.mjs'
import { liveOutcomes, units } from '../research/effects-differential/live.mjs'
import { mutantOutcomes, reaches }
  from '../research/effects-differential/mutants.mjs'
import { moduleName } from '../research/effects-differential/verdicts.mjs'

// Amendment N9's inputs (research/effects-differential/
// grammar-recorded.mjs) must notice faults that the check-site mutants
// do not model: outside a `check(…)` argument, or in one part of it.
// Each fault replaces one piece of a compiled module's text, in
// memory, and must move an outcome of exactly the units named. A piece
// that no longer occurs once fails, so a compiler or source change
// cannot turn a fault into no fault.
const baseline = liveOutcomes()
const packageName = 'Features_Check_Strategy_Effects_Package'
const under = side =>
  `${packageName}.under(context["package"])(${side})`
const recorded = 'Data_Maybe.maybe(unread)(judged)('
const accepting = 'Data_Maybe.maybe(new Data_Either.Right(undefined))'
  + '(judged)('
const lengths = '(rows) === Data_Array.length(rows$prime)'
const lessLengths = '(rows) <= Data_Array.length(rows$prime)'
const argumentCounts = 'Data_Array.length($$arguments) === '
const dataUnits = ['equal', 'samePTy_data']
// DR's rows hold labels of one key whose payloads differ in shape.
const shapeUnits = ['equal', 'rowEqual_marksIgnored_dr',
  'rowEqual_withMarks_dr', 'samePTy_data']

// Faults in how a recorded type is read (`under`) and its package
// settled (`settle`): the ones a review found that N9 did not notice.
// Amendment N9a's inputs are there for them.
const packageType = 'Domain_Verdict_EffectPackage_Types'
const packageFaults = [
  ['data types keep their holes', `return new ${packageType}.PData(`
    + 'ty.value0, map(settleTy)(ty.value1), map(settleRow)(ty.value2));',
  'return ty;'],
  ['handler types keep their holes', 'settleLabel(ty.value0), {',
    'ty.value0, {'],
  ['label arguments keep their holes', 'args: map(settleTy)(label.args)',
    'args: label.args'],
  ['an arrow\'s parameter keeps its holes',
    'parameter: settleTy(stage.parameter)', 'parameter: stage.parameter'],
  ['an arrow\'s result keeps its holes', 'result: settleTy(found.result)',
    'result: found.result'],
  ['settling makes every rigid tail 0',
    `new Data_Maybe.Just(new ${packageType}.PTailRigid(v.value0));\n`
      + '        };\n        if (v instanceof',
    `new Data_Maybe.Just(new ${packageType}.PTailRigid(0));\n`
      + '        };\n        if (v instanceof'],
  ['tail fields come before own fields', 'append(own)(Data_Array.concatMap('
    + 'function (v) {\n                        return v.fields;\n'
    + '                    })(spliced))',
  'append(Data_Array.concatMap(function (v) { return v.fields; })('
    + 'spliced))(own)'],
  ['record tails are read in reverse', 'return v.fields;\n'
    + '                    })(spliced)', 'return v.fields;\n'
    + '                    })(spliced.slice().reverse())'],
  ['every label is user effect 0', 'effect: label.effect,\n'
    + '                    args: args', 'effect: new Domain_Row.UserEffect('
    + '0),\n                    args: args'],
  ['every written rigid mark is a', 'Data_Set.singleton(v.value0.value0)',
    'Data_Set.singleton("a")'],
  ['a written rigid tail is always 0', 'tail: new Data_Maybe.Just(new '
    + `${packageType}.PTailRigid(v.value0))`, 'tail: new Data_Maybe.Just('
    + `new ${packageType}.PTailRigid(0))`]
]

const faults = [
  { name: 'data types of different owners are equal', module: 'Equal',
    from: 'eq5(left.value0)(right.value0) && sameShape', to: 'sameShape',
    moves: dataUnits },
  { name: 'argument counts are not compared', module: 'Equal',
    from: `${argumentCounts}Data_Array.length(arguments$prime) && `,
    to: '', moves: shapeUnits },
  { name: 'row counts are compared one way', module: 'Equal',
    from: lengths, to: lessLengths, moves: shapeUnits },
  { name: 'equalCheck reads the left side twice', module: 'Equal',
    from: under('rhs'), to: under('lhs'), moves: ['equal'] },
  { name: 'equalCheck accepts what it cannot read', module: 'Equal',
    from: recorded, to: accepting, moves: ['equal'] },
  { name: 'failConcreteCheck accepts what it cannot read',
    module: 'Sites', from: `${recorded}${under('ty')}`,
    to: `${accepting}${under('ty')}`,
    moves: ['failConcrete_settled', 'failConcrete_written'] },
  { name: 'failConcreteCheck does not settle the payload',
    module: 'Sites', from: `${packageName}.settleTy(payload)`,
    to: 'payload', moves: ['failConcrete_written'] },
  ...packageFaults.map(([name, from, to, moves = ['equal']]) =>
    ({ name, module: 'Package', from, to, moves }))
]

for (const fault of faults)
  test(`caught: ${fault.name}`, async () => {
    const pieces = moduleText(moduleName(fault.module)).split(fault.from)
    assert.equal(pieces.length, 2, `the piece occurs ${pieces.length - 1}`
      + ' times')
    const { outcomes, scope } = await mutantOutcomes({
      module: fault.module, text: pieces.join(fault.to) })
    const today = liveOutcomes(outcomes)
    const moved = units.filter(unit => reaches(scope, unit)
      && today[unit.name] !== baseline[unit.name]).map(unit => unit.name)
    assert.deepEqual(moved.sort(), fault.moves)
  })
