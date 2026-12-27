// The body-row gate (docs/plans/2026-12-27-e10-body-rows.md, part 3):
// the places that write the row a body is checked in, or that generation
// records it in, are a fixed list. E10 (a body performs only what its
// signature allows) is checked at each of them by the programs of
// test/e10-programs.mjs, so a new one fails here until it has its own.
// Read from each src module's syntax tree (tools/style/src/Style/Rows.purs),
// never its text.
//
// Rule. Under src, the record labels `current` (the live checker's row) and
// `ambient` (generation's) are written, in an update or a literal, only by the
// declarations below, in exactly the counts listed. Within
// Features.Check.Generate and under it, the same holds for each use of
// Generate.Ambient's `enter`, Obligation's `ambientAt` and Out's constructor
// `AmbientAt`, which record a body's row. A listed entry that no longer
// matches is a finding too.
//
// Limits (reasoned). The gate keys on names: a row passed under another
// label, a renamed `enter` or a whole environment built elsewhere is not
// seen, and an unrelated record with such a label is reported (fails
// closed). It does not judge which row a listed declaration writes; the
// planted faults of scripts/regression-r0-e10.mjs do. A module that does
// not parse is a finding.
export const watched = { labels: ['current', 'ambient'],
  names: ['enter', 'ambientAt', 'AmbientAt'] };
// Falls only with the owner's approval.
export const rowFloor = 460;

const check = 'Features.Check';
const generate = `${check}.Generate`;
export const rowWriters = [
  // The six places, in the live checker.
  [`${check}.Function`, 'environment', 'current', 'field', 1],
  [`${check}.Install`, 'install', 'current', 'update', 1],
  [`${check}.Handle`, 'handleFailure', 'current', 'update', 1],
  [`${check}.Lambda`, 'checkLambda', 'current', 'update', 1],
  [`${check}.Defer`, 'checkDefer', 'current', 'update', 1],
  [`${check}.ClauseBody`, 'handlerClause', 'current', 'update', 1],
  // The target of one consumption, for that consumption only: no body is
  // checked in it.
  [`${check}.Consume`, 'consumeLabelsWith', 'current', 'update', 1],
  [`${check}.Consume`, 'consumeIgnoring', 'current', 'update', 1],
  // Other records' fields that keep the row around a `with` (its
  // installation and its trace) or a `defer`, for settling to read.
  [`${check}.Install`, 'install', 'current', 'field', 2],
  [`${check}.Defer`, 'checkDefer', 'current', 'field', 1],
  [`${check}.Trace.Types`, 'changedInstall', 'current', 'field', 1],
  // The six places, in generation: the function body, then the five that
  // go through `enter`.
  [`${generate}.Body`, 'generateIn', 'ambient', 'field', 1],
  [`${generate}.Body`, 'generateIn', 'ambientAt', 'name', 1],
  [`${generate}.Effect`, 'with', 'enter', 'name', 1],
  [`${generate}.Failure`, 'handle', 'enter', 'name', 1],
  [`${generate}.Control`, 'lambda', 'enter', 'name', 1],
  [`${generate}.Block`, 'deferredItem', 'enter', 'name', 1],
  [`${generate}.HandlerClause`, 'handlerClause', 'enter', 'name', 1],
  // `enter` itself, and the item it and the function body write.
  [`${generate}.Obligation`, 'ambientAt', 'AmbientAt', 'name', 1],
  [`${generate}.Ambient`, 'enter', 'ambient', 'update', 1],
  [`${generate}.Ambient`, 'enter', 'ambientAt', 'name', 1],
  // The recorded table of ambient rows, empty and as items are added.
  ['Domain.Recorded.Effect', 'emptyEffects', 'ambient', 'field', 1],
  [`${generate}.Assemble`, 'addItem', 'ambient', 'update', 1],
  // The `Install` obligation's own field, recorded and as judged.
  [`${generate}.Effect`, 'install', 'ambient', 'field', 1],
  [`${check}.Strategy.Effects.Sites`, 'installCheck', 'ambient', 'field', 1]
];

const inGeneration = name =>
  name === generate || name.startsWith(`${generate}.`);
const keyOf = (module, declaration, subject, form) =>
  `${module} ${declaration} \`${subject}\` (${form})`;

// `sources`: src file path to text; `facts`: Style.Rows' reader.
export const rowFindings = (sources, facts, floor = rowFloor) => {
  const read = Object.entries(sources).map(([file, source]) =>
    ({ file, ...facts(watched)(source) }));
  const unparsed = read.filter(item => !item.parsed).map(item =>
    `body-row gate: ${item.file} does not parse`);
  const few = read.length < floor
    ? [`body-row gate read ${read.length} modules, floor ${floor}`] : [];
  const found = new Map();
  for (const { name, uses } of read)
    for (const { declaration, subject, form } of uses)
      if (form !== 'name' || inGeneration(name)) {
        const key = keyOf(name, declaration, subject, form);
        found.set(key, (found.get(key) ?? 0) + 1);
      }
  const allowed = new Map(rowWriters.map(([module, declaration, subject,
    form, count]) => [keyOf(module, declaration, subject, form), count]));
  const keys = [...new Set([...found.keys(), ...allowed.keys()])].sort();
  return [...unparsed, ...few, ...keys.filter(key =>
    found.get(key) !== allowed.get(key)).map(key =>
    `body-row gate: ${key} appears ${found.get(key) ?? 0} times, allowed `
      + `${allowed.get(key) ?? 0} (a body's row; scripts/structure-rows.mjs)`)];
};

// The checkStructure entry, over every src .purs file in `files`.
export const rowGate = async (files, readText) => {
  const { facts } = await import('../output/Style.Rows/index.js');
  return rowFindings(Object.fromEntries(files.filter(file =>
    file.startsWith('src/') && file.endsWith('.purs')).map(file =>
    [file, readText(file)])), facts);
};
