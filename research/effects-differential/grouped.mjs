// Rows.purs `grouped`'s answer, read through wire arms: the Maybe, the
// tuple and the tail through test/r0-wire.mjs `readerOf`, and each
// group's label key (Domain.Row `LabelKey`) through `readerOver`, never
// by class name or field position. The shared arm tables list no arms
// for `LabelKey` or `TypeHead`, so they are written here, over the same
// build's classes; `EffectRef`'s are the shared ones
// (test/r0-wire-recorded.mjs). A key comes back as a neutral
// description:
//   key   { effect: 0 | 'Console' | 'Fail' } | { fail: head }
//   head  'Int' | 'Bool' | 'Unit' | 'Text' | { data: n }
// A record head (`HeadRecord`) is outside the model (X6) and throws.
import { readerOf, readerOver } from '../../test/r0-wire.mjs'
import { recordedArms } from '../../test/r0-wire-recorded.mjs'
import { load } from './purescript.mjs'

const Row = await load('Domain.Row')
const none = []
const wire = await readerOf(load)
const keys = readerOver({
  'Row.LabelKey': [[Row.EffectKey, 'EffectKey', ['effect']],
    [Row.FailKey, 'FailKey', ['head']]],
  'Row.TypeHead': [[Row.HeadInt, 'HeadInt', none],
    [Row.HeadBool, 'HeadBool', none], [Row.HeadUnit, 'HeadUnit', none],
    [Row.HeadText, 'HeadText', none], [Row.HeadData, 'HeadData', ['owner']],
    [Row.HeadRecord, 'HeadRecord', ['labels']]],
  'Row.EffectRef': (await recordedArms(load))['Row.EffectRef']
})

const effectRead = ref => ({
  UserEffect: () => keys.fieldOf(ref, 'effect'),
  FailEffect: () => 'Fail',
  ConsoleEffect: () => 'Console' })[keys.nameOf(ref)]()

const bases = { HeadInt: 'Int', HeadBool: 'Bool', HeadUnit: 'Unit',
  HeadText: 'Text' }
const headRead = head => {
  const name = keys.nameOf(head)
  if (name in bases) return bases[name]
  if (name === 'HeadData') return { data: keys.fieldOf(head, 'owner') }
  throw new Error(`grouped: ${name} is outside the model (X6)`)
}

const keyRead = key => keys.nameOf(key) === 'EffectKey'
  ? { effect: effectRead(keys.fieldOf(key, 'effect')) }
  : { fail: headRead(keys.fieldOf(key, 'head')) }

const indexIn = labels => label => labels.indexOf(label)
const groupOf = labels => pair => ({
  key: keyRead(wire.fieldOf(pair, 'first')),
  positions: wire.fieldOf(pair, 'second').map(indexIn(labels)) })
const tailRead = tail => wire.nameOf(tail) === 'Nothing' ? null
  : wire.fieldOf(wire.fieldOf(tail, 'value'), 'variable')

/** `grouped`'s answer: `null` for `Nothing`, else each key with its
 * labels' positions (in the code's key order) and the tail. */
export const groupsOf = (labels, found) => {
  if (wire.nameOf(found) === 'Nothing') return null
  const form = wire.fieldOf(found, 'value')
  return { groups: form.keyed.map(groupOf(labels)),
    tail: tailRead(form.tail) }
}
