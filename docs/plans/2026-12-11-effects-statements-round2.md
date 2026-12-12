# Effects proof dossier: statements round 2 (bridges, target-position default, H5)

**Status:** draft statements; reviewed "approve after fixes"; not approved.
Owner rulings of 2026-12-11 apply: soundness is proved as early as possible;
guarantees tantamount to a proof, awaiting a proof, are acceptable meanwhile.

**Source:** a read-only drafting agent (Fable), 2026-12-11; adversarial review
by a second agent (Fable). Part 1 is the drafter's full text; Parts 2-4 are the
coordinator's record of the drafter's report.

## Task 0: classifier check — AGREES; step 0A's (c) counts stand
Classifier: oblRead (+ tyOcc, rowAll, rowTop) in
the coordinator's scripts folder (outside the repo):36-91; per-hole rule in
an.js:21-24.
By reading, case by case against Holes.lean:122-136 and Traverse foldTy:
equal, consume, handlerLit, install (rule J), defer, entry, failConcrete
and the occurrence walk all match.
By running: three hand-built lists, 18 holes; Lean `decide (SourceOnly h os)`
and the JS (sliced verbatim) agree on all 18.
Differences by reading (none changes a count): non-MHandler Install (JS
records nothing; matches review fix I-3; all 177 classified packages had
MHandler installs — inference from validate results); JS walks record
fields as non-sources (Lean has none, X6); holes in no obligation counted
by neither. an.js rerun reproduces T1 25/3, T2 195/39, T3 79/26, T4 4/1,
T5 21/6, DA 9/2.
Lean run: the integrate worktree has no built Effects oleans; the agent
concatenated the 11 Model files into scratch X0.lean and checked it with
`lake env lean` (coordinator OK'd).

## Task 1: B1-B4 revised (full text: stmts2-part1-revised-B1-B4.txt)
B2c: F built from Σ (renOf Σ), keys Nodup, Bare Σ; reviewer's
counterexample kept as control. B2a/B2b: WellForced pr P (distinct forced
tails; every source has an image; no source forced; P binds no forced tail
= I3 BindsForced, Malformed.purs:89-91); sigma total. B3c: oblOf maps a
non-handler recorded install to none. B4 = B4a + B4b (closing any hole only
removes mark conditions; no SourceOnly, no Pass hypothesis); B4 adds no
acceptance condition beyond E1-E9. H3b′_sourceOnly named; no example known
separating H3b′ from H3b′ without ForcedOK′'s last clause. pseudo = standard
substitution composition (l05.txt:397-401). M-1..M-6 applied; ESrc reused;
imagesTy, imagesRow, wkObl, InstallOwned defined; `close` dropped by
restating B3b as fillTy fill (settleTy x) = fillTy ∅ x (agent's
simplification — flag for owner); ForcedOK′ now a counting definition.
Not machine-checked; B4b and carry-forward truth are hand inferences.

## Tasks 2 and 3, headline (check-in 3)
Task 2 target-position default: no unconditional theorem. "If any filling
passes, the ⟨⟩ default passes" is false at a target (H3's `consume call
⟨Log⟩ ⟨|h⟩`); entry-tail shape `[consume call ⟨Console⟩ ⟨|0⟩, entry ⟨|0⟩]`
passes at 0 ↦ ⟨Console⟩, fails at ⟨⟩. Generation fixes hole shape, not
whether needed labels are written in front.
- W1 (derived, main): Pass os fill → Written os → Pass os ∅; Written =
  decidable check that labels written before holes suffice (each source
  label has its rank partner among the target's written labels; rigid
  source tail meets a rigid target tail, not a hole; equality-compared rows
  have equal written key counts, recursively). W1-nec: Pass os ∅ → Written
  os (exact condition). The default can wrongly refuse only for a missing
  written partner or a hole-against-rigid tail.
- Bounded check (grammar fixed first): one obligation (consume, 5 readings,
  or Install); rows ≤2 labels from {Log^N, Log^M, Ask, Fail(Int)}; tails
  closed/rigid 0/hole 0/hole 1; 36 fillings. 1,778,112 cases; 275,118 pass
  at the filling; 0 violate "Written ↔ passes at ⟨⟩"; 39,592 real losses,
  all failing Written. Top-level fragment only; nested part by hand.
- W2 (derived): if any filling passes, the package with that filling
  spliced in passes at the default; no declaration is made uncertifiable;
  burden on the package producer.
- W3 (unresolved, corpus-checked): honest read-back packages are Written
  (today's consumption = row unification with a throwaway tail,
  Check/Consume.purs consumeLabelsWith, Leijen's uni-row step writing the
  missing label into the tail's binding); needs a model of today's
  unifier (X7); 165/165 satisfy it by W1-nec.
- Not recommended: validator picking non-empty fillings at targets (solver
  in the trusted surface; W2 makes it unnecessary). No suspected defect.
Task 3 H5: built program reads the package only via witnessOf =
bindingsOf problem (erase P_cu) (Complete.purs:57-61); erase drops rows and
marks. H5a erase∘settle = settleRT∘erase; H5b witness at defaults is that
erasure; H5c erasure commutes with reading a recorded type through the
package; H5d erasure of a type is the same under every filling of effect
holes. All four provable (a/b/d need settleRT + Binding; c needs erased
recorded type + RT substitution). Not provable on any current model: build
and lowering read only the witness (G-effect-rows, a differential); G0
accepts the completed erasure (J2); dynamic meaning (J-sound). Withdraw the
existing Lean H5 (iff with a Built parameter).

## FINAL (Fable, measured 263k tokens). Part 1 full text: stmts2-part1-revised-B1-B4.txt
Lean note: the integrate worktree has no built Effects library; the proofs
round needs a real build. Scratch files copied to
the coordinator's scripts folder (outside the repo) (X0.lean, x0.mjs classifier
check; X2.lean
W1 bounded check; Model.inc concatenated model).

## Part 2: target-position default
Rejected formulations: least-solution "some filling passes ⇒ default passes"
(false: entry-tail shape [consume call ⟨Console⟩ ⟨|0⟩, entry ⟨|0⟩]);
class-scoped (false without a coverage hypothesis); per-hole "balanced"
polarity (true but covers too little: T1 target occurrences are mostly
AtFail 7, AtPerform 6 with no matching source).
Definitions (new, ours): "written labels" = labels in front of the tail in
P_cu's reading (every hole ⟨⟩).
  keyH (keyW at ∅; keys don't depend on fillings, Package.purs:233-245)
  wrTy/wrRow (mutual, follows tyEqB): per key equal written counts; not
    (one tail hole, other rigid); if args, wrTy on rank-pair arguments;
    handler: args, R vs R, clause row vs clause row (rule J)
  allFound s ρ: every written label of s has its rank partner among ρ's
  rigidKept s ρ: s.tail = rigid r → ρ.tail = rigid r
  wrObl: equal → wrTy; consume → allFound && (!tail || rigidKept) &&
    (!arguments || wrTy on written rank pairs); install → allFound c ρ &&
    rigidKept c ρ for the clause row c; others true
  Written os := ∀ o ∈ os, wrObl o
Statements:
  W1 (derived, main): Pass os fill → Written os → Pass os ∅
  W1_nec (derived): Pass os ∅ → Written os
  W1_R (refutation): ¬ ∀ os, (∃ fill, Pass os fill) → Pass os ∅
  W1_src (derived control): (∀ h, SourceOnly h os) → Pass os fill → Written os
  W2 (derived): flagsOK ms → oblsOf Pcu ms = some os → Pass os fill →
    ∃ os', oblsOf (bindAll (asH fill) Pcu) ms = some os' ∧ Pass os' ∅
    (caveat: doesn't re-run I3 or G0; M-3 caveat applies)
  W3 (UNRESOLVED, corpus-checked): HonestReadBack os → Written os
    (basis: today's consumption = row unification with a throwaway tail,
    Check/Consume.purs consumeLabelsWith = Leijen's row step l05.txt:443-447,
    Theorem 1 :464-466; needs models of today's unifier and read-back (X7)
    and U6/P1; 165/165 Written by W1-nec; propose a corpus gate + mutant)
Examples: weaker (H2 source-only) separated by `consume call ⟨Log⟩
⟨Log | h⟩`, h ↦ ⟨Ask⟩; stronger (no Written) = W1_R with `consume call
⟨Log⟩ ⟨|h⟩`; each Written clause needed (rigidKept: ⟨|rigid 0⟩ into ⟨|h⟩;
install C=⟨Log⟩, ρ=⟨|h⟩, f=N; equality: Unit →⟨|h⟩ Unit vs Unit →⟨Log⟩ Unit).
Bounded check (grammar fixed first; X2.lean): single obligations, consume
under atCall/atInstalledC/atDefer/installR/clauseIntoC or unowned Install
with f ∈ {N, M}; rows 0-2 labels from {Log^N, Log^M, Ask^N, Fail(Int)};
tails closed/rigid 0/hole 0/hole 1 (84 rows); 36 fillings: 1,778,112 cases;
275,118 pass at filling; 0 violate wrObl ↔ passes at ⟨⟩; 39,592 losses all
fail wrObl. Top-level only; nested equality by hand.
Suspected defects: none. Design alternative (validator picks fillings at
targets): not recommended (solver in trusted surface; least fillings not
unique; W2 makes it unnecessary). W statements are completeness; soundness
is Part 3.

## Part 3: H5 (soundness)
Code (read): validatedBy (Strategy/Substitution.purs): G0 on erase (settle
P_in); complete once; judgeObligations on settledOf completed; compiledFrom
→ witnessOf = bindingsOf problem (erase (completedPackage completed))
(Complete.purs:57-61), offered if coverage accepts. erase drops every row
and mark (Package.purs:61-81). build (Domain/Elaborating/Build.purs);
lowering defaults a type hole to Int, hole tail to no tail
(Specialize/Lower.purs:53; certify-argument C1); rows erased before Go
(Lower.purs:42; Seeds.purs:77) — read, not traced through every Specialize
module.
Extension: settleRT; Binding (free n | inline t); bindingOf; readB;
witnessSub; eraseM (Generate/Elab/Recorded.purs recordedWith); substRT.
  H5a (small): eraseSub (settlePkg P) v = (eraseSub P v).map settleRT
  H5b (small): (v, s) ∈ pr.flex → FlexSortsApart pr P →
    (witnessSub pr (complete pr P) v).map (readB s) = eraseSub (complete pr P) v
  H5c (medium): underTy P m = some x → substRT (eraseSub P) (eraseM m) = some
  (eraseTy x)
  H5d (small): eraseTy (fillTy fill x) = eraseTy (fillTy fill' x) ∧
    eraseTy (fillTy fill x) = eraseTy (settleTy x)
  Corollary H5-types: the types the validator compared are, after dropping
  rows and marks, exactly lowering's types.
Examples: H5a mutant (lowering defaults hole to Unit, settle to Int); H5b
weaker ("variables P_in binds") separated by a completion-bound fresh hole;
H5c without underTy hypothesis false; H5d stronger ("judgment independent
of filling") false = H3.
Stays a differential (H5e): build/lowering read only the witness and no
rows/marks (corpus check: lowering output unchanged when rows → ⟨⟩, marks →
N; mutant reads a row; closes part of G-effect-rows); settleRT vs lowering
on every corpus hole. Not closed: J2 (G0 accepts the completed erasure;
Substitution.purs "Owed (Task 15)"); J-sound (no dynamic model, X4).
Withdraw Lean H5 (iff with Built) and H4.

## Part 4
New definitions: Part 1 (shared model, B1-B4 helpers), Part 2 (keyH, wrTy,
wrRow, allFound, rigidKept, wrObl, Written, bindAll, asH), Part 3 (settleRT,
Binding, bindingOf, readB, witnessSub, eraseM, substRT). Invented: Written
and its parts only.
Restrictions X9-X22 (X19: W1 sends all holes to ⟨⟩ at once; X20: Written
reads keys at ∅; X21: build/lowering unmodeled, Named uninhabited; X22:
records nested in types omitted).
Proof order: 1 owner writes interface (Effects library must be built); 2
B3a, B3b; parallel B4a/B4b/B4, H5a, H5d; 3 B3c; 4 B1a, B1b, B1; 5 B2a,
B2b; B2c, H3b′_sourceOnly, H3b′, B2-R; 6 B3d + W2; 7 W1 (row lemma small;
downward equality lemma TyEq(fill x)(fill y) → wrTy x y → TyEq(∅x)(∅y)
medium-large, D3-shaped, costliest; assembly medium), W1-nec, W1-src,
W1-R; 8 H5b, H5c. Differentials: I3(j)+check 3; check 2 + complete; under +
judgeB; settled vs lowering (H5e); corpus gate for W3. No token figure.
Text changes (quoted in report): dossier §4.3 H4, H5, E12 sentence, H3b
row, add W1..W3 after H3; §4.2 R6 row; §8 four bridges; §10 schedule; §11
unresolved list; Lean Statements/Defaults.lean H4/H5 withdraw + add W3;
Model/Forcing.lean:17-19; Statements/Consume.lean:114-116; step0a note
(classifier now cross-checked).
Owner decisions (recommendation):
1 accept W1 + W1-nec as the meaning [yes]
2 keep the validator's ⟨⟩ default, no filling at targets [yes]
3 W3: corpus gate now vs model today's unifier + read-back [gate now;
  proof needs X7 lifted, large separate round]
4 accept Written as new invented machinery [yes, after extending the
  bounded check to arguments and equal]
5 H5 split H5a-d (proved), H5e (differential), J2 + J-sound named open;
  withdraw Lean H4, H5 [yes]
6 include H5c now [yes]
7 J2 this round [no, separately; record H5 doesn't close it]
8 B3b without `close` [accept]
9 keep ForcedOK′'s last clause [keep]
10 B4 = B4a + monotonicity [yes]
11 authorize H5e lowering differential [yes, after statement approval]

---

PART 1. B1-B4 REVISED (statements only; all of I-1..I-5 and M-1..M-6 applied)

Paths: Lean under research/composition-proofs/Effects/; PureScript (PS) under
src/Features/Check/Strategy/Effects/. "Recorded" = what problem generation
wrote down, before any package. P_in = the input package; P_cu = complete P_in
(fresh holes added, forced tails bound), not yet settled; P_c = settle P_cu.
"Image" = what a package binds a variable to.

1.0 Shared model extension (B1, B2, B3)

  -- M-2: the recorded effect variable reuses ESrc (Model/Completion.lean:22);
  -- no new EVar type.
  inductive MMark | written (t : Term) | at (pos : Nat)      -- MarkRef;
  Package.purs:218-223
  inductive MVarT | rigid (k : Nat) | flex (v : Nat)
  -- nested inductive with TyG's shape; a row's tail is Option ESrc
  inductive MTy | base (b) | var (v : MVarT) | arrow (p) (e : MRow) (r)
    | data (t) (as) (rs : List MRow)
    | handler (e) (as) (mk : MMark) (inf : MRow) (cl : Option MRow)
  inductive MObl                                 -- Domain/Recorded/Effect.purs
  Obligation
    | equal (x y : MTy) | consume (site : Site) (marks bare : Bool) (s ρ : MRow)
    | handlerLit (m : Nat) (cs : List ESrc) | install (frame : Nat) (h : MTy) (ρ : MRow)
    | defer (d : ESrc) | entry (r : MRow) | failConcrete (t : MTy) | unsupported
  def underTy  (P : Pkg) : MTy  → Option HTy     -- Package.purs:151-172
  def underRow (P : Pkg) : MRow → Option HRow    -- Package.purs:201-210: labels
  ++ image.labels, image.tail
  def oblOf (P : Pkg) : MObl → Option Obl        -- Consume.purs:66-83;
  Sites.purs:62-134
  def oblsOf (P : Pkg) (ms : List MObl) : Option (List Obl) := ms.mapM (oblOf P)
  -- names the draft used without defining (M-2):
  def imagesTy  (P : Pkg) : List HTy  := P.types.map (·.2)
  def imagesRow (P : Pkg) : List HRow := P.effects.map (·.2)
  def wkObl (fill : Nat → ERow) : Obl → Bool     -- wkTy / wkRow of every filled
  type and row the obligation carries
  def InstallOwned (ms : List MObl) : Prop       -- record check 4, Install row
  only: each
     -- `consume .atInstalledC _ _ s ρ` in ms has an `install _ (.handler _ _ _
     inf cl) ρ` in ms
     -- with s = cl.getD inf (RecordCompanions.purs:148-155, 107-119)
  -- srcImage already exists (Model/Completion.lean:79). `close` is dropped: see
  B3b.

oblOf, case by case, as the code reads the parts:
- consume: source and target by underRow, reading `siteReading site`.
- handlerLit: mark at position m from P.marks; clause rows only, each the image
  of its variable (Sites.purs:63-69).
- install (I-3): `oblOf P (.install frame h ρ) = none` unless the RECORDED h is
  `.handler ..`. The code judges Install only for a recorded MHandler and
  refuses
  anything else at check 0 (Sites.purs:76-82), even when the package binds a
  variable to a handler type. For a recorded handler: frame mark from P.marks,
  underTy h, underRow ρ.
- defer: its `row` variable only, not `enclosing` (Sites.purs:96-98).
- unsupported ↦ none.

Restrictions (new rows):
| X9  | Recorded types have no records (as X6); arrow spines read structurally, not by the `stagesOf` loop | `unstages ∘ stagesOf` is the identity (Package.purs:83-98), by reading | A handler type in a record field |
| X10 | An effect variable is an ESrc number; paths, roles, provenance dropped. Being forced = membership in `Problem.forced` | Forced.purs:35 decides it from the path; the model takes the result | A `ResultClauses` variable at another path, which check 2's `unforced` refuses (Record.purs:171-174), cannot be written |
| X11 | Only obligations and instance results are modeled, not the annotations, nodes, ambient and signature tables (owner ruling 5) | ForcedOK′ and SourceOnly speak of obligations only | A forced tail inside an annotation |
| X12 | Record checks 1, 4 (beyond InstallOwned), 6 are hypotheses, not transcriptions | They constrain the record, not the reading | A ClauseIntoC with no owning HandlerLit |
| X13 | `judgeOne`'s failure index, `limit` flag and first-failure order dropped (as X5) | Acceptance is "all pass" either way | none |

1.1 B1. Every label read is keyed

Assumed today: `R6Hyp` (Statements/Consume.lean:117-120) takes
`∀ a ∈ s.labels, WellKeyedLab a`; the dossier says it comes from I3 (j). That is
true of labels inside package images only. Rows judged by obligations also hold
labels written in the recorded problem; record check 3 and the E9 obligations
keep those keyed. Owner ruling 3: B1 may depend on E9 passing.

  def labsTy : HTy → List HLab        -- every label at every depth
  (MalformedTerms.purs:164-226)
  def i3j (P : Pkg) : Bool            -- MalformedTerms.purs:89-93 over
  keyedParts (65-70): every
     -- label a, at every depth of every image in P.types and P.effects, with
     a.ref = .fail has
     -- (keyW (a with its arguments settled)).isSome
  def payloadOK (conc : List Nat) : MTy → Bool   -- Record.purs:176-184
  def rec3 (ms : List MObl) : Bool    -- RecordRefs.purs:139-153; arity 1 from
  Arity.purs:71-79:
     -- every Fail label at every depth of ms has exactly one argument and
     payloadOK on it, with
     -- conc = the flex variables v such that `.failConcrete (.var (.flex v))` ∈
     ms

| X14 | `i3j` reads the types and effects maps only. The code's I3 (j) also scans the rows map (MalformedTerms.purs:70, 179-181); the model omits it because recorded and package types have no records (X9, X6) (M-6) | A `Fail` label inside a rows-map field cannot be reached by a modeled obligation | `Fail` inside a record field of a rows image |
| X15 | `rec3` folds check 5's `Fail` arity into check 3 | Only `Fail`'s argument count matters for keys | `Fail` with two arguments |

Statements (all derived):

  def B1a : Prop := ∀ pr P, i3j P = true →
    (∀ x ∈ imagesTy  (settlePkg (complete pr P)), wkTy  (fillTy  (fun _ =>
    emptyRow) x) = true) ∧
    (∀ x ∈ imagesRow (settlePkg (complete pr P)), wkRow (fillRow (fun _ =>
    emptyRow) x) = true)
  def B1b : Prop := ∀ pr P ms os, i3j P = true → rec3 ms = true →
    oblsOf (complete pr P) ms = some os →
    (∀ t, .failConcrete t ∈ os → OblOK (fun _ => emptyRow) (.failConcrete t)) →
    ∀ o ∈ os, wkObl (fun _ => emptyRow) o = true
  def B1 : Prop := ∀ pr P ms os, (hypotheses of B1b) → ∀ rd s ρ, .consume rd s ρ
  ∈ os →
    R6Hyp rd.arguments (fillRow (fun _ => emptyRow) s) (fillRow (fun _ =>
    emptyRow) ρ)

Plain words: once I3 (j), record check 3 and every E9 pass, no row an obligation
reads holds a keyless label at any depth.

Examples. Weaker variant ("image labels only"): recorded
`Log(Unit → ⟨Fail(v)⟩ Unit)` sits in a consumed row but in no image. Stronger
variant ("I3 (j) alone suffices"): the same record with `v ↦ Unit → Unit`;
I3 (j) passes, the consumption `⟨State⟩` into `⟨Log(Unit → ⟨Fail(v)⟩ Unit),
State⟩`
is accepted (R2 (iv)'s shape), the label is not WellKeyedLab, and E9 on v then
refuses (Sites.purs:132). "Exactly the labels read" is false the other way:
I3 (j) refuses a keyless image no obligation reads (Malformed.purs:5) (M-4).
Non-vacuity, by `decide`: `Fail(hole 0)` settles to `Fail(Int)` and passes;
`Fail(rigid 0)` fails `i3j`; one inhabitant with an argument-carrying label.

Code facts (read, no defect found): `labelWith` lists nested labels
(MalformedTerms.purs:209-221); `keyless` settles arguments first (93); recorded
payloads that are rigid, arrow, handler or tailed record are check 3 defects at
every depth (RecordRefs.purs:148-150; Record.purs:176-184). (M-5, reworded)
Completion adds no label that is not already in a P_in image: fresh holes carry
no labels (Complete.purs:83-95), and forcing copies its source's input image,
labels included, onto the forced tail (Complete.purs:110-116); those labels are
P_in image labels, which I3 (j) has already scanned. Residual: the validator
judges in recorded order (Validate.purs:57), so a consumption can be accepted
before the E9 that refuses; the final verdict is unaffected.

Differential: `malformed` KeylessFail against `i3j`, and `recordDefect` check 3
against `rec3`. Grammar (fixed here): one type key and one effect key; a stage 1
headTypes/rowTypes image with one `Fail` inserted at one of six places (effect
image top, arrow row, handler R, handler C, data row argument, label argument);
payload Int / data / type hole / rigid / arrow / handler / absent; otherwise
passing I3 (a)-(i).
Size: medium. After B3a.

1.2 B2. Real forcing has completion's shape

Assumed today: `ForcedOK F os` (Model/Forcing.lean:71-73), a hypothesis of
`H3b_sourceOnly` and H3b. F is a list of hole pairs and `forceTail` renames a
hole to a hole. The code binds the forced tail to its source's whole input
image, labels included (Complete.purs:110-116). The two agree only when that
image is a bare hole. Owner ruling 1: extraction is at hole level, images are
spliced, forcing is a row substitution.

`pseudo` (relabeled per the review): NOT invented. It is ordinary substitution
composition: a binding f ↦ t is factored as f ↦ α (α a fresh variable) followed
by the substitution [α ↦ t], so that P_cu's reading is Σ applied after the
pseudo package's reading. Nearest published form: Leijen's unifier property,
where a most general unifier is one every other unifier factors through as
θ′ ∘ θ (waxwing-papers/l05.txt:397-401; soundness theorem at 464-466). B2a is a
statement about our code, so its label is "derived"; the construction is
standard.

  -- I-2 / review I-4. What the code guarantees before completion runs.
  def WellForced (pr : Problem) (P : Pkg) : Prop :=
    (pr.forced.map (·.1)).Nodup ∧                                  --
    Forced.purs:35: one per instance path
    (∀ p ∈ pr.forced, (srcImage P p.2).isSome = true) ∧            --
    Malformed.purs:5-12 (a missing source is a missing key)
    (∀ p ∈ pr.forced, ∀ n, p.2 = .fresh n → n ∉ pr.forced.map (·.1)) ∧  -- a
    source is never forced: RecordRefs.purs:94, 113-115; Record.purs:149-150
    (∀ p ∈ pr.forced, (P.effects.lookup p.1).isNone = true)        -- I3
    BindsForced, Malformed.purs:89-91
  def pseudo (pr) (P : Pkg) : Pkg   -- freshHoles pr P, plus each forced f_i ↦
  ⟨[], .hole (nextHole (freshHoles pr P) + i)⟩
  def sigma (pr) (P : Pkg) : List (Nat × HRow) :=    -- total; (pseudo hole of
  f_i, srcImage P src_i)
    (pr.forced.zipIdx).filterMap fun (p, i) =>
      (srcImage P p.2).map fun img => (nextHole (freshHoles pr P) + i, img)
    -- under WellForced every source has an image, so no entry is dropped and
    -- (sigma pr P).length = pr.forced.length
  def substTail (Σ : List (Nat × HRow)) (ls : List HLab) : HTail → HRow
    | .hole n => match Σ.lookup n with
                 | some σ => ⟨ls ++ σ.labels, σ.tail⟩ | none => ⟨ls, .hole n⟩
    | t => ⟨ls, t⟩
  def substObl (Σ) : Obl → Obl                   -- as forceObl, with substTail
  (mapTy / mapRow)
  def endsWith (σ : HRow) (r : HRow) : Bool      -- r = ⟨_ ++ σ.labels, σ.tail⟩
  def forcedObl' (n : Nat) (σ : HRow) : Obl → Nat  -- occurrences of hole n that
  are
     -- (i) the C tail of a handler type whose R endsWith σ, at any depth, or
     -- (ii) the top-level tail of a consumption source whose reading is
     siteReading .atInstalledC
  def ownedHit' (n : Nat) (σ : HRow) : Obl → Nat   -- the (i) occurrences alone
  def ForcedOK' (Σ : List (Nat × HRow)) (os : List Obl) : Prop :=
    (Σ.map (·.1)).Nodup ∧
    (∀ p ∈ Σ, ∀ q ∈ Σ, occRow p.1 q.2 = 0) ∧                       -- no key
    inside any image
    ∀ p ∈ Σ, (∀ o ∈ os, occObl p.1 o = forcedObl' p.1 p.2 o) ∧
      ((∃ o ∈ os, installedCHit p.1 o ≠ 0) → ∃ o ∈ os, ownedHit' p.1 p.2 o ≠ 0)
  def placed (pr) (ms : List MObl) : Bool   -- record check 2:
  Record.purs:149-150; RecordRefs.purs:95-100, 122-126, 134-136
  def renOf (Σ : List (Nat × HRow)) : List (Nat × Nat) :=           -- I-1: F is
  built FROM Σ
    Σ.filterMap fun p => match p.2 with | ⟨[], .hole s⟩ => some (p.1, s) | _ =>
    none
  def Bare (Σ) : Prop := ∀ p ∈ Σ, p.2.labels = [] ∧ ∃ s, p.2.tail = .hole s

ForcedOK′'s last clause (an AtInstalledC occurrence comes with an owned handler
type for the same key) is what record check 2 together with check 4 gives
(RecordRefs.purs:95-100 with RecordCompanions.purs:152-153), not check 4 alone
(M-1).

| X16 | `placed` reads obligations only (X11); `ForcedOK′` checks that R ends with σ, not that the handler type is an exact copy of the instance result | The code's check is stronger (`elem ty copies.results`, RecordRefs.purs:95) | Right tails, different head |

Statements (derived):

  def B2a : Prop := ∀ pr P ms os, WellForced pr P →                 -- I-2
    oblsOf (pseudo pr P) ms = some os →
    oblsOf (complete pr P) ms = some (os.map (substObl (sigma pr P)))
  def B2b : Prop := ∀ pr P ms os, WellForced pr P → placed pr ms = true →
  InstallOwned ms →
    oblsOf (pseudo pr P) ms = some os → ForcedOK' (sigma pr P) os
  def B2c : Prop := ∀ Σ os, (Σ.map (·.1)).Nodup → Bare Σ →          -- I-1
    os.map (substObl Σ) = os.map (forceObl (renOf Σ)) ∧
    (ForcedOK' Σ os → ForcedOK (renOf Σ) os)
  -- the carry-forward lemma (owner ruling 2):
  def H3b'_sourceOnly : Prop := ∀ Σ h os, ForcedOK' Σ os → SourceOnly h os →
    SourceOnly h (os.map (substObl Σ))
  def H3b' : Prop := ∀ Σ h os fill b, ForcedOK' Σ os → SourceOnly h os →
    Pass (os.map (substObl Σ)) (upd fill h b) → Pass (os.map (substObl Σ)) (upd
    fill h emptyRow)
  -- B2-R (refutation, by decide): the renaming model is not the code's forcing
  in general:
  def B2_R : Prop := ¬ ∀ Σ os, (Σ.map (·.1)).Nodup →
    ∃ F, os.map (substObl Σ) = os.map (forceObl F)

H3b′ follows from H2 and H3b′_sourceOnly. The proved H3b is H3b′'s bare-hole
case, through B2c. Why the carry-forward holds (inference, by hand): every
occurrence of a key n comes with a handler type whose R contains σ; R of a
handler that owns a C is never a source (§4.3 "unlisted"); so a hole h that is
SourceOnly cannot occur in σ, and substitution adds no occurrence of h.

Examples.
- B2-R: P_in binds the source to `⟨Log | hole 3⟩`; the code gives C = `⟨Log |
  3⟩`
  (Complete.purs:114-116), renaming gives `⟨ | 3⟩`. With the AtInstalledC
  companion into ρ = ⟨⟩ and hole 3 ↦ ⟨⟩, the code's source `⟨Log⟩` is refused
  and
  the renamed `⟨⟩` accepted.
- B2c without "F from Σ" (the review's counterexample, kept as the control):
  Σ = [(1, ⟨[], hole 2⟩), (1, ⟨[], hole 2⟩)], F = [(1, 2), (7, 9)],
  os = [entry ⟨[], hole 7⟩]: forceObl renames 7 → 9, substObl leaves 7.
- B2a without WellForced (the review's three): a source absent from P; one f
  forced twice with different sources; a source that is itself forced.
- (I-5, relabeled) Example for the CARRY-FORWARD LEMMA H3b′_sourceOnly, not for
  H3b′: without ForcedOK′'s last clause, os = [consume atInstalledC ⟨|n⟩ ρ],
  σ = ⟨Log(Unit → ⟨|h⟩ Unit)⟩. SourceOnly h os holds (h does not occur); after
  substitution h sits inside a label argument, so SourceOnly h fails. H3b′
  itself still holds on this example, because the AtInstalledC reading reads
  neither arguments nor tails (Consume.purs:77). No example is known that
  separates H3b′ from H3b′ without the last clause; the clause is kept because
  the proof goes through the lemma and the code guarantees it.
- `placed` is needed in B2b: `consume atCall ⟨Log⟩ ⟨|f⟩`
  (Examples/Forcing.lean:62-67).
- Non-vacuity: the real installed shape with a labeled image, by `decide`.

Code: no defect found. Limit that stays: `forceObl` cannot express a source
image with labels or a rigid or closed tail, so the proved H3b covers the real
pipeline only where every forcing source is bound to a bare hole; H3b′ removes
that limit.

Differentials: `placed` against check 2, and `complete`'s effect map against
Lean `forceAll`, exported structures compared (owner ruling 6). Grammar: one
instance with a handler result; R tail closed / rigid / fresh; C absent, closed
or the forced tail; source input image `⟨|hole 0⟩`, `⟨Log|hole 0⟩`, `⟨Log⟩`,
`⟨|rigid⟩` or absent; obligations every subset of {Install of the result, its
InstallR, its AtInstalledC exact copy, an AtInstalledC that is not a copy,
`Equal result result`, an AtCall consumption whose target tail is the forced
variable}.
Size: small to medium. After B3a.

1.3 B3. Which obligations are judged, and their positions

Assumed today: `Pass os fill`, `srcObl` and `SourceOnly` take `os` as given.

  def judgeB (Pc : Pkg) : MObl → Bool    -- Validate.purs:79-89 on a settled
  context
  def flagsOK (ms) : Bool                -- record check 0: Record.purs:108-124,
  137-139
  def bindHole (h : Nat) (b : HRow) (P : Pkg) : Pkg   -- splice b at every tail
  hole h of every image

Statements (derived):

  def B3a : Prop := ∀ P m, underTy (settlePkg P) m = (underTy P m).map settleTy
  -- and the same for rows
  -- B3b restated without `close` (M-2): reading a settled type at any filling
  is
  -- reading the unsettled type at the empty filling.
  def B3b : Prop := ∀ (fill : Nat → ERow) (x : HTy),
    fillTy fill (settleTy x) = fillTy (fun _ => emptyRow) x
    -- and the same for rows
  def B3c : Prop := ∀ P ms, flagsOK ms = true →
    ((∀ m ∈ ms, judgeB (settlePkg P) m = true) ↔
     ∃ os, oblsOf P ms = some os ∧ Pass os (fun _ => emptyRow))
  -- M-3: B3d is about the COMPLETED package only. Pcu is any package; it is
  -- meant to be instantiated with complete pr P_in. It says nothing about
  -- re-running completion on a changed input:
  -- complete pr (bindHole h b P_in) ≠ bindHole h b (complete pr P_in) when b
  -- brings hole numbers above P_in's (Complete.purs:97-102 renumbers the fresh
  holes).
  def B3d : Prop := ∀ Pcu ms os h b, flagsOK ms = true → oblsOf Pcu ms = some os
  →
    SourceOnly h os →
    (∀ m ∈ ms, judgeB (settlePkg (bindHole h b Pcu)) m = true) →
    (∀ m ∈ ms, judgeB (settlePkg Pcu) m = true)

B3c with the I-3 fix: for a recorded `install frame (var v) ρ` both sides are
false (the code refuses at check 0; `oblOf` is `none`).
Published counterpart of the polarity table: BPPS18's `⟨⟩ ≤ ε` with the arrow
rule (Fig. 4, waxwing-papers/bpps18.txt:409-420; "opening of closed rows" and
contravariant arguments at 429-431). Waxwing's table is coarser.

Examples. Without `flagsOK`: AtCall recorded with `marks: false`, `⟨Log^N⟩` into
`⟨Log^M⟩`; the code takes the flag from the record (Consume.purs:80-83) and
accepts, `siteReading .atCall` refuses. Against judging the unsettled package:
a source ending in a hole is refused by the code (Consume.purs:97-98) and
accepted by `Pass` at ⟨⟩. B3c without the I-3 fix: recorded
`install frame (var v) ρ` with v ↦ a handler type that frames; the code refuses,
the unfixed `oblOf` passes. B3d without SourceOnly: H3's two witnesses.
Differential: `under` and `judgeB`, structures compared (export `underRow`'s
PRow). Grammar: ≤ 2 effect variables, 1 type variable; images stage 1 P1 rows
with tail closed / rigid / hole 0 / hole 1; recorded rows ≤ 1 label plus a tail
variable; one obligation of each of the seven kinds, all 13 sites, flags right
and wrong; Install with a recorded handler and with a recorded variable.
Size: medium to large; goes first.

1.4 B4. E12 under the ⟨⟩ default (restated without SourceOnly, I-4 / review I-2)

Owner ruling 4: E12 is read with the package's fixed marks.

  def markConds (fill) : Obl → List (Term × Term)     -- (x, y) means `holds x
  y` is required
    | .consume rd s ρ => if rd.marks then (Edges keyW (src rd (fillRow fill s)) (fillRow fill ρ)).map
                           (fun p => (p.2.mark, p.1.mark)) else []     --
                           Consume.purs:132-134
    | .handlerLit own cs => one (.m, own) per c ∈ cs with aborts (fillRow fill c)   -- Sites.purs:69
    | .install f h ρ => (own, f) :: each found C partner's (mark, f) ++ [(.m, f)] if C's tail is rigid
                                                                       --
                                                                       Sites.purs:171-199
    | .defer d => (a.mark, .n) per non-Fail label a                    -- Sites.purs:103-105
    | _ => []
  def E12 (os) (fill) : Prop := ∀ o ∈ os, ∀ c ∈ markConds fill o, holds c.1 c.2
  = true

| X17 | E12's equality half is not listed; it is TyEq's SameTerm conjuncts, already inside Pass | B4a covers it through Pass | A mark mismatch inside an `Equal` |
| X18 | Marks are fixed by the package, not unknowns (owner ruling 4) | The validator has no mark search (Validate.purs:79-89) | J4 |

Statements (derived, Lean):

  def B4a : Prop := ∀ os fill, Pass os fill → E12 os fill
  -- monotonicity: closing ANY hole only removes mark conditions. No SourceOnly,
  -- no Pass hypothesis.
  def B4b : Prop := ∀ h fill b o,
    markConds (upd fill h emptyRow) o ⊆ markConds (upd fill h b) o
  def B4 : Prop := ∀ h os fill b, Pass os (upd fill h b) → E12 os (upd fill h
  emptyRow)
                                                          -- from B4a at b, then
                                                          B4b

Why B4b needs no SourceOnly (inference; the reviewer's argument, rechecked by
hand against Sites.purs:69, 171-199 and Consume.purs:121-134): `markConds` lists
a condition only for a partner that was found, a row that aborts, or a rigid
tail. Setting a hole to ⟨⟩ removes trailing labels and closes a tail, at a
source or a target alike, so it can only remove found partners, aborting rows
and rigid tails.

What B4 does and does not say, plainly: E12, as defined with fixed marks, is
implied by Pass and only shrinks under the default. So "E12 under the default"
adds no acceptance condition beyond E1-E9. It does not say the package still
passes at ⟨⟩; that is H2 (sources) and Part 2 (targets).

Examples.
- Weaker variant (the draft's B4, with SourceOnly): separated by a target hole.
  `consume call ⟨Log^M⟩ ⟨|h⟩`, b = ⟨Log^N⟩: Pass at b; h is not SourceOnly; E12
  at ⟨⟩ still holds (no edge is left), though Pass at ⟨⟩ fails.
- Stronger variant (E12 at ⟨⟩ implies E12 at b): false. `consume call ⟨Log^N⟩
  ⟨|h⟩`,
  b = ⟨Log^M⟩: at ⟨⟩ there is no edge; at b the edge needs `holds M N`, false.
- B4a's converse is false: `consume call ⟨Log⟩ ⟨⟩` has no edge and fails
  structure.
- E12 is not vacuous: `⟨Log^N⟩` into `⟨Log^M⟩` violates it.
- The draft's example ("Install with C = ⟨Log⟩, ρ = ⟨|h⟩ ... while E12 holds
  vacuously") is withdrawn: it showed Pass failing, not E12.
Limit: `markConds` is the drafter's reading of "every edge E2-E6 generate";
that it is exhaustive against FX008 is not shown (under U6, P1, J4).
Size: small; parallel with everything.

1.5 Interface names for Part 1
ESrc (reused), MMark, MVarT, MTy, MRow, MObl; underTy, underRow, oblOf, oblsOf;
imagesTy, imagesRow, wkObl, InstallOwned; labsTy, i3j, payloadOK, rec3;
WellForced, pseudo, sigma, substTail, substObl, endsWith, forcedObl′, ownedHit′,
ForcedOK′, placed, renOf, Bare; judgeB, flagsOK, bindHole; markConds, E12.
`Problem` gains `obls : List MObl` and the instance results. Nothing invented:
`pseudo` is standard substitution composition.

---

## Batch 1 (W and H5): no false statement yet; three Important
I-A (inferred, traced per clause). W1 + W1-nec don't pin down Written: the
trivial `Written os := Pass os ∅` satisfies both. With X19 and a
filling-independent wrObl, the pair reduces per obligation to
OblOK fill o → (wrObl o ↔ OblOK ∅ o); every clause traced, no
counterexample. Fix: add a statement separating Written from Pass ∅ (e.g.
Written independent of marks: Written os = Written (os with marks := N);
and of E9/Defer/Entry/HandlerLit), plus an example where Written holds and
Pass ∅ fails (`consume call ⟨Log^N⟩ ⟨Log^M⟩`).
I-B (inferred). Ruling 8 asks for a theorem; W1 is conditional on Written;
W3 is unresolved and uses HonestReadBack, defined nowhere. "165/165 Written
by W1-nec" = "165/165 validate"; the proposed W3 corpus gate is the existing
acceptance gate renamed. To be evidence, compute wrObl directly over
exported P_cu obligations on packages NOT filtered by passing (e.g.
read-back output for declarations the validator refuses). As drafted,
ruling 8 is met by a characterization plus a corpus observation, not a
theorem; tell the owner so.
I-C (traced). H5c is about recorded MTy read by `under`; built types come
from witness images via imageType (Generate/Elab/Image.purs) and node types
via recordedWith (Generate/Elab/Recorded.purs) on the generator's Ty v. MTy
comes from Ty VarId via mtyOf (Generate/Marked.purs:94-110, typeVar naming).
Needs eraseM (mtyOf t) = recordedWith forget t with the same naming at the
same program point — a generator fact, a differential next to H5e; or
weaken the corollary to "the erasure of what the validator read is a
function of the witness".
Checked fine (traced): package reaches build only via the witness
(Certified = Certified Valid Compilation,
Domain/Verdict/Certified/Internal.purs:13;
Build.build takes only a Witness; EffectPackage types imported nowhere
outside Features/Check and Domain/Verdict). Second path to name in H5:
Valid (exposed outside kinds) from erase (settle P_in), not P_cu
(Substitution.purs:129, 157-162), reaching the solution record
(Strategy.purs:135); no rows or marks.

## Batch 2
I-D (inferred; Complete.purs:104-116, Witness.purs:161-164). W2 over-claims:
bindAll (asH fill) Pcu binds forced tails (I3 BindsForced refuses that,
Malformed.purs:89-91) and fill may carry a non-declared rigid tail
(outsideTail refuses). Restate on P_in (complete pr (bindAll fill P_in)
reads as os filled) with admissibility of fill as a hypothesis, or drop
the plain-words claim.
I-E (traced Package.purs:151-172). `under` on a recorded record splices
tail images' fields then sorts fields and tails — the one place erase∘subst
≠ subst∘erase structurally; erased witness keeps the rows map
(Package.purs:61-63). X22 leaves records out, so H5c proves only easy
cases. Lift X22 for H5c or add a records differential (under vs
Candidate's under).
I-F (vs ruling 9). H5b, H5c (soundness) at step 8 after W1 (completeness,
costliest). Neither depends on B2, B3d or W. Move both to step 2 with
H5a/H5d.
Minor: (1) "H5a mutant" is an H5e example; (2) Int default comes from
Specialize.purs:47 (specializeWith TInt), not Lower.purs:53;
Specialize.purs:49-50 says output same for any representative — cite/test
in H5e; (3) H5 text should name that the witness is offered only if
coverage passes, incl. holeContract at defaults (Witness.purs:78-83), the
code's partial answer to J2; (4) Part 2 lacks examples for wrTy's
hole-against-rigid clause and consume's arguments clause.
Ran (scratch A2.lean, grammar fixed first): equal of Unit →x Unit vs
Unit →y Unit, and consume under atCall and clauseIntoC; rows ≤1 label from
{Log^N, Log^M, Op^N(Unit →r Unit)} with r ≤1 Log^N; tails closed/rigid 0/
hole 0/hole 1 at both levels; 36 fillings: 44 rows, 5,808 obligations,
209,088 cases; 36,348 pass; 0 violate Written ↔ passes at ⟨⟩; 0 violate
W1-nec; 3,608 losses; nested-argument clause alone decides 1,024 passing
cases. (wrTy is the reviewer's one-level reading of the prose.)
B1-B4: every first-round fix landed; no new error by hand.

## FINAL VERDICT (Fable, est. 185k): APPROVE AFTER FIXES — no false statement
Important (ranked): 1 ruling 8 not met by a theorem (W1 conditional on
Written; W3 unresolved; HonestReadBack undefined; the W3 gate = existing
acceptance gate; compute wrObl directly incl. refused read-back output);
2 W1 + W1-nec don't pin Written (add "Written ignores marks; true on
defer/entry/handlerLit/failConcrete" + separating example consume call
⟨Log^N⟩ ⟨Log^M⟩); 3 W2 over-claims (restate on P_in with admissible fill);
4 H5c/H5-types miss the generator link eraseM (mtyOf t) = recordedWith
forget t (differential or weaken); 5 X22 hides H5c's record case (lift or
differential); 6 proof order: move H5b, H5c to step 2 (ruling 9).
Minor: H5a mutant is H5e's; Int default at Specialize.purs:47 (49-50
representative claim for H5e); name coverage/holeContract (Witness.purs:78-83)
beside J2; name Valid's second path (Substitution.purs:129, Strategy.purs:135);
add examples for wrTy hole-vs-rigid and consume arguments clauses.
Sound: W1, W1-nec, W1-R, W1-src by hand clause by clause; H5a, H5b, H5d;
package reaches build only via the witness; provable/differential split
except 4, 5; B1-B4 fixes all landed; no owner ruling makes a statement false.
Not checked: W3's basis; placed vs RecordRefs line by line; Install, data
rows, handler types in the nested grammar.
