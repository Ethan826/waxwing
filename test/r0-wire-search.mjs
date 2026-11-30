// Wire arms for Domain.Verdict.Search's types (src/Domain/Verdict/
// Search.purs), which reach the decisions' walk and the refusals' walk
// (test/r0-wire.mjs), and for the read-back's faults
// (Features.Check.Strategy.ReadBack.Fault, Features.Check.Trace),
// which reach the refusals' walk. Every constructor of each type, as its
// `data` declaration in src lists them; each arm is [class, name,
// fields], the class from the injected build. `SpanKey` is a Tuple.
import { none, one, two } from './r0-wire-fields.mjs';

export const searchArms = async load => ({
  ...refusalArms(await load('Domain.Verdict.Search')),
  ...packageArms(await load('Domain.Verdict.Search'))
});

export const readBackArms = async load => ({
  ...faultArms(await load('Features.Check.Strategy.ReadBack.Fault')),
  ...traceArms(await load('Features.Check.Trace'))
});

const refusalArms = S => ({
  'Search.SearchHint': [[S.SearchHint, 'SearchHint', one]],
  'Search.CheckRefusal': [[S.RequirementOpen, 'RequirementOpen', one],
    [S.Unsatisfied, 'Unsatisfied', one], [S.Undefined, 'Undefined', one],
    [S.NotEntailed, 'NotEntailed', one],
    [S.RequirementFails, 'RequirementFails', one],
    [S.RequirementUnjudged, 'RequirementUnjudged', one],
    [S.NotGeneric, 'NotGeneric', none], [S.RecordDefect, 'RecordDefect', one],
    [S.Malformed, 'Malformed', one],
    [S.NotCertifiable, 'NotCertifiable', two],
    [S.ObligationFailed, 'ObligationFailed', one],
    [S.PackageUnread, 'PackageUnread', one]],
  'Search.Limitation': [
    [S.UnsupportedRecorded, 'UnsupportedRecorded', one],
    [S.RigidExact, 'RigidExact', none], [S.ForcedTail, 'ForcedTail', none]]
});

const packageArms = S => ({
  'Search.PackageKey': [[S.KeyType, 'KeyType', one],
    [S.KeyRow, 'KeyRow', one], [S.KeyEffect, 'KeyEffect', one],
    [S.KeyMark, 'KeyMark', one]],
  'Search.MalformedReason': [[S.BindsForced, 'BindsForced', one],
    [S.WrongSort, 'WrongSort', one], [S.MissingKey, 'MissingKey', one],
    [S.ExtraKey, 'ExtraKey', one], [S.NonCanonical, 'NonCanonical', one],
    [S.UnknownMark, 'UnknownMark', two], [S.NotN, 'NotN', one],
    [S.HoleTwoSorts, 'HoleTwoSorts', one],
    [S.UnsolvedImage, 'UnsolvedImage', one],
    [S.KeylessFail, 'KeylessFail', one], [S.Undeclared, 'Undeclared', two],
    [S.WrongArity, 'WrongArity', two]],
  'Search.Applied': [[S.AppliedEffect, 'AppliedEffect', one],
    [S.AppliedData, 'AppliedData', one]]
});

// src/Features/Check/Strategy/ReadBack/Fault.purs.
const faultArms = F => ({
  'Fault.ReadFault': [[F.Unread, 'Unread', one],
    [F.RowUnconverted, 'RowUnconverted', two],
    [F.UnreadPosition, 'UnreadPosition', one],
    [F.PositionApart, 'PositionApart', one], [F.MarkClash, 'MarkClash', none],
    [F.Clash, 'Clash', one], [F.Apart, 'Apart', one],
    [F.UnreadImage, 'UnreadImage', one],
    [F.ImageUnconverted, 'ImageUnconverted', two],
    [F.ImageApart, 'ImageApart', one], [F.Declined, 'Declined', one],
    [F.TraceUnfinished, 'TraceUnfinished', one],
    [F.ForcedRead, 'ForcedRead', one]]
});

// src/Features/Check/Trace/Types.purs, through Features.Check.Trace's
// re-export (the same classes).
const traceArms = T => ({
  'Trace.TraceKey': [[T.UseKey, 'UseKey', one],
    [T.AppliedKey, 'AppliedKey', two], [T.PipedKey, 'PipedKey', one],
    [T.ClauseKey, 'ClauseKey', one], [T.DeferKey, 'DeferKey', one],
    [T.InstallKey, 'InstallKey', one]],
  'Trace.TraceFault': [[T.Unnumbered, 'Unnumbered', one]]
});
