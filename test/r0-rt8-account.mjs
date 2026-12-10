// RT8's accounting (T-R0b §9 item 8; plan Task 4.3 Step 1; acceptance
// criterion 4): each declaration's class, from today's checker result
// and the shadow run's decision (Features.Check.Decide.Shadow, `online`
// alone, no refuter or rule). A class is expected, labelled §3.2(a) or
// §3.2(b) where the plan labels it, or a defect. An inability to solve
// is never a refutation: today's refusal against the online search's
// `NoCandidate` is agreement, and no class reads a decline or an
// Unresolved as a contradiction. A `RequirementUnjudged` refusal is a
// defect of the strategy (guard and check disagree), counted, not hidden.
// T6 (dossier §18.161 (4); fix round 1): a refused candidate and a
// record defect are read as test/r0-rt8-refusals.mjs says: an intended
// decline (`RequirementOpen`, a limitation, a read fault) is a decline
// under either claim; a record defect is a generation defect; every
// other refusal stays a defect.
// PIN002 (Waxwing-10): values are named and read through the wire arms
// (test/r0-wire.mjs `readerOf`) of the healthy build, whose values RT8
// reads, never by class name or field position.
import { describeDecision } from './r0-decide-support.mjs';
import { load } from './r0-generate-support.mjs';
import { readerOf } from './r0-wire.mjs';
import { checkFailedAccepted, checkFailedRefused, generationDefectOf }
  from './r0-rt8-refusals.mjs';

export { ambiguousClass, checkDeclined, checkDeclinedRefused,
  declineKinds, refusedKinds } from './r0-rt8-refusals.mjs';

// Review I-1: a Solved whose candidate bound a hole (ReadBack step 4).
export const boundHoleClass =
  'Solved with a bound hole (pending the author\'s ambiguity ruling)';
// Task 4.4: a Solved whose witness W §1.5's syntactic check refuses, so
// it has no compilation (a reason of Cov's own, never missing coverage).
export const holeContractClass =
  'Solved, no witness: HoleContract (W §1.5\'s check refuses a default)';

const { nameOf: named, fieldOf: field } = await readerOf(load);

// The online attempt is the first: `shadowChecking` has one strategy.
const onlineAttempt = decision => decision.attempts[0];

// A Solved's compilation (Task 4.4): `null` when witnessed. The online
// adapter binds every flexible variable, so `Uncovered` is its defect,
// and so is the placeholder it replaced.
const unwitnessed = compilation => {
  if (named(compilation) === 'Witnessed') return null;
  const reason = named(field(compilation, 'reason'));
  if (reason === 'HoleContract') return holeContractClass;
  return `DEFECT: Solved, no witness: ${reason}`;
};

// Every accepted candidate's compilation, blocked or not, for RT8's
// `witnesses` tally (Task 4.4): its class, and the variable a missing
// witness names; `null` where no candidate was accepted.
export const witnessFor = result => {
  if (named(result) === 'Left') return null;
  const attempt = onlineAttempt(field(result, 'value'));
  if (attempt === undefined || named(attempt) !== 'Accepted') return null;
  const compilation = field(attempt, 'compilation');
  if (named(compilation) === 'Witnessed') return { class: 'Witnessed' };
  const reason = field(compilation, 'reason');
  // NonConstructive names a strategy, the others a variable.
  return { class: `NoWitness ${named(reason)}`,
    variable: named(reason) === 'NonConstructive' ? null
      : field(reason, 'variable') };
};

// The decision's verdict as `describe` writes it (ruling 9: the record
// itself, never wrapped in a `Right` made here).
const verdictOf = decision => describeDecision(decision).verdict;

const accepted = (decision, attempt, holes) => {
  switch (named(attempt)) {
  case 'Accepted': {
    const verdict = verdictOf(decision);
    if (verdict !== 'Solved') return `(a) blocked: ${verdict}`;
    return unwitnessed(field(attempt, 'compilation'))
      ?? (holes.length > 0 ? boundHoleClass : 'agree: Solved');
  }
  case 'Declined': return '(b) declined by g0Guard';
  case 'CheckFailed': return checkFailedAccepted(decision, attempt);
  case 'Searched':
    return `DEFECT: no candidate where today accepts,`
      + ` ${named(field(attempt, 'end'))}`;
  }
  return `DEFECT: attempt ${named(attempt)}`;
};

const rejected = attempt => {
  switch (named(attempt)) {
  case 'Searched': {
    const end = named(field(attempt, 'end'));
    return end === 'Broke' ? "today's own internal failure (SearchBroke)"
      : `agree: no candidate (${end})`;
  }
  case 'Declined': return '(b) declined by g0Guard, today refuses';
  // T6: a decline is expected here too; any other refusal is not.
  case 'CheckFailed': return checkFailedRefused(attempt);
  }
  return `DEFECT: ${named(attempt)} where today refuses`;
};

// One declaration's class. `holes`: the holes the online candidate
// bound (its certificate's `holes`; ReadBack step 4, a provisional
// reading pending the author's ambiguity ruling), so a Solved resting on
// one is its own class.
export const accountFor = (today, result, holes = []) => {
  if (named(result) === 'Left')
    return `DEFECT: Faulted ${named(field(result, 'value'))}`;
  const decision = field(result, 'value');
  if (named(decision.verdict) === 'Contradiction')
    return 'DEFECT: a contradiction with no refuter or rule';
  const attempt = onlineAttempt(decision);
  // T6 fix round 1 (C1, I1): a record defect before anything else.
  const generation = generationDefectOf(decision, attempt);
  if (generation !== null) return generation;
  return named(today) === 'Right' ? accepted(decision, attempt, holes)
    : rejected(attempt);
};

export const isDefect = name => name.startsWith('DEFECT');
