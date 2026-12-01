// Synthetic rows for Tranche 2 Task 13's gate (fixture-level), shaped as
// test/r0-t2-honest-report.mjs gives them, read by
// test/r0-t2-honest-gate.test.mjs and the gate's restored-defect probe
// (test/regression-r0-t2-honest.mjs). Each case returns the problems
// `gateProblems`, `admission` or the re-pin rule (`repin`) names; []
// means it holds.
import { admission, forcedTail, gateProblems, observe, pinOf, unjudged,
  unreadImages, unsupported } from './r0-t2-honest-gate.mjs';
import { repin } from './r0-t2-honest-repin.mjs';

export { admission };

// Refusals and read faults as the honest report writes them: JSON text
// in the named wire format (test/r0-wire.mjs, PIN001 step 2).
const wired = (wire, fields) => JSON.stringify({ [wire]: fields });
const limited = kind => wired('NotCertifiable',
  { at: { check: 0 }, limitation: { [kind]: {} } });
export const refusal = wired('RequirementUnjudged', { atom: { decl: 0 } });
export const forced = limited('ForcedTail');
export const forcedX = limited('ForcedTailX');
export const obligationFailed = wired('ObligationFailed', { at: {} });
const [u0, u1, u2] = unjudged;
const row = (at, fields = {}) => ({ at, read: 'package', i3: 'ok',
  validate: 'validated', certify: 'accepted', sameG0: false, ...fields });
const faulted = (at, read) => row(at, { read, i3: null, validate: null });
const refused = (at, refusal, certify = refusal, sameG0 = true) =>
  row(at, { validate: refusal, certify, sameG0 });

// One denominator: every approved fault, the three named
// RequirementUnjudged, the four admitted ForcedTail and three validated
// packages.
const baseRows = () => [
  ...Object.entries(unsupported).map(([at, kind]) =>
    faulted(at, wired('Declined', { kind }))),
  ...unreadImages.map(at => faulted(at, wired('UnreadImage',
    { variable: { FreshVar: {} } }))),
  ...unjudged.map(at => refused(at, refusal)),
  ...forcedTail.map(at => refused(at, forced, 'accepted', false)),
  row('v.wxw#a'), row('v.wxw#b'), row('v.wxw#c')];

const origins = rows => new Set(rows.map(entry =>
  entry.at.slice(0, entry.at.lastIndexOf('#'))));

const against = rows => gateProblems(pinOf(observe(baseRows())),
  observe(rows));

const admitted = (rows, explained = false) => admission(observe(rows),
  origins(baseRows()), explained);

// The re-pin rule from the base pin to `rows`' pin.
const repinned = (rows, options = {}) => {
  const pinned = { denominators: { d: pinOf(observe(baseRows())) },
    explanations: [{ explanation: 'earlier', covers: [] }] };
  return repin(pinned, { denominators: { d: pinOf(observe(rows)) } },
    { repin: true, ...options });
};

const replaced = (at, made) => baseRows().map(entry =>
  (entry.at === at ? made : entry));

export const gateCases = () => ({
  holds: () => against(baseRows()),
  extraRefusal: () => against(replaced('v.wxw#c',
    refused('v.wxw#c', refusal))),
  // A pinned refusal now validated: only the vanished entry differs.
  removedEntry: () => against(replaced(u0, row(u0))),
  // The count alone one below the floor (the lists unchanged).
  belowFloor: () => gateProblems(pinOf(observe(baseRows())),
    { ...observe(baseRows()), validated: 2 }),
  acceptedRefused: () => against(replaced('v.wxw#b',
    refused('v.wxw#b', forced, 'accepted', false))),
  admitted: () => admitted(baseRows()),
  malformed: () => admitted(replaced('v.wxw#a',
    row('v.wxw#a', { i3: wired('MissingKey', { key: {} }),
      validate: wired('Malformed', { reason: { MissingKey: { key: {} } } }),
      certify: 'accepted' }))),
  extraFault: () => admitted(replaced('v.wxw#a',
    faulted('v.wxw#a', wired('Unread', { variable: {} })))),
  // Ruling 6: an approved fault's text held in an array is no text.
  faultInArray: () => admitted(baseRows().map(entry =>
    (entry.at === unreadImages[0] ? { ...entry, read: [entry.read] }
      : entry))),
  // A fault, or a refusal and certify's verdict, that is JSON but not
  // text, and that a template could not convert: named, no throw.
  faultNotText: () => admitted(baseRows().map(entry =>
    (entry.at === unreadImages[0] ? { ...entry, read: { toString: null } }
      : entry))),
  refusalNotText: () => admitted(replaced(u2,
    refused(u2, { toString: null }))),
  missingFault: () => admitted(baseRows().filter(entry =>
    entry.at !== unreadImages[0])),
  // A named declaration refused otherwise than certify: three refusals
  // still, so only the refusal itself is named.
  otherRefusal: () => admitted(replaced(u2,
    refused(u2, obligationFailed, 'accepted', false))),
  differentG0: () => admitted(replaced(u0,
    refused(u0, refusal, refusal, false))),
  fourUnjudged: () => admitted([...baseRows(),
    refused('w.wxw#a', refusal)]),
  // A named refusal now validated: a disappearance, admitted only
  // when explained.
  vanishedRefusal: () => admitted(replaced(u1, row(u1))),
  explainedVanish: () => admitted(replaced(u1, row(u1)), true),
  // A new (b) entry with G0's own refusal, three in all: refused.
  newRefusal: () => admitted(replaced(u2, row(u2)).map(entry =>
    (entry.at === 'v.wxw#a' ? refused('v.wxw#a', refusal) : entry)), true),
  // The admitted ForcedTail refusals (§18.157): a fifth, one missing,
  // one refused otherwise, one certify refuses.
  fifthForced: () => against(replaced('v.wxw#c',
    refused('v.wxw#c', forced, 'accepted', false))),
  fifthAdmitted: () => admitted(replaced('v.wxw#c',
    refused('v.wxw#c', forced, 'accepted', false))),
  forcedMissing: () => against(replaced(forcedTail[1],
    row(forcedTail[1]))),
  forcedMissingAdmitted: () => admitted(replaced(forcedTail[1],
    row(forcedTail[1]))),
  forcedChanged: () => against(replaced(forcedTail[2],
    refused(forcedTail[2], obligationFailed, 'accepted', false))),
  forcedCertifyRefuses: () => admitted(replaced(forcedTail[3],
    refused(forcedTail[3], forced, refusal, false))),
  // A refusal whose constructor only starts with ForcedTail's name is
  // not ForcedTail (final review B-M3).
  forcedSuffix: () => admitted(replaced(forcedTail[0],
    refused(forcedTail[0], forcedX, 'accepted', false))),
  // One declaration's row twice, in place of another validated row, so
  // the counts are unchanged (final review B-M6).
  repeatedAt: () => against(replaced('v.wxw#c', row('v.wxw#b'))),
  repeatedAdmitted: () => admitted(replaced('v.wxw#c', row('v.wxw#b'))),
  // The re-pin rule.
  repinHolds: () => repinned(baseRows()).problems,
  repinKeeps: () => repinned(replaced(u1, row(u1)),
    { explanation: 'why' }).pin.explanations,
  withoutRepin: () => repinned(baseRows(), { repin: false }).problems,
  repinVanish: () => repinned(replaced(u1, row(u1))).problems,
  repinLowered: () => repinned(replaced('v.wxw#a',
    refused('v.wxw#a', refusal))).problems,
  // §18.157: an explanation never permits a lower floor or candidate
  // count. A validated package refused lowers the floor; an approved
  // fault gone with its declaration lowers the candidates only.
  explainedFloor: () => repinned(replaced('v.wxw#a',
    refused('v.wxw#a', refusal)), { explanation: 'why' }).problems,
  explainedCandidates: () => repinned(baseRows().filter(entry =>
    entry.at !== unreadImages[0]), { explanation: 'why' }).problems,
  // An equal or higher floor and count, explained: accepted.
  explainedEqual: () => repinned(baseRows(),
    { explanation: 'why' }).problems,
  explainedHigher: () => repinned([...baseRows(), row('v.wxw#d')],
    { explanation: 'why' }).problems,
  // The new pin without the old pin's denominator, unexplained and
  // explained: refused both ways.
  repinDropped: () => repin({ denominators: { d: pinOf(observe(
    baseRows())) } }, { denominators: {} }, { repin: true }).problems,
  repinDroppedExplained: () => repin({ denominators: { d: pinOf(observe(
    baseRows())) } }, { denominators: {} },
  { repin: true, explanation: 'why' }).problems,
  repinMissing: () => repin({ denominators: {} },
    { denominators: { d: pinOf(observe(baseRows())) } },
    { repin: true }).problems
});
