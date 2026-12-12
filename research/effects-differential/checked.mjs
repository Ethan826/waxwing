// The compiled modules the differential's units check, by short name
// below Features.Check.Strategy.Effects. A leaf: it loads no compiled
// module, so the coverage child (coverage-run.mjs) can name the
// modules before coverage starts.

/** The checked modules, by short name. */
export const checkedModules = ['Term', 'Rows', 'Equal', 'Handler',
  'Consume', 'Sites']
/** A checked module's full name. */
export const moduleName = name => `Features.Check.Strategy.Effects.${name}`
