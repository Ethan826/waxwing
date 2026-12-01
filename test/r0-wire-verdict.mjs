// Wire arms for the verdict types that reach the decisions' walk
// (test/r0-wire.mjs `decisionText`): Domain.Verdict, its Internal token
// `Valid`, Theorem.Internal, Unsound, Witness and Counter. Every
// constructor of each type, as its `data` declaration in src lists them;
// each arm is [class, wire name, field names] (test/r0-wire-fields.mjs),
// the class from the injected build. The Internal modules are loaded for
// their classes only (the forgery gates scan src and output, not test/).
// Newtypes (Refuted, CXSubst, CheckedCX, RuleName, RefuterName,
// StatementRef) erase and have no arm; `Question` and `NameEntry` have
// no constructors.
import { none } from './r0-wire-fields.mjs';

export const verdictArms = async load => ({
  ...outcomeArms(await load('Domain.Verdict')),
  ...reasonArms(await load('Domain.Verdict')),
  ...attemptArms(await load('Domain.Verdict')),
  'Internal.Valid': [[(await load('Domain.Verdict.Internal')).Valid,
    'Valid', ['exposed']]],
  'Theorem.TheoremRef': [[(await load('Domain.Verdict.Theorem.Internal'))
    .TheoremRef, 'TheoremRef', ['name']]],
  'Unsound.Unsound': unsoundArms(await load('Domain.Verdict.Unsound')),
  'Witness.Binding': bindingArms(await load('Domain.Verdict.Witness')),
  ...counterArms(await load('Domain.Verdict.Counter'))
});

const strategy = ['strategy'];
const variable = ['variable'];

// src/Domain/Verdict.purs: the outcome, solution and fault types.
const outcomeArms = V => ({
  'Verdict.Verdict': [[V.Solved, 'Solved', ['solution']],
    [V.Contradiction, 'Contradiction', ['evidence']],
    [V.Unresolved, 'Unresolved', ['unresolved']]],
  'Verdict.Assurance': [[V.Proved, 'Proved', ['theorem']],
    [V.Pending, 'Pending', ['statement']]],
  'Verdict.Compilation': [[V.Witnessed, 'Witnessed', ['witness']],
    [V.NoWitness, 'NoWitness', ['reason']]],
  'Verdict.NoWitnessReason': [
    [V.NonConstructive, 'NonConstructive', strategy],
    [V.Uncovered, 'Uncovered', variable],
    [V.HoleContract, 'HoleContract', variable],
    [V.UnsolvedImage, 'UnsolvedImage', variable]],
  'Verdict.Evidence': [[V.ByRule, 'ByRule', ['derivation']],
    [V.ByCounterInstance, 'ByCounterInstance', ['refuted']]],
  'Verdict.InternalFault': [
    [V.BothVerdicts, 'BothVerdicts', ['strategy', 'evidence']],
    [V.DerivationRefused, 'DerivationRefused', ['rule', 'unsound']],
    [V.BrokenInvariant, 'BrokenInvariant', ['invariant']]],
  'Verdict.StrategyName': [[V.OnlineSolver, 'OnlineSolver', none]]
});

// src/Domain/Verdict.purs: Unresolved's reasons and limits.
const reasonArms = V => ({
  'Verdict.UnresolvedReason': [[V.Inference, 'Inference', ['failure']],
    [V.Unsupported, 'Unsupported', ['reasons']],
    [V.Limit, 'Limit', ['limits']]],
  'Verdict.InferenceFailure': [
    [V.NoStrategyApplies, 'NoStrategyApplies', none],
    [V.NoCandidate, 'NoCandidate', none],
    [V.NoAcceptedCertificate, 'NoAcceptedCertificate', none]],
  'Verdict.Unsupport': [[V.Outside, 'Outside', ['kind']],
    [V.RequirementAtoms, 'RequirementAtoms', none],
    [V.GuardOutsideFragment, 'GuardOutsideFragment', strategy],
    [V.SeveralTailSubtraction, 'SeveralTailSubtraction', none],
    [V.SecondSpread, 'SecondSpread', none],
    [V.ClassF, 'ClassF', ['question']],
    [V.EffectsUnchecked, 'EffectsUnchecked', ['kinds']],
    [V.RecordDefective, 'RecordDefective', ['provenance']],
    [V.EffectLimit, 'EffectLimit', ['limitation']],
    [V.EffectsUnread, 'EffectsUnread', ['fault']]],
  'Verdict.LimitReached': [
    [V.InferredTypeDepth, 'InferredTypeDepth', ['depth']],
    [V.SpecializationKeys, 'SpecializationKeys', ['keys']],
    [V.ReexaminationSteps, 'ReexaminationSteps', none],
    [V.StrategyBudget, 'StrategyBudget', strategy]]
});

// src/Domain/Verdict.purs: the attempt log and search faults.
const attemptArms = V => ({
  'Verdict.Attempt': [[V.Declined, 'Declined', ['strategy', 'reason']],
    [V.Searched, 'Searched', ['strategy', 'end']],
    [V.CheckFailed, 'CheckFailed', ['strategy', 'claim', 'refusal']],
    [V.Accepted, 'Accepted', ['strategy', 'validity', 'compilation']],
    [V.RefuterEnded, 'RefuterEnded', ['refuter', 'end']],
    [V.Shadow, 'Shadow', ['record']]],
  'Verdict.SearchEnd': [[V.Exhausted, 'Exhausted', none],
    [V.OutOfBudget, 'OutOfBudget', ['limit']],
    [V.Broke, 'Broke', ['message']]],
  'Verdict.Claim': [[V.ClaimsComplete, 'ClaimsComplete', none],
    [V.Heuristic, 'Heuristic', none]],
  'Verdict.RefuterEnd': [[V.NoCounterInstance, 'NoCounterInstance', ['end']],
    [V.CXRefused, 'CXRefused', ['refusal']]],
  'Verdict.SearchFault': [
    [V.CandidateRefused, 'CandidateRefused', ['strategy', 'refusal']],
    [V.SearchBroke, 'SearchBroke', ['strategy', 'message']]]
});

const unsoundArms = U => [[U.Unregistered, 'Unregistered', none],
  [U.Unprojectable, 'Unprojectable', none],
  [U.DAtomPremise, 'DAtomPremise', ['atom']],
  [U.NotOriginal, 'NotOriginal', ['atom']],
  [U.RuleDeclines, 'RuleDeclines', none]];

// src/Domain/Verdict/Witness.purs: `Inline` a recorded type, `Free` the
// hole lowering defaults.
const bindingArms = W => [[W.Inline, 'Inline', ['type']],
  [W.Free, 'Free', ['hole']]];

// src/Domain/Verdict/Counter.purs.
const counterArms = C => ({
  'Counter.CXGround': [[C.GroundBase, 'GroundBase', ['base']],
    [C.GroundFresh, 'GroundFresh', ['index']],
    [C.GroundArrow, 'GroundArrow', ['parameter', 'result']],
    [C.GroundRecord, 'GroundRecord', ['fields']]],
  'Counter.RefuteRefusal': [[C.NoProjection, 'NoProjection', none],
    [C.NotInBody, 'NotInBody', ['atom']], [C.Unscoped, 'Unscoped', variable],
    [C.DuplicateKey, 'DuplicateKey', variable],
    [C.NotRigid, 'NotRigid', variable],
    [C.RigidUnbound, 'RigidUnbound', variable],
    [C.IllFormed, 'IllFormed', variable],
    [C.HypothesisFails, 'HypothesisFails', none],
    [C.BodySatisfiable, 'BodySatisfiable', none]]
});
