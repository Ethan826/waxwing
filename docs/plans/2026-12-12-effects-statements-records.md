# Effects proof dossier: statements round 3, records (stage 1, approved)

Approved by the owner on 2026-12-12 (stage 1: statement text). Drafted by an
Opus agent, read-only, against main at cdfa4131; reviewed by a separate Opus
agent (the review record is the appendix); revised by the coordinator with
the review's fixes 1-10, as the owner approved. Each revision is marked
"Revised (review n)". No Lean yet: stage 2 is the Lean interface, which the
owner approves separately.

Why this round exists: the W3 corpus gate (statements round 2,
docs/plans/2026-12-11-effects-statements-round2.md) could not be built. Of the
2,821 corpus packages, 1,203 contain records, which the model omitted (X6, X9,
X22), and kernel `decide` on the model's lookups is quadratic, so the largest
packages could not be checked.

Owner rulings in force for this round: ruling B (records into the model before
W3; no exclusion pin; W3 covers every read-back package); no size exclusion
from W3; no native_decide or #eval substitute; soundness first, and (2026-12-12)
H5 at depth is proved and landed before the other re-proofs.

Process notes from the drafter: one tool call denied by the auto mode
classifier ("Permission for this action was denied by the Claude Code auto
mode classifier. Reason: [Destructive or Unwanted Actions]"): an export
script with a relative output path, cwd = w3gate, so it would have written
into the worktree; the drafter's bug; the coordinator approved the corrected
command (absolute scratch paths only); nothing retried otherwise. Cap
overrun: a synthetic List-lookup control (N=1,000) peaked at 4.71 GB over
the 2 GB cap; N=2,000 stopped after ~3 min; later runs under a 2 GB RSS
watchdog; no 1,300+ element or scalePrograms Lean run. Scratch deleted;
w3gate status checked after each export.

Evidence words: "checked" = read at file:line or run; "measured" = run, user
CPU and peak RSS; "inference" = reasoned only. Lean paths under
research/composition-proofs/Effects/. "PS" =
src/Features/Check/Strategy/Effects/.

Path correction: `under` with splice and sort is PS/Package.purs:151-177
(MRecord arm 156-169, `tailUnder` 174-177). ReadBack/Package.purs:83-93 only
assembles the package.

## Part 0. Prior art

Composition's record model (research/composition-proofs/Composition, dossier
2026-10-20) cannot be imported; usable as a semantic reference. Checked:
- Records are disjoint compositions of finite maps: `G.record : Label → Option
  G`;
  `evalF` undefined on a repeated label (Composition/Syntax.lean:21-63);
  evaluation `noncomputable`.
- The code concatenates and stable-sorts lists, keeping repeated labels
  (PS/Package.purs:166-169); Equal compares sorted label lists, duplicates
  included (PS/Equal.purs:68-75).
- A row given as a function cannot be compared by kernel `decide`.
- Composition's types have no effect rows, marks or handler types.

Carries over: (i) optional bridge "under LabelsDisjointAt,
splice-then-stable-sort
denotes Composition's disjoint composition" (not needed for W3); (ii) the
pattern `checkAll_validFin` / `accepts_iff_checkAll`
(Composition/Sig/Patterns.lean:131,
Sig/Complete.lean:150), reused in Part 2 (b).

Other sources: Leijen's scoped labels (waxwing-papers/l05.txt, as round 2).
Not yet in waxwing-papers, to be added before stage 3 relies on them:
For Part 2: Braun-indexed binary trie, C. Okasaki, "Three Algorithms on Braun
Trees", JFP 7(6), 1997, with Knuth TAOCP vol. 3 §6.3 (digital search).
Computational reflection: S. Boutin, "Using reflection to build efficient and
certified decision procedures", TACS 1997. None of the three is in
~/Desktop/waxwing-papers; not fetched.

## Part 1. Records in the model

### 1.1 Model additions

- `Head.record (ls : List Nat)`: transcribes Domain/Row.purs:67 `HeadRecord
  (Array String)`. `typeHead` gains a record arm (PS/Package.purs:241-242): a
  closed record has the head of its labels, sorted with duplicates kept; a
  record with any tail has no head.
- `TyG.record (fs : List (Nat × TyG T)) (tails : List TVar)`: transcribes
  `PRecord PRecordRow` (Domain/Verdict/EffectPackage/Types.purs:36, 41). Tails
  are `TVar`s (declared row rigid or hole), not `T`: record tails are
  type-level row variables, never effect tails. Lean accepts nesting through
  `List (Nat × _)` with `termination_by structural` (as RT in Model/Built.lean
  `settleRT`/`settleFields`).
- `RecRow` stays as the rows map's image, with `RecRow.ty r := .record r.fields
  r.tails`. `eraseRec r` redefined as `eraseTy r.ty`, as the code does
  (PS/Package.purs:63, `eraseTy <<< PRecord`); a small lemma shows it equals
  today's definition.
- `MTy.record (fs : List (Nat × MTy)) (tails : List MVarT)`: transcribes
  Domain/Recorded/Effect.purs:85 `MRecord`, fields and tails in source order as
  generation writes them (Generate/Marked.purs:101-102).
- `RT` unchanged (already has `record`). `Obl` and `MObl` unchanged (records
  arrive inside their types).

Left out, new X rows:
- X25. Labels are `Nat`, not String; every sort in the model is by Nat.
  Verdicts do not depend on the total order used (inference: both sides sort by
  the same order; the label multiset decides label equality; stable sort keeps
  relative order within equal labels under any order). The exporter numbers
  labels in the code's String order anyway, so sorted lists literally equal the
  code's. Today names.mjs numbers by first use.
  Correction (2026-12-26, after the W3 gate's Codex review): the inference is
  wrong. Records are compared position by position after sorting, so when two
  records have different labels, the order decides which fields meet, and a
  verdict can change. For `{a: effectful arrow}` against `{a: effect-free
  arrow, b: Int}`, String order gives not Written and the reverse order gives
  Written. No proof relies on the inference. The exporter must number labels
  in String order, and research/effects-w3/order.mjs now checks that it does,
  and that record tails (X26) keep the compiler's order too.
- X26. Record-tail order is `tvarLe` on numbers; the exporter numbers flexible
  variables in `Ord Var` order, for the same reason. Revised (review 7):
  package record tails are rigids or holes, never flexible variables, and
  names.mjs numbers rigids by first use; the exporter also numbers rigids in
  VarId order, so that N8's literal comparison holds. Holes keep their numbers.
  Verdicts do not depend on this; only N8 does.
- X27. Row-sort and type-sort rigids share `TVar.rigid`. Sort separation is
  I3 (b), taken as a hypothesis (FlexSortsApart, RecTailsUntyped), as today.

### 1.2 Definitions extended

Checked by listing every function in Model/ and Statements/ that cases on types.
- Reading. `underTy` MRecord arm (PS/Package.purs:156-169): read own fields,
  `tailUnder` each tail (174-177), concatenate own fields then image fields in
  recorded tail order, stable-sort fields by label, sort the tails. Today's
  `underRec` becomes this arm. `flexVarsM` adds field variables; a separate
  `recTailsM` collects record-tail variables at every depth.
- Erasure and settling. `eraseTy`: record → `RT.record (sortFields fields')
  (isort tvarLe tails)` (PS/Package.purs:71). `eraseM`: same over MTy, tails
  through `mvarAsT`, mirroring `recordedWith`
  (Generate/Elab/Recorded.purs:34-35).
  `substRT`, `canonicalRT` unchanged (already handle RT records at every depth,
  Model/Erased.lean). `settleTy` keeps fields, settled, drops hole tails
  (PS/Package.purs:116, 130-132).
- `mapTy`, `foldTy` (Model/Traverse.lean) each gain one record-tail argument.
  `mapTy`'s is `List TVar → List TVar`: `filter notHole` for `settleTy` and
  `fillTy` (settle as P_c does); `id` for `substTy`, `forceTy`, `asH`, and
  `mapImages` (Model/Judge.lean:68-72, used by `bindHole` and `bindAll` for W2;
  its doc already says record tails are unchanged; revised, review 8).
  `foldTy`'s is `TVar → Nat`: `varHole1` for `tyHole1` (Complete.purs:124, 130
  `recordHoles`); 0 for `typeHoleCount`; `tvHit n` for a new nested
  `rowHoleCount`; 0 at the other fold sites (`occTy`, `forcedHit`, `ownedAt`)
  and `varHole1` for `nextHole`'s `rowHole1` (revised, review 8). `foldTyR`
  (Structural.lean) likewise. A single hard-wired
  choice is wrong somewhere: filtering breaks substitution; keeping tails
  breaks settling.
- Hole counts and I3. `rowHoleCount`, `NoTypeRowHoles` (Completion.lean) count
  record-tail holes at every depth of types, rows-map fields and effect label
  arguments (MalformedTerms.purs:95-113, `recordParts` 174-181). `i3j`
  (Keyed.lean:85) also scans the rows map, as the code does
  (MalformedTerms.purs:70,
  179-181): lifts X14; B1b needs it (N4).
- Keys and keyedness. `wkTy`, `labsTy`, `mlabsTy`, `effRefsTy`, `occTy`,
  `unmarkTy`, `tyBEq`, `mtyEq` recurse into fields. `payloadOK` gains
  `MRecord _ tails → tails = []`
  (src/Features/Check/Strategy/Effects/Record.purs:182).
- Equality and Written. `tyEqB` record arm (PS/Equal.purs:68-75): sort both
  sides' fields by label; label lists equal; sorted tails equal; `tyEqB` on
  fields pairwise. `wrTy` record arm: `wrTy` pairwise on both sides' fields
  sorted by label, truncating like `zipWith`; does not read labels or tails
  (no filling changes them); under any other mismatch true, by the existing
  convention. `keyH` unchanged in text; since `fillTy` now drops hole record
  tails, `Fail({a: Int | ?r})` keys as `fail (record [a])` at ∅, as the code
  keys it on P_c: Consume reads labels through the settled P_c
  (Sites.purs:132-134 is `failConcreteCheck`, FailConcrete's settle-then-key;
  revised citation, review 9). `wrObl`, `Written` unchanged in text;
  records reach them via `wrTy`/`wrTys` in Equal and in Consume/Fail label
  arguments. Per the inventory, effect rows inside records occur only through
  arrow fields.
- Completion and forcing. `complete` unchanged in text; `nextHole` sees nested
  record tails through `tyHole1`. `forceAll`, `freshHoles`, `bindingOf`/`readB`
  unchanged.

### 1.3 Statements whose meaning changes; proved theorems reopened

Meaning changes, text unchanged: K1, K2, K3, D1-D4, R1_W, R6; H1-H3b, J1, J5
(NoTypeRowHoles wider); B1a (revised, review 3: its conclusion, "images of
P_c are keyed", extends to rows-map images, which B1b's proof needs now that
`i3j` scans the rows map), B1b, B2a-c, B3a-c, W1, W1-nec, W-ign, W-sep,
W1-R, W1-src, W2, W3.

Proved theorems reopened (new record case in a mutual induction over TyG/MTy,
plus the mapTy/foldTy argument change):
- Types/: K1-K3, D1-D4, R1_W, R6_args (~258 type-touching lines). Route: field
  lists by existing pairwise lemmas; label lists via `sortFields`. Medium.
- Defaults/: H2, H3b, H3b_sourceOnly, J1, J5 (~835 lines). J5 needs the nested
  row-hole count. Medium.
- Built/: H5a, H5b, H5d small (filter commutes with stable sort; sort commutes
  with map). H5c, H5c_rec, H5_types false as stated (N1): restated; H5c at
  depth subsumes H5c_rec; Record.lean (184) and Under.lean (106) merge into one
  mutual induction. Medium.
- Controls/ inhabitants: rerun. Small.
- Differential/ stage 1: data stays valid (a new constructor does not break the
  existing `decide`); rebuild only. Grammar has no records; N7 proposes an
  amendment.

Not yet proved (meaning only): W1, W1-nec, W-ign, W-sep, W1-src, W2, B1, B2, B3
(checked: not in Proofs' `_holds` list).

### 1.4 New and restated statements

N1. H5c at every depth (derived; replaces H5c; H5c_rec becomes its record case).
```
-- Both hypotheses range over the record nodes that eraseM keeps: fields, data
-- and handler arguments, arrow parameters and results; NOT records inside
-- effect-row label arguments, which eraseM drops and G0 never sees
-- (revised, review 2). keptRecs m lists those nodes; keptRecTailsM m their
-- tails.
def LabelsDisjointAt (P : Pkg) (m : MTy) : Prop :=
  -- at every node (fs, tails) ∈ keptRecs m:
  -- (fs.map (·.1) ++ labels of every tailUnder P image of tails).Nodup
def RecTailsUntyped (P : Pkg) (m : MTy) : Prop :=
  ∀ v ∈ keptRecTailsM m, (P.types.lookup v).isNone = true
def H5c : Prop := ∀ P m x, RecTailsUntyped P m → LabelsDisjointAt P m →
  underTy P m = some x → substRT (eraseSub P) (eraseM m) = some (eraseTy x)
-- H5c_rec: its record case, stated as a lemma (same two hypotheses).
-- H5_types, revised (review 1): record tails must be in pr.flex, and the two
-- hypotheses hold on the package actually read, settlePkg (complete pr P),
-- since H5_types has no Nodup on pr.flex.
def H5_types : Prop :=
  ∀ (pr : Problem) (P : Pkg) (m : MTy) (x : HTy), FlexSortsApart pr P →
    (∀ v ∈ flexVarsM m, v ∈ pr.flex.map (·.1)) →
    (∀ v ∈ recTailsM m, v ∈ pr.flex.map (·.1)) →
    RecTailsUntyped (settlePkg (complete pr P)) m →
    LabelsDisjointAt (settlePkg (complete pr P)) m →
    underTy (settlePkg (complete pr P)) m = some x →
    substRT (fun v => ((witnessSub pr (complete pr P) v).map
        (readB (sortOf pr v))).map settleRT) (eraseM m) =
      some (eraseTy x)
```
- Revised (review 1): the draft's H5_types, with only the two new hypotheses,
  is false. (1) Record tails are not in `flexVarsM`, so the "listed in
  `pr.flex`" hypothesis misses them: pr.flex = [], pr.forced = [], P.rows =
  [(1, ⟨[], []⟩)], m = record [] [flex 1]; `complete pr P = P`; the package
  side gives some (record [] []), but `witnessSub pr _ 1` finds
  `pr.flex.lookup 1 = none`, so the witness side gives none. (2) Stated on the
  input P, RecTailsUntyped misses completion's bindings: pr.flex = [(1, type),
  (1, row)], P empty; completion binds 1 in both maps; the package side reads
  rows ({}), the witness side reads `sortOf = type` and keeps hole 1, giving
  record [] [hole 1]. Both are the reviewer's, checked by reading; stage 2
  adds each as a kernel-checked `decide` control against the old text.
- Plain words: reading a recorded type through the package and erasing it gives
  what Candidate's substitution gives, at every depth, provided (i) no record
  repeats a label across its own fields and its tails' images, and (ii) no
  record tail is bound in the types map.
- Nearest false variant: today's H5c_rec with LabelsDisjoint checked at the top
  only; false once MTy has records. Counterexample: fields = [(1, record []
  [flex 2, flex 1])], P.rows 1 ↦ {a: Int}, 2 ↦ {a: Bool}. Top level holds only
  label 1. Package `under` gives [a: Bool, a: Int] (recorded order, then stable
  sort). Candidate, after `eraseM` sorted the tails, gives [a: Int, a: Bool]
  (Candidate.purs:54-57 splices in the order of the tails as written; citation
  revised, review 9).
- Second variant: drop RecTailsUntyped at depth: round 2's counterexample (key 0
  bound to Int and to {5: Int}) inside an arrow parameter.
- Why the hypotheses hold in the code (inference): (ii) is I3 (b) `wrongSort`
  on row-sort variables (FlexSortsApart); (i) holds for every substitution G0
  accepts, because Candidate keeps repeated labels "so definedness can still see
  a repeated label" (Candidate.purs:95-96; citation revised, review 9). Not
  checked: that G0's definedness sees every recorded type the obligations read
  (the reviewer could not check it). Stage 2 or the W3 run should check it.
- A sharper exact condition exists: "no label shared by two different tails'
  images"; a repeat between own fields and one tail is harmless since the stable
  order agrees (inference). Recommend LabelsDisjointAt anyway: the approved
  one-level form lifted to every depth.

N2. Head of a record (derived lemma feeding K1): `typeHead (.record fs []) =
some (.record (sorted labels))`; `typeHead (.record fs (t :: ts)) = none`.
Nearest false variant: heads by unsorted labels; K1 fails on {a, b} TyEq {b, a}
(TyEq sorts both sides; heads differ).

N3. keyH reads with hole record tails dropped (definition note; affects W1-nec
and B1b). Nearest false variant: `fillTy` keeps hole record tails; then
Fail({a: Int | ?r}) and Fail({a: Int}) are keyless and keyed in the model,
while the code keys both as FailKey(HeadRecord [a]) on P_c. Separating
obligation: `consume call ⟨Fail({a: Int | ?r})⟩ ⟨Fail({a: Int})⟩` passes at ∅
in the code; with the false variant the model refuses it and W1-nec breaks.

N4. B1b needs the rows-map scan (restated through `i3j`; X14 lifted).
Counterexample to B1b with today's `i3j`: rows image 3 ↦ {f: Unit →⟨Fail(rigid
0)⟩ Unit}, recorded `equal (record [] [flex 3]) (record [] [flex 3])`. `i3j`
passes (no rows-map scan); `rec3` passes (recorded labels only); the
obligation's field holds a keyless Fail label, so `wkObl` is false.

N5. wrTy's record arm (W1, W1-nec restated in meaning). Variant "record arm :=
true" makes W1 false: `equal {f: Unit→⟨|h⟩ Unit} {f: Unit→⟨Log⟩ Unit}` passes
at h ↦ ⟨Log⟩, fails at ∅, would be Written. Variant "fields paired as given,
unsorted" makes W1 false: image {b: Unit→⟨|h⟩Unit, a: Int} (unsorted from
read-back) against read and sorted {a: Int, b: Unit→⟨Log⟩Unit}; pairing (arrow,
base) is "true". The right arm sorts both sides, as tyEqB and Equal.purs:73-74.

N6. B3a at depth (derived; statement unchanged; argument not yet checked).
Reading through the settled package = reading then settling. Record case needs
"filter after stable sort = stable sort after filter" and `isort_map` (both in
Built/Sort.lean for the map half). No new hypothesis expected; the fresh record
binding ⟨[], [hole k]⟩ settles to {} on both sides.

N7. Records differential, stage 1 grammar amendment (experimentally checked),
replacing X22's records differential (made redundant by H5c at depth). Units:
Equal on records (closed, open, empty, duplicate label, nested to 3 levels,
arrow field with a hole, closed or labeled row), Fail with closed or open
record payload, Consume with a record in a label argument. Purpose: check the
`tyEqB` record arm, `typeHead`, `keyW`, `wkTy` against the compiled code.
Mutant: sort tails but not fields.

N8 (optional, recommended with Part 2 (b)): a value differential in the W3
gate: for every element, the compiled `under`/`underRow` results equal the
model's `oblsOf` values, compared with `tyBEq` (needs a record arm and a
soundness lemma). Today's gate compares only whether an obligation reads
(status.mjs); nothing checks the model's `underTy` values against the code's on
the corpus. Linear cost with (b).

Hypotheses looked for at depth and found unnecessary (inference): a type
variable bound in both maps (`underTy` and `eraseSub` both prefer types);
repeated labels inside one image (stable order kept; revised, review 1(c) of
batch 1: LabelsDisjointAt as stated excludes these anyway, so it is stronger
than needed here, as with the sharper condition); a nested record inside an
image (both sides via `eraseTy`); for W1, fills never change record labels or
tails.

X table: X6 and X9 lifted (arrow spines still read structurally, `unstages ∘
stagesOf` as before); X14 lifted; X22 superseded by N1 and N7; X25-X27 added;
X28: the fast checker (Part 2) is not the model; W3 is proved for the model
through an equality theorem.

## Part 2. Scale

### 2.1 Where the cost goes (measured; Lean 4.35; load average 26-40)

| obligations | data only | + `oblsOf P_cu` isSome | full w3Status |
|---|---|---|---|
| 119 | 0.43 / 0.41 | 0.60 / 0.47 | 0.62 / 0.47 |
| 276 | 0.82 / 0.44 | 1.43 / 0.62 | 1.52 / 0.63 |
| 360 | 1.31 / 0.47 | 2.62 / 0.82 | 2.67 / 0.85 |
| 721 | 2.18 / 0.53 | 7.31 / 1.75 | 7.69 / 1.84 |

(user CPU s / peak RSS GB; real record-free poly-programs elements)
- Reading quadratic: 360 → 721 ×3.9.
- Lookups alone as bare `List.lookup` (721: 674 type, 541 effect refs): 7.28 s /
  1.74 GB vs 7.31 / 1.75 full read; at 360, 2.57 vs 2.62. Reading costs its
  first-match scans: ~25 µs and 6 KB per comparison, memory kept until the
  declaration ends. Written + `complete` ~0.4 s.
- Package size linear: types ≈ 0.56n, effects ≈ 0.37n.

scalePrograms#2#main (structure only, no Lean run): 40,002 obligations = 30,001
Equal with no variable reference, 10,000 Consume, 1 Entry; effects map 10,001
entries, types map 0; 20,001 effect-variable lookups; longest obligation 90
chars. ~1e8 comparison steps: ≈ 42 min CPU, hundreds of GB in one declaration.

Synthetic: trie literal lookups (1.7N): N=1,000 0.88 s / 0.16 GB; 2,000 1.86 /
0.34; 4,000 4.23 / 0.75 (n log n). 1,200 lookups in an 8,000-entry trie: 1.73 s
/ 0.22 GB. Building the trie in the kernel: N=1,000 1.33 s / 0.28 GB (too heavy
to repeat). Chunking resets memory (4 chunks of 25 over P_cu: peak 0.56 GB),
but a chunk mentioning `complete pr P` re-evaluates completion's flex lookups
(29 chunks 115 s vs 7.7 s one theorem). `rfl` for `complete pr P = Pcu`: 3.2 s
at 360, maxRecDepth at 721.

### 2.2 Options

(a) Kernel-friendly encoding in the model (Pkg maps as tries). Reopens every
proof reading P's maps (J1, J5, all H5, B2a, B3a, W2 statements); the model
stops mirroring Data.Map; runtime as (b). Not recommended.

(b) Verified fast checker with chunks. Recommended.
- Revised (review 6): the model's `oblsOf` and reading definitions stay as
  the owner wrote them. The fast checker defines its own reader-parametrized
  `oblsOfR`, and a new lemma IDX0 `oblsOfR (listReader P) ms = oblsOf P ms`
  connects them, so no model definition changes for a proof-engineering reason
  (X28: the fast checker is not the model).
- Exporter emits each map as a Braun-indexed binary trie (`NT`): key 0 at the
  root, key k>0 in child (k−1) mod 2 at key (k−1)/2. Element's package =
  `toPkg I` (keys distinct by construction). Fast path: `oblsOfR (trieReader
  Icu) ms`, where `Icu` is the completed index emitted by the exporter and
  checked once per element: a kernel-decided Boolean equality
  `completeI pr I = Icu` with a soundness lemma (revised, review 4: computing
  `completeI` inside every chunk repeats completion's work in each chunk).
  `completeI` uses insert-if-absent for `bindFrom` and overwrite for `forceAll`
  (which prepends), matching the model (bindFrom appends, first match wins;
  forceAll prepends, overwrite in foldl order).
- New derived statements: IDX1 `∀ t k, (NT.toList t).lookup k = NT.find t k`;
  IDX2 pointwise-agreeing readers give equal `oblsOfR` (immediate); IDX3
  `completeI pr I` agrees with `complete pr (toPkg I)` on all four lookups; CH
  chunk checks give `W3 [(pr, ms, toPkg I)]` (oblsOf distributes over `++`;
  `none` statuses carried as in Gate.lean). CH needs no hypothesis about
  `none`; the element's status is `none` exactly when some chunk is `none`
  (revised, review 10).
- Nearest false variants of IDX3, each with a separating example (revised,
  review 5 adds the second and third): (1) `forceAll` with insert-if-absent: a
  forced key already bound in the effects map (`Map.insert` overwrites). (2) A
  hole counter that does not advance when insert-if-absent skips a duplicate:
  pr.flex = [(0, type), (0, type), (1, type)]; the model gives 1 ↦ hole k+2.
  (3) `forceAll` reading sources from the map being built instead of the input
  I: forced [(1, fresh 9), (5, fresh 1)]; the model gives 5 the input image of
  1.
- Projected: scalePrograms ≈ 15-30 s of lookups in ~17 chunks at ≈ 0.25 GB,
  plus ≈ 100 s data elaboration (linear), plus the one-time completion check
  (not yet measured; revised, review 4: measure it first, on scalePrograms's
  absent flexible variables and forced tails), ≈ 2-3 min CPU total before that
  check; the 1,654 element
  < 10 s; whole corpus ≈ 10-20 min. Risk: 2.6 MB of data in one file may need
  3-4 GB (extrapolated); mitigation one generated module per chunk plus an
  index module.
- Proof size ≈ 300-500 lines. Sources: trie published (Okasaki 1997; Knuth
  §6.3); method is reflection (Boutin 1997; in-repo precedent
  checkAll_validFin).
  Nothing invented beyond the chunking glue.

(c) Chunks plus completion fixed once, model lists unchanged. Needs append
lemmas and `tyBEq` with a record arm and soundness lemma for a one-time
`complete pr P = Pcu`. Projected scalePrograms ≈ 42 min CPU in ~800 chunks of
50 at ≈ 0.75 GB; 1,654 element ≈ 50 s. Feasible but quadratic: debt that grows
with the corpus.

(d) Theorem per obligation: (c) with more overhead. Not recommended.

Recommendation: (b); if its proofs stall, fall back to (c).

## Part 3. Plan after approval

0. Adversarial review of this round. ≈ 100-150k.
1. Lean interface change, statements only: Part 1 additions, reader
   parametrization, every N statement restated, `decide` controls for the
   separating examples. ≈ 100-140k.
2. Re-proofs, one owner of statements. Revised (owner, 2026-12-12; review 11):
   soundness first: 2a. Built/ H5 at depth (H5a, H5b, H5d, H5c with H5c_rec as
   its record case, H5_types), gated, reviewed and landed first ≈ 80-120k;
   2b. then Types/ ≈ 60-100k and Defaults/ incl. J5 nested count ≈ 80-120k in
   parallel worktrees; Controls ≈ 20k; integrate, axioms gate, review ≈ 40k.
   The H5e and H5f differentials (queued after W3) are not placed here; they
   come after W3, on the records model.
3. Fast checker: IDX0-3, the completion check, and CH. ≈ 80-120k.
4. N7 differential amendment. ≈ 50-80k.
5. W3 resumed: exporter (record arms, tries, String-order numbering, chunk
   modules, mutants, pins); full run incl. scalePrograms, with N8 if approved.
   ≈ 100-150k.
Total ≈ 0.7-1.0M tokens.

Stop conditions: a reopened theorem shows a counterexample or needs an
unapproved hypothesis; a chunk needs > 2 GB or scalePrograms projects > 1 h
under (b); data elaboration > 4 GB (redesign the split); any element not
Written (gate fails, W3 refuted, report, no pin); the model's `oblsOf` none
count disagrees with the compiled reading; the one-time completion check
projects above 10 min CPU or 2 GB for any element (revised, review 4); a tool
call is denied.

## Decisions for the owner (drafter's recommendation)

Owner, 2026-12-12: approved the recommendations below as amended by the
review's fixes 1-10, with H5 at depth landed before the other re-proofs, and
approved this revised text (stage 1) the same day.

1. Records as `TyG.record`, `MTy.record`, with `Head.record` and `RecRow.ty`, as
   1.1. Yes.
2. Record-tail arguments of `mapTy`/`foldTy`; `i3j` scanning the rows map (X14
   lifted; needed by B1b). Yes.
3. H5c at every depth with LabelsDisjointAt and RecTailsUntyped over the nodes
   eraseM keeps; H5c_rec its record case; H5_types as revised (record tails in
   pr.flex; both hypotheses on the completed, settled package). Yes,
   LabelsDisjointAt over the sharper condition.
4. wrTy record arm (sorted, pairwise fields) and keyH via hole-tail dropping
   (N3, N5). Yes.
5. Exporter numbers labels in String order, and flexible and rigid variables in
   Ord Var / VarId order (X25, X26 as revised). Yes.
6. N7 differential amendment in place of X22's records differential. Yes.
7. N8 value differential in the W3 gate. Yes with (b); defer under (c).
8. Scale fix (b) with the model unchanged (IDX0) and completion checked once per
   element; (c) as fallback; reject (a), (d).
9. Plan order 0-5 with the stop conditions, step 2 revised (H5 at depth first).
   Yes.

No ruling conflict found (ruling B, no size exclusion, no native_decide,
soundness first all hold; supersedes only round 2's X22 recommendation, not a
ruling).

## Appendix: the adversarial review (Opus, 2026-12-12)

Recorded as received; fixes 1-10 are applied above.

Verdict: ready after named fixes.
1 BLOCKING: restated H5_types false (record tails outside flexVarsM;
  counterexample pr.flex=[], P.rows=[(1,<[],[]>)], m=record [] [flex 1]: package
  some (record [] []), witness none). Second gap: RecTailsUntyped must be on
  settlePkg (complete pr P) (no Nodup in H5_types; pr.flex=[(1,type),(1,row)], P
  empty -> record [] [] vs record [] [hole 1]). Fix: every v in recTailsM m in
  pr.flex (or tails in flexVarsM); RecTailsUntyped on the completed settled
  package (or add Nodup). By reading, not run.
2 SHOULD: restrict LabelsDisjointAt/RecTailsUntyped to nodes eraseM keeps (not
  records inside effect-row label args).
3 SHOULD: B1a conclusion extended to rows images (B1b proof needs it).
4 SHOULD: fast path recomputes completeI per chunk; projection omits it; fix
  completion once (emit Icu, kernel-check completeI pr I = Icu once) or measure;
  add stop condition.
5 SHOULD: IDX3 needs two more separating examples (hole counter advances on
  skipped duplicate: pr.flex=[(0,type),(0,type),(1,type)] -> 1 -> hole k+2;
  forceAll reads sources from input I: forced [(1,fresh 9),(5,fresh 1)] -> 5
  gets input image of 1).
6 SHOULD: don't redefine the owner's oblsOf as oblsOfR (listReader P); keep the
  model, add IDX0 lemma oblsOfR (listReader P) ms = oblsOf P ms.
7 SHOULD: X26 extend to number rigids in VarId order (or N8 compares after
  canonical sort); N8 only.
8 NIT: mapTy list omits Model/Judge.lean:68-72 mapImages (needs id); 0 at
  occTy/forcedHit/ownedAt and varHole1 for nextHole's rowHole1 implied but
  unlisted.
9 NIT: citations Candidate.purs 54-57, 95-96; Sites.purs:132-134 is
  failConcreteCheck; name src/Features/Check/Strategy/Effects/Record.purs.
10 NIT: CH: define element's none as "some chunk is none".
11 NIT (owner question): step 2 re-proves Types/ and Defaults/ in parallel with
   Built/ H5: confirm fits "soundness first"; plan does not place H5e/H5f
   differentials.
Confirmed by check: N1/N4/N5 counterexamples; restated H5c survives (dups in one
image, repeated tail, empty record, rigid+flex, nested record in image, real
holes); sharper condition correct; N3 settle drops hole tails only; X25 for
verdicts; payloadOK arm; profiling reproduced (N=300/510 lookups 1.97 s 0.88 GB;
N=600 8.54 s 1.67 GB; Nat.beq no help); Braun indexing Okasaki's; toPkg distinct
keys compatible; stage-1 data valid; ~20 citations correct.
Could not check: G0 definedness sees every recorded type (code-side discharge of
LabelsDisjointAt); scalePrograms absent-flex/forced counts; trie projections,
3-4 GB elaboration risk; K2/K3, D1-D4 record cases in detail; Okasaki/Boutin not
in waxwing-papers.
Did not look at: proof scripts line by line; Controls; N7 grammar contents;
B2/B3 beyond N6; W2.
