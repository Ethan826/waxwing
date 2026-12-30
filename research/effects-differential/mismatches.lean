/-
Finds the differential's mismatches by evaluation (not a proof): for
each generated unit, the case positions where the Lean transcription and
the code's recorded verdict differ. Run from research/composition-proofs
after `lake build Effects.Proofs.Differential.Checks`:
  lake env lean ../effects-differential/mismatches.lean
The theorems in Effects/Proofs/Differential then state each list as
exact, checked by kernel `decide`.
-/
import Effects.Proofs.Differential.Checks

open Effects Effects.Differential Effects.Differential.Data

/-- Prints each unit with mismatches, by name. -/
def report (rows : List (String × List Nat)) : IO Unit :=
  for (name, found) in rows do
    if !found.isEmpty then IO.println s!"{name}: {found}"

#eval report (holdsUnits.map fun (n, u) =>
  (n, mismatchesOf holdsSame u.1 (verdictsIn u.2)))
#eval report (sameTermUnits.map fun (n, u) =>
  (n, mismatchesOf sameTermSame u.1 (verdictsIn u.2)))
#eval report (groupedUnits.map fun (n, u) =>
  (n, mismatchesOf groupedSame u.1 u.2))
#eval report (deferUnits.map fun (n, u) =>
  (n, mismatchesOf deferSame u.1 (verdictsIn u.2)))
#eval report (entryUnits.map fun (n, u) =>
  (n, mismatchesOf entrySame u.1 (verdictsIn u.2)))
#eval report (handlerLitUnits.map fun (n, u) =>
  (n, mismatchesOf (litSame u.1) u.2.1 (verdictsIn u.2.2)))
#eval report (rowEqualUnits.map fun (n, u) =>
  (n, mismatchesOf (rowEqualSame u.1) u.2.1 (verdictsIn u.2.2)))
#eval report (samePTyUnits.map fun (n, u) =>
  (n, mismatchesOf samePTySame u.1 (verdictsIn u.2)))
#eval report (consumeUnits.map fun (n, u) =>
  (n, mismatchesOf (consumeSame u.1) u.2.1 (verdictsIn u.2.2)))
#eval report (framedUnits.map fun (n, u) =>
  (n, mismatchesOf (framedSame u.1 u.2.1 u.2.2.1) u.2.2.2.1
    (verdictsIn u.2.2.2.2)))
#eval report (wellKeyedUnits.map fun (n, u) =>
  (n, mismatchesOf wellKeyedSame u.1 (verdictsIn u.2)))
#eval report (equalUnits.map fun (n, u) =>
  (n, mismatchesOf equalSame u.1 (verdictsIn u.2)))
#eval report (failConcreteUnits.map fun (n, u) =>
  (n, mismatchesOf failConcreteSame u.1 (verdictsIn u.2)))
#eval IO.println "done"
