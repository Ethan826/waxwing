// Writes test/fixtures/r0/t2-online-decisions.json: each fixture of
// test/r0-t2-online-checks.mjs `fixtures`, its whole `decide` result in
// the named wire format (test/r0-wire.mjs `decisionText`), one line per
// fixture, in the fixtures' order, with `pinned` naming the re-pin; the
// text is test/r0-t2-online-checks.mjs `decisionsFileText`, the one
// writer the pin's check also rebuilds the file with.
// Needs a built output/. test/r0-t2-online.test.mjs only reads the pin
// and compares every fixture with it; re-pin only on a reviewed change.
//   node scripts/r0-t2-online-decisions-pin.mjs
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { repoRoot } from '../test/r0-corpus.mjs';
import { load } from '../test/r0-generate-support.mjs';
import { onlineFrom } from '../test/r0-online-support.mjs';
import { decisionsFileText, fixtures }
  from '../test/r0-t2-online-checks.mjs';
import { decisionText } from '../test/r0-wire.mjs';

const file = 'test/fixtures/r0/t2-online-decisions.json';
const pinned = 'decide results in the named wire format (test/r0-wire.mjs '
  + 'decisionText) for test/r0-t2-online-checks.mjs fixtures, re-pinned '
  + 'by PIN001 step 2 (waxwing-9), 2026-11-30, format only, from the '
  + 'positional pin of 8ad30c1 and its later re-pins (§18.172, §18.174, '
  + '§18.200)';

const online = await onlineFrom(load);
const decided = await decisionText(load);
const decisions = Object.fromEntries(fixtures.map(fixture => {
  const program = online.programOf(fixture.source);
  return [fixture.name, decided(online.decisionOf(program, fixture.decl))];
}));
writeFileSync(join(repoRoot, file), decisionsFileText({ pinned, decisions }));
console.log(`wrote ${fixtures.length} decisions to ${file}`);
