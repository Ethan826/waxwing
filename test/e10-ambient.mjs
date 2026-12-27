// The recorded table of body rows (E11) against the obligations (E2): each
// expression that consumes into its body's row must name the row the table
// holds for the innermost body around it. The validator does not compare
// the two (docs/plans/2026-12-27-e10-body-rows.md, corrections).
import { shape } from './regression-r0-amin-support.mjs';

// The sites whose target is the body's own row.
const bodySites = ['AtCall', 'AtStage', 'AtApply', 'AtPipe', 'AtPerform',
  'AtCallback', 'AtFail', 'AtDefer', 'InstallR', 'AtInstalledC'];
const text = JSON.stringify;
const encloses = (body, path) => text(body.root) === text(path.root)
  && body.steps.every((step, index) => text(step) === text(path.steps[index]));

// Which of the six places a body's path belongs to: its last two names.
const places = { '': 'function', 'With body': 'with',
  'Handle body': 'handle', 'Lambda body': 'lambda',
  'Defer value': 'defer', 'clauses body': 'clause' };
const placeOf = path => places[path.steps.flatMap(step => step.Named ?? [])
  .slice(-2).join(' ')];

// One entry for each such obligation; a body that consumes nothing has none.
export const bodyTargets = (effects, entries) => {
  const bodies = entries(effects.ambient);
  return effects.obligations.map(({ value, provenance }) =>
    ({ value: shape(value), at: shape(provenance).AtSite?.[0] }))
    .filter(({ value }) => value.Consume !== undefined
      && bodySites.includes(Object.keys(value.Consume[0].site)[0]))
    .map(({ value, at }) => {
      const around = bodies.filter(([body]) => encloses(body, at.path))
        .sort(([left], [right]) => right.steps.length - left.steps.length);
      return { place: around[0] && placeOf(around[0][0]),
        target: value.Consume[0].target, recorded: around[0]?.[1] };
    });
};

export const strayTargets = (effects, entries) =>
  bodyTargets(effects, entries).filter(({ target, recorded }) =>
    text(target) !== text(recorded));
