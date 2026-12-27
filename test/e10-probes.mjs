// E10's programs (docs/plans/2026-12-27-e10-body-rows.md): for each place a
// body's row is written, `bad` performs an effect its row does not allow and
// `good` differs from it only in a written row, except in `handle, own
// failure` and `deferred failure`, where the failing expression moves. `name`
// is the declaration judged; every open type is Unit. `inherits` marks a body
// that runs in the row around it, so it has no planted fault of its own.
// `labels` are the effects the package search uses: every effect that `f`'s
// own text names, handled ones included (Log is 0, Ask 1).
// This file is not named `*programs.mjs`, whose exports join the pinned R0
// corpus (test/r0-corpus.mjs).
const prelude = 'effect Log { fn log(): Unit; };\n'
  + 'effect Ask { fn ask(): Unit; };\ntype E = E;\n'
  + 'fn quiet(g: Unit -> Unit with pure): Unit with pure = g(());\n'
  + 'fn loud(g: Unit -> Unit with Log): Unit with Log = g(());\n';
const main = '\nfn main(): Unit = ();\n';
const whole = text => `${prelude}${text}${main}`;
const labelsIn = text => [...(text.includes('Log') ? [0] : []),
  ...(text.includes('Ask') ? [1] : []),
  ...(/\bfail\b/i.test(text) ? ['Fail'] : [])];
const row = (place, text, bad, good, more = {}) => ({ place, name: 'f',
  labels: labelsIn(text(bad)), bad: whole(text(bad)),
  good: whole(text(good)), ...more });

const answer = 'handler Ask { ask() => () }';
export const e10Programs = [
  row('function', effects => `fn f(): Unit${effects} = Log.log();`,
    ' with pure', ' with Log'),
  // The implicit row's variable is the caller's to choose.
  row('function, open row', effects =>
    `fn f(): Unit${effects} = Log.log();`, '', ' with Log + ...r'),
  row('with', effects => `fn f(): Unit with ${effects} = with ${answer} `
    + '{ Ask.ask(); Log.log() };', 'pure', 'Log'),
  row('handle', effects => `fn f(): Unit with ${effects} = `
    + 'handle { Log.log() } { fail(error: E) => () };', 'pure', 'Log'),
  // The body may fail and the clause may not: only the body has `Fail(E)`.
  row('handle, own failure', ([body, clause]) => 'fn f(): Unit with pure = '
    + `handle { ${body} } { fail(error: E) => ${clause} };`,
  ['()', 'Fail.fail(E)'], ['Fail.fail(E)', '()']),
  row('lambda', callee =>
    `fn f(): Unit with Log = ${callee}(fn(u: Unit) => Log.log());`,
  'quiet', 'loud'),
  row('defer', effects => `fn f(): Unit with ${effects} = `
    + '{ defer Log.log(); () };', 'pure', 'nofail Log'),
  // A deferred expression may not fail, whatever the signature allows; the
  // near miss fails outside `defer`.
  row('deferred failure', item => 'fn f(): Unit with Fail(E) = '
    + `{ ${item}Fail.fail(E); () };`, 'defer ', ''),
  row('clause', effects => `fn f(): Handler(Ask with ${effects}) with Log = `
    + 'handler Ask { ask() => Log.log() };', 'pure', 'Log'),
  row('fail clause', effects => `fn f(): Unit with ${effects} = `
    + 'handle { () } { fail(error: E) => Log.log() };', 'pure', 'Log',
  { inherits: true }),
  row('let in a branch', effects => `fn f(): Unit with ${effects} = `
    + 'if true then { let u = Log.log(); u } else ();', 'pure', 'Log',
  { inherits: true })
];

export const e10Program = place =>
  e10Programs.find(program => program.place === place);
