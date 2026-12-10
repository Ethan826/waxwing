// The canonical text of plain data (test/r0-canonical.mjs re-exports
// it), kept apart so a module that must load nothing from this
// checkout's output/ (test/r0-online-support.mjs,
// test/r0-witness-support.mjs; PIN004, correction F1) can import it:
// test/r0-canonical.mjs loads the decoder over output/.

// JSON with every object's keys sorted. Depth follows nesting only:
// spines are arrays (test/r0-canonical.mjs).
export const stableStringify = value => JSON.stringify(value,
  (key, found) => (found && typeof found === 'object'
    && !Array.isArray(found)
    ? Object.fromEntries(Object.keys(found).sort()
      .map(name => [name, found[name]]))
    : found));
