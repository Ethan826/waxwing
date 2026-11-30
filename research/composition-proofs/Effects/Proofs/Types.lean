/-
Agent C's proofs for the effect-validator proof dossier
(docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3): K1-K3,
D1-D4, R1-W, R6's argument-reading part with R6 and R3-R whole, R2's
example (iv), and the refutations D3-R, D3-R2, R1-R, R5-R and R3-R's
R_noMarks parts. Each statement `X` is proved as `Effects.X_holds`. The
axioms report is Effects/Proofs/Types/Axioms.lean (`lake env lean`).
-/
import Effects.Proofs.Types.Bridge
import Effects.Proofs.Types.Shape
import Effects.Proofs.Types.Codes
import Effects.Proofs.Types.Size
import Effects.Proofs.Types.Laws
import Effects.Proofs.Types.D3
import Effects.Proofs.Types.Instances
import Effects.Proofs.Types.Refute
