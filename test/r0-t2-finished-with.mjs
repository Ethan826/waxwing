// R036 (2) through the wire arms (BACKLOG PIN004, Waxwing-11 ruling 4):
// `recheck`'s `trace` is `Either TraceFault Traced`, read with the
// reader of the build that made it (test/r0-wire.mjs `readerOf`), never
// by class name or position. `finishedWith(reader)(trace, where)` gives
// the `Right` payload, the same object; a `Left` throws naming the fault
// and its meta, as test/r0-t2-finished.mjs `finished` does (kept, with
// its layout reads, for test/r0-t2-trace-inert.mjs; BACKLOG PIN005).
export const finishedWith = ({ nameOf, fieldOf }) =>
  (trace, where = 'trace') => {
    if (nameOf(trace) === 'Right') return fieldOf(trace, 'value');
    const fault = fieldOf(trace, 'value');
    throw new Error(`${where}: the trace did not finish `
      + `(${nameOf(fault)} ${JSON.stringify(fieldOf(fault, 'meta'))})`);
  };
