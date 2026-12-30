/-
Every mismatch the differential found, one table per function, keyed
by unit name (research/effects-differential/units.mjs), each a list of
case positions in that unit. A mismatch means the Lean transcription
and the compiled PureScript disagree on that case; neither side is
presumed correct (dossier §8). The unit theorems state each table as
exact: the two sides agree on every case not listed and disagree on
every case listed. Found by research/effects-differential/
mismatches.lean, checked by kernel `decide`.
-/
import Effects.Proofs.Differential.Checks

namespace Effects.Differential

/-- holds: none found. -/
def holdsMismatches : List (String × List Nat) := []
/-- sameTerm: none found. -/
def sameTermMismatches : List (String × List Nat) := []
/-- grouped: none found. -/
def groupedMismatches : List (String × List Nat) := []
/-- defer: none found. -/
def deferMismatches : List (String × List Nat) := []
/-- entry: none found. -/
def entryMismatches : List (String × List Nat) := []
/-- handlerLit: none found. -/
def handlerLitMismatches : List (String × List Nat) := []
/-- rowEqual: none found. -/
def rowEqualMismatches : List (String × List Nat) := []
/-- samePTy: none found. -/
def samePTyMismatches : List (String × List Nat) := []
/-- consume: none found. -/
def consumeMismatches : List (String × List Nat) := []
/-- framed: none found. -/
def framedMismatches : List (String × List Nat) := []
/-- wellKeyed: none found. -/
def wellKeyedMismatches : List (String × List Nat) := []
/-- equal: none found. -/
def equalMismatches : List (String × List Nat) := []
/-- failConcrete: none found. -/
def failConcreteMismatches : List (String × List Nat) := []

end Effects.Differential
