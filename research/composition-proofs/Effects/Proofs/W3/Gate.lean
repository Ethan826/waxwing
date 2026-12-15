/-
The W3 corpus gate's check (effects statements round 2, §2.3, "W3, the
gate"; fix-check B). W3 is EXPERIMENTALLY CHECKED, AWAITING PROOF: these
lemmas turn a kernel `decide` on generated corpus data
(Effects/W3/Data*.lean, research/effects-w3/export-lean.mjs) into `W3`
on that data; they prove nothing about programs outside it.

`w3Status c` is `none` when an element's recorded obligations do not
all read through its completed package (outside the claim, counted),
and otherwise `some b`, `b` whether they are Written. A unit's check
compares the statuses with the exporter's expected list, which holds
only `none` and `some true`: so a non-Written element fails the check,
and the `none` elements are exactly the ones the exporter names.
-/
import Effects.Statements.Written

namespace Effects.W3Gate

open Effects

/-- One element's status: `none` when its obligations do not all read,
else whether they are Written. -/
def w3Status (c : Problem × List MObl × Pkg) : Option Bool :=
  (oblsOf (complete c.1 c.2.2) c.2.1).map fun os => decide (Written os)

/-- A unit's check: its statuses are `expected`, and `expected` holds no
`some false`. -/
def unitCheck (C : List (Problem × List MObl × Pkg))
    (expected : List (Option Bool)) : Bool :=
  decide (C.map w3Status = expected) && expected.all (· != some false)

/-- A passing check gives W3 on the unit. -/
theorem w3_of_check (C : List (Problem × List MObl × Pkg))
    (expected : List (Option Bool)) (h : unitCheck C expected = true) :
    W3 C := by
  intro c hc os hos
  simp only [unitCheck, Bool.and_eq_true, decide_eq_true_eq,
    List.all_eq_true] at h
  obtain ⟨hmap, hall⟩ := h
  have hin : w3Status c ∈ expected := hmap ▸ List.mem_map_of_mem hc
  have hne := hall _ hin
  simp only [w3Status, hos, Option.map_some] at hne
  cases hw : decide (Written os)
  · rw [hw] at hne
    exact absurd hne (by decide)
  · exact of_decide_eq_true hw

/-- W3 on two lists gives W3 on their concatenation. -/
theorem w3_append {C D : List (Problem × List MObl × Pkg)}
    (hC : W3 C) (hD : W3 D) : W3 (C ++ D) := by
  intro c hc os hos
  rcases List.mem_append.mp hc with h | h
  · exact hC c h os hos
  · exact hD c h os hos

/-- W3 on the empty list. -/
theorem w3_nil : W3 [] := by
  intro c hc
  cases hc

end Effects.W3Gate
