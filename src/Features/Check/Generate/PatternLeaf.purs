-- trusted surface: every diff needs token review; see docs/engineering.md
-- T-R0b §3.4's leaves of the pattern rules (split from Generate.Pattern,
-- amin tranche 1 Task 3, for the line budget): what a shape gives, P3's
-- literal against `τ_s`, each rest form's rule, spec row and rest
-- position, and a pattern's span.
module Features.Check.Generate.PatternLeaf
  ( Shaped
  , literal
  , restShape
  , spanOf
  ) where

import Prelude
import Domain.Checked.Internal as Checked
import Domain.Recorded.Atom (CheckedName(..))
import Domain.Recorded.Effect (MTy)
import Domain.Recorded.Origin (Path)
import Domain.Recorded.Rule
  ( RuleId
  , closedRecordRule
  , ignoredRestRule
  , literalPatternRule
  , namedRestRule
  )
import Domain.Resolved (Pattern(..), Rest(..))
import Domain.Syntax (Span)
import Features.Check.Generate.Context (Context, Local, at)
import Features.Check.Generate.Elab (Elab, GenTy)
import Features.Check.Generate.Gen (Gen, emit)
import Features.Check.Generate.Obligation (agreeEqual)

type Shaped s =
  { context ∷ Context s, shape ∷ Elab s Checked.Shape, emits ∷ Gen s Unit }

-- P3: `eq τ_s Int` / `eq τ_s Bool`.
literal
  ∷ ∀ s
  . Context s
  → Path
  → Span
  → Local s
  → GenTy s
  → MTy
  → Checked.Shape
  → Shaped s
literal context path span typed base markedBase shape =
  { context
  , shape: pure shape
  , emits: emit (at context path literalPatternRule)
      [ agreeEqual span typed.ty base typed.marked markedBase ]
  }

-- Each rest form's rule, spec row and rest variable's position.
restShape
  ∷ Path → Rest → { rule ∷ RuleId, row ∷ Int, rest ∷ Array CheckedName }
restShape path = case _ of
  NoRest → { rule: closedRecordRule, row: 12, rest: [] }
  IgnoredRest → { rule: ignoredRestRule, row: 11, rest: [ Auxiliary ] }
  NamedRest _ → { rule: namedRestRule, row: 10, rest: [ RestType path ] }

spanOf ∷ Pattern → Span
spanOf = case _ of
  Wildcard span → span
  Bind span _ → span
  IntLit span _ → span
  BoolLit span _ → span
  Ctor span _ _ → span
  Record span _ _ → span
