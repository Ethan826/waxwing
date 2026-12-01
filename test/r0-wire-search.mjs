// Wire arms for Domain.Verdict.Search's types (src/Domain/Verdict/
// Search.purs), which reach the decisions' walk and the refusals' walk
// (test/r0-wire.mjs), and for the read-back's faults
// (Features.Check.Strategy.ReadBack.Fault, Features.Check.Trace),
// which reach the refusals' walk. Every constructor of each type, as its
// `data` declaration in src lists them; each arm is [class, wire name,
// field names] (test/r0-wire-fields.mjs), the class from the injected
// build. `SpanKey` is a Tuple.
import { none } from './r0-wire-fields.mjs';

export const searchArms = async load => ({
  ...refusalArms(await load('Domain.Verdict.Search')),
  ...packageArms(await load('Domain.Verdict.Search'))
});

export const readBackArms = async load => ({
  ...faultArms(await load('Features.Check.Strategy.ReadBack.Fault')),
  ...traceArms(await load('Features.Check.Trace'))
});

const atom = ['atom'];

const refusalArms = S => ({
  'Search.SearchHint': [[S.SearchHint, 'SearchHint', ['text']]],
  'Search.CheckRefusal': [[S.RequirementOpen, 'RequirementOpen', atom],
    [S.Unsatisfied, 'Unsatisfied', atom], [S.Undefined, 'Undefined', atom],
    [S.NotEntailed, 'NotEntailed', atom],
    [S.RequirementFails, 'RequirementFails', atom],
    [S.RequirementUnjudged, 'RequirementUnjudged', atom],
    [S.NotGeneric, 'NotGeneric', none],
    [S.RecordDefect, 'RecordDefect', ['at']],
    [S.Malformed, 'Malformed', ['reason']],
    [S.NotCertifiable, 'NotCertifiable', ['limitation', 'at']],
    [S.ObligationFailed, 'ObligationFailed', ['at']],
    [S.PackageUnread, 'PackageUnread', ['fault']]],
  'Search.Limitation': [
    [S.UnsupportedRecorded, 'UnsupportedRecorded', ['kind']],
    [S.RigidExact, 'RigidExact', none], [S.ForcedTail, 'ForcedTail', none]]
});

const key = ['key'];
const keyHead = ['key', 'head'];

const packageArms = S => ({
  'Search.PackageKey': [[S.KeyType, 'KeyType', ['variable']],
    [S.KeyRow, 'KeyRow', ['variable']],
    [S.KeyEffect, 'KeyEffect', ['variable']],
    [S.KeyMark, 'KeyMark', ['position']]],
  'Search.MalformedReason': [[S.BindsForced, 'BindsForced', ['variable']],
    [S.WrongSort, 'WrongSort', key], [S.MissingKey, 'MissingKey', key],
    [S.ExtraKey, 'ExtraKey', key], [S.NonCanonical, 'NonCanonical', key],
    [S.UnknownMark, 'UnknownMark', ['key', 'mark']],
    [S.NotN, 'NotN', key], [S.HoleTwoSorts, 'HoleTwoSorts', ['hole']],
    [S.UnsolvedImage, 'UnsolvedImage', key],
    [S.KeylessFail, 'KeylessFail', key],
    [S.Undeclared, 'Undeclared', keyHead],
    [S.WrongArity, 'WrongArity', keyHead]],
  'Search.Applied': [[S.AppliedEffect, 'AppliedEffect', ['effect']],
    [S.AppliedData, 'AppliedData', ['type']]]
});

// src/Features/Check/Strategy/ReadBack/Fault.purs.
const faultArms = F => ({
  'Fault.ReadFault': [[F.Unread, 'Unread', ['variable']],
    [F.RowUnconverted, 'RowUnconverted', ['variable', 'effect']],
    [F.UnreadPosition, 'UnreadPosition', ['position']],
    [F.PositionApart, 'PositionApart', ['position']],
    [F.MarkClash, 'MarkClash', none], [F.Clash, 'Clash', ['key']],
    [F.Apart, 'Apart', ['variable']],
    [F.UnreadImage, 'UnreadImage', ['variable']],
    [F.ImageUnconverted, 'ImageUnconverted', ['variable', 'effect']],
    [F.ImageApart, 'ImageApart', ['variable']],
    [F.Declined, 'Declined', ['kind']],
    [F.TraceUnfinished, 'TraceUnfinished', ['fault']],
    [F.ForcedRead, 'ForcedRead', ['variable']]]
});

// src/Features/Check/Trace/Types.purs, through Features.Check.Trace's
// re-export (the same classes).
const traceArms = T => ({
  'Trace.TraceKey': [[T.UseKey, 'UseKey', ['span']],
    [T.AppliedKey, 'AppliedKey', ['apply', 'argument']],
    [T.PipedKey, 'PipedKey', ['span']], [T.ClauseKey, 'ClauseKey', ['span']],
    [T.DeferKey, 'DeferKey', ['span']],
    [T.InstallKey, 'InstallKey', ['span']]],
  'Trace.TraceFault': [[T.Unnumbered, 'Unnumbered', ['meta']]]
});
