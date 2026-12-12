import test from 'node:test'
import assert from 'node:assert/strict'
import { registerHooks } from 'node:module'

// The manifest's short-run key (research/effects-differential/
// compiled.mjs `inputHashes`) must hash every compiled module the
// harness loads. A resolve hook, registered before the harness is
// imported, records every output/ module this process resolves while
// the harness computes the pool's outcomes and loads a mutant; each
// must be in the hashed import closure. A load added with a computed
// module name (outside `harnessRoots`' scan) fails here, naming it.
const loaded = new Set()
const outputModule = /\/output\/([^/]+)\/index\.js/
registerHooks({ resolve: (specifier, context, next) => {
  const resolved = next(specifier, context)
  const found = resolved.url.match(outputModule)
  if (found !== null) loaded.add(found[1])
  return resolved
} })

test('every compiled module the harness loads is a hashed input',
  async () => {
    const harness = '../research/effects-differential/'
    const { liveOutcomes } = await import(`${harness}live.mjs`)
    const { mutantOutcomes, mutantsToday } =
      await import(`${harness}mutants.mjs`)
    const { inputHashes } = await import(`${harness}compiled.mjs`)
    liveOutcomes()
    await mutantOutcomes(mutantsToday()[0])
    const hashed = inputHashes()
    assert.ok(loaded.size > 0)
    assert.deepEqual([...loaded].filter(name =>
      !Object.hasOwn(hashed.modules, name)).sort(), [])
    assert.ok(Object.hasOwn(hashed.modules,
      'Features.Check.Strategy.Effects.Record'))
    assert.deepEqual(Object.keys(hashed.tools), ['node', 'acorn'])
  })
