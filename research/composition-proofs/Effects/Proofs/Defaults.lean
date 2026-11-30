/-
Agent D's proofs for the effect-validator proof dossier
(docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3): H2,
H3b's first step `H3b_sourceOnly`, H3b, J1, J5 and the refutation H3,
each as `Effects.X_holds`, with H2's and H3's controls and the marks
controls §5 assigns (MarkControls). Helpers live in
`Effects.DefaultsD`. The axioms report is
Effects/Proofs/Defaults/Axioms.lean (run with `lake env lean`).
-/
import Effects.Proofs.Defaults.Tails
import Effects.Proofs.Defaults.Maps
import Effects.Proofs.Defaults.Source
import Effects.Proofs.Defaults.Forced
import Effects.Proofs.Defaults.SourceOnly
import Effects.Proofs.Defaults.H2
import Effects.Proofs.Defaults.Controls
import Effects.Proofs.Defaults.Complete
import Effects.Proofs.Defaults.J1
import Effects.Proofs.Defaults.Holes
import Effects.Proofs.Defaults.J5
import Effects.Proofs.Defaults.MarkControls
