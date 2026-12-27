-- What the body-row gate (scripts/structure-rows.mjs; docs/plans/
-- 2026-12-27-e10-body-rows.md, part 3) reads from one module, by its
-- concrete syntax tree: every write of a watched record label (an update,
-- a literal's field or pun) and every use of a watched identifier, under
-- the top-level declaration it sits in. The lists and the policy are the
-- script's. A module that does not parse cleanly is reported unparsed.
module Style.Rows (Facts, Use, facts) where

import Prelude
import Data.Array as Array
import Data.Foldable (foldMap)
import PureScript.CST (RecoveredParserResult(..), parseModule)
import PureScript.CST.Types as CST
import Style.Labels (declarationName, identUses, labelUses, moduleText)

-- `form` is "update", "field" or "name" (an identifier's use).
type Use = { declaration ∷ String, subject ∷ String, form ∷ String }

type Facts = { parsed ∷ Boolean, name ∷ String, uses ∷ Array Use }

facts
  ∷ { labels ∷ Array String, names ∷ Array String } → String → Facts
facts watched source = case parseModule source of
  ParseSucceeded parsed → moduleFacts parsed
  _ → { parsed: false, name: "", uses: [] }
  where
  moduleFacts
    ( CST.Module
        { header: CST.ModuleHeader header, body: CST.ModuleBody body }
    ) =
    { parsed: true
    , name: moduleText header.name
    , uses: foldMap declarationUses body.decls
    }
  declarationUses declaration =
    map (labelled declaration)
      (Array.filter written (labelUses (among watched.labels) declaration))
      <> map (named declaration)
        (identUses (among watched.names) declaration)
  among wanted text = Array.elem text wanted
  written use = use.form == "update" || use.form == "field"
  labelled declaration use =
    { declaration: declarationName declaration
    , subject: use.label
    , form: use.form
    }
  named declaration subject =
    { declaration: declarationName declaration, subject, form: "name" }
