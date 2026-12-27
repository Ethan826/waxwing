# Rule H′: statements for a returned handler's clause row

Status: DRAFT, paper only, not approved. Drafted 2026-12-27 by an Opus agent
against main at a16f7965, read-only; the coordinator's additions are marked.
The author approved drafting only: no Lean, no proof, no compiler change.
Background: docs/plans/r0-amin-resultc-tail.md (claims RC and RC′, steps
P1-P10), BACKLOG FX033 (the unsound programs H′ blocks).

Labels follow the proof dossier: published, derived candidate (an argument
here, no proof), experimentally checked, unresolved. "STATIC" statements are
about types and recorded obligations; "ABOUT RUNS" ones are about execution.
Every argument here is reasoned unless it says otherwise.

## Summary

- No program was found that H′ wrongly accepts. That is a search result.
- Under H′ the row variable ϱ appears in the signature only as R's tail, so
  replacing it by the empty row changes nothing else there. The same erased
  code then has a closed handler type whose C is the closed fresh tail. This
  replaces the unproved parametricity step P4 for H′ (HP1, HP4-HP7).
- The static statements do not prove that cleanup never ends in a typed
  failure. HP12 is conditional and names every gap.
- The earlier claim RC-reach is false as worded, and so are P6 and RC′ where
  they use it: it counts operations that an outer handler's own clauses
  perform during the run (k2f has that shape). HP10 gives corrected text.

## Why the fallback was not taken (coordinator, measured 2026-12-27)

Always using R's tail refuses 5 of the 33 accepted programs, among 3,070
distinct ones, that return an open handler, and accepts no new one. One is
examples/services.wxw. The recorded side already behaves this way, so four
programs wait on H′.

## Part 0. Prior art

- Biernacki et al., POPL 2018 (opened: bpps18.txt).
  - Fig. 4 (txt:405-420) has `⟨⟩ ≤ ε`, and `ε1 ≤ ε2` gives
    `⟨l|ε1⟩ ≤ ⟨l|ε2⟩`, with arrows covariant in effect and result. This is
    the source for "widening" below.
  - Freeness counts handlers of the same label (Fig. 2, txt:260-301).
    `Q ↑ l` shifts ranks (txt:695-700). That is our rank discipline.
  - Theorem 8 (fundamental) and Theorem 9 (type soundness), txt:804-818,
    cover a dynamically scoped calculus with row polymorphism.
  - It stops at: no first-class handler values with a second row, no
    may-fail marks, no cleanup. Its α cannot be coerced to ⟨T|α⟩ without
    `lift` (txt:513-516); Waxwing has no lift, and Definition 4.2 plays
    that part by refusing.
- Zhang and Myers, POPL 2019 (opened, searched by keyword, not read
  through). Dynamic search for handlers violates relational
  parametricity (§2.2); tunneling restores it. The repair changes
  dispatch, so its theorem does not transfer. It confirms that 2018
  "has shown relational parametricity" for its calculus, at the price of
  weaker subsumption or lift annotations.
- Leijen, Koka, MSFP 2014 (abstract page opened only). From memory: Koka
  shows a type whose row variable occurs only in the result's effect as a
  closed type. That is the nearest relative of H′. Verify before citing.
- Reynolds 1983, Wadler 1989, Leijen 2005, Biernacki 2019: not opened.

Left to derive: the empty instance for our obligations; widening for the
pair (R | C); the exact edge difference; abort safety with marks.
Invented here: only the name "widening" for handler types and its use on
the pair (R | C). The row rule under it is published.

## Part 1. Definitions

Names in backticks exist in Effects/Model (read). New names are marked.
Rows are completed (`ERow`): labels and a tail, closed or `rigid r`.

D1. Signature (new). `Sig = { params : List Ty, row : ERow, result : Ty }`
over rigid variables. A handler signature has result
`handler e as m R none`, R = ⟨Ls, rigid ϱ⟩.

D2. Occurrence (new, a fold like `occTy` but for `rigid`). `occR ϱ x` is
the number of tails equal to `rigid ϱ` in x at any depth: arrow rows,
data rows, label arguments, handler rows, record fields. Marks are not
visited.

D3. H′(f, ϱ): `occR ϱ` is 0 on every parameter, on f's row, on every
argument of L, and on every argument of every label of Ls. This is
`occurs` with `untailed` (ResultClauses.purs:52-65) and `outside`
(Owned.purs, resultClauses).

D4. Emptying (new). `cut ϱ` maps a tail `rigid ϱ` to `closed` and leaves
all else. It is `mapTy`/`mapRow` at one tail; no labels are spliced.
f∅ is f's signature under `cut ϱ`.

D5. The use's type. Let σ give every variable of f an image, with
σ(ϱ) = ⟨X, t⟩ (labels X, tail t). Let ⟨Y, u⟩ be what C's fresh tail is
finally bound to. Default: Y empty, u closed. The result is
`handler e as m ⟨Ls++X, t⟩ (some ⟨bare Ls ++ Y, u⟩)`. With R's tail, C is
`⟨bare Ls ++ bare X, t⟩`. Images of L, Ls and as are under σ. m may be
opened if it was N (`openHandlers`).

D6. Widening (new). `Widen h h'` for h = `handler e as m ⟨Ls,closed⟩ none`
and h' = `handler e as m ⟨Ls++X,t⟩ (some ⟨bare Ls++Y,u⟩)`, for any
well-keyed X, Y and any t, u. On an arrow it acts on the final result
only; parameters and the arrow's row are equal. It is a proof device. It
is not a proposed language rule and has no run-time code.

D7. Clause rows. A literal has rows c_1..c_n and own mark m. Conditions
(E4): `ConsumeOK (siteReading .clauseIntoR) c_j R`, `ConsumeOK
(siteReading .clauseIntoC) c_j C`, `HandlerLitOK m c_j`.

D8. Installation (E5) under ρ with frame mark f: `ConsumeOK (siteReading
.installR) R ρ`, `ConsumeOK (siteReading .atInstalledC) C ρ`, and
`InstallOK f h ρ`, which is `Framed f m C ρ`.

D9. What the fresh closed tail omits. Let ρ-partners come from `partners`
by key and rank. For each x in X with partner b in ρ:
  (a) b exists;
  (b) assumption edge: `holds b.mark x.mark`;
  (c) frame edge: `holds b.mark f`.
If t = rigid r:
  (d) ρ ends in rigid r;
  (e) `holds .m f` (FrameRigid).
Nothing else differs. (a) and (d) already follow from InstallR (E5
consumes R = Ls++X into ρ). The real loss is (b), (c), (e). The live code
skips `Fail` labels in (c) (Frames.purs `framed`); the Lean `Framed`
does not. This is a named difference in the model.

Read for Finding A's side conditions: operation, declared-type field and
label-argument types resolve with no ambient row (Resolve/Effect.purs:53,
58; Resolve/Types.purs:115; Signature.purs:49-51). So ϱ cannot hide there.

## Part 2. Statements

### HP1

H′ is exactly "emptying ϱ gives a widening". STATIC. Derived
candidate.
For every handler signature f with R = ⟨Ls, rigid ϱ⟩:
H′(f,ϱ) if and only if, for every σ and every ⟨Y,u⟩, the instance of f
(D5) is a widening (D6) of the instance of f∅ under σ.
Rests on: D1-D6. Forward: σ only changes R's tail. Backward: take
σ(ϱ) = one label; an occurrence elsewhere then differs.
Nearest weaker hypothesis: also allow ϱ as the tail of f's own row.
Emptying then only shrinks the arrow's row, which Fig. 4 also allows.
So `fn mk(): Handler(Ask with ...s) with ...s` looks safe and H′ is not
the weakest hypothesis. Nearest bad variant: allow ϱ in L's arguments.
x1 separates.

### HP2

Exact difference between the two tails. STATIC. Derived candidate.
For all f, m, Ls, X, t, ρ: the installed-C and Framed conditions hold
for ⟨bare Ls ++ bare X, t⟩ if and only if they hold for ⟨bare Ls,
closed⟩, bare X is well keyed, and D9 (a)-(e) hold.
Rests on: `partnersGo` runs left to right, so partners of the prefix
do not change. Corollary: R's tail is never weaker than the fresh one.
Separates: k2f/k2o ((e) refuses k2o); x1/x1c ((b) refuses x1c).

### HP3

When the handler may abort anyway, only assumption edges differ.
STATIC. Derived candidate.
If in addition `holds .m m` and `holds m f`, then D9 (c) and (e) hold.
With InstallR, only (b) remains.
Rests on: M is the top mark. It is P8 made exact. Without `holds .m m`
it is false: k2f has a nofail handled label and needs (e) dropped.

### HP4

The empty instance. STATIC. Derived candidate. THE KEY STATEMENT.
For every ϱ and every list of completed obligations os: if every o in
os is `OblOK`, then every `cut ϱ o` is `OblOK`.
Case check:
- equal: tails equal before are equal after; keys, ranks and marks do
  not change.
- consume: if s ended in ϱ it is now closed and the tail condition is
  vacuous. If s ends in another variable, ρ's tail is not ϱ.
- handlerLit: `aborts` can only become false.
- install: a cut C tail drops its two conditions.
- defer, entry, failConcrete: unchanged or easier.
Rests on: `typeHead` never reads an effect tail (to be checked in Lean).
Uses only one-variable, label-free substitution. It is much weaker than
O-SUB (HP8).
Separates: replace "closed" by a row with one label and HP4 is false
obligation by obligation (HP8's example).

### HP5

Clause rows carry no more of a key than Ls, and fit every widening.
STATIC. Derived candidate.
(a) If c is consumed into R = ⟨Ls, closed⟩ or into ⟨Ls, rigid ϱ⟩, then
for every key κ, count_κ(c) ≤ count_κ(Ls).
(b) If s is closed (or its tail is not read) and `ConsumeOK rd s ρ`,
then `ConsumeOK rd s ⟨ρ.labels ++ Z, t⟩` for every well-keyed Z and t.
(c) So for a literal of type ⟨Ls,closed⟩ | ⟨bare Ls,closed⟩ with closed
clause rows, E4 holds at every widening of its type.
Rests on: `E2Row`; appending keeps earlier ranks.
Separates: (b) is false when s ends in a rigid ϱ (Definition 4.2; p7,
recorded). That is why ϱ must be emptied first. Prepending Z instead of
appending is false: ranks move.
Scope: a literal typed inside f. One that reaches f from a callee
outside H′ needs HP8 for the callee's variables.

### HP6

A direct installation needs no widening. STATIC. Derived candidate.
If h' is a widening of h and E5 holds for h' at (f, ρ), then E5 holds
for h at the same (f, ρ).
Rests on: prefix of partners (HP2), and InstallR for a closed R being
plain inclusion (statements E2, F7).
So `with mk() {...}` is justified by f∅'s closed type alone.
Separates: `let h = if b then mk() else other; with h {...}` needs a
common type, so widening is used there and HP6 does not remove it.
The converse is false: k2o's shape.

### HP7

Merges. STATIC. Derived candidate.
HP1 and HP5(c) hold for EVERY ⟨Y,u⟩, not only the closed one. So any
binding of the fresh tail by `if`, `let`, a parameter or a data field
is covered.
This replaces P9 for H′'s side. It no longer needs "binding γ only adds
constraints". The other side keeps its own C, equal to this one by
Definition 4.1(d).
Separates: x1l. Its merge is as unsound as x1, because HP1 fails for
mk, not because of the merge.

### HP8

O-SUB, stated alone. STATIC. Derived candidate, with a correction.
Let σ(ϱ) = ⟨X,t⟩, X well keyed, spliced after the labels. If all of a
declaration's completed obligations hold, they hold after σ, PROVIDED
every installation whose C ends in rigid ϱ also has R ending in rigid
ϱ, with count_κ(C) = count_κ(R) for every κ.
Without the proviso it is false obligation by obligation: C = ⟨[],ϱ⟩,
ρ = ⟨[Log M],ϱ⟩, f = M. The installed-C site reads no tail, so this
passes. With X = [Log N] the pair becomes M ⊑ N and fails.
InstallR rules that ρ out when R ends in ϱ (Definition 4.2). This is
§4 E5's "installed C under Definition 4.2" step, found from the other
side.
H′ itself does NOT need HP8. Uses outside H′ do, in either rule.
Nearest stronger, false: the same with 3.4's rule (`E2RowGe`).

### HP9

Whole-program reduction. STATIC, but UNRESOLVED: it needs a
declarative typing judgment for source programs, which the Lean model
lacks (it has recorded obligations only).
Let B be the judgment where C's tail is always R's tail, and BW be B
plus widening at a function's use. If P is accepted under H′, then P,
with ϱ emptied in every H′ signature, is derivable in BW.
If every H′ result is installed directly, it is derivable in B.
Rests on: HP1, HP4-HP7 per declaration. No induction over calls: all
signatures change at once, so recursion is not a problem.
Separates: aroundBoth and k2f are refused in B with their written
signatures; the claim is about the emptied ones.
Caution: BACKLOG FX034 (recorded) says the live checker cannot install
a handler with a closed clause row. So the twin of k2f may not compile
today. HP9 is about the judgment, not a source rewrite.

### HP10

Reach, corrected. ABOUT RUNS. Unresolved.
Definitions. An activation is one run of one clause. Its OWN EXTENT is
that run, plus activations of frames installed during it (recursively).
Activations of frames already in its starting context are excluded.
Statement: for f under H′, every well-typed P, every run, every value v
returned by f, every installation of v and every activation of a clause
of v: each operation in its own extent that is dispatched to a frame of
the starting context goes to the k-th frame for its key there, with
k ≤ count_κ(Ls).
Rests on: HP9 and the positional invariant (A1, FX008 §3.1) for BW.
Separates: without "own extent" it is false (Finding B). x1 violates
it, because x runs in the clause's own extent.

### HP11

"Inert", for every kind of value. ABOUT RUNS (definition).
v is inert for ϱ at type τ when v belongs to the meaning of
`cut ϱ τ`: the same type with ϱ emptied. By structure:
- function: given arguments in the emptied parameter types, its body
  performs only its row's written labels, by rank, and returns a value
  in the emptied result type;
- partial application: as the remaining function type;
- handler: every clause, on arguments in the emptied operation types,
  reaches only C's written labels, by rank;
- data and records: every field is inert at its field type;
- a type variable: any value (it is opaque).
This needs a semantic model. HP1-HP8 do not need the notion. The old
definition ("performs nothing through ϱ") covers functions only and
misses h1.

### HP12

Conditional abort safety. The implication is STATIC given HP9; the
conclusion is ABOUT RUNS and unresolved.
If no BW-derivable program ends a deferred expression in a typed abort,
then no program accepted under H′ does.
Gaps, all of them:
G1. HP9 needs a source judgment and a proof.
G2. Abort safety of B is unproved ([FX008-5], A1). The fallback has
    this same gap. It is not a cost of H′.
G3. Abort safety of BW over B: widening at merges. This is all H′ adds.
G4. HP8 for uses outside H′. Again, not a cost of H′.
G5. The live compiler against the recorded obligations (U6, U7).
    Definition 4.2 at c into C is not what the live code checks.
G6. P2's copies claim: handler values flow only by type equality.

Completeness (reasoned). H′ refuses c1 and x1z though they look correct.
HP1 explains both: emptying ϱ changes Ls's or L's arguments. No
signature-only rule can accept x1z, since x1 has the same signature.
c1 is different: x2m3's refusal suggests a signature with ϱ in Ls's
arguments alone may be safe under Definition 4.2, but that rests on a
restriction the author has not made final.

## Part 3. Restrictions table

| Topic | In the definitions | Compared with the language |
|---|---|---|
| Recursion | HP9 changes all signatures at once | none for the static part; a run-time proof needs step counts |
| Runs | HP1-HP8 say nothing about runs | the real claim is HP12 |
| Completed rows | no holes, no flexible variables | inference and settling left out; hole default U4 open |
| Records with several tails | not in D2 or D4 | O6 is proposed only; record tails hold fields, not effects |
| An operation's own `with` row | absent | parsed, then dropped (FX032); H′ must be revisited if it gains meaning |
| An operation's own row variable | absent | E_UNBOUND when written (y1, recorded) |
| Handler nested in a result | C is R's alias (rule J); no fresh tail | same as live: `ownClauses` acts on the top level only |
| Result is an arrow returning a handler | no fresh tail | same as live |
| Bare function reference | widening acts under the arrow's result | same `openedUse`; needs the arrow case of D6 |
| Partial application | as a bare reference | reasoned; not traced |
| Constructors | no fresh tail | same as live |
| Marks | opaque except `holds` | `nofail(k)` kept as a term; opening of m taken from E3 |
| `Fail` labels | keyed by payload head | the live frame edges skip them; Lean `Framed` does not |
| Console | an ordinary label marked N | user Console handlers (FX011, D001) reopen this |
| Widening | added | not in the language; proof device only |
| Resumptions, mutable state | absent | absent (language.md:364, 575); adding either reopens H′ |

The last row matters. State would let a clause keep a value from one run
to another. General resumption would let a later run see an earlier
continuation. Neither exists today.

## Part 4. Attempts to refute H′

For each: could a ϱ-typed value that performs something reach a clause?
Reasoned unless marked.

1. Operation argument, Ls result, parameter, value from E: these are the
   known channels. H′ excludes each.
2. A type variable: `mk(): Handler(Box(a) with ...s)`, with the caller
   choosing `a` as a deferring function. The clause cannot call an `a`.
   It can pass it to an operation in Ls, say Call(a). That handler's
   clause is typed in the caller, with Log in its own row. No escape.
3. A type variable plus a parameter that uses it:
   `mk(call: a -> Unit): Handler(Box(a) with ...s)`. The unwritten arrow
   row is the ambient variable, not s; calling it gives a clause row
   ending in the wrong variable, refused. With no written tail on the
   result, both are the ambient variable and it occurs in a parameter.
4. A second row variable: `mk(): Handler(Box(Unit -> Unit with ...t)
   with ...s)`. Calling x gives a clause row ending in t while R ends in
   s. Refused by the tail pass (`ensure`, TailPass.purs, read).
5. A row hidden in a declared type: fields resolve with no ambient row
   (Resolve/Types.purs:115, read), so an effect row must be a written
   label or a type argument, and D2 visits arguments.
6. A row hidden in an operation's type: resolved with no ambient row
   (Resolve/Effect.purs:53, 58, read). Nothing to hide.
7. A ϱ-typed value made inside f, from a global function with row `...e`:
   it can mention ϱ and be called, but emptying ϱ types it as pure.
   A check "no variable in scope mentions ϱ" would wrongly refuse
   `{ let k = g(); handler Ask { ask() => k(()) } }`. So the static
   statement must be emptying, not "ϱ is not in the environment".
8. Recursion: mk's own clause installs mk(). Handled by HP9's
   simultaneous change.
9. Merge with a value whose clauses do use its tail (`if b then mk() else
   boxed(...)`): its C carries that tail, and equality links the fresh
   tail to it. More refusal.
10. Nested C-less type meeting a fresh C: rule J equates the fresh tail
    with R's tail. More refusal.
11. Local annotations give C a fresh tail whatever R is (F6). This is a
    second place where a fresh tail is made and H′ is not consulted. The
    value reaching the annotated binder comes by type equality, so its C
    is linked. I found no hole, but this rests on G6. The brief did not
    list it, and it deserves a probe.
12. A payload caught by `handle` in the clause: its type is an argument
    of a `Fail` label, which is in Ls (excluded) or raised in the clause.
13. Rank shift: X holds a key that Ls also holds. Labels append after Ls,
    so ranks of Ls do not move (HP5b).
14. A clause that installs its own handler around a ϱ call: Definition 4.2
    refuses it, and under H′ the callee is empty anyway.
15. Marks: `nofail Log` inside L's arguments with Log in Ls. The mark is
    carried by C's label (mk1, mk2 refused, recorded).

Weakest points, in order: item 11 (annotation tails, through G6); live
code against Definition 4.2 at clause rows into C (G5); and FX010's
E_INTERNAL, which hides the Ls channel from tests.

## Coordinator's checks (2026-12-27)

- HP4's reliance on `typeHead` was read in the model: it returns nothing for
  an arrow or a handler and reads no effect row (Effects/Model/Types.lean:
  131-142). `E2Row`, `Framed`, `HandlerLitOK`, `DeferOK` and `EntryOK` were
  read against the case list of HP4. This is reading, not a proof.
- Part 4, item 11 was run. A handler reaches an annotated lambda parameter
  from a literal, a `let`, an `if`, a function under test, `id`, a data
  value, a parameter or a second annotation. Of 648 combinations of source,
  annotation and signature, 23 are accepted when the operation's argument
  performs `Log` directly, and each prints 99. With `defer` around the `Log`
  all 23 are refused: "defer must not fail, but it performs Log, whose handler
  may fail". The other 625 are refused either way and show nothing.

## Part 5. Recommendation

**Prove first in Lean, in this order.** Sizes are rough guesses, not
measurements.

| Step | Statements | Lines | Why |
|---|---|---|---|
| 1 | HP4 | 150-300 | The key step. If it fails, stop. It reuses `OblOK`, `mapTy`, `E2Row`, `Framed`. |
| 2 | HP5, HP6 | 100-250 | Appending labels keeps ranks. |
| 3 | HP2, HP3 | 100-200 | The exact edge difference. |
| 4 | HP1, HP7 | 150-300 | Needs new `Sig`, `occR`, `cut`, `Widen`. |
| 5 | HP8 | 200-400 | Optional. Not needed for H′; useful to the whole judgment. |

Steps 1-4 total roughly 500-1,050 lines. The roadmap's figure for T5 is
1.2-2.5M tokens if a static statement holds. I have no better basis for a token
figure.

Controls to prove beside them:
- x1's signature fails HP1.
- HP4 fails if "closed" is replaced by a one-label row.
- HP5(b) fails for a rigid source.
- HP8 fails without its extra condition.

**What steps 1-4 would and would not support.** They would justify the
validator checking a recorded fresh tail as recorded, provided it recomputes H′
itself. That justification is relative: H′ is as sound as the base rules plus
widening. It would not support the words "H′ is sound".

**Smallest operational model for HP10-HP12.**
- Terms: functions, application, `let`, `if`, perform, handler literal, `with`,
  `fail`/`handle`, `defer`, recursion.
- State: a stack of frames, each holding a handler value, a frame mark and its
  outer context. A clause runs in the outer context. There are no resumptions.
- Typing: declarative, over completed rows, with Definition 4.2, marks, the
  pair (R | C) and widening.
- Theorem: preservation of "the k-th κ in the row describes the k-th κ frame,
  and an N frame never aborts". Abort safety follows.
- Method: try ordinary preservation and progress first. A step-indexed relation
  (Biernacki et al. 2018) is needed only if "inert" (HP11) itself must be
  proved.
- Leave out records, data and type variables at first, and list them as gaps.
- Size: roughly 1,500-3,000 lines. It would also address [FX008-5] and A1,
  which every program with `defer` relies on. HP9 then costs perhaps 300-600
  lines more.

**The author is asked to decide:**
1. Approve HP1-HP7 as the static statements, with HP8 optional.
2. Accept or refuse a relative result ("H′ adds only widening to the base
   rules") as enough for the validator to stop forcing C's tail. **My
   recommendation:** accept it for the validator, label it relative, and leave
   the FX033 soundness row open.
3. Replace RC-reach's text with HP10.
4. Whether to fund the operational model. **My recommendation:** decide it as
   an FX008 question, not an H′ one.
5. Whether to probe local annotation tails. An annotation's C always gets a
   fresh tail and H′ is not consulted (Part 4, item 11). I found no hole.

**Stop conditions.** HP4 fails in Lean for any obligation kind, or an
annotation probe gives an unsound acceptance.

## Part 6. Rulings

| Decision | Why | Cost if wrong |
|---|---|---|
| Emptying ϱ is the main statement, not parametricity | It is static and fits the Lean model | HP9-HP12 return to P4 |
| Widening is a proof device, not a language rule | No language change was asked for | One definition moves |
| C's fresh tail may be bound to any row, not only closed | Covers merges in one statement | HP7 splits by case |
| RC-reach corrected, not kept | k2f contradicts the wording | None if the old text meant this |
| HP9 labeled unresolved, though static | The Lean model has no source typing | A label changes |
| HP8 kept apart from H′ | H′ does not use it | One dependency added back |
| "Inert" defined but not used in HP1-HP8 | It needs a run-time model | None for the static part |
| The weaker hypothesis noted, not proposed | H′ stays the live rule | Some safe programs stay refused |
| `Fail` handling follows the Lean model, difference named | Reuse of `Framed` | One extra lemma for the live edges |

## Sources

- **Opened:** the local text of Biernacki et al. 2018 (selected parts), and
  Zhang and Myers 2019 (PDF text searched by keyword, not read through).
- **Abstract page only:** Leijen 2014. The remark that Koka displays such types
  as closed is from memory and must be checked before it is cited.
- **Not opened:** Reynolds 1983, Wadler 1989, Leijen 2005, Biernacki et al.
  2019.
- **Repository:** I read the ranges you listed, except that I saw only
  declaration names in most Lean files. HP4's reliance on `typeHead` ignoring
  effect tails is unchecked.
- **Labels:** program verdicts are recorded ones. Every argument for HP1-HP12
  is reasoned.
