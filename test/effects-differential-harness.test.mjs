import test from 'node:test'
import assert from 'node:assert/strict'
import { sitesOf } from '../research/effects-differential/check-sites.mjs'
import { moduleText } from '../research/effects-differential/compiled.mjs'
import { blockKey, poolUnreached, unreachedIn, unreachedOver }
  from '../research/effects-differential/coverage.mjs'
import { drift } from '../research/effects-differential/drift.mjs'
import { fateOf, liveOutcomes, unitFacts }
  from '../research/effects-differential/live.mjs'
import { checkLowered, checkMinimumRecord, checkMinimums, checkMutants,
  checkNewPins, checkOutcomes, checkPinnedFile, checkUnreached,
  outcomesIn, planOf }
  from '../research/effects-differential/manifest-checks.mjs'
import { readManifest } from '../research/effects-differential/manifest.mjs'
import { mutantOutcomes, mutantsToday }
  from '../research/effects-differential/mutants.mjs'
import { admittedClass, approvedKeys, blockReasonByKey, mutantReason }
  from '../research/effects-differential/pinned.mjs'
import { moduleName } from '../research/effects-differential/verdicts.mjs'

// The manifest harness's own tests (case-selection design §3.8d,
// decision 6): each check of manifest-checks.mjs fails on its planted
// fault, the full drift path reports planted evidence, and the real
// coverage child and mutant loader tell a live fault from none. Faults
// are planted in copies of the committed manifest, of today's evidence
// or of a compiled module's text, in memory; none depends on today's
// build hashing as the manifest records.
const manifest = readManifest()
const recorded = Object.fromEntries(Object.entries(manifest.units).map(
  ([name, entry]) => [name, outcomesIn(entry)]))
const deferRigid = 'Sites.deferCheck: !rigidTail(row) #1 [pass]'
const mutantNamed = key => mutantsToday().find(item => item.key === key)
const changed = (outcomes, name, change) => ({ ...outcomes,
  [name]: change(outcomes[name]) })
const entryOf = block => ({ key: blockKey(block), block })

test('a planted verdict change fails, naming its unit and case', () => {
  assert.deepEqual(checkOutcomes(manifest, recorded), [])
  const flip = recorded.entry[0] === '+' ? '0' : '+'
  const planted = changed(recorded, 'entry', text =>
    `${flip}${text.slice(1)}`)
  assert.deepEqual(checkOutcomes(manifest, planted), ['entry: 1 case '
    + `outcomes moved; first, case 0: manifest '${recorded.entry[0]}', `
    + `today '${flip}'`])
})

test('a mutated build\'s outcomes fail the pool check', async () => {
  const { outcomes } = await mutantOutcomes(mutantNamed(deferRigid))
  const failures = checkOutcomes(manifest, liveOutcomes(outcomes))
  assert.equal(failures.length, 1)
  assert.match(failures[0], /^defer: 259 case outcomes moved/)
})

test('an unpinned unreached block fails unless its class is approved',
  () => {
    const fresh = { module: 'Sites', function: 'deferCheck',
      text: '{ return unread; }', ordinal: 1 }
    assert.deepEqual(checkUnreached(manifest, [entryOf(fresh)],
      admittedClass), [`unreached block not pinned: ${blockKey(fresh)}`])
    const fallback = { ...fresh, text: '; throw new Error("Failed '
      + 'pattern match at X (line …): " + [ v.constructor.name ]);' }
    assert.deepEqual(checkUnreached(manifest, [entryOf(fallback)],
      admittedClass), [])
    const second = { module: 'Sites', function: 'installCheck',
      text: '; return unread;', ordinal: 3 }
    assert.equal(checkUnreached(manifest, [entryOf(second)],
      admittedClass).length, 1)
  })

// V8 reports no range for a function that has not run since the last
// reset, so the coverage reader must count it unreached.
test('a function V8 does not report is unreached', () => {
  const text = 'var ran = function (x) {\n  return x;\n};\n'
    + 'var idle = function (y) {\n  return y;\n};\n'
  const ranges = [{ ranges: [{ startOffset: 0, endOffset: text.length,
    count: 1 }] }, { ranges: [{ startOffset: 10, endOffset: 38,
    count: 1 }] }]
  assert.deepEqual(unreachedIn('Toy', text, ranges), [{ module: 'Toy',
    function: 'idle', text: 'function (y) { return y; }', ordinal: 1 }])
  assert.throws(() => unreachedOver(new Map([['Toy', text]]), new Map()),
    /checked module Toy is missing from V8's report/)
})

// The real coverage child, with a never-taken branch planted in a
// module initializer of Sites (run when the module loads).
test('the coverage child finds a dead branch in an initializer', () => {
  const name = moduleName('Sites')
  const original = 'var unread = /* #__PURE__ */ (function () {\n'
  const text = moduleText(name)
  assert.ok(text.includes(original))
  const planted = text.replace(original, `${original}    if (globalThis`
    + '.plantedNever) {\n        return 7;\n    };\n')
  const found = poolUnreached({ module: 'Sites', text: planted },
    ['entry'])
  const dead = found.filter(block => block.function === 'unread')
  assert.deepEqual(dead.map(block => block.text), ['{ return 7; }'])
  assert.deepEqual(checkUnreached(manifest, dead.map(entryOf),
    admittedClass), [`unreached block not pinned: ${blockKey(dead[0])}`])
})

test('the mutant checks fail on unkilled, missing or no mutants', () => {
  const killed = manifest.killed.map(key => ({ key, killed: true }))
  assert.deepEqual(checkMutants(manifest, killed, () => false), [])
  const planted = killed.map(fate => fate.key === deferRigid
    ? { ...fate, killed: false } : fate)
  assert.deepEqual(checkMutants(manifest, planted, () => false), [
    `mutant not killed by the pool and not pinned: ${deferRigid}`])
  const dropped = killed.filter(fate => fate.key !== deferRigid)
  assert.deepEqual(checkMutants(manifest, dropped, () => false), [
    `killed mutant no longer generated: ${deferRigid}`])
  assert.deepEqual(checkMutants(manifest, dropped,
    key => key === deferRigid), [])
  assert.equal(checkMutants(manifest, [], () => false)[0], 'no mutants '
    + 'were generated: the check sites were not found')
})

test('the site scanner reads syntax, flips literals, refuses aliases',
  () => {
    const call = 'Features_Check_Strategy_Effects_Handler.check'
    const text = `var f = function (x) {\n  var s = "${call}(";\n`
      + `  return ${call}(x  &&  "a  b") && ${call}(false);\n};\n`
    assert.deepEqual(sitesOf('Toy', text).map(site => [site.key,
      site.literal]), [['Toy.f: x && "a  b" #1', null],
      ['Toy.f: false #1', false]])
    assert.throws(() => sitesOf('Toy', `var c = ${call};\n`),
      /Toy refers to check other than by a call/)
  })

test('the mutant harness kills a real fault and not a non-fault',
  async () => {
    const killed = await fateOf(mutantNamed(deferRigid), recorded, true)
    assert.deepEqual([killed.killed, Object.keys(killed.kills)],
      [true, ['defer']])
    const none = await fateOf({ key: 'identity', module: 'Sites',
      text: moduleText(moduleName('Sites')) }, recorded, false)
    assert.deepEqual([none.killed, none.kills], [false, {}])
  })

// A mutant of Handler's own `check` reaches its callers in Sites, Equal
// and Consume only through the loader's dependent instances.
test('a Handler mutant reaches callers in other modules', async () => {
  const text = moduleText(moduleName('Handler'))
  const before = 'var check = function (passed) {\n'
  assert.ok(text.includes(before))
  const { outcomes } = await mutantOutcomes({ key: 'Handler.check pass',
    module: 'Handler', text: text.replace(before,
      `${before}    passed = true;\n`) })
  const moved = Object.entries(liveOutcomes(outcomes)).filter(
    ([name, today]) => today !== recorded[name]).map(([name]) => name)
  for (const name of ['defer', 'samePTy_t1', 'consume_atCall_p1'])
    assert.ok(moved.includes(name), `${name} did not move`)
})

test('a lowered, deleted or dropped minimum fails', () => {
  const planted = changed(recorded, 'defer', text => text.replace('+', '0'))
  assert.deepEqual(checkMinimums(manifest, planted, unitFacts), [
    'defer: accepts is 14, below its minimum 15'])
  const units = { ...manifest.units }
  units.defer = { ...units.defer, minimums: undefined }
  units.entry = { ...units.entry, minimums: { ...units.entry.minimums,
    accepts: units.entry.minimums.accepts - 1 } }
  const edited = checkMinimumRecord({ ...manifest, units }, unitFacts)
  assert.deepEqual(edited.map(line => line.split(':')[0]),
    ['defer', 'entry'])
  const fresh = Object.fromEntries(Object.entries(manifest.units)
    .filter(([name]) => name !== 'entry')
    .map(([name, entry]) => [name, entry.minimums]))
  fresh.defer = { ...fresh.defer, accepts: 14 }
  assert.deepEqual(checkLowered(manifest, fresh, [], ['entry']), [
    'defer: accepts would fall from 15 to 14; approve with --lower '
    + 'defer:accepts'])
  assert.deepEqual(checkLowered(manifest, fresh, [], []), [
    'defer: accepts would fall from 15 to 14; approve with --lower '
    + 'defer:accepts', 'entry: the unit is gone with its minimums; '
    + 'approve with --amend entry'])
  assert.deepEqual(checkLowered(manifest, fresh, ['defer:accepts'],
    ['entry']), [])
})

test('a new pin needs --amend at regeneration', () => {
  const entry = { key: 'Sites.x: ; return unread; #3', admitted: false }
  const fresh = { unreached: [...manifest.unreached, entry],
    unkilled: manifest.unkilled }
  assert.deepEqual(checkNewPins(manifest, fresh, []), [
    `new pinned unreached entry; approve with --amend: ${entry.key}`])
  assert.deepEqual(checkNewPins(manifest, fresh, [entry.key]), [])
})

// The plan and the full path, on a manifest copy whose recorded hashes
// are doctored, with planted evidence: no real full run.
test('a moved hash runs the full checks, which report their evidence',
  async () => {
    const doctored = { ...manifest, inputs: { ...manifest.inputs,
      harness: { ...manifest.inputs.harness, 'planted.mjs': '0' } } }
    assert.equal(planOf(manifest, manifest.inputs), 'short')
    assert.equal(planOf(doctored, manifest.inputs), 'full')
    const fresh = { module: 'Sites', function: 'deferCheck',
      text: '{ return unread; }', ordinal: 1 }
    const evidence = { unreached: async () => [fresh],
      fates: async () => [{ key: 'K', killed: false }] }
    const run = await drift(doctored, { evidence,
      hashes: manifest.inputs })
    assert.deepEqual([run.plan, run.moved], ['full', ['planted.mjs']])
    assert.deepEqual(run.failures.slice(0, 2), [
      `unreached block not pinned: ${blockKey(fresh)}`,
      'mutant not killed by the pool and not pinned: K'])
    assert.equal(run.failures.length, 2 + manifest.killed.length)
    const never = { unreached: () => assert.fail('short ran coverage'),
      fates: () => assert.fail('short ran mutants') }
    const short = await drift(manifest, { evidence: never,
      hashes: manifest.inputs })
    assert.deepEqual([short.plan, short.failures], ['short', []])
  })

test('the manifest\'s pins must match pinned.json', () => {
  const pins = { block: blockReasonByKey, mutant: mutantReason,
    keys: approvedKeys }
  assert.deepEqual(checkPinnedFile(manifest, pins), [])
  const key = 'Sites.installCheck: ; return unread; #2'
  const withdrawn = { ...pins, block: found => found === key ? null
    : blockReasonByKey(found) }
  assert.deepEqual(checkPinnedFile(manifest, withdrawn), [
    `pinned unreached entry differs from pinned.json: ${key}`])
  const stale = { ...pins, keys: { ...approvedKeys,
    mutants: [...approvedKeys.mutants, 'Sites.x: y #1'] } }
  assert.deepEqual(checkPinnedFile(manifest, stale), [
    'pinned.json entry not pinned in the manifest: Sites.x: y #1'])
})
