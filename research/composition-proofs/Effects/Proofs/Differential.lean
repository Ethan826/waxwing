import Effects.Proofs.Differential.Units
import Effects.Proofs.Differential.Marks
import Effects.Proofs.Differential.Unary
import Effects.Proofs.Differential.RowEqual
import Effects.Proofs.Differential.Types
import Effects.Proofs.Differential.Consume
import Effects.Proofs.Differential.Framed
import Effects.Proofs.Differential.WellKeyed
import Effects.Proofs.Differential.Recorded

/-!
The model-to-code differential (effects dossier §8, stage 1): the
compiled PureScript's verdicts, generated into Effects/Differential by
research/effects-differential/export-lean.mjs, checked against the Lean
transcriptions by kernel `decide`. Units.lean and Units/ are generated
by the same script, one theorem per unit.
-/
