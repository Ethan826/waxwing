// H5f's comparison as plain data (docs/plans/2026-12-26-h5e-h5f-links.md,
// L4): a marked type, erased, against a plain recorded type, both already
// read by `shape` (test/regression-r0-amin-support.mjs). It loads no
// compiled module, so the corpus check and the regression probes, which
// run on another build, use this one function. Record tails are compared
// as sets with repeats; test/r0-marked-erase.mjs and the Lean tables
// compare their order.
const key = JSON.stringify;
const byLabel = (left, right) => {
  const [one, other] = [left.Tuple[0], right.Tuple[0]];
  return one < other ? -1 : one > other ? 1 : 0;
};
const sortedTails = tails => [...tails].sort((left, right) =>
  key(left) < key(right) ? -1 : key(left) > key(right) ? 1 : 0);

const forms = {
  MBase: ([base]) => ({ Base: [base] }),
  MVar: ([variable]) => ({ TVar: [variable] }),
  MArrow: ([parameter, , result]) =>
    ({ Arrow: [erased(parameter), erased(result)] }),
  MRecord: ([fields, tails]) => ({ Record: [fields.map(({ Tuple }) =>
    ({ Tuple: [Tuple[0], erased(Tuple[1])] })).sort(byLabel), tails] }),
  MData: ([id, given, rows]) => given.length === 0 && rows.length === 0
    ? { Base: [{ DataBase: [id] }] }
    : { App: [{ DataHead: [id] }, given.map(erased)] },
  MHandler: ([label]) =>
    ({ App: [{ HandlerHead: [label.effect] }, label.args.map(erased)] })
};
const erased = marked => {
  const [name] = Object.keys(marked);
  return forms[name](marked[name]);
};
const settledOrder = value => {
  if (value === null || typeof value !== 'object') return value;
  if (Array.isArray(value)) return value.map(settledOrder);
  if ('Record' in value) return { Record: [settledOrder(value.Record[0]),
    sortedTails(value.Record[1])] };
  return Object.fromEntries(Object.entries(value).map(([name, part]) =>
    [name, settledOrder(part)]));
};

/** Whether the marked type erases to the plain one. */
export const agrees = (marked, plain) =>
  key(settledOrder(erased(marked))) === key(settledOrder(plain));
