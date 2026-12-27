import Effects.Proofs.Marks
import Effects.Proofs.Rows
import Effects.Proofs.Types
import Effects.Proofs.Defaults
import Effects.Proofs.Built
import Effects.Proofs.Controls
import Effects.Proofs.Differential
import Effects.Proofs.Emptying
import Effects.Proofs.Index
import Effects.Proofs.Links
import Effects.Proofs.W3

/-!
Root of the effects dossier's proofs: agents A to D, the §5 controls,
and the model-to-code differential (§8, Effects/Proofs/Differential).
Built holds H5a to H5-types (statements round 2, Part 3).
Index holds the fast checker's IDX0 to IDX3, CC and CH (round 3, Part 2 (b)).
Links ties `eraseM` and `settleRT` to the compiled code on fixed tables
(docs/plans/2026-12-26-h5e-h5f-links.md).
W3 holds the corpus gate's lemmas (round 2, §2.3).
Each agent's modules import the statements interface and, for C, D and
the controls, the earlier agents' proved lemmas.
-/
