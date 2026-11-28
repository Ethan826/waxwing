-- Int arithmetic as one node shape shared by every tree (Syntax, Resolved,
-- Checked, IR), so each whole-tree walk has one case that folds or
-- traverses the operands (D001; design docs/plans/2026-10-23-int-
-- arithmetic-design.md, section 7 step 0). The operators are built-in
-- nodes, a documented stopgap permitted by the design's Rulings: they are
-- not resolved through a prelude or dictionaries (C001), and this node is
-- the single place to remove when operator resolution is designed.
module Domain.Arithmetic
  ( Arithmetic(..)
  , BinaryOp(..)
  , operands
  ) where

import Prelude
import Data.Foldable (class Foldable)
import Data.Traversable (class Traversable)

-- Binary `+` and `-` (plan Task 3) and `*` (Task 4). Each case over the
-- operators names every one, with no wildcard, so a new operator fails to
-- compile wherever its meaning must be decided.
data BinaryOp = Plus | Minus | Times

-- Operands in written order, which is evaluation order (left then right).
-- `Negate` is unary minus (plan Task 5), with one operand. Each case over
-- the shapes names both, with no wildcard, so a new shape fails to
-- compile wherever its meaning must be decided.
data Arithmetic e = Binary BinaryOp e e | Negate e

derive instance eqBinaryOp ∷ Eq BinaryOp
derive instance functorArithmetic ∷ Functor Arithmetic
derive instance foldableArithmetic ∷ Foldable Arithmetic
derive instance traversableArithmetic ∷ Traversable Arithmetic

-- The operands, left to right; unary minus has one.
operands ∷ ∀ e. Arithmetic e → Array e
operands (Binary Plus left right) = [ left, right ]
operands (Binary Minus left right) = [ left, right ]
operands (Binary Times left right) = [ left, right ]
operands (Negate operand) = [ operand ]
