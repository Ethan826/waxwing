// Reads whole generated W3 modules and refuses anything but the forms the
// exporter writes, for the independent check (independent.mjs). Lean
// gives a term its meaning from everything before it: an instance or a
// notation slipped in ahead of the data could make `1` mean 0 to Lean
// and still read as 1 here. So the preamble is matched exactly, and
// inside a namespace only the forms below may stand, each consumed
// whole. It imports nothing from the exporter.
import { parseTerm } from './lean-text.mjs'

const imported = 'Effects\\.(?:Proofs\\.W3\\.Element|W3\\.\\w+)'
const preamble = new RegExp(`^(?:import ${imported}\\n)+\\n`
  + 'open Effects Effects\\.W3Gate\\n\\n', 'u')
const opening = /namespace (Effects\.W3\.(?:E\d+|Group\d+|Corpus))\n/uy
const deep = 'set_option maxRecDepth 1000000 in\n'
const elements = 'List (Problem × List MObl × Pkg)'

// Each definition's name and type. The body is data (`dataTerm`).
const definitionForms = [
  [/^p\d+$/, /^List \(Nat × (?:HTy|RecRow|HRow|Term)\)$/],
  [/^t\d+$/, /^NT (?:HTy|RecRow|HRow|Term)$/],
  [/^f\d+$/, /^List \(Nat × VSort\)$/],
  [/^g\d+$/, /^List \(Nat × ESrc\)$/],
  [/^c\d+$/, /^List MObl$/], [/^pr$/, /^Problem$/], [/^P$/, /^Pkg$/],
  [/^(?:I|Icu)$/, /^Idx$/],
  [/^element$/, /^Problem × List MObl × Pkg$/]]
const joinForms = [[/^C$/, { test: type => type === elements }]]

const decided = ':= by decide +kernel'
const whole = (...parts) => new RegExp(`^${parts.join('')}$`, 'u')
const byDecide = ' := by decide \\+kernel'
// Each theorem, statement and proof together.
const elementTheorems = [
  whole('indexed : indexes P I = true', byDecide),
  whole('completes :\\s+idxBEq \\(completeI pr I\\) Icu = true', byDecide),
  whole('ok(\\d+) : chunkStatus \\(trieReader Icu\\) c\\1 =\\s+',
    '(?:some true|none)', byDecide),
  whole('w3 : W3 \\[element\\] :=\\s+',
    'w3_of_chunks \\(cs := \\[[c\\d, ]*\\]\\) indexed completes\\s+',
    '(?:\\(\\.(?:written|unread) ok\\d+ )*\\.nil\\)*')]
const joinTheorems = [
  whole('w3 : W3 C :=\\s+',
    '(?:w3_cons E\\d+\\.w3 \\(|w3_append Group\\d+\\.w3 \\()*w3_nil\\)*'),
  whole('size : C\\.length = \\d+', byDecide)]

// Names a data term may use: constructors, the few constants, and the
// definitions above.
const known = whole('(?:\\.[A-Za-z]\\w*|none|some|true|false',
  '|List\\.flatten|[ptfgc]\\d+|pr|P|E\\d+\\.element|Group\\d+\\.C)')
const dataTerm = body => {
  const check = tree => {
    if (tree[0] === 'term' && !known.test(tree[1]))
      throw new Error(`a term may not use ${tree[1]}`)
    tree.forEach(part => { if (Array.isArray(part)) check(part) })
  }
  check(parseTerm(body))
}

const definitionIn = (text, forms, space) => {
  const [, name, type, body] =
    /^(\w+) : ([^:]+?) :=\s([^]*)$/.exec(text) ?? []
  if (!forms.some(([names, types]) => names.test(name) && types.test(type)))
    throw new Error(`unexpected definition ${text.slice(0, 60)}`)
  if (space.definitions.has(name))
    throw new Error(`${name} is defined twice`)
  dataTerm(body)
  space.definitions.set(name, body)
}
const theoremIn = (text, forms, space) => {
  if (!forms.some(form => form.test(text)))
    throw new Error(`unexpected theorem ${text.slice(0, 60)}`)
  const name = text.slice(0, text.indexOf(' '))
  if (space.theorems.has(name)) throw new Error(`${name} is proved twice`)
  const cut = text.endsWith(decided) ? text.length - decided.length
    : text.indexOf(':=')
  space.theorems.set(name, { states: text.slice(name.length + 2, cut)
    .trim(), proof: text.slice(cut + 2).trim() })
}

const statementEnd = /\n(?=def |theorem |set_option |end |[^\s])/gu
// The next statement from `at`: up to a line that starts at the margin.
const statementAt = (text, at) => {
  statementEnd.lastIndex = at
  const found = statementEnd.exec(text)
  if (found === null) throw new Error('a namespace has no end')
  return text.slice(at, found.index)
}
const readSpace = (text, at, space, isElement) => {
  const definitions = isElement ? definitionForms : joinForms
  const theorems = isElement ? elementTheorems : joinTheorems
  let from = at
  for (;;) {
    if (text.startsWith('end ', from)) return from
    if (text.startsWith(deep, from)) from += deep.length
    const statement = statementAt(text, from)
    if (statement.startsWith('def '))
      definitionIn(statement.slice('def '.length), definitions, space)
    else if (statement.startsWith('theorem '))
      theoremIn(statement.slice('theorem '.length), theorems, space)
    else throw new Error(`unexpected text ${statement.slice(0, 60)}`)
    from += statement.length + 1
  }
}
const readFile = (text, spaces) => {
  const start = preamble.exec(text)
  if (start === null) throw new Error('unexpected imports or opening')
  let at = start[0].length
  while (at < text.length) {
    opening.lastIndex = at
    const found = opening.exec(text)
    if (found === null)
      throw new Error(`unexpected text ${text.slice(at, at + 60)}`)
    const [line, name] = found
    if (!spaces.has(name)) spaces.set(name,
      { definitions: new Map(), theorems: new Map() })
    at = readSpace(text, at + line.length, spaces.get(name),
      /\.E\d+$/.test(name))
    const close = `end ${name}\n`
    if (!text.startsWith(close, at)) throw new Error(`${name} is not closed`)
    at += close.length
    if (at < text.length && text[at] !== '\n')
      throw new Error('unexpected text between namespaces')
    at += 1
  }
}

/** The namespaces of the generated Lean `files` (`{ name, text }`): each
 * name's `definitions` (name to body text) and `theorems` (name to
 * `{ states, proof }`). Text in any other form is an error that names
 * the file. */
export const namespacesOf = files => {
  const spaces = new Map()
  for (const { name, text } of files) {
    try {
      readFile(text, spaces)
    } catch (error) {
      throw new Error(`${name}: ${error.message}`, { cause: error })
    }
  }
  return spaces
}
