/-
The model-to-code differential (effects dossier §8, stage 1): the
generic statement each unit proves. A unit is a list of cases, the
compiled PureScript's verdicts on them (generated, Effects/Differential/
Data*.lean, by research/effects-differential/export-lean.mjs), and a
list of mismatch positions. `AgreeExact` says there are exactly as many
verdicts as cases, every listed position is a case (listed once, in
increasing order), and the
transcription agrees with the code exactly on the cases not listed, so
the list is exact. It is proved from the Boolean `agreeB` by kernel
`decide`. Boolean verdicts are stored as a count and 64-bit words;
`BitsExact` adds that the words hold exactly that many bits, the
padding zero.
-/

namespace Effects.Differential

/-- Bit `i` of each 64-bit word, in order: the generated verdicts'
encoding (bit k % 64 of word k / 64 is case k's verdict). -/
def bitsOf (ws : List Nat) : List Bool :=
  ws.flatMap fun w => (List.range 64).map w.testBit

/-- A list of positions in strictly increasing order: no position twice. -/
def increasing : List Nat → Bool
  | a :: b :: rest => decide (a < b) && increasing (b :: rest)
  | _ => true

/-- The transcription and the code agree on case `k`, by `same`, exactly
when `k` is not a listed mismatch; cases and verdicts are as many;
the mismatches are cases, listed once each in increasing order. -/
def AgreeExact {α β : Type} (same : α → β → Bool) (cases : List α)
    (verdicts : List β) (mismatches : List Nat) : Prop :=
  cases.length = verdicts.length ∧ increasing mismatches = true ∧
  (∀ k ∈ mismatches, k < cases.length) ∧
  ∀ c v k, ((c, v), k) ∈ (cases.zip verdicts).zipIdx →
    (same c v = true ↔ k ∉ mismatches)

/-- `AgreeExact` as a Boolean, for kernel `decide`. -/
def agreeB {α β : Type} (same : α → β → Bool) (cases : List α)
    (verdicts : List β) (mismatches : List Nat) : Bool :=
  (cases.length == verdicts.length) && increasing mismatches &&
  mismatches.all (· < cases.length) &&
  (cases.zip verdicts).zipIdx.all fun p =>
    same p.1.1 p.1.2 == !mismatches.contains p.2

theorem agree_exact {α β : Type} {same : α → β → Bool} {cases : List α}
    {verdicts : List β} {mismatches : List Nat}
    (h : agreeB same cases verdicts mismatches = true) :
    AgreeExact same cases verdicts mismatches := by
  simp only [agreeB, Bool.and_eq_true, beq_iff_eq, List.all_eq_true] at h
  obtain ⟨⟨⟨hlen, hinc⟩, hmis⟩, hall⟩ := h
  refine ⟨hlen, hinc, fun k hk => by simpa using hmis k hk, ?_⟩
  intro c v k hmem
  have hk := hall _ hmem
  simp only at hk
  cases hs : same c v <;> cases hc : mismatches.contains k <;>
    simp_all

/-- Recorded Boolean verdicts, `(count, words)`: exactly enough words
for `count` bits, and every bit past `count` zero. -/
def wordsExact (v : Nat × List Nat) : Bool :=
  v.2.length == (v.1 + 63) / 64 && ((bitsOf v.2).drop v.1).all (! ·)

/-- The verdicts a `(count, words)` pair records, one per case. -/
def verdictsIn (v : Nat × List Nat) : List Bool := (bitsOf v.2).take v.1

/-- `AgreeExact` over Boolean verdicts stored as `(count, words)`. -/
def BitsExact {α : Type} (same : α → Bool → Bool) (cases : List α)
    (v : Nat × List Nat) (mismatches : List Nat) : Prop :=
  wordsExact v = true ∧ AgreeExact same cases (verdictsIn v) mismatches

theorem bits_exact {α : Type} {same : α → Bool → Bool} {cases : List α}
    {v : Nat × List Nat} {mismatches : List Nat}
    (h : (wordsExact v && agreeB same cases (verdictsIn v) mismatches)
      = true) : BitsExact same cases v mismatches := by
  simp only [Bool.and_eq_true] at h
  exact ⟨h.1, agree_exact h.2⟩

/-- A unit's mismatch positions in a per-function table keyed by unit
name; a unit the table does not name has none. -/
def misAt (table : List (String × List Nat)) (name : String) : List Nat :=
  (table.lookup name).getD []

/-- Every name in a mismatch table is a unit's, and no name is listed
twice (`misAt` reads only the first entry). -/
def misNamed {γ : Type} (table : List (String × List Nat))
    (units : List (String × γ)) : Bool :=
  (table.map Prod.fst).eraseDups.length == table.length &&
  table.all fun p => units.any fun u => u.1 == p.1

/-- A Boolean verdict list holds both answers. -/
def bothB (vs : List Bool) : Bool := vs.any id && vs.any (! ·)

end Effects.Differential
