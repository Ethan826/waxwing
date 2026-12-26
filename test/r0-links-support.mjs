// The H5e and H5f checks (docs/plans/2026-12-26-h5e-h5f-links.md): a
// checked program with its effect rows and marks blanked (L1), or with
// its holes settled by the validator's defaults (L2), what lowering
// makes of it, and the types a resolved program writes (L4). `linksFrom`
// takes a loader and loads nothing itself, so a regression probe can run
// the same checks over a defective build. Values are rebuilt within one
// build, so constructors are recognized by class (AGENTS.md, live
// values); nothing here is written to a fixture.
const tyClasses = ['TInt', 'TBool', 'TData', 'TVar', 'TFun', 'TUnit',
  'THandler', 'TText', 'TRecord'];

export const linksFrom = async load => {
  const Type = await load('Domain.Type');
  const Row = await load('Domain.Row');
  const Checked = await load('Domain.Checked.Internal');
  const Syntax = await load('Domain.Syntax');
  const Atom = await load('Domain.Recorded.Atom');
  const ReadBack = await load('Features.Check.Strategy.ReadBack.Type');
  const { imageType } = await load('Features.Check.Generate.Elab.Image');
  const { specializeWith, specializationKeys } =
    await load('Features.Specialize');
  const { keyed } = await load('Format.Go.Families');
  const { emit } = await load('Format.Go');
  const { wire } = await load('Format.Diagnostic');
  const { parse } = await load('Format.Parse');
  const { resolve } = await load('Features.Resolve');
  const { check } = await load('Features.Check');
  const { Right } = await load('Data.Either');
  const { Nothing } = await load('Data.Maybe');
  const { mentionsTypeVariable } = await load('Domain.Type.Parts');
  const { unnumberedMentionsTypeVariable } =
    await load('Domain.Checked.Unnumbered');

  const isType = value => tyClasses.some(name => value instanceof Type[name]);

  // `change(value, rebuild)` gives a replacement, or undefined to rebuild
  // the value from its parts; an unchanged value keeps its identity, and
  // a value reached twice is rebuilt once.
  const rebuiltBy = change => {
    const done = new Map();
    const rebuild = value => {
      if (value === null || typeof value !== 'object') return value;
      if (!done.has(value))
        done.set(value, change(value, rebuild) ?? parts(value));
      return done.get(value);
    };
    const parts = value => {
      if (Array.isArray(value)) return value.map(rebuild);
      const copy = Object.create(Object.getPrototypeOf(value));
      for (const key of Object.keys(value)) copy[key] = rebuild(value[key]);
      return copy;
    };
    return rebuild;
  };

  // L1: every row closed and empty, every remaining label mark N, in the
  // types and in the written syntax lowering walks beside a field's type.
  // One fact is kept, whether the function is generic: lowering decides
  // it by any type variable in the signature or the function's own row,
  // rows nested in the signature's types included (Seeds.purs
  // `monomorphic`). A function generic today gets a fixed own row that
  // says so and holds nothing else of the original.
  const generic = new Row.Row([new Row.Label(Row.FailEffect.value,
    [new Type.TVar(new Checked.Rigid(0))], Row.NoFail.value)], Nothing.value);
  const isGeneric = ({ parameters, result, row }) =>
    [...parameters, result].some(ty => mentionsTypeVariable(ty))
      || unnumberedMentionsTypeVariable(row);
  const isPure = Row.isPure;
  const blanked = program => {
    const found = { rows: 0, marks: 0 };
    const change = (value, rebuild) => {
      if (value instanceof Row.Row) {
        if (!isPure(value)) found.rows += 1;
        return Row.closedRow;
      }
      if (value instanceof Syntax.FunRef) return new Syntax.FunRef(
        value.value0, rebuild(value.value1), Nothing.value,
        rebuild(value.value3));
      if (value instanceof Syntax.THandlerRef) return new Syntax.THandlerRef(
        value.value0, { ...value.value1, mark: Nothing.value,
          arguments: rebuild(value.value1.arguments) }, Nothing.value);
      if (value instanceof Syntax.RowRef)
        return new Syntax.RowRef(value.value0, [], Nothing.value);
      if (!(value instanceof Row.Label)) return undefined;
      if (!(value.value2 instanceof Row.NoFail)) found.marks += 1;
      return new Row.Label(value.value0, rebuild(value.value1),
        Row.NoFail.value);
    };
    const blank = rebuiltBy(change)(program);
    const functions = blank.functions.map((declaration, index) =>
      ({ ...declaration, row: isGeneric(program.functions[index]) ? generic
        : Row.closedRow }));
    return { program: { ...blank, functions }, ...found };
  };

  // L2: a type read, settled and turned back; a slot by its own sort.
  const settledAt = sort => ty => {
    const turned = imageType(ReadBack.settled(ReadBack.readSorted(sort)(ty)));
    if (!(turned instanceof Right))
      throw new Error('a checked type names a problem variable');
    return turned.value0;
  };
  const plainSort = Atom.SortType.value;
  const recordedSort = sort => sort instanceof Syntax.RecordSort
    ? Atom.SortRow.value : plainSort;
  const slotted = (sorts, instantiation) => {
    const slots = sorts.filter(sort => !(sort instanceof Syntax.RowSort));
    if (slots.length !== instantiation.length)
      throw new Error('an instantiation does not match its slots');
    return instantiation.map((ty, index) =>
      settledAt(recordedSort(slots[index]))(ty));
  };
  // Which declaration's variables a node's instantiation fills, and the
  // instantiation's place among the node's parts. An effect declares no
  // sorts and lowering reads its arguments as types (Handlers.purs
  // `layoutOf`), so operations and handlers need no entry.
  const slotsOf = program => [
    [Checked.FunctionRef, 1, node => program.functions[node.value0]],
    [Checked.Call, 1, node => program.functions[node.value0]],
    [Checked.CtorRef, 1, node =>
      program.types[program.ctors[node.value0].owner]],
    [Checked.Construct, 1, node =>
      program.types[program.ctors[node.value0].owner]]
  ];
  const settledProgram = program => {
    const nodes = slotsOf(program);
    const change = (value, rebuild) => {
      if (isType(value)) return settledAt(plainSort)(value);
      const found = nodes.find(([constructor]) =>
        value instanceof constructor);
      if (found === undefined) return undefined;
      const [, place, ownerOf] = found;
      const copy = Object.create(Object.getPrototypeOf(value));
      for (const key of Object.keys(value))
        copy[key] = key === `value${place}`
          ? slotted(ownerOf(value).sorts, value[key]) : rebuild(value[key]);
      return copy;
    };
    return { ...program, functions: rebuiltBy(change)(program.functions) };
  };

  /** How many holes the program's functions hold. */
  const holeCount = program => {
    const seen = new Set();
    const pending = [program.functions];
    let holes = 0;
    while (pending.length > 0) {
      const value = pending.pop();
      if (value === null || typeof value !== 'object' || seen.has(value))
        continue;
      seen.add(value);
      if (value instanceof Checked.Hole) holes += 1;
      pending.push(...Object.values(value));
    }
    return holes;
  };

  /** The program with only the functions lowering visits. */
  const visited = program => {
    const keys = specializationKeys(program);
    const reached = new Set(keys instanceof Right ? keys.value0
      .filter(key => key.function).map(key => key.declaration) : []);
    return { ...program, functions: program.functions.filter(({ id }) =>
      reached.has(id)) };
  };

  /** What lowering gives: the Go text, or the diagnostic. */
  const lowered = (program, representative = Type.TInt.value) => {
    const made = specializeWith(representative)(program);
    const kept = made instanceof Right ? keyed(made.value0) : made;
    return kept instanceof Right ? { go: emit(kept.value0) }
      : { refused: wire(kept.value0) };
  };

  const resolvedOf = source => {
    const parsed = parse(source);
    const program = parsed instanceof Right ? resolve(parsed.value0) : parsed;
    return program instanceof Right ? program.value0 : null;
  };
  /** The checked program of a source, or null. */
  const checkedOf = source => {
    const program = resolvedOf(source);
    const found = program === null ? null : check(program);
    return found instanceof Right ? found.value0 : null;
  };

  /** Every type a resolved program writes, each object once: outermost
   * types only, their parts being reached through them. */
  const writtenTypes = program => {
    const seen = new Set();
    const found = [];
    const pending = [program.ctors, program.effects, program.functions];
    while (pending.length > 0) {
      const value = pending.pop();
      if (value === null || typeof value !== 'object' || seen.has(value))
        continue;
      seen.add(value);
      if (isType(value)) found.push(value);
      else pending.push(...Object.values(value));
    }
    return found;
  };

  return { Type, blanked, settledProgram, holeCount, visited, lowered,
    resolvedOf, checkedOf, writtenTypes };
};
