-- What the trace gate (scripts/structure-trace.mjs; tranche 2 Task 7,
-- design §C.4, dossier §18.155 (4)) reads from one module, by its
-- concrete syntax tree: the export list, the imports, every instance
-- head's class and type constructors, and every use of a record label
-- `trace` (an accessor path naming it, a record update, literal field or
-- pun, a record pattern) under the top-level declaration it sits in. The
-- policy (allowlist, importers, instances) is the script's. A module that
-- does not parse cleanly is reported unparsed, never read partly.
module Style.Trace (Facts, Imported, InstanceFact, Use, facts) where

import Prelude
import Data.Foldable (foldMap, intercalate)
import Data.Maybe (maybe)
import Data.Tuple (Tuple(..))
import PureScript.CST (RecoveredParserResult(..), parseModule)
import PureScript.CST.Traversal
  ( defaultMonoidalVisitor
  , foldMapType
  )
import PureScript.CST.Types as CST
import Style.Labels
  ( declarationName
  , delimitedItems
  , identText
  , labelUses
  , moduleText
  , separatedItems
  , wrappedItems
  )

type Use = { declaration ∷ String, form ∷ String }

type Imported =
  { name ∷ String, open ∷ Boolean, hiding ∷ Boolean, names ∷ Array String }

type InstanceFact = { className ∷ String, types ∷ Array String }

-- `exportList` is false when the header has none (everything exported).
type Facts =
  { parsed ∷ Boolean
  , name ∷ String
  , exportList ∷ Boolean
  , exported ∷ Array String
  , imports ∷ Array Imported
  , uses ∷ Array Use
  , instances ∷ Array InstanceFact
  }

facts ∷ String → Facts
facts source = case parseModule source of
  ParseSucceeded parsed → moduleFacts parsed
  _ → unparsed

unparsed ∷ Facts
unparsed =
  { parsed: false
  , name: ""
  , exportList: false
  , exported: []
  , imports: []
  , uses: []
  , instances: []
  }

moduleFacts ∷ CST.Module Void → Facts
moduleFacts
  ( CST.Module
      { header: CST.ModuleHeader header, body: CST.ModuleBody body }
  ) =
  { parsed: true
  , name: moduleText header.name
  , exportList: maybe false (const true) header.exports
  , exported: maybe [] (foldMap exportName <<< wrappedItems) header.exports
  , imports: map imported header.imports
  , uses: foldMap declarationUses body.decls
  , instances: foldMap declarationInstances body.decls
  }

traceLabel ∷ String
traceLabel = "trace"

properText ∷ CST.Name CST.Proper → String
properText (CST.Name { name: CST.Proper text }) = text

operatorText ∷ CST.Name CST.Operator → String
operatorText (CST.Name { name: CST.Operator text }) = "(" <> text <> ")"

membersText ∷ CST.DataMembers → String
membersText = case _ of
  CST.DataAll _ → "(..)"
  CST.DataEnumerated names → "("
    <> intercalate ", "
      (map properText (delimitedItems names))
    <> ")"

exportName ∷ CST.Export Void → Array String
exportName = case _ of
  CST.ExportValue name → [ identText name ]
  CST.ExportOp name → [ operatorText name ]
  CST.ExportType name members →
    [ properText name <> maybe "" membersText members ]
  CST.ExportTypeOp _ name → [ "type " <> operatorText name ]
  CST.ExportClass _ name → [ "class " <> properText name ]
  CST.ExportModule _ name → [ "module " <> moduleText name ]
  CST.ExportError error → absurd error

importName ∷ CST.Import Void → Array String
importName = case _ of
  CST.ImportValue name → [ identText name ]
  CST.ImportOp name → [ operatorText name ]
  CST.ImportType name members →
    [ properText name <> maybe "" membersText members ]
  CST.ImportTypeOp _ name → [ "type " <> operatorText name ]
  CST.ImportClass _ name → [ "class " <> properText name ]
  CST.ImportError error → absurd error

imported ∷ CST.ImportDecl Void → Imported
imported (CST.ImportDecl declaration) =
  { name: moduleText declaration.module
  , open: maybe true (const false) declaration.names
  , hiding: maybe false hidingOf declaration.names
  , names: maybe [] listed declaration.names
  }
  where
  hidingOf (Tuple keyword _) = maybe false (const true) keyword
  listed (Tuple _ list) = foldMap importName (wrappedItems list)

declarationUses ∷ CST.Declaration Void → Array Use
declarationUses declaration = map located
  (labelUses (eq traceLabel) declaration)
  where
  located use = { declaration: declarationName declaration, form: use.form }

declarationInstances ∷ CST.Declaration Void → Array InstanceFact
declarationInstances = case _ of
  CST.DeclInstanceChain chain → map instanceHead (separatedItems chain)
  CST.DeclDerive _ _ head → [ headFact head ]
  _ → []
  where
  instanceHead (CST.Instance instance_) = headFact instance_.head

headFact ∷ CST.InstanceHead Void → InstanceFact
headFact head =
  { className: qualifiedText head.className
  , types: foldMap (foldMapType visitor) head.types
  }
  where
  visitor = defaultMonoidalVisitor { onType = constructorNames }

constructorNames ∷ CST.Type Void → Array String
constructorNames = case _ of
  CST.TypeConstructor name → [ qualifiedText name ]
  _ → []

qualifiedText ∷ CST.QualifiedName CST.Proper → String
qualifiedText (CST.QualifiedName { name: CST.Proper text }) = text
