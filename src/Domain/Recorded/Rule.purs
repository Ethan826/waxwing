-- The rule that emitted a recorded entry (T-R0b §3's rule ids: Sig1-Sig10,
-- E1-E28, P1-P7; research/division-campaign/r0/recorder-rules.md
-- :262-271, :280-288, :333-345, :392-398, :411-417). Each family's number
-- is a newtype whose constructor this module keeps, so code elsewhere
-- names a rule by its value below and cannot write a rule the recorder
-- spec lacks. The newtypes erase at runtime: a compiled `ExprRule` still
-- holds its number, as the JavaScript encoders and pins read it.
module Domain.Recorded.Rule
  ( ExprNumber
  , PatternNumber
  , RuleId(..)
  , SigNumber
  , applyRule
  , arithmeticRule
  , bindRule
  , blockRule
  , bodyResultRule
  , builtinCallRule
  , builtinRefRule
  , callRule
  , closedRecordRule
  , compareRule
  , concatRule
  , constructRule
  , ctorPatternRule
  , ctorRefRule
  , entryRule
  , failRule
  , fieldAccessRule
  , functionRefRule
  , handleRule
  , handlerRule
  , ifRule
  , ignoredRestRule
  , impliedLacksRule
  , interpolateRule
  , joinedRule
  , lambdaRule
  , literalPatternRule
  , literalRule
  , localRule
  , matchRule
  , namedRestRule
  , parametersRule
  , passedRule
  , performRule
  , pipeRule
  , recordExtensionRule
  , recordLiteralRule
  , recordRemovalRule
  , recordUpdateRule
  , requirementsRule
  , rigidsRule
  , wildcardRule
  , withRule
  , writtenDisjointRule
  , writtenLacksRule
  ) where

import Prelude

-- A signature rule's number, Sig1-Sig10 (recorder-rules.md §3.1).
newtype SigNumber = SigNumber Int

-- An expression rule's number, E1-E28 (§3.2, §3.3, §3.5).
newtype ExprNumber = ExprNumber Int

-- A pattern rule's number, P1-P7 (§3.4).
newtype PatternNumber = PatternNumber Int

data RuleId
  = SigRule SigNumber
  | ExprRule ExprNumber
  | PatternRule PatternNumber

derive newtype instance eqSigNumber ∷ Eq SigNumber
derive newtype instance eqExprNumber ∷ Eq ExprNumber
derive newtype instance eqPatternNumber ∷ Eq PatternNumber
derive instance eqRuleId ∷ Eq RuleId

-- The declaration (§3.1, recorder-rules.md:262-271).
rigidsRule ∷ RuleId
rigidsRule = SigRule (SigNumber 1)

parametersRule ∷ RuleId
parametersRule = SigRule (SigNumber 2)

bodyResultRule ∷ RuleId
bodyResultRule = SigRule (SigNumber 3)

writtenLacksRule ∷ RuleId
writtenLacksRule = SigRule (SigNumber 4)

writtenDisjointRule ∷ RuleId
writtenDisjointRule = SigRule (SigNumber 5)

impliedLacksRule ∷ RuleId
impliedLacksRule = SigRule (SigNumber 6)

joinedRule ∷ RuleId
joinedRule = SigRule (SigNumber 7)

passedRule ∷ RuleId
passedRule = SigRule (SigNumber 8)

requirementsRule ∷ RuleId
requirementsRule = SigRule (SigNumber 9)

entryRule ∷ RuleId
entryRule = SigRule (SigNumber 10)

-- Expressions (§3.2-§3.3, :280-288 and :333-345; builtins and effects,
-- §3.5, :411-417).
literalRule ∷ RuleId
literalRule = ExprRule (ExprNumber 1)

localRule ∷ RuleId
localRule = ExprRule (ExprNumber 2)

functionRefRule ∷ RuleId
functionRefRule = ExprRule (ExprNumber 3)

ctorRefRule ∷ RuleId
ctorRefRule = ExprRule (ExprNumber 4)

callRule ∷ RuleId
callRule = ExprRule (ExprNumber 5)

constructRule ∷ RuleId
constructRule = ExprRule (ExprNumber 6)

arithmeticRule ∷ RuleId
arithmeticRule = ExprRule (ExprNumber 7)

concatRule ∷ RuleId
concatRule = ExprRule (ExprNumber 8)

interpolateRule ∷ RuleId
interpolateRule = ExprRule (ExprNumber 9)

compareRule ∷ RuleId
compareRule = ExprRule (ExprNumber 10)

ifRule ∷ RuleId
ifRule = ExprRule (ExprNumber 11)

matchRule ∷ RuleId
matchRule = ExprRule (ExprNumber 12)

lambdaRule ∷ RuleId
lambdaRule = ExprRule (ExprNumber 13)

applyRule ∷ RuleId
applyRule = ExprRule (ExprNumber 14)

pipeRule ∷ RuleId
pipeRule = ExprRule (ExprNumber 15)

blockRule ∷ RuleId
blockRule = ExprRule (ExprNumber 16)

performRule ∷ RuleId
performRule = ExprRule (ExprNumber 17)

builtinRefRule ∷ RuleId
builtinRefRule = ExprRule (ExprNumber 18)

builtinCallRule ∷ RuleId
builtinCallRule = ExprRule (ExprNumber 19)

handlerRule ∷ RuleId
handlerRule = ExprRule (ExprNumber 20)

withRule ∷ RuleId
withRule = ExprRule (ExprNumber 21)

handleRule ∷ RuleId
handleRule = ExprRule (ExprNumber 22)

failRule ∷ RuleId
failRule = ExprRule (ExprNumber 23)

recordLiteralRule ∷ RuleId
recordLiteralRule = ExprRule (ExprNumber 24)

recordExtensionRule ∷ RuleId
recordExtensionRule = ExprRule (ExprNumber 25)

fieldAccessRule ∷ RuleId
fieldAccessRule = ExprRule (ExprNumber 26)

recordUpdateRule ∷ RuleId
recordUpdateRule = ExprRule (ExprNumber 27)

recordRemovalRule ∷ RuleId
recordRemovalRule = ExprRule (ExprNumber 28)

-- Patterns (§3.4, :392-398).
wildcardRule ∷ RuleId
wildcardRule = PatternRule (PatternNumber 1)

bindRule ∷ RuleId
bindRule = PatternRule (PatternNumber 2)

literalPatternRule ∷ RuleId
literalPatternRule = PatternRule (PatternNumber 3)

ctorPatternRule ∷ RuleId
ctorPatternRule = PatternRule (PatternNumber 4)

closedRecordRule ∷ RuleId
closedRecordRule = PatternRule (PatternNumber 5)

ignoredRestRule ∷ RuleId
ignoredRestRule = PatternRule (PatternNumber 6)

namedRestRule ∷ RuleId
namedRestRule = PatternRule (PatternNumber 7)
