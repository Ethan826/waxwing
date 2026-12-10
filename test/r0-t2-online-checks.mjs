// Tranche 2 Task 12 (design §C.6, Task 7; dossier §18.155 (4), (5)):
// the online certificate carries the honest effect package, or its read
// fault, as a field nothing decides by. Checks shared by
// test/r0-t2-online.test.mjs and the restored-defect probes
// (test/regression-r0-t2-online.mjs); each returns the names of the
// cases that differ, empty when all hold. `onlineChecks(load)` takes a
// module loader, so a probe reads the compiler under test only.
// Fixture-level.
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { describer } from './r0-decide-support.mjs';
import { onlineFrom } from './r0-online-support.mjs';
import { packageCases, sources as packageSources }
  from './r0-t2-package-cases.mjs';
import { sources as imageSources } from './r0-t2-images-cases.mjs';
import { decisionText, wireText } from './r0-wire.mjs';
import { shape } from './regression-r0-amin-support.mjs';

// Live values compared with each other, and `describe`'s plain reading
// with the inline decisions, as plain data (`shape`'s generic walk; no
// fixture is read through it).
const text = value => JSON.stringify(shape(value));
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
// Each fixture's whole `decide` result as plain data (verdict, Solution's
// validity, assurance and compilation, attempts, search faults), pinned
// from a plain-purs build of 8ad30c1, before Task 12; `unframed`, `c7` and
// `q7` re-pinned at the minting switch (§18.172); `lone` and `held`'s
// assurance label only, at §18.174; `Valid`'s payload (the kinds a
// candidate exposes, empty here) at Scope A, §18.200; all five moved to
// the named wire format at PIN001 step 2 (Waxwing-9), format only.
// Compared through test/r0-wire.mjs `decisionText`, which writes that
// form from explicit arms and throws on a constructor it does not list;
// written by scripts/r0-t2-online-decisions-pin.mjs.
export const pinnedFile = () => readFileSync(join(root,
  'test/fixtures/r0/t2-online-decisions.json'), 'utf8');
export const pinnedDecisions = () => JSON.parse(pinnedFile()).decisions;

// The pin file's one writer, used by
// scripts/r0-t2-online-decisions-pin.mjs and by the check below:
// `pinned`, then one line per decision (` "name": text`), in the order
// of `decisions`, an object from name to text.
export const decisionsFileText = ({ pinned, decisions }) => {
  const lines = Object.entries(decisions).map(([name, decision]) =>
    ` ${JSON.stringify(name)}: ${decision}`);
  return `{\n"pinned": ${JSON.stringify(pinned)},`
    + `\n"decisions": {\n${lines.join(',\n')}\n}\n}\n`;
};
// The pinned decisions as text, each its parsed value written by
// `wireText`, only when the whole file is canonical: its decisions
// named exactly by `fixtures`, in that order (the pin script's), and
// the file byte-equal to the writer's text rebuilt from its parse.
// Reordered keys, an extra, missing, reordered or duplicate decision or
// member, a copy nested anywhere, or another layout fail (review round
// 4, F1, F2; round 5, F2); else null.
export const canonicalDecisions = fileText => {
  let parsed;
  try {
    parsed = JSON.parse(fileText);
  } catch {
    return null;
  }
  const { pinned, decisions } = parsed ?? {};
  if (typeof pinned !== 'string' || decisions === null
    || typeof decisions !== 'object' || Array.isArray(decisions)
    || !isDeepStrictEqual(Object.keys(decisions),
      fixtures.map(fixture => fixture.name)))
    return null;
  const texts = Object.fromEntries(Object.entries(decisions)
    .map(([name, value]) => [name, wireText(value)]));
  return decisionsFileText({ pinned, decisions: texts }) === fileText
    ? texts : null;
};
// `verdictWrong`'s one problem for a pin that is not canonical.
export const notCanonical = 't2-online-decisions.json is not canonical';
const named = value => value.constructor.name;

// Each fixture's declaration, the package's outcome (`Right` or the
// fault), and its `decide` result as test/r0-decide-support.mjs names
// it, observed before Task 12 (8ad30c1, by the Task 12 implementer):
// `lone` and `held` are unchanged. Since the minting switch a read fault
// declines (§18.170), so `unframed`, `c7` and `q7` are as accepted there.
export const fixtures = [
  ['lone', packageSources.lone, 'main', 'Right',
    { verdict: 'Solved', attempts: ['Accepted', 'Shadow Left'],
      searchFaults: [] }],
  ['held', imageSources.uses, 'held', 'Right',
    { verdict: 'Solved', attempts: ['Accepted', 'Shadow Left'],
      searchFaults: [] }],
  ['unframed', packageSources.unframed, 'main', 'Declined',
    { verdict: 'Unresolved Unsupported Outside FailFamily, Outside'
      + ' HandlerType, EffectsUnchecked [UnframedInstall], EffectsUnread'
      + ' Declined',
    attempts: ['CheckFailed ClaimsComplete PackageUnread', 'Shadow Left'],
    searchFaults: [] }],
  ['c7', imageSources.c7, 'statsEvidence', 'UnreadImage',
    { verdict: 'Unresolved Unsupported EffectsUnread UnreadImage',
      attempts: ['CheckFailed ClaimsComplete PackageUnread', 'Shadow Left'],
      searchFaults: [] }],
  ['q7', imageSources.q7, 'statsEvidence', 'UnreadImage',
    { verdict: 'Unresolved Unsupported EffectsUnread UnreadImage',
      attempts: ['CheckFailed ClaimsComplete PackageUnread', 'Shadow Left'],
      searchFaults: [] }]
].map(([name, source, decl, outcome, decision]) =>
  ({ name, source, decl, outcome, decision }));

export const onlineChecks = async load => {
  const online = await onlineFrom(load);
  const cases = await packageCases(load);
  const RB = await load('Features.Check.Strategy.ReadBack');
  const decided = await decisionText(load);
  // `describe` over this build's own wire arms (PIN002, Waxwing-10
  // ruling 8).
  const { describe } = await describer(load);
  const searchOf = fixture => {
    const program = online.programOf(fixture.source);
    return online.search(program, online.problemOf(program, fixture.decl));
  };
  const outcomeOf = found => (named(found) === 'Left'
    ? named(found.value0) : 'Right');

  // The certificate's `effects` is `readEffects` over recheck's function,
  // mark store and trace and the type read-back's result, as Task 11's
  // assembly reads it apart from Online.
  const carriedWrong = () => fixtures.filter(fixture => {
    const found = searchOf(fixture);
    if (named(found) !== 'Candidate') return true;
    const effects = found.value0.effects;
    const apart = cases.effectsOf(cases.live(fixture.source, fixture.decl));
    return effects === undefined || outcomeOf(effects) !== fixture.outcome
      || text(effects) !== text(apart);
  }).map(fixture => fixture.name);

  // A read fault keeps the candidate: still a `Candidate`, its σ, claim
  // and holes the type read-back's, as before Task 12.
  const keptWrong = () => fixtures.filter(fixture => {
    const found = searchOf(fixture);
    if (named(found) !== 'Candidate') return true;
    const item = cases.live(fixture.source, fixture.decl);
    const made = RB.readBack(item.problem)(item.checked).value0;
    return text(found.value0.unsettled) !== text(made.unsettled)
      || text(found.value0.holes) !== text(made.holes)
      || text(found.value1) !== text(made.claim);
  }).map(fixture => fixture.name);

  // Each decides as pinned, the whole result equal to the recorded one;
  // since the switch the verdict reads `effects` (§18.170). Was:
  // build's; no verdict reads `effects`, so a read fault is never shown
  // as effect validation, nor a package as one.
  // The file is checked whole first: a pin that is not canonical is
  // reported as `notCanonical` alone. Every fixture's wire encoding is
  // computed before either, so a missing arm throws.
  const verdictWrong = (fileText = pinnedFile()) => {
    const live = fixtures.map(fixture => {
      const program = online.programOf(fixture.source);
      const found = online.decisionOf(program, fixture.decl);
      return { fixture, found, wire: decided(found) };
    });
    const pinned = canonicalDecisions(fileText);
    if (pinned === null) return [notCanonical];
    return live.filter(({ fixture, found, wire }) =>
      text(describe(found)) !== text(fixture.decision)
      || !Object.hasOwn(pinned, fixture.name)
      || wire !== pinned[fixture.name]).map(({ fixture }) => fixture.name);
  };

  return { carriedWrong, keptWrong, verdictWrong };
};
