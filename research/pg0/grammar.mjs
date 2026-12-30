// P-G0 Part B: the vocabulary and the families of cases of
// docs/plans/2026-12-29-pg0-comparison.md §3 and §4, as plain data that
// neither side owns. compiled.mjs turns it into the compiler's terms and
// export-lean.mjs into Lean's. A case names its parts by position in the
// lists below, so the positions are part of the generated data.

/** Row fields and tails: labels a = 0, b = 1; r, s, u, v, w = 0 to 4. */
const record = (labels, tails = []) =>
  ({ kind: 'record', fields: labels.map(label => [label, int]), tails });
const fieldOf = (label, type) =>
  ({ kind: 'record', fields: [[label, type]], tails: [] });
const base = id => ({ kind: 'base', id });
const variable = id => ({ kind: 'variable', id });
const arrow = (from, to) => ({ kind: 'arrow', from, to });
const app = (head, ...held) => ({ kind: 'app', head, held });

const [int, bool, plainBase, holderBase] = [0, 1, 2, 3].map(base);
const [p, x, y] = [0, 1, 2].map(variable);
const [r, s, u, v, w] = [0, 1, 2, 3, 4];
const [a, b] = [0, 1];
// Declared types: N = 0 and H = 1 are bases; heads L = 2, F = 3, Z = 4.
const [listHead, functionHead, missingHead] = [2, 3, 4];

const fieldLists = [[], [a], [b], [a, b], [b, a], [a, a]];
const tailLists = [[], [r], [s], [u], [v], [r, s], [s, r], [r, r],
  [u, v], [u, u], [r, u]];
const rows = fieldLists.flatMap(labels =>
  tailLists.map(tails => record(labels, tails)));
const opened = record([a], [u]);

// T of §3.
const listedTypes = [int, bool, plainBase, holderBase, p, x, y, ...rows,
  fieldOf(a, x), fieldOf(a, p), fieldOf(a, record([b], [u])),
  ...[listHead, functionHead, missingHead].flatMap(head =>
    [int, x, opened].map(argument => app(head, argument))),
  app(listHead, app(listHead, x)),
  arrow(int, x), arrow(x, int), arrow(opened, int),
  arrow(int, arrow(bool, x))];

// Amendment A9: what the review found missing. New positions come after
// the listed ones, so no earlier case changes its digits. `L` is given two
// arguments because no head has two parameters; neither side checks that.
const swapped = record([b, a]);
const sorted = record([a, b]);
const repeated = record([a, a]);
const laterParameter = arrow(int, arrow(repeated, int));
const threeTails = record([], [r, s, w]);
const laterArgument = app(listHead, int, repeated);
const twoArguments = app(listHead, int, record([a]));
const wrapped = held => [fieldOf(a, held), app(listHead, held),
  arrow(held, int)];

/** T of §3, then the types of A9. */
export const types = [...listedTypes, ...wrapped(swapped),
  ...wrapped(sorted), laterParameter, threeTails, laterArgument,
  twoArguments];

const lacks = (row, label) => ({ kind: 'lacks', row, label });
const disjoint = (one, other) => ({ kind: 'disjoint', one, other });
const listed = [lacks(r, a), lacks(r, b), lacks(s, a), disjoint(r, s)];

// The sixteen subsets, the first atom the lowest bit, then three more.
const listedAssumptions = [
  ...Array.from({ length: 16 }, (_, set) =>
    listed.filter((_, bit) => (set >> bit) & 1)),
  [disjoint(s, r)], [disjoint(r, r)],
  [lacks(r, a), lacks(r, b), lacks(s, a), lacks(s, b), disjoint(r, s)]];
const chain = [disjoint(r, s), disjoint(s, w)];

/** The D sets of §3, then A9's two: a chain of three rows, and all apart. */
export const assumptions = [...listedAssumptions, chain,
  [...chain, disjoint(r, w)]];
const noFacts = 0;
const onlyLacks = 1;
const allFour = 15;
const everything = 18;
const [chained, allApart] = [19, 20];

const candidate = (typeImages, rowImages = []) =>
  ({ types: typeImages, rows: rowImages });
const both = (one, other) => candidate([], [[u, one], [v, other]]);

/** S of §3, the empty candidate first. */
const generic = [candidate([]),
  ...[int, p, record([a, a]), record([a], [r]), app(listHead, int),
    app(listHead, record([a], [r])), arrow(int, int), holderBase]
    .map(image => candidate([[1, image]])),
  ...[record([]), record([a]), record([b]), record([a, a]),
    record([b, a]), record([], [r]), record([a], [r]), record([b], [s]),
    record([], [r, s]), record([], [r, r]), record([], [v])]
    .map(image => candidate([], [[u, image]])),
  both(record([a]), record([b])), both(record([a]), record([a])),
  both(record([], [r]), record([], [s])),
  both(record([a], [r]), record([b], [s])),
  candidate([[1, int]], [[u, record([a], [r])]])];

const notGeneric = [candidate([[0, int]]), candidate([], [[r, record([])]]),
  candidate([[1, x]]), candidate([[1, app(listHead, x)]]),
  candidate([[1, y], [2, int]]), candidate([], [[u, record([], [u])]]),
  both(record([a], [v]), record([])),
  candidate([[1, record([], [u])]], [[u, record([])]])];

const listedCandidates = [...generic, ...notGeneric];
const images = [swapped, ...wrapped(swapped), record([], [s, r])];

/** S, then those that are not generic, then A9's images out of order. */
export const candidates = [...listedCandidates,
  ...images.map(image => candidate([[1, image]]))];

const mentioned = type => ({
  base: () => [],
  variable: () => [`t${type.id}`],
  arrow: () => [...mentioned(type.from), ...mentioned(type.to)],
  app: () => type.held.flatMap(mentioned),
  record: () => [...type.fields.flatMap(([, held]) => mentioned(held)),
    ...type.tails.map(tail => `r${tail}`)]
})[type.kind]();
const mentions = types.map(type => new Set(mentioned(type)));
const boundBy = ({ types: typeImages, rows: rowImages }) =>
  [...typeImages.map(([id]) => `t${id}`), ...rowImages.map(([id]) =>
    `r${id}`)];

const indices = list => list.map((_, index) => index);
const binding = used => indices(generic).filter(index =>
  boundBy(generic[index]).some(name => used.has(name)));
const rowCandidates = indices(generic).filter(index =>
  generic[index].rows.length > 0);

const at = text => {
  const found = types.findIndex(type =>
    JSON.stringify(type) === JSON.stringify(text));
  if (found < 0) throw new Error('a core type is not in T');
  return found;
};

/** The 24 types whose ordered pairs are the family `equal`. */
export const core = [int, p, x, app(listHead, int), app(listHead, x),
  app(listHead, opened), arrow(int, x), arrow(x, int), fieldOf(a, x),
  record([a]), record([b]), record([a, b]), record([b, a]),
  record([a, a]), record([], [r]), record([a], [r]), record([], [r, s]),
  record([], [s, r]), record([], [u]), record([], [v]), opened,
  record([b], [u]), record([], [u, v]), record([], [r, u])].map(at);

const single = (facts, chosen, atom) => ({ facts, chosen, atoms: [atom] });
const across = (sets, chosen, atom) => sets.flatMap(facts =>
  chosen.map(index => single(facts, index, atom)));
const every = indices(listedAssumptions);
const equation = (left, right) => ({ kind: 'equal', left, right });
const rowIds = [r, s, u, v];

const reflexive = indices(listedTypes).flatMap(index => across(every,
  [0, ...binding(mentions[index])], equation(index, index)));
const equal = core.flatMap(left => core.flatMap(right =>
  across([noFacts, allFour, everything],
    binding(mentions[left].union(mentions[right])),
    equation(left, right))));
const lacking = rowIds.flatMap(row => [a, b].flatMap(label =>
  across(every, rowCandidates, lacks(row, label))));
const separate = rowIds.flatMap(one => rowIds.flatMap(other =>
  across(every, rowCandidates, disjoint(one, other))));
const asking = kind => indices(listedTypes).flatMap(type =>
  across([noFacts, onlyLacks, allFour, everything],
    [0, ...binding(mentions[type])], { kind, type }));

// mulberry32, a published 32-bit generator: the list must not depend on
// the version of node.
const seeded = seed => {
  let state = seed;
  return bound => {
    state = (state + 0x6d2b79f5) | 0;
    let mixed = Math.imul(state ^ (state >>> 15), 1 | state);
    mixed = (mixed + Math.imul(mixed ^ (mixed >>> 7), 61 | mixed)) ^ mixed;
    return ((mixed ^ (mixed >>> 14)) >>> 0) % bound;
  };
};

const wholeCount = 4000;
const wholeSeed = 20261229;
// Three problems in four assume everything, most equations are reflexive,
// and most requirements are on a type with no variable, holder or
// undeclared head: with even choices almost no problem of several atoms
// is accepted. The choice never looks at an answer.
const plain = [int, bool, plainBase, record([]), record([a]),
  record([a, b]), record([b, a]), app(listHead, int)].map(at);
const wholes = () => {
  const below = seeded(wholeSeed);
  const pick = list => list[below(list.length)];
  const atomOf = () => {
    const kind = below(12);
    if (kind === 0) return equation(pick(core), pick(core));
    if (kind === 1) return lacks(pick(rowIds), below(2));
    if (kind === 2) return disjoint(pick(rowIds), pick(rowIds));
    const type = below(listedTypes.length);
    return equation(type, type);
  };
  const askOf = () => ({ kind: below(4) === 0 ? 'comparable'
    : 'printable', type: below(4) === 0 ? below(listedTypes.length)
      : pick(plain) });
  const several = (count, make) => Array.from({ length: count }, make);
  return several(wholeCount, () => ({
    facts: below(4) === 0 ? below(listedAssumptions.length)
      : everything,
    chosen: below(listedCandidates.length),
    atoms: [...several(1 + below(4), atomOf), ...several(below(3), askOf)]
  }));
};

// Each image out of order, against its sorted form and against `{a}`; the
// two orders with no candidate; and definedness past the first part.
const firstAdded = listedCandidates.length;
const targets = [sorted, ...wrapped(sorted), record([], [r, s])];
const unordered = [[swapped, sorted], [record([], [s, r]),
  record([], [r, s])], ...wrapped(swapped).map((held, index) =>
  [held, wrapped(sorted)[index]])];
const ownOf = (facts, type) => single(facts, 0, equation(at(type), at(type)));
const added = [
  ...targets.flatMap((target, index) => [target, record([a])].flatMap(
    other => across([noFacts, everything], [firstAdded + index],
      equation(at(x), at(other))))),
  ...unordered.flatMap(([one, other]) => across([noFacts, everything], [0],
    equation(at(one), at(other)))),
  ...[laterParameter, laterArgument, twoArguments].map(type =>
    ownOf(noFacts, type)),
  ...[noFacts, chained, allApart].map(facts => ownOf(facts, threeTails))];

/** §4's families, then A9's: each case is { facts, chosen, atoms }. */
export const families = {
  reflexive, equal, lacks: lacking, disjoint: separate,
  printable: asking('printable'), comparable: asking('comparable'),
  generic: across([noFacts], indices(listedCandidates), equation(0, 0)),
  whole: wholes(),
  added
};
