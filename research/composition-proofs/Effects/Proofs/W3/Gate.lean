/-
Joining W3 over the corpus gate's elements (effects statements round 2,
§2.3, "W3, the gate"; fix-check B). W3 is EXPERIMENTALLY CHECKED,
AWAITING PROOF: research/effects-w3/export-lean.mjs writes each corpus
element as Lean data with its kernel checks, Effects/Proofs/W3/Element.lean
turns an element's checks into `W3` on it, and these lemmas join the
elements into groups and the groups into the corpus. They prove nothing
about programs outside that data. An element whose recorded obligations
do not all read through its completed package is outside the claim; the
gate counts such elements (research/effects-w3/pinned.json).
-/
import Effects.Statements.Written

namespace Effects.W3Gate

open Effects

/-- W3 on two lists gives W3 on their concatenation. -/
theorem w3_append {C D : List (Problem × List MObl × Pkg)}
    (hC : W3 C) (hD : W3 D) : W3 (C ++ D) := by
  intro c hc os hos
  rcases List.mem_append.mp hc with h | h
  · exact hC c h os hos
  · exact hD c h os hos

/-- W3 on one element and on a list gives W3 on the element before the
list. -/
theorem w3_cons {c : Problem × List MObl × Pkg}
    {C : List (Problem × List MObl × Pkg)} (hc : W3 [c]) (hC : W3 C) :
    W3 (c :: C) := w3_append hc hC

/-- W3 on the empty list. -/
theorem w3_nil : W3 [] := by
  intro c hc
  cases hc

end Effects.W3Gate
