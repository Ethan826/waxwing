// P-G0 Part B (docs/plans/2026-12-29-pg0-comparison.md §5): plants each
// fault in a copy of the compiled check and counts the answers
// that change. A fault that changes none is a hole in the list of cases.
// The copy is one clone outside the worktree, patched and put back for
// each fault; each fault runs in its own process, because node keeps the
// modules it has loaded.
// usage: node research/pg0/mutants.mjs
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync,
  writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { open } from './compiled.mjs';

const root = join(dirname(fileURLToPath(import.meta.url)), '../..');
const cloned = ['package.json', 'output', 'test', 'research/pg0'];
const atoms = 'Features.Check.Strategy.Atoms';
const candidate = 'Features.Check.Strategy.Candidate';
const asked = 'Features.Check.Strategy.Asked';
const groundRule = 'Features.Check.GroundRule';
const always = 'function () { return true; };';

/** Each fault: what it is, the module, the text and its replacement. */
export const faults = [
  ['a repeated label allowed', atoms,
    'Data_Array.length(nub(labels)) === Data_Array.length(labels) && ', ''],
  ['a tail not asked to lack a label', atoms,
    'Data_Array.all(lacksAll)(row.tails) && ', ''],
  ['two tails not asked to be apart', atoms,
    'Data_Array.all(pairApart)(pairs(row.tails)) && ', ''],
  ['`r` counted as apart from itself', atoms,
    'return notEq(one)(other) && ', 'return !notEq(one)(other) || '],
  ['`disjoint` read in one order only', atoms,
    ', new Data_Tuple.Tuple(v.value1, v.value0) ]', ' ]'],
  ['definedness not asked inside applied types', atoms,
    'return Data_Array.all(recur)(ty.value1);', 'return true;'],
  ['nor inside field types', atoms,
    'var $84 = defined(known);', `var $84 = ${always}`],
  ['nor in arrows', atoms,
    'return Data_Array.all(recur)(found.parameters)'
      + ' && recur(found.result);', 'return true;'],
  ['only the left side of an equation asked', atoms,
    'defined(known)(one) && defined(known)(other)', 'defined(known)(one)'],
  ['fields left unsorted', candidate,
    'sortWith(Data_Tuple.fst)(map(field)(ty.value0))',
    'map(field)(ty.value0)'],
  ['tails left unsorted', candidate, 'sort(ty.value1)', 'ty.value1'],
  ['a row\'s own labels ignored by `lacks`', atoms,
    'var $78 = eq(label);', 'var $78 = function () { return false; };'],
  ['tails ignored by `lacks`', atoms,
    ' && Data_Array.all(lacksLabel)(row.tails)', ''],
  ['tails ignored by `disjoint`', atoms,
    ' && Data_Array.all(tailApart)(one.tails)', ''],
  ['labels of the second row ignored by `disjoint`', atoms,
    'var $82 = rowLacks(known)(one);', `var $82 = ${always}`],
  ['a rigid key allowed', candidate,
    'Domain_Recorded_Atom.Forall) {\n            return false;',
    'Domain_Recorded_Atom.Forall) {\n            return info.sort'
      + ' instanceof Domain_Recorded_Atom.SortType || isRecord(image);'],
  ['an image that mentions a key allowed', candidate,
    ' && !Features_Check_Mentions.mentions(keyed)(v.value1)', ''],
  ['definedness not asked of requirements', asked,
    'if (Features_Check_Strategy_Atoms.defined(known)(typeUnder(entry)))',
    'if (true)'],
  ['a holder read as printable', groundRule,
    'if (member(id)(holders.holding)) {\n            return Open.value;',
    'if (member(id)(holders.holding)) {\n            return Holds.value;'],
  ['an undeclared head read as printable', groundRule,
    '(holders.declared)) {\n            return Unjudged.value;',
    '(holders.declared)) {\n            return Holds.value;'],
  ['a remaining rigid variable read as printable', asked,
    'return Data_Function["const"](Features_Check_GroundRule'
      + '.Unjudged.value);',
    'return function (one) { return Features_Check_Mentions.isRigid(one)'
      + ' ? Features_Check_GroundRule.Holds.value'
      + ' : Features_Check_GroundRule.Unjudged.value; };'],
  // Amendment A9: the review found that no case saw these seven.
  ['a variable\'s image left out of canonical form', candidate,
    'Data_Maybe.maybe(ty)(canonical)(',
    'Data_Maybe.maybe(ty)(function (kept) { return kept; })('],
  ['canonical form not taken inside field types', candidate,
    'Tuple(v.value0, canonical(v.value1))', 'Tuple(v.value0, v.value1)'],
  ['nor inside applied types', candidate,
    'App(ty.value0, map(canonical)(ty.value1))', 'App(ty.value0, ty.value1)'],
  ['nor in arrows', candidate,
    'parameters: map(canonical)(found.parameters)',
    'parameters: found.parameters'],
  ['only an arrow\'s first parameter asked to be defined', atoms,
    'Data_Array.all(recur)(found.parameters)',
    'Data_Array.all(recur)(found.parameters.slice(0, 1))'],
  ['only neighboring tails asked to be apart', atoms,
    'Data_Array.drop(index + 1 | 0)(items)',
    'items.slice(index + 1, index + 2)'],
  ['only the first argument asked to be defined', atoms,
    'return Data_Array.all(recur)(ty.value1);',
    'return Data_Array.all(recur)(ty.value1.slice(0, 1));']
].map(([name, module, text, replacement]) =>
  ({ name, module, text, replacement }));

const answersIn = clone => {
  const path = join(clone, 'answers.json');
  execFileSync(process.execPath,
    [join(clone, 'research/pg0/compiled.mjs'), path]);
  return Object.values(JSON.parse(readFileSync(path, 'utf8'))).flat();
};

const answersWith = (clone, { name, module, text, replacement }) => {
  const path = join(clone, 'output', module, 'index.js');
  const original = readFileSync(path, 'utf8');
  if (original.split(text).length !== 2)
    throw new Error(`${name}: the text must occur exactly once`);
  writeFileSync(path, original.replace(text, () => replacement));
  const found = answersIn(clone);
  writeFileSync(path, original);
  return found;
};

// `open` changes are counted apart: such a case is not compared in Lean.
const changesOf = (before, after) => {
  const moved = before.flatMap((answer, index) =>
    answer === after[index] ? [] : [[answer, after[index]]]);
  const compared = moved.filter(pair => !pair.includes(open));
  return { answers: compared.length,
    acceptance: compared.filter(pair => pair.includes(0)).length,
    open: moved.length - compared.length };
};

/** Makes the clone, passes it to `use`, and deletes it. */
const withClone = use => {
  // The real path: compiled.mjs compares its own with the one it is given.
  const clone = realpathSync(mkdtempSync(join(tmpdir(), 'pg0-mutants-')));
  try {
    mkdirSync(join(clone, 'research'));
    for (const path of cloned)
      execFileSync('cp', ['-cR', join(root, path), join(clone, path)]);
    return use(clone);
  } finally {
    rmSync(clone, { recursive: true, force: true });
  }
};

withClone(clone => {
  const before = answersIn(clone);
  console.log(`${before.length} cases; changed answers, of them to or from`
    + ' accepted, and changes to or from open:');
  faults.forEach((fault, index) => {
    const changed = changesOf(before, answersWith(clone, fault));
    console.log(`(${index + 1}) ${fault.name}: ${changed.answers},`
      + ` ${changed.acceptance}, ${changed.open}`);
  });
});
