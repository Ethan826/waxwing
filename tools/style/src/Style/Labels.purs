-- Uses of record labels and of identifiers in one top-level declaration,
-- by its concrete syntax tree, for the trace gate (Style.Trace) and the
-- body-row gate (Style.Rows).
module Style.Labels
  ( LabelUse
  , declarationName
  , delimitedItems
  , identText
  , identUses
  , labelUses
  , moduleText
  , separatedItems
  , wrappedItems
  ) where

import Prelude
import Data.Array as Array
import Data.Foldable (foldMap)
import Data.Maybe (maybe)
import Data.Tuple (Tuple(..))
import PureScript.CST.Traversal (defaultMonoidalVisitor, foldMapDecl)
import PureScript.CST.Types as CST

-- `form` is "accessor" (once per path that names the label), "update", "field"
-- (a literal's field or pun) or "binder" (a record pattern's).
type LabelUse = { label ∷ String, form ∷ String }

-- Every use of a label that `wanted` accepts.
labelUses ∷ (String → Boolean) → CST.Declaration Void → Array LabelUse
labelUses wanted = Array.filter (wanted <<< _.label) <<< foldMapDecl visitor
  where
  visitor = defaultMonoidalVisitor
    { onExpr = expressionUses, onBinder = binderUses }

-- Every use, in an expression, of an identifier or a constructor that
-- `wanted` accepts, however qualified.
identUses ∷ (String → Boolean) → CST.Declaration Void → Array String
identUses wanted = foldMapDecl visitor
  where
  visitor = defaultMonoidalVisitor { onExpr = identifiers }
  identifiers = case _ of
    CST.ExprIdent (CST.QualifiedName { name: CST.Ident text }) →
      Array.filter wanted [ text ]
    CST.ExprConstructor (CST.QualifiedName { name: CST.Proper text }) →
      Array.filter wanted [ text ]
    _ → []

declarationName ∷ CST.Declaration Void → String
declarationName = case _ of
  CST.DeclValue fields → identText fields.name
  CST.DeclInstanceChain _ → "instance"
  _ → ""

moduleText ∷ CST.Name CST.ModuleName → String
moduleText (CST.Name { name: CST.ModuleName text }) = text

identText ∷ CST.Name CST.Ident → String
identText (CST.Name { name: CST.Ident text }) = text

separatedItems ∷ ∀ a. CST.Separated a → Array a
separatedItems (CST.Separated items) = Array.cons items.head
  (map itemOf items.tail)
  where
  itemOf (Tuple _ item) = item

wrappedItems ∷ ∀ a. CST.Wrapped (CST.Separated a) → Array a
wrappedItems (CST.Wrapped wrapped) = separatedItems wrapped.value

delimitedItems ∷ ∀ a. CST.Delimited a → Array a
delimitedItems (CST.Wrapped wrapped) = maybe [] separatedItems wrapped.value

expressionUses ∷ CST.Expr Void → Array LabelUse
expressionUses = case _ of
  CST.ExprRecordAccessor accessor →
    Array.nub (map (used "accessor") (separatedItems accessor.path))
  CST.ExprRecordUpdate _ updates → foldMap updateUses (wrappedItems updates)
  CST.ExprRecord fields → map (labeledUse "field") (delimitedItems fields)
  _ → []

binderUses ∷ CST.Binder Void → Array LabelUse
binderUses = case _ of
  CST.BinderRecord fields → map (labeledUse "binder") (delimitedItems fields)
  _ → []

updateUses ∷ CST.RecordUpdate Void → Array LabelUse
updateUses = case _ of
  CST.RecordUpdateLeaf label _ _ → [ used "update" label ]
  CST.RecordUpdateBranch label nested → Array.cons (used "update" label)
    (foldMap updateUses (wrappedItems nested))

labeledUse ∷ ∀ a. String → CST.RecordLabeled a → LabelUse
labeledUse form = case _ of
  CST.RecordPun name → { label: identText name, form }
  CST.RecordField label _ _ → used form label

used ∷ String → CST.Name CST.Label → LabelUse
used form (CST.Name { name: CST.Label text }) = { label: text, form }
