/-
The owner's statements interface for the effect-validator proof dossier
(docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3, statements
approved by the owner 2026-11-30): every definition the statements use
(Effects/Model) and every statement and refutation of §4 as a named
`def … : Prop` (Effects/Statements). It contains no proofs. Proofs live
elsewhere and are written against these names; nothing in this file,
Effects/Model or Effects/Statements may be edited by a proof agent. A
statement believed false is reported to the owner with a
counterexample, never changed. Revision 5 (statements round 2, approved
2026-12-11, docs/plans/2026-12-11-effects-statements-round2.md) adds
B1-B4 (Bridges), W1-W3 (Written) and H5a to H5-types (Built), and
withdraws H4 and H5. Statements round 3 (records, approved 2026-12-12,
docs/plans/2026-12-12-effects-statements-records.md) adds records to
the model, restates H5c, H5c-rec, H5-types and B1a, gives B3a and B3b
settleTy's record-tail argument, and adds Records
(eraseRec_agrees, N2) and Index (IDX0-3, CC, CH, over Model/Index).
Emptying (approved 2026-12-27, docs/plans/2026-12-27-hprime-statements.md)
adds HP4 and its two refuted variants, over Model/Emptying.
-/
import Effects.Statements.Marks
import Effects.Statements.Rows
import Effects.Statements.Types
import Effects.Statements.Consume
import Effects.Statements.Defaults
import Effects.Statements.Joint
import Effects.Statements.Bridges
import Effects.Statements.Written
import Effects.Statements.Built
import Effects.Statements.Records
import Effects.Statements.Index
import Effects.Statements.Emptying
