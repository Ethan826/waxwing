// Wire arms for the recorded problem's types that reach the pinned walks
// (test/r0-wire.mjs): Domain.Recorded.Effect, .Origin, .Rule, .Atom and
// Domain.Row. Every constructor of each type, as its `data` declaration
// in src lists them, in that order; each arm is [class, name, fields],
// the class from the injected build. Newtypes (Path, VarId, TypeId,
// EffectId, FunctionId, the rule numbers) erase at runtime and have no
// arm.
import { none, one, two, three } from './r0-wire-fields.mjs';

export const recordedArms = async load => ({
  ...effectArms(await load('Domain.Recorded.Effect')),
  ...originArms(await load('Domain.Recorded.Origin'),
    await load('Domain.Recorded.Rule')),
  ...atomArms(await load('Domain.Recorded.Atom')),
  'Row.EffectRef': effectRefArms(await load('Domain.Row'))
});

// Domain.Recorded.Effect (src/Domain/Recorded/Effect.purs).
const effectArms = E => ({
  'Effect.EVar': [[E.EffRigid, 'EffRigid', one],
    [E.EffFresh, 'EffFresh', two]],
  'Effect.ERole': [[E.EffInst, 'EffInst', one], [E.EffectOf, 'EffectOf', none],
    [E.ResultClauses, 'ResultClauses', none],
    [E.HandlerInference, 'HandlerInference', none],
    [E.HandlerClauses, 'HandlerClauses', none], [E.Clauses, 'Clauses', one],
    [E.AnnotationClauses, 'AnnotationClauses', two], [E.Stage, 'Stage', one],
    [E.OpenedRow, 'OpenedRow', none], [E.EntryTail, 'EntryTail', none]],
  'Effect.Fixed': [[E.FixedN, 'FixedN', none], [E.FixedM, 'FixedM', none],
    [E.FixedRigid, 'FixedRigid', one]],
  'Effect.Position': [[E.Frame, 'Frame', one], [E.Literal, 'Literal', one],
    [E.Opened, 'Opened', two], [E.Annotation, 'Annotation', three],
    [E.Instantiated, 'Instantiated', two]],
  'Effect.MarkRef': [[E.Written, 'Written', one], [E.At, 'At', one]],
  'Effect.MTy': [[E.MBase, 'MBase', one], [E.MVar, 'MVar', one],
    [E.MArrow, 'MArrow', three], [E.MRecord, 'MRecord', two],
    [E.MData, 'MData', three], [E.MHandler, 'MHandler', two]],
  'Effect.SiteKind': [[E.AtCall, 'AtCall', none],
    [E.AtPerform, 'AtPerform', none], [E.AtApply, 'AtApply', none],
    [E.AtPipe, 'AtPipe', none], [E.AtStage, 'AtStage', one],
    [E.AtCallback, 'AtCallback', none], [E.AtDefer, 'AtDefer', none],
    [E.AtFail, 'AtFail', none], [E.AtInstalledC, 'AtInstalledC', none],
    [E.AtDeferredRow, 'AtDeferredRow', none],
    [E.ClauseIntoR, 'ClauseIntoR', one], [E.ClauseIntoC, 'ClauseIntoC', one],
    [E.InstallR, 'InstallR', none]],
  'Effect.UnsupportedKind': [[E.OperationWithRow, 'OperationWithRow', two],
    [E.UnframedInstall, 'UnframedInstall', none]],
  'Effect.Obligation': [[E.Equal, 'Equal', two], [E.Consume, 'Consume', one],
    [E.HandlerLit, 'HandlerLit', one], [E.Install, 'Install', one],
    [E.Defer, 'Defer', one], [E.Entry, 'Entry', one],
    [E.FailConcrete, 'FailConcrete', one],
    [E.Unsupported, 'Unsupported', one]],
  'Effect.Provenance': [[E.BesideAtom, 'BesideAtom', two],
    [E.AtSite, 'AtSite', one], [E.InRecord, 'InRecord', one]],
  'Effect.RecordTable': [[E.InInstances, 'InInstances', none],
    [E.InAnnotations, 'InAnnotations', none], [E.InNodes, 'InNodes', none],
    [E.InAmbient, 'InAmbient', none], [E.InSignature, 'InSignature', none],
    [E.InDeclarations, 'InDeclarations', none],
    [E.InDeclaredLists, 'InDeclaredLists', none],
    [E.InCoverage, 'InCoverage', none]],
  'Effect.SiteRole': [[E.ClauseBody, 'ClauseBody', none],
    [E.WithNode, 'WithNode', none], [E.Consumed, 'Consumed', two],
    [E.DeferRegistration, 'DeferRegistration', none],
    [E.DeferInto, 'DeferInto', none], [E.EntryRow, 'EntryRow', none],
    [E.PayloadHead, 'PayloadHead', none],
    [E.UnsupportedOperation, 'UnsupportedOperation', none],
    [E.UnframedWith, 'UnframedWith', none],
    [E.LiteralSite, 'LiteralSite', none],
    [E.InstallSite, 'InstallSite', none]]
});

// Domain.Recorded.Origin and .Rule (RuleId, which Origin re-exports, is
// read from its defining module; the class is the same).
const originArms = (O, R) => ({
  'Origin.PathRoot': [[O.InBody, 'InBody', none],
    [O.InConstraints, 'InConstraints', none],
    [O.InParameters, 'InParameters', none], [O.InResult, 'InResult', none],
    [O.InJoined, 'InJoined', none]],
  'Origin.Step': [[O.Named, 'Named', one], [O.Index, 'Index', one]],
  'Rule.RuleId': [[R.SigRule, 'SigRule', one], [R.ExprRule, 'ExprRule', one],
    [R.PatternRule, 'PatternRule', one]]
});

// Domain.Recorded.Atom (src/Domain/Recorded/Atom.purs).
const atomArms = A => ({
  'Atom.Var': [[A.RigidVar, 'RigidVar', one], [A.FreshVar, 'FreshVar', two]],
  'Atom.Role': [[A.Inst, 'Inst', one], [A.Res, 'Res', none],
    [A.Param, 'Param', one], [A.Field, 'Field', one], [A.Rest, 'Rest', none],
    [A.Upd, 'Upd', one], [A.UpdRest, 'UpdRest', one],
    [A.Spread, 'Spread', one]],
  'Atom.RTExpr': [[A.Base, 'Base', one], [A.Arrow, 'Arrow', two],
    [A.TVar, 'TVar', one], [A.Record, 'Record', two], [A.App, 'App', two]],
  'Atom.Base': [[A.IntBase, 'IntBase', none], [A.BoolBase, 'BoolBase', none],
    [A.TextBase, 'TextBase', none], [A.UnitBase, 'UnitBase', none],
    [A.DataBase, 'DataBase', one]],
  'Atom.Head': [[A.DataHead, 'DataHead', one],
    [A.HandlerHead, 'HandlerHead', one]],
  'Atom.OutsideKind': [[A.EffectArgument, 'EffectArgument', none],
    [A.DataOverRecords, 'DataOverRecords', none],
    [A.DataApplication, 'DataApplication', none],
    [A.HandlerType, 'HandlerType', none], [A.FailFamily, 'FailFamily', none],
    [A.Deferred, 'Deferred', none],
    [A.LocalGeneralization, 'LocalGeneralization', none]]
});

// Domain.Row's EffectRef (src/Domain/Row.purs).
const effectRefArms = Row => [[Row.UserEffect, 'UserEffect', one],
  [Row.FailEffect, 'FailEffect', none],
  [Row.ConsoleEffect, 'ConsoleEffect', none]];
