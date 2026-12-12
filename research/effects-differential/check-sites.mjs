// The `check` call sites of one compiled checked module, found on its
// syntax tree (acorn, already a dependency), so strings and comments
// are never read as code. A site is a call of Effects.Handler's `check`
// with one argument: `check(X)` inside Handler,
// `Features_Check_Strategy_Effects_Handler.check(X)` elsewhere. Any
// other reference to `check` (an alias, a computed member, `check`
// passed as a value) throws, since its calls would be missed; inside
// Handler its own declaration and export are allowed.
// A site's key is its module, the top-level declaration holding it, its
// argument text (compiled.mjs `normalized`) and its ordinal among the
// declaration's sites with the same argument text, from 1 in source
// order.
import { parse } from 'acorn'
import { declarationAt, declarationsOf, normalized } from './compiled.mjs'

const handlerName = 'Features_Check_Strategy_Effects_Handler'
const isNode = value => typeof value?.type === 'string'
const childrenOf = node => Object.values(node).flatMap(value =>
  Array.isArray(value) ? value.filter(isNode) : isNode(value) ? [value]
    : [])

const memberName = node => node.computed
  ? node.property.type === 'Literal' ? node.property.value : null
  : node.property.name
const isReference = (node, inHandler) => inHandler
  ? node.type === 'Identifier' && node.name === 'check'
  : node.type === 'MemberExpression' && node.object.type === 'Identifier'
    && node.object.name === handlerName && memberName(node) === 'check'

const allowed = (node, parent) => parent.type === 'VariableDeclarator'
  && parent.id === node || parent.type === 'ExportSpecifier'
  || parent.type === 'MemberExpression' && parent.property === node
    && !parent.computed || parent.type === 'Property'
    && parent.key === node && !parent.computed

/** The module's sites: { key, start, end, argument, literal }, where
 * [start, end) is the argument's text and `literal` its Boolean value
 * when it is `true` or `false`, else null. */
export const sitesOf = (short, text) => {
  const inHandler = short === 'Handler'
  const declarations = declarationsOf(text)
  const sites = []
  const visit = (node, parent) => {
    if (isReference(node, inHandler)) {
      const called = parent?.type === 'CallExpression'
        && parent.callee === node && parent.arguments.length === 1
      if (!called && !(inHandler && allowed(node, parent)))
        throw new Error(`check-sites: ${short} refers to check other than `
          + `by a call, at offset ${node.start}`)
      if (called) sites.push(parent.arguments[0])
      if (called || !inHandler) return
    }
    childrenOf(node).forEach(child => visit(child, node))
  }
  visit(parse(text, { ecmaVersion: 'latest', sourceType: 'module' }), null)
  const seen = new Map()
  return sites.sort((left, right) => left.start - right.start)
    .map(argument => {
      const [, , name] = declarationAt(declarations, argument.start,
        text.length)
      const base = `${short}.${name}: ${normalized(text.slice(
        argument.start, argument.end))}`
      seen.set(base, (seen.get(base) ?? 0) + 1)
      return { key: `${base} #${seen.get(base)}`, start: argument.start,
        end: argument.end, argument: text.slice(argument.start,
          argument.end), literal: argument.type === 'Literal'
          && typeof argument.value === 'boolean' ? argument.value : null }
    })
}
