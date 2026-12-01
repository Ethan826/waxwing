/-
Non-vacuity and necessity controls for the row statements (dossier §5,
"R0-R6, F1", and "Hypotheses"), added in the completed-dossier review
(revision 4). Each shows either that a statement's hypotheses hold on a
real case, or that dropping a hypothesis, or swapping in the named
mutant, changes a verdict. Closed by kernel `decide` or by applying the
proved `_holds` theorems.
-/
import Effects.Proofs.Rows
import Effects.Proofs.Types
import Effects.Examples

namespace Effects.Controls

open Effects Effects.Examples

/-! R2's examples (ii) and (iii), on labels that are numbers. -/

/-- Each number is its own key: 0 stands for `Log`, 1 for `Ask`. -/
def keyN : Nat → Option Nat := some

/-- A relation between any two labels: symmetric and transitive, but it
ignores keys. -/
abbrev anyRel : Nat → Nat → Prop := fun _ _ => True

/-- §5, R2 (ii): key respect is needed. `anyRel` meets every other
hypothesis of R2, yet ⟨Log⟩ into ⟨Ask⟩ satisfies R2's right side (eq-head,
no matched pairs) while E2Row refuses it. -/
theorem R2_ex_ii :
    (∀ a b, anyRel a b → anyRel b a) ∧
    (∀ a b c, anyRel a b → anyRel b c → anyRel a c) ∧
    ¬ (∀ a b, anyRel a b → keyN a = keyN b) ∧
    ReflOn anyRel (⟨[0], .closed⟩ : Row Nat) ∧
    ReflOn anyRel (⟨[1], .closed⟩ : Row Nat) ∧
    ¬ (E2Row keyN anyRel anyRel true ⟨[0], .closed⟩ ⟨[1], .closed⟩ ↔
      (∃ ε : Row Nat,
        Eqv keyN anyRel ⟨[0] ++ ε.labels, ε.tail⟩ ⟨[1], .closed⟩) ∧
      EdgesHold keyN anyRel (⟨[0], .closed⟩ : Row Nat) ⟨[1], .closed⟩) :=
  ⟨fun _ _ h => h, fun _ _ _ h _ => h,
    fun h => absurd (h 0 1 trivial) (by decide),
    fun _ _ => trivial, fun _ _ => trivial,
    fun h => absurd (h.2 ⟨⟨⟨[], .closed⟩, .head trivial (.refl _)⟩,
      by decide⟩) (by decide)⟩

/-- Every number has the one key 0. -/
def key0 : Nat → Option Nat := fun _ => some 0

/-- Related: equal, or neighbours among 0, 1, 2. Symmetric, not
transitive (0 to 1 to 2, not 0 to 2). -/
abbrev chain (a b : Nat) : Prop :=
  a = b ∨ (a = 0 ∧ b = 1) ∨ (a = 1 ∧ b = 0) ∨ (a = 1 ∧ b = 2) ∨
    (a = 2 ∧ b = 1)

/-- §5, R2 (iii): transitivity is needed. ⟨0⟩ into ⟨2⟩ satisfies R2's
right side through ⟨1⟩, while E2Row refuses it. -/
theorem R2_ex_iii :
    (∀ a b, chain a b → chain b a) ∧ chain 0 1 ∧ chain 1 2 ∧
    ¬ chain 0 2 ∧
    ¬ (E2Row key0 chain anyRel true ⟨[0], .closed⟩ ⟨[2], .closed⟩ ↔
      (∃ ε : Row Nat,
        Eqv key0 chain ⟨[0] ++ ε.labels, ε.tail⟩ ⟨[2], .closed⟩) ∧
      EdgesHold key0 anyRel (⟨[0], .closed⟩ : Row Nat) ⟨[2], .closed⟩) :=
  ⟨fun _ _ h => by
      rcases h with rfl | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;>
        first | exact .inl rfl | decide,
    by decide, by decide, by decide,
    fun h => absurd (h.2 ⟨⟨⟨[], .closed⟩,
      .trans (y := ⟨[1], .closed⟩) (.head (by decide) (.refl _))
        (.head (by decide) (.refl _))⟩, by decide⟩) (by decide)⟩

/-! R4 (b), R1-per, R1-conj, R1-gen and the edge mutants. -/

/-- ⟨Log | ϱ0⟩. -/
def logRigid : ERow := ⟨[lab0 logE .n], .rigid 0⟩

/-- The empty edge relation: not reflexive, so not a preorder. -/
abbrev noEdge : Lab → Lab → Prop := fun _ _ => False

/-- §5, R4 (b): Edge reflexivity is needed. With Edge := ⊥, every other
hypothesis holds and `SubB s s` holds by refl, but `EdgesHold s s`
fails, so (b)'s equivalence fails. -/
theorem R4b_needs_edge_refl :
    KeyPER keyW R_key ∧ ReflOn R_key logRigid ∧
    WellKeyed keyW logRigid ∧ ¬ (∀ a, noEdge a a) ∧
    ¬ (SubB keyW R_key noEdge logRigid logRigid ↔
      Eqv keyW R_key logRigid logRigid ∧
        EdgesHold keyW noEdge logRigid logRigid) :=
  ⟨RowsB.keyPER_key, fun _ _ => rfl, by decide,
    fun h => h (lab0 logE .n),
    fun h => absurd (h.1 (.refl _)).2 (by decide)⟩

/-- ⟨a⋆⟩, whose one label has an argument with a keyless label. -/
def starRow : ERow := row [aStar]

/-- §5, R1-per (a): ReflOn is needed. ⟨a⋆⟩ is well keyed, R_full is not
reflexive on a⋆, and ⟨a⋆⟩ is not RowEqual to itself. -/
theorem R1_per_a_needs_refl :
    WellKeyed keyW starRow ∧ ¬ ReflOn R_full starRow ∧
    ¬ RowEqual keyW R_full starRow starRow :=
  ⟨by decide, fun h => absurd (h aStar (by simp [starRow, row])) (by decide),
    by decide⟩

/-- §5, R1-per (b): local symmetry is needed. With R := edgeW (`holds
b.mark a.mark`), ⟨Log^M⟩ is RowEqual to ⟨Log^N⟩ but not back. -/
theorem R1_per_b_needs_symm :
    edgeW (lab0 logE .m) (lab0 logE .n) ∧
    ¬ edgeW (lab0 logE .n) (lab0 logE .m) ∧
    RowEqual keyW edgeW (row [lab0 logE .m]) (row [lab0 logE .n]) ∧
    ¬ RowEqual keyW edgeW (row [lab0 logE .n]) (row [lab0 logE .m]) := by
  decide

/-- `Log` with one argument and a mark. -/
def logArg (p : Ty) (mk : Term) : Lab := ⟨logE, [p], mk⟩

/-- ⟨Log(Int)^N, Log(Text)^M⟩. -/
def conjX : ERow := row [logArg (.base .int) .n, logArg (.base .text) .m]

/-- ⟨Log(Text)^N, Log(Int)^M⟩. -/
def conjY : ERow := row [logArg (.base .text) .n, logArg (.base .int) .m]

/-- §5, R1-conj, the matching-based mutant: the arguments match under
the swapped matching and the marks under the straight one, but neither
matching passes both, so a "some matching per relation" rule would
accept the conjunction that rank pairing (and R1-conj) refuses. -/
theorem R1_conj_matching :
    Pairwise2 R_noMarks conjX.labels conjY.labels.reverse ∧
    Pairwise2 R_bareEq conjX.labels conjY.labels ∧
    ¬ Pairwise2 R_full conjX.labels conjY.labels ∧
    ¬ Pairwise2 R_full conjX.labels conjY.labels.reverse ∧
    ¬ RowEqW .full conjX conjY := by decide

/-- ⟨Log(Int), Log(Text)⟩. -/
def twoLogs : ERow := row [lab1 logE (.base .int), lab1 logE (.base .text)]

/-- Its swap, ⟨Log(Text), Log(Int)⟩. -/
def twoLogsSwap : ERow :=
  row [lab1 logE (.base .text), lab1 logE (.base .int)]

/-- §5, the multiset-pairing mutant (R1-gen example 1): the swap matches
⟨Log(Int), Log(Text)⟩ label for label as a multiset (pairing through
the swap), but scoped labels of one key never commute, so RowEqW
refuses. -/
theorem R1_gen_multiset :
    Pairwise2 R_full twoLogs.labels twoLogsSwap.labels.reverse ∧
    RowEqW .full twoLogs twoLogs ∧
    ¬ RowEqW .full twoLogs twoLogsSwap := by decide

/-- A symmetric edge: the marks equal in both directions. -/
abbrev symEdge (a b : Lab) : Prop := edgeW a b ∧ edgeW b a

/-- §5, the symmetric-edge mutant: the code accepts ⟨Log^M⟩ into
⟨Log^N⟩ (the edge N ⊑ M), and a symmetric edge refuses it. -/
theorem symmetric_edge_mutant :
    E2Row keyW R_noMarks edgeW true (row [lab0 logE .m])
      (row [lab0 logE .n]) ∧
    ¬ E2Row keyW R_noMarks symEdge true (row [lab0 logE .m])
      (row [lab0 logE .n]) := by decide

/-- ⟨Log^N, Ask^M⟩. -/
def posS : ERow := row [lab0 logE .n, lab0 askE .m]

/-- ⟨Ask^M, Log^N⟩. -/
def posR : ERow := row [lab0 askE .m, lab0 logE .n]

/-- §5, R5 (i), positional pairing: pairing by key and rank, every edge
holds; pairing by position would pair `Log` with `Ask` and fail. -/
theorem R5_positional :
    EdgesHold keyW edgeW posS posR ∧
    ¬ ∀ p ∈ posS.labels.zip posR.labels, edgeW p.1 p.2 := by decide

/-- §5, the closed-R inclusion witness (test/r0-a2-consume.test.mjs,
"closed-R inclusion accepted, near miss refused"): at InstallR, R = ⟨⟩
into the ambient ⟨Log | ϱ⟩ is accepted; the near miss R = ⟨ϱ⟩ is
refused, since Definition 4.2 needs `Log`'s count to match. -/
theorem closedR_inclusion :
    ConsumeOK (siteReading .installR) (row []) logRigid ∧
    ¬ ConsumeOK (siteReading .installR) ⟨[], .rigid 0⟩ logRigid := by
  decide

end Effects.Controls
