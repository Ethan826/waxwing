// Must-fail cases for the A2 activation gate (test/r0-t2-activation-
// gate.mjs), shared by test/r0-t2-activation-gate.test.mjs and the
// regression probe (test/regression-r0-t2-activation.mjs). Each case
// changes one thing in the synthetic evidence of
// test/r0-t2-activation-gate-met.mjs and names the criteria it must
// leave unmet (none for a case that must hold); every other criterion
// must stay met. `gateCases()` gives, per case, the ids `evaluate` finds
// unmet.
import { evaluate, unmet } from './r0-t2-activation-gate.mjs';
import { declined, limited, lossesOf, met, obligationFailed, statements,
  unjudgedOf, verdictsOf } from './r0-t2-activation-gate-met.mjs';
import { laterChanges } from './r0-t2-activation-gate-losses.mjs';

const loader = evidence => evidence.pin.denominators['corpus loader'];

// The corpus loader's candidates and floor both one lower: the counts
// still balance, so only §18.157's figures can see it (review I3).
const lowered = evidence => {
  loader(evidence).candidates = 2822;
  loader(evidence).floor = 2804;
};

const status = evidence => evidence.status;
const repinned = cite => evidence => {
  lowered(evidence);
  status(evidence).repin = cite; };

// A change to the pin's lists, with the verdict and loss files written
// again for the changed pin, so only the check the case aims at sees it.
const listsChanged = change => evidence => {
  change(evidence);
  evidence.verdicts = verdictsOf(evidence.pin);
  evidence.losses = lossesOf(evidence.verdicts, evidence.census);
};

// The gap-verdict entries of one list, both denominators.
const verdicts = (evidence, list) => Object.values(
  evidence.verdicts.denominators).flat()
  .filter(entry => entry.list === list);

// The effect pin's read fault the corpus loader lacks.
const effectOnly = evidence =>
  evidence.pin.denominators['effect pin'].faults[11].at;

// Today's `certify` refusing an entry, its loss marked to agree.
const refused = entry => {
  entry.certify = unjudgedOf({});
  entry.loss = 'no'; };

// Each case: [criteria left unmet, the change].
const changes = {
  pinMissing: [[1, 2], evidence => { evidence.pin = null; }],
  pinUncited: [[1], evidence => { evidence.pin.ruling = '§18.155'; }],
  pinLowered: [[1], lowered],
  pinLoweredRepinned: [[], repinned('§18.304')],
  // §18.150 names the lowered figures; only its number is too early.
  repinEarly: [[1], repinned('§18.150')],
  repinPartNumber: [[1], repinned('§18.305')],
  repinOtherDenominator: [[1], repinned('§18.306')],
  pinCitesLonger: [[1], evidence => {
    evidence.pin.ruling = 'dossier §18.155 (7), §18.1570'; }],
  explanationsNotList: [[1], evidence => {
    evidence.pin.explanations = 'none'; }],
  fifthForced: [[1, 2], listsChanged(evidence => {
    loader(evidence).forcedTail[0].at = 'examples/other.wxw#main'; })],
  forcedOtherClass: [[1, 2], listsChanged(evidence => {
    loader(evidence).forcedTail[0].refusal = limited('RigidExact'); })],
  // A constructor name that only starts with ForcedTail's (review B-M3).
  forcedSuffix: [[1, 2], listsChanged(evidence => {
    loader(evidence).forcedTail[0].refusal = limited('ForcedTailX'); })],
  // Not text, and `String` would throw on it (review round 3, F2).
  forcedNotText: [[1, 2], listsChanged(evidence => {
    loader(evidence).forcedTail[0].refusal = { toString: null }; })],
  otherRefusal: [[1, 2], listsChanged(evidence => {
    loader(evidence).refusals[0].refusal = obligationFailed; })],
  unruledFault: [[2], listsChanged(evidence => {
    loader(evidence).faults[0].fault = declined({ PositionApart: {} }); })],
  // Ruling 6: a fault's text held in an array is no text, pin or file.
  faultInArray: [[2], listsChanged(evidence => {
    const [entry] = loader(evidence).faults;
    entry.fault = [entry.fault]; })],
  verdictPinnedArray: [[2], evidence => {
    const [entry] = verdicts(evidence, 'faults');
    entry.pinned = [entry.pinned]; }],
  // One more named fault than the count allows, figures unchanged.
  uncounted: [[2], listsChanged(evidence => {
    loader(evidence).faults.push(evidence.pin.denominators['effect pin']
      .faults[11]); })],
  denominatorMissing: [[1, 2], evidence => {
    delete evidence.pin.denominators['effect pin']; }],
  unreadable: [[2], evidence => { loader(evidence).faults.push(null); }],
  lossUnruled: [[2], evidence => {
    status(evidence).losses.forcedTail = null; }],
  lossEarly: [[2], evidence => {
    status(evidence).losses.faults = '§18.155'; }],
  lossesAbsent: [[2], evidence => { delete status(evidence).losses; }],
  // §18.159 criterion 2: an existing refusal needs no loss ruling, and
  // the verdict file is the evidence for it.
  refusalUnruled: [[], evidence => {
    status(evidence).losses.refusals = null; }],
  // Read faults today's `certify` refuses: no loss, no ruling needed.
  faultsRefusedUnruled: [[], evidence => {
    verdicts(evidence, 'faults').forEach(refused);
    status(evidence).losses.faults = null; }],
  // A ForcedTail relabelled refused, certify and loss agreeing: the pin
  // admitted each ForcedTail only where certify accepts.
  forcedRelabelled: [[2], evidence => {
    verdicts(evidence, 'forcedTail').forEach(refused);
    status(evidence).losses.forcedTail = null; }],
  // A certify verdict certify cannot give is not a refusal.
  certifyUnrecognised: [[2], evidence => {
    verdicts(evidence, 'faults').forEach(entry => {
      entry.certify = 'acceptd';
      entry.loss = 'no'; });
    status(evidence).losses.faults = null; }],
  verdictsMissing: [[2], evidence => {
    evidence.verdicts = null;
    status(evidence).losses.refusals = null; }],
  verdictsOtherPin: [[2], evidence => {
    evidence.verdicts.pin = 'test/fixtures/r0/other.json'; }],
  // A loss marked as an existing refusal: `certify` accepts it.
  lossMarkedRefusal: [[2], evidence => {
    verdicts(evidence, 'forcedTail').forEach(entry => {
      entry.loss = 'no'; });
    status(evidence).losses.forcedTail = null; }],
  refusalMarkedLoss: [[2], evidence => {
    verdicts(evidence, 'refusals')[0].loss = 'yes'; }],
  // A RequirementUnjudged recorded as accepted: the pin fixes certify's
  // refusal for it, so the file no longer backs the pin (before the
  // cross-check it failed as a loss without a ruling).
  refusalLossUnruled: [[2], evidence => {
    verdicts(evidence, 'refusals').forEach(entry => {
      entry.certify = 'accepted';
      entry.loss = 'yes'; });
    status(evidence).losses.refusals = null; }],
  // One loss, on the effect pin only (its extra read fault).
  effectPinLoss: [[2], evidence => {
    verdicts(evidence, 'faults').filter(entry =>
      entry.at !== effectOnly(evidence)).forEach(refused);
    status(evidence).losses.faults = null; }],
  // The verdict file disagreeing with the pin: a pinned refusal's text,
  // an entry it lacks, an entry the pin lacks.
  verdictsStale: [[2], evidence => {
    loader(evidence).refusals[0].refusal = unjudgedOf({ x: 1 }); }],
  verdictLacks: [[2], evidence => {
    evidence.verdicts.denominators['corpus loader'].pop(); }],
  verdictExtra: [[2], evidence => {
    evidence.verdicts.denominators['corpus loader'].push({
      ...verdicts(evidence, 'faults').find(entry =>
        entry.at === effectOnly(evidence)) }); }],
  verdictNoReason: [[2], evidence => {
    delete verdicts(evidence, 'faults')[0].reason; }],
  statusMissing: [[2, 3, 4, 5, 6, 7], evidence => {
    evidence.status = null; }],
  c6Unruled: [[3], evidence => { status(evidence).c6 = null; }],
  c6Absent: [[3], evidence => { delete status(evidence).c6; }],
  c6NoSection: [[3], evidence => { status(evidence).c6 = '§18.999'; }],
  c6WrongSection: [[3], evidence => { status(evidence).c6 = '§18.301'; }],
  c6Early: [[3], evidence => { status(evidence).c6 = '§18.150'; }],
  // Only `### 18.1580` exists: a later number whose heading is absent.
  c6Prefix: [[3], evidence => { status(evidence).c6 = '§18.158'; }],
  landedNull: [[4], evidence => {
    status(evidence).landed['R034 (10)'] = null; }],
  // One row carrying both tags, recorded for both items.
  landedSame: [[4], evidence => {
    status(evidence).landed['R034 (2)'] = 'r0-r034-2-r034-10';
    status(evidence).landed['R034 (10)'] = 'r0-r034-2-r034-10'; }],
  landedUnrelated: [[4], evidence => {
    status(evidence).landed['R034 (2)'] = 'r0-a2-defect-block'; }],
  rowUnknown: [[4], evidence => {
    evidence.rows.delete('r0-a2-r034-2-merge'); }],
  // §18.161 (5): R036 (1)-(3) and T6, each missing, then a wrong tag
  // (`r036-10` is not `r036-1`), a shared row and an unregistered one.
  landedR036x1Null: [[4], evidence => {
    status(evidence).landed['R036 (1)'] = null; }],
  landedR036x2Absent: [[4], evidence => {
    delete status(evidence).landed['R036 (2)']; }],
  landedR036x3Null: [[4], evidence => {
    status(evidence).landed['R036 (3)'] = null; }],
  landedT6Null: [[4], evidence => { status(evidence).landed.T6 = null; }],
  landedWrongTag: [[4], evidence => {
    status(evidence).landed['R036 (1)'] = 'r0-t2-r036-10-x'; }],
  // A row carrying both tags, recorded for both items (not the first
  // two, so a check of the R034 pair alone misses it).
  landedSharedLater: [[4], evidence => {
    status(evidence).landed['R036 (2)'] = 'r0-t2-r036-2-r036-3';
    status(evidence).landed['R036 (3)'] = 'r0-t2-r036-2-r036-3'; }],
  t6Unregistered: [[4], evidence => {
    status(evidence).landed.T6 = 'r0-t6-unregistered'; }],
  comparisonNotRun: [[5], evidence => { status(evidence).comparison = null; }],
  comparisonFile: [[5], evidence => { delete evidence.files['cmp.json']; }],
  comparisonPartial: [[5], evidence => {
    delete evidence.files['cmp.json'].shadow; }],
  perfUnruled: [[6], evidence => {
    status(evidence).performance.ruling = null; }],
  perfEarly: [[6], evidence => {
    status(evidence).performance.ruling = '§18.150'; }],
  overBudget: [[6], evidence => {
    evidence.files['perf.json'].readBack.peakMemory.measured = 3; }],
  overOwnBudget: [[6], evidence => {
    evidence.files['perf.json'].readBack.peakMemory =
      { budget: 100, measured: 3 }; }],
  negativeMeasured: [[6], evidence => {
    evidence.files['perf.json'].validator.compileTime.measured = -1; }],
  measuredNotNumber: [[6], evidence => {
    evidence.files['perf.json'].validator.compileTime.measured = '1'; }],
  budgetMissing: [[6], evidence => {
    status(evidence).performance.budget = null; }],
  validatorApart: [[6], evidence => {
    delete evidence.files['perf.json'].validator; }],
  perfUnmeasured: [[6], evidence => {
    status(evidence).performance.measurement = null; }],
  routingUnruled: [[7], evidence => { status(evidence).routing = null; }],
  routingEarly: [[7], evidence => { status(evidence).routing = '§18.150'; }],
  routingUncited: [[7], evidence => {
    evidence.statements = statements.replace('§18.301', ''); }],
  routingPrefix: [[7], evidence => {
    evidence.statements = statements.replace('§18.301', '§18.3015'); }],
  u6Missing: [[7], evidence => {
    evidence.statements = statements.replace('| U6 ', '| U9 '); }],
  u4OutsideTable: [[7], evidence => {
    evidence.statements = statements
      .replace('| U4 | §11 | unresolved | no | yes |\n', '')
      .replace('## 7a. Trace', '## 7a. Trace\n| U4 | §11 | x | no | y |'); }],
  ...laterChanges
};

export const expected = Object.fromEntries(Object.entries(changes)
  .map(([name, [ids]]) => [name, ids]));

const changed = change => {
  const evidence = met();
  change(evidence);
  return unmet(evaluate(evidence));
};

export const gateCases = () => ({
  met: unmet(evaluate(met())),
  ...Object.fromEntries(Object.entries(changes)
    .map(([name, [, change]]) => [name, changed(change)]))
});

// The cases whose unmet criteria differ from those expected, the met
// body of evidence included (it must leave none unmet).
export const wrongCases = () => {
  const found = gateCases();
  return [...(found.met.length === 0 ? [] : ['met']),
    ...Object.keys(expected).filter(name =>
      JSON.stringify(found[name]) !== JSON.stringify(expected[name]))];
};
