# Record composition: proofs (Lean 4)

Machine-checked proofs for
docs/plans/2026-10-20-record-composition-dossier.md: the elementary
claims (first milestone, dossier §9) and the call-site foundation's
syntax, substitution, binding equations and finite reduction (R1, R2,
R2′, enumeration, fresh allocation; second milestone, §10), and the
closed-problem decider with call-site decidability (R3; third
milestone, §12), and the soundness of the candidate signature checker
P9s over all partial maps and over finite values (`s1`, `s1_fin`;
§14.8), and a verified, computable checker for finite certificates
(`checkAll_validFin`; §15.8) that loses no semantic certificate
(`accepts_iff_checkAll`), with the boundary that P9s's rule refuses a
valid signature (`semantic_rule_boundary`; §16.5). CheckData.lean is
generated and exempt from the line limits.
Research only; separate from the compiler and not part of `npm run
verify`.

## Build and check

Lean 4.35.0 (`lean-toolchain`), no Mathlib or other dependency. elan
was installed with Homebrew (`brew install elan-init`, 2026-10-20); the
toolchain lives in `~/.elan` (2.8 GB).

    cd research/composition-proofs
    lake build                                   # checks every proof
    lake env lean Composition/Axioms.lean        # axioms, as axioms.out

Effects statements round 3 (records,
docs/plans/2026-12-12-effects-statements-records.md) adds records to the
effects model (Effects/Model), restates H5c, H5c-rec, H5-types and B1a,
gives B3a and B3b settleTy's record-tail argument,
and adds the fast checker's definitions (Effects/Model/Index.lean) and
statements (Effects/Statements/Index.lean, Records.lean). Every proof
under Effects/Proofs was carried over to the records model. The owner's
statements other than the restated ones keep their text; some helper
lemmas gained the new record-tail argument of mapTy or foldTy, each
where it repeats the model's own choice at that site (see each file's
header). H5 at every depth is in Effects/Proofs/Built. The
round's controls (Effects/Statements/Controls/Records.lean,
RecordsInhabited.lean and RecordsReview.lean) are imported by
Effects.lean, so `lake build` checks them; they are `decide` and `rfl`
checks and short refutations on concrete values. They have their own
gate (below). `eraseRec_agrees` is proved (Built/Settle.lean). The fast
checker's statements (IDX0-IDX3, CC, CH) are proved in Effects/Proofs/
Index (Trie, Read, Complete, BEq, Check): reading through Braun-indexed
tries (waxwing-papers/ns20.txt, Nipkow and Sewell) after the kernel
checks an emitted completed index gives exactly the model's reading of
the completed package, chunk by chunk; the control is
Effects/Proofs/Controls/Index.lean.

A clean `lake build` reports no errors and no warnings. No file uses
`sorry`, `admit`, `native_decide` or a declared `axiom` (`grep -rn`).

Scope A's module, Composition/App (docs/plans/2026-11-13-scope-a-free-
constructor-design.md), has its own report and gate. app-axioms.out is
generated from Composition/App/Axioms.lean, and app-theorems.txt lists
every public theorem there. The gate is the proof-dossier skill's
check-axioms.sh, run from this directory:

    bash ~/.claude/skills/proof-dossier/check-axioms.sh Composition/App \
      Composition/App/Axioms.lean app-axioms.out app-theorems.txt

It rebuilds from clean, refuses placeholders, reads the theorems back
from Lean and diffs the report. Run it after any change to Composition/
App or the toolchain, and before Scope A's completed-dossier review.

P-G0, the soundness of the check behind every Solved verdict, is stated in
Composition/App/G0Statements.lean and proved in Composition/App/Proofs/
G0Eval, G0Fin and G0 (`pg1` to `pg6`). G0Examples.lean refutes the false
neighbors. The proofs are of a model; what they leave out is in
docs/plans/2026-12-29-pg0-statements.md, sections 6 and 7.

Composition/App/Differential compares that model with the compiled check on
a fixed list of cases (docs/plans/2026-12-29-pg0-comparison.md). The Data*
and Units* files there are generated. After a change to the check, run
these from the repository root, then the App gate:

    node scripts/build.mjs
    node research/pg0/export-lean.mjs

The effects dossier (docs/plans/2026-11-30-effects-proof-dossier.md) is
the second library, Effects. Effects/Statements and Effects/Model are the
owner's statements interface, with no proofs; the proofs live under
Effects/Proofs, one directory per proof agent. effects-axioms.out is
generated from Effects/Proofs/Axioms.lean, and effects-theorems.txt lists
every public theorem under Effects/Proofs. The gate:

    bash ~/.claude/skills/proof-dossier/check-axioms.sh Effects/Proofs \
      Effects/Proofs/Axioms.lean effects-axioms.out effects-theorems.txt

The records round's controls (Effects/Statements/Controls) have a gate
of their own, so a placeholder there cannot pass unnoticed:
effects-controls-axioms.out is generated from
Effects/Statements/Controls/Axioms.lean, and effects-controls-theorems.txt
lists every public theorem there. Run it after the effects gate:

    bash ~/.claude/skills/proof-dossier/check-axioms.sh \
      Effects/Statements/Controls Effects/Statements/Controls/Axioms.lean \
      effects-controls-axioms.out effects-controls-theorems.txt

Effects/Proofs/Differential is the dossier's §8 differential. It checks
the compiled PureScript's verdicts, which Effects/Differential holds,
against the Lean transcriptions by kernel `decide`, one generated
theorem per unit (Units/). The grammar and its amendments are in
research/effects-differential/units.mjs; amendment N9's inputs are in
grammar-recorded.mjs beside it. After a change under
src/Features/Check/Strategy/Effects, run these from the repository root,
then this gate:

    node scripts/build.mjs
    node research/effects-differential/export-lean.mjs

Run this gate, and research/effects-differential/manifest.mjs when it must
be regenerated, on a hosted runner (docs/engineering.md, "One command on a
hosted runner"): an edit to Checks.lean or Mismatches.lean rebuilds every
unit's proof.

If the change moves a verdict, test/effects-differential.test.mjs fails
in `npm run verify` until the data is regenerated; a change that moves
no verdict leaves the data and the test as they were. The test cannot
tell whether the Lean proofs were rerun after a regeneration, so rerun
this gate every time. If the new data disagrees with a Lean
transcription, the `#eval` script
research/effects-differential/mismatches.lean lists the rows; record
them in Mismatches.lean.
Cost: rebuilding these modules alone took 133 s wall, 300 s user and
60 s system CPU, peak 2.8 GB in one process (2026-12-11, after P1 grew
to 56 rows). The machine was busy (load averages 12 to 18 during the
run), which inflates the wall time. An earlier run on a quieter
machine, before that widening, took 70 s wall and about 190 s CPU.

Effects/Proofs/Links.lean ties two of the model's functions to the compiled
code on fixed tables: `eraseM` to `recordedWith`, and `settleRT` to `settled`
(docs/plans/2026-12-26-h5e-h5f-links.md, L6). Effects/Links/Data.lean holds
the tables. After a change to either function, or to Generate.Marked, run this
from the repository root and then the effects gate:

    node scripts/build.mjs
    node research/effects-links/export-lean.mjs

test/effects-links.test.mjs fails until the data is regenerated, but it cannot
tell whether the gate was rerun.

The W3 corpus gate checks the statement W3 (Effects/Statements/Written.lean)
on real data. For every corpus declaration whose effect read-back returns a
package, it shows by kernel `decide` that the recorded obligations are
Written, provided they all read through the completed package. W3 remains
awaiting proof: the gate says nothing about programs outside the corpus.
From the repository root, after `node scripts/build.mjs`:

    node research/effects-w3/check.mjs
    node research/effects-w3/mutants.mjs

The first command exports the compiler's data as Lean under Effects/W3,
which git ignores (the author keeps the data out of the repository). It
then:

- reads the Lean text back, accepts only the forms the exporter writes, and
  compares it with what the compiler recorded
  (research/effects-w3/independent.mjs, whose header lists what the two
  still share). Labels and variables must be numbered in the order the
  compiler sorts them, since the order can change a verdict;
- compares the counts, a digest of the data and a digest of every corpus
  declaration's outcome with research/effects-w3/pinned.json;
- builds one theorem, W3 on the whole corpus, and confirms from the built
  proof which element theorems and axioms it rests on and how many elements
  have an obligation that does not read (none today).

The second plants fifteen faults and shows that the check meant for each one
catches it. The two take a lock, so they cannot run at the same time. Run
the whole corpus on the hosted runners (`lean.yml`, job W3 corpus): one
module needs 3.4 GB. On a smaller machine check chosen elements with
`check.mjs --only origin#name`. After an intended change to the compiler's
packages or to the exporter, `node research/effects-w3/pin.mjs` rewrites the
pins, which is a reviewed change.

## Files and theorems

| File | Dossier | Theorems |
|---|---|---|
| Composition/Rows.lean | D1-D4, D7, D8; C1, C2 | `c1`, `c2_label`, `c2`, `d7_biased` |
| Composition/Forced.lean | D5; C7a, C7b; first C7 | `c7a`, `c7b`, `first_c7_false` |
| Composition/Signatures.lean | D6, §2.2, §2.4; C10, C11 | `sigFails_iff`, `c10`, `instance_alone_insufficient`, `c11`, `fails_while_satisfiable` |
| Composition/Programs.lean | §5 | `p3_overlap`, `p4_*`, `p5_*`, `p11`, `p11_negative`, `p6_holds`, `p6_negative_*` |
| Composition/Compose.lean | D3 as a partial operation | `compose_assoc`, `composeAll_append`, `composeAll_perm`, `composeAll_none_iff`, `disjoint_composeAll` |
| Composition/Syntax.lean | constraint syntax, ground types, interpretation | definitions only |
| Composition/Subst.lean | substitution, `eqs σ` | definitions only |
| Composition/Evaluate.lean | records as compositions of parts | `evalT_record`, `fieldRows_none_iff`, `fieldRows_disjoint` |
| Composition/Correspond.lean | substitution preserves values | `rowOf_eval`, `expandTails_eval`, `subst_evalT` |
| Composition/Binding.lean | §2.1 (i) | `subst_atom`, `subst_sat`, `binding_correspondence`, `bindings_needed` |
| Composition/Reduction.lean | R1, R2, R2′, R2Enum, R3 | statements (`Prop` definitions), `dedup`, `pairsOf`, `subsets`, `freshAlloc` |
| Composition/Restrict.lean | R1's directional lemma | `evalT_restrict`, `composeAll_rrow` |
| Composition/R1.lean | R1 | `r1`, `holds_restrict`, `assignWithin_restrict` |
| Composition/Closed.lean | congruence | `sat_congr`, `evalT_congr` |
| Composition/Pattern.lean | pattern rows | `evalF_patternFields`, `mem_dedup`, `nodup_dedup` |
| Composition/Closedness.lean | R2′ | `r2Closed` |
| Composition/R2.lean | R2 | `r2_forward`, `r2_backward`, `r2` |
| Composition/Enum.lean | enumeration, allocation | `r2Enum`, `freshAlloc_fresh` |
| Composition/Unify/Occurs.lean | occurs check against `G` | `acc_part`, `not_part_self`, `occurs_part` |
| Composition/Unify/Wf.lean | well-formed closed expressions | `wf_defined`, `evalF_dom`, `evalF_nodup` |
| Composition/Unify/Record.lean | one field at a time | `removeField_eval`, `removeField_labels` |
| Composition/Unify/Steps.lean | step semantics | `defined_wf`, `holds_eq_iff`, `record_step` |
| Composition/Unify/Measure.lean | termination measure | `nvars_lt`, `nvars_le`, `nodup_length_le` |
| Composition/Unify/Elim.lean | `[x ↦ t]` | `substT_elim_vars`, `substT_elim_wf` |
| Composition/Unify/Algo.lean | the unifier (U3: termination) | `unify`, `tyVarsOf_elim_gen`, `dec_elim` |
| Composition/Unify/Facts.lean | per-step facts | `elim_sound`, `elim_complete`, `occurs_unsat`, `clash_unsat` |
| Composition/Unify/Sound.lean | U1 | `unify_sound` |
| Composition/Unify/Complete.lean | U2 | `unify_complete` |
| Composition/Unify/Decider.lean | R3, call sites | `decideClosed`, `r3`, `decideCall`, `decideCall_correct` |
| Composition/Unify/Examples.lean | executable examples | `#guard` on programs 3, 4, 5, 11, controls, counterexamples |
| Composition/Sig/Validity.lean | C9 statements: `SigProblem`, `ValidAll` | `lacks_sat_not_valid`, `unnamed_labels_matter`, `declared_disjoint_valid`, `rigid_type_not_valid` |
| Composition/Sig/Examples.lean | C9 examples | `p6Sig_valid`, `depSig_valid`, `depSig_needs_dependence` |
| Composition/Sig/Adversarial.lean | §13.7, the review's counterexamples | `splitSig_valid`, `wholeRest_fails`, `recSig_not_valid`, `recSig_hard_instance_solvable` |
| Composition/Sig/Finite.lean | §14.8: finite semantics | `FinG`, `FinAssign`, `ValidFin` (definitions) |
| Composition/Sig/Generic.lean | §14.2, §14.8: P9s's generic model | `Accepts`, `Certifies`, `HoldsG` (D1, D2), `WFG` (definitions) |
| Composition/Sig/Interp.lean | §14.3, L2 | `interp`, `hRow`, `restWit_unique`, `hRow_disjoint`, `hRow_union`, `composeAll_hRow` |
| Composition/Sig/Commute.lean | L3 | `hRow_genRow`, `combine_hAssign`, `interp_evalT`, `interp_fieldRows` |
| Composition/Sig/FinitePres.lean | finiteness preserved | `interp_fin` |
| Composition/Sig/Soundness.lean | L1, L4, S1, S1-fin | `consistent_presenceOf`, `holds_interp`, `s1`, `s1_fin` |
| Composition/Sig/Syntactic.lean | §15: syntactic certificates, K1 | `SG`, `den`, `denCert`, `fin_denCert` |
| Composition/Sig/Check.lean | §15: executable evaluator, K3 | `evalS`, `evalT_den`, `compose_den`, `denRow_genRowS` |
| Composition/Sig/WellFormed.lean | §15: K2, well-formedness | `wfS_iff`, `declaredS_iff`, `restsOkS_iff` |
| Composition/Sig/Decide.lean | §15: K2, equality; K4 | `eqS_iff`, `checkAtom_sound`, `checkCert_sound` |
| Composition/Sig/Patterns.lean | §15: K2, consistency; K5, K6 | `consistentS_iff`, `pattern_cover`, `checkAll_accepts`, `checkAll_validAll`, `checkAll_validFin` |
| Composition/Sig/CheckData.lean | §15.8, generated by sig-oracle/export-lean.mjs | data: 58 problems and certificate tables (§15.8, §17) |
| Composition/Sig/CheckExamples.lean | §15.8 | `#guard` on the exported certificates and the representation boundaries |
| Composition/Sig/Congr.lean | §16: K7a, lifting | `holdsG_congr`, `atomVars_liftAtom` |
| Composition/Sig/Represent.lean | §16: K7b | `represent`, `represent_record` |
| Composition/Sig/Complete.lean | §16: K7c, K7 | `checkAtom_complete`, `checkCert_of_certifies`, `accepts_checkAll`, `accepts_iff_checkAll` |
| Composition/Sig/SplitNotAccepted.lean | §16: K8 | `splitSig_not_accepts`, `splitSig_validFin`, `semantic_rule_boundary` |
| Composition/Sig/SourceBoundary.lean | §17: source-level boundary | `greeting_validFin` and eight more (kernel `decide`), `exported_all_pass`, `routeSig_validFin`, `routeSig_not_accepts` |
| Composition/Axioms.lean | | `#print axioms` for each theorem above |
| Effects/Differential/Data*.lean | effects §8 stage 1, generated by research/effects-differential/export-lean.mjs | data: input tables and the compiled PureScript's verdicts (DataTables, DataRows, DataMarks, DataUnary, DataRowEqual, DataTypes, DataConsume, DataFramed, DataWellKeyed) |
| Effects/Proofs/Differential/Agree.lean | effects §8 | `AgreeExact`, `BitsExact`, `agree_exact`, `bits_exact` |
| Effects/Proofs/Differential/Checks.lean | effects §8 | per-function comparisons (`wellKeyedSame` added by amendment N8a); `groupedL` (new, composes Rows.lean; keys and positions) |
| Effects/Proofs/Differential/Mismatches.lean | effects §8 | the mismatch table of each function (all empty) |
| Effects/Proofs/Differential/Units.lean, Units/*.lean | effects §8, generated by research/effects-differential/export-lean.mjs (theorems.mjs) | one `*_agrees` theorem per generated unit (67) |
| Effects/Proofs/Differential/Marks.lean | effects §8: `holds`, `sameTerm` | `marks_both` |
| Effects/Proofs/Differential/Unary.lean | effects §8: `grouped`, Defer, Entry, HandlerLit | `unary_both` |
| Effects/Proofs/Differential/RowEqual.lean | effects §8: `rowEqual` per reading | `wrap_*_rowEqB`, `rowequal_both` |
| Effects/Proofs/Differential/Types.lean | effects §8: `samePTy` | `types_both` |
| Effects/Proofs/Differential/Consume.lean | effects §8: `consumed` | `consume_both` |
| Effects/Proofs/Differential/Framed.lean | effects §8: `framed` | `framed_both` |
| Effects/Proofs/Differential/WellKeyed.lean | effects §8: I3 (j) `keylessFail` against `wkTy` (amendment N8a) | `wellKeyed_both` |
| Effects/Proofs/Built/Sort.lean | effects round 2 §3.2: `isort` | `isort_perm`, `isort_sorted`, `isort_map`, `eq_of_perm_sorted`, `tvar_eq_of_perm`, `fields_eq_of_perm` |
| Effects/Proofs/Built/Lists.lean | effects round 2 §3.2: list facts | `mapM_eq_some`, `mapM_of_isSome`, `flatMap_perm_left`, `filterMap_of_isSome` |
| Effects/Proofs/Built/Settle.lean | effects round 2 §3.2: H5a, H5d | `erase_mapTy`, `erase_settleTy`, `erase_settleRec`, `filter_isort`, `H5a_holds`, `H5d_holds` |
| Effects/Proofs/Built/Witness.lean | effects round 2 §3.2: H5b | `readB_bindingOf`, `complete_eraseSub_isSome`, `witness_readB`, `H5b_holds` |
| Effects/Proofs/Built/Under.lean | effects round 2 §3.2, records N1: H5c, H5c-rec | `subst_eraseM`, `nodeOK_of`, `H5c_holds`, `H5c_rec_holds` |
| Effects/Proofs/Built/Record.lean | effects round 2 §3.2, records N1: H5c's record case at one node | `canonical_eraseTy`, `rowOf_tail`, `NodeOK`, `rec_case` |
| Effects/Proofs/Built/Types.lean | effects round 2 §3.2: H5-types | `subst_eraseM_congr`, `lookup_sortOf`, `H5_types_holds` |
| Effects/Proofs/Controls/Built.lean | effects round 2 §3.2: non-vacuity | `H5b_inhabited`, `H5c_inhabited`, `H5c_rec_inhabited`, `H5c_rec_inhabited_splice`, `H5_types_inhabited`, `H5c_inhabited_inner`, `H5_types_inhabited_inner` |
| Effects/Links/Data.lean | H5e and H5f, generated by research/effects-links/export-lean.mjs | data: input tables and the compiled code's answers |
| Effects/Proofs/Links.lean | H5e and H5f, L6 (docs/plans/2026-12-26-h5e-h5f-links.md) | `eraseM_agrees`, `settleRT_agrees` |
| Effects/Proofs/W3/Package.lean, Element.lean, Gate.lean | statements round 2, §2.3 (the W3 gate) | `indexes_sound`, `w3_readBack`, `w3_of_chunks`, `w3_append`, `w3_cons`, `w3_nil` and their lemmas |

## Assumption dependencies (axioms.out)

Only Lean's standard axioms appear: `propext`, `Quot.sound` (from which
function extensionality follows) and `Classical.choice`. In the first
milestone `Classical.choice` appears only in `sigFails_iff` (the
direction "not holds implies fails" is classical). In the second it
appears in every theorem about `compose`: disjointness of arbitrary
maps is not decidable, so partial composition is defined classically.
These definitions are semantics, not an algorithm. The decision
procedure is separate and computable (`unify`, `decideClosed`,
`decideCall`, third milestone); its correctness theorems use the
classical semantics, so they too list `Classical.choice`. `c7a`, `c10`,
`c11`, `instance_alone_insufficient`, `p6_holds` and `not_part_self`
depend on no axioms.
P9s's soundness theorems (`s1`, `s1_fin` and their lemmas) use all
three: the interpretation picks, classically, the rigid row whose rest
supplies an unwritten label (`restAt`), and composition is classical
as above.

## Definitional choices to review

- A row is any function from labels to `Option Ty`; finiteness is not
  assumed, so the theorems hold for every partial map, finite ones
  included. Record types are exact: rows are equal iff they agree at
  every label.
- `union` takes a label's field from the left row where it has one;
  `DUnion r s u` is `Disjoint r s ∧ u = union r s` (D3).
- First milestone: a call-site problem is a predicate on assignments; a
  signature problem is a pair `D`, `B` over rigid and flexible
  assignments.
- Second milestone: a call-site problem is a finite list of atoms
  (`eq`, `lacks`, `disjoint`, `ff`) over numbered type and row
  variables, all flexible. A record type is written fields plus row
  tails and denotes their disjoint composition; an equation needs both
  sides defined. Ground types are base types, functions and records
  whose rows are maps (finite witnesses are R1's business, stated with
  `AssignWithin`). A substitution is a finite list of bindings applied
  once, in parallel; a row variable may be bound to fields plus tails.
  User-defined type constructors are not modelled (base types stand in).
- The programs are formalized at their deciding constraint, written by
  hand from the dossier's §5. The step from Waxwing source to that
  constraint is not formalized; program 6's body constraint (`join`'s
  parts equal the parameters, its clause, its result) is likewise
  written by hand.

## Evidence that the theorems are not vacuous

- Every program's problem is shown satisfiable where the dossier says
  Solved (`p4_solved`, `p5_solved`, `p11`, `p6_holds`), and the C7b and
  C11 premises are met by programs 4, 5 and 6.
- Mutant (scratch copy, not kept): with program 4's `s lacks { admin }`
  replaced by `True`, `p4_admin_forced` and `p4_split_forced` no longer
  check (unsolved goals): the placement proofs use the `lacks` fact.
- Mutant: with `Disjoint` removed from `DUnion`, `c2` no longer checks
  (with `c2` stubbed in the mutant, program proofs fail too, but those
  failures are partly structural: the proofs supply disjointness
  explicitly, so they are weaker evidence than the first mutant).
- Second milestone: `bindings_needed` instantiates
  `binding_correspondence`'s premise with a concrete problem and
  substitution. Mutant (scratch copy, not kept): with `substAtom`'s
  `lacks` case ignoring a bound row's written fields, `subst_lacks` no
  longer checks; the mutated statement is false (a row bound to `{ l:
  Int }` would "lack" `l`).
- R1/R2: `freshAlloc_fresh` discharges R2's premise for every problem.
  Mutant (scratch copy, not kept): with one fresh type variable per
  label shared by every row variable, `r2_forward` no longer checks.
- Third milestone: the `#guard` examples are checked by Lean's
  evaluator at build time (a planted false `#guard` fails the build);
  they rest on the compiler and interpreter, not on the kernel, and
  `decideCall_correct` is what gives them meaning. Mutant (scratch copy,
  not kept): with a base-type mismatch answering true, `unify_sound`
  no longer checks. Mutants that add or remove a recursive call fail
  earlier, in the positional termination proofs, which is structural
  and weaker evidence.
