// Wire arms for the verdict types that reach the decisions' walk
// (test/r0-wire.mjs `decisionText`): Domain.Verdict, its Internal token
// `Valid`, Theorem.Internal, Unsound, Witness and Counter. Every
// constructor of each type, as its `data` declaration in src lists them;
// each arm is [class, name, fields], the class from the injected build.
// The Internal modules are loaded for their classes only (the forgery
// gates scan src and output, not test/). Newtypes (Refuted, CXSubst,
// CheckedCX, RuleName, RefuterName, StatementRef) erase and have no arm;
// `Question` and `NameEntry` have no constructors.
import { none, one, two, three } from './r0-wire-fields.mjs';

export const verdictArms = async load => ({
  ...outcomeArms(await load('Domain.Verdict')),
  ...reasonArms(await load('Domain.Verdict')),
  ...attemptArms(await load('Domain.Verdict')),
  'Internal.Valid': [[(await load('Domain.Verdict.Internal')).Valid,
    'Valid', one]],
  'Theorem.TheoremRef': [[(await load('Domain.Verdict.Theorem.Internal'))
    .TheoremRef, 'TheoremRef', one]],
  'Unsound.Unsound': unsoundArms(await load('Domain.Verdict.Unsound')),
  'Witness.Binding': bindingArms(await load('Domain.Verdict.Witness')),
  ...counterArms(await load('Domain.Verdict.Counter'))
});

// src/Domain/Verdict.purs: the outcome, solution and fault types.
const outcomeArms = V => ({
  'Verdict.Verdict': [[V.Solved, 'Solved', one],
    [V.Contradiction, 'Contradiction', one],
    [V.Unresolved, 'Unresolved', one]],
  'Verdict.Assurance': [[V.Proved, 'Proved', one],
    [V.Pending, 'Pending', one]],
  'Verdict.Compilation': [[V.Witnessed, 'Witnessed', one],
    [V.NoWitness, 'NoWitness', one]],
  'Verdict.NoWitnessReason': [[V.NonConstructive, 'NonConstructive', one],
    [V.Uncovered, 'Uncovered', one], [V.HoleContract, 'HoleContract', one],
    [V.UnsolvedImage, 'UnsolvedImage', one]],
  'Verdict.Evidence': [[V.ByRule, 'ByRule', one],
    [V.ByCounterInstance, 'ByCounterInstance', one]],
  'Verdict.InternalFault': [[V.BothVerdicts, 'BothVerdicts', two],
    [V.DerivationRefused, 'DerivationRefused', two],
    [V.BrokenInvariant, 'BrokenInvariant', one]],
  'Verdict.StrategyName': [[V.OnlineSolver, 'OnlineSolver', none]]
});

// src/Domain/Verdict.purs: Unresolved's reasons and limits.
const reasonArms = V => ({
  'Verdict.UnresolvedReason': [[V.Inference, 'Inference', one],
    [V.Unsupported, 'Unsupported', one], [V.Limit, 'Limit', one]],
  'Verdict.InferenceFailure': [
    [V.NoStrategyApplies, 'NoStrategyApplies', none],
    [V.NoCandidate, 'NoCandidate', none],
    [V.NoAcceptedCertificate, 'NoAcceptedCertificate', none]],
  'Verdict.Unsupport': [[V.Outside, 'Outside', one],
    [V.RequirementAtoms, 'RequirementAtoms', none],
    [V.GuardOutsideFragment, 'GuardOutsideFragment', one],
    [V.SeveralTailSubtraction, 'SeveralTailSubtraction', none],
    [V.SecondSpread, 'SecondSpread', none], [V.ClassF, 'ClassF', one],
    [V.EffectsUnchecked, 'EffectsUnchecked', one],
    [V.RecordDefective, 'RecordDefective', one],
    [V.EffectLimit, 'EffectLimit', one],
    [V.EffectsUnread, 'EffectsUnread', one]],
  'Verdict.LimitReached': [[V.InferredTypeDepth, 'InferredTypeDepth', one],
    [V.SpecializationKeys, 'SpecializationKeys', one],
    [V.ReexaminationSteps, 'ReexaminationSteps', none],
    [V.StrategyBudget, 'StrategyBudget', one]]
});

// src/Domain/Verdict.purs: the attempt log and search faults.
const attemptArms = V => ({
  'Verdict.Attempt': [[V.Declined, 'Declined', two],
    [V.Searched, 'Searched', two], [V.CheckFailed, 'CheckFailed', three],
    [V.Accepted, 'Accepted', three], [V.RefuterEnded, 'RefuterEnded', two],
    [V.Shadow, 'Shadow', one]],
  'Verdict.SearchEnd': [[V.Exhausted, 'Exhausted', none],
    [V.OutOfBudget, 'OutOfBudget', one], [V.Broke, 'Broke', one]],
  'Verdict.Claim': [[V.ClaimsComplete, 'ClaimsComplete', none],
    [V.Heuristic, 'Heuristic', none]],
  'Verdict.RefuterEnd': [[V.NoCounterInstance, 'NoCounterInstance', one],
    [V.CXRefused, 'CXRefused', one]],
  'Verdict.SearchFault': [[V.CandidateRefused, 'CandidateRefused', two],
    [V.SearchBroke, 'SearchBroke', two]]
});

const unsoundArms = U => [[U.Unregistered, 'Unregistered', none],
  [U.Unprojectable, 'Unprojectable', none],
  [U.DAtomPremise, 'DAtomPremise', one], [U.NotOriginal, 'NotOriginal', one],
  [U.RuleDeclines, 'RuleDeclines', none]];

const bindingArms = W => [[W.Inline, 'Inline', one], [W.Free, 'Free', one]];

// src/Domain/Verdict/Counter.purs.
const counterArms = C => ({
  'Counter.CXGround': [[C.GroundBase, 'GroundBase', one],
    [C.GroundFresh, 'GroundFresh', one], [C.GroundArrow, 'GroundArrow', two],
    [C.GroundRecord, 'GroundRecord', one]],
  'Counter.RefuteRefusal': [[C.NoProjection, 'NoProjection', none],
    [C.NotInBody, 'NotInBody', one], [C.Unscoped, 'Unscoped', one],
    [C.DuplicateKey, 'DuplicateKey', one], [C.NotRigid, 'NotRigid', one],
    [C.RigidUnbound, 'RigidUnbound', one], [C.IllFormed, 'IllFormed', one],
    [C.HypothesisFails, 'HypothesisFails', none],
    [C.BodySatisfiable, 'BodySatisfiable', none]]
});
