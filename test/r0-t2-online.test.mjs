import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { canonicalDecisions, decisionsFileText, fixtures, notCanonical,
  onlineChecks, pinnedDecisions, pinnedFile }
  from './r0-t2-online-checks.mjs';
import { wireText } from './r0-wire.mjs';

// Tranche 2 Task 12 (design §C.6, Task 7; dossier §18.155 (4), (5);
// statements §7's interim amendment): the online certificate's `effects`
// is the honest package or its read fault, and nothing reads it. A read
// fault keeps the candidate and G0's verdict (legacy certification under
// F14). Fixture-level; checks in test/r0-t2-online-checks.mjs. The scan
// that Online imports no Effects.Validate or Effects.Complete is in
// test/structure-r0.test.mjs.
const checks = await onlineChecks(load);

test('the fixtures cover a package and both read-fault routes', () => {
  assert.deepEqual(fixtures.map(fixture => fixture.outcome),
    ['Right', 'Right', 'Declined', 'UnreadImage', 'UnreadImage']);
});

// The pin is not vacuous: every fixture has one, and the Solved ones carry
// G0's `Valid`, `Pending` assurance and a witnessed compilation. In the
// named wire format (PIN001 step 2) a Solution's four fields are written
// in sorted key order.
test('the pinned decisions cover every fixture with whole Solutions', () => {
  const pinned = pinnedDecisions();
  assert.deepEqual(Object.keys(pinned), fixtures.map(item => item.name));
  // c7 and q7 decline since the minting switch (§18.170).
  for (const name of ['lone', 'held']) {
    const { solution } = pinned[name].Right.value.verdict.Solved;
    assert.deepEqual(Object.keys(solution), ['assurance', 'compilation',
      'strategy', 'validity'], name);
    assert.deepEqual(solution.validity, { Valid: { exposed: [] } }, name);
    assert.ok('Pending' in solution.assurance, name);
    assert.ok('Witnessed' in solution.compilation, name);
  }
});

test('the certificate carries the package read from recheck', () => {
  assert.deepEqual(checks.carriedWrong(), []);
});

test('a read fault keeps the candidate, its σ, claim and holes', () => {
  assert.deepEqual(checks.keptWrong(), []);
});

test('each fixture decides as pinned; a read fault declines',
  () => {
    assert.deepEqual(checks.verdictWrong(), []);
  });

// The pin is canonical: its text is the one writer's, rebuilt from its
// parse with each decision written by `wireText` (review round 4).
test('the pin file is its writer\'s canonical text', () => {
  const file = pinnedFile();
  const texts = canonicalDecisions(file);
  assert.notEqual(texts, null);
  assert.equal(decisionsFileText({ pinned: JSON.parse(file).pinned,
    decisions: texts }), file);
});

// Must fail (review round 2, F2; round 4, F1, F2): the pin's file is
// checked whole, so `lone` with `searchFaults` moved before `attempts`
// (equal as data, out of the wire format's key order) fails the pinned
// comparison as `notCanonical`, and so does the same plant with the
// canonical text beside it as a top-level member or nested under
// another object. A plant the writer itself wrote, changing `lone`'s
// value only, leaves the file canonical and fails `lone` only.
test('a pinned decision with its keys reordered does not match', () => {
  const file = pinnedFile();
  const stored = canonicalDecisions(file).lone;
  const decision = JSON.parse(stored);
  const { searchFaults, ...rest } = decision.Right.value;
  assert.ok(searchFaults !== undefined && 'attempts' in rest);
  decision.Right.value = { searchFaults, ...rest };
  const reordered = JSON.stringify(decision);
  assert.notEqual(reordered, stored);
  assert.deepEqual(JSON.parse(reordered), JSON.parse(stored));
  const planted = file.replace(` "lone": ${stored}`,
    () => ` "lone": ${reordered}`);
  assert.notEqual(planted, file);
  assert.equal(canonicalDecisions(planted), null);
  assert.deepEqual(checks.verdictWrong(planted), [notCanonical]);
  // A top-level member after `decisions`, named `lone`, canonical text.
  const masked = planted.replace(/\n}\n}\n$/,
    () => `\n},\n "lone": ${stored}\n}\n`);
  assert.notEqual(masked, planted);
  assert.deepEqual(JSON.parse(masked).decisions.lone, decision);
  assert.equal(JSON.parse(masked).lone.Right !== undefined, true);
  assert.deepEqual(checks.verdictWrong(masked), [notCanonical]);
  // A canonical copy nested under another object (round 4, F2).
  const nested = planted.replace(/\n}\n}\n$/,
    () => `\n},\n"copy": {\n"decisions": {\n "lone": ${stored}\n}\n}\n}\n`);
  assert.notEqual(nested, planted);
  assert.deepEqual(JSON.parse(nested).decisions.lone, decision);
  assert.deepEqual(JSON.parse(nested).copy.decisions.lone,
    JSON.parse(stored));
  assert.deepEqual(checks.verdictWrong(nested), [notCanonical]);
  // Canonical apart from `lone`'s value: its attempts reversed.
  const changed = JSON.parse(stored);
  changed.Right.value.attempts.reverse();
  const texts = { ...canonicalDecisions(file), lone: wireText(changed) };
  assert.notEqual(texts.lone, stored);
  const rewritten = decisionsFileText({ pinned: JSON.parse(file).pinned,
    decisions: texts });
  assert.notEqual(canonicalDecisions(rewritten), null);
  assert.deepEqual(checks.verdictWrong(rewritten), ['lone']);
});

// Must fail (review round 5, F2): files the writer itself wrote, every
// value right, but not the decisions `fixtures` names in its order: a
// sixth decision (a copy of `lone`), or `lone` and `held` swapped.
test('an extra or reordered pinned decision is not canonical', () => {
  const file = pinnedFile();
  const { pinned } = JSON.parse(file);
  const { lone, held, ...rest } = canonicalDecisions(file);
  for (const decisions of [{ lone, held, ...rest, sixth: lone },
    { held, lone, ...rest }]) {
    const planted = decisionsFileText({ pinned, decisions });
    assert.notEqual(planted, file);
    assert.equal(canonicalDecisions(planted), null);
    assert.deepEqual(checks.verdictWrong(planted), [notCanonical]);
  }
});
