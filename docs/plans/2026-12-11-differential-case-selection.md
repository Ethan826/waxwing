# Coverage-selected cases for model-to-code differentials

**Status:** design approved by the owner 2026-12-11 with its decisions as
recommended. Step 1 (node-side checks for stage 1) is built: see
docs/progress.md, "Case-selection step 1". Not yet built: tier 1 (the
exhaustive core), "covered twice", and the shared library (BACKLOG FX037).
Measured since: V8's optimizing tiers inline `check` and then under-report
block coverage; the coverage child runs with `--max-opt=0`. Inherent limit
of the ordinal keys: deleting a pinned block and adding an identical one at
the same position among its identical siblings moves the pin.

**Source:** a read-only design agent (Fable), 2026-12-11; measurements by
read-only node scripts against main 202a4fa9.

## Section 1: measured coverage and the selection rule
Measured read-only (V8 block coverage via node:inspector) against main
202a4fa9; scripts in the session scratchpad agents/casesel/.
- Stage 1's table runs in 3 s JS-side, calls every function in Sites,
  Consume, Equal, Handler, Rows, Term; ~10 reachable blocks unrun, mostly
  from no hole tails in the grammar (rigidTail hole arm, framed hole C tail,
  Consume holeTail-true, rigidOnly hole arm); also installCheck's two
  `unread` returns, samePTy PVar-vs-PVar and record arm (X6).
- Block coverage is nearly blind: deferCheck compiles to one straight line;
  two refusals cover all its blocks; seven refusals cover samePTy_t2's
  blocks with no accept.
- Refusal reason (Left {check: index, limit}) is available and unused.
  defer: check 0 3,864 / check 1 259 / checks 2-4 244 / accept 15.
  entry: 3,385 / 759 / 171 / 27 / accept 40. Constant framed units refuse
  at check 0.
- Five units measured: blocks only = 2-9 cases, misses most mutants (5/6
  on defer, 7/8 on consume P3); + one case per refusal index + accept =
  5-13 cases, misses 0-2; + one killing case per missed mutant = 5-14
  cases, kills every mutant the full table kills. (Mutants in memory: each
  check(X) → check(true) and check(!X), via a loader hook.)
Rule (published parts; composition new):
1 exhaustive core at the smallest size where every production appears
  (small-scope: Jackson 2006; Andoni et al. 2003; Korat 2002; SmallCheck 2008);
2 coverage-selected cases from a larger JS-only pool by greedy set cover
  (Chvátal 1979; Harrold, Gupta, Soffa 1993) over: V8 blocks; each refusal
  index + accept (MC/DC n+1, Chilenski & Miller 1994); a "fails here and
  nowhere else" case per check (unique-cause MC/DC); one killing case per
  mutant the pool kills (DeMillo, Lipton, Sayward 1978);
3 labeled seeded sample by hash rank of case text (Duran & Ntafos 1984;
  bottom-k, Cohen & Kaplan 2007).
Hazard: reduced suites lose fault detection (Rothermel et al. 1998;
Inozemtseva & Holmes 2014); tiers 1, 3 and the mutant rule answer it.

## Section 2: keeping the selection honest (all in the node drift test, no Lean)
1 Pool stays a golden record: JS runs the whole pool (3 s); manifest holds
  pool verdicts + refusal indexes as bit words + SHA-256 digest; any moved
  pool verdict/reason fails; regeneration promotes changed cases into the
  selected set (characterization testing, Feathers 2004).
2 Coverage equality vs today's build: selected set must reach every block
  the pool reaches, per checked function.
3 Pinned unreached-block list (function name + normalized source text, with
  reasons); a new unreached block fails until the owner approves; list may
  shrink freely.
4 Mutants regenerated every run from compiled modules (each check(X):
  always-pass, negated); every mutant the pool kills, the selected set must
  kill; unkillable ones pinned with reasons.
5 Core and hash-rank sample fixed by grammar + seed before any run; the
  coverage tier only grows (drops need a labeled amendment).
Manifest: one generated committed JSON per differential (bounds, seed, pool
size + digest, selected keys with tier + reason, per-unit minimums, both
pinned lists, SHA-256 of each checked compiled module). Hashes match →
short checks (seconds); differ → full (pool under coverage + mutants,
~1 min est.).
Tool: V8 precise block coverage via node:inspector / NODE_V8_COVERAGE, no
new dependency. Sees match arms, guards, inlined &&/||, closures; not
decisions inside helpers (check, maybe, any, traverse, Kleisli); strict
evaluation runs every condition first → reasons and mutants carry the
weight. ~1 ms/case for per-case signatures. Istanbul not recommended.
Invented (bookkeeping only): manifest format; block key.

## Section 3: one shared pipeline; stage 1 migration
1 Grammar: stage 1 neutral descriptions + size measure + enumerator per
  sort; new sorts per stage (package, problem, recorded obligation for 3/4;
  mark problem for 2); fixed before any verdict; amendments labeled.
2 Selection: three tiers, each case tagged with tier + reason.
3 One description, two renderings; outputs read back through wire arms
  into neutral descriptions, rendered as Lean model values.
4 Export: verdicts as bit words; structures as Lean literals in parts of
  500; refusal index + tier tags in the manifest only (X5, X13).
5 Structural equality: derived DecidableEq where canonical; else Boolean
  `same` + proved lemma `same a b = true → relation` (maps: every key
  looks up the same); sameGroups gets its lemma.
6 Generated theorems: one per unit (agreement outside exact mismatch list)
  + generated refutations of trivial stand-ins ("always accept", "always
  refuse", "accept iff identical") per unit — F1 as kernel-checked facts.
7 Drift + digest + minimums: byte drift stays; manifest checks; pinned
  per-unit minimums (accepts, refusals, each refusal index, off-diagonal
  accepts) falling only with owner approval; gate receipt (gate writes
  SHA-256 of files it checked; drift test compares with a fresh export).
8 Mutants: (a) compiled-JS in memory every drift run; (b) PureScript source
  mutants in an isolated copy, 3-4 per stage (audit's list first), at each
  landing; (c) model mutants (item 6 + one hand-planted per definition at
  landing); (d) harness mutants (renderer writes M as N, dropped selected
  case, stale receipt).
Units per checked function; fixed parameters move into the case (removes
the four constant units by construction).
Stage 1 migration: keep grammar, renderers, wire readers, BitsExact,
AgreeExact, mismatch tables, one theorem per unit, tables (= pool). Step 1
node only: manifest, minimums, pinned lists, hashes, JS mutants (cheap half
of F1). Step 2 small Lean: refutations, sameGroups lemma, gate receipt.
Step 3 labeled amendment: per-function units for handlerLit and framed;
selected cases for defer/entry accepts; off-diagonal pairs for samePTy_t1
and rowEqual P1. Step 4: lift shared parts into a library when stage 3
uses them (stage 3, then 4, then 2). Step 5 optional (decision 2): stop
sending big stage 1 tables to Lean. Hole tails: pinned "owed by stage 4"
(ERow has none; HRow does).

## Section 4: cost
Measured (stage 1, 57 units, 256,116 cases): JS run ~1 s plain, 3 s under
coverage; generator 1.0 s; per-case signatures 284 s (~1.1 ms/case, only
when selecting); smallest set covering every block + refusal index = 774
cases (2-21/unit); one per (block signature, refusal index) class = 16,308
(6.4%); 16 check sites → 32 JS mutants; five units × all mutants < 10 s.
Repo: Lean rebuild 300 s user + 60 s sys, 133 s wall busy, 2.8 GB; 0.35 ms/pair,
2 ms/three-label row.
Estimates: stage 1 after steps 1-3 ≈ Lean time unchanged + seconds; drift
seconds (unchanged modules) / ~1 min (changed). Slimmed stage 1 (step 5):
30-45k Lean cases, ~1 CPU-min instead of 6 (small saving). Each new
differential: 3-6k Lean cases at 20-40 ms → 1-3 CPU-min each, 5-12 for
stages 2-4. Stage 4 B2 grammar (2,880) can go whole. Keep pools < ~250k.

## Section 5: what it cannot catch
1 outside the grammar (unselected changes noticed, not judged until promoted);
2 same mistake on both sides; 3 refusal for the wrong reason (Lean has no
failure index); 4 faults invisible to coverage and not modeled by mutants
(computation feeding a check; unkilled-mutant harmlessness is human
judgment); 5 how the real checker reaches these functions (generation,
read-back, judging order); 6 cancelling harness faults (dropped field;
constructor-position building); 7 deliberate edits to pinned lists/
minimums/receipt; 8 stale output/; 9 small sample, no statistical claim;
10 tool churn (noise, forces regeneration).

## Final (Fable): correction + decisions
Correction: 13 check sites (3 are check(false)), 26 mutants; five units vs
own module's mutants in 2 s. Raw results: scratchpad agents/casesel/
all-units.json. Invented (bookkeeping): manifest format, block key, gate
receipt, loader-hook mutant harness; composition not run end to end.
Inferences: golden pool makes selection safe; Lean linear in cases;
20-40 ms per structure case; stages 3/4 likely need mutants at pattern arms
and map operations too (unmeasured).
Decisions (recommendation):
1 three-tier selection standard for stages 2-4 [yes]
2 slim stage 1's Lean tables [no for now]
3 coverage tier size [cover with every element twice where possible, then
  representatives up to 300/unit verdict, 100/unit structure; budget = owner
  knob]
4 compare refusal indexes in Lean? [selection only; record "wrong reason"
  as a known gap in ED §8]
5 V8 built-in coverage, no new dependency [yes]
6 compiled-JS mutants in memory every drift run [yes; harness needs its own
  tests]; PureScript source mutants per landing (audit's four first)
7 gate receipt [yes]
8 units per checked function (labeled amendment, step 3) [yes]
9 step 1 on stage 1 first, alone; step 2 rides with stage 3 [yes]
10 owner approves pinned-list entries and lowered minimums one by one;
   unreachable pattern-match throws admitted as a class [yes]
11 seed string in grammar file now (e.g. effects-differential-1); 64
   sampled cases/unit, half accepts [yes]
12 cap pools ~250k per differential [yes]
