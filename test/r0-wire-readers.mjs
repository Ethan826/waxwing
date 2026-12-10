// Wire arms for the types only the fixture readers name (BACKLOG PIN002,
// Waxwing-10 ruling 7), read one level at a time by `readerOf`
// (test/r0-wire.mjs) and listed in `walkTypes.readers`
// (test/r0-wire-table.mjs), so the three pinned walks' tables do not
// change. Every constructor of each type, as its `data` declaration in
// src lists them; each arm is [class, wire name, field names]
// (test/r0-wire-fields.mjs), the class from the injected build. The
// resolved syntax's arms are in test/r0-wire-resolved.mjs.
import { none } from './r0-wire-fields.mjs';

export const readerArms = async load => ({
  'Reading.Reading': readingArms(
    await load('Features.Check.Decide.Reading')),
  'Generate.GenerationFault': faultArms(
    await load('Features.Check.Generate.Fault')),
  'Strategy.Search': searchArms(await load('Features.Check.Strategy')),
  'Entailed.Reduction': reductionArms(await load('Features.Check.Entailed')),
  'Walk.Node': nodeArms(await load('Features.Check.Strategy.ReadBack.Walk')),
  'Checked.Pattern': [[(await load('Domain.Checked.Internal')).Pattern,
    'Pattern', ['info']]],
  ...staticArms(await load('Domain.Verdict.Static'))
});

const limit = ['limit'];

// src/Features/Check/Decide/Reading.purs: how `decide` reads an attempt.
const readingArms = R => [[R.Declines, 'Declines', ['reason']],
  [R.RanOut, 'RanOut', limit], [R.RefusedComplete, 'RefusedComplete', none],
  [R.RefusedHeuristic, 'RefusedHeuristic', none],
  [R.Searching, 'Searching', none], [R.RefuterRanOut, 'RefuterRanOut', limit],
  [R.NotAStrategy, 'NotAStrategy', none]];

// src/Features/Check/Generate/Fault.purs: generation's own fault (the
// effect and problem pins record its name, `fault:UnknownFunction`).
const faultArms = F => [[F.UnknownFunction, 'UnknownFunction', ['function']],
  [F.UnknownCtor, 'UnknownCtor', ['ctor']],
  [F.UnknownType, 'UnknownType', ['type']],
  [F.UnknownEffect, 'UnknownEffect', ['effect']],
  [F.UnknownBuiltinEffect, 'UnknownBuiltinEffect', none],
  [F.UnknownOperation, 'UnknownOperation', ['effect', 'operation']],
  [F.UnboundLocal, 'UnboundLocal', ['local']],
  [F.PayloadShape, 'PayloadShape', none],
  [F.BinderShape, 'BinderShape', none], [F.ResultShape, 'ResultShape', none],
  [F.VariableSort, 'VariableSort', ['variable']],
  [F.MarkShape, 'MarkShape', none],
  [F.DuplicateEffect, 'DuplicateEffect', ['kind', 'path']],
  [F.MissingSignature, 'MissingSignature', none]];

// src/Features/Check/Strategy.purs: a search's result.
const searchArms = S => [
  [S.Candidate, 'Candidate', ['certificate', 'claim', 'hints']],
  [S.NoCandidate, 'NoCandidate', ['end', 'hints']],
  [S.Inconsistent, 'Inconsistent', ['message']]];

// src/Features/Check/Entailed.purs: an atom's type under reduction.
const reductionArms = E => [[E.Reduced, 'Reduced', ['type']],
  [E.NoUnifier, 'NoUnifier', none],
  [E.OutsideFragment, 'OutsideFragment', none]];

// src/Features/Check/Strategy/ReadBack/Walk.purs: a checked node.
const nodeArms = W => [[W.AtExpr, 'AtExpr', ['expression']],
  [W.AtPattern, 'AtPattern', ['pattern']]];

// src/Domain/Verdict/Static.purs: a static refusal and its codes.
const staticArms = S => ({
  'Static.StaticRefusal': [[S.StaticRule, 'StaticRule', ['code', 'site']],
    [S.Policy, 'Policy', ['code', 'site']]],
  'Static.StaticCode': [[S.StaticArity, 'StaticArity', none],
    [S.StaticEntry, 'StaticEntry', none],
    [S.StaticFieldArity, 'StaticFieldArity', none],
    [S.StaticFunctionNeedsCall, 'StaticFunctionNeedsCall', none],
    [S.StaticTypeArguments, 'StaticTypeArguments', none],
    [S.StaticHandlerMissing, 'StaticHandlerMissing', none],
    [S.StaticHandlerDuplicate, 'StaticHandlerDuplicate', none],
    [S.StaticHandlerOperation, 'StaticHandlerOperation', none],
    [S.StaticFailNeedsConcrete, 'StaticFailNeedsConcrete', none],
    [S.StaticNofailOnFail, 'StaticNofailOnFail', none],
    [S.StaticMarkVariable, 'StaticMarkVariable', none],
    [S.StaticUnbound, 'StaticUnbound', none],
    [S.StaticDuplicate, 'StaticDuplicate', none],
    [S.StaticNotCallable, 'StaticNotCallable', none],
    [S.StaticSort, 'StaticSort', none]],
  'Static.PolicyCode': [[S.PolicySameDisjoint, 'PolicySameDisjoint', none],
    [S.PolicyRepeatedTail, 'PolicyRepeatedTail', none]]
});
