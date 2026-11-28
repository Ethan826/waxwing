module Format.Go.Usage
  ( needsBoolHelper
  , needsPrint
  , usesNegate
  , usesOperator
  ) where

import Prelude
import Data.Array as Array
import Domain.Arithmetic (Arithmetic(..), BinaryOp(..), operands)
import Domain.IR.Internal as IR
import Domain.IR.Parts as Parts
import Domain.IR.Internal (Ty(..))
import Format.Go.Compare (isBoolOrdering)

-- Helpers are emitted only when some expression needs them, so programs
-- without such comparisons keep their previous output byte for byte. A Bool
-- field makes the declared type's compare helper call waxwingCmpBool.
needsBoolHelper ∷ IR.Program → Boolean
needsBoolHelper (IR.Program program) =
  Array.any hasBoolField program.ctors
    || Array.any inFunction program.functions
  where
  hasBoolField ctor = Array.elem TBool ctor.fields
  inFunction function = usesBoolOrdering function.body

usesBoolOrdering ∷ IR.Expr → Boolean
usesBoolOrdering (IR.Expr expression) = case expression.node of
  IR.Integer _ → false
  IR.Boolean _ → false
  IR.Text _ → false
  IR.Local _ → false
  IR.Call _ arguments → anyOf arguments
  IR.Construct _ arguments → anyOf arguments
  IR.Arith arith → anyOf (operands arith)
  IR.Concat left right → anyOf [ left, right ]
  IR.Interpolate parts → anyOf parts
  IR.Compare operator left right →
    isBoolOrdering operator left || anyOf [ left, right ]
  IR.If condition yes no → anyOf [ condition, yes, no ]
  IR.Match scrutinee arms → usesBoolOrdering scrutinee
    || Array.any armUses arms
  IR.FunctionRef _ → false
  IR.CtorRef _ → false
  IR.Apply applied arguments → anyOf (Array.cons applied arguments)
  IR.Lambda _ body → usesBoolOrdering body
  IR.Pipe left right → anyOf [ left, right ]
  IR.UnitValue → false
  IR.Print value → usesBoolOrdering value
  IR.Show value → usesBoolOrdering value
  IR.Crash value → usesBoolOrdering value
  IR.Block items value → anyOf (Parts.blockParts items value)
  IR.OperationRef _ _ → false
  IR.Perform _ _ _ → effects
  IR.HandlerValue _ _ → effects
  IR.Install _ _ → effects
  IR.Handle _ _ → effects
  IR.Abort _ _ → effects
  IR.RecordLiteral _ → records
  IR.FieldAccess _ _ → records
  IR.RecordUpdate _ _ → records
  IR.RecordExtension _ → records
  IR.RecordRemoval _ _ → records
  where
  anyOf = Array.any usesBoolOrdering
  effects = anyOf (Parts.effectParts expression.node)
  records = anyOf (Parts.recordParts expression.node)
  armUses arm = usesBoolOrdering arm.body

-- Whether some function applies `operator`, so its Go helper is emitted
-- only on use (D001 plan, Task 3): a program without it keeps its Go.
usesOperator ∷ BinaryOp → IR.Program → Boolean
usesOperator operator = usesArithmetic (isOperator operator)

-- Whether some function negates, for `waxwingNeg` (D001 plan, Task 5).
usesNegate ∷ IR.Program → Boolean
usesNegate = usesArithmetic isNegate

-- Whether some arithmetic node in some function satisfies `matches`.
usesArithmetic ∷ (Arithmetic IR.Expr → Boolean) → IR.Program → Boolean
usesArithmetic matches (IR.Program program) =
  Array.any inFunction program.functions
  where
  inFunction function = applies matches function.body

applies ∷ (Arithmetic IR.Expr → Boolean) → IR.Expr → Boolean
applies matches (IR.Expr expression) = case expression.node of
  IR.Integer _ → false
  IR.Boolean _ → false
  IR.Text _ → false
  IR.Local _ → false
  IR.Call _ arguments → anyOf arguments
  IR.Construct _ arguments → anyOf arguments
  IR.Arith arith → matches arith || anyOf (operands arith)
  IR.Concat left right → anyOf [ left, right ]
  IR.Interpolate parts → anyOf parts
  IR.Compare _ left right → anyOf [ left, right ]
  IR.If condition yes no → anyOf [ condition, yes, no ]
  IR.Match scrutinee arms → anyOf (Array.cons scrutinee (map armBody arms))
  IR.FunctionRef _ → false
  IR.CtorRef _ → false
  IR.Apply applied arguments → anyOf (Array.cons applied arguments)
  IR.Lambda _ body → applies matches body
  IR.Pipe left right → anyOf [ left, right ]
  IR.UnitValue → false
  IR.Print value → applies matches value
  IR.Show value → applies matches value
  IR.Crash value → applies matches value
  IR.Block items value → anyOf (Parts.blockParts items value)
  IR.OperationRef _ _ → false
  IR.Perform _ _ _ → effects
  IR.HandlerValue _ _ → effects
  IR.Install _ _ → effects
  IR.Handle _ _ → effects
  IR.Abort _ _ → effects
  IR.RecordLiteral _ → records
  IR.FieldAccess _ _ → records
  IR.RecordUpdate _ _ → records
  IR.RecordExtension _ → records
  IR.RecordRemoval _ _ → records
  where
  anyOf = Array.any (applies matches)
  effects = anyOf (Parts.effectParts expression.node)
  records = anyOf (Parts.recordParts expression.node)
  armBody arm = arm.body

-- The node's own operator, whatever its operands hold.
isOperator ∷ BinaryOp → Arithmetic IR.Expr → Boolean
isOperator operator (Binary used _ _) = used == operator
isOperator _ (Negate _) = false

-- Whether the node itself is unary minus. Every shape is named, so a new
-- one fails to compile here.
isNegate ∷ Arithmetic IR.Expr → Boolean
isNegate (Binary Plus _ _) = false
isNegate (Binary Minus _ _) = false
isNegate (Binary Times _ _) = false
isNegate (Negate _) = true

-- Whether fmt is used: by a print, and by a crash, which renders its value
-- as a print does (Format.Go.Report).
needsPrint ∷ IR.Program → Boolean
needsPrint (IR.Program program) = Array.any inFunction program.functions
  where
  inFunction function = prints function.body

-- `show` of an Int or a Bool is formatted by fmt.Sprint; every other type
-- is rendered by a printer or directly, which need not import fmt.
formatsAlone ∷ Ty → Boolean
formatsAlone = case _ of
  TInt → true
  TBool → true
  _ → false

prints ∷ IR.Expr → Boolean
prints (IR.Expr expression) = case expression.node of
  IR.Print _ → true
  IR.Show value → formatsAlone (IR.typeOf value) || prints value
  IR.Crash _ → true
  IR.Integer _ → false
  IR.Boolean _ → false
  IR.Text _ → false
  IR.Local _ → false
  IR.FunctionRef _ → false
  IR.CtorRef _ → false
  IR.UnitValue → false
  IR.Call _ arguments → anyOf arguments
  IR.Construct _ arguments → anyOf arguments
  IR.Arith arith → anyOf (operands arith)
  IR.Concat left right → anyOf [ left, right ]
  IR.Interpolate parts → anyOf parts
  IR.Compare _ left right → anyOf [ left, right ]
  IR.If condition yes no → anyOf [ condition, yes, no ]
  IR.Match scrutinee arms → prints scrutinee || Array.any armPrints arms
  IR.Apply callee arguments → anyOf (Array.cons callee arguments)
  IR.Lambda _ body → prints body
  IR.Pipe left right → anyOf [ left, right ]
  IR.Block items value → anyOf (Parts.blockParts items value)
  IR.OperationRef _ _ → false
  IR.Perform _ _ _ → effects
  IR.HandlerValue _ _ → effects
  IR.Install _ _ → effects
  IR.Handle _ _ → effects
  IR.Abort _ _ → effects
  IR.RecordLiteral _ → records
  IR.FieldAccess _ _ → records
  IR.RecordUpdate _ _ → records
  IR.RecordExtension _ → records
  IR.RecordRemoval _ _ → records
  where
  anyOf = Array.any prints
  effects = anyOf (Parts.effectParts expression.node)
  records = anyOf (Parts.recordParts expression.node)
  armPrints arm = prints arm.body
