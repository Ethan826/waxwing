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
    to: 'payload', moves: ['failConcrete_written'] }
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
