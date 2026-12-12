import test from 'node:test'
import assert from 'node:assert/strict'
import { caseBlocks } from '../research/effects-differential/coverage.mjs'
import { liveOutcomes } from '../research/effects-differential/live.mjs'
import { coverTier, elementsOf }
  from '../research/effects-differential/select.mjs'

// Tier 2 must not move when nothing changed (the manifest is reviewed
// by its diff). Its block elements are keyed by text, not by V8 range
// offsets, and the coverage child runs without V8's optimizing tiers.
// Two selection passes over the same build, on units whose cases reach
// Sites, Equal, Handler and Consume, must give the same elements and
// the same tier 2 cases.
const names = ['defer', 'samePTy_t1', 'consume_atCall_p1']

const pass = live => {
  const blocks = caseBlocks(names)
  return Object.fromEntries(names.map(name => {
    const elements = elementsOf({ units: blocks.units[name],
      signatures: blocks.signatures }, live[name], new Map())
    return [name, { elements: elements.map(set => [...set].sort()),
      cases: coverTier(elements) }]
  }))
}

test('two selection passes give the same tier 2', () => {
  const live = liveOutcomes()
  const first = pass(live)
  assert.ok(first.defer.cases.length > 0)
  assert.deepEqual(pass(live), first)
})
