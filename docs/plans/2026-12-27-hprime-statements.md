# Rule H′: statements for a returned handler's clause row

Status: statements HP1-HP7 approved by the author 2026-12-27, together with a
Lean proof of HP4 only. HP8-HP12 are recorded, not approved. Approval covers
investigating and proving; it adopts nothing and changes no compiler rule.
Drafted 2026-12-27 by an Opus agent against main at a16f7965, read-only; the
coordinator's additions are marked.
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
  code should then have a closed handler type whose C is the closed fresh
  tail. This would replace the unproved parametricity step P4 for H′, but only
  once HP9, G7 and the positional invariant (A1) are proved as well.
- The static statements do not prove that cleanup never ends in a typed
  failure. HP12 is conditional and lists the gaps found.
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

D0. Settled obligations (revised, review 1). Every static statement is over
hole-free obligations: an `Obl` in which no type or row holds a hole, so
`OblOK` does not depend on the filling. `cutObl ϱ` applies D4 to every type
and row of a settled obligation. A declaration's obligations are taken
together with its own written signature, cut at the same time.

D1. Signature (new). `Sig = { params : List Ty, row : ERow, result : Ty }`
over rigid variables. Its types are written types: no handler type at any
depth owns a C (`none` everywhere), as in the language. A handler signature
has result `handler e as m R none`, with R = ⟨Ls, rigid ϱ⟩. The handled label
L is e with arguments `as` and mark m; Ls are the labels of R.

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

D5. The use's type (revised, reviews 2 and 5). Let σ give every variable of f
an image, with σ(ϱ) = ⟨X, t⟩ (labels X, tail t). Let μ be the use's mark
openings (`openHandlers`): a top-level parameter's handled mark written M, or
the result's written N, may become another mark. Let ⟨Y, u⟩ be what C's fresh
tail is finally bound to; by default Y is empty and u closed. Every row that σ
or Y supplies is well keyed at every depth (`wkRow`), label arguments included,
as the language requires of a concrete row. `keep` is the projection that
generation applies to a copied label
(Generate/Owned.purs `bareLabel`): the mark stays; the arguments go, except
that a `Fail` label keeps enough of its payload for its key: a data payload's
head, any other payload whole.
The opened use's result is
`handler e as (μ m) ⟨Ls++X, t⟩ (some ⟨keep Ls ++ Y, u⟩)`.
With R's tail instead, C is `⟨keep Ls ++ X, t⟩`: X arrives through the tail's
binding and is not projected. Images of `as` and Ls are under σ.

D6. Widening (revised, review 2). `Widen h h'` relates a written instance h =
`handler e as m ⟨Ls,closed⟩ none` to h' =
`handler e as m ⟨Ls++X,t⟩ (some ⟨keep Ls++Y,u⟩)`, for any X, Y well keyed at
every depth and any t, u. The left side's `none` reads as C = R (rule J). An
opened use of a closed signature owns C = ⟨keep Ls, closed⟩ instead; the two
readings agree at every site that reads C, since none reads C's arguments. On
an arrow, widening acts on the final result only. Everywhere else the two sides
are identical as terms, not only `TyEq`. It is a proof device, not a proposed
language rule, and has no run-time code.

D7. Clause rows. A literal has rows c_1..c_n and own mark m. Conditions
(E4): `ConsumeOK (siteReading .clauseIntoR) c_j R`, `ConsumeOK
(siteReading .clauseIntoC) c_j C`, `HandlerLitOK m c_j`.

D8. Installation (E5) under ρ with frame mark f: `ConsumeOK (siteReading
.installR) R ρ`, `ConsumeOK (siteReading .atInstalledC) C ρ`, and
`InstallOK f h ρ`, which is `Framed f m C ρ`.

D9. What the fresh closed tail omits (revised, review 4). Compute `partners`
of ⟨Ls++X, t⟩ in ρ, over the whole list, so that a label of X that repeats a
key of Ls meets a later ρ label. For every occurrence x in the suffix X:
  (a) x has a partner b (its partner is not `none`);
  (b) assumption edge: `holds b.mark x.mark`;
  (c) frame edge: `holds b.mark f`.
If t = rigid r:
  (d) ρ ends in rigid r;
  (e) `holds .m f` (FrameRigid).
Nothing else differs. (a) and (d) already follow from InstallR, which
consumes R = ⟨Ls++X, t⟩ into ρ. The real loss is (b), (c) and (e). The live
code skips `Fail` labels in (c) (Frames.purs `framed`); the Lean `Framed`
does not. This is a named difference in the model.

Read, for the emptying argument: operation, declared-type field and
label-argument types resolve with no ambient row (Resolve/Effect.purs:53,
58; Resolve/Types.purs:115; Signature.purs:49-51). So ϱ cannot hide there.

## Part 2. Statements

### HP1

H′ is exactly "emptying ϱ gives a widening". STATIC. Derived candidate
(revised, reviews 2 and 3).

For every handler signature f (D1) with R = ⟨Ls, rigid ϱ⟩: H′(f,ϱ) if and only
if, for every σ, every μ and every ⟨Y,u⟩, the opened use of f (D5) is a
widening (D6) of the instance of f∅ under the same σ and μ.

Rests on: D1-D6. Forward: σ then only changes R's tail. Backward: take σ(ϱ) =
one label; an occurrence of ϱ anywhere else then differs as a term. Under
`TyEq` in place of identity the converse would be false: arguments inside an
owned C are not read. D1's written types also rule those out.

Nearest weaker hypothesis: also allow ϱ as the tail of f's own row. Emptying
then only shrinks the arrow's row, which Fig. 4 also allows. So
`fn mk(): Handler(Ask with ...s) with ...s` looks safe and H′ is not the
weakest hypothesis. Nearest bad variant: allow ϱ in L's arguments. x1
separates.

### HP2

Exact difference between the two tails. STATIC. Derived candidate.
For all f, m, Ls, X, t, ρ: the installed-C and Framed conditions hold
for ⟨keep Ls ++ X, t⟩ if and only if they hold for ⟨keep Ls,
closed⟩, X is well keyed, and D9 (a)-(e) hold.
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

The empty instance. STATIC. Proved in Lean (`Effects.HP4_holds`).
THE KEY STATEMENT.
For every ϱ and every list of settled obligations os (D0): if every o in
os is `OblOK`, then every `cutObl ϱ o` is `OblOK`.

It is false for obligations with holes if the filling is not cut too: two
arrows with rows ⟨[], rigid ϱ⟩ and ⟨[], hole h⟩, where h is filled by
⟨[], rigid ϱ⟩, are equal before and differ after (review 1).
Case check:
- equal: tails equal before are equal after; keys, ranks and marks do
  not change.
- consume: if s ended in ϱ it is now closed and the tail condition is
  vacuous. If s ends in another variable, ρ's tail is not ϱ.
- handlerLit: `aborts` can only become false.
- install: a cut C tail drops its two conditions.
- defer, entry, failConcrete: unchanged or easier.
Rests on: `typeHead` never reads an effect tail (proved:
`Effects.Empty.keyW_cut`).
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
(c) So for a literal of type ⟨Ls,closed⟩ | ⟨keep Ls,closed⟩ with closed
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

E4 at every widening. STATIC. Derived candidate (revised twice).

Let f meet H′ and let ℓ be a handler literal in f. Suppose that after emptying
ϱ, ℓ's type is `TyEq` to f∅'s result, ℓ's clause rows are closed, and E4 (D7)
holds for ℓ. Then E4 holds for ℓ at every type h' with `Widen` of f∅'s result
to h', whatever ⟨Y,u⟩ is.

Rests on: HP5(c), and E4 being unchanged under `TyEq` (label order across
keys, and R's marks under rule J). Separates: x1l. Its merge is as unsound as
x1, because HP1 fails for mk, not because of the merge.

What it leaves to HP9: a literal whose clause row ends in another rigid
variable (`handler Ask { ask() => k(()) }` with k : Unit -> Unit with ...e);
the other side of an `if` or `let`; and every use in another declaration.

### HP8

O-SUB, stated alone. STATIC. Unresolved; the first draft was false (revised,
review 6).

Let σ(ϱ) = ⟨X,t⟩, X well keyed at every depth (`wkRow`), spliced after the
labels. If all of a
declaration's settled obligations hold, they hold after σ, provided that every
site whose reading ignores the source's tail comes with its companion:
  (i) each installed-C consumption (and `Framed`) with its own InstallR
      consumption; and whenever C ends in rigid ϱ, R does too and count_κ(C) =
      count_κ(R) for every κ;
  (ii) each `atDefer` and `atDeferredRow` consumption with `DeferOK` on the
      same source row, which refuses a rigid tail there.

Without (i) it is false: C = ⟨[],ϱ⟩, R = ⟨[],closed⟩, m = f = M, ρ =
⟨[Log M],ϱ⟩. The installed-C site reads no tail, so this passes. With X =
[Log N] the pair becomes M ⊑ N and fails. Without (ii) it is false: an
`atDefer` consumption of ⟨[],ϱ⟩ into ⟨[],closed⟩ passes, and fails after X =
[Log N]. With X well keyed at the top only it is false as
well: X = [Get(Unit -> Unit with Fail(a))] holds a keyless label inside, and a
type holding it is not `TyEq` to itself. Whether (i) and (ii) are enough is
open. Real packages record these
companions (Strategy/Effects/RecordCompanions.purs); that they always do is
not shown here.

H′ does not need HP8 for ϱ itself. It does need substitution for a function's
other variables, at its uses in other declarations (HP9). Uses outside H′ do, in
either rule. Nearest stronger, false: the same with 3.4's rule (`E2RowGe`).

### HP9

Whole-program reduction. STATIC, unresolved: it needs a declarative typing
judgment for source programs, which the Lean model lacks (it has recorded
obligations only).

Let B be the judgment where a returned handler's C always has R's tail, and
where, as today, a handler type annotated on a lambda parameter has a C whose
tail is its own. Let BW be B plus widening at a function's use. If P is
accepted under H′, then P, with ϱ emptied in every H′ signature, is derivable
in BW.

What a proof must supply (revised, review 7):
- in each declaration, the derivation after emptying its own ϱ (HP4);
- at each use of a function that meets H′, the old instance replaced by a
  widening of the new one (HP1), for calls, bare references, partial
  applications and recursive uses alike;
- at each use of a function that does not, the unchanged instance, with HP8
  wherever its own literal's conditions are needed at the use;
- stability of E4 under a function's other type and row variables: for
  `g(): Handler(Box(a) with Get(a) + ...s)` used at a = Int, something must
  carry E4 from `Get(a)` to `Get(Int)`;
- merges of a returned handler with a literal or with a handler from another
  declaration, and its arrival at an annotated parameter, whose C has a tail
  of its own.

All signatures change at once, so no induction over calls is expected; that
is an argument, not a result. Without the annotation's own
tail the claim is false: k2f's handler passed through
`fn(h: Handler(nofail Ask with Log + ...e)) => with h {...}` would be refused
in BW. Separates: aroundBoth and k2f are refused in B
with their written signatures; the claim is about the emptied ones. Caution:
BACKLOG FX034 (recorded) says the live checker cannot install a handler with a
closed clause row, so the twin of k2f may not compile today. HP9 is about the
judgment, not a source rewrite.

### HP10

Reach, corrected. ABOUT RUNS. Unresolved (revised, review 8).

An activation is one run of one clause. The operations that belong to it are
defined by cause, not by time. They are the operations performed by its own
body, by every function it calls, and by every deferred expression registered
in either. For each such operation that goes to a frame installed by any of
these, or by an inner activation that belongs, the operations of the
activation it starts belong too. When an
operation goes to a frame of the activation's starting context, it belongs;
the activation it starts there, and everything below that, does not.

Statement: for f under H′, every well-typed P, every run, every value v
returned by f, every installation of v and every activation of a clause of v:
each operation that belongs to the activation and goes to a frame of its
starting context goes to the k-th frame for its key there, with
k ≤ count_κ(Ls).

Rests on: HP9, the positional invariant (A1, FX008 §3.1) for BW, and the
correspondence of G7 below. Separates: with every operation performed "during"
the run it is false. In k2f the outer Log handler's clause prints, which is
caused by the outer activation, not by this one. x1's operation does belong
and exceeds the bound; x1 fails H′, so it separates HP10 from the same
statement under the older, weaker hypothesis.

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

Conditional abort safety. ABOUT RUNS, the implication included. Unresolved
(revised, review 9).
If no BW-derivable program ends a deferred expression in a typed abort,
then no program accepted under H′ does.
Gaps, all of them:
G1. HP9 needs a source judgment and a proof.
G2. Abort safety of B is unproved ([FX008-5], A1). The fallback has
    this same gap. It is not a cost of H′.
G3. Abort safety of BW over B: widening at uses and merges, and where it
    meets an annotation's own tail. This is all H′ adds.
G4. HP8 for uses outside H′. Again, not a cost of H′.
G5. The live compiler against the recorded obligations (U6, U7).
    Definition 4.2 at c into C is not what the live code checks.
G6. P2's copies claim: handler values flow only by type equality.
G7. Emptying and widening preserve runs. HP9 gives a typing derivation for a
    changed program. That it runs like P through specialization, dispatch
    and cleanup must be shown. Rows being erased suggests it, no more.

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
  read against the case list of HP4. That was reading, not a proof;
  `Effects.HP4_holds` now proves HP4.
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
| 5 | HP8 | 200-400 | Optional. HP1-HP7 do not use it; HP9 needs it or something like it. |

Steps 1-4 total roughly 500-1,050 lines. The roadmap's figure for T5 is
1.2-2.5M tokens if a static statement holds. I have no better basis for a token
figure.

Controls to prove beside them:
- x1's signature fails HP1.
- HP4 fails if "closed" is replaced by a one-label row.
- HP5(b) fails for a rigid source.
- HP8 fails without each of its two conditions.

**What steps 1-4 would and would not support** (revised, review 10). They
would establish the step inside one declaration: emptying ϱ keeps its
obligations true, and a use is then a widening. They would not justify the
validator to stop forcing C's tail, and not relatively either. That needs HP9,
and a link from an accepted recorded package to a BW derivation. It also needs
new rules for the record (what a fresh tail may be bound to, and that H′ is
recomputed), which replace today's forced-tail checks (Effects/Model/
Placed.lean). So the four programs that wait on H′ would still wait. The words
"H′ is sound" would not be supported.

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

**Decided by the author, 2026-12-27:** HP1-HP7 are the static statements;
prove HP4 first, and bring the result before proving more. Open: a source typing
judgment and an operational model, recommended as an FX008 question, since the
abort safety of every program with `defer` rests on the same missing theorem.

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
| HP8 kept apart from HP1-HP7 | They do not use it; HP9 does | One dependency added back |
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
  effect tails was checked afterwards by the coordinator (above).
- **Labels:** program verdicts are recorded ones. Every argument for HP1-HP12
  is reasoned.

## Review record

Codex, of 9356dfd4 (2026-12-27): "not ready", ten findings, nine major. No
program that H′ wrongly accepts was found. All ten are answered above, each
marked "revised, review n" or in D0. The main effects: HP8 is now unresolved,
HP7 is conditional across declarations, HP12 is about runs, and the claim that
HP1-HP7 would let the validator stop forcing is withdrawn.

Claude (Opus), of eda94c19 (2026-12-27): "approve after fixes", ten findings,
six major. HP2-HP6 stood. All ten are fixed: rows supplied by a use must be
well keyed at every depth (HP1, HP8); HP7 now has a formal conclusion for one
literal; HP9 lists substitution of a function's other variables and the tails
of annotated parameters; HP10 covers frames installed by called functions; the
summary no longer claims more than HP1-HP7 give. The last fixes were not
reviewed again.
