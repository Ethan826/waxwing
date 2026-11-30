/-
Agent B's proofs for the effect-validator proof dossier
(docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3): the
generic row statements R0-R5, R6's R_key part, F1, H1, and the
refutations R-dir, R4-R, R3-R's R_key part and H1-R. Each statement
`X` of Effects/Statements is proved as `Effects.X_holds`. The axioms
report is Effects/Proofs/Rows/Axioms.lean (run with `lake env lean`).
-/
import Effects.Proofs.Rows.Lists
import Effects.Proofs.Rows.Groups
import Effects.Proofs.Rows.Build
import Effects.Proofs.Rows.RowEqual
import Effects.Proofs.Rows.Consume
import Effects.Proofs.Rows.SubB
import Effects.Proofs.Rows.Edges
import Effects.Proofs.Rows.Marks
import Effects.Proofs.Rows.Sites
import Effects.Proofs.Rows.Defaults
