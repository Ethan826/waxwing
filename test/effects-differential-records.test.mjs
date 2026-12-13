import test from 'node:test'
import assert from 'node:assert/strict'
import { recordRows, recordTypes, wellKeyedTypes }
  from '../research/effects-differential/grammar.mjs'
import { load, pursType } from '../research/effects-differential/purescript.mjs'

// Amendments N8 and N8a: every hole the exporter writes, as a record
// tail or as a type, is a hole to the compiled code: Hole.purs `isHole`
// recognizes it, and Package.purs `settleTy` (settleRecord, line 130)
// removes it from a record's tails while keeping every rigid tail.
const Hole = await load('Domain.Recorded.Hole')
const Package = await load('Features.Check.Strategy.Effects.Package')

const typesIn = type => {
  if (type === null || typeof type !== 'object') return []
  const inner = Object.values(type).flatMap(value => Array.isArray(value)
    ? value.flatMap(typesIn) : typesIn(value))
  return 'record' in type || 'hole' in type ? [type, ...inner] : inner
}
const described = [...recordTypes, ...wellKeyedTypes,
  ...recordRows.flatMap(row => row.labels.flatMap(label => label.args))]
  .flatMap(typesIn)

test('every exported hole is a hole to the compiled code', () => {
  const holes = described.filter(type => 'hole' in type)
    .map(type => pursType(type).value0)
  const tails = described.filter(type => 'record' in type)
    .flatMap(type => type.tails.map((tail, index) =>
      [tail, pursType(type).value0.tails[index]]))
  const holeTails = tails.filter(([tail]) => 'hole' in tail)
  assert.ok(holes.length > 0 && holeTails.length > 0)
  for (const variable of holes) assert.equal(Hole.isHole(variable), true)
  for (const [tail, variable] of tails)
    assert.equal(Hole.isHole(variable), 'hole' in tail)
})

test('settling removes exactly the hole tails of every record', () => {
  for (const type of described.filter(found => 'record' in found)) {
    const written = pursType(type).value0.tails
    const kept = written.filter(variable => !Hole.isHole(variable))
    const settled = Package.settleTy(pursType(type)).value0.tails
    assert.equal(settled.length, kept.length)
    settled.forEach((variable, index) =>
      assert.deepStrictEqual(variable, kept[index]))
  }
})
