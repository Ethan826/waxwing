import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { finished } from './r0-t2-finished.mjs';
import { finishedWith } from './r0-t2-finished-with.mjs';
import { readerOf } from './r0-wire.mjs';

// BACKLOG PIN004 (Waxwing-11 rulings 4 and 7): `finishedWith(reader)`
// unwraps a finished trace through the wire arms. A `Right`'s payload is
// returned as the same object; a `Left` throws today's diagnostic, the
// one test/r0-t2-finished.mjs `finished` gives, naming the fault and its
// meta.
const reader = await readerOf(load);
const { Left, Right } = await load('Data.Either');
const { Unnumbered } = await load('Features.Check.Trace');

test('a finished trace is its Right payload, the same object', () => {
  const traced = { uses: ['a use'], applied: [] };
  assert.equal(finishedWith(reader)(new Right(traced)), traced);
  assert.equal(finishedWith(reader)(new Right(traced), 'case'), traced);
});

test('an unfinished trace throws naming its fault and meta', () => {
  const unfinished = new Left(new Unnumbered(17));
  const message = 'trace: the trace did not finish (Unnumbered 17)';
  assert.throws(() => finishedWith(reader)(unfinished), { message });
  assert.throws(() => finished(unfinished), { message });
  assert.throws(() => finishedWith(reader)(unfinished, 'rows#f'),
    { message: 'rows#f: the trace did not finish (Unnumbered 17)' });
});
