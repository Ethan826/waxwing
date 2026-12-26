// The W3 exporter's reader of compiled values (test/r0-wire.mjs, PIN002):
// every constructed value is named through a wire arm, never by its
// JavaScript class name or field position. The shared arms cover the
// recorded problem's types; the effect package's `PTy` and `Term`
// (src/Domain/Verdict/EffectPackage/Types.purs) have no shared arm, so
// they are listed here in the same form, [class, wire name, field
// names], every constructor in declaration order.
import { load } from '../../test/r0-generate-support.mjs'
import { effectsEncoder, readerOver, wireText } from '../../test/r0-wire.mjs'
import { none } from '../../test/r0-wire-fields.mjs'
import { armsOf, mapReader, namedStep, rootAt }
  from '../../test/r0-wire-table.mjs'

const Types = await load('Domain.Verdict.EffectPackage.Types')

/** The arms of the package's types and marks terms. */
export const packageArms = {
  'Package.PTy': [[Types.PBase, 'PBase', ['base']],
    [Types.PVar, 'PVar', ['variable']],
    [Types.PArrow, 'PArrow', ['parameter', 'row', 'result']],
    [Types.PRecord, 'PRecord', ['row']],
    [Types.PData, 'PData', ['type', 'arguments', 'rows']],
    [Types.PHandler, 'PHandler', ['label', 'rows']]],
  'Package.Term': [[Types.TermN, 'TermN', none],
    [Types.TermM, 'TermM', none], [Types.TermJ, 'TermJ', ['marks']]]
}

// The shared arms the exporter reads, by type.
const sharedTypes = ['Either', 'Maybe', 'Tuple', 'Effect.EVar',
  'Effect.Position', 'Effect.SiteKind', 'Effect.UnsupportedKind',
  'Effect.Fixed', 'Effect.MarkRef', 'Effect.MTy', 'Effect.Obligation',
  'Atom.Var', 'Atom.Base', 'Atom.VarSort', 'Row.EffectRef',
  'Package.PTail', 'Fault.ReadFault']
const shared = await armsOf(load)

/** `{ read, nameOf, fieldOf }` over the shared and package arms. */
export const reader = readerOver({ ...Object.fromEntries(sharedTypes.map(
  type => [type, shared[type]])), ...packageArms })

const maps = await mapReader(load, namedStep)
/** A Data.Map's [key, value] pairs, ascending by key; a Data.Set (a
 * Map to Unit at runtime) gives its members as keys. */
export const pairsOf = map => maps.pairsOf(map, rootAt('map'))

const encode = await effectsEncoder(load)
/** A recorded variable's, effect variable's or position's identity as
 * text: its named wire form (two values have one text exactly when
 * they are structurally equal). */
export const identityOf = value => wireText(encode(value, 'identity'))
