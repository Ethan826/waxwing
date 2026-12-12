# Effects proof dossier: statements round 1 (bridges B1-B4), superseded

**Status:** history; superseded by round 2
(2026-12-11-effects-statements-round2.md).

**Source:** a read-only drafting agent (Fable) and an adversarial review (Opus),
2026-12-11.

Fable draft, read-only, 2026-12-11, against main 202a4fa9 (~215k tokens).
Not approved. Coordinator spot-check: B2's model gap confirmed by reading
(Lean Model/Forcing.lean:17-37 renames holes; PS Complete.purs:110-116
binds the forced tail to the source's whole image via `underRow`).
Paths: Lean under research/composition-proofs/Effects/; PS under
src/Features/Check/Strategy/Effects/.

## Headline findings

1. B1 as worded in §8 is false. I3 (j) covers labels inside package
   images only. Rows judged by obligations also hold labels written in
   the recorded problem; record check 3, record check 5 and E9 keep those
   keyed, not I3 (j). The bridge holds with three legs. No code defect.
2. B2: the obligation-level forcing model (`forceObl`, Model/Forcing.lean:20-37)
   renames hole f to hole s, while the code (`forceAll`, Complete.purs:110-116)
   binds the forced tail to the source's full input image, labels
   included. They agree only when that image is a bare hole. Suspected
   model gap, not a code defect. Lean's package-level `forceAll`
   (Model/Completion.lean:95-102) copies the whole image, so the two Lean
   models disagree with each other.
3. B3: nothing in the model connects a package to an obligation list; the
   missing piece is `under` (Package.purs:151-223). No code defect.
4. E12 is not a separate check in the validator: `judgeOne`
   (Validate.purs:79-89) has seven kinds and no mark obligation; E12's
   mark conditions are already in `OblOK`. The bridge is a corollary of
   H2 once E12 has its own definition.
5. H4 is probably false as stated (inferred, not traced through the
   read-back): Examples/Forcing.lean:38-46 shows the real installed shape
   has a hole that is not source-only.

## Shared model extension (B1, B2, B3)

"Recorded" = what problem generation wrote down, before any package.

```lean
inductive EVar | rigid (k : Nat) | fresh (n : Nat) -- Domain.Recorded.Effect
    EVar
inductive MMark | written (t : Term) | at (pos : Nat) -- MarkRef;
    Package.purs:218-223
inductive MVarT | rigid (k : Nat) | flex (v : Nat)
-- nested inductive, same shape as TyG; a row tail is Option EVar
inductive MTy | base (b) | var (v : MVarT) | arrow (p) (e : MRow) (r)
  | data (t) (as) (rs : List MRow) | handler (e) (as) (mk : MMark) (inf : MRow)
      (cl : Option MRow)
inductive MObl -- Domain/Recorded/Effect.purs Obligation
  | equal (x y : MTy) | consume (site : Site) (marks bare : Bool) (s ρ : MRow)
  | handlerLit (m : Nat) (cs : List EVar) | install (frame : Nat) (h : MTy) (ρ :
      MRow)
  | defer (d : EVar) | entry (r : MRow) | failConcrete (t : MTy) | unsupported
def underTy (P : Pkg) : MTy → Option HTy -- Package.purs:151-172
def underRow (P : Pkg) : MRow → Option HRow -- Package.purs:201-210: labels ++
    image.labels, image.tail
def oblOf (P : Pkg) : MObl → Option Obl -- Consume.purs:66-83; Sites.purs:62-134
def oblsOf (P : Pkg) (ms : List MObl) : Option (List Obl) := ms.mapM (oblOf P)
```

`oblOf` places parts as the code reads them: a consumption's source and
target with reading `siteReading site`; HandlerLit's clause rows only
(Sites.purs:65); Install's recorded handler type and ambient row; Defer's
`row` variable only (Sites.purs:98); `unsupported ↦ none`.

| # | Restriction | Why believed harmless | Challenge example |
|---|---|---|---|
| X9 | Recorded types have no records (as X6); arrow spines read structurally, not by the `stagesOf` loop | `unstages ∘ stagesOf` is the identity (Package.purs:83-98), by reading | A handler type in a record field |
| X10 | An effect variable is a number; paths, roles, provenance dropped. Being forced = membership in `Problem.forced` | Forced.purs:35 decides it from the path; the model takes the result | A `ResultClauses` variable at another path, which check 2's `unforced` refuses (Record.purs:171-174), cannot be written |
| X11 | Only obligations and instance results modeled, not annotations, nodes, ambient and signature tables | ForcedOK and SourceOnly speak of obligations only | A forced tail inside an annotation |
| X12 | Record checks 1, 4, 6 are hypotheses, not transcriptions | They constrain the record, not the reading | An `AtInstalledC` with no owning Install |
| X13 | `judgeOne`'s failure index, `limit` flag and first-failure order dropped (as X5) | Acceptance is "all pass" either way | — |

## B1. Every label read is keyed

1. Assumed today: `R6Hyp` (Statements/Consume.lean:117-120) takes
   `∀ a ∈ s.labels, WellKeyedLab a` (and for ρ when the reading reads
   arguments); `R6_args` (162-164) carries it at eleven sites;
   `WellKeyedLab` at Model/Types.lean:167. The dossier says it comes from
   I3 (j).
2. Extension:
```lean
def labsTy : HTy → List HLab -- every label at every depth
    (MalformedTerms.purs:164-226)
def i3j (P : Pkg) : Bool := -- MalformedTerms.purs:89-93 over keyedParts (65-70)
  every label a of every image of P.types and P.effects with a.ref = .fail has
  (keyW (settled a)).isSome
def payloadOK (conc : List Nat) : MTy → Bool   -- Record.purs:176-184
def rec3 (ms : List MObl) : Bool := -- RecordRefs.purs:139-153; arity 1 from
    Arity.purs:71-79
  every Fail label at every depth of ms has exactly one argument, and payloadOK
      on it,
  with conc = the flex variables v such that .failConcrete (.var (.flex v)) ∈ ms
```
| X14 | `i3j` reads types and effects only; rows map's record fields skipped | X6 | `Fail` inside a record field of a rows image |
| X15 | `rec3` folds check 5's `Fail` arity into check 3 | Only `Fail`'s count matters for keys | `Fail` with two arguments |

3. Statements (all derived):
```lean
def B1a : Prop := ∀ pr P, i3j P = true →
  ∀ x ∈ images (settlePkg (complete pr P)), wkTy (close x) = true
def B1b : Prop := ∀ pr P ms os, i3j P = true → rec3 ms = true →
  oblsOf (complete pr P) ms = some os →
  (∀ t, .failConcrete t ∈ os → OblOK (fun _ => emptyRow) (.failConcrete t)) →
  ∀ o ∈ os, wkObl (fun _ => emptyRow) o = true
def B1 : Prop := (hypotheses of B1b) → ∀ rd s ρ, .consume rd s ρ ∈ os →
  R6Hyp rd.arguments (fillRow ∅ s) (fillRow ∅ ρ)
```
   Plain: once I3 (j), record check 3 and every E9 pass, no consumed row
   holds a keyless label at any depth. Prove B1a/B1b in Lean (structural
   induction like Proofs/Types/Laws.lean:52-60); differential `malformed`
   KeylessFail vs `i3j` and `recordDefect` check 3 vs `rec3` on: one type
   and one effect key, a stage 1 headTypes/rowTypes image with one `Fail`
   inserted at one of six places (effect image top, arrow row, handler R,
   handler C, data row argument, label argument), payload Int / data /
   type hole / rigid / arrow / handler / absent, otherwise passing I3 (a)-(i).
4. Examples: weaker ("image labels only"): recorded `Log(Unit → ⟨Fail(v)⟩ Unit)`
   sits in a consumed row but in no image. Stronger ("I3 (j) alone"): same
   record with `v ↦ Unit → Unit`; I3 (j) passes, consumption `⟨State⟩` into
   `⟨Log(Unit → ⟨Fail(v)⟩ Unit), State⟩` accepted (R2 (iv) shape), label not
   WellKeyedLab; E9 on v then refuses (Sites.purs:132). "Exactly": I3 (j)
   refuses a keyless image no obligation reads (Malformed.purs:6).
   Non-vacuity by decide: `Fail(hole 0)` settles to `Fail(Int)` and passes;
   `Fail(rigid 0)` fails `i3j`; one inhabitant with an argument-carrying label.
5. Code: no failing program. Traced: `labelWith` lists nested labels
   (MalformedTerms.purs:209-221), `keyless` settles arguments first (93);
   recorded payloads rigid/arrow/handler/tailed record are check 3
   defects at every depth (RecordRefs.purs:148-150; Record.purs:151, 176-184);
   completion adds no labels (Complete.purs:83-93, 110-116). Residual: the
   validator judges in recorded order (Validate.purs:57), so a consumption
   can be accepted before the E9 that refuses; final verdict unaffected.
6. Medium; after B3a.

## B2. Real forcing has completion's shape

1. Assumed: `ForcedOK F os` (Model/Forcing.lean:71-73), a hypothesis of
   `H3b_sourceOnly` and `H3b` (Statements/Defaults.lean:64-66, 76-81); F is
   hole pairs; `forceTail` (20-22) renames hole to hole.
2. Extension. `pseudo` is INVENTED (a forced tail has no binding in P_in,
   so it gets a fresh bare hole). Standard alternative: forced tails as
   substitution variables, stated as a row-variable substitution
   (nearest published form: Leijen's unifier property,
   waxwing-papers/l05.txt:397-466).
```lean
def pseudo (pr) (P : Pkg) : Pkg -- each forced f_i ↦ ⟨[], .hole (nextHole P' +
    i)⟩, P' = freshHoles pr P
def sigma (pr) (P : Pkg) : List (Nat × HRow) -- (pseudo hole of f_i, srcImage P
    src_i); Complete.purs:114-115
def substTail (Σ) (ls : List HLab) : HTail → HRow
  | .hole n => match Σ.lookup n with
               | some σ => ⟨ls ++ σ.labels, σ.tail⟩ | none => ⟨ls, .hole n⟩
  | t => ⟨ls, t⟩
def substObl (Σ) : Obl → Obl                     -- as forceObl, with substTail
def ForcedOK' (Σ) (os : List Obl) : Prop :=
  keys Nodup ∧ no key occurs in any image of Σ ∧
  ∀ (n, σ) ∈ Σ, ∀ o ∈ os, every occurrence of n in o is
    (i) the C tail of a handler type whose R is ⟨_ ++ σ.labels, σ.tail⟩, or
    (ii) the tail of an AtInstalledC source, and then some handler type of form
        (i)
         for the same n occurs in os
def placed (pr) (ms : List MObl) : Bool -- check 2: Record.purs:149-150;
    RecordRefs.purs:95-100, 122-126, 134-136
```
   (ii)'s second half is the Install owner check 4 requires
   (RecordCompanions.purs:144-155).
| X16 | `placed` reads obligations only (X11); `ForcedOK'` checks R ends with σ, not an exact copy of the instance result | Code's check is stronger (`elem ty copies.results`, RecordRefs.purs:95) | Right tails, different head |

3. Statements (derived):
```lean
def B2a : Prop := ∀ pr P ms os, oblsOf (pseudo pr P) ms = some os →
  oblsOf (complete pr P) ms = some (os.map (substObl (sigma pr P)))
def B2b : Prop := ∀ pr P ms os, placed pr ms = true → InstallOwned ms →
  oblsOf (pseudo pr P) ms = some os → ForcedOK' (sigma pr P) os
def B2c : Prop := ∀ Σ F os, (∀ p ∈ Σ, p.2.labels = [] ∧ ∃ s, p.2.tail = .hole s
    ∧ (p.1, s) ∈ F) →
  F.length = Σ.length → os.map (substObl Σ) = os.map (forceObl F) ∧ (ForcedOK' Σ
      os → ForcedOK F os)
def H3b' : Prop := ∀ Σ h os fill b, ForcedOK' Σ os → SourceOnly h os →
  Pass (os.map (substObl Σ)) (upd fill h b) → Pass (os.map (substObl Σ)) (upd
      fill h emptyRow)
-- B2-R (refutation, by decide): the renaming model is not the code's forcing in
    general.
```
   H3b' reduces to H2 plus "substitution adds no occurrence of an
   untouched hole"; expected small. Lean for all five; differentials for
   `placed` vs check 2 and `complete`'s effect map vs Lean `forceAll`, on:
   one instance with a handler result; R tail closed/rigid/fresh; C absent,
   closed or the forced tail; source input image `⟨|hole 0⟩`, `⟨Log|hole 0⟩`,
   `⟨Log⟩`, `⟨|rigid⟩` or absent; obligations every subset of {Install of the
   result, its InstallR, its AtInstalledC exact copy, an AtInstalledC not a
   copy, `Equal result result`, an AtCall consumption whose target tail is
   the forced variable}.
4. Examples: B2-R: P_in binds the source to `⟨Log | hole 3⟩`; code gives C
   `⟨Log | 3⟩` (Complete.purs:114-116), renaming gives `⟨ | 3⟩`; with the
   AtInstalledC companion into ρ = ⟨⟩ at hole 3 ↦ ⟨⟩, the code's source
   `⟨Log⟩` is refused and the renamed `⟨⟩` accepted. Without (ii)'s second
   half: os = [consume atInstalledC ⟨|n⟩ ρ], σ = ⟨Log(Unit → ⟨|h⟩ Unit)⟩;
   SourceOnly h os holds vacuously and fails after substitution.
   `placed` needed: `consume atCall ⟨Log⟩ ⟨|f⟩` (Examples/Forcing.lean:62-67).
   Non-vacuity: the real installed shape with a labeled image, by decide.
5. Code: no defect. Forced tails distinct by path (Forced.purs:25-36); a
   source is never forced (RecordRefs.purs:94, 113-115; Record.purs:149);
   a missing source is an I3 (c) refusal (Malformed.purs:110-114).
   Suspected model gap: `forceObl` cannot express a source image with
   labels or a rigid/closed tail, so proved H3b covers the real pipeline
   only when every forcing source is bound to a bare hole. Not traced
   whether read-back packages always bind sources that way.
6. Small to medium after B3a.

## B3. Which obligations are judged, and their positions

1. Assumed: `Pass os fill` (Model/Holes.lean:87-88), `srcObl` (122-129),
   `SourceOnly` (135-136) take `os` as given; H2
   (Statements/Defaults.lean:47-49)
   and H3b quantify over every list; H4 takes `HonestReadBack` as a parameter
   (86-87).
2. Extension (plus the shared definitions):
```lean
def judgeB (Pc : Pkg) : MObl → Bool -- Validate.purs:79-89 on a settled context
def flagsOK (ms) : Bool -- record check 0: Record.purs:108-124, 137-139
def bindHole (h : Nat) (b : HRow) (P : Pkg) : Pkg -- splice b at every tail hole
    h
```
3. Statements (derived):
```lean
def B3a : Prop := ∀ P m, underTy (settlePkg P) m = (underTy P m).map settleTy --
    and rows
def B3b : Prop := ∀ x : HTy, close (settleTy x) = fillTy (fun _ => emptyRow) x
def B3c : Prop := ∀ P ms, flagsOK ms = true →
  ((∀ m ∈ ms, judgeB (settlePkg P) m = true) ↔
   ∃ os, oblsOf P ms = some os ∧ Pass os (fun _ => emptyRow))
def B3d : Prop := ∀ P ms os h b, flagsOK ms = true → oblsOf P ms = some os →
    SourceOnly h os →
  (∀ m ∈ ms, judgeB (settlePkg (bindHole h b P)) m = true) →
  (∀ m ∈ ms, judgeB (settlePkg P) m = true)
```
   B3d needs `fillTy (upd ∅ h (close (settle b))) (underTy P m) = fillTy ∅
   (underTy (bindHole h b P) m)`.
   Polarity: `srcObl` is a definition, H2 already proves it sound; B3c adds
   that `oblOf`'s positions are the ones the code reads. Published
   counterpart: BPPS18's `⟨⟩ ≤ ε` with the arrow rule (Fig. 4,
   waxwing-papers/bpps18.txt:409-422, contravariance at 431); Waxwing's is
   coarser. Lean for B3a-d; differential comparing structures (export
   `underRow`'s PRow), on: ≤2 effect variables, 1 type variable; images
   stage 1 P1 rows with tail closed/rigid/hole 0/hole 1; recorded rows ≤1
   label plus a tail variable; one obligation of each of the seven kinds,
   all 13 sites, flags as the table says and wrong.
4. Examples: without `flagsOK`: AtCall recorded with `marks: false`,
   `⟨Log^N⟩` into `⟨Log^M⟩`; code takes the flag from the record
   (Consume.purs:80-83) and accepts, `siteReading .atCall` refuses.
   Against judging the unsettled package: a source ending in a hole is
   refused by the code (Consume.purs:97-98), accepted by `Pass` at ⟨⟩.
   B3d without SourceOnly: H3's two witnesses.
5. Code: no defect. Consumption reads source and target (Consume.purs:68);
   HandlerLit reads clause rows only (Sites.purs:63-69); Install applies
   rule J (Sites.purs:89); Defer reads `row`, not `enclosing` (96-98).
   HonestReadBack is a different gap: the read-back
   (Strategy/ReadBack/Package.purs)
   stays unmodeled (X7). Suspected: H4 false as stated (a `with`
   installing a function result with open R and owned C puts a hole at an
   R tail, never a source; Examples/Forcing.lean:38-46). Inferred.
6. Medium to large; goes first.

## B4. E12 under the ⟨⟩ default

1. Assumed: §4.3 says E12 is outside `Pass`.
2. Extension (r0-amin-statements.md:1027-1029 defines E12):
```lean
def markConds (fill) : Obl → List (Term × Term) -- (x, y): `holds x y` required
  | .consume rd s ρ => if rd.marks then (Edges keyW (src rd s) (fillRow fill
      ρ)).map
                         (fun p => (p.2.mark, p.1.mark)) else [] --
                             Consume.purs:132-134
  | .handlerLit own cs => one (.m, own) per c ∈ cs with aborts (fillRow fill c)
      -- Sites.purs:69
  | .install f h ρ => (own, f) :: each C partner's (mark, f) ++ [(.m, f)] if C's
      tail is rigid -- Sites.purs:171-199
  | .defer d => (a.mark, .n) per non-Fail label a -- Sites.purs:103-105
  | _ => []
def E12 (os) (fill) : Prop := ∀ o ∈ os, ∀ c ∈ markConds fill o, holds c.1 c.2 =
    true
```
| X17 | E12's equality half not listed; it is TyEq's SameTerm conjuncts | A source-only hole occurs in no `equal` | An R-tail hole in an `Equal` |
| X18 | Marks fixed by the package, not unknowns | Validator has no mark search (Validate.purs:79-89) | J4 |
3. Statements (derived, Lean):
```lean
def B4a : Prop := ∀ os fill, Pass os fill → E12 os fill
def B4b : Prop := ∀ h os fill b, SourceOnly h os → Pass os (upd fill h b) →
  ∀ o ∈ os, markConds (upd fill h emptyRow) o ⊆ markConds (upd fill h b) o
def B4  : Prop := ∀ h os fill b, SourceOnly h os → Pass os (upd fill h b) →
  E12 os (upd fill h emptyRow)                       -- from H2 and B4a
```
4. Examples: B4a's converse false (`consume call ⟨Log⟩ ⟨⟩`: no edge, fails
   structure); E12 not vacuous (`⟨Log^N⟩` into `⟨Log^M⟩`); B4 without
   SourceOnly: Install with C = ⟨Log⟩, ρ = ⟨|h⟩, f = N passes at
   b = ⟨Log^N⟩, fails at ⟨⟩ (partner missing) while E12 holds vacuously.
   Non-vacuity: source-only hole, b = ⟨Log^M⟩ at a call, edges 1 → 0.
5. None found for fixed marks. Limit: `markConds` is the drafter's
   reading of "every edge E2-E6 generate"; exhaustiveness against FX008
   unshown (a2-specification.md:95-97), under U6, P1, J4.
6. Small; parallel with everything.

## Together

New interface definitions: EVar, MMark, MVarT, MTy, MRow, MObl; underTy,
underRow, oblOf, oblsOf; labsTy, i3j, payloadOK, rec3; pseudo, sigma,
substTail, substObl, ForcedOK', placed; judgeB, flagsOK, bindHole;
markConds, E12. `Problem` gains `obls : List MObl` and instance results.
Invented: `pseudo` only.

Proof order: 1 owner writes the interface; 2 B3a, B3b; 3 B3c, with
B4a/B4b/B4 in parallel; 4 B1a then B1b, B1; 5 B2a, B2b, B2c, H3b', B2-R;
6 B3d. Three differentials (I3 (j) and check 3; check 2 and `complete`;
`under` and `judgeB`) once step 1 is fixed.

Existing text to change: the dossier's R6 row and §8 (I3 (j) ⇒ WellKeyedLab
true of image labels only), Statements/Consume.lean:114-116;
Model/Forcing.lean:17-19
("renamed", exact only for a bare-hole image) and H3b's row ("checks
tails, not that the copies are exact" understates: labels differ too);
§4.3 ("E12 is outside Pass"); §8 ("which obligations a package
produces": the record produces them); H4 (Statements/Defaults.lean:83-87),
restate over (pr, P) once B3 lands.

Owner decisions (drafter's recommendation in brackets):
1. Extraction at hole level (images spliced, forcing a row substitution)
   or variable level (exact renaming)? [hole level]
2. SourceOnly judged on P_cu or P_in? [P_cu; keep H3b' as a carry-forward
   lemma and proved H3b as its bare-hole case]
3. May B1 depend on the E9 obligations passing? [yes; false otherwise]
4. E12 with the package's fixed marks, or "some marks exist"? [fixed;
   existential belongs with J4]
5. Model record tables beyond obligations for check 2? [no, X11; the
   differential covers the rest]
6. Differentials compare exported structures as well as verdicts? [yes
   for `under` and `complete`]
7. Attempt H4? [first run the corpus polarity count; expect non-source
   holes wherever a forced result is installed]

---

Not final; B1/B3 still being traced.

IMPORTANT-1 (B2c false as written; inferred, draft 159-160). Hypothesis only
asks each Σ pair's (p.1, s) be in F and F.length = Σ.length. Counterexample:
Σ = [(1,⟨[],hole 2⟩),(1,⟨[],hole 2⟩)], F = [(1,2),(7,9)], os = [.entry ⟨[],hole
7⟩]:
forceObl renames 7→9, substObl leaves 7. Duplicate F keys break it too.
Fix: F = Σ.map with keys Nodup, or Nodup on both plus a bijection.

IMPORTANT-2 (B4: SourceOnly not needed; example wrong; traced Sites.purs:69,
171-199, Consume.purs:121-134; inferred for Lean Edges). markConds lists
conditions only for found partners, aborting rows and rigid tails; setting a
hole to ⟨⟩ only removes trailing labels and closes tails, so
markConds (upd fill h ⟨⟩) o ⊆ markConds (upd fill h b) o for every h. Then
B4a at b gives E12 at ⟨⟩ without SourceOnly. The draft's example (264-266)
concedes E12 holds vacuously at ⟨⟩. Drop SourceOnly (B4 = B4a + monotonicity)
or redefine E12 so a missing partner violates it (duplicates structure).

IMPORTANT-3 (H3b' second-half example refutes nothing; inferred, draft
177-179). After substitution h sits inside a Log argument at an AtInstalledC
site, whose reading ignores arguments and tails (Consume.purs:77), so Pass
can't see h and H3b' holds without (ii)'s second half. The example breaks only
the SourceOnly carry-forward lemma; relabel it or find a reading that reads
the nested h.

MINOR-1 (draft 112): "Malformed.purs:6" is at line 5.
MINOR-2 (draft 119): "completion adds no labels" — forceAll does add the
source image's labels to the forced tail; they are P_in image labels covered
by I3 (j); reword.

# Interim batch 2 (B2 and B3)

IMPORTANT-4 (B2a false without hypotheses on pr; inferred, Lean
Completion.lean:29-37, 87-102 vs draft 135-136, 155-156). Problem.forced
enforces neither distinctness nor order. Counterexamples: (a) source absent
from P: Lean forceAll leaves f unbound, oblsOf complete = none, pseudo binds
f so oblsOf pseudo = some; (b) duplicate forced f with different sources:
foldl prepend shadows, pseudo/sigma pick unspecified; (c) a source that is
itself forced. Code excludes all three (Forced.purs:35; RecordRefs.purs:94,
113-115; Malformed.purs:110-114). Fix: a WellForced pr P hypothesis; sigma
total under it.

IMPORTANT-5 (B3c false for Install; traced Sites.purs:76-82,
RecordCompanions.purs:148-156). The code judges Install only when the
recorded handler is an MHandler; a recorded `install frame (MVar v) ρ` with
v ↦ PHandler fails in the code, but oblOf could map it to .install … and
InstallOK pass. Fix: oblOf install ↦ none unless recorded h is .handler, or
check 4 as a hypothesis.

MINOR-3 (draft 150): (ii)'s second half needs check 2 plus check 4
(RecordCompanions.purs:152-153; RecordRefs.purs:95-100), not check 4 alone.
MINOR-4 (draft 275-279): InstallOwned, wkObl, images, close, srcImage missing
from the interface list; new EVar duplicates Lean ESrc (Completion.lean:22).
MINOR-5: B3d is about P_cu only; complete (bindHole h b P_in) ≠
bindHole h b (complete P_in) when b adds higher holes (Complete.purs:97-102).

Checked fine: B3c's flagsOK example; markConds polarities (Edges pairs are
(source, target), Rows.lean:120); other B2/B3 citations.

# Final verdict (Opus, ~149k): APPROVE AFTER FIXES, nothing blocking

Important: I-1 B2c (F from Σ, Nodup keys); I-2 B2a (WellForced pr P
hypothesis, sigma total); I-3 B3c Install (oblOf ↦ none for non-handler
recorded h); I-4 B4 needs no SourceOnly (restate as B4a + monotonicity,
or make a missing partner a violation); I-5 H3b' second-half example is
for the carry-forward lemma only. Reviewer believes H3b' true as stated.
Minor: M-1 check 2 + check 4; M-2 missing interface names, EVar dup of
ESrc; M-3 B3d is P_cu only; M-4 Malformed.purs:5; M-5 reword completion
labels; M-6 tie X14 to X9 (I3 (j) also scans rows map,
MalformedTerms.purs:70, 179-181).
Passed: B1a/B1b/B1 true, examples distinguish; B2-R correct; B3a/B3b;
markConds polarities; X9-X18 harmless in-model; `pseudo` is standard
substitution composition (relabel from "invented"); all quotations of
existing text accurate; no owner ruling makes a statement false.
