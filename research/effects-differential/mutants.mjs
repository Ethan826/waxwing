// Compiled-JS mutants of the checked modules (case-selection design
// §2.4, §3.8a), made in memory from today's output/ and loaded through
// a module hook, never written to disk. Each `check(X)` call
// (check-sites.mjs) gives two: X replaced by `true` (always pass) and
// by `!(X)` (negated); a literal `check(true)` or `check(false)` gives
// one, its opposite. A mutant loads under its own URL
// query, as do the compiled modules that import it, so their instances
// call the mutant; every other module is today's, so values built for
// the inputs keep their classes. A mutant is killed when some pool
// case's outcome (outcomes.mjs: verdict and refusal index) differs
// from today's, or when running it throws.
// A mutant's key is its site's (check-sites.mjs) and its kind.
import { registerHooks } from 'node:module'
import { sitesOf } from './check-sites.mjs'
import { dependentsOf, moduleText, moduleUrl } from './compiled.mjs'
import { outcomesOver } from './outcomes.mjs'
import { checkedModules, moduleName, todays } from './verdicts.mjs'

const sources = new Map()
const scopes = new Map()
const tag = 'casesel-mutant'
const tagOf = url => new URL(url).searchParams.get(tag)
const nameOf = url => decodeURIComponent(new URL(url).pathname
  .split('/').at(-2))

registerHooks({
  resolve: (specifier, context, next) => {
    const resolved = next(specifier, context)
    const id = context.parentURL && context.parentURL.startsWith('file:')
      ? tagOf(context.parentURL) : null
    if (id === null || !resolved.url.startsWith('file:')
      || !scopes.get(id).has(nameOf(resolved.url))) return resolved
    return { ...resolved, url: `${resolved.url}?${tag}=${id}` }
  },
  load: (url, context, next) => {
    const id = url.startsWith('file:') ? tagOf(url) : null
    return id !== null && sources.get(id).name === nameOf(url)
      ? { format: 'module', source: sources.get(id).text,
        shortCircuit: true }
      : next(url, context)
  }
})

/** Today's mutants: { key, module, text }, the key ending in
 * '[pass]' or '[negate]', or for a literal argument '[flip]' (its
 * opposite; `check(false)` sites are mutants too). */
export const mutantsToday = () => checkedModules.flatMap(short => {
  const text = moduleText(moduleName(short))
  const swap = (site, value) => text.slice(0, site.start) + value
    + text.slice(site.end)
  return sitesOf(short, text).flatMap(site => site.literal !== null
    ? [{ key: `${site.key} [flip]`, module: short,
      text: swap(site, String(!site.literal)) }]
    : [{ key: `${site.key} [pass]`, module: short,
      text: swap(site, 'true') },
    { key: `${site.key} [negate]`, module: short,
      text: swap(site, `!(${site.argument})`) }])
})

let loaded = 0
/** The checked modules with `mutant` in place of its module, freshly
 * instantiated with every checked module that imports it. */
export const loadMutant = async mutant => {
  loaded += 1
  const id = String(loaded)
  const target = moduleName(mutant.module)
  const scope = dependentsOf(target)
  sources.set(id, { name: target, text: mutant.text })
  scopes.set(id, scope)
  const entries = await Promise.all(checkedModules.map(async short =>
    [short, scope.has(moduleName(short))
      ? await import(`${moduleUrl(moduleName(short)).href}?${tag}=${id}`)
      : todays[short]]))
  // Package is not a checked module, but recorded.mjs settles with it.
  const helper = scope.has(moduleName('Package')) ? { Package: await import(
    `${moduleUrl(moduleName('Package')).href}?${tag}=${id}`) } : {}
  return { modules: { ...Object.fromEntries(entries), ...helper }, scope }
}

// The family's module: a mutant reaches a unit only through it.
const entryModule = { holds: 'Term', sameTerm: 'Term', grouped: 'Rows',
  defer: 'Sites', entry: 'Sites', handlerLit: 'Sites', framed: 'Sites',
  rowEqual: 'Equal', samePTy: 'Equal', consume: 'Consume',
  equal: 'Equal', failConcrete: 'Sites' }
/** Whether a unit's cases can reach a mutant loaded with `scope`. */
export const reaches = (scope, unit) =>
  scope.has(moduleName(entryModule[unit.family]))

/** A mutant's outcome function over its build, family to (unit, case)
 * to character, with the scope it changes. */
export const mutantOutcomes = async mutant => {
  const { modules, scope } = await loadMutant(mutant)
  return { outcomes: outcomesOver(modules), scope }
}
