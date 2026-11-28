module Format.Go.Expression (expression) where

import Prelude
import Data.Array as Array
import Data.String.Common (joinWith)
import Domain.Arithmetic (Arithmetic(..), BinaryOp(..))
import Domain.IR.Internal as IR
import Domain.IR.Internal (Ty)
import Format.Go.Block (lowerBlock)
import Format.Go.Compare (comparison)
import Format.Go.Extension (lowerExtension, lowerRemoval)
import Format.Go.Data (boolean, goTextLiteral, goType, integer, localName)
import Format.Go.Capture (union)
import Format.Go.Effect (lowerHandlerValue)
import Format.Go.Handle (lowerAbort, lowerHandle, lowerInstall)
import Format.Go.Lambda (lowerLambda)
import Format.Go.Lowered
  ( Lowered
  , Scope
  , Several
  , both
  , ctorWrapper
  , functionWrapper
  , leaf
  , operationWrapper
  , several
  , variable
  )
import Format.Go.Match (lowerMatch)
import Format.Go.Pipe (lowerPipe)
import Format.Go.Record (lowerAccess, lowerLiteral, lowerUpdate)
import Format.Go.Report (lowerCrash)
import Format.Go.Show (printed, shown)
import Format.Go.Value (applyValue, named, reference)

-- `next` is the number the first lifted function met in pre-order will
-- take; each match, lambda, temporary pipe, application helper and block
-- becomes its own top-level function (Format.Go.Match, .Lambda, .Pipe,
-- .Apply, .Block). Unit is Go's `struct{}`, its value `struct{}{}`.
-- One arm per node, each delegating; a flat exhaustive dispatch.
expression ∷ Scope → Int → IR.Expr → Lowered
expression scope next whole@(IR.Expr term) = case term.node of
  IR.Integer value → leaf next (integer value)
  IR.Boolean value → leaf next (boolean value)
  IR.Text value → leaf next (goTextLiteral value)
  IR.Local id → variable next (localName id) id term.ty
  IR.Call id arguments →
    named scope lower next (functionWrapper scope.shape id) whole arguments
  IR.Construct id arguments →
    named scope lower next (ctorWrapper scope.shape id) whole arguments
  IR.Arith (Binary operator left right) → pair (binary operator) left right
  IR.Arith (Negate operand) → renderedWith negation (lower next operand)
  IR.Concat left right → pair concatenation left right
  IR.Interpolate parts → joined interpolation (each parts)
  IR.Compare operator left right →
    pair (comparison operator (IR.typeOf left)) left right
  IR.If condition yes no →
    joined (conditional term.ty) (each [ condition, yes, no ])
  IR.Match scrutinee arms → lowerMatch scope lower next term.ty scrutinee arms
  IR.FunctionRef id → reference next (functionWrapper scope.shape id)
  IR.CtorRef id → reference next (ctorWrapper scope.shape id)
  IR.Apply callee arguments → applyValue scope lower next callee arguments
  IR.Lambda parameters body →
    lowerLambda scope lower next whole parameters body
  IR.Pipe left right → lowerPipe scope lower next whole left right
  IR.UnitValue → leaf next "struct{}{}"
  IR.Print value → printedValue (IR.typeOf value) (lower next value)
  IR.Show value → shownValue (IR.typeOf value) (lower next value)
  IR.Crash value → lowerCrash lower next term.ty value
  IR.Block items value → lowerBlock scope lower next term.ty items value
  IR.OperationRef key position →
    reference next (operationWrapper scope.shape key position)
  IR.Perform key position arguments →
    named scope lower next (operationWrapper scope.shape key position) whole
      arguments
  IR.HandlerValue key clauses → lowerHandlerValue scope lower next key clauses
  IR.Install handler body →
    lowerInstall scope lower next term.ty handler body
  IR.Handle body clauses → lowerHandle scope lower next term.ty body clauses
  IR.Abort family value → lowerAbort scope lower next term.ty family value
  IR.RecordLiteral fields → lowerLiteral lower next term.ty fields
  IR.FieldAccess record label → lowerAccess lower next term.ty record label
  IR.RecordUpdate record fields →
    lowerUpdate lower next term.ty record fields
  IR.RecordExtension parts →
    lowerExtension scope.shape.records lower next term.ty parts
  IR.RecordRemoval record _ →
    lowerRemoval scope.shape.records lower next term.ty record
  where
  lower = expression scope
  each = several lower next
  pair = both lower next

joined ∷ (Array String → String) → Several → Lowered
joined render parts =
  { code: render parts.codes
  , next: parts.next
  , lifted: parts.lifted
  , free: union parts.frees
  , wrappers: parts.wrappers
  }

-- One Go helper per operator. A helper takes variables, so Go never folds
-- an overflowing constant expression and the result wraps (design §1).
binary ∷ BinaryOp → String → String → String
binary = case _ of
  Plus → addition
  Minus → subtraction
  Times → multiplication

addition ∷ String → String → String
addition left right = "waxwingAdd(" <> left <> ", " <> right <> ")"

-- Emitted only when the program uses `-` (Format.Go, `usesOperator`).
subtraction ∷ String → String → String
subtraction left right = "waxwingSub(" <> left <> ", " <> right <> ")"

-- Emitted only when the program uses `*` (Format.Go, `usesOperator`).
multiplication ∷ String → String → String
multiplication left right = "waxwingMul(" <> left <> ", " <> right <> ")"

-- Emitted only when the program uses unary minus (Format.Go,
-- `usesNegate`). A variable, so `-(-2147483648)` wraps to INT_MIN
-- instead of being a constant Go rejects.
negation ∷ String → String
negation operand = "waxwingNeg(" <> operand <> ")"

-- One operand's code, rendered; its lifted functions and captures kept.
renderedWith ∷ (String → String) → Lowered → Lowered
renderedWith render lowered = lowered { code = render lowered.code }

concatenation ∷ String → String → String
concatenation left right = "(" <> left <> " + " <> right <> ")"

-- Go evaluates the operands of `+` left to right, so the parts keep their
-- order (Text v1 plan, amendment 2). An empty list is the empty string.
interpolation ∷ Array String → String
interpolation codes = "(" <> joinWith " + " (orEmpty codes) <> ")"
  where
  orEmpty parts = if Array.null parts then [ "\"\"" ] else parts

-- `if` keeps its immediately invoked closure; nested `if` branches build
-- at the nesting limit (test/depth.test.mjs), unlike nested match closures.
conditional ∷ Ty → Array String → String
conditional ty codes = joinWith "" (Array.zipWith append pieces codes)
  <> " }()"
  where
  pieces = [ "func() " <> goType ty <> " { if ", " { return ", " }; return " ]

shownValue ∷ Ty → Lowered → Lowered
shownValue ty value = value { code = shown ty value.code }

printedValue ∷ Ty → Lowered → Lowered
printedValue ty value = value
  { code = "func() struct{} { fmt.Println("
      <> printed ty value.code
      <> "); return struct{}{} }()"
  }
