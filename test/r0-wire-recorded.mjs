// Wire arms for the recorded problem's types that reach the pinned walks
// (test/r0-wire.mjs): Domain.Recorded.Effect, .Origin, .Rule, .Atom and
// Domain.Row. Every constructor of each type, as its `data` declaration
// in src lists them, in that order; each arm is [class, wire name, field
// names] (test/r0-wire-fields.mjs), the class from the injected build.
// Newtypes (Path, VarId, TypeId, EffectId, FunctionId, the rule numbers)
// erase at runtime and have no arm.
import { none } from './r0-wire-fields.mjs';

export const recordedArms = async load => ({
  ...effectArms(await load('Domain.Recorded.Effect')),
  ...markedArms(await load('Domain.Recorded.Effect')),
  ...obligationArms(await load('Domain.Recorded.Effect')),
  ...originArms(await load('Domain.Recorded.Origin'),
    await load('Domain.Recorded.Rule')),
  ...atomArms(await load('Domain.Recorded.Atom')),
  'Row.EffectRef': effectRefArms(await load('Domain.Row'))
});

// Domain.Recorded.Effect (src/Domain/Recorded/Effect.purs): variables,
// roles, positions and sites.
const effectArms = E => ({
  'Effect.EVar': [[E.EffRigid, 'EffRigid', ['variable']],
    [E.EffFresh, 'EffFresh', ['path', 'role']]],
  'Effect.ERole': [[E.EffInst, 'EffInst', ['variable']],
    [E.EffectOf, 'EffectOf', none], [E.ResultClauses, 'ResultClauses', none],
    [E.HandlerInference, 'HandlerInference', none],
    [E.HandlerClauses, 'HandlerClauses', none],
    [E.Clauses, 'Clauses', ['index']],
    [E.AnnotationClauses, 'AnnotationClauses',
      ['parameter', 'occurrence']], [E.Stage, 'Stage', ['stage']],
    [E.OpenedRow, 'OpenedRow', none], [E.EntryTail, 'EntryTail', none]],
  'Effect.Position': [[E.Frame, 'Frame', ['path']],
    [E.Literal, 'Literal', ['path']],
    [E.Opened, 'Opened', ['path', 'parameter']],
    [E.Annotation, 'Annotation', ['path', 'parameter', 'mark']],
    [E.Instantiated, 'Instantiated', ['path', 'name']]],
  'Effect.SiteKind': [[E.AtCall, 'AtCall', none],
    [E.AtPerform, 'AtPerform', none], [E.AtApply, 'AtApply', none],
    [E.AtPipe, 'AtPipe', none], [E.AtStage, 'AtStage', ['stage']],
    [E.AtCallback, 'AtCallback', none], [E.AtDefer, 'AtDefer', none],
    [E.AtFail, 'AtFail', none], [E.AtInstalledC, 'AtInstalledC', none],
    [E.AtDeferredRow, 'AtDeferredRow', none],
    [E.ClauseIntoR, 'ClauseIntoR', ['clause']],
    [E.ClauseIntoC, 'ClauseIntoC', ['clause']],
    [E.InstallR, 'InstallR', none]],
  'Effect.UnsupportedKind': [
    [E.OperationWithRow, 'OperationWithRow', ['effect', 'operation']],
    [E.UnframedInstall, 'UnframedInstall', none]],
  'Effect.SiteRole': [[E.ClauseBody, 'ClauseBody', none],
    [E.WithNode, 'WithNode', none],
    [E.Consumed, 'Consumed', ['site', 'ordinal']],
    [E.DeferRegistration, 'DeferRegistration', none],
    [E.DeferInto, 'DeferInto', none], [E.EntryRow, 'EntryRow', none],
    [E.PayloadHead, 'PayloadHead', none],
    [E.UnsupportedOperation, 'UnsupportedOperation', none],
    [E.UnframedWith, 'UnframedWith', none],
    [E.LiteralSite, 'LiteralSite', none],
    [E.InstallSite, 'InstallSite', none]]
});

// Domain.Recorded.Effect: marks and marked types.
const markedArms = E => ({
  'Effect.Fixed': [[E.FixedN, 'FixedN', none], [E.FixedM, 'FixedM', none],
    [E.FixedRigid, 'FixedRigid', ['name']]],
  'Effect.MarkRef': [[E.Written, 'Written', ['fixed']],
    [E.At, 'At', ['position']]],
  'Effect.MTy': [[E.MBase, 'MBase', ['base']],
    [E.MVar, 'MVar', ['variable']],
    [E.MArrow, 'MArrow', ['parameter', 'row', 'result']],
    [E.MRecord, 'MRecord', ['fields', 'rest']],
    [E.MData, 'MData', ['type', 'arguments', 'rows']],
    [E.MHandler, 'MHandler', ['label', 'rows']]]
});

// Domain.Recorded.Effect: obligations and their provenance.
const obligationArms = E => ({
  'Effect.Obligation': [[E.Equal, 'Equal', ['left', 'right']],
    [E.Consume, 'Consume', ['consumption']],
    [E.HandlerLit, 'HandlerLit', ['literal']],
    [E.Install, 'Install', ['installation']],
    [E.Defer, 'Defer', ['deferral']], [E.Entry, 'Entry', ['row']],
    [E.FailConcrete, 'FailConcrete', ['payload']],
    [E.Unsupported, 'Unsupported', ['kind']]],
  'Effect.Provenance': [[E.BesideAtom, 'BesideAtom', ['rule', 'atom']],
    [E.AtSite, 'AtSite', ['site']], [E.InRecord, 'InRecord', ['entry']]],
  'Effect.RecordTable': [[E.InInstances, 'InInstances', none],
    [E.InAnnotations, 'InAnnotations', none], [E.InNodes, 'InNodes', none],
    [E.InAmbient, 'InAmbient', none], [E.InSignature, 'InSignature', none],
    [E.InDeclarations, 'InDeclarations', none],
    [E.InDeclaredLists, 'InDeclaredLists', none],
    [E.InCoverage, 'InCoverage', none]]
});

// Domain.Recorded.Origin and .Rule (RuleId, which Origin re-exports, is
// read from its defining module; the class is the same).
const originArms = (O, R) => ({
  'Origin.PathRoot': [[O.InBody, 'InBody', none],
    [O.InConstraints, 'InConstraints', none],
    [O.InParameters, 'InParameters', none], [O.InResult, 'InResult', none],
    [O.InJoined, 'InJoined', none]],
  'Origin.Step': [[O.Named, 'Named', ['name']],
    [O.Index, 'Index', ['index']]],
  'Rule.RuleId': [[R.SigRule, 'SigRule', ['number']],
    [R.ExprRule, 'ExprRule', ['number']],
    [R.PatternRule, 'PatternRule', ['number']]]
});

// Domain.Recorded.Atom (src/Domain/Recorded/Atom.purs).
const atomArms = A => ({
  'Atom.Var': [[A.RigidVar, 'RigidVar', ['variable']],
    [A.FreshVar, 'FreshVar', ['path', 'role']]],
  'Atom.Role': [[A.Inst, 'Inst', ['variable']], [A.Res, 'Res', none],
    [A.Param, 'Param', ['index']], [A.Field, 'Field', ['name']],
    [A.Rest, 'Rest', none], [A.Upd, 'Upd', ['field']],
    [A.UpdRest, 'UpdRest', ['field']], [A.Spread, 'Spread', ['index']]],
  'Atom.RTExpr': [[A.Base, 'Base', ['base']],
    [A.Arrow, 'Arrow', ['parameter', 'result']],
    [A.TVar, 'TVar', ['variable']],
    [A.Record, 'Record', ['fields', 'rest']],
    [A.App, 'App', ['head', 'arguments']]],
  'Atom.Base': [[A.IntBase, 'IntBase', none], [A.BoolBase, 'BoolBase', none],
    [A.TextBase, 'TextBase', none], [A.UnitBase, 'UnitBase', none],
    [A.DataBase, 'DataBase', ['type']]],
  'Atom.Head': [[A.DataHead, 'DataHead', ['type']],
    [A.HandlerHead, 'HandlerHead', ['effect']]],
  'Atom.OutsideKind': [[A.EffectArgument, 'EffectArgument', none],
    [A.DataOverRecords, 'DataOverRecords', none],
    [A.DataApplication, 'DataApplication', none],
    [A.HandlerType, 'HandlerType', none], [A.FailFamily, 'FailFamily', none],
    [A.Deferred, 'Deferred', none],
    [A.LocalGeneralization, 'LocalGeneralization', none]]
});

// Domain.Row's EffectRef (src/Domain/Row.purs).
const effectRefArms = Row => [[Row.UserEffect, 'UserEffect', ['effect']],
  [Row.FailEffect, 'FailEffect', none],
  [Row.ConsoleEffect, 'ConsoleEffect', none]];
