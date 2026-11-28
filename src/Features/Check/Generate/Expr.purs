-- trusted surface: every diff needs token review; see docs/engineering.md
-- T-R0b §3: the expression judgement `Γ ⊢_p e ⇝ τ ; C`, one rule per
-- constructor of `Resolved.Expr` (G-total, RT5: the match below names
-- all 36 with no wildcard). Every node's type is positioned at
-- `NodeType p` (§5.2): it joins `types` and is read there for the
-- checked node (D1 spec §3.3; R0 Task 7.1b), whose span is the resolved
-- node's; its marked type joins `effects.nodes` at p (`NodeAt`, amin
-- tranche 1 Task 3), whose erasure is the recorded type. E1 and E2 are
-- here; the other rules are in the modules named by their group, given
-- this function to generate children.
module Features.Check.Generate.Expr (expr) where

import Prelude
import Data.Either (Either(..))
import Data.Maybe (maybe)
import Domain.Arithmetic (Arithmetic(..), BinaryOp(..))
import Domain.Checked.Internal as Checked
import Domain.Recorded.Atom (Base(..), CheckedName(..))
import Domain.Recorded.Effect (MTy(..))
import Domain.Recorded.Origin (Path, RuleId(..))
import Domain.Resolved (Expr(..), LocalId, exprSpan)
import Domain.Syntax (Span)
import Domain.Type (Ty(..))
import Features.Check.Generate.Builtin (Builtin(..), builtinCall, builtinRef)
import Features.Check.Generate.Call (call, construct, ctorRef, functionRef)
import Features.Check.Generate.Context (Context, at, localType)
import Features.Check.Generate.Block (block)
import Features.Check.Generate.Control (lambda, match)
import Features.Check.Generate.Effect (handler, with)
import Features.Check.Generate.Failure (fail, handle)
import Features.Check.Generate.Fault (GenerationFault(..))
import Features.Check.Generate.Fresh (childOf)
import Features.Check.Generate.Gen (Gen, effected, emit, lifted, positioned)
import Features.Check.Generate.Obligation (agreeEqual)
import Features.Check.Generate.Node (Generated, Ruled, fixed, none)
import Features.Check.Generate.Out (EffectItem(..))
import Features.Check.Generate.Operator
  ( application
  , arithmetic
  , comparison
  , conditional
  , interpolate
  , pipe
  )
import Features.Check.Generate.Perform (operationRef, perform)
import Features.Check.Generate.Record (extension, fieldAccess, literal)
import Features.Check.Generate.Update (removal, update)

expr ∷ ∀ s. Context s → Path → Expr → Gen s (Generated s)
expr context path found = do
  ruled ← rule found
  read ← positioned (NodeType path) ruled.ty
  effected [ NodeAt path ruled.marked ]
  pure
    { ty: ruled.ty
    , marked: ruled.marked
    , expr: checked <$> read <*> ruled.node
    , emits: ruled.emits
    }
  where
  checked ty node = Checked.Expr { ty, span: exprSpan found, node: node ty }
  leaf ty base node = pure -- E1
    { ty, marked: MBase base, node: fixed (pure node), emits: none }
  recur = expr
  rule = case _ of
    Integer _ value → leaf TInt IntBase (Checked.Integer value)
    Boolean _ value → leaf TBool BoolBase (Checked.Boolean value)
    TextLiteral _ value → leaf TText TextBase (Checked.Text value)
    UnitValue _ → leaf TUnit UnitBase Checked.UnitValue
    Local _ local → localOf context local -- E2
    FunctionRef span function → functionRef context path span function
    CtorRef span ctor → ctorRef context path span ctor
    Call span function arguments → call recur context path span function
      arguments
    Construct span ctor arguments → construct recur context path span ctor
      arguments
    Arith span (Binary operator left right) → arithmetic recur context path
      span
      { rule: arithmeticRule
      , label: arithmeticStep operator
      , base: TInt
      , made: arithmeticOf operator
      , marked: IntBase
      }
      left
      right
    Arith span (Negate operand) → negation context path span operand
    Concat span left right → arithmetic recur context path span
      { rule: 8
      , label: "Concat"
      , base: TText
      , made: Checked.Concat
      , marked: TextBase
      }
      left
      right
    Interpolate span parts → interpolate recur context path span parts
    Compare span operator left right → comparison recur context path span
      operator
      left
      right
    If span condition yes no → conditional recur context path span condition
      yes
      no
    Match span scrutinee arms → match recur context path span scrutinee arms
    Lambda span parameters body → lambda recur context path span parameters
      body
    Apply span function arguments → application recur context path span
      function
      arguments
    Pipe span left right → pipe recur context path span left right
    Block _ items result → block recur context path items result
    OperationRef span effect index → operationRef context path span effect
      index
    Perform span effect index arguments → perform recur context path span
      effect
      index
      arguments
    PrintRef span → builtinRef context path span PrintBuiltin
    Print span arguments → builtinCall recur context path span PrintBuiltin
      arguments
    ShowRef span → builtinRef context path span ShowBuiltin
    Show span arguments → builtinCall recur context path span ShowBuiltin
      arguments
    CrashRef span → builtinRef context path span CrashBuiltin
    Crash span arguments → builtinCall recur context path span CrashBuiltin
      arguments
    Handler span label clauses → handler recur context path span label
      clauses
    With span installed body → with recur context path span installed body
    Handle span body clauses → handle recur context path span body clauses
    Fail span family value → fail recur context path span family value
    RecordLiteral _ fields → literal recur context path fields
    FieldAccess span value label → fieldAccess recur context path span value
      label
    RecordUpdate _ value fields → update recur context path value fields
    RecordExtension span items → extension recur context path span items
    RecordRemoval span value labels → removal recur context path span value
      labels

-- E7, the rule number of every Int operator, binary and unary.
arithmeticRule ∷ Int
arithmeticRule = 7

-- E7 covers every Int operator with one rule number (design §6): `+`
-- keeps the path step `Add` its paths were pinned with, `-` is `Sub`
-- and `*` is `Mul`. Named per operator, so a new one fails to compile
-- here.
arithmeticStep ∷ BinaryOp → String
arithmeticStep = case _ of
  Plus → "Add"
  Minus → "Sub"
  Times → "Mul"

-- The checked node keeps the operator the resolved node was written with.
arithmeticOf ∷ BinaryOp → Checked.Expr → Checked.Expr → Checked.Node
arithmeticOf operator one other = Checked.Arith (Binary operator one other)

-- Unary minus, E7's one-operand case (design §6, Open decision 4): the
-- same semantic pattern with one entry, `eq τ_e Int`, result `base Int`,
-- recorded as rule 7 at the node, its operand at `Neg/operand`.
negation ∷ ∀ s. Context s → Path → Span → Expr → Gen s (Ruled s)
negation context path span operand = do
  one ← expr context (childOf path "Neg" "operand") operand
  pure
    { ty: TInt
    , marked: MBase IntBase
    , node: fixed (negationOf <$> one.expr)
    , emits: do
        emit (at context path (ExprRule arithmeticRule))
          [ agreeEqual span one.ty TInt one.marked (MBase IntBase) ]
        one.emits
    }

-- The checked node keeps the shape the resolved node was written with.
negationOf ∷ Checked.Expr → Checked.Node
negationOf operand = Checked.Arith (Negate operand)

-- E2: `Γ(id)`. Every resolved local is bound by Sig2, E13, E16, E20,
-- E22, P2 or P7 before its use; one that is not is a fault.
localOf ∷ ∀ s. Context s → LocalId → Gen s (Ruled s)
localOf context local = lifted
  ( maybe (Left (UnboundLocal local)) found
      (localType context local)
  )
  where
  found typed = Right
    { ty: typed.ty
    , marked: typed.marked
    , node: fixed (pure (Checked.Local local))
    , emits: none
    }
