// H5f's comparison as plain data (docs/plans/2026-12-26-h5e-h5f-links.md,
// L4): a marked type, erased, against a plain recorded type, both already
// read by `shape` (test/regression-r0-amin-support.mjs). It loads no
// compiled module, so the corpus check and the regression probes, which
// run on another build, use this one function. The erased side's record
// tails are put in `Ord Var` order, as recording does; the plain side is
// compared as it stands.
const key = JSON.stringify;
const byLabel = (left, right) => {
  const [one, other] = [left.Tuple[0], right.Tuple[0]];
  return one < other ? -1 : one > other ? 1 : 0;
};
// `Ord Var` for the tails of one use or one declaration: declared
// variables first, each kind by its variable's number.
const rankOf = tail => {
  if ('RigidVar' in tail) return [0, tail.RigidVar[0], ''];
  const [path, role] = tail.FreshVar;
  if (!('Inst' in role)) throw new Error('a tail that names no variable');
  return [1, role.Inst[0], key(path)];
};
const byVariable = (left, right) => {
  const [one, other] = [rankOf(left), rankOf(right)];
  if (one[0] === 1 && other[0] === 1 && one[2] !== other[2])
    throw new Error('tails of two uses in one record');
  return one[0] - other[0] || one[1] - other[1];
};

const forms = {
  MBase: ([base]) => ({ Base: [base] }),
  MVar: ([variable]) => ({ TVar: [variable] }),
  MArrow: ([parameter, , result]) =>
    ({ Arrow: [erased(parameter), erased(result)] }),
  MRecord: ([fields, tails]) => ({ Record: [fields.map(({ Tuple }) =>
    ({ Tuple: [Tuple[0], erased(Tuple[1])] })).sort(byLabel),
    [...tails].sort(byVariable)] }),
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

/** Whether the marked type erases to the plain one. */
export const agrees = (marked, plain) => key(erased(marked)) === key(plain);
