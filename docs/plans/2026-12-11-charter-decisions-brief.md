# Charter decisions brief

**Status:** record; rulings pending. Nothing here is ruled unless the owner
rules it.

**Source:** a read-only briefing agent (Fable), 2026-12-11. Precedents marked
[memory] are unchecked.

Source marks: [repo] = repo note read the source; [memory] = agent's
recollection, unchecked. Local papers (L05, BPPS18) bear on none of these.

## Check-in 1: pure, crash catchability, observation boundary, division

Q1 Exact `pure`. Charter :55-56, :185; today "asks nothing of the caller",
allows crash and loops (language.md:449, 529-530); §18.86 kept memo, adopted
none (dossier :6064-6069). Waits: division's third arm; STD001 total
missing-data APIs (BACKLOG:87); I001 typed failure vs defect (BACKLOG:96);
INF001 empty row meaning (BACKLOG:24). Built on today: crash has no label;
main only Console; R0 recorder/validator/corpus encode it (changing crash
after the lift → re-pin; the lift needs no pure ruling).
Options (effect-kinds/decision-memo.md:48-114): A keep (Unison, Effekt
[repo]; Effect-TS/ZIO defects [memory]); B crash performs a label pure
excludes, handled-inside failure fine, looping allowed and stated (Koka
Leijen 2014 §2.2 [repo]; needs FX011 fixed; strains C1 until INF001);
C also forbid handled-inside failure (invented, unobservable, memo:78-81);
D drop the word. Recommend B as direction, built after the lift with INF001.

Q2 Crash catchability. Not in charter text; §18.86; today uncatchable
(language.md:519-520). Waits: PBT001, CF001/FX002, I001. Options: (a)
uncatchable, discharged at main (no published precedent for tracked-but-
uncatchable; needs ADR 014); (b) catchable like Koka exn (collides with
defer/nofail); (c) uncatchable by handlers, runtime facility at supervision
edges receives it as a value (Effect Exit/Cause, ZIO sandbox, Rust
catch_unwind [memory]; fits C5). Recommend (a) now, (c) recorded as later
relaxation with CF001/PBT001; never (b). Evidence first: read Effect v4
Cause/Exit and Koka exn.

Q3 Observation boundary. Unrowed outputs: printing main's result
(language.md:201), crash report on stderr. Waits: Q1's written form; any
run-time model in Lean (evidence gap 1; T5); J001. Options: (a) program-level
trace with result and defect events (memo:165-172; Pretnar 2015 §6.5
[repo]); (b) outcome only; (c) make them real row effects (main prints its
own result; rewrites most examples). Recommend (a); weigh (c) with J001.
First in order.

Division. Principle ruled 2026-11-28 (BACKLOG:84; §18.86 item 2). Open:
form of `/`. Waits on M001 (hidden constructors) and a prelude result type.
Options: `/` takes NonZero (memo option E); named Either function; `/`
performs Fail; PureScript Partial [memory]. Recommend `/` takes NonZero;
`nonZero(n)` the one parse point returning Either/Option; effect form is
user code. Leave NonZero literals unruled (C3). Then division stops
depending on Q1.

## Check-in 2: external roots, effect-kind extension rule, unchecked marking

Q4 External roots (clock, file, network). Charter :80-81, :114-115; §18.86.
Waits: I001 (BACKLOG:96), J001 (:83), PKG001 (:88), C4 platform contracts,
`wxw --audit` (adoption:136). Built: Console the only root
(language.md:369-370);
FX011, D002 loose ends. Options (memo:123-179): A one host label (Koka io,
Flix IO [repo]); B per-root label + trusted class (no theorem, gap G5);
B-minus per-root label, runtime-discharged, no class tags; C lexical
capabilities (Effekt, System C [repo]; reopens FX017/FX018). Recommend
B-minus now; tags only when a consumer needs them, as unchecked claims
(Q6). Platform contracts stay library effects; live handler performs the
root. Inference: per-root labels keep durable replay possible (Q9).

Q5 Effect-kind extension rule (also research case E10: `ReadOnly` whose
handler prints, research note:257; memo:194-207). Charter: taxonomy not
decided (adoption:33); "selects no extension API" (:91). Waits: STD001,
FX003, FX006, K001, sagas. Options: A open names, closed reasoning (Koka,
Unison, Effekt [repo]; what's built); B trusted tags (no precedent); C
effects as a library (freer monads; needs K001, C001); D property as a
law-carrying class with test evidence (C001). Recommend A now + sentence:
"a new property needs a verified rule or an explicitly unchecked claim; a
name is neither." Before Q4; bounds Q6, Q9.

Q6 Unchecked marking. Charter :147, :149-150; adoption:33-34. Waits: I001
(ADR 015:57 "trusted contract"), PKG001, audit tool, Q4 tags. Nothing built.
Options: (a) Rust-style unsafe; (b) naming/module conventions (Haskell
unsafe*, Safe Haskell, PureScript foreign import/unsafePartial [memory]);
(c) an `Unchecked` row label discharged by `trust` (Effekt FFI near [repo]);
(d) the foreign declaration is the only unchecked form; audit = foreign
declarations reached. Recommend ruling scope now: (d), no unsafe cast or
unchecked-assert until C3's demonstrated need; syntax with I001. Division
doesn't wait on this (needs M001 hidden constructors).

## Check-in 3: providers, schema, sagas, context visibility

Q7 Provider machinery. Charter C2 (:71-76), :107-108; adoption:35; ADR
015:46. Waits: INF001 (BACKLOG:24), FX029 (:184), PKG001 (:88), C001 (:34),
C4 platform. Built: handlers are values; handler-returning functions act as
providers (README:78). The charter's own example fails today:
`Handler(Database with Config + Logger)` cannot be installed (FX034,
BACKLOG:189, cause unverified); missing-provider message blames wrong code
(E021, BACKLOG:144). Options: (a) provider = function returning a handler,
explicit `with` (Koka, Unison [repo]); (b) Layer-like library with auto
wiring (Effect Layer, ZLayer [memory]; needs K001, resource scope); (c)
implicit resolution by type (conflicts with :107-108, :125-126); (d) FX029
`+` as sugar on (a). Recommend (a) + (d) sugar, (b) later as a library;
investigate FX034 first. Don't rule sharing/lifetime yet. Evidence: rerun
checkout/DatabaseLive (adoption:59) after FX034.

Q8 Schema representation. Charter :135-136, :186; adoption:91-96 (SCH001 =
deferred trial run). Waits on K001, C001 (schema-direction.md:50-56).
Options: AST (Effect Schema v4); Schemable interface (schemata-ts, io-ts);
Schemable surface + tree interpreter; compiler derivation later [repo].
Recommend: don't rule; decide in SCH001. Lean: Schemable first.

Q9 Sagas/workflows. Already ruled in shape (:93-95, :173; adoption:135).
Nothing waits. Recommend: no ruling; Q4's named roots serve replay later.

Q10 Context visibility. Charter :127-129. Waits: C5 observability,
CF001/FX002, FX005 (:152), Logger/Tracer. Built: visible (everything
propagating is a handler in the row). Options: (a) visible (ReaderT
[memory]); (b) invisible, runtime-owned (Effect default services/fiber
refs, ZIO FiberRef, OTel [memory]; hidden input under Q1 option B);
(c) propagation invisible, read/write needs a visible label. Recommend:
don't rule until INF001 shows row noise with Logger + Tracer in the
checkout example; lean (a) or (c). After Q1, Q4, Q7, INF001.

## Check-in 4: ResultC tail, E10, omitted items

ResultC tail parametricity: old rule closed the returned handler's clause-row
tail fresh; a compiled program escaped (r0-amin-resultc-tail.md:10-18;
FX033, BACKLOG:188); H′ on main argued not proved, refuses two correct
programs; open (§18.86 item 4, dossier :6088-6091). Waits: T5, roadmap
decision 12, E4′, criterion 2's certification lists, language.md:506-507.
Options: (i) state and prove H′ statically; (ii) always use the handled
row's tail (loss unmeasured); (iii) reject such returned handlers; (iv)
small run-time model first. No precedent (effects dossier :240-241); (ii),
(iii) are the ADR 014 textbook-side alternatives. Recommend: draft H′ now
and rule the fallback in advance — if no static statement survives review,
adopt (ii) and accept the loss by name. Evidence first: count what (ii)
loses (step 0, read-only).

E10 (body performs only what its signature allows): settled by reading only
(r0-amin-statements.md:1005-1020, :341); evidence map row 37; related U5
unargued (:1336-1339). Every tranche leans on it (:2083). Recommend a bounded
check before T1: one must-fail fixture + one restored defect per place a
body's row is written (function, install, handle, lambda, defer, clause
body), folded into step 0(e) and gate item 6. Needs only the owner's yes.

Omitted charter items: 1 concurrency (:185-186; CF001 awaiting review since
2026-10-09, BACKLOG:159; gates FX002, FX003, FX005, FX006) — largest; 2 audit
tooling/acknowledgment policy (:156-158, :186; adoption:34, :136), after Q6;
3 schema derivation (:186), with Q8; 4 record-row/effect-row interaction and
inference (:46-49), live now (roadmap decision 7; FX010); 5 extension API
(:88-91); 6 temporary departures for built-ins needing explicit approval
(:97-100; crash, show, Console.print special today); 7 targets vs host
capabilities (:114-115), with PKG001; 8 "effect-kind taxonomy" = Q4+Q5.
Wording: Q2-Q4 come from §18.86 item 1 and the effect-kinds README, not the
charter; charter list (:185-187) and adoption list (:33-36) don't match.

## Final: ranking, rulings, order, inconsistencies
All Effect-TS/ZIO/Haskell/PureScript/Rust/OCaml precedents are [memory];
Links not consulted; agent opened no published source.
Rank: 1 pure (+ division); 2 providers; 3 roots + extension rule; 4
observation boundary; 5 ResultC tail + E10 (lift); 6 crash catchability;
7 unchecked marking scope; 8 context (wait); 9 schema (wait); 10 sagas.
Concurrency (CF001) ranks beside 6.
Rulings (directions; none authorizes implementation):
R1 (Q3) observable behavior = trace of handler-escaping calls + result(v)
   + defect(causes)/exit 1; exhaustion excluded in writing.
R2 (Q1) `with pure`: no outstanding request, no escaping typed failure, no
   deliberate crash; may loop; handled-inside failure allowed; crash gets a
   label pure excludes; build after the lift with INF001.
R3 (Q2) crash label not catchable by handlers for now; runtime at main
   discharges; later supervision-edge facility with CF001/PBT001; general
   catchable channel ruled out; needs ADR 014 approval; read Effect v4 and
   Koka first.
R4 division: `/` takes NonZero; nonZero(n) the single parse point returning
   a result; effect form is user code; waits on M001 + prelude result type;
   NonZero literals open.
R5 (Q5) open names, closed reasoning; a new property needs a verified rule
   or an explicit unchecked claim; a name is neither.
R6 (Q4) one label per external root, runtime-discharged; no class tags yet;
   platform contracts stay library effects.
R7 (Q6 scope) foreign declaration is the only unchecked form; no unsafe
   cast/unchecked assert until demonstrated need; syntax with I001.
R8 (Q7) provider = handler-returning function; explicit `with`; FX029 `+`
   sugar; Layer-like later library; FX034 investigation first.
R9 ResultC tail: draft H′ now; fallback = handled row's tail + named loss;
   no run-time model for four programs; measure the loss in step 0.
R10 E10: bounded check before T1 (must-fail fixture + restored defect per
   place a body's row is written).
Not yet: Q8 (SCH001 design), Q9, Q10 (after INF001; lean visible), audit
policy (after R7).
Order: sitting 0 with roadmap decisions: R9, R10. Sitting 1: R1-R4.
Sitting 2: R5-R7 + audit deferral. Sitting 3: R8 + FX034 authorization +
CF001 review + "wait" on Q10 + roadmap decision 7. Later: Q8-Q10.
Inconsistencies (charter vs built): 1 :79-80 vs FX032 (operation's own
`with` row dropped); 2 :71-76/adoption:59 DatabaseLive vs FX034, E021;
3 :97-100 built-ins vs crash/Console.print/show special (effect-namespaces
design :183, :278 "temporary gap"; approvals unverified); 4 :55-56 vs pure
shipping (tension; language.md:529-530 states the limit); 5 :176-179 vs
language.md:506-507 "an unsafe one never accepted"; 6 :190-191 vs main's
result printed by a wrapper and defects defined in Go terms (language.md:
201, 519, 531); 7 adoption:133 stale (effect-kinds notes landed 2e21c93b);
8 charter :185-187 vs adoption :33-36 lists differ, neither names §18.86's
three; 9 :46-49 vs FX010.
Agent estimate 150-200k.
