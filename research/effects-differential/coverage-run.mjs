// The coverage child (coverage.mjs): starts V8 precise block coverage,
// then loads the checked modules and runs the pool. Mode `pool` prints
// every unreached block of the checked modules after the whole pool;
// Both run only the units named in an optional JSON list. Mode
// `cases` prints, per unit, each case's coverage signature, and
// each signature's reached branch nodes, keyed by text (coverage.mjs
// `blockNodes`). Prints JSON on stdout. Nothing that loads a
// compiled module is imported before coverage starts. An optional
// argument, JSON { module, text } or null, plants that checked module's
// text through a load hook (the harness's own tests).
import inspector from 'node:inspector'
import { registerHooks } from 'node:module'
import { checkedModules, moduleName } from './checked.mjs'
import { moduleText, moduleUrl } from './compiled.mjs'
import { blockNodes, countsOf, functionSpans, unreachedOver }
  from './coverage.mjs'

const plant = JSON.parse(process.argv[3] ?? 'null')
const only = JSON.parse(process.argv[4] ?? 'null')
const planted = plant === null ? null : moduleUrl(moduleName(plant.module))
  .href
if (plant !== null)
  registerHooks({ load: (url, context, next) => url === planted
    ? { format: 'module', source: plant.text, shortCircuit: true }
    : next(url, context) })

const session = new inspector.Session()
session.connect()
const post = (method, parameters) => new Promise((resolve, reject) =>
  session.post(method, parameters, (error, result) =>
    error ? reject(error) : resolve(result)))
await post('Profiler.enable')
await post('Profiler.startPreciseCoverage',
  { callCount: true, detailed: true })

const { casesOf, files } = await import('./units.mjs')
const { outcomes } = await import('./outcomes.mjs')
const units = Object.values(files).flat()
const scripts = new Map(checkedModules.map(name =>
  [moduleUrl(moduleName(name)).href, name]))
const texts = new Map(checkedModules.map(name => [name,
  plant !== null && name === plant.module ? plant.text
    : moduleText(moduleName(name))]))
const take = async () => (await post('Profiler.takePreciseCoverage'))
  .result.filter(script => scripts.has(script.url))
  .map(script => [scripts.get(script.url), script.functions])

const chosen = unit => only === null || only.includes(unit.name)

const pool = async () => {
  for (const unit of units.filter(chosen))
    for (const item of casesOf(unit)) outcomes[unit.family](unit, item)
  return unreachedOver(texts, new Map(await take()))
}

// Signatures: each case's reported ranges, interned.
const signatureOf = taken => taken.map(([name, functions]) =>
  `${name}|${functions.flatMap(entry => entry.ranges).map(range =>
    `${range.startOffset}-${range.endOffset}-${range.count > 0 ? 1 : 0}`)
    .join(',')}`).join(';')

// A signature's reached elements: each branch node (coverage.mjs
// `blockNodes`) whose first character has a count above 0.
const reachedBlocks = (taken, nodes, spans) => taken.flatMap(
  ([name, functions]) => {
    const counts = countsOf(texts.get(name), functions, spans.get(name))
    return nodes.get(name).filter(([offset]) => counts[offset] > 0)
      .map(([, key]) => key)
  })

const cases = async () => {
  const signatures = new Map()
  const takes = []
  const perUnit = {}
  for (const unit of units.filter(chosen))
    perUnit[unit.name] = await signaturesFor(unit, signatures, takes)
  const spans = new Map(checkedModules.map(name =>
    [name, functionSpans(texts.get(name))]))
  const nodes = new Map(checkedModules.map(name =>
    [name, blockNodes(name, texts.get(name))]))
  return { units: perUnit,
    signatures: takes.map(taken => reachedBlocks(taken, nodes, spans)) }
}

const signaturesFor = async (unit, signatures, takes) => {
  const ids = []
  await take()
  for (const item of casesOf(unit)) {
    outcomes[unit.family](unit, item)
    const taken = await take()
    const signature = signatureOf(taken)
    if (!signatures.has(signature)) {
      signatures.set(signature, takes.length)
      takes.push(taken)
    }
    ids.push(signatures.get(signature))
  }
  return ids
}

const mode = process.argv[2]
const answer = mode === 'pool' ? await pool() : await cases()
process.stdout.write(JSON.stringify(answer))
