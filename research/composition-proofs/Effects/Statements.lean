/-
The owner's statements interface for the effect-validator proof dossier
(docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3, statements
approved by the owner 2026-11-30): every definition the statements use
(Effects/Model) and every statement and refutation of §4 as a named
`def … : Prop` (Effects/Statements). It contains no proofs. Proofs live
elsewhere and are written against these names; nothing in this file,
Effects/Model or Effects/Statements may be edited by a proof agent. A
statement believed false is reported to the owner with a
counterexample, never changed.
-/
import Effects.Statements.Marks
import Effects.Statements.Rows
import Effects.Statements.Types
import Effects.Statements.Consume
import Effects.Statements.Defaults
import Effects.Statements.Joint
