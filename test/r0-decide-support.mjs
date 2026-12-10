// Support for Task 4.1's `decide` tests: the sources they record, and
// `describe`, which names a `decide` result's constructors as T-R0a §3
// writes them (`Unresolved Inference NoAcceptedCertificate`,
// `CheckFailed ClaimsComplete Unsatisfied`), so a test compares text.
import { load } from './r0-generate-support.mjs';
import { readerOf } from './r0-wire.mjs';

const main = 'fn main(): Int = 0;\n';
export const sources = {
  main,
  // E7's `eq Bool Int`: a refutable atom.
  clash: `fn f(): Int = 1 + true;\n${main}`,
  // A `DataApplication` marker beside the same atom (test/r0-markers).
  // `Box` holds a function (`Hold`), so it stays outside Scope A's
  // boundary (dossier §18.198) and keeps its marker.
  boxed: `type Box(a) = Box(a) | Hold(Unit -> Unit);\n`
    + `fn f(): Int = { let b = Box(1);`
    + ` 1 + true };\n${main}`,
  // `D` holds `lacks r a`.
  lacking: `fn f(p: { ...r }): Int where r lacks { a } = 1;\n${main}`,
  // FX032 (findings' gate probe P6): `Op.op`'s own `with` row is kept as
  // data, so `g`'s problem records an `Unsupported` operation.
  fx032: 'effect State(s) { fn get(): s; fn put(value: s): Unit; };\n'
    + 'effect Op { fn op(): Int with State({ x: Int }); };\n'
    + `fn g(): Int with Op = Op.op();\n${main}`
};

// BACKLOG PIN002 (Waxwing-10): the names are the wire arms'
// (test/r0-wire.mjs `readerOf`), equal to today's constructor names, and
// each field is read by its arm's name, never by position. The arms
// match by class, so `describer(load)` reads the values of the build
// `load` reads; `describe`, `describeDecision` and `verdictClass` below
// read the healthy output/ (test/r0-generate-support.mjs).
export const describer = async load => {
  const { nameOf: named, fieldOf: field } = await readerOf(load);

  // An `UnsupportedKind`: `OperationWithRow` names its effect and
  // operation.
  const operation = kind => (named(kind) === 'OperationWithRow'
    ? `${named(kind)} ${field(kind, 'effect')} ${field(kind, 'operation')}`
    : named(kind));

  const unsupport = value => {
    switch (named(value)) {
    case 'Outside': return `Outside ${named(field(value, 'kind'))}`;
    case 'EffectsUnchecked': return `EffectsUnchecked [${field(value,
      'kinds').map(operation).join(', ')}]`;
    // A2: the defect's provenance kind and the limitation (spec §6).
    case 'RecordDefective':
      return `RecordDefective ${named(field(value, 'provenance'))}`;
    case 'EffectLimit':
      return `EffectLimit ${named(field(value, 'limitation'))}`;
    // The read fault's name kept (R038 (1)).
    case 'EffectsUnread': return `EffectsUnread ${field(value, 'fault')}`;
    default: return named(value);
    }
  };

  const limit = at => `${named(at.limit)}@${({ InBody: 'body' })[
    named(at.site.root)] ?? named(at.site.root)}`;

  const reasons = {
    Inference: failure => `Inference ${named(failure)}`,
    Unsupported: all => `Unsupported ${all.map(unsupport).join(', ')}`,
    Limit: all => `Limit ${all.map(limit).join(', ')}`
  };
  const reasonField = { Inference: 'failure', Unsupported: 'reasons',
    Limit: 'limits' };

  const verdict = value => {
    switch (named(value)) {
    case 'Solved': return 'Solved';
    case 'Contradiction':
      return `Contradiction ${named(field(value, 'evidence'))}`;
    case 'Unresolved': {
      const { reason } = field(value, 'unresolved');
      return `Unresolved ${reasons[named(reason)](field(reason,
        reasonField[named(reason)]))}`;
    }
    }
    throw new Error(`unknown verdict ${named(value)}`);
  };

  const end = value => named(value) === 'NoCounterInstance'
    ? `NoCounterInstance ${named(field(value, 'end'))}` : named(value);

  const attempts = {
    Declined: value => `Declined ${unsupport(field(value, 'reason'))}`,
    Searched: value => `Searched ${named(field(value, 'end'))}`,
    CheckFailed: value => `CheckFailed ${named(field(value, 'claim'))} `
      + `${named(field(value, 'refusal'))}`,
    Accepted: () => 'Accepted',
    RefuterEnded: value => `RefuterEnded ${end(field(value, 'end'))}`,
    Shadow: value => `Shadow ${named(field(value, 'record').result)}`
  };

  const faults = {
    CandidateRefused: value =>
      `CandidateRefused ${named(field(value, 'refusal'))}`,
    SearchBroke: () => 'SearchBroke'
  };

  const internal = {
    BothVerdicts: value => `BothVerdicts ${named(field(value, 'evidence'))}`,
    DerivationRefused: value =>
      `DerivationRefused ${named(field(value, 'unsound'))}`,
    BrokenInvariant: () => 'BrokenInvariant'
  };

  // A decision record's three fields (no `Either` around it; ruling 9).
  const describeDecision = decision => ({
    verdict: verdict(decision.verdict),
    attempts: decision.attempts.map(item => attempts[named(item)](item)),
    searchFaults: decision.searchFaults.map(item =>
      faults[named(item)](item)) });

  // `{ fault }` for a `Left`, else the decision's three fields.
  const describe = result => {
    const value = field(result, 'value');
    return named(result) === 'Left'
      ? { fault: internal[named(value)](value) } : describeDecision(value);
  };

  // The verdict class AT7 compares: Solved, Contradiction, Unresolved or
  // Faulted.
  const verdictClass = result => named(result) === 'Left'
    ? 'Faulted' : named(field(result, 'value').verdict);

  return { describe, describeDecision, verdictClass };
};

export const { describe, describeDecision, verdictClass } =
  await describer(load);
