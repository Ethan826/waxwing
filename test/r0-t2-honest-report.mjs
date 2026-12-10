// Tranche 2 Task 13 (design §I Task 8; dossier §18.155 (7), (8)): every
// online candidate's honest package through I3 and the trusted A2
// validator (`validate`, non-minting), beside today's G0-only `certify`.
// `honestReport(load)(sources)` gives one row per candidate: `at`
// (origin#declaration), `read` ('package' or the read fault), `i3`
// ('ok', a `Malformed` reason, or null without a package), `validate`
// ('validated', the refusal, or null), `certify` ('accepted' or the
// refusal), `sameG0` (validate's refusal equals certify's, by the
// refusal's own Eq) and `stages` (test/r0-t2-honest-stages.mjs). It
// takes a loader, so a regression probe reads the compiler under test
// only, and the stage check to use (`stagesCheck` unless another is
// injected, as the stage probe does to see every package refused), and
// the refusals' text (`refusalTextOf` unless another is injected, as
// .build/legacy-check.mjs does to compare the legacy text with the
// historical pin, PIN001 step 2).
// Corpus-observed when run over the corpus; nothing here is a soundness
// claim.
import { budget, onlineFrom } from './r0-online-support.mjs';
import { stagesCheck } from './r0-t2-honest-stages.mjs';
import { readerOf, refusalTextOf } from './r0-wire.mjs';
import { wireOf, wireOfValue } from './r0-wire-read.mjs';

export const honestReport = async (load, checkStages = stagesCheck,
  textOf = refusalTextOf) => {
  // PIN002 (Waxwing-10): this build's values named and read through the
  // wire arms (test/r0-wire.mjs `readerOf`), never by class name or
  // position: the certify inputs and the `Either` payloads below.
  const { nameOf: named, fieldOf: field } = await readerOf(load);
  const value = result => field(result, 'value');
  // A refusal or fault as JSON text in the named wire format, e.g.
  // `{"Declined":{"kind":{"UnframedInstall":{}}}}`: test/r0-wire.mjs
  // `refusalTextOf` over this build's classes (PIN001 step 2); a
  // constructor it does not list throws naming its path.
  const refusalText = await textOf(load);
  const online = await onlineFrom(load);
  const { parse } = await load('Format.Parse');
  const { resolve } = await load('Features.Resolve');
  const Generate = await load('Features.Check.Generate');
  const Inputs = await load('Features.Check.Generate.Inputs');
  const Elaborating = await load('Domain.Elaborating');
  const Online = await load('Features.Check.Strategy.Online');
  const Function = await load('Features.Check.Function');
  const { functional } = await load('Features.Check.Functional');
  const RB = await load('Features.Check.Strategy.ReadBack');
  const Package = await load('Features.Check.Strategy.ReadBack.Package');
  const Malformed = await load('Features.Check.Strategy.Effects.Malformed');
  const Substitution = await load('Features.Check.Strategy.Substitution');
  const Search = await load('Domain.Verdict.Search');
  const stages = await checkStages(load);
  const sameRefusal = (left, right) =>
    Search.eqCheckRefusal.eq(left)(right);

  const programOf = source => {
    const parsed = parse(source);
    if (named(parsed) !== 'Right') return null;
    const found = resolve(value(parsed));
    return named(found) === 'Right' ? value(found) : null;
  };

  const verdicts = (problem, live, found) => {
    const today = Substitution.substitutionOnly(problem)(found.unsettled);
    const readBack = value(RB.readBack(problem)(live.function));
    const read = Package.readEffects(problem)(readBack)(live.function)(
      live.state.subst.marks)(live.trace);
    const row = { read: 'package', i3: null, validate: null,
      certify: named(today) === 'Right' ? 'accepted'
        : refusalText(value(today)),
      sameG0: false, stages: [] };
    if (named(read) === 'Left')
      return { ...row, read: refusalText(value(read)) };
    const pkg = value(read);
    const bad = Malformed.malformed(problem)(pkg);
    const checked = Substitution.validate(problem)(pkg);
    const validated = named(checked) === 'Right';
    return { ...row,
      i3: named(bad) === 'Just' ? refusalText(value(bad)) : 'ok',
      validate: validated ? 'validated' : refusalText(value(checked)),
      sameG0: !validated && named(today) === 'Left'
        && sameRefusal(value(checked), value(today)),
      stages: stages(problem, live, pkg,
        validated ? value(checked).completed : null) };
  };

  return sources => {
    const rows = [];
    for (const { origin, source } of sources) {
      const program = programOf(source);
      if (program === null) continue;
      const inputs = Inputs.generationInputs(program);
      for (const decl of program.functions) {
        const generated = Generate.generate(inputs.tables)(
          inputs.signatures)(decl);
        if (named(generated) !== 'Right') continue;
        const problem = Elaborating.problem(value(generated));
        const found = Online.onlineSearch(online.contextOf(program))(
          budget)(problem);
        if (named(found) !== 'Candidate') continue;
        const live = value(Function.recheck(functional(program.ctors))(
          program)(decl));
        rows.push({ at: `${origin}#${decl.name}`, origin,
          ...verdicts(problem, live, field(found, 'certificate')) });
      }
    }
    return rows;
  };
};

// Counts per outcome over some rows: the read-back's, I3's, the
// validator's and certify's, each keyed by its text.
export const outcomeCounts = rows => {
  const tally = key => {
    const out = {};
    for (const row of rows) {
      const value = String(row[key]);
      out[value] = (out[value] ?? 0) + 1;
    }
    return Object.fromEntries(Object.entries(out).sort());
  };
  return { candidates: rows.length, read: tally('read'), i3: tally('i3'),
    validate: tally('validate'), certify: tally('certify'),
    validateKinds: kinds(rows, 'validate'),
    certifyKinds: kinds(rows, 'certify') };
};

// A verdict's kind: its wire name and those of its fields that are
// constructors (`NotCertifiable ForcedTail`), or the text itself where
// it is not the wire form (`validated`, `accepted`).
const kindOf = text => {
  const found = wireOf(text);
  return found === null ? String(text) : [found.wire,
    ...Object.values(found.fields).map(wireOfValue)
      .filter(inner => inner !== null).map(inner => inner.wire)].join(' ');
};

// The same, keyed by the verdict's kind only.
const kinds = (rows, key) => {
  const out = {};
  for (const row of rows) {
    const value = kindOf(row[key]);
    out[value] = (out[value] ?? 0) + 1;
  }
  return Object.fromEntries(Object.entries(out).sort());
};

// Both denominators (design §A): the effect pin's sources (its 2,832
// candidates) are read once, and the corpus loader's (2,823) are the
// rows whose origin `loadCorpus` holds. Each with its origins, which
// ruling (7)'s admission reads to know which approved entries it holds.
export const pinFile = 'test/fixtures/r0/t2-honest.json';

export const denominators = async load => {
  const { sourcesOf } = await import('./r0-effects-pin-run.mjs');
  const { loadCorpus } = await import('./r0-corpus.mjs');
  const sources = await sourcesOf();
  const corpus = new Set((await loadCorpus()).map(entry => entry.origin));
  const rows = (await honestReport(load))(sources);
  return {
    'corpus loader': { origins: corpus,
      rows: rows.filter(row => corpus.has(row.origin)) },
    'effect pin': { origins: new Set(sources.map(entry => entry.origin)),
      rows }
  };
};
