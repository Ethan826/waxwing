// Reads the terms of the generated W3 modules back from their text, for
// the independent check (independent.mjs; lean-forms.mjs reads whole
// files). It knows the small part of Lean's
// syntax that data needs: definitions in namespaces, numbers, names,
// applications, lists, pairs, `⟨…⟩` and `++`. Anything else is an error.
// It imports nothing from the exporter.

const token = /\s*(\+\+|[()[\]⟨⟩,]|\.?[A-Za-z][\w.]*|\d+)/y
const tokensOf = text => {
  const found = []
  token.lastIndex = 0
  const end = text.trimEnd().length
  while (token.lastIndex < end) {
    const from = token.lastIndex
    const match = token.exec(text)
    if (match === null)
      throw new Error(`cannot read ${text.slice(from, from + 40)}`)
    found.push(match[1])
  }
  return found
}
const closers = { '(': ')', '[': ']', '⟨': '⟩' }
const kinds = { '(': 'pair', '[': 'list', '⟨': 'record' }

// Lean's numerals are exact and JavaScript's are not above 2^53, where two
// of Lean's numbers could read as one. Only a plain exact numeral is read.
const numeral = text => {
  const value = Number(text)
  if (!Number.isSafeInteger(value) || String(value) !== text)
    throw new Error(`the numeral ${text} is not plain and exact`)
  return value
}

/** A term's tree: `['number', n]`, `['list' | 'pair' | 'record', ...]`,
 * `['join', left, right]` for `++`, else `['term', name, ...arguments]`. */
export const parseTerm = text => {
  const tokens = tokensOf(text)
  let at = 0
  const sequence = close => {
    const items = []
    while (tokens[at] !== close) {
      if (items.length > 0 && tokens[at++] !== ',')
        throw new Error(`expected , or ${close}`)
      items.push(expression())
    }
    at += 1
    return items
  }
  const starts = one => one !== undefined && one !== ',' && one !== '++'
    && !Object.values(closers).includes(one)
  const atom = () => {
    const one = tokens[at++]
    if (!starts(one)) throw new Error(`a term cannot start with ${one}`)
    if (closers[one] !== undefined) {
      const items = sequence(closers[one])
      return one === '(' && items.length === 1 ? items[0]
        : [kinds[one], ...items]
    }
    return /^\d/.test(one) ? ['number', numeral(one)] : ['term', one]
  }
  const expression = () => {
    const head = atom()
    while (starts(tokens[at])) {
      if (head[0] !== 'term') throw new Error('only a name takes arguments')
      head.push(atom())
    }
    if (tokens[at] !== '++') return head
    at += 1
    return ['join', head, expression()]
  }
  const tree = expression()
  if (at !== tokens.length) throw new Error('text after a term')
  return tree
}

/** A definition's tree with every definition it names in the same
 * namespace put in its place, and joined lists made one list. */
export const resolved = ({ definitions }, name) => {
  const expand = tree => {
    const [kind, ...rest] = tree
    if (kind === 'number') return tree
    if (kind === 'join') {
      const [left, right] = rest.map(expand)
      if (left[0] !== 'list' || right[0] !== 'list')
        throw new Error('++ joins lists only')
      return ['list', ...left.slice(1), ...right.slice(1)]
    }
    if (kind !== 'term') return [kind, ...rest.map(expand)]
    const [head, ...given] = rest
    return given.length === 0 && definitions.has(head)
      ? expand(parseTerm(definitions.get(head)))
      : ['term', head, ...given.map(expand)]
  }
  if (!definitions.has(name)) throw new Error(`${name} is not defined`)
  return expand(parseTerm(definitions.get(name)))
}
