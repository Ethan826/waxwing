-- trusted surface: every diff needs token review; see docs/engineering.md
-- T-R0b §3.2-§3.3: operators, conditionals and application (E7-E11,
-- E14, E15). Each relates its children's types by `eq` atoms (B1); none
-- reads a solved shape: application is `eq τ_e (τ̄ → ⟨p, res⟩)` whatever
-- `e` turns out to be (§4). Checked nodes as today's (Check/Infer.purs,
-- Apply.purs, Pipe.purs; D1 spec §3.5, R0 Task 7.1b). Task 8 records
-- each stage's consumption into the ambient row (Generate.Consume):
-- `AtApply`, `AtPipe`, or `AtCallback` when the function is a callback
-- parameter.
module Features.Check.Generate.Operator
  ( application
  , arithmetic
  , comparison
  , conditional
  , interpolate
  , pipe
  ) where

import Prelude
import Data.Array as Array
import Data.Foldable (traverse_)
import Data.Traversable (sequence, traverse)
import Domain.Checked.Internal as Checked
import Domain.Recorded.Atom (Base(..))
import Domain.Recorded.Effect (MTy(..), SiteKind(..))
import Domain.Recorded.Origin (OriginKind(..), Path, RowGroup(..))
import Domain.Recorded.Rule
  ( RuleId
  , applyRule
  , compareRule
  , ifRule
  , interpolateRule
  , pipeRule
  )
import Domain.Resolved (Expr)
import Domain.Syntax (Operator, Span)
import Domain.Type (Ty(..))
import Features.Check.Generate.Ambient (calleeSite)
import Features.Check.Generate.Consume (applyStages)
import Features.Check.Generate.Context (Context, Recur, at)
import Features.Check.Generate.Elab (Elab, GenTy)
import Features.Check.Generate.Fresh (childAt, childOf, nodeRes)
import Features.Check.Generate.Gen
  ( Gen
  , GenEntry(..)
  , GenReq(..)
  , emit
  )
import Features.Check.Generate.Obligation (agreeEqual, builtArrow)
import Features.Check.Generate.Node
  ( Generated
  , Ruled
  , arrowOf
  , fixed
  , flex
  , markedFlex
  , tagged
  )

type Binary = Checked.Expr → Checked.Expr → Checked.Node

-- E7 (`Add`, `Sub` and `Mul`, Int) and E8 (`Concat`, Text):
-- `eq τ_l b`, `eq τ_r b`. E7's one-operand row, `Neg` (unary minus,
-- `eq τ_e Int`), is generated in Generate.Expr `negation`.
arithmetic
  ∷ ∀ s
  . Recur s
  → Context s
  → Path
  → Span
  → { rule ∷ RuleId
    , label ∷ String
    , base ∷ GenTy s
    , made ∷ Binary
    , marked ∷ Base
    }
  → Expr
  → Expr
  → Gen s (Ruled s)
arithmetic recur context path span operator left right = do
  one ← recur context (childOf path operator.label "left") left
  other ← recur context (childOf path operator.label "right") right
  pure
    { ty: operator.base
    , marked: MBase operator.marked
    , node: fixed (operator.made <$> one.expr <*> other.expr)
    , emits: do
        emit (at context path operator.rule)
          [ agreeEqual span one.ty operator.base one.marked
              (MBase operator.marked)
          , agreeEqual span other.ty operator.base other.marked
              (MBase operator.marked)
          ]
        one.emits
        other.emits
    }

-- E9: `eq τ_part Text` per part, each at `Interpolate/parts/i`.
interpolate
  ∷ ∀ s. Recur s → Context s → Path → Span → Array Expr → Gen s (Ruled s)
interpolate recur context path span parts = textual
  <$> sequence (Array.mapWithIndex part parts)
  where
  part index = recur context (childAt path "Interpolate" "parts" index)
  textPart found =
    agreeEqual span found.ty TText found.marked (MBase TextBase)
  textual generated =
    { ty: TText
    , marked: MBase TextBase
    , node: fixed (Checked.Interpolate <$> traverse _.expr generated)
    , emits: do
        emit (at context path interpolateRule) (map textPart generated)
        traverse_ _.emits generated
    }

-- E10: `eq τ_l τ_r`, and `cmp τ_l` [VOR] at the left operand only (C6).
comparison
  ∷ ∀ s
  . Recur s
  → Context s
  → Path
  → Span
  → Operator
  → Expr
  → Expr
  → Gen s (Ruled s)
comparison recur context path span operator left right = do
  one ← recur context (childOf path "Compare" "left") left
  other ← recur context (childOf path "Compare" "right") right
  pure
    { ty: TBool
    , marked: MBase BoolBase
    , node: fixed (Checked.Compare operator <$> one.expr <*> other.expr)
    , emits: do
        emit (at context path compareRule)
          [ agreeEqual span one.ty other.ty one.marked other.marked
          , tagged (EmitBQ (GenComparable one.ty)) RowC 6 Body span
          ]
        one.emits
        other.emits
    }

-- E11: `eq τ_c Bool`, `eq τ_y ⟨p, res⟩`, `eq τ_n ⟨p, res⟩`.
conditional
  ∷ ∀ s
  . Recur s
  → Context s
  → Path
  → Span
  → Expr
  → Expr
  → Expr
  → Gen s (Ruled s)
conditional recur context path span condition yes no = do
  tested ← recur context (childOf path "If" "condition") condition
  taken ← recur context (childOf path "If" "then") yes
  other ← recur context (childOf path "If" "else") no
  handle ← nodeRes path ifRule span
  let res = flex handle
  let markedRes = markedFlex handle
  pure
    { ty: res
    , marked: markedRes
    , node: fixed (Checked.If <$> tested.expr <*> taken.expr <*> other.expr)
    , emits: do
        emit (at context path ifRule)
          [ agreeEqual span tested.ty TBool tested.marked (MBase BoolBase)
          , agreeEqual span taken.ty res taken.marked markedRes
          , agreeEqual span other.ty res other.marked markedRes
          ]
        tested.emits
        taken.emits
        other.emits
    }

-- E14: `eq τ_e (τ_{a₁} → … → τ_{a_k} → ⟨p, res⟩)`.
application
  ∷ ∀ s
  . Recur s
  → Context s
  → Path
  → Span
  → Expr
  → Array Expr
  → Gen s (Ruled s)
application recur context path span function arguments = do
  callee ← recur context (childOf path "Apply" "function") function
  generated ← sequence (Array.mapWithIndex argument arguments)
  applied context path span (calleeSite context AtApply function) applyRule
    callee
    generated
    (Checked.Apply <$> callee.expr <*> traverse _.expr generated)
  where
  argument index = recur context (childAt path "Apply" "args" index)

-- E15: as E14 with `e = r` and `a₁ = l` (FN001 §5); a named call on the
-- right is E5's partial application, so no case split on its form. The
-- checked node keeps the left operand first (Check/Pipe.purs).
pipe ∷ ∀ s. Recur s → Context s → Path → Span → Expr → Expr → Gen s (Ruled s)
pipe recur context path span left right = do
  callee ← recur context (childOf path "Pipe" "right") right
  value ← recur context (childOf path "Pipe" "left") left
  applied context path span (calleeSite context AtPipe right) pipeRule callee
    [ value ]
    (Checked.Pipe <$> value.expr <*> callee.expr)

-- The applied value, then its arguments (for E15 the right operand is
-- generated before the left, an order no entry depends on).
applied
  ∷ ∀ s
  . Context s
  → Path
  → Span
  → SiteKind
  → RuleId
  → Generated s
  → Array (Generated s)
  → Elab s Checked.Node
  → Gen s (Ruled s)
applied context path span site rule function arguments node = do
  handle ← nodeRes path rule span
  built ← builtArrow path (map _.marked arguments) (markedFlex handle)
  pure (made handle built)
  where
  made handle built =
    { ty: flex handle
    , marked: markedFlex handle
    , node: fixed node
    , emits: do
        emit (at context path rule)
          [ agreeEqual span function.ty
              (arrowOf (map _.ty arguments) (flex handle))
              function.marked
              built
          ]
        applyStages context { path, span, rule, site }
          (Array.length arguments)
        function.emits
        traverse_ _.emits arguments
    }
