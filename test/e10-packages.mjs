// Part 2 of the E10 check (docs/plans/2026-12-27-e10-body-rows.md): every
// package of a stated grammar, judged by the whole validator. Each effect
// variable the package owns takes any subset of the program's labels, each
// at mark N or M (`Fail` at N only), with no tail or a declared rigid one;
// each position takes N or M; every type variable is Unit.
//
// The search assigns one unknown at a time and drops a partial package as
// soon as an obligation fails whose every unknown is assigned. An
// obligation that names a forced variable, whose image completion works
// out from the others, waits for the whole package. `exhaustive` searches
// without that shortcut; test/e10-packages.test.mjs compares the two.
import { validateCases } from './regression-r0-a2-validate.mjs';

// One item from each list, in every combination.
const choices = lists => lists.reduce((made, items) =>
  made.flatMap(rest => items.map(item => [...rest, item])), [[]]);

export const packagesFrom = async load => {
  const cases = await validateCases(load);
  const { Effect, P, N, M, Maybe } = cases;
  const same = eq => left => right => eq.eq(left)(right);
  const variableIs = same(Effect.eqEVar);
  const positionIs = same(Effect.eqPosition);

  // Every effect variable and position a recorded value names.
  const namedIn = value => {
    const variables = [];
    const positions = [];
    const visit = item => {
      if (item === null || typeof item !== 'object') return;
      if (item instanceof Effect.EffFresh) variables.push(item);
      if (item instanceof Effect.At) positions.push(item.value0);
      if (['Frame', 'Literal', 'Opened', 'Annotation', 'Instantiated']
        .some(kind => item instanceof Effect[kind])) positions.push(item);
      Object.values(item).forEach(visit);
    };
    visit(value);
    return { variables, positions };
  };

  // `Fail(E)`'s mark is always N (statements §2); E is data type 0.
  const labelOf = (effect, mark) => effect === 'Fail'
    ? { effect: cases.Row.FailEffect.value, mark: N,
      args: [new P.PData(0, [], [])] }
    : cases.user(effect, mark);

  const marksOf = effect => effect === 'Fail' ? [null, N] : [null, N, M];

  const rowsOver = (labels, rigids) => choices(labels.map(marksOf))
    .flatMap(marks => {
      const held = labels.flatMap((effect, index) =>
        marks[index] === null ? [] : [labelOf(effect, marks[index])]);
      return [Maybe.Nothing.value, ...rigids.map(id =>
        new Maybe.Just(new P.PTailRigid(id)))].map(tail =>
        ({ labels: held, tail }));
    });

  const unknownsOf = (problem, labels) => {
    const forced = cases.forcedOf(problem);
    const owned = problem.effects.flexEff.filter(variable =>
      !forced.some(variableIs(variable)));
    const rows = rowsOver(labels, problem.effects.effectRigids);
    return { forced, unknowns: [
      ...owned.map(key => ({ kind: 'effects', key, values: rows })),
      ...problem.effects.positions.map(key =>
        ({ kind: 'marks', key, values: [N, M] }))] };
  };

  const packageOf = (problem, unknowns, chosen) => cases.pkg({
    types: cases.flexTypes(problem).map(key => [key, cases.unit]),
    effects: unknowns.flatMap(({ kind, key }, index) =>
      kind === 'effects' && index < chosen.length
        ? [[key, chosen[index]]] : []),
    marks: unknowns.flatMap(({ kind, key }, index) =>
      kind === 'marks' && index < chosen.length
        ? [[key, chosen[index]]] : []) });

  // The obligations to judge once unknown `k` is assigned: those whose
  // last unknown it is.
  const readyAt = (problem, forced, unknowns) => {
    const groups = unknowns.map(() => []);
    for (const placed of problem.effects.obligations) {
      const { variables, positions } = namedIn(placed.value);
      if (variables.some(item => forced.some(variableIs(item)))) continue;
      const last = Math.max(-1,
        ...variables.map(item => unknowns.findIndex(({ kind, key }) =>
          kind === 'effects' && variableIs(item)(key))),
        ...positions.map(item => unknowns.findIndex(({ kind, key }) =>
          kind === 'marks' && positionIs(item)(key))));
      if (last >= 0) groups[last].push(placed);
    }
    return groups.map(obligations =>
      ({ ...problem, effects: { ...problem.effects, obligations } }));
  };

  const search = (problem, labels, { prune, first = false }) => {
    const { forced, unknowns } = unknownsOf(problem, labels);
    const ready = readyAt(problem, forced, unknowns);
    const refusals = {};
    const found = [];
    let whole = 0;
    const visit = chosen => {
      if (first && found.length > 0) return;
      const input = packageOf(problem, unknowns, chosen);
      if (chosen.length === unknowns.length) {
        whole += 1;
        const verdict = cases.describe(cases.validate(problem, input));
        if (verdict === 'Right') found.push(input);
        else refusals[verdict] = (refusals[verdict] ?? 0) + 1;
        return;
      }
      if (prune && chosen.length > 0) {
        const part = ready[chosen.length - 1];
        if (part.effects.obligations.length > 0 && cases.describe(
          cases.judge(part, input)) !== 'Right') return;
      }
      for (const value of unknowns[chosen.length].values)
        visit([...chosen, value]);
    };
    visit([]);
    return { passing: found.length, whole, refusals,
      size: unknowns.reduce((n, { values }) => n * values.length, 1) };
  };

  return { cases,
    judged: (source, name, labels) =>
      search(cases.problemOf(source, name), labels, { prune: true }),
    // Stops at the first package that passes.
    somePasses: (source, name, labels) =>
      search(cases.problemOf(source, name), labels,
        { prune: true, first: true }).passing > 0,
    exhaustive: (source, name, labels) =>
      search(cases.problemOf(source, name), labels, { prune: false }) };
};
