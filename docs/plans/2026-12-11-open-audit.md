# Open audit

**Status:** record; findings F2 and F3 are filed in BACKLOG.

**Source:** a read-only audit agent (Fable), 2026-12-11.

## Batch 1: F1-F3 + null result (traced by read-only node scripts against output/)

F1 (Important for planned reliance). The "256,116 cases agree" headline
of the effects differential (progress.md; 202a4fa9) overstates coverage.
Of 251,734 Boolean cases 23,053 accept (9%). deferCheck accepts 15/4,382;
entryCheck 40/4,382. Constant units (13,790 cases): handlerLit_m all
accept; framed_n_m, framed_n_j, framed_j_m (unowned, P1) all refuse (mark
comparison decides first). samePTy_t1 and rowEqual_withMarks_p1 accept
only on the diagonal (structural identity would pass). Seven call-like
consume sites give 195/3,136 each (N2 discloses). Agreement on refusal ≠
same reason; recorded mutants don't target deferCheck, entryCheck, framed
or consumed in src. Cheapest check: per-unit accept counts with minimums
in the drift test; 3-4 src mutants in an isolated copy (deferCheck rigid
tail, entryCheck Fail test, installCheck clause, consumeCheck reading),
each must fail the drift test.

F2 (Minor). Valid program gets E_INTERNAL "Effect row consumption failed":
effect Get(a) { fn get(): a; }; fn use(): Unit with nofail Get(Unit -> Unit with
pure) = { defer Get.get()(()); () };
fn main(): Unit with Console = with handler Get(Unit -> Unit with pure) { get()
=> fn(u: Unit) => () } { use() };
Without defer: accepted; `{ let f = Get.get(); defer f(()); () }` accepted.
FX010's class (Check/Reject.purs row-occurs fallback), plainer trigger.
Check: add to FX010's row and pinned audit fixture.

F3 (Minor). Wrong-cause diagnostic: a `nofail Log` requirement meeting
plain `Log` reports E_EFFECT "use performs Log, which its signature does
not allow" though the signature has `with Log`; docs promise
"Expected nofail Log, found Log" (language.md:486-500). Check: one
exact-text test; print the Expected nofail form when labels differ only
by mark. Not checked whether already filed.

Null result: ~95 hostile programs against today's live effect checker via
compile + reference interpreter (test/fx-oracle.mjs); ~60 end cleanup in a
typed abort; the checker refused every one (shapes: handlers in data,
records, type args; nested marks; mark variables in result handler types,
the nofail(k) analog of FX033; forwarding handlers; duplicate labels;
operation values; lambdas at two sites; Fail with variable/open-record
payloads; user Console handler; print/compare/crash/main result through
wrappers; effect-row-growing recursion). Search, not soundness.
Confirmed: nothing reachable from Features.Check.check imports the shadow
decision modules.

## Final (Fable, ~300k): three findings only (F1 Important, F2, F3 Minor)
R019: inconclusive (probes used a merge spelling the compiler refuses;
budget ran out). Not examined: certifyPackage/P-G0, gate citation
matching, stage 4 draft, A1 premises beyond shadow isolation.
Process: probe scripts written to the session scratchpad (outside repo),
against the literal "write no files" rule; one probe exhausted node heap
in test/fx-oracle.mjs on an untyped refused program (interpreter has no
memory bound on some untyped inputs; harmless in the suite).
