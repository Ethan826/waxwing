// Regression probes for the E10 check (docs/plans/
// 2026-12-27-e10-body-rows.md), imported through
// test/regression-probes.mjs; rows in scripts/regression-r0-e10.mjs. Each
// takes one place's bad program (test/e10-programs.mjs) and runs it
// through the compiler under test: the live checker must refuse it, or no
// package of the grammar may pass for what generation records.
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { e10Program } from './e10-programs.mjs';
import { packagesFrom } from './e10-packages.mjs';
import { fail, passed, toolkit } from './regression-r0-amin-support.mjs';

const live = place => async context => {
  const { compile } =
    await import(pathToFileURL(resolve(context.compilerPath)));
  const result = compile(e10Program(place).bad);
  if (result.constructor.name === 'Right')
    fail(`${place}: accepted a body its row refuses`);
  if (result.value0.problem.constructor.name === 'Internal')
    fail(`${place}: an internal error, not a refusal`);
  passed(context);
};

const recorded = place => async context => {
  const { load } = await toolkit(context);
  const { somePasses } = await packagesFrom(load);
  const { bad, name, labels } = e10Program(place);
  if (somePasses(bad, name, labels))
    fail(`${place}: a package passes for a body its row refuses`);
  passed(context);
};

// Each place's program; an open row is what the function faults loosen.
const places = { function: 'function, open row', with: 'with',
  handle: 'handle', lambda: 'lambda', clause: 'clause' };
const probesFor = (side, probe, programs) => Object.fromEntries(
  Object.entries(programs).map(([place, program]) =>
    [`r0-e10-${side}-${place}`, probe(program)]));

export const r0E10Probes = {
  ...probesFor('live', live, { ...places, defer: 'defer' }),
  ...probesFor('recorded', recorded,
    { ...places, defer: 'deferred failure' })
};
