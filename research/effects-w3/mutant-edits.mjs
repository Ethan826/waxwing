// The faults mutants.mjs plants, as edits of the generated text, and the
// known records two of them need on the compiler's side.
import { compiledTree } from './compiled-tree.mjs'

/** The corpus names of the three elements, in corpus order, and their
 * Lean names in that order. */
export const subjects = ['examples/functions.wxw#map',
  'examples/records.wxw#leader', 'examples/services.wxw#main']
const [rows, records, services] = ['E0', 'E1', 'E2']

/** `text` with the first `from` made `to`; its absence is an error. */
export const edited = (text, from, to) => {
  if (!text.includes(from)) throw new Error(`mutant: no ${from}`)
  return text.replace(from, () => to)
}
const nextStatement = /\n(?:def|theorem|set_option|end) /g
/** Changes the text of `name`'s definition in the namespace `space`. */
export const inDefinition = (text, space, name, change) => {
  const start = text.indexOf(`def ${name} :`,
    text.indexOf(`namespace Effects.W3.${space}\n`))
  nextStatement.lastIndex = start
  const end = nextStatement.exec(text).index
  const body = text.slice(start, end)
  const next = change(body)
  if (start < 0 || next === body) throw new Error(`mutant: ${name} kept`)
  return text.slice(0, start) + next + text.slice(end)
}
const bodyOf = (text, space, name) => {
  let found = ''
  inDefinition(text, space, name, body => { found = body; return '' })
  return found
}

// Puts `replacement` in place of `space`'s first obligation.
const obligationIn = (space, replacement) => text =>
  inDefinition(text, space, 'c0', body =>
    body.replace(/:= \[[^\n]*/, `:= [${replacement}`))
/** Puts `replacement` in place of the `records` element's first. */
export const firstObligation = replacement =>
  obligationIn(records, replacement)
/** Changes the first text image of a trie of `records`. */
export const changedImage = name => text => inDefinition(text, records, name,
  body => edited(body, '(some (.base .text))', '(some (.base .bool))'))
/** Exchanges the packages of `records` and `services`, indices included. */
export const swappedPackages = text => ['P', 'I', 'Icu'].reduce(
  (now, name) => {
    const [left, right] = [records, services].map(space =>
      bodyOf(text, space, name))
    return inDefinition(inDefinition(now, records, name, () => right), services,
      name, () => left)
  }, text)

// The first binding of `body`'s first list, brackets matched.
const firstBinding = body => {
  const start = body.indexOf('⟨[(') + 2
  let depth = 0
  for (let at = start; at < body.length; at += 1) {
    if (body[at] === '(') depth += 1
    if (body[at] === ')') depth -= 1
    if (depth === 0) return body.slice(start, at + 1)
  }
  throw new Error('mutant: no binding')
}
/** Repeats the `records` element's first type binding. */
export const repeatedTypeKey = text => inDefinition(text, records, 'P', body =>
  edited(body, '⟨[(', `⟨[${firstBinding(body)}, (`))
/** Repeats the `services` element's first mark binding. */
export const repeatedMarkKey = text => inDefinition(text, services, 'P', body =>
  edited(body, '[(0, .', `[${/\(0, \.\w+\)/.exec(body)[0]}, (0, .`))

// The label `a` holds an arrow that uses the console on the left and one
// that does not on the right; the right has a further label `b`. With labels in
// String order the model compares the two arrows and says no; with the
// numbers reversed it compares the left arrow with `b` and says yes.
const arrow = labels => `(.arrow (.base .int) ⟨[${labels}], none⟩ `
  + '(.base .int))'
const twoRecords = (a, b) => `.equal (.record [(${a}, `
  + `${arrow('⟨.console, [], (.written .n)⟩')})] []) `
  + `(.record [(${a}, ${arrow('')}), (${b}, (.base .int))] []),`
export const inOrder = obligationIn(services, twoRecords(0, 1))
export const reversed = obligationIn(services, twoRecords(1, 0))
const term = (head, ...given) => ['term', head, ...given]
const int = term('.base', term('.int'))
const arrowTree = (...labels) => term('.arrow', int, ['record',
  ['list', ...labels], term('none')], int)
const field = (label, type) => ['pair', ['name', 'label', label, label],
  type]
const recordTree = (...fields) => term('.record', ['list', ...fields],
  ['list'])
const twoRecordsTree = term('.equal', recordTree(field('a', arrowTree(
  ['record', term('.console'), ['list'], term('.written', term('.n'))]))),
recordTree(field('a', arrowTree()), field('b', int)))

const withFirst = (at, obligation) => found => {
  const tree = compiledTree(found)
  if (found.at === at) tree[2][1] = obligation
  return tree
}
/** The compiler's side when the obligation is `inOrder`'s. */
export const recordsTree = withFirst(subjects[2], twoRecordsTree)
/** The compiler's side when the obligation has no reading. */
export const unsupportedTree = withFirst(subjects[2],
  term('.unsupported'))

/** The `services` element's first chunk left unread; `name` is its
 * theorem's name. */
export const unreadChunk = name => text => {
  const start = text.indexOf(`namespace Effects.W3.${services}\n`)
  const changed = obligationIn(services, '.unsupported,')(text).slice(start)
  return text.slice(0, start) + edited(edited(edited(changed,
    'theorem ok0 ', `theorem ${name} `), 'some true := by',
  'none := by'), '.written ok0', `.unread ${name}`)
}

// In examples/functions.wxw#map (`rows`) fresh variable 3 is a rigid row, the
// third effect image of a trie's text. It becomes a hole everywhere, and
// a call's target becomes it, while the call's source stays rigid.
const rigidRow = '⟨[], (.rigid 2)⟩'
const holeRow = '⟨[], (.hole 0)⟩'
const variableThree = 2
const trieHole = body => {
  const parts = body.split(rigidRow)
  return parts.slice(0, variableThree + 1).join(rigidRow) + holeRow
    + parts.slice(variableThree + 1).join(rigidRow)
}
export const rigidToHole = text => ['I', 'Icu'].reduce((now, name) =>
  inDefinition(now, rows, name, trieHole), inDefinition(inDefinition(text,
  rows, 'P', body => edited(body, `(3, ${rigidRow})`, `(3, ${holeRow})`)),
rows, 'c0', body => edited(body, '⟨[], (some (.rigid 2))⟩',
  '⟨[], (some (.fresh 3))⟩')))
