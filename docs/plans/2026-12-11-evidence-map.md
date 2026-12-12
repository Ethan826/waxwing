# Evidence map: what backs each claim about the new checker

**Status:** record (main 202a4fa9).

**Source:** a read-only agent (Fable), 2026-12-11; two items spot-checked by the
coordinator.

Fable, read-only, 2026-12-11 (~227k tokens). Coordinator spot-checks:
`theorems = []` (src/Features/Check/Refute/Theorems.purs:15) and the
R019 contradiction (docs/language.md:271-276 vs NestedArguments.purs:78-81)
confirmed by reading. Nothing rerun; "passes" = the records say so.

Context: the R0 line runs in shadow; live replacement is held
(docs/next-session.md:79-82). A false claim about the new checker can't
hurt users today; one about today's live effect checker (FX001/FX008 +
FX033) can. Every Solved carries `Pending certifyPackageSound`.

Evidence codes: P proved in Lean about a model; D bounded differential
model↔code; O bounded oracle; T example tests/regression rows; A argued
only; N nothing.
Abbrev: ED effects dossier; RD record-composition dossier; SA scope-a
design (2026-11-13); AS r0-amin-statements; A2S a2 specification; CP
r0-certify-package-argument; LP research/composition-proofs.

## Ledger (best evidence; gap)

Record model / G0 / Scope A
1. C1,C2,C7a/b,C10,C11 composition (RD:323-334) — P; source→constraint not
   formalized.
2. Closed call-site decidability R1-R3 (RD §10-12) — P; Lean decider, not the
   compiler's; no differential.
3. P9s sound, cert checker complete, refuses a valid sig (RD §14-16) — P; tied
   to research sig-oracle, not src.
4. G0 sound (P-G0, R0 plan:606) — A; no Lean statement; every Solved rests on
   it.
5. Package path sound end to end (certifyPackageSound, CP) — A; four unresolved
   obligations.
6. G0 accepts completed package when it accepts input — T; Lean J1 models it,
   untied to code.
7. Bindings in solved form or refused (U8) — T; found unenforced late; effect
   rows rest on I3 tests.
8. Witness coverage/hole contract (CP P4) — T; open R023, R024.
9. New checker lowers to same program (RD:336, unresolved) — T; effect-erased
   comparison; R031 pins two wrong builds.
10. Scope A model S2-S4,S6,S8,S9 — P (106 theorems); S8 needed TableBases
    (material weakening, RD §18.194).
11. Scope A G0 soundness S5 — O (A3: 26,460 programs, 0 failures); S5 unproved;
    S5′c relative to PG0Clauses (RD §18.196).
12. Canonicalizing comparison = model CheckAc — T; no differential vs Lean
    canonA.
13. Compiler holder set = model Holder — T; a missed holder can't fail closed.
14. Requirement holds ⇒ JHolds — T; not linked in Lean.
15. No out-of-scope applied type reaches Solved — T (22 regression rows); one
    mutant argued equivalent.
16. 116 recovered programs correctly Solved — T; 105 rest on a bound hole,
    ambiguity hold.

A2 effect validator
17. holds/sameTerm M1-M3 — P+D (36 pairs).
18. Mark graph M4-M6 / E12 — P; transcribes oracle.mjs, no differential (stage
    2); X3; P1/P2 unresolved.
19. Row equality R1-gen,R1-W,K2,K3 — P+D; narrowed tables (N1, N5).
20. Handler-type equality D1-D3,K3 — P+D; small tables (N4); not reflexive with
    keyless Fail (D3-R).
21. As-built Def 4.1 = FX008 design (D4) — P; DesignEq transcribes prose; false
    under oracle's literal copy.
22. Consumption R2-R6, Def 4.2 — P+D; R6 args instances assume well-keyed labels
    (bridge unproved).
23. framed F1 — P+D; N3/N6.
24. HandlerLit/Defer/Entry + H1 — P+D; N7.
25. Fail payload heads concrete (E9) — T; C6 divergence.
26. ⟨⟩ default safe for source-only holes H2,H3b — P; three unlinked hypotheses;
    E12 outside.
27. Honest packages leave effect holes only in source positions (H4) — N.
28. Judging at defaults judges what is built H5; certify extended to effects U4
    — N.
29. Completion keeps hole sorts apart J5 — P; package model untied (stage 3).
30. Erased settled completed extends input J1 — P; same.
31. I3, record checks 1-6, failure order, forcing — T; forged-package
    completeness not audited (A2S §11); R034.
32. Generation records every obligation today enforces (U6/P1) — A; audit found
    O1, O2; excludes Refute/Strategy/Decide/Entailed.
33. Validator vs independent mark evaluation (M-B) — T (11 accept, 10 refuse);
    five sites no accepted case.
34. Validator acceptance ⇒ today accepts (J0′) — T; D5 differential not run.
35. Honest read-back packages validate — T (2806/2824); four refusals depend on
    "always R's tail".
36. E1-E12 give effect/abort safety (J-sound, O-SUB, A1, P4) — N; no dynamic
    semantics in Lean.
37. Def 4.2 suffices for rigid tails; E10 covers every rigid source — A.
38. Only certifyPackage mints — T; scan is defense in depth; tests still mint in
    JS.
39. Lean and code stay in step (effects gate) — T; regeneration passes without a
    Lean rerun.

Today's live checker
40. defer can't end in typed abort (language.md:486-492) — O (fx008 soundness
    generator, inferred random); no nofail(k) shape (T010); FX033 found nine
    accepted aborting programs.
41. H′ closes FX033 — T (nine probes); argued, not proved; refuses two correct
    programs.
42. Mark rule limits all conservative (language.md:506-507) — A.
43. Row variables rigid; lacks enforced (language.md:871-875) — T; T011 gaps.
44. Instantiation rule: record row must be caller's bare {...r}
    (language.md:271-276) — A; code accepts composed rows (R019).

## Contradicted or stale
1. Confirmed: R019 — language.md:271-272 vs bareRow (NestedArguments.purs:78-81)
   accepts {...u, ...v}; termination argument doesn't cover it.
2. Confirmed as recorded: Lean proves `route` signature valid
   (routeSig_validFin) while the live checker refuses it as a contradiction
   (BACKLOG SIG-ROUTE-H; RowMerge/Homes.purs:31-34).
3. Confirmed stale: r0-amin-statements.md:10, a2-specification.md:11-16 and the
   A2 plan status predate RD §18.173-174 (minting moved to certifyPackage).
4. Confirmed stale: BACKLOG.md:40 (R0 row: unmerged branches, a-min not
   authorized) vs RD §18.203.
5. Confirmed stale: docs/next-session.md:1-42 (2026-11-29) lists PIN001 open,
   nothing on the effects dossier or differential.
6. Suspected overstatement: language.md:506-507 "an unsafe one [is] never
   accepted" vs FX033 "soundness not established" and FX032 (operation's own
   `with` row dropped, Resolve/Effect.purs:47-58).
7. Suspected minor: ED §2 gate command and lakefile note vs ED §6 / LP README.
8. Confirmed minor: LP README table omits Composition/Typed, TypedAttack,
   SplitIrrelevance, Presence.
9. Confirmed known: r0-amin-statements.md:985, 1597 cite Failure.purs:102 (now
   103).
10. Consistent: recorded Fail/Console "cannot fail" mark unchecked on the
    recorded side (A2S §9) vs I3 (g) on the package side.

## Ten gaps (ranked)
1. No run-time meaning for effect obligations (36, 40, 41). Cheapest: extend the
   FX008 soundness generator with handler-returning and nofail(k) shapes (T010)
   with minimum counts. Small-medium. H′ planned; J-sound unscheduled.
2. P-G0 has no formal statement (4, 5, 11). Cheapest: Lean statement over the
   Composition model + a checkSubstitution differential on A3's grammar. Medium
   (large for proof). Not scheduled.
3. Default theorems untied to real packages (26-28). Cheapest: H4 corpus
   polarity count as a test, then a polarity differential. Small, then medium.
4. Recording coverage (32). Cheapest: oracle feeding today-refused programs
   through shadow decision, none Solved. Medium. Not planned.
5. Mark criterion tied to a research script (18). Stage 2, then E12 in stage 4.
   Planned.
6. Package functions untied (6, 29, 30). Stage 3. Planned.
7. Today's unifier vs Def 4.1 (34, D5). D5 differential, grammar fixed in ED §7.
   Medium. Not scheduled.
8. Differential reach + manual Lean rerun (19-24, 39). Gate writes a digest of
   the data it checked; drift test compares it (agent's idea). Small.
9. Scope A's links to compiler inputs (13-16). Holder differential; ruling on
   105 bound-hole declarations. Small-medium.
10. Live record checker and its docs (43, 44; contradictions 1, 2). R019 ruling
    + must-fail regression; SIG-ROUTE-H diagnostic fix. Small-medium.

## Recommendations
1. Extend the live soundness generator first (gap 1): the only item bearing on
   what users run today; the class has produced real failures; no new theory.
2. Run stage 3, then H4's count and stage 4, before stage 2 (reorders the plan;
   inference). Add the digest check (gap 8).
3. Open a statements round for P-G0 with a checkSubstitution differential on
   A3's grammar, before the owner rules on live replacement.

Inferred: row 40's "random"; row 15's 22-row count; all pass counts as recorded;
likelihoods/sizes are judgment; Composition/Typed, Presence, SplitIrrelevance
not opened.
