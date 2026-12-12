# Effect-lift roadmap and step 0A measurements

**Status:** draft plan; not approved. The owner ruled A1 (record dossier
§18.205) and will rule on the decisions below in a later sitting. Counts in the
roadmap sections are superseded by the step 0A measurements at the end.

**Source:** a read-only planning agent (Fable), 2026-12-11, with interim
sections recorded by the coordinator; step 0A by a measuring agent in a
temporary worktree, removed afterwards.

## Section 1: premise correction and order of work

0. Premise correction (read): "handler row and mark recording is specified
but unbuilt" is stale (r0-amin-statements.md:436-438, copied into
replacement-losses.md:128-130 and census-analysis.md:92,194,227). Recording
landed 2026-10-26 (ca3388db): Generate/Owned.purs (result-handler and
annotation clause rows, H′ included); Domain/Recorded/Effect.purs
(instances, annotations, nodes, HandlerLit/Install/Defer/Entry/FailConcrete);
Generate/Effect.purs:75-190 records HandlerLit, Install, InstallR,
AtInstalledC and still emits `Outside HandlerType`; read-back and validator
run on them (honest pin 2806/2824). A marker today = a missing exemption:
decide rule 1 (Decide/Reason.purs `ordinary`) blocks Solved on every
`outside` kind; no per-kind argument written/ruled (R0 plan G-exempt gates
:408, :434). So the lift is mostly a trust program shaped like Scope A, not
a build program. New building only for UnframedInstall and ForcedTail.
Inference: the 2026-11-12 marker-suppression measurement still holds post
Scope A (confirm in step 0).

1. Cause sets of the 136 (fixture `blockers[].reason`, jq):
33 H; 20 H+E; 16 H+F+D; 15 F; 12 H+D; 8 D; 4 H+F; 3 E; 2 all four;
1 H+F+E (=114); 8 with UnframedInstall; 4 with ForcedTail; 2 DataApplication
+ effect; 8 no effect cause.
(H HandlerType, E EffectArgument, F FailFamily, D Deferred)

Tranches (one marker narrowing each, own gate and verify), after one shared
statements round:
T1 Deferred + FailFamily (no user handler): 23 → 136→113
T2 HandlerType: 65 → 113→48
T3 EffectArgument: 26 → 48→22
T4 UnframedInstall: 8 → 22→14
T5 ForcedTail: 4 → 14→10 (rest: 8 non-effect + 2 DataApplication)
Why: T1 least exposed, needs no handler bridges, proves gate machinery;
T2 unlocks most and everything later depends on it; T3 mostly needs H and
carries an erased-rows policy question; T4/T5 only new design, few programs,
T5 waits on H′. Rejected: handler-types-first (first landing waits on all
of stage 4); all four in one tranche (one failed bridge holds all;
unreviewable movement list); cut by recording mechanism (recording exists).

## Section 2: each step (sizes are estimates by analogy)
Scope A measured: bounded proof 0.9M; review+proposal 0.35M; Stage 0 0.72M;
implementation authorized 1.2-2.2M; seven verify runs; ~2.0M + impl for 116.

Step 0 (no src change, 0.3-0.6M): (a) rerun marker-suppression on today's
source for {D,F}, {D,F,H}, all four, isolated copy; (b) from shadow dumps,
whether the validator already accepts each blocker declaration's honest
package (Decide.purs `gated` runs strategies anyway); (c) H4 polarity count
per tranche; (d) boundary counts (records in Fail payloads/effect args;
requirement atoms over handler types); (e) stage 1 accept minimums + four
src mutants (F1). Docs: fix stale "unbuilt" lines and BACKLOG R0 row.

Step 1 (0.8-1.4M): one effect-exemption statements round (like §18.190-192),
all four markers, tranches land separately. No new published mechanism;
indexes L05 Fig.1, BPPS18 Fig.4, L17 [OPEN]/[APP]. Invented, already recorded
(effects dossier §9): directional mark edges, bare C, rule J, forcing,
Fail head-keying. Adversarial review required. Rulings: G-exempt (policy)
per kind; assurance level.

Proof lane: stage 3 (0.5-0.9M); stage 4 fixes + approval + Lean + three
differentials (1.2-2.2M); stage 2 (needs computable leastTerms, 0.4-0.8M);
H′ statements then proof/refutation; negative-control generator (T010,
0.3-0.6M, only item bearing on users today).

T1 Deferred+FailFamily (23; 0.8-1.4M + verify): narrow markers
(Generate/Block.purs:130, Failure.purs:80,162); extend Strategy/Exposed.purs.
Boundary: no handler literal/with/handler type in declaration or
instantiated callees; Fail payload heads concrete; no records in payloads
(X6). Needs stage 1 + 0(e), stage 3 (settle, erase), B3a-c, B1, B4. Not
B2, H3b′, stage 2, H′. Rulings: C6; record payloads; exemption policy.

T2 HandlerType (65; 2.0-3.5M, largest): handler heads as free constructors
on the record side (Atom.purs:105 already erases to App (HandlerHead e)
args; extend Lean Composition/App and Features.Check.Admitted: injective
nominal head, always a holder); narrow markers (Generate/Node.purs:162,
Effect.purs:109,148) + exposure. Composes Scope A's free-constructor model
(Birkhoff 1935) and D1-D4, K3, F1, R2-R6, H1-H3b. Needs all stage 3; B2,
H3b′, B3d; H4 count. Not H′, not stage 2. Rulings: exemption policy;
handler heads as holders; non-source-only holes if H4 finds them.

T3 EffectArgument (26; 0.8-1.5M): narrow marker (Generate/Perform.purs:123);
boundary: no record type, no flexible variable after substitution. Composes
L05 scoped labels (l05.txt:185-191), D3, K1, K2, R1-W. Needs T2's set +
widened stage 1 grammar (N4, N5). Rulings: erased-rows policy
(r0-erased-rows.md §7.1 item 2).

T4 UnframedInstall (8; 1.5-3.0M): new recording — fresh ambient-row
variable for the body + one deferred equality obligation judged after the
package (Generate/Effect.purs:162-190). Composes constraint-based inference's
fresh variable with deferred equality (Pottier & Rémy 2005, no local copy).
Flag: new obligation kind needs statements, restrictions table,
differential. Alternative: require an annotation (changes 8 programs'
source; A1 forbids). Ruling: lift hard-blocker D11 (A2 spec §12; §18.139).

T5 ForcedTail (4; 1.2-2.5M if static statement holds, else unknown): E4′
from "always force C tail to R's tail" to checking the tail as recorded
under H′ (Owned.purs:56); Forced.purs, record check 2, forcing bridges
change. Invented (nothing published covers H′ or rule J). H′ must be stated
and proved; if only a dynamic statement is honest, needs a small
operational model first (X4). Rulings: H′ statements; reconsider E4′.

Total estimate: 10-18M tokens, 5 landed verifies, vs Scope A ~3.5-4.5M.

## Section 3: critical path, gates, risks

Critical path: stage 4 statements fixed+approved → stage 3 → B3a-c → B2,
H3b′, B3d → T2 → T3. T1 on a shorter chain (stage 3 settle/erase → B3a-c →
B1, B4 → T1), lands while B2 is proved. Parallel from day one: step 0,
step 1, stage 3, negative-control generator, H′ statements draft, T4 design.
One verify at a time; tranche landings serial.
Stage order: {stage 3 ∥ H4 count} → stage 4 → stage 2. H4's count first
(no Lean; extends test/r0-t2-honest.serial.test.mjs; can change B3d/H3b′/H4).
Stage 2 not a gate for counting in shadow (inference): validator solves no
marks (Validate.purs:79-89); PathOK/leastTerms matter before live
replacement (acceptance beyond the corpus).

Gates per tranche (fixture test/fixtures/r0/effect-lift-<tranche>.json +
serial test). "Counts in shadow" = decide Solved on a certifyPackage
certificate from a validated package, no marker, no exposed kind. Asserts:
1 exact recovery list, lost count 113/48/22/14/10; 2 exact declaration
movement list, separate (as §18.198); 3 zero "today refuses, new Solved"
over the corpus; 4 negative control with minimums (refused fx008 probes,
nine FX033 programs, ≥N generated failing programs per shape) not Solved
(new; evidence-map gap 4); 5 newly Solved validate = validated, honest pin
floor rises by exactly the moved count; 6 restored defects per obligation
family (drop in generation; weaken validator) + one row per excluded shape;
7 Lean: accept-count minimums for the tranche's units + gate digest
compared by drift test (gap 8); 8 comparison and perf records on final
source + full verify. Activation gate reads criterion 2 from the loss
fixture.

Kill criteria: Step 0 — second blocker under suppression → re-plan; a
blocker declaration's honest package refused → own investigation. Step 1 —
an exemption needs a dynamic claim → owner on decision 4. Stage 3 —
mismatch → J1, J5 suspended. Stage 4 — B2/B3 false after fixes, or H4 finds
uncovered non-source holes in handler programs → T2 back to statements (T1
unaffected if source-only). T1 — extra Solved outside lists → ruling;
record payloads exclude more than a handful → model records first (X6); C6
against widening → refuse hole-headed payloads. T2 — handler heads can't be
free constructors (erased rows) → erased-rows policy; bound-hole recoveries
fall under the ambiguity hold (inference: will happen); validator CPU past
budget (already ×2.07). T3 — most of 26 carry record/variable args → extend
model first. T4 — frame equation needs the label before the body is
recorded, or unread-frame terms change existing packages → redesign or
per-program to owner. T5 — H′ refuted or no static statement → stop; no
test-only acceptance (FX033 history). All — recovered program lost again;
today-refused Solved; statement changes materially; range exceeded →
owner.
Outside the lift, before live replacement: ambiguity hold; 6 erased-row
fixtures; R031; stage 2 and D5; C6 for live; PIN005; 8 non-effect programs;
the switch.

## Final: owner decisions (drafter's recommendation)
1 Accept corrected premise (exemption program; building only T4, T5); one
  docs-only commit fixing stale lines (statements :436-438, two 2026-11-12
  docs, BACKLOG R0 row). [yes]
2 Five tranches after one statements round. [yes]
3 Stage 3 ∥ H4 count → stage 4 → stage 2; stage 2 a condition of live
  replacement, not of counting in shadow. [yes]
4 Assurance for an exemption = Scope A's U1 basis: Pending + static
  theorems + bridges + differentials + negative control; dynamic claims
  (J-sound) stay unresolved; extended soundness generator compensates. [yes]
5 Step 0 now. [yes]
6 C6: accept hole-bound Fail payload settled to Int where today refuses?
  [no for now; T1 boundary refuses hole-headed payloads]
7 Records in Fail payloads/effect args: exclude or model first? [decide
  from step 0 counts]
8 Handler types as free constructors that always hold a function. [yes,
  subject to statements round]
9 Non-source-only holes from H4 stay blocked until covered. [yes]
10 Bound-hole recoveries (ambiguity hold, §18.202): rule once before T2. [rule]
11 Lift UnframedInstall hard blocker (D11, §18.139) for design/statements
  only. [yes]
12 H′ statements draft now; E4′ reopened once H′ proved; no test-only
  acceptance; no residual acceptance of ForcedTail 4. [yes]
13 Adopt per-tranche gate incl. negative control; criterion 2 reads the
  same loss fixture. [yes]
14 Approve once with standing stop conditions (material statement change;
  range exceeded; out-of-list Solved; today-refused Solved; recovered lost
  again; H′/B2/B3 fails; each tranche landing). [yes]
15 Negative-control generator starts now, apart from the lift. [yes]
Inferences: suppression still holds; T1's 23 have no user handler (not
checked per program); stage 2 off the validator's soundness path; static
H′ may exist; certifyPackage minting for blocked declarations not traced;
sizes by analogy; Pottier-Rémy and L17 unchecked.
Agent tokens: est. 250-300k.

---

## (a) Marker suppression on today's source (202a4fa9)
Isolated copy; markers dropped at Generate/Out.purs `ToOutside`; three
builds; whole 1,142-source corpus; unsuppressed control reproduces the
fixture exactly (136 lost, 0 blocker differences).
- {Deferred, FailFamily}: 23 Solved, 113 lost; 42 declarations move.
- + HandlerType: 88 Solved, 48 lost; 171 declarations move.
- all four: 114 Solved, 22 lost; 198 declarations move.
- No second blocker; remaining after all four: 8 UnframedInstall, 4
  ForcedTail, 7 DataApplication (incl. set1, fx-run cases#11), 2
  UnreadImage, 1 RequirementAtoms.
- No program newly lost; no `today` changes; zero today-refused
  declarations become Solved (239 stay Unresolved; reason text changes
  Outside X → Inference NoCandidate, 72 under all four).
- All 198 newly Solved are Accepted by the online strategy; 7 of 198 carry
  bound holes (ambiguity-hold class 111 → 118).

## (b) Validator acceptance
128 effect programs, 177 blocker declarations (175 effect cause, 2
DataApplication-only in fx-run cases#11).
- 165/177: package reads, I3 ok, validated, and certifyPackage MINTS a
  Certified while rule 1 blocks; decide attempt Accepted in all 165.
- 4 refused NotCertifiable ForcedTail (effect-namespaces#main, services#main,
  fx-services fake#1#main, fx008-defer aroundBoth#1#around).
- 8 unread: Declined UnframedInstall (the eight UnframedInstall programs).
- No other refusal, no Malformed, no search fault. Exposure: empty for 161;
  [DataApplication] for 4 (set1#main, three cases#11 declarations).
- Kill criterion fires only for the 12 declarations already assigned to T4/T5.
Isolated worktree removed (agent's report).

## (c) H4 polarity count: H4 FALSE on the corpus in every tranche, T1 included
Method: per blocker declaration, P_cu = complete problem package (before
settling); obligations read with under/underRow; each PTailHole classed
per §4.3 as in Holes.lean srcObl (source / target / equality / unlisted /
unclassified FailConcrete). Classifier is a JS transcription, not
cross-checked against Lean SourceOnly (the inference).
- T1 (23 prog, 33 decl): occ source 50, target 33, equality 16; 25 holes,
  3 source-only, 22 with a target occurrence; 18/33 declarations have a
  non-source hole.
- T2 (65, 86): 195 holes, 39 source-only; 67/86 declarations.
- T3 (26, 27): 79 holes, 26 source-only; 24/27.
- T4 (8, 11; 3 packages): 4 holes, 1 source-only.
- T5 (4, 16): 21 holes, 6 source-only.
- DataApplication+effect (2, 4): 9 holes, 2 source-only; the only 2
  FailConcrete occurrences (set1).
Non-source holes: main's entry tail (source at Entry, target of every
consumption into main's ambient; T1 13/22); defer rows (target of body
performs; T1 8); handler clause rows (target of clause-body performs; T2
78); installed-handler ambient rows. One T1 outlier:
audit/fail-needs-concrete-check.pinned#k h1 (AtFail target).
Reading: all 165 still validate at the ⟨⟩ default (nothing lost on the
corpus), but H2/H3b cover only 3/25, 39/195, 26/79 holes. "T1 unaffected if
source-only" fails; the kill criterion fires and reaches T1. Needs a
statement for target-position holes (entry tail, defer row, clause row)
before any exemption leans on H2.

## (d) Recovery lists and final report (Fable, est. 200-250k)
Movement wider than recovered programs ({D,F}: 33 in recovered, 4 in still
lost, 5 in today-refused programs e.g. p10-neg; +H: 84/14/31; +E: 26/0/1);
gate 2 needs these lists. 239 today-refused declarations stay Unresolved;
72 change reason text (Outside X → Inference NoCandidate).
Features (T1/T2/T3/T4/T5): handle-with-clauses 12/17/1/1/1; handler literal
0/62/23/8/4; record in Fail payload or effect arg 1/1/0/0/0; hole-headed
payload 0 everywhere (835 payload heads concrete;
fail-needs-concrete-check.applied
infers r as {e: E}, head E — review's reading wrong); bound hole 2/0/5/0/0;
unannotated lambda param 5/5/2/1/0 (≠ bound holes; only set1 is both).
T1 has no handler literal, `with` or handler type; `handle` produces no
HandlerLit/Install; B3c (Install) doesn't occur in T1.
Exact lists (raw / C6 closed + no records + no bound holes / relax C6 /
relax records / relax bound holes):
T1 23/20/20/21/22; T2 65/65 (64 if handler-type record counts)/65/65/65;
T3 26/21 (19 with no-hole-argument rule)/21/21/26; T4 8; T5 4.
T1's 20: p10, p10-b, audit defer-handler-variable.selected,
defer-may-fail.selected, defer-may-perform.selected,
fail-needs-concrete-check.applied, erased/form.fail-unwritten, fx-cleanup
cases#1, #5, #15, fx-run cases#5, #6, #7, #19, #20, fx-scale caught#1,
unwinding#1, fx-services baseline#1, fx-task7 checkedRuns#2,
fx008-defer consoleCleanup#1. Excluded: form.fail-written-record (record);
fail-needs-concrete-check.pinned, fx-run cases#4 (bound hole). If `handle`
is outside T1: 9 remain.
T3's 21 = 26 minus hole2b, hole3, hole4, two1f, two2ctl; no-hole-argument
rule also drops argbind, argbind-internal.
Sequence under restrictions: 116/51/30/22/18 (held back: 1 record + 7
bound-hole programs); 127 first if `handle` is outside T1.
Decision impacts: C6 (6) excludes nothing; records (7) exclude 1 T1 + ≤1
T2; bound holes (10) bite T1 (2) and T3 (5), not T2.
Stop/re-plan: suppression and package kill criteria didn't fire beyond
T4/T5's 12; H4 re-plans the statements round (statement for entry tail,
defer rows, clause rows at ⟨⟩ needed before any tranche leans on H2);
cross-check the JS classifier against Lean SourceOnly first (cheap).
Housekeeping: isolated copy removed (coordinator confirmed); HEAD moved
202a4fa9 → 1e4bcfcf (docs only) mid-run.
