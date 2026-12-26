// Writes the W3 gate's corpus data as Lean modules under
// research/composition-proofs/Effects/W3/, which git ignores: the author
// ruled that the data stays out of the repository. An element with many
// obligations gets its own modules, one for its packages, one for each
// of their two checks and one per group of chunks, so that no one Lean
// process holds it all; small elements share modules. An element that
// cannot be written (a repeated package key, a value the model has no
// term for) is named and the export fails.
import { mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync }
  from 'node:fs'
import { fileURLToPath } from 'node:url'
import { elementsPerGroup, groupText, rootText }
  from './corpus-lean.mjs'
import { chunkText, completesText, dataText, elementOf, finalText,
  indexedText } from './element.mjs'

/** Where the generated files go; the export empties it first. */
export const directory = fileURLToPath(new URL(
  '../composition-proofs/Effects/W3/', import.meta.url))
/** The list of elements, beside the modules. */
export const manifestFile = 'elements.json'
/** Recorded obligations in one kernel check. */
export const obligationsPerChunk = 100
/** Chunks in one module; an element with more gets its own modules. */
export const chunksPerModule = 10

const link = 'Effects.Proofs.W3.Element'
const fileOf = (name, imports, parts) => ({ name: `${name}.lean`,
  text: `${imports.map(one => `import ${one}`).join('\n')}\n\n`
    + `open Effects Effects.W3Gate\n\n${parts.map(([inner, texts]) =>
      `namespace Effects.W3.${inner}\n${texts.join('\n')}\n`
      + `end Effects.W3.${inner}\n`).join('\n')}` })
const moduleOf = name => `Effects.W3.${name}`
const slices = (items, size) => Array.from(
  { length: Math.ceil(items.length / size) },
  (_, index) => items.slice(index * size, (index + 1) * size))

// Every error in an element's text names the element.
const renderedAt = (at, render) => {
  try {
    return render()
  } catch (error) {
    throw new Error(`W3 export: ${at}: ${error.message}`, { cause: error })
  }
}

/** The text of one element, `parts` being `elementOf`'s: its packages,
 * their two checks, its chunks and its theorem. A failure names `at`. */
export const elementTexts = (at, parts) => renderedAt(at, () => ({
  at, data: dataText(parts), checks: [indexedText, completesText],
  chunks: parts.chunks.map((_, index) => chunkText(parts, index)),
  final: finalText(parts) }))

const largeFiles = (name, { data, checks, chunks, final }) => {
  const part = (suffix, imports, texts) =>
    fileOf(`${name}${suffix}`, imports, [[name, texts]])
  const base = [moduleOf(`${name}Data`)]
  const middle = [part('Indexed', base, [checks[0]]),
    part('Completes', base, [checks[1]]),
    ...slices(chunks, chunksPerModule).map((group, index) =>
      part(`Part${index}`, base, group))]
  return [part('Data', [link], [data]), ...middle, part('', middle.map(
    file => moduleOf(file.name.replace('.lean', ''))), [final])]
}
const smallFile = (name, members) => fileOf(name, [link], members.map(
  ([inner, { data, checks, chunks, final }]) =>
    [inner, [data, ...checks, ...chunks, final]]))

// Small elements in corpus order, packed up to `chunksPerModule` chunks.
const packed = members => {
  const groups = []
  let room = 0
  for (const member of members) {
    const { length } = member[1].chunks
    if (groups.length === 0 || length > room) {
      groups.push([])
      room = chunksPerModule
    }
    groups.at(-1).push(member)
    room -= length
  }
  return groups
}

/** Every generated file, as `{ name, text }` in a fixed order, for the
 * elements given (corpus.mjs, stage `package`). The last is the list of
 * elements: each one's corpus name, Lean name and theorem. */
export const exportFiles = elements => {
  const members = elements.map((found, index) => [`E${index}`,
    elementTexts(found.at, renderedAt(found.at, () =>
      elementOf(found, obligationsPerChunk)))])
  const isLarge = ([, { chunks }]) => chunks.length > chunksPerModule
  const home = new Map()
  const files = []
  for (const member of members.filter(isLarge)) {
    files.push(...largeFiles(...member))
    home.set(member[0], moduleOf(member[0]))
  }
  packed(members.filter(one => !isLarge(one))).forEach((group, index) => {
    files.push(smallFile(`Small${index}`, group))
    group.forEach(([name]) => home.set(name, moduleOf(`Small${index}`)))
  })
  const names = members.map(([name]) => name)
  const groups = slices(names, elementsPerGroup).map((group, index) => {
    files.push(fileOf(`Group${index}`, [...new Set(group.map(name =>
      home.get(name)))], [[`Group${index}`, [groupText(group)]]]))
    return `Group${index}`
  })
  files.push(fileOf('Corpus', groups.map(moduleOf),
    [['Corpus', [rootText(groups, names.length)]]]))
  files.push({ name: manifestFile, text: `${JSON.stringify(members.map(
    ([name, { at }]) => ({ at, name, theorem: `Effects.W3.${name}.w3` })),
  null, 1)}\n` })
  return files
}

/** Empties the generated directory and writes `files` there. */
export const writeFiles = files => {
  rmSync(directory, { recursive: true, force: true })
  mkdirSync(directory, { recursive: true })
  for (const { name, text } of files)
    writeFileSync(`${directory}${name}`, text)
}

/** The files now in the generated directory: those named in `files`, in
 * that order, then any others. */
export const filesOnDisk = files => {
  const present = readdirSync(directory).sort()
  const known = files.map(({ name }) => name)
  return [...known.filter(name => present.includes(name)),
    ...present.filter(name => !known.includes(name))].map(name => ({ name,
    text: readFileSync(`${directory}${name}`, 'utf8') }))
}
