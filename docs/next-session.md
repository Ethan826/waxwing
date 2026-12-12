# RESUME HERE (2026-12-11, America/New_York)

Self-contained handoff for a fresh context. Read this block, then the
records it names. Wait for the author's next direction; nothing is
authorized beyond it.

**Landed since 2026-11-29:** waxwing-10 and -11 (PIN002-PIN004, fixture
readers through the wire arms); the effects dossier's stage 1
differential (research/effects-differential, Effects/Proofs/Differential;
its case count is not coverage, see BACKLOG FX036 and docs/progress.md);
§18.205, the A1 ruling: no loss is accepted for live replacement, and the
136 lost programs are to be earned back.

**Standing rule (AGENTS.md, 2026-12-11):** prove type-system soundness as
early as possible; a guarantee tantamount to a proof, labeled awaiting
proof, is acceptable meanwhile.

**Records of 2026-12-11 (drafts and records, none approved):**
- docs/plans/2026-12-11-effect-lift-roadmap.md: five tranches, step 0A's
  measurements (recording is already built; 165 of 177 blocked
  declarations validate; H4 is false on the corpus).
- docs/plans/2026-12-11-effects-statements-round2.md: bridges B1-B4, the
  target-position default (W1, `Written`), H5a-H5e; reviewed "approve
  after fixes" (six Important fixes).
- docs/plans/2026-12-11-differential-case-selection.md,
  docs/plans/2026-12-11-charter-decisions-brief.md,
  docs/plans/2026-12-11-evidence-map.md,
  docs/plans/2026-12-11-open-audit.md, and round 1's history.

**Waiting on the author:** the roadmap's order and stop conditions; the
case-selection design; charter sitting 0 (the E10 check; drafting H′ and
measuring the fallback's loss); the wording fix for docs/language.md:506-507
(BACKLOG DOC003); the next thing to build. Open items filed: FX036,
PG001, DOC003, E023, FX010's new trigger; PIN005 remains.

**Before any src commit:** as in the earlier blocks below.

---

# Earlier: the 2026-11-29 handoff (superseded by the block above)


Self-contained handoff for a fresh context. Read this block, then
docs/progress.md's newest sections (records 14, rule names, R020, the
D001 landing records and Tasks 3 to 7). Wait for the author's next
direction; nothing is authorized beyond it.

**Landed on 2026-11-29** (author's approval, batched so records run
once): Int arithmetic `-`, `*` and unary minus (D001 Tasks 3 to 7,
Task 6 done), the n4 re-pins (§18.204), R020 (a broken row fact at a
field use names the fact), rule ids as named values of opaque types
(Domain.Recorded.Rule), and records 14 (comparison 14 and performance
14 at b3b28a07; the gate reads as before: criterion 2 not met, the
A1 ruling). Work was run through tarlatan v0.1.1 sessions; the task
files and reviews are in ~/Desktop/tarlatan/docs/plans/2026-11-2*.
Afterwards, R018 (the row-merge prototype names the homeless label;
research only, so records 14 stay current) was rebased onto main and
verified (parallel 3653/3653, serial 246/246, regression 556/556).

**Open, each waiting on the author:**
- The A1 ruling (activation gate criterion 2), live replacement and the
  research holds of §18.202-§18.203.
- Division: ruled to wait behind a "parse, don't validate" foundation,
  abstract types with smart constructors (M001) and a result type in
  the prelude (STD001); see BACKLOG D001.
- R019, held for the better implementation (BACKLOG).
- PIN001: pinned fixtures tied to PureScript's runtime layout; an
  explicit wire form per pinned type.
- Follow-ups from the landing review (docs/progress.md, D001 landing
  records): generate-expr rows with an unannotated operand, a test
  reaching Static/Rules's new arms.

**Before any src commit:** `purs-tidy check src tools/style/src`;
`node scripts/width.mjs`; the structural gate; verify with
`WAXWING_VERIFY_TEST_CONCURRENCY=2 WAXWING_REGRESSION_JOBS=1 node
scripts/verify.mjs`. Any src change makes records 14 stale: repeat
scripts/r0-results-dump.mjs, research/r0-scope-a/movement-check.mjs (with
later-movements.json) and comparison11.mjs, scripts/r0-t2-perf-run.mjs
on a quiet machine, then repoint the gate (fixture, test literal, spec).

---

# Earlier: the 2026-11-24 handoff (superseded by the block above)


Self-contained handoff for a fresh context. Read this block, then
dossier §18.194-§18.203 (docs/plans/2026-10-20-record-composition-
dossier.md). Wait for the author's next direction; nothing is
authorized beyond it.

**Landed.** By the author's ruling of 2026-11-24 (§18.203), `main` holds
everything: Scope A (`scope-a-impl`), the R0 line (`r0-t2-d1` and the
`ap/*` and `a2/*` branches, all contained), `research/effect-kinds`,
and `main`'s own FX033 repair, Int arithmetic Tasks 1-2 and charter.
Landed as one fast-forward of `integrate/scope-a`, research and
compiler together; the earlier plan to send research up on its own
branch is withdrawn. The integration's build fix (257f0bee) moved four
Scope A sites onto `Arith (Binary Plus)`, keeping rule 7 and the path
step `Add`; docs/progress.md has the detail.

**Verified.** Records 13 at 257f0bee: the results dump is byte-identical
to Scope A's final dump; comparison 13 equals comparison 12 but for its
commit; performance read-back CPU x2.36, RSS x1.11, validator CPU x2.06,
RSS x0.96, within the §18.168 budgets. trace-inert re-pinned. The final
verify passed every parallel and serial test and 540 of 541 regression
proofs; `partialfirst-growth` measured 2.995 against 3 under another
session's load and was accepted without a rerun. Rerun it on a quiet
machine.

**What remains, research-wise** (each held until the author rules):
- Live replacement: the activation gate reads shadow minting met, live
  replacement not met (2), which waits on criterion 2, the A1 ruling on
  whole-program losses under decide.
- The 105 recovered declarations resting on a bound hole stay under the
  ambiguity hold (§18.202).
- No milestone has moved since 2026-10-25: an approved way to preserve
  and check effects in the new checker; complete typed programs from
  the new checker with the compatibility boundary resolved; composed
  records that compile and run with the new path safely enabled.
- F14's retirement, effect-marker lifts, and Scopes B and C.
- FX033's rule H′ is argued, not proved: RC′, O-SUB and effect
  soundness are not established, and a-min's E4′ wording must adopt
  H′. FX034's cause is unverified. FX030 to FX032 stay open.
- docs/plans/r0-amin-statements.md:1597 cites Failure.purs:102; the
  raise line is now 103. Its coverage fixture keeps `:102` to match.

**Before any src commit:** `purs-tidy check src tools/style/src`;
`node scripts/width.mjs` (0 over 80); the structural gate
(`checkStructure` in scripts/structure.mjs, which must be empty; it
also caps files at 250 lines); regression needles still match. Verify:
`WAXWING_VERIFY_TEST_CONCURRENCY=2 WAXWING_REGRESSION_JOBS=1 node
scripts/verify.mjs`. Any src change makes records 13 stale: repeat
scripts/r0-t2-perf-run.mjs and research/r0-scope-a/comparison11.mjs
(the pre-switch dump is the 2026-11-04 comparison's baseline dump),
repoint the gate, then re-pin trace-inert.

**Held:** everything in "What remains", and each push.

---

# Earlier: Scope A handoff (2026-11-14, superseded by the block above)

Self-contained handoff for a fresh context. Work in this worktree,
/Users/ethan/Desktop/waxwing/.claude/worktrees/r0-t2-d1, which is now
on branch **`scope-a-impl`** (head after 62ec785d: records only). Read
this block, then dossier §18.194-§18.202 (docs/plans/2026-10-20-record-
composition-dossier.md). Wait for the author's next direction; nothing
is authorized beyond it.

**Integration (2026-11-24, the author's leave).** Branch
`integrate/scope-a` merges `main` (FX033's repair, Int arithmetic Tasks
1-2, the charter) and `research/effect-kinds` into `scope-a-impl`.
`ap/t3t5`'s d3882301 is an earlier form of 1f5336e1 (R036 (3)), already
here. `main` renamed `Add` to `Arith (Binary Plus)` (12a657cd); the
build fix (2026-11-24, uncommitted at handoff) brings the four Scope A
sites (Generate/Expr.purs, Generate/Static/Walk.purs and Rules.purs,
Strategy/ReadBack/Walk.purs) onto `Arith`, each matching `Binary Plus`
so `Minus` fails to compile there. The generator keeps rule 7 and the
label `Add`; the two walkers keep the path step `Add`. Six JavaScript
test helpers follow, in three roles. Four readers (r0-translator-exprs,
r0-census-walk, r0-generate-paths, r0-elab-walk) read `Arith` from the
compiled output and throw at run time on another operator; all but
r0-census-walk, which lists children and no paths, keep the step
`Add`, and the translator, the generator's mirror, keeps rule E7.
r0-holes-gen constructs `Arith (Binary Plus …)`, and RT5's list names
the constructor `Arith`. Citations
of the raise lines `main` moved (Failure.purs:103, Printable.purs:58)
are repointed, except effects-coverage.json's row name, which matches
r0-amin-statements.md and keeps `:102`, and the read-back
termination table has a row for `Domain.Arithmetic`'s derived
Traversable. The build, purs-tidy and width pass; the owner's verify
is pending. Stale, to re-pin by the coordinator: the
activation-gate records (Records 12, test/fixtures/r0/
t2-activation-gate.json, two activation-gate tests; see State below)
and the trace-inert pins (their digest names `Arith` where it named
`Add`). Not on `main` yet.

**State.**
- Scope A is implemented and verified: verify passed at 62ec785d
  (parallel 3521/3521, serial 245/245, regression proofs 541/541,
  growth 2.235). Revised U3 is accepted as an implementation contract,
  not a soundness theorem (§18.202).
- 116 programs recovered; losses 252 to 136. The activation gate reads
  shadow minting met, live replacement not met (2). No milestone has
  moved.
- 105 recovered declarations rest on a bound hole and stay under the
  ambiguity hold. The approved residual items are in §18.202.
- Records 12 (comparison and performance) are fresh against src
  4372ce35. Any src change makes them stale: repeat
  scripts/r0-t2-perf-run.mjs and research/r0-scope-a/comparison11.mjs
  (usage in its header), then repoint test/fixtures/r0/
  t2-activation-gate.json, the commit literal in
  test/r0-t2-activation-gate.test.mjs, and the gate spec's text.
- Branches: `scope-a-impl` holds everything; `r0-t2-d1` is at 03b8671f
  (an ancestor; not fast-forwarded, since integration is not
  authorized). Both were pushed once at the author's leave (62ec785d
  and 03b8671f). **No further push is authorized.**
- The locked proof worktree .claude/worktrees/agent-a6b037df598f8ab39
  (branch `scope-a-canon`) stays; its cleanup is deferred.

**Before any src commit:** `purs-tidy check src tools/style/src`;
`node scripts/width.mjs` (0 over 80); the structural gate
(`checkStructure` in scripts/structure.mjs, which must be empty; it
also caps files at 250 lines); regression needles still match. Verify:
`WAXWING_VERIFY_TEST_CONCURRENCY=2 WAXWING_REGRESSION_JOBS=1 node
scripts/verify.mjs` under the lock (<scratchpad>/verify.lock). Never
put data files under test/fixtures/r0 (the corpus loader reads them).

**Held:** live replacement, milestone changes, F14's retirement,
effect-marker lifts, Scope B and C, merging or integrating into
`r0-t2-d1` or main, pushing.

---

# From main: charter handoff (2026-10-24)

The approved [charter](waxwing-charter.md) and its guidance are committed
on `main` as `19f49c7`. The author also approved the README update and
explicitly requested committing and pushing only charter-related work and
the README. Effect's first mention links to its website. The
[prose record][readme-charter-review] contains the independent review and
final documentation checks; all 14 original code blocks are unchanged.
No npm task, compiler test or new proof was needed for these prose changes.

The [adoption record](plans/2026-10-24-charter-adoption.md) lists active
contributor guidance and the deferred design pilot. Existing R0/a-min gates
remain unchanged. Preserve the separate local effect research and Claude
handoff files below; they are not part of the requested push.

[readme-charter-review]: plans/2026-10-24-readme-charter-prose-review.md

---

# Earlier handoff (superseded by the block above)

## Earlier: RESUME (updated §18.199)

Self-contained handoff for a fresh context. Read this section, then the
dossier's latest sections (docs/plans/2026-10-20-record-composition-
dossier.md; §18.177 to §18.193 cover the last three days). Wait for the
author's next direction before starting work. Nothing is authorized
beyond what is listed under "Next".

**Report in milestones first** (author, 2026-10-25): which of three
milestones moved, what became possible, what blocks the next; IDs
underneath; position as gates and dependencies, never percentages.
1. An approved way to preserve and check effects in the new checker.
2. The new checker builds complete typed programs, and the
   compatibility boundary is resolved.
3. Representative composed-record programs compile and run, and the
   new path can be enabled safely.
No milestone has moved since 2026-10-25; milestone changes are held.

## Where things stand

Nothing is running. The tree is clean at the commit that added this
section. Since a965ecf3 only docs, research and Lean files changed; src
is 59e70fdb, last verified at 0e8f7adf (parallel 3511/3511, serial
245/245, regression proofs 520/520, growth 2.296;
.build/evidence/2026-11-12-verify-criterion2/).

The activation gate (`node scripts/r0-t2-activation-gate.mjs`; spec
docs/plans/2026-11-03-a2-activation-gate.md) reads **shadow minting:
met; live replacement: not met (2)**. Criterion 2 was corrected by
§18.186-§18.187:
- it assesses whole-program losses under `decide`, using the census and
  the gap lists together, deduplicated:
  test/fixtures/r0/t2-replacement-losses.json, written by
  scripts/r0-t2-replacement-losses-pin.mjs and kept current by
  test/r0-t2-replacement-losses.serial.test.mjs;
- 262 programs assessed: 252 lost (none accepted; the author recommends
  accepting none), FX032 the one known defect correctly refused, 3
  existing refusals, 6 ErasedRow-only fixtures not lost;
- a known defect or an accepted loss needs an exact record line in its
  ruling (`Known defect, correctly refused: <origin#name> (<id>).` /
  `Live replacement accepts the loss of <origin>.`).

Records on the current src (59e70fdb), fresh for the gate:
test/fixtures/r0/t2-minting-comparison10.json and
t2-performance-10.json (read-back CPU ×2.36, RSS ×1.09; validator CPU
×2.22, RSS ×1.01).

Any src change, comments and formatting included, makes both stale.
Repeat them on the new src:
- scripts/r0-t2-perf-run.mjs;
- scripts/r0-results-dump.mjs, then scripts/r0-results-moved.mjs
  against .build/evidence/2026-11-09-comparison3/baseline-dump.json.

Then repoint test/fixtures/r0/t2-activation-gate.json, the commit
literal in test/r0-t2-activation-gate.test.mjs and the gate spec's
Measured text.

Before committing any src change, run:
- `purs-tidy check src tools/style/src` (verify's first step; a
  failed verify at c30a1e52 is on record for it);
- `node scripts/width.mjs`, which must show 0 over 80;
- the structural gate (`checkStructure`), which must be empty.

## Next, as the author last directed (§18.192)

Scope A, the free-constructor model for `DataApplication`, has had its
bounded proof work done (§18.193). The design and results are in
docs/plans/2026-11-13-scope-a-free-constructor-design.md (§6
statements, §14 review record, §15 results).
- **Proved** in research/composition-proofs/Composition/App:
  - S2 and S3;
  - S4 (`Scoped` turned out unnecessary);
  - S5′, relative to exactly `PG0Clauses` (P-G0's two clauses, assumed;
    the D hypothesis turned out unnecessary);
  - S6;
  - S8 with `TableBases`.
- **Refuted and kept:** S8 without `TableBases` (`not_s8NoBases`).
- **The gate:** `bash ~/.claude/skills/proof-dossier/check-axioms.sh
  Composition/App Composition/App/Axioms.lean app-axioms.out
  app-theorems.txt`, run from research/composition-proofs. It passes
  for 90 theorems.
- **Oracle O-A** (research/r0-scope-a/oracle.mjs, amendment A1): 0
  failures over 13,083 assignments, and its negative control works.
- **Counterexamples R1-R6:** research/r0-scope-a/counterexamples.mjs,
  exit 0 when they reproduce.

**Update (§18.198-§18.199):** U6 approved; implementation started and
stopped at a ruling condition (11 declarations outside the 116 programs
become Solved; list in §18.199). Source work is on branch
`scope-a-impl` (worktree switched to it); `r0-t2-d1` holds the records.
Awaiting the author's decision on those 11.

**Earlier update (§18.196-§18.197):** Stage 0 is done (design §17): 116 of
118 in scope; S9 and S5′c proved; oracle A3 passed. Awaiting the
author: U6 and implementation approval.

**Earlier update (§18.194-§18.195):** the completed-dossier review is done
(design §16) and the implementation proposal is written
(docs/plans/2026-11-13-scope-a-implementation-proposal.md). S8's
correction is material (author). **Awaiting the author:** U6, and
whether Stage 0 (proposal §1) runs before implementation. Originally
awaiting: the decision to use these results, which is the
completed-dossier review and U6, the exemption ruling. Implementation is
unauthorized. When it is authorized, the decided points are:
- U2: keep the `DataApplication` name, narrowed;
- U3: a defensive refusal in `checkSubstitution`, keeping the existing
  refusals;
- U5: all 118 programs together;
- U7: re-pins as a reviewed list;
- U8: the 3 excluded programs stay excluded.

Still owed under implementation: S7's generation test, a `TableBases`
test, and O1 (confirm the literature sections). S5/P-G0 stays unproved
(U1): never describe these proofs as establishing checker soundness.

Earlier decisions in this run, for context:
- R037 (2) is closed (§18.184). Its retained follow-up: Desugar
  `freshRow`'s one-tail guard has no test that fails without it
  (BACKLOG R037).
- Replacement's losses were measured (§18.185,
  docs/plans/2026-11-12-replacement-losses.md). The census analysis is
  in docs/plans/2026-11-12-census-analysis.md, with per-program blocker
  sets in research/r0-census-analysis/lost-programs.json. Scope B
  (handler types and the effect markers, 94 programs) and Scope C are
  not started.
- FX032 is classified Defect in BACKLOG (G-erased item 5); its repair
  is not authorized.

## Held; do not start

Live replacement; any lift beyond Scope A's authorized proof work
(Scope A's implementation, Scope B, UnframedInstall, ForcedTail,
UnreadImage, RequirementAtoms); marker removal; F14's retirement;
milestone changes; pushing.

## Open findings, not yet ruled

- Scope A: the completed-dossier review and U6 (above).
- The census markdown (docs/plans/r0-census.md) still quotes the
  2026-10-23 figures (251/743); the pinned census.json holds 256/751.
- Minor, recorded only: the forged-valid row detects the split in its
  safe direction; the unsound direction is caught by a test, not a row.
- R037 (1), (4) need not block activation; R037 (5): separate shared
  needles before relying on those rows as activation evidence (§18.163).

## How to run verify on this shared machine

Never ask the author to close applications (author, 2026-11-08). Run
`WAXWING_VERIFY_TEST_CONCURRENCY=2 WAXWING_REGRESSION_JOBS=1 node
scripts/verify.mjs`, once, under the lock (mkdir <scratchpad>/verify.lock;
check `pgrep -f "^node scripts/verify.mjs"` first), with no competing
Waxwing builds; clear .build/go-cache after. Keep failed runs as records;
if memory pressure interrupts a run, investigate rather than retry
unchanged. Before committing: `node scripts/width.mjs` shows 0 over 80;
the structural gate (`checkStructure`) is empty; files stay at most 250
lines; regression rows' needles still match (a moved line breaks a row).

## Where the work is

- Integration branch `r0-t2-d1`, worktree
  /Users/ethan/Desktop/waxwing/.claude/worktrees/r0-t2-d1. One
  controller owns integration, shared files, pins and records; workers
  use their own worktrees and never edit this one. Nothing is pushed.
- The main checkout (/Users/ethan/Desktop/waxwing) is on the stale
  `r005b-replan` branch and holds the author's own uncommitted edits
  (BACKLOG.md, README.md, direction plans, docs/writing/): never touch
  them. origin/main is 7093c79.

## Tranche 1 (a-min recording; plan docs/plans/2026-10-25-amin-tranche-1-plan.md)

| Task | State |
|---|---|
| 1-6, 15-24 | done and accepted (Checkpoints A and B, units C and D, Task 24 closed §18.118) |
| 7-14 | **accepted** (Task 7 §18.135; Tasks 8-14 §18.138) |

Coverage ledger (test/fixtures/r0/effects-coverage.json): 31 rows, 18
fixture, 13 unfinished (§18.137); the unfinished rows are
validator-side (A2) or unrecorded (settling's deferred rows).

## Verification state

- Latest routine verify **passed** at 0e8f7adf (§18.187): parallel
  3511/3511, serial 245/245, regression proofs 520/520. Earlier passed
  at 863a0992 (§18.183) and af830d41 (§18.176). Failed run kept:
  c30a1e52 (purs-tidy, §18.183).
- Earlier: passed at af830d41 (§18.176). Earlier passed
  at 7af0c225 (§18.175) and c8545b7c (§18.173), the switch. Failed runs
  kept: 312ddd88, 808ebfe5, 77536d51, f079ee74, 43f7e252, 96261bc7
  (each a test or row that followed a move, recorded in its commit).
- Index-first batch routine verify **passed** at 2d68a85d (§18.164):
  parallel 3481/3481, serial 238/238, regression proofs 478/478, growth
  ratio 2.302 against 3.0. Failed run kept: 808ebfe5 (one regression row
  could no longer find its search text).
- Prerequisites routine verify **passed** at 96ba184f (§18.162): parallel
  3475/3475, serial 238/238, regression proofs 472/472, growth ratio
  2.284 against 3.0. Incomplete, not a pass: f93ac49f, killed under
  memory pressure. Earlier: passed at dd66543 (§18.160).
- Tranche 2 routine verify **passed** at 7e0492b (§18.158): parallel
  3385/3385, serial 230/230, regression proofs 437/437, growth ratio
  2.140 against 3.0. Failed run kept: cb54ed5 (3380/3385; moved
  citations and one test input, fixed in tests).
- A2 acceptance verify **passed** at ad3557b (§18.149): parallel
  3218/3218, serial 209/209, regression proofs 336/336, growth ratio
  2.274 against 3.0.
- Routine acceptance verify **passed** at 4ca1097 (§18.137): parallel
  3013/3013, serial 204/204, regression proofs 264/264, growth ratio
  2.278 against 3.0. Failed runs kept: aaa9c9b and 5540ce0 (§18.137).
  Earlier: passed at dac50f3 (§18.134).
- Performance qualification (`npm run perf`) last ran at 354ce6e:
  24 of 26 files passed (§18.160); the two failures stay failed
  evidence, attributed in test/fixtures/r0/t2-perf-attribution.json.
- The failed acceptance runs stand as records: 0fef9e4 (two stale pins,
  §18.127) and dde534a (one timing bound, §18.129).
- The verification contract (§18.131-18.133) governs: routine `npm run
  verify` is functional acceptance; `npm run perf` is reported
  separately, run or not run.

## Settled; do not reopen

- §18.124 rulings: `fail` is an E2 site (AtFail); main's open top-level
  tail is one minted flexible variable shared by its ambient row and
  `Entry` (any open tail, a written `...r` included, §18.126); FX032
  keys on whether a row was written; Sig3's precise label; uniqueness
  gated across every obligation kind; coverage over-claims corrected;
  R9's Q1-Q7 approved in direction; `UnframedInstall` restricts a `with`
  over a non-`MHandler` until symbolic framing is designed.
- §18.126-18.128: the window and RT8 re-pins as ruled; the two stale
  pins corrected.
- §18.132: the verification contract, the 3.0 growth threshold.
- The marked-side check accepts any eligible candidate with equal
  erasure, not the intended home (§18.120): never describe it as
  identifying the home.
- R031 deferred. A2 (the validator algorithm) is the author's choice;
  no validator is implemented.
- §18.138's rulings: settling's deferred rows unfinished; mixed rows
  reported "recorded component demonstrated, validation open";
  literal-images covered for the tested routes; `siteAt` exported;
  installed-C and `bare` meanings; A3's exact set; non-handler `with`
  records `Install`, `UnframedInstall` a hard blocker.

## Open, needs the author

- A2: the corrected specification's decision table (D1-D15,
  docs/plans/2026-10-31-a2-specification.md §12); M-C with R-A is the
  author's preferred direction.
- Self-hosting: target set (§18.138: the stable R0 replacement once
  accepted; the shipped compiler is the compatibility reference and
  bootstrap seed); the analysis's other six questions remain.
- Follow-up: remove dead `Record.shape` (needs a Record re-pin).

## How work runs here

A pasted review that answers the latest report is the author's ruling;
"Ratified" confirms it (record in the dossier and plan, then act).
Subagent per task, focused tests by implementers; one routine verify
at a time under the lock (mkdir <scratchpad>/verify.lock; anchored
`pgrep -f "^node scripts/verify.mjs"`; clear .build/go-cache after);
research probes as `.wxw.txt`; width 0 over 80 before commits; stage
explicit paths; no merge commits; no push without the author's explicit
yes; American spelling in new prose; a denied tool call stops that
agent and is never routed around. Plan ledger (git-ignored):
.superpowers/sdd/2026-10-25-amin-tranche-1-plan/progress.md.

---

# Historical: the RESUME section before the overnight run (superseded 2026-10-30)

Kept verbatim as a record (its heading was "RESUME HERE (2026-10-30,
context reset before the parallel batch)"). Its stops, caps and "next" steps are
obsolete: the batch, completion pass, finishing allowance and
verification contract it describes are finished (dossier
§18.123-18.135), and the author's rulings on its open questions are
listed under "Settled" above.

**Report in milestones first** (author, 2026-10-25): which of three
milestones moved, what became possible, what blocks the next; IDs
underneath; position as gates and dependencies, never percentages.
1. An approved way to preserve and check effects in the new checker.
2. The new checker builds complete typed programs, and the
   compatibility boundary is resolved.
3. Representative composed-record programs compile and run, and the
   new path can be enabled safely.
No milestone has moved since 2026-10-25.

**AFTER THE CONTEXT RESET, EXECUTE
docs/plans/2026-10-30-overnight-authorization.md** (dossier §18.135; read it in
full first; its first step is to rewrite this RESUME section into a
self-contained current state). Task 7 is ACCEPTED (routine verify passed at
dac50f3; performance qualification not run; failed runs §18.127, §18.129 kept).
Integration branch r0-t2-d1, clean. Earlier: §18.131-18.134 (verification
contract), §18.130 (timing), §18.123-18.126 (batch and completion).
**completion pass stopped at its cap (§18.125).** Repairs on batch/completion
(7fe0113), unintegrated; window re-pin (author chose: extend class), the E8
written-tail P2 and P3s, integration and the verify remain. Earlier: **batch
stopped (§18.123).** Integrated and reviewed at fc8a459; stopped at the 1.60M
cap (about 1.55M spent) and on reviewer 2's P0 (`fail` records no consumption;
§4's E2 site list omits it). No acceptance verify ran. Author rulings needed:
the §4 E2 amendment for `fail`; main's Entry/ambient tail (§4 E8); whether to
fund a fix round for the in-scope findings (FX032 under `hush`, the Sig3
relabel, the uniqueness gate, the two over-claimed coverage rows, Task 12's
comment and Step 3, a628bd5's message); the `with` non-MHandler ambient as a
Task 9 question; R9's Q1-Q7 and f020475's minting (R9 Q5). Then one verify under
the lock. The section below is the batch as dispatched.

**Was next: run the authorized parallel batch** (dossier §18.121,
§18.122; proposal docs/plans/2026-10-30-tranche-1-parallel-batch.md,
read it in full). Authorized: 1.60M more, running ceiling 6.82M, both
binding; spend so far about 5.22M (subagent tokens, approximate).
**Progress (2026-10-30):** step 0 done at 8e9ddf7 (checks passed,
re-pin named in the commit). Lanes A, B, C, D (Sonnet) and R9 (Opus,
text only) dispatched from 8e9ddf7 in worktrees
.claude/worktrees/batch-{a,b,c,d,r9}, branches batch/lane-*. If this
session reset, the lanes' reports are lost: inspect each branch's
commits against 8e9ddf7 before redispatching anything.
Integrated on r0-t2-d1 (A f3a061a, B 82b7969, C a628bd5, D fa50174),
plus controller fixes f020475 (literal mints `Clauses k`, `with` mints
`Frame p`: 521 named-unminted on the merge), 2720177 (Assemble lists in
one pass: Task 8 broke two census scale bounds through a pre-existing
quadratic append; measured, fixed, bounds untouched) and ade8206
(window re-pin, FX032's `g` only). R9's note:
docs/plans/2026-10-30-task-9-literal-design.md (Q1-Q7 for the author).
Lane A's mutant, run against the corpus test: 242 problems, all the
marked-side diagnostic at Sig3, none erasure. Next: D's recheck of its
unfinished rows, full regression run, three reviewers, verify.
1. Step 0 (done, 8e9ddf7): move `operationRef`, `perform`, `operation` and
   `operationRow` (Generate/Effect.purs lines 78-160, with their
   comments) verbatim into a new Generate/Perform.purs; Expr.purs
   imports `operationRef`, `perform` from it; Effect keeps `handler`,
   `with`, `marker` (Failure imports `marker`) and the literal helpers;
   fix imports only. Checks before dispatch: npm run build,
   checkStructure, purs-tidy, width, the perform/generation tests,
   test/r0-obligations-equal.test.mjs, the problem pin. Trusted-surface
   re-pin (node scripts/trusted-surface-pin.mjs) for Effect and
   Perform, named in the commit. The structure-elab allowlists may need
   the new module; that is part of the authorized extraction only.
2. Dispatch together, fresh agents, each in its own worktree from the
   step-0 commit: A (Task 7 remaining: erasure-preserving mark mutant,
   e.g. Sig3's right side re-marked under `InAnnotation` instead of
   `Declared`, registered row, fails through "marked side matches no
   recorded type" with erasure passing; relabel the Sig3 row as
   detecting through erasure; document candidate matching), B (Task
   8), C (Tasks 10-11), D (Tasks 12-13), R9 (Task 9 design, document
   only, Opus). Lane ownership, re-pin list and stops: the proposal.
3. Integrate A, B, C, D in order (rebase, no merge commits); census and
   window re-pin only for FX032 rows, each checked first; three Opus
   reviewers on the integrated change; fix allowance 0.20M; one full
   verify alone under the lock, not retried if it fails.

**State of the work.** Task 24 closed (§18.118). Verify runner change
done (timing tests serial; acorn clock gate; conditions logging).
Task 7 implemented (9ea3fd6, c77f5c3, needle fix 8f8eac8), acceptance
open: it waits for lane A, the combined review and the full verify. The
marked-side check accepts any eligible candidate with equal erasure,
not the intended home (§18.120): never describe it as identifying the
home. The Sig3 mutant is detected through erasure only. Follow-up:
remove dead `Record.shape` (needs a Record re-pin). partialFirst
measurement protocol held. R031 deferred; A2 open.

**Standing rules from this session.** A pasted ChatGPT review that
responds to the latest report is the author's ruling (memory). New
prose in American spelling (memory). A denied tool call stops the agent;
never route around it (a subagent's denied `pkill` was not retried).

**How work runs here:** a pasted review plus "Ratified" is the
author's ruling (record it in the dossier and plan, then act; caps are
caps). Subagent per task, focused tests by implementers, controller
runs `npm run verify` between tasks under the lock (mkdir
<scratchpad>/verify.lock; anchored `pgrep -f "^node scripts/verify.mjs"`;
clear .build/go-cache after); research probes `.wxw.txt`; width 0 over
80 before commits; stage explicit paths; no merge commits; no push
without the author's explicit yes. Plan ledger (git-ignored):
.superpowers/sdd/2026-10-25-amin-tranche-1-plan/progress.md.

---

# C001 design: committed branch awaiting integration (2026-10-21)

The author asked that this completed design work be discoverable for future
integration into `main`. Branch `design/c001-explicit-evidence` retains five
tranche commits after base `c341109`, ending at `25a735c`:
`c7af763`, `7d37ff1`, `7d2000a`, `55eddcb`, `25a735c`.
Worktree: `/private/tmp/waxwing-c001-design`. The branch, rather than the
temporary worktree, is the durable Git reference; preserve it until the
tranche is integrated.

Read `docs/plans/2026-10-21-c001-explicit/README.md` and `handoff.md` on that
branch. Those paths are absent from this checkout until integration. If the
worktree is unavailable, use:

```text
git show \
  design/c001-explicit-evidence:docs/plans/2026-10-21-c001-explicit/README.md
git show \
  design/c001-explicit-evidence:docs/plans/2026-10-21-c001-explicit/handoff.md
```

Recorded author rulings: ordinary structural operation records (A);
pure, closed-signature, rank-1 design scope; retained collection policies
with explicit destination rebuilding; runtime dictionary parameters through
specialization and separate assurance obligations. The blanket all-meta
restriction is held open. Dedicated class evidence and structural reuse
remain deferred. This is design approval, with no compiler implementation
or new Lean proof authorization.

For the next authorized integration into `main`, include these tranche
commits. Rebase or cherry-pick them in order as appropriate; avoid merge
commits and preserve concurrent edits. Only the tranche directory belongs
to this work; do not replace unrelated record-composition work. Recheck the
documentation and bounded evidence as appropriate after integration, keeping
known h1/h2 stand-in acceptance differences visible. Update the shared C001
tracking entry when integrating; it still describes the earlier scope.

No automatic merger or scheduled follow-up is configured. The existing
no-merge/no-push instruction remains in force until the author authorizes
integration. This entry records pending work for the next agent; it does
not authorize restarting either research campaign.

---

# Codex campaign stopped at the author's request (2026-10-21)

All six paused checkpoints and three Codex completion streams are
integrated locally on r005b-replan. Read dossier §18.28 and the latest
docs/progress.md entry first. No merge or push; no production compiler
integration, D4 or language-policy adoption. No agents/searches remain
running. Original Claude worktrees are preserved; Codex temporary
worktrees are removed after integration, with branches retained.

Verification: quiet compiler run passed 2366 parallel tests, 59 serial
and 176 regression proofs. Final Lean build passed 104 jobs without
warnings. Axiom audits use only standard axioms. No further npm run is
needed for these final documentation-only corrections.

Main result: no demonstrated full-Waxwing feature failure. Typed
completeness still depends on the intended generic type universe; Fresh
requires all CConst, not merely used constants. The finite-base family
has no general source/constraint bridge. Presence results stand.

Do not mistake completion of reports for completion of the mathematics:
D3b general existence is open; R3a timed out twice; R4a has only ten
new diagnostic cases; D3b full runs stopped after 42 cases; its
record-constant mismatch has a local backlog. Slicing claims are still
unproved statements. The old measured cut is unsound, and its cost
interpretation is withdrawn. Recorder remains a proposal, not tested
implementation. Star useful-scale support is still required.

Next work needs a new scope: generic-universe decision, typed proof
obligations, slicing/recorder statement review, then separately authorized
integration. Preserve unrelated uncommitted README, BACKLOG and direction
plan edits. The author asked to stop because of usage; do not restart the
campaign automatically.

---

# Codex finite-base follow-up for Claude (2026-10-21)

The six campaign streams remain paused. The author asked Codex to investigate
only the standing finite-base question while Claude waits for its reset.
Read research/division-campaign/finite-base-followup/README.md first, then
dossier §18.27. New proofs are imported by Composition.lean and build.

**Result:** the counterexample extends to every complete nonempty finite
base list at the semantic row-equation level, including finite remainder
rows. Two-/four-base instances are included; an omitted base invalidates
the family. The Nat-indexed SigProblem encoding is not formalized. A source
gate generates the shape and parses/resolves, but is not established valid
for Waxwing's richer universe. No desired source feature is shown broken.

**Next:** pin down the intended generic type universe before continuing
D3a/D3b completeness. See the note's six scoped actions. The original
singleton target at 9c3b9b7 built separately; its paused branch is not
integrated here. No production source change, D4 adoption or push.

**Evidence:** full Lean library build and new axiom report in the follow-up
directory. Source probes use existing output modules, not a clean compiler
build. The quiet-machine verify is still owed before campaign resumption.
Other sessions' README/backlog/direction edits were preserved unstaged.

---

# Waxwing / record composition foundation: presence fragment decided (2026-10-21)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). For the
presence fragment (finite rows, declared hypotheses, infinitely many
labels): O1-O3 and D2 proved, and validity decided by a computable check
(`valid_iff_validCheck`). Dossier §18.11-18.12;
research/composition-proofs/Composition/Presence/ (Defs.lean is the
shared interface; Examples.lean the non-vacuity fixtures). Typed oracle
passes: §18.7 (first), §18.8-18.9 (second, nested; amended grammar
29/29), review §18.10. No compiler code changed. Task 7 stays
checkpointed (`r005b-task7-wip`). Agent worktrees removed; their
branches (`worktree-agent-*`) kept.

**Read, in order.** This entry; dossier §18 from §18.6 (statements),
§18.9-18.12 (results and reviews); docs/progress.md, the last three
entries.

**Next, needs the author:** review of §18.9 (the amended grammar, chosen
after a run) and §18.12 (presence results). Open, each a separate
approval: D3b's construction (deferred until the nested pass is
reviewed; must handle nested structure, every equality `D` requires,
and rigid type variables tied to rows), D3a beyond bounded evidence, a
constructive witness procedure, D4, compiler changes, solver
integration.

---

# Waxwing / record composition foundation: typed oracle, first pass (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). §18's
statements amended (§18.6); the typed term-witness oracle's first pass
run (§18.7): no separation. No compiler code changed. Task 7 stays
checkpointed (`r005b-task7-wip`).

**Read.** Dossier §18.6-18.7; sig-oracle/README.md, "The typed
term-witness oracle".

**Next, needs the author:** review of the amended D1-D3 and the oracle
results; whether to run a second pass with records nested in fields,
and the D3b construction. Not authorized: proofs, D4, compiler changes.

---

# Waxwing / record composition foundation: dividing rigid rows (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). §17
accepted; §18 research proposal written. No compiler code changed.
Task 7 stays checkpointed (`r005b-task7-wip`). Website fix complete
(`7130dfc`, per the author).

**Read.** Dossier §18; research/composition-assessment/division/.

**Next, needs the author:** approval of §18.3's statements D1-D3 (D4
only as a later design) and of §18.5's first step, the typed bounded
oracle aimed at type-agreement placements. Not authorized: a solver,
proofs, the narrower-signature workaround as policy, compiler changes.

---

# Waxwing / record composition foundation: source-level boundary (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). Proved:
P9s soundness, the verified checker, K7, K8, and the source-level
boundary (§17). No compiler code changed. Task 7 stays checkpointed
(`r005b-task7-wip`). The website fix is complete: the author reports it
pushed through `7130dfc` (on `main`) and verified live.

**Read.** Dossier §17; research/composition-proofs/README.md
(SourceBoundary row); sig-oracle/source-boundary.mjs.

**Next, needs the author:** §17.4: research a procedure that divides
rigid rests (`route`'s shape), or record the narrower-signature
workaround as a known limitation for now. Also open: whether the
compiler's constraints match §17.1's hand translation, how accepted
constraints justify compilation and split selection, compiler
integration. Not authorized: adopting P9s or its boundary as policy,
compiler changes.

---

# Waxwing / record composition foundation: K7 and K8 proved (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). Proved:
P9s soundness, the verified checker, no loss against `Accepts` (K7),
and that `Accepts` refuses the valid `split` (K8). No compiler code
changed. Task 7 stays checkpointed (`r005b-task7-wip`). The author
notes the website fix remains paused (superseded: complete, see above).

**Read.** Dossier §16.5; research/composition-proofs/README.md.

**Next, needs the author:** review of this milestone. Open as separate
decisions: which valid signatures P9s leaves Unresolved, whether source
produces the intended constraints, how accepted constraints justify
compilation and split selection, compiler integration. Not authorized:
adopting P9s or its boundary as language policy, compiler changes.

---

# Waxwing / record composition foundation: K7 statements (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). Checker
milestone accepted. No compiler code changed. Task 7 stays
checkpointed (`r005b-task7-wip`).

**Read.** Dossier §16 (K7 statements, optional K8, restrictions table,
adversarial review).

**Next, needs the author:** §16.4: approve K7a-K7c, the lifting lemma
and K7; whether K8 (`¬ Accepts splitSig`) joins; the file plan. Then
Lean. Not authorized: proofs before approval, adopting P9s, compiler
changes.

---

# Waxwing / record composition foundation: verified certificate checker (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). P9s
soundness accepted; the certificate checker (K1-K6) proved, for review.
No compiler code changed. Task 7 stays checkpointed
(`r005b-task7-wip`).

**Read.** Dossier §15.7-15.8; research/composition-proofs/README.md
(Sig/ rows); sig-oracle/README.md (export-lean.mjs).

**Next, needs the author:** review of the checker milestone. Open as
separate decisions: K7, certificate search, completeness, Unresolved
policy, source-to-constraint translation, compiler integration. Not
authorized: adopting P9s, compiler changes.

---

# Waxwing / record composition foundation: certificate checker statements (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). P9s
soundness (`s1`, `s1_fin`) accepted; P9s not adopted. No compiler code
changed. Task 7 stays checkpointed (`r005b-task7-wip`).

**Read.** Dossier §14.8 (end: acceptance) and §15 (checker statements,
restrictions table, adversarial review).

**Next, needs the author:** approval or amendment of §15.6 (K1-K6 and
§15.2's definitions; whether K7 joins the milestone; the `DecidableEq`
assumptions). Then Lean: Sig/Syntactic, Check, Patterns,
CheckExamples. Not authorized: proofs before approval, adopting P9s,
compiler changes.

---

# Waxwing / record composition foundation: P9s soundness proved (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). No
compiler code changed in this thread; Task 7 stays checkpointed
(`r005b-task7-wip`). Verify last run before this thread.

**Read.** Dossier §14.8 (approval, the amendments found while proving,
the Lean table, deliberate checks); research/composition-proofs/
README.md (Sig/ rows).

**Next, needs the author:** review of the milestone, in particular the
weakened premises (W1, W2 dropped; W3 only through D1). Open as
separate decisions: completeness (Q1-Q3, `split`), certificate search
and an executable certificate format, policy for Unresolved
signatures, compiler integration. Not authorized: adopting P9s in the
compiler, CR.

---

# Waxwing / record composition foundation: P9s soundness statements (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). No
compiler code changed in this thread; Task 7 stays checkpointed
(`r005b-task7-wip`). Verify last run before this thread.

**Read, in order.** As in the entry below, then dossier §13.9 (the
author's review of §13.8: two tracks, Q1-Q3, the BAPA translation and
the finite-rows finding) and §14 (P9s soundness statements, the
restrictions table, the claim-level check, the adversarial review);
sig-oracle/README.md "Checking the interpretation".

**Next, needs the author:** approval or amendment of §14.7's four
points (the statements; the rest encoding flagged under ADR 014;
S1-fin vs S1 as the target and whether `Valid` moves to finite rows;
the Lean file plan). Then, if approved, Lean proofs of L1-L4, S1.
Not authorized: proofs before that approval, adopting P9s, CR,
compiler changes.

---

# Waxwing / record composition foundation: C9 under review (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed), last commit
2bd2aec. No compiler code changed in this thread; Task 7 stays
checkpointed (`r005b-task7-wip`). Verify last run before this thread.

**Read, in order.**
1. docs/plans/2026-10-20-composition-foundation-assessment.md (why:
   systems surveyed; Wand is the leading candidate, §4.11; decision 1).
2. docs/plans/2026-10-20-record-composition-dossier.md (the work):
   §2 verdicts; §§9-12 proved milestones (Lean): elementary claims,
   substitution and binding equations, finite reduction R1/R2, the
   closed-problem decider and `decideCall_correct` (call-site
   satisfiability decidable); §13 C9 signature checking, statements
   first; §13.7 P9's completeness refuted (`split`, `recSig`),
   restrictions table, P9 reclassified as candidate sound and
   incomplete (P9s); §13.8 bounded ∀∃ oracle and BAPA reading.
3. research/composition-proofs/README.md (Lean 4.35, `lake build`;
   no `sorry`); research/composition-assessment/sig-oracle/README.md;
   research/composition-assessment/bapa/README.md.
4. docs/engineering.md "Adversarial review of proposed procedures"
   (the author's convention: restrictions table, separate soundness and
   completeness passes, claim-level oracles, adversarial reviewers).

**How the author works here.** Reviews arrive pasted (often from
another model); each phase is authorized explicitly (statements first;
proofs only after approval; no compiler change until a dossier is
adopted). Labels: published / derived / checked / unresolved.

**Next, needs the author:** review of §13.8. Open questions listed
there: whether emptiness per region suffices for Waxwing's positive
atoms; whether flexible rows need part of a region; how per-label field
types are quantified and equated. CR is not to be pursued as stated.
Not authorized: proofs of CR, adopting P9s, compiler changes.

---

# Waxwing / R005 Tranche B: B5 complete, for final acceptance (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). B5 with
decisions 20-23: D4/D6, the field-blame fix, colliding names qualified,
width covering new files, two performance regressions found and fixed;
verify 2366/2366, 59/59, 176; differential 52, every one a placeholder
replaced (docs/progress.md "R005 Tranche B B5: colliding names, width
coverage").

**Next, needs the user:** final acceptance of B5; Task 7 stays blocked
until then. Open: partialFirst's timing bound is missed by the base too
on this machine (BACKLOG T003).

---

# Waxwing / R005 Tranche B: B5 done, for review, unmerged (2026-10-20)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). B5
implemented on top of decisions 20 and 21: D4 and D6 rendered, P2 and P6
removed; verify 2363/2363, 59/59, 174 proofs; differential: 47
differences, every one a placeholder replaced. Evidence and seven points
for the user in docs/progress.md "R005 Tranche B B5: implementation".

**Next, needs the user's review:** B5, and those seven points (field
type clashes keeping their own text; O1/O2 as H's D6; colliding names;
lambda names and handler positions waiting for Task 7; design-holes'
location under T6; tests written after the code; the machinery added).
Task 7 stays blocked until B5 is reviewed.

---

# Waxwing / R005 Tranche B: B5 started, texts pinned (2026-10-19)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). Hint
wording approved (plan §10 decision 20). B5's first commit pins the
texts: diag-06's amended hint, 13 `render-*` fixtures with 9 annotated
companions, participation-control; test/r005b-fixtures.test.mjs at
`task` 6 is red on 16 fixtures, each on its placeholder (evidence in
docs/progress.md "R005 Tranche B B5").

**Next.** The user's answers on three points in that entry: T6 (D4 at
the argument for a parameter's row; diag-18's approved `p` not met),
`none of` unreachable, `same-name-parts` to Task 7. Then PartOrigin,
Unresolved.purs and Contradicted.purs, R11's tie-break test, the
structural test, P2 and P6 removed, verify, the differential.

---

# Waxwing / R005 Tranche B: B4 done, for review, unmerged (2026-10-19)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). B4 (the end
of a body: H and Unresolved) is done on top of B3 and 2g (decisions 17,
18): code commit 3157b6d; verify 2334/2334, 59/59, 164 proofs; evidence
in docs/progress.md "R005 Tranche B B4". P5 is gone; Unresolved bodies
report P6 and H's refusals P2's text until B5. The three approved
reclassifications and `same` are in test/fixtures.

**Next: B5 is authorized** (decision 19; B4 accepted, its one test gap
closed). Before pinning any new hint wording, bring it back for
approval: a lambda annotation offered only where it can resolve the
constraint; for a call's own rows (O4) the limitation explained, with
no annotation suggested (decisions 17, 19).

The working method and design notes below still apply.

---

# Waxwing / R005 Tranche B: B3 with case 2g, for review, unmerged (2026-10-19)

**State.** Branch `r005b-replan` (UNMERGED; nothing pushed). The user
accepted the B3 follow-up and approved case 2g and keeping O4's
limitation (plan §10 decision 17). 2g is implemented within B3 as
amended the same day: the first form (a missing atom waits) made a
refusal order dependent, so 2g now applies only when the result holds
every label and rigid tail of the right part, and otherwise claims
nothing. Code commit ae295d1; verify 2319/2319, 59/59, 160 proofs;
evidence in docs/progress.md "R005 Tranche B B3: case 2g".

**Next, needs the user's review:** the 2g change (rules file §3a, the
amendment, the evidence with and without H). B4 stays blocked until it
is reviewed. B5 must bring back the exact wording of the two kinds of
hint (a lambda annotation where it helps; for a call's own rows, the
limitation explained) for approval; no new text is approved. O4 is an
accepted limitation; O1-O6 otherwise open.

The working method and design notes in the section below still apply.

---

# Waxwing / R005 Tranche B: B3 and its follow-up for review, unmerged (2026-10-19)

**State.** main is at 1d43341 (the Sym/H research merge); the active
branch is `r005b-replan` (UNMERGED, by the user's choice): the
implementation plan, README draft and prose review, B0's evidence, the
user's B0 decisions (plan §10), B1's behaviour-preserving splits and
B2's removal of the invented machinery (code commit 1bb23ae; verify
2269/2269, 59/59, 151 proofs; differential against d7efc6d: 0 among
sources without Tranche B syntax, 9 Tranche B differences classified in
docs/progress.md "R005 Tranche B B2"). Since B2 only the one-tail rules
decide record rows; any residue with two unknown tails on a side is
placeholder P1 until B3. `r005b-task5` holds the stopped custom-solver
Task 5 WIP (reference only; superseded). Nothing is pushed, ever, unless
the user asks.

**Design (adopted 2026-10-19).** Tranche B (open-row merge) uses
QT-strict + Sym + H + broad 1g: PureScript 0.15.16's `Union` solving
cases (pinned 4c66c05a), symmetric merge (Sym), H as a classification
rule only (no binding/defaulting/acceptance effect), and 1g justified by
the symbolic disjoint union. Order independence is SUPPORTED BY
MEASUREMENT (acceptance, inferred types, verdict kinds), never "proved".
Annotation cost is explicit; some annotations narrow typings (S1, Q1).
Governing docs: docs/adr/014-composition-not-invention.md;
docs/plans/2026-10-19-row-merge-implementation-plan.md (§10 decisions,
ledger, tasks B2-B5, 7-10); docs/plans/2026-10-19-row-merge-readme-draft.md
(final path src/Features/Check/RowMerge/README.md);
docs/plans/2026-10-18-row-merge-qualified-types.md (research record).

**Next, needs the user's review:** the B3 follow-up (code commit
b3ac648; verify 2308/2308, 59/59, 157 proofs; docs/progress.md "R005
Tranche B B3 follow-up") and a decision on
docs/plans/2026-10-19-row-merge-limitations.md (case 2g proposed for
the self-call and forwarding wrappers; O4 kept; D4's hint). B4 (H,
Unresolved, the reclassified fixtures, O1-O6's classes) stays blocked
until B3 is approved.

**Working method the user expects.** A branch per task; the user
authorizes each task and each merge (fast-forward only); the controller
reproduces agents' key evidence before relaying it and reports
corrections plainly; Sonnet for mechanical work, Opus for solver/design;
estimates are not budgets; evidence rules in docs/engineering.md
(claims backed by checks, three-way results, result boundary
classification, prose review with humanizer and Garner for READMEs).
The untracked `.agents/skills/humanizer` and `.claude/skills/humanizer`
are the user's installation: leave them alone.

---

# Waxwing / evening queue done (2026-10-17)

Merged into main by fast-forward overnight (nothing pushed; each with a
green `npm run verify` and the controller's review): R005 Tranche A
(extension, `without`, rest binders, written lacks, `{}`), R013
(records-heavy chains: 2,000 declarations 7.5 s to 0.18 s), hygiene
F007, F006 and A005, T002 (per-process go-batch directories) and R011
(only used record layouts are emitted; records.go loses three unused
structs). Latest verify: 2120/2120, 59/59, 142 proofs.

Waiting for the user, all written unattended and marked Proposed:
- R005 Tranche B: draft 2 of the algorithm
  (docs/plans/2026-10-16-open-row-merge-design.md) after an adversarial
  review (docs/plans/2026-10-16-open-row-merge-review.md); open
  questions in its §14 (implied vs written `disjoint`, completeness,
  tail order, texts, a precedence rule that would change some Tranche A
  notes).
- T013: verify profile (docs/plans/2026-10-17-verify-profile.md);
  regression proofs are 85% of 21.5 min; proposals (prebuilt output
  plus incremental compile per proof; parallel workers) need approval.

No provisional texts or decisions were adopted. Then: INF001 and C001.

---

# Waxwing / R005 Tranche A merged; evening queue running (2026-10-16)

R005 Tranche A was fast-forwarded into main at fedb8ff (branch deleted,
nothing pushed). The Tranche B algorithm draft,
docs/plans/2026-10-16-open-row-merge-design.md, was written unattended
and awaits the user's review (open: how complete the deferred-equation
solver should be; whether `{ ...r, ...s }` in a signature implies
`r disjoint s`). The evening queue continues: R013, A005, F006, F007,
then a verify phase profile (docs/progress.md "Unattended evening
queue").

---

# Waxwing / R005 Tranche A done on branch `record-extension` (2026-10-16, merged since)

R005 Tranche A (extension, `without`, rest binders, written lacks, `{}`)
is complete on branch `record-extension` (Tasks 1-3; nothing pushed or
merged). Gates: `npm run verify` exit 0 (2103/2103, 59/59, 142 regression
proofs); the reference interpreter agrees with Go on 200/200 generated
programs; the differential against main shows 371 differences, all in the
parse phase: sources using the new syntax or the four new reserved words
(`where lacks without disjoint`). Evidence in docs/progress.md "R005 Task
3" and .build/evidence/r005-t3-*.log. Next: the controller's review and
fast-forward into main (no merge commits); Tranche B (open-row merge,
`disjoint`) needs its algorithm pass before planning; then the INF001
design and C001. No provisional choice is waiting for approval.

---

# Waxwing / R004 merged into main (2026-10-16)

R004 (record patterns) was fast-forwarded into main at 2ca49ab on
2026-10-16; branch `record-patterns` deleted; nothing pushed. R005's
design is drafted (docs/plans/2026-10-16-record-extension-design.md)
(draft 2): Tranche A (extension, written lacks, removal, empty
records) is approved and planned (docs/plans/2026-10-16-record-
extension-plan.md, 3 tasks, all texts approved); Tranche B (open-row
merge) needs an algorithm pass. Then the INF001 design and C001.
Alongside: a phase profile of `npm run verify`.

---

# Waxwing / R004 done on branch `record-patterns` (2026-10-16, merged since)

R004 (record patterns) is complete on branch `record-patterns` (four
commits for Task 4 on top of Tasks 1-3; nothing pushed or merged). Gates:
`npm run verify` exit 0 (1975/1975, 59/59, 134 regression proofs); the
reference interpreter agrees with Go on 200/200 generated programs; the
differential against main shows only `{` in pattern position (before:
E_SYNTAX) and the Task 3 inhabitation change. Evidence in docs/progress.md
"R004 Task 4" and .build/evidence/r004-t4-*.log. Next: the user's decision
to merge by fast-forward (no merge commits); then R005's design
(extension, merge and removal), which would also settle binding the rest
of a record.

---

# Waxwing / R014 merged; R004 design approved (2026-10-16)

R014 was fast-forwarded into main at 955ad33 (branch deleted, nothing
pushed). R004's design, docs/plans/2026-10-16-record-patterns-design.md,
has the user's decisions (2026-10-16): a record pattern names every field
or ends with `...`; fields pun in patterns; the missing-field text and
witness form are approved. The plan,
docs/plans/2026-10-16-record-patterns-plan.md, was revised after the
user's review and regrouped into four tasks (2026-10-16); its open-row
text is approved. Next: Task 1 (parse and resolve) on branch `record-patterns`;
then R005's design.

---

# Waxwing / R014 done on branch `r014` (2026-10-16, merged since)

R014 (written type names looked up through TypeIndices rather than
scanned) is done on branch `r014` from main 41cbbbb: 0 differences
against 41cbbbb over every differential corpus; the 10,000-type chain
about 940 → 577 ms and R013's records-heavy chain at N=1,000 4.1 → 1.7 s
(docs/progress.md "R014"). Nothing is pushed or merged; merge by
fast-forward only.

Next, unchanged: R004 (record patterns) and R005 (extension, merge and
removal), each with a design the user approves first; then the INF001
design and C001 with records of operations. Alongside: a phase profile of
`npm run verify`.

---

# Waxwing / internal-error batch merged into main (2026-10-15)

The internal-error batch was fast-forwarded into main at a1df6fc on
2026-10-15 after a clean verify of that tree (1909/1909, 59/59, 127
proofs); the branch and worktree are deleted, nothing is pushed. FX025
(d0c9f8a), R015 (b07d11f), R016 (3e610b6), R010 (75b2aa3) and R017
(036153b, found while fixing R016: a row read as a type, or a type
variable as a row, in a body), each with tests seen failing first and
regression rows (scripts/regression-ie.mjs), using existing or approved
texts only (docs/progress.md "FX025 and R015", "R016 and R010").

Next, in order: R004 (record patterns) and R005 (extension, merge and
removal), each with a design the user approves first; then the INF001
design and C001 with records of operations. Alongside: a phase profile of
`npm run verify`, R013 and R014.

Setup facts: run `rm -rf output && GOTOOLCHAIN=go1.26.4 npm run verify` in
a worktree (copy .spago and .build/home in); delete .build/regression and
.build/go-cache after a run.

---

# Waxwing / R001 merged into main; internal-error batch next (2026-10-15)

R001 (records, first tranche, with R012 and plan Tasks 13-15) was
fast-forwarded into main at 80b5b53 on 2026-10-15 after a clean final
verify on that tree; the `records` branch and worktree are deleted, and so
are the git-ignored evidence logs and SDD ledger the R001 docs cite under
.build/evidence and .superpowers (the figures are kept in docs/progress.md,
ADR 013 and BACKLOG). The user confirmed FX024's consequence (an
unannotated arrow in a label's argument is `pure`; ADR 010, FX028).
Nothing is pushed.

Next, in order: the internal-error batch on branch `r001-followups`
(FX025, R015, R016, R010: user-reachable E_INTERNAL or misleading
diagnostics, using existing or approved texts); then R004 (record
patterns) and R005 (extension, merge and removal), each with a design the
user approves first; then the INF001 design and C001 with records of
operations. Alongside: a phase profile of `npm run verify`, R013 and R014.

The section below is the pre-merge state, kept as history.

---

# Waxwing / R001 records first tranche and final fix wave done on branch `records`; awaiting merge decision (2026-10-15)

R001's first tranche (records, BACKLOG R001) is complete on branch
`records` (worktree .worktrees/records, from main de96a15): Tasks 1-11 of
docs/plans/2026-10-14-records-plan.md, ADR 013 (docs/adr/013-records.md),
the Records section of docs/language.md, examples/records.wxw with
bootstrap/records.go, and the "R001" entries in docs/progress.md. The
whole-branch review's fix wave (docs/progress.md "R001 final fix wave")
fixed C1 (types written in a body are held to the signature's lacks sets;
E_TYPE `r may already have field a`, approved 2026-10-15) and FX024 (a
label's arguments have no ambient row), and filed R012 and E019. R012
(concrete record-row arguments, plan Task 12) is done, and plan Task 13
fixed the pre-merge evidence (T012 done, FX024's shared `...e` tests,
BACKLOG E020 and FX025-FX028). Nothing is pushed or merged. Next: the
user's merge decision, by fast-forward only (no merge commits). Ledger and
reports: .superpowers/sdd/2026-10-14-records-plan/ (final-fix-report.md
for the wave).

Open items from R001: fast-follows R004 (record patterns) and R005
(extension, merge and removal with written lacks constraints); later R006
(polymorphic fields), R007 (punning), R008 (type aliases), R009
(record-row parameters of effects); found during the tranche R010 (the
instantiation rule misses record rows; growth is caught only by the 10,000
limit), R011 (unused tail structs), E018 (lambda missing-field
diagnostic), E019 (lacks-failure wording; needs approval), T011 (record
corpus gaps, now also lambda annotations over open tails and handler type
arguments), and an I001 note (nil field access). FX024's fix makes an
unannotated arrow in a label's argument `pure`, so raising an ambient
callback in a payload is now rejected; confirm that consequence with the
user (ADR 010). G002 is unchanged at 259; G006 gained a reproduction; T007
has the harvest-run timing figures. After R001: the INF001 design, and
C001 with records of operations.

Setup facts: run `rm -rf output && GOTOOLCHAIN=go1.26.4 npm run verify` in
the worktree; `node scripts/width.mjs` checks git-tracked files only, so
run it after `git add`. Delete .build/regression and .build/go-cache after
a verify run; agent copies for mutant proofs and differentials exclude
.build and are deleted.

Older sections below are history.

---

# Waxwing / FX020 merged into main; housekeeping; R001 next (2026-10-14)

FX020 (effect operation namespaces, BACKLOG FX020) was merged into main by
fast-forward on 2026-10-14 (c374b40). Its worktree and branch are removed.
Evidence logs are kept under .build/fx020-evidence/ (gitignored) in the main
checkout. The SDD ledger is gone; its rulings are summarised in
docs/progress.md "FX020" and ADR 012 (docs/adr/012-effect-namespaces.md).
The 80-column width gate (cd4a862) and IDE001 stage 1 (b2be43f..3f1b564) are
already on main.

Housekeeping (branch `housekeeping`, not merged): the VS Code grammar follows
FX020. `fail` is no longer a contextual keyword, `Effect.op` is highlighted,
and `as` aliases and import lists in a signature row are scoped; fixture
editors/vscode/fixtures/effect-namespaces.wxw, README "What is highlighted".

Next: R001 (records) design, jointly with C001 (`r.field` coexists with
`Effect.op` because qualifiers are uppercase), then the INF001 design.

Open items from FX020: FX021 (an import from an unreachable duplicate label
silently binds the first); the INF001 requirement (a way to alias or import
without writing the whole inferred row); `print` and `show` stay
compiler-provided until C001; G002 margin is 259 against the limit 256;
G006 stack flake; T007 timing figures.

Setup facts: run `rm -rf output && GOTOOLCHAIN=go1.26.4 npm run verify` in the
worktree; `node scripts/width.mjs` checks git-tracked files only, so run it
after `git add`. The regression runner leaves about 2 GB under
.build/regression; delete it after a run. The grammar snapshot check is
opt-in (editors/vscode/README.md).

Older sections below are history.

---

# Waxwing / Text v1 done on branch `text`; review done (with fixes), merged into main 2026-10-13 (2026-10-13)

Text v1 (BACKLOG D001, first tranche) is implemented on branch `text` (worktree
`.worktrees/text`, rebased onto main 0b1f850): Tasks 1-9 of
docs/plans/2026-10-13-text-plan.md, ADR 011 (docs/adr/011-text.md), the Text
section of docs/language.md, examples/text.wxw with bootstrap/text.go, and
the Text entry in docs/progress.md. Nothing is pushed or merged.

Order from here:
1. Text is merged into main (2026-10-13) after the whole-branch review.
2. Phase 2 of the 80-column sweep (scripts/width.mjs): the text-touched files
   that phase 1 left (about 98 lines over 80 across 468 files at the end of
   Task 9, in docs/engineering.md, scripts/structure.mjs and several tests).
   The width.mjs argv guard and the fence toggle for mixed fence characters
   are phase-2 items.
3. IDE001 waits to be rebased onto main after Text merges.
4. FX020 (effect operation namespaces; at the time, the spec awaited the
   user's review) was next after that, then R001. FX020 has since been
   implemented; see the top section.

Open items from Text: `show` is compiler-provided until C001 (ADR 011);
user Console handlers are still uninhabited (BACKLOG D001); Text operations
are STD001; a flat chain of 130 `++` operands is E_NESTING until O001.

Setup facts: run `rm -rf output && GOTOOLCHAIN=go1.26.4 npm run verify` in the
worktree; the regression runner leaves about 2 GB under .build/regression,
delete it after a run. Agent copies for mutant proofs and differentials
exclude .build and are deleted.

# Waxwing / FX001 Tasks 1-12 reviewed; awaiting merge decision (2026-10-12)

FX001 Tasks 1-12 are complete on branch fx001-finish (worktree
`.worktrees/fx001-finish`). The whole-branch review (Opus) answered "with
fixes" (no Critical); its fixes are in e53cab9 and passed a scoped
re-review. Nothing is pushed from the branch. Task 11 added the
acceptance scenario (examples/services.wxw) and scale tests; Task 12 added
fifteen regression rows (81 proofs in verify), ADR 010
(docs/adr/010-effects.md), the language Effects section (docs/language.md)
and the documentation updates (docs/progress.md, "FX001 Task 12"). Ledger:
docs/sdd/2026-10-09-effects-plan/progress.md ("FX001 Tasks 11-12").
Evidence logs are in the worktree's .build/ (final-fix-verify.log: exit 0,
1252/1252 parallel, 53/53 serial, 81 proofs).

Next: the user's decision on merging fx001-finish into main.

FX018 (callback-row diagnostics under `with`/`handle` and in argument
passing) is done on branch fx018 from 0a23784; not pushed or merged
(docs/progress.md, "FX018").

FX017 (callback-row diagnostic) is done on branch fx017, a diagnostic-only
change from 3ff0538: `q must allow every effect of a (L + M), but its row
is L; ...` with notes at both written rows (docs/progress.md, "FX017").
Not pushed or merged; it touches the same tree as fx001-finish, so merge it
after the fx001-finish decision. Open question left with FX007: whether a
callback's row should be subsumed by its caller's.

Open BACKLOG items after FX001: FX002 (concurrency, builds on CF001), FX003
(local state, recording fakes), FX005 (`ctx` elimination, cached lookup),
FX006 (general resume), FX007 (relax strict `defer`; `nofail ...e`), FX010,
FX011, FX012, FX013-FX016 (FX008 limitations: L1 with P5, L4, L6, handler
through a generic function), T009, T010, D002, E013, FN006 items (1) (a
`make()(x)` oracle row) and (2), plus the notes added to D001, R001, STD001,
PKG001, I001 and CF001. INF001 stays the next language milestone after
FX001 merges. FX008 is merged into main and pushed (2026-10-12).

Size notes: Subst.purs 245 lines, Domain/Type.purs 250 (no headroom),
Format/Diagnostic.purs near the limit. Agent copies for mutant proofs
exclude .build and are deleted; the regression runner leaves about 2 GB
under .build/regression, delete it after a run.

Setup facts: run `rm -rf output && GOTOOLCHAIN=go1.26.4 npm run verify` in
the worktree; .spago and .build/home were copied in.

# Waxwing / FX008 merged into main; FX001 Tasks 11-12 next (2026-10-12)

Future milestone INF001 was defined at the user's request on 2026-10-11:
[automatic requirement and error composition](plans/2026-10-11-requirement-and-error-inference-milestone.md).
Includes setup/assembly errors and business-logic errors, automatic named
function channels, partial provision and recovery. Requirements brief only;
independent and adversarial review complete.
Ledger: `docs/sdd/2026-10-11-inference-milestone/progress.md`. Finish active
FX008/FX001 work before its language design and plan.

FX008 (type-level tracking of handlers that may fail; `nofail` and
`nofail(k)` marks; the mark check makes `defer` sound) is complete:
Tasks 1-12 of docs/plans/2026-10-10-abort-tracking-plan.md, T008 (linear
settling) and the whole-branch review with its fixes
(docs/sdd/2026-10-09-effects-plan/review-fx008-branch-result.md). Merged
from fx008-impl into fx008 (dd1efd6), with main's INF001 docs merged in
(1331ae4), then main fast-forwarded and pushed with the user's approval
(2026-10-12). The worktree's evidence logs are kept in the main checkout
under .build/fx008-impl-evidence/ (gitignored); docs/progress.md cites
them as "in the worktree".

Next: FX001 Task 11 (amended for `nofail`) and Task 12 (ADR 010, language
Effects section, regression-fx rows; see docs/plans/2026-10-09-effects-plan.md).
Open FX008 follow-ups in BACKLOG: FX010 (narrowed), FX013-FX016
(limitations), T009 (remaining alias shapes and accepted constant
factors), T010 (`nofail(k)` generator shape), D002, E013.

Size notes: Subst.purs 245 lines, Domain/Type.purs 250 (no headroom).
Agent copies for mutant proofs exclude .build and are deleted.

Execution: subagent-driven, as the user directed (2026-10-10). Sonnet
implements each task, and Opus reviews each. Escalate to Opus on a
genuine ambiguity, a gate failure, or a second failed review.

Stop conditions still in force:
- any probe change the gate table does not list (stop and report);
- the first observed text of a pattern-gated probe (report to the user
  before pinning);
- user-facing text changes outside the approved P10 texts.

Setup facts:
- run `rm -rf output && GOTOOLCHAIN=go1.26.4 npm run verify` in the
  worktree;
- .spago and .build/home were copied in;
- baseline for comparisons: `node scripts/differential.mjs --baseline
  <build of the previous task's commit>`.

Open BACKLOG items from this session: FX010, FX011, FX012, E012, G004,
T008. FX009 is fixed and merged.

# Waxwing / FX001: Task 10 done; FX008 design next (2026-10-10)

Branch claude/vibrant-cerf-3km61i = main (PR Ethan826/waxwing#1, Tasks 1-9)
+ Task 10 (reference interpreter, generator, 500-program differential
corpus with 0 differences; test-side only) + docs. FX001 Tasks 1-10 are
complete and reviewed; Tasks 11-12 are amended in the plan (rulings
R1-R12) and not started. Work continues on the user's machine.

Next, before Tasks 11-12: FX008 (BACKLOG), a soundness hole in the strict
`defer must not fail` rule. Cleanup may perform an operation whose handler
clause fails — the handler may be installed by a caller in another
function — so a typed abort can end a cleanup (pinned in
test/fx-oracle.test.mjs). User decisions 2026-10-10: do not weaken the
language's structure or design (no runtime delivery or conversion of such
aborts); fix by type-level tracking: performing L under a handler whose
clauses may fail may abort, carried through rows and across calls. Write a
design note (spec §2/§3 change), get it reviewed, decide with the user,
then implement test-first; afterwards lift Task 10's generator restriction
(fail-free random clauses).

Awaiting the user's review:
- CF001 concurrency foundations, docs/plans/2026-10-09-concurrency-
  foundations-design.md: recommended fork-join subset (`par let`),
  R0 "performs no X" rule, task-boundary rules, failure selection, discard
  contract, and the 2026-10-10 operational addendum (§8A: supervision vs
  structured concurrency, defect boundaries, state ownership, overload,
  observability, host boundaries, tooling) with decisions O-1..O-7. Four
  Opus review rounds plus addendum reviews; not authorized for
  implementation.
- BK001 Go backend maintainability, docs/plans/2026-10-10-backend-syntax-
  proposal.md: Tier 1 (total plan records, Signature/Callee by call kind,
  Go-correct quoting, Lines/Inline helpers) after FX001; migration steps
  0, 1, 6 before FX005/FX002 lowering. Not authorized.
- FX007: strict `defer must not fail` (adopted 2026-10-09; bracket idiom
  needs `with pure` callbacks) vs a future lacks-Fail constraint.
- Task 12 ADR 010 wording additions from CF001 §10/§8A (cause kinds an
  open set; report and exit 1 are main's root policy; Go fatal errors are
  Go's behaviour, not a Waxwing guarantee; `cleanup failed:` means a cause
  raised by cleanup).

Execution: superpowers subagent-driven-development (skills linked under
.claude/skills): Sonnet implementers, Opus reviews; Haiku/Sonnet for
mechanical edits and small re-reviews. Ledger and every brief/report/review
are snapshotted in docs/sdd/2026-10-09-effects-plan/ (the live workspace
.superpowers/sdd/ is git-ignored).

Cloud environment notes: run `NODE_USE_ENV_PROXY=1 npm run build` once to
fill .spago (not during verify). Use `GOTOOLCHAIN=go1.26.4`. On this
container fixed timing bounds fail at unchanged baselines (BACKLOG T007,
T004); per ruling R1 a verify passes when only those fail and
`node scripts/regression.mjs` exits 0. Never relax a bound. The container
restarted twice during this session; work in flight was recovered or
re-dispatched.

# FN001 merged into main

Workspace: /Users/ethan/Desktop/gofuncyourself, branch main (FN001 merged
2026-10-09 and pushed to origin/main; P001 at dcb40fb). Read AGENTS.md,
README.md, docs/adr/008-functions.md (FN001), ADRs 001-007,
docs/plans/bootstrap.md, docs/progress.md, docs/findings.md,
docs/engineering.md and BACKLOG.md. The uncommitted .vscode/settings.json
change predates this work.

State: first-class functions, lambdas, closures, staged partial and
over-application and `|>` are implemented (ADR 008; design and plan
docs/plans/2026-10-08-functions-{design,plan}.md). `rm -rf output && npm
run verify` exits 0 on the merged tree: 541 parallel tests, 12 serial
tests (`test/*.serial.test.mjs`), twenty-two regression proofs
(.build/fn001-merge-verify.log). Tools: scripts/differential.mjs
(compare two compiler builds), scripts/fn-milestone.mjs (20,000-parameter
tier, not in verify), scripts/ladder-profile.mjs, scripts/stage-probe.mjs,
`node scripts/regression.mjs name…`.

Update 2026-10-09: the user chose FX001. Its written spec,
docs/plans/2026-10-09-effects-design.md, was settled section by section
with the user; the whole-spec review is applied (fd625a4) and §6
diagnostic quality was added at the user's request (provenance, row
difference first, origin/boundary/path notes, distinguished missing-
handler, same-key mismatch and callback-purity errors, bounded
abbreviation, regression cases; PureScript research cases in LA001).
The spec is approved; the implementation plan
docs/plans/2026-10-09-effects-plan.md (12 tasks) was revised after the
user's review and execution is authorized: subagent-driven (fresh
implementer and reviewer per task, whole-branch review), branch fx001 in
.worktrees/fx001; stop and report if Task 1 rejects a runtime shape.

Earlier next steps (before FX001 was chosen): none authorized. Candidates, for
the user to choose: C001
and R001 (review jointly; decide whether instances are ordinary records),
FX001, FN001 follow-ups FN002-FN006, and the open timing/scale items
T002-T005, G002, G003.

Long-term discussion is recorded in plans/2026-10-08-language-direction.md:
row/service architecture, explicit effects design (FX001), inspectable
lowered IR (L001), and future target evaluation (J001). These do not
authorize new implementation.

The same direction document records proposed `do` notation under FX001:
bind/lambda elaboration, result bindings and discarded results, final
computation, deferred execution, and inferred service/error requirements.
Syntax, bind/pure selection and monadic versus algebraic effects remain
open; this records discussion without authorizing implementation.

Further discussion favors evaluating Koka-inspired direct-style effects
and familiar `+`/named spread notation (`Log + ...effects`). See the
direction document's open-row section for inference and proposed implicit
universal quantification. Explicit effect-row constraint syntax is a
future feature outside initial FX001; keep record-row constraints separate.

Language-direction now also captures MileAhead's open error-row pattern
from read-only ../trailmapper: family rows compose without wrappers, stay
open until handling, and wrap only to add context. Candidate Waxwing error
sums hide `Variant`/injection plumbing. FX001/R001 must resolve the open
error-sum need against R001's deferred general variants before changing scope.

STD001 records the user's common-FP-helper requirement and approachable
naming direction, informed by Rust. Read
docs/plans/2026-10-08-standard-library-direction.md: inventory, candidate
names (getOrElse, mapOrElse, matchWith, joinWith), eager/lazy distinctions,
coverage acceptance and staged prerequisites. No helpers added to FN001.
User clarification: naming convenience must preserve lawful HKT-based
generic contracts. bimap works for any Bifunctor; optional values and
fixed-error Result share Functor/Applicative/Monad APIs. Read STD001's
generic-rigor section for constructor kinds, instance/evidence design,
user-defined-instance acceptance and law/coherence properties.

LA001 now plans the broader cross-language audit, beyond STD001's helper
coverage. Read docs/plans/2026-10-08-language-audit-plan.md: twelve required
references, source/version/section ledger, comparative briefs, feature and
interaction matrix, practical scenarios and independent review. Feed it
into upcoming type/row/effect designs without interrupting FN001; existing
advanced-feature deferrals remain. Source entry points checked, audit not run.

Tooling direction is recorded in plans/2026-10-08-tooling-direction.md:
IDE001 highlighting/editor support, DOC001 first-class doctests, PBT001
language-user generators/shrinking/replay and law suites, AI001 versioned
LLM skills/discovery, and exploratory LIT001 literate capabilities. Feed
these into LA001 and focused subsystem designs; no tooling implementation
is authorized or added to FN001. Existing compiler properties do not
complete PBT001. Preserve the tentative status of literate capabilities.
PKG001 extends that direction with portable Waxwing libraries, host FFI,
service implementations/fakes and package management over both Waxwing and
host dependencies. Review exports, source/type identity, target/runtime
support, manifests/locks and host resolver integration with M001/I001/FX001.
Effect Platform is conceptual influence; no package manager, ABI or provider
mechanism is selected and no publication is authorized.

Open items: E002 remainder, E006-E011 (P001 follow-ups: stack margin,
exponential type size, Expand keys, lowercase-type hint, mismatch `_`,
near-limit elision), F001-F003, F005-F007, E001, E003, E004, O001, H001,
A002, A004, A005; design follow-ups FX001, L001, J001 and D001.
