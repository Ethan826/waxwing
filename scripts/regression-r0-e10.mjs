// Regression rows for the E10 check (docs/plans/
// 2026-12-27-e10-body-rows.md), spread into allRows; probes in
// test/regression-r0-e10.mjs. Each gives one place's body another row,
// first in the live checker, then in what generation records. The live
// checker's deferred expression has its row in scripts/regression-fx.mjs,
// fx-defer-unified; `defer-consumes` breaks its link to the outer row.
// `recorded-table` records a wrong row in the table alone.
const check = 'src/Features/Check';
const generate = `${check}/Generate`;
const row = (side, place, message, edits) => {
  const name = `r0-e10-${side}-${place}`;
  return { name, edits, probe: name, message };
};
const edit = (file, needle, replacement) => ({ file, needle, replacement });
const live = (place, ...edits) =>
  row('live', place, /accepted a body its row refuses/, edits);
const recorded = (place, ...edits) =>
  row('recorded', place, /a package passes for a body its row refuses/, edits);

const liveRows = [
  // Every declaration's open row is inferred, as only `main`'s is.
  live('function', edit(`${check}/Function.purs`,
    '  scoped row = if function.name == "main" then mainRow row else row\n',
    '  scoped = mainRow\n')),
  // The body's row is `f L` and a fresh tail, not the outer row.
  live('with',
    edit(`${check}/Install.purs`,
      '  bodyValue ← infer (installing frame) (registered frame framed) body\n',
      '  bodyValue ← infer (installing frame (Hole framed.next))\n'
        + '    ((registered frame framed) { next = framed.next + 1 })\n'
        + '    body\n'),
    edit(`${check}/Install.purs`, '  installing frame = env\n'
      + '    { current = prepend (withMark frame label) env.current\n',
    '  installing frame tail = env\n    { current = Row'
        + ' [ withMark frame label ] (Just tail)\n'),
    edit(`${check}/Install.purs`,
      'import Domain.Checked.Internal (Open)\n',
      'import Domain.Checked.Internal (Open(..))\n')),
  live('handle',
    edit(`${check}/Handle.purs`, '  bodyValue ← infer failing state body\n',
      '  bodyValue ← infer failing (state { next = state.next + 1 }) body\n'),
    edit(`${check}/Handle.purs`,
      '    { current = withFailures clauses env.current\n',
      '    { current = withFailures clauses'
        + ' (Row [] (Just (Hole state.next)))\n'),
    edit(`${check}/Handle.purs`, "import Data.Maybe (maybe')\n",
      "import Data.Maybe (Maybe(..), maybe')\n")),
  // The body runs in the row around the lambda, not in its arrow's.
  live('lambda', edit(`${check}/Lambda.purs`,
    '        , current = row\n', '        , current = env.current\n')),
  // The deferred row is consumed into itself, not the enclosing row. The
  // body's own row is fx-defer-unified's.
  live('defer-consumes',
    edit(`${check}/Defer.purs`, '    , target: env.current\n',
      '    , target: row\n'),
    edit(`${check}/Defer.purs`, '            , current: env.current\n',
      '            , current: row\n')),
  // The clause runs in the row around the handler, not in its own.
  live('clause', edit(`${check}/ClauseBody.purs`,
    '      { current = row\n', '      { current = const env.current row\n'))
];

const recordedRows = [
  recorded('function', edit(`${generate}/Body.purs`,
    '  if isEntry function then maybe (pure row) tailed row.tail'
      + ' else pure row\n',
    '  maybe (pure row) tailed row.tail\n')),
  recorded('with',
    edit(`${generate}/Effect.purs`,
      '  inside ← enter bodyPath (framed path handlerPart.marked'
        + ' context.ambient)\n    context\n',
      '  inside ← enter bodyPath\n    (framed path handlerPart.marked'
        + ' (ownRow EffectOf path))\n    context\n'
        + '  effected (mintedAt path [ EffFresh path EffectOf ] [])\n'),
    edit(`${generate}/Effect.purs`,
      'import Features.Check.Generate.Ambient (enter, framed)\n',
      'import Features.Check.Generate.Ambient (enter, framed, ownRow)\n')),
  recorded('handle',
    edit(`${generate}/Failure.purs`,
      '(failing context.tables clauses context.ambient)\n',
      '(failing context.tables clauses (ownRow EffectOf path))\n'
        + '  effected (mintedAt path [ EffFresh path EffectOf ] [])\n'),
    edit(`${generate}/Failure.purs`,
      'import Domain.Recorded.Effect\n  ( Fixed(..)\n',
      'import Domain.Recorded.Effect\n  ( ERole(..)\n  , EVar(..)\n'
        + '  , Fixed(..)\n'),
    edit(`${generate}/Failure.purs`,
      'import Features.Check.Generate.Ambient (enter, failing)\n',
      'import Features.Check.Generate.Ambient (enter, failing, ownRow)\n'
        + 'import Features.Check.Generate.Minted (mintedAt)\n'
        + 'import Features.Check.Generate.Gen (effected)\n')),
  recorded('lambda',
    edit(`${generate}/Control.purs`,
      '  inside ← enter bodyPath (ownRow EffectOf path)\n',
      '  inside ← enter bodyPath context.ambient\n'),
    edit(`${generate}/Control.purs`,
      'import Features.Check.Generate.Ambient (enter, ownRow)\n',
      'import Features.Check.Generate.Ambient (enter)\n')),
  recorded('defer',
    edit(`${generate}/Block.purs`,
      '  inside ← enter valuePath (ownRow EffectOf path) context\n',
      '  inside ← enter valuePath context.ambient context\n'),
    edit(`${generate}/Block.purs`,
      'import Features.Check.Generate.Ambient (enter, ownRow)\n',
      'import Features.Check.Generate.Ambient (enter)\n')),
  recorded('clause', edit(`${generate}/HandlerClause.purs`,
    '  inside ← enter bodyPath (ownRow (Clauses site.clause) site.handler)\n',
    '  inside ← enter bodyPath (const context.ambient\n'
      + '    (ownRow (Clauses site.clause) site.handler))\n'))
];

const tableRow = row('recorded', 'table',
  /the recorded row is not the one its body consumes into/,
  [edit(`${generate}/Ambient.purs`,
    'context { ambient = row } <$ ambientAt path row\n',
    'context { ambient = row }\n  <$ ambientAt path context.ambient\n')]);

export const r0E10Rows = [...liveRows, ...recordedRows, tableRow];
