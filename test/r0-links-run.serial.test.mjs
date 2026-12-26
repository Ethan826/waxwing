import test from 'node:test';
import assert from 'node:assert/strict';
import { runGoBatch } from './go-batch.mjs';
import { load } from './r0-generate-support.mjs';
import { linksFrom } from './r0-links-support.mjs';
import { sourcesOf } from './r0-effects-pin-run.mjs';

// H5e, L3 (docs/plans/2026-12-26-h5e-h5f-links.md): Specialize.purs says
// a program prints the same whatever type stands for its holes. Over the
// corpus: a program whose Go is the same text with Int and with Bool
// needs no run; every other one runs with each, and its output, errors
// and exit status agree. A program lowering refuses is refused by the
// same code at the same place. Builds Go, hence serial.
const links = await linksFrom(load);
const expected = { differing: 81, refused: 16 };

const cases = (await sourcesOf()).flatMap(({ origin, source }, index) => {
  const program = links.checkedOf(source);
  return program === null ? [] : [{ origin, source, index,
    int: links.lowered(program),
    bool: links.lowered(program, links.Type.TBool.value) }];
});
const differing = cases.filter(({ int, bool }) => 'go' in int
  && int.go !== bool.go);
const batch = runGoBatch(import.meta.url, differing.flatMap(
  ({ source, index, int, bool }) => [
    [`int${index}`, { source, transform: () => int.go }],
    [`bool${index}`, { source, transform: () => bool.go }]]));

test('a refusal does not depend on the representative', () => {
  const refused = cases.filter(({ int, bool }) => 'refused' in int
    || 'refused' in bool);
  assert.equal(refused.length, expected.refused);
  const placeOf = ({ refused: found }) => found && [found.code, found.span];
  for (const { origin, int, bool } of refused)
    assert.deepEqual(placeOf(bool), placeOf(int), origin);
});

const outcomeOf = name => {
  const { status, signal, stdout, stderr } = batch.result(name);
  return { status, signal, stdout, stderr };
};

test('L3: a program runs the same with holes as Int or as Bool', () => {
  assert.equal(differing.length, expected.differing);
  const wrong = differing.filter(({ index, origin }) => {
    const int = outcomeOf(`int${index}`);
    assert.equal(int.status, 0, `${origin}: ${int.stderr}`);
    // A byte that is not UTF-8 would decode alike whatever it was.
    assert.ok(!`${int.stdout}${int.stderr}`.includes('\uFFFD'), origin);
    return JSON.stringify(int)
      !== JSON.stringify(outcomeOf(`bool${index}`));
  });
  assert.deepEqual(wrong.map(({ origin }) => origin), []);
});
