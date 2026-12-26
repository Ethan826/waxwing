# Effects proof dossier: statements round 2, approved (bridges, target-position default, H5)

**Amendments (2026-12-12, owner approval):** a faithfulness review of
the Lean interface refuted H5b, H5c_rec and B2b as approved, each by a
compiling counterexample; each gained a hypothesis the code guarantees
(each flexible variable listed once; no record tail bound as a type;
results tied to the forcing, `ResultsForced`). `ProblemR.obls` was dropped.

**Status:** statements APPROVED by the owner on 2026-12-11 (approval 1 of 2 for
this round), with the twelve decisions in §4.5 as recommended. Nothing here is
proved yet. Owner rulings: soundness is proved as early as possible; guarantees
tantamount to a proof, labeled awaiting proof, are acceptable meanwhile.

**Source:** drafted by a read-only agent (Fable), reviewed adversarially
(Fable), revised by the drafter, fix-checked (Opus); the coordinator applied the
fix-check's four small fixes (marked "fix-check, coordinator"). The round-2
draft and its first review are summarized in the appendices; round 1 is in
2026-12-11-effects-statements-round1.md.

STATEMENTS ROUND 2 FOR THE EFFECTS PROOF DOSSIER, REVISED AFTER ADVERSARIAL
REVIEW (statements only, no proofs; ready for the owner's approval)

Fable, 2026-12-11, read-only against the integrate worktree at 45dceb6d. No repo
file was edited, no git write was run, no `lake build`. No tool call was denied.
Scratch files are under a scratch folder (not kept) .

Evidence words: "checked" = read at file:line or run; "inference" = reasoned
only. Paths: Lean under research/composition-proofs/Effects/; PureScript (PS)
under src/Features/Check/Strategy/Effects/ unless a longer path is given. P_in =
the input package; P_cu = `complete` of it (fresh holes added, forced tails
bound), not settled; P_c = settle P_cu. "Image" = what a package binds a
variable to. ∅ = the filling that sends every effect hole to the empty row ⟨⟩.

The worktree has no built Effects library, so scratch checks run on one file
that concatenates the eleven Model/*.lean files (the coordinator approved this).
The proofs round needs a real build.

WHAT CHANGED IN THIS REVISION (review fixes 1-10 and the two new rulings)
1. `Written` pinned down: new statements W-ign and W-sep; ruling 8 is said
   plainly to be met by an exact characterization plus an awaiting-proof gate
   (2.1, 2.3).
2. W2 restated on P_in with `Admissible` and `WellForced`; plain-words claim cut
   to what it proves (2.3).
3. Generator link: I chose both options. The proved corollary H5-types is
   weakened to "a function of the witness"; the link itself is differential H5f
   (3.2, 3.3).
4. Records: new one-level statement H5c-rec on the existing rows-map record
   model, plus a differential for nested records (3.2, 3.3).
5. Proof order: all of H5 at step 2 (4.3).
6-10. H5a's "mutant" moved to H5e; Int default cited at Specialize.purs:47 and
the representative claim tested in H5e; coverage/holeContract named beside J2;
the `Valid` path named; two examples added.
Ruling (a): W3 no longer uses `HonestReadBack`; it is a statement over the
corpus gate's input, labeled "experimentally checked, awaiting proof".
The bounded check of `Written` is extended to label arguments, `equal`, data
rows, handler types and Install: 1,009,764 cases, 0 violations (2.4).
Parts 0 and 1 are unchanged from the first version; the review found every
first-round fix landed.

======================================================================
PART 0. THE CLASSIFIER CHECK
======================================================================

Step 0A's JS hole classifier agrees with Lean's `srcObl` / `SourceOnly`; the (c)
counts stand.
- The classifier is `oblRead` with `tyOcc`, `rowAll`, `rowTop` in the
  coordinator's scripts folder (outside the repo) lines 36-91; the per-hole rule
  is in an.js lines 21-24.
- By reading, every obligation kind is classed as in Model/Holes.lean:122-136,
  and both walks descend arrows, data rows, handler R and C and label arguments
  at every depth.
- By running: three hand-built lists, 18 holes; Lean `decide (SourceOnly h os)`
  and the JS code sliced verbatim from bc.mjs (package reads stubbed) agree on
  all 18 (X0.lean, x0.mjs in the scratch folder).
- Re-running an.js reproduces step 0A's figures (T1 25 holes / 3 source-only; T2
  195 / 39; T3 79 / 26; T4 4 / 1; T5 21 / 6; DataApplication 9 / 2).
- Three differences by reading, none moving a count: a non-MHandler Install (JS
  records nothing; matches review fix I-3); record fields (JS walks them as
  non-sources; Lean has no records); holes in no obligation (in neither tally).

======================================================================
PART 1. B1-B4 (unchanged from the first version)
======================================================================

1.0 Shared model extension (B1, B2, B3)

  -- the recorded effect variable reuses ESrc (Model/Completion.lean:22); no new
  EVar.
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

`oblOf`, case by case, as the code reads the parts:
- consume: source and target by underRow, reading `siteReading site`.
- handlerLit: the mark at position m from P.marks; clause rows only, each the
  image of its variable (Sites.purs:63-69).
- install: `oblOf P (.install frame h ρ) = none` unless the RECORDED h is
  `.handler ..`. The code judges Install only for a recorded MHandler and
  refuses anything else at check 0 (Sites.purs:76-82), even when the package
  binds a variable to a handler type. For a recorded handler: frame mark from
  P.marks, underTy h, underRow ρ.
- defer: its `row` variable only, not `enclosing` (Sites.purs:96-98).
- unsupported ↦ none.

1.1 B1. Every label read is keyed

Assumed today: `R6Hyp` (Statements/Consume.lean:117-120) takes `∀ a ∈ s.labels,
WellKeyedLab a`; the dossier says it comes from I3 (j). That is true of labels
inside package images only. Rows judged by obligations also hold labels written
in the recorded problem; record check 3 and the E9 obligations keep those keyed.
Owner ruling 3: B1 may depend on E9 passing.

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

Examples. Weaker variant ("image labels only"): recorded `Log(Unit → ⟨Fail(v)⟩
Unit)` sits in a consumed row but in no image. Stronger variant ("I3 (j) alone
suffices"): the same record with `v ↦ Unit → Unit`; I3 (j) passes, the
consumption `⟨State⟩` into `⟨Log(Unit → ⟨Fail(v)⟩ Unit), State⟩` is accepted (R2
(iv)'s shape), the label is not WellKeyedLab, and E9 on v then refuses
(Sites.purs:132). "Exactly the labels read" is false the other way: I3 (j)
refuses a keyless image no obligation reads (Malformed.purs:5). Non-vacuity, by
`decide`: `Fail(hole 0)` settles to `Fail(Int)` and passes; `Fail(rigid 0)`
fails `i3j`; one inhabitant with an argument-carrying label.

Code facts (read; no defect found): `labelWith` lists nested labels
(MalformedTerms.purs:209-221); `keyless` settles arguments first (93); recorded
payloads that are rigid, arrow, handler or tailed record are check 3 defects at
every depth (RecordRefs.purs:148-150; Record.purs:176-184). Completion adds no
label that is not already in a P_in image: fresh holes carry no labels
(Complete.purs:83-95), and forcing copies its source's input image, labels
included, onto the forced tail (Complete.purs:110-116); those are P_in image
labels, which I3 (j) has already scanned. Residual: the validator judges in
recorded order (Validate.purs:57), so a consumption can be accepted before the
E9 that refuses; the final verdict is unaffected.

Differential: `malformed` KeylessFail against `i3j`, and `recordDefect` check 3
against `rec3`. Grammar: one type key and one effect key; a stage 1
headTypes/rowTypes image with one `Fail` inserted at one of six places (effect
image top, arrow row, handler R, handler C, data row argument, label argument);
payload Int / data / type hole / rigid / arrow / handler / absent; otherwise
passing I3 (a)-(i). Size: medium.

1.2 B2. Real forcing has completion's shape

Assumed today: `ForcedOK F os` (Model/Forcing.lean:71-73), a hypothesis of
`H3b_sourceOnly` and H3b. F is a list of hole pairs; `forceTail` renames a hole
to a hole. The code binds the forced tail to its source's whole input image,
labels included (Complete.purs:110-116). They agree only when that image is a
bare hole. Owner ruling 1: extraction is at hole level, images are spliced,
forcing is a row substitution.

`pseudo` is not invented. It is ordinary substitution composition: a binding f ↦
t is factored as f ↦ α (α fresh) followed by [α ↦ t], so P_cu's reading is Σ
applied after the pseudo package's reading. Nearest published form: Leijen's
unifier property, where a most general unifier is one every other unifier
factors through as θ′ ∘ θ (waxwing-papers/l05.txt:397-401; soundness theorem at
464-466). B2a is about our code, so its label is "derived".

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
    -- under WellForced no entry is dropped: (sigma pr P).length =
    pr.forced.length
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
  def renOf (Σ : List (Nat × HRow)) : List (Nat × Nat) :=           -- F is
  built FROM Σ
    Σ.filterMap fun p => match p.2 with | ⟨[], .hole s⟩ => some (p.1, s) | _ =>
    none
  def Bare (Σ) : Prop := ∀ p ∈ Σ, p.2.labels = [] ∧ ∃ s, p.2.tail = .hole s

`ForcedOK'`'s last clause (an AtInstalledC occurrence comes with an owned
handler type for the same key) is what record check 2 together with check 4
gives (RecordRefs.purs:95-100 with RecordCompanions.purs:152-153).

Statements (derived):

  def B2a : Prop := ∀ pr P ms os, WellForced pr P →
    oblsOf (pseudo pr P) ms = some os →
    oblsOf (complete pr P) ms = some (os.map (substObl (sigma pr P)))
  -- (amended 2026-12-12, owner approval after the faithfulness review:
  -- results tied to the forcing; closes the counterexample of a result
  -- copy whose R tail is not its forced C tail's source)
  def B2b : Prop := ∀ pr P ms os, ResultsForced pr →
    WellForced pr P → placed pr ms = true →
  InstallOwned ms →
    oblsOf (pseudo pr P) ms = some os → ForcedOK' (sigma pr P) os
  def B2c : Prop := ∀ Σ os, (Σ.map (·.1)).Nodup → Bare Σ →
    os.map (substObl Σ) = os.map (forceObl (renOf Σ)) ∧
    (ForcedOK' Σ os → ForcedOK (renOf Σ) os)
  -- the carry-forward lemma (owner ruling 2):
  def H3b'_sourceOnly : Prop := ∀ Σ h os, ForcedOK' Σ os → SourceOnly h os →
    SourceOnly h (os.map (substObl Σ))
  def H3b' : Prop := ∀ Σ h os fill b, ForcedOK' Σ os → SourceOnly h os →
    Pass (os.map (substObl Σ)) (upd fill h b) → Pass (os.map (substObl Σ)) (upd
    fill h emptyRow)
  -- B2-R (refutation, by decide): renaming is not the code's forcing in general
  def B2_R : Prop := ¬ ∀ Σ os, (Σ.map (·.1)).Nodup → ∃ F, os.map (substObl Σ) =
  os.map (forceObl F)

H3b′ follows from H2 and H3b′_sourceOnly. The proved H3b is H3b′'s bare-hole
case, through B2c. Why the carry-forward holds (inference, by hand): every
occurrence of a key n comes with a handler type whose R contains σ; the R of a
handler that owns a C is never a source (§4.3 "unlisted"); so a SourceOnly hole
h cannot occur in σ, and substitution adds no occurrence of h.

Examples.
- B2-R: P_in binds the source to `⟨Log | hole 3⟩`; the code gives C = `⟨Log |
  3⟩`, renaming gives `⟨ | 3⟩`. With the AtInstalledC companion into ρ = ⟨⟩ and
  hole 3 ↦ ⟨⟩, the code's source `⟨Log⟩` is refused and the renamed `⟨⟩`
  accepted.
- B2c without "F from Σ" (the control): Σ = [(1, ⟨[], hole 2⟩), (1, ⟨[], hole
  2⟩)], F = [(1, 2), (7, 9)], os = [entry ⟨[], hole 7⟩].
- B2a without WellForced: a source absent from P; one f forced twice with
  different sources; a source that is itself forced.
- Example for the CARRY-FORWARD LEMMA H3b′_sourceOnly, not for H3b′: without
  ForcedOK′'s last clause, os = [consume atInstalledC ⟨|n⟩ ρ], σ = ⟨Log(Unit →
  ⟨|h⟩ Unit)⟩. SourceOnly h os holds; after substitution h sits inside a label
  argument, so SourceOnly h fails. H3b′ itself still holds here, because the
  AtInstalledC reading reads neither arguments nor tails (Consume.purs:77). I
  know no example separating H3b′ from H3b′ without the last clause; the clause
  is kept because the proof goes through the lemma and the code guarantees it.
- `placed` is needed in B2b: `consume atCall ⟨Log⟩ ⟨|f⟩`
  (Examples/Forcing.lean:62-67).
- Non-vacuity: the real installed shape with a labeled image, by `decide`.

Differentials: `placed` against check 2, and `complete`'s effect map against
Lean `forceAll`, structures compared (ruling 6). Grammar: one instance with a
handler result; R tail closed / rigid / fresh; C absent, closed or the forced
tail; source input image `⟨|hole 0⟩`, `⟨Log|hole 0⟩`, `⟨Log⟩`, `⟨|rigid⟩` or
absent; obligations every subset of {Install of the result, its InstallR, its
AtInstalledC exact copy, an AtInstalledC that is not a copy, `Equal result
result`, an AtCall consumption whose target tail is the forced variable}. Size:
small to medium.

1.3 B3. Which obligations are judged, and their positions

  def judgeB (Pc : Pkg) : MObl → Bool    -- Validate.purs:79-89 on a settled
  context
  def flagsOK (ms) : Bool                -- record check 0: Record.purs:108-124,
  137-139
  def bindHole (h : Nat) (b : HRow) (P : Pkg) : Pkg   -- splice b at every tail
  hole h of every image

Statements (derived):

  def B3a : Prop := ∀ P m, underTy (settlePkg P) m = (underTy P m).map settleTy
  -- and the same for rows
  def B3b : Prop := ∀ (fill : Nat → ERow) (x : HTy),
    fillTy fill (settleTy x) = fillTy (fun _ => emptyRow) x
    -- and the same for rows
  def B3c : Prop := ∀ P ms, flagsOK ms = true →
    ((∀ m ∈ ms, judgeB (settlePkg P) m = true) ↔
     ∃ os, oblsOf P ms = some os ∧ Pass os (fun _ => emptyRow))
  -- about the COMPLETED package only; Pcu is meant to be complete pr P_in.
  def B3d : Prop := ∀ Pcu ms os h b, flagsOK ms = true → oblsOf Pcu ms = some os
  →
    SourceOnly h os →
    (∀ m ∈ ms, judgeB (settlePkg (bindHole h b Pcu)) m = true) →
    (∀ m ∈ ms, judgeB (settlePkg Pcu) m = true)

B3d says nothing about re-running completion on a changed input: `complete pr
(bindHole h b P_in) ≠ bindHole h b (complete pr P_in)` when b brings hole
numbers above P_in's (Complete.purs:97-102). For a recorded `install frame (var
v) ρ` both sides of B3c are false. Published counterpart of the polarity table:
BPPS18's `⟨⟩ ≤ ε` with the arrow rule (Fig. 4,
waxwing-papers/bpps18.txt:409-420; 429-431). Waxwing's table is coarser.

Examples. Without `flagsOK`: AtCall recorded with `marks: false`, `⟨Log^N⟩` into
`⟨Log^M⟩`; the code takes the flag from the record (Consume.purs:80-83) and
accepts, `siteReading .atCall` refuses. Against judging the unsettled package: a
source ending in a hole is refused by the code (Consume.purs:97-98) and accepted
by `Pass` at ⟨⟩. B3c without the Install rule: recorded `install frame (var v)
ρ` with v ↦ a handler type that frames; the code refuses, the unfixed `oblOf`
passes. B3d without SourceOnly: H3's two witnesses. Differential: `under` and
`judgeB`, structures compared. Grammar: ≤ 2 effect variables, 1 type variable;
images stage 1 P1 rows with tail closed / rigid / hole 0 / hole 1; recorded rows
≤ 1 label plus a tail variable; one obligation of each of the seven kinds, all
13 sites, flags right and wrong; Install with a recorded handler and with a
recorded variable. Size: medium to large.

1.4 B4. E12 under the ⟨⟩ default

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

Statements (derived):

  def B4a : Prop := ∀ os fill, Pass os fill → E12 os fill
  def B4b : Prop := ∀ h fill b o, markConds (upd fill h emptyRow) o ⊆ markConds
  (upd fill h b) o
  def B4 : Prop := ∀ h os fill b, Pass os (upd fill h b) → E12 os (upd fill h
  emptyRow)   -- B4a at b, then B4b

Why B4b needs no SourceOnly (inference, rechecked by hand against Sites.purs:69,
171-199 and Consume.purs:121-134): `markConds` lists a condition only for a
partner that was found, a row that aborts, or a rigid tail; setting a hole to ⟨⟩
only removes those. Plainly: E12 with fixed marks is implied by Pass and only
shrinks under the default, so it adds no acceptance condition beyond E1-E9. B4
does not say the package still passes at ⟨⟩.

Examples. Weaker variant (with SourceOnly): `consume call ⟨Log^M⟩ ⟨|h⟩`, b =
⟨Log^N⟩: Pass at b; h is not SourceOnly; E12 at ⟨⟩ still holds, though Pass at
⟨⟩ fails. Stronger variant (E12 at ⟨⟩ implies E12 at b): false; `consume call
⟨Log^N⟩ ⟨|h⟩`, b = ⟨Log^M⟩. B4a's converse is false: `consume call ⟨Log⟩ ⟨⟩`.
E12 is not vacuous: `⟨Log^N⟩` into `⟨Log^M⟩`. Limit: `markConds` is the
drafter's reading of "every edge E2-E6 generate"; exhaustiveness against FX008
is not shown (U6, P1, J4). Size: small.

======================================================================
PART 2. THE TARGET-POSITION DEFAULT (ruling 8)
======================================================================

2.1 What ruling 8 gets, plainly

Ruling 8 asks for a theorem that the empty-row default does not wrongly refuse
when a hole is in a target position. No unconditional theorem of that kind is
true. "If any filling passes, the default passes" is false at a target (H3), and
scoping it to step 0A's structural classes does not rescue it:

  [consume call ⟨Console⟩ ⟨|0⟩, entry ⟨|0⟩]

is exactly the entry-tail shape; it passes at 0 ↦ ⟨Console⟩ and fails at ⟨⟩.
Generation fixes which variable is whose target. It does not fix whether the
labels a target needs are already written in front of the hole; the solver whose
state the read-back copies decides that.

So ruling 8 is met by two things, and the owner should approve it knowing that:
1. An exact characterization, to be proved in Lean (W1, W1-nec, W-ign, W-sep):
   once some filling passes, the default passes exactly when a syntactic
   condition `Written` holds, and `Written` reads only which labels are written
   (their keys, and their arguments recursively) and tails.
2. A guarantee awaiting proof (W3, under ruling (a)): a corpus gate that every
   read-back package is Written, computed directly, including packages the
   validator refuses, with mutants the gate must catch. The proof it awaits
   needs a model of today's unifier and read-back.

Set aside: the least-solution form (false); class-scoped forms (false without
coverage; with it, instances of W1); a per-hole "balanced" polarity (true by
hand but covers too little: T1's target occurrences are mostly performs and
fails of closed sources into a collecting row).

2.2 Definitions (ours; no published source; flagged as invented)

"Written labels" of a row = the labels in front of its tail in P_cu's reading,
i.e. what is left when every hole is ⟨⟩.

  def keyH (a : HLab) : Option LabelKey          -- keyW of the label read at ∅;
  keys never depend on effect fillings
                                                 -- (typeHead reads no row,
                                                 Package.purs:233-245)
  mutual                                         -- follows tyEqB's recursion
  (Model/Equal.lean:49-104)
  def wrTy : HTy → HTy → Bool
    -- arrow: wrTy on parameters and results, wrRow true on the rows
    -- data: wrTy on arguments pairwise, wrRow true on row arguments pairwise
    -- handler: wrTy on arguments; wrRow true on R against R; and, unless
    neither side owns a C,
    --          wrRow false on clause row against clause row (rule J: a side
    without C uses its R)
    -- anything else, different constructors included: true (no filling passes
    there anyway)
  def wrRow (args : Bool) : HRow → HRow → Bool   -- for two rows compared for
  equality:
    -- (1) per key, the two written label lists have equal counts;
    -- (2) not (one tail a hole and the other rigid);
    -- (3) if args: wrTy on the arguments of each rank pair of written labels
  end
  def allFound (s ρ : HRow) : Bool               -- every written label of s has
  its rank partner among ρ's written labels
  def rigidKept (s ρ : HRow) : Bool              -- s.tail = rigid r → ρ.tail =
  rigid r   (so ρ's tail is not a hole)
  def wrObl : Obl → Bool
    | .equal x y => wrTy x y
    | .consume rd s ρ => allFound s ρ && (!rd.tail || rigidKept s ρ) &&
                         (!rd.arguments || wrTy on the arguments of each written
                         rank pair)
    | .install _ h ρ => match clauseRowH h with
                        | some c => allFound c ρ && rigidKept c ρ | none => true
    | _ => true                                  -- handlerLit, defer, entry, failConcrete
  def Written (os : List Obl) : Prop := ∀ o ∈ os, wrObl o = true
  def unmark : Obl → Obl                         -- every label mark at every
  depth, every handler type's mark,
                                                 -- Install's frame and
                                                 HandlerLit's own mark set to N

2.3 Statements

  -- W1 (derived). The main theorem.
  def W1 : Prop := ∀ (os : List Obl) (fill : Nat → ERow),
    Pass os fill → Written os → Pass os (fun _ => emptyRow)
  -- W1-nec (derived). Written is necessary.
  def W1_nec : Prop := ∀ os, Pass os (fun _ => emptyRow) → Written os
  -- W-ign (derived). What Written does NOT read (fix 1). Without it, `Written
  := Pass ∅`
  -- would satisfy W1 and W1-nec trivially.
  def W_ign : Prop :=
    (∀ o, wrObl (unmark o) = wrObl o) ∧
    (∀ own cs, wrObl (.handlerLit own cs) = true) ∧ (∀ d, wrObl (.defer d) =
    true) ∧
    (∀ r, wrObl (.entry r) = true) ∧ (∀ t, wrObl (.failConcrete t) = true)
  -- W-sep (derived, by decide). Written is strictly weaker than passing at ⟨⟩.
  def W_sep : Prop := ∃ os, Written os ∧ ¬ Pass os (fun _ => emptyRow)
    -- witness: [consume call ⟨Log^N⟩ ⟨Log^M⟩]: the partner is written; the edge
    `holds M N` fails
  -- W1-R (refutation; H3 restated with ∃, on the entry-tail shape).
  def W1_R : Prop := ¬ ∀ os, (∃ fill, Pass os fill) → Pass os (fun _ =>
  emptyRow)
  -- W1-src (derived, a control). If every hole is SourceOnly, Written follows
  from passing,
  -- so W1 contains the all-holes-at-once case of H2.
  def W1_src : Prop := ∀ os fill, (∀ h, SourceOnly h os) → Pass os fill →
  Written os

  -- W2 (derived; restated on P_in, fix 2).
  def bindAll (g : Nat → HRow) (P : Pkg) : Pkg   -- splice g h at every tail
  hole h of every image of P
  def asH : ERow → HRow                          -- a hole-free row as an HRow
  def Admissible (pr : Problem) (fill : Nat → ERow) : Prop :=   -- pr gains
  effRigids (Domain/Recorded/Effect.purs:205)
    ∀ h, (∀ r, (fill h).tail = .rigid r → r ∈ pr.effRigids) ∧   -- no undeclared
    rigid tail (Witness.purs:161-164 `outsideTail`)
         wkRow (fill h) = true                                  -- keyed at
         every depth, as I3 (j) demands of images
  def W2 : Prop := ∀ pr P ms os fill, WellForced pr P → Admissible pr fill →
  flagsOK ms = true →
    oblsOf (complete pr P) ms = some os → Pass os fill →
    WellForced pr (bindAll (asH ∘ fill) P) ∧
    ∃ os', oblsOf (complete pr (bindAll (asH ∘ fill) P)) ms = some os' ∧
           Pass os' (fun _ => emptyRow)

  -- W3 (experimentally checked, AWAITING PROOF; ruling (a)). Stated over the
  gate's input.
  -- C is the generated corpus data: one (pr, ms, P) for every corpus
  declaration whose
  -- read-back returns a package, whether or not `validate` accepts it.
  -- (fix-check B, coordinator, 2026-12-11) The gate pins no exception: a
  package that
  -- is not Written refutes W3 and fails the gate. A refused package whose
  recorded
  -- obligations do not all read (oblsOf = none, e.g. a non-handler Install
  refused at
  -- check 0) is outside W3's claim and is counted separately by the gate.
  def W3 (C : List (Problem × List MObl × Pkg)) : Prop :=
    ∀ c ∈ C, ∀ os, oblsOf (complete c.1 c.2.2) c.2.1 = some os → Written os

Plain words.
- W1 with W1-nec: once some filling passes, the default passes exactly when
  Written holds.
- W-ign with W-sep: Written looks only at which labels are written (their keys,
  and their arguments recursively) and at tails. It reads no mark and no site
  check. So W1's content is that the default can wrongly refuse only for a
  missing written partner, a rigid tail facing a hole, or unequal written counts
  under an equality, and never through marks, mark edges, Definition 4.2's exact
  counts, argument base types or the checks of Entry, Defer, HandlerLit and E9.
- W2 (cut down to what it proves): if a package's obligations pass at an
  admissible filling, then writing that filling into P_in and completing again
  gives obligations that pass at the default, and the new package still binds no
  forced tail. W2 does not show that the rest of I3 accepts the new package
  (declared marks, arities, Console/Fail marks N); those are not modeled. G0's
  input is unchanged, by H5d. So "no declaration is lost" holds up to those
  unmodeled I3 checks, and I do not claim more.
- Why bindAll on P_in cannot bind a forced tail (inference from
  Complete.purs:65-116): it rewrites existing images only, P_in binds no forced
  tail (WellForced), and completion's fresh holes are type and record-row holes,
  so P_cu's effect holes are P_in's.

W3, the gate (not yet built or run):
- Input: every read-back package of the whole corpus (`readEffects` returns
  Right), validated or refused. Today that includes the 4 declarations refused
  as ForcedTail; the 8 UnframedInstall declarations have no package and are
  outside it.
- What it computes: the obligations of P_cu, exported as structures through
  `under`/`underRow` into a generated Lean data file, with the interface's own
  `wrObl` evaluated on them by kernel `decide`, as the existing differential
  data is checked. It does not call the validator.
- Why it is not the acceptance gate renamed: Written is not Pass at ⟨⟩ (W-sep;
  6,728 of 28,049 obligations in the bounded check are Written and fail at ⟨⟩),
  and its input includes refused packages. For a validating package Written is
  implied by W1-nec, so the gate's independent content is on refused packages
  and on the mutants.
- Mutants the gate must catch: (1) drop from one image a written label that is
  some source's rank partner; (2) replace a target image's rigid tail by a hole
  where a rigid source tail meets it.
- Pinned: the number of packages, the number of obligations, and the number of
  refused packages whose obligations do not all read (oblsOf = none), each
  named. A package that is not Written fails the gate and refutes W3; it is not
  pinned (fix-check B). A re-pin needs the owner's approval.
- Basis for expecting it to hold (checked by reading; the argument is an
  inference): today's checker solves a consumption by row unification with a
  throwaway tail (src/Features/Check/Consume.purs, `consumeLabelsWith`: the
  stage is `Row spec.labels (Just (Hole state.next))`). That is Leijen's row
  step, which rewrites a tail to carry the missing label and a fresh residual, θ
  = [α ↦ (|x :: γ | β|)] (waxwing-papers/l05.txt:443-447), and Leijen's Theorem
  1 gives equal rows under the result (l05.txt:464-466). The residual β is what
  the read-back turns into a hole (ReadBack/Convert.purs:116).
- The proof it awaits: a model of today's unifier and of the read-back (X7), and
  that the recorded obligations are the unifications today performed (U6/P1).
  The reviewer did not check this basis.

2.4 Labels, examples, non-vacuity

W1: derived. Weaker variant: H2 restricted to SourceOnly holes; separated by
`consume call ⟨Log⟩ ⟨Log | h⟩` with h ↦ ⟨Ask⟩. Stronger variant: W1 without
Written (= W1-R): `consume call ⟨Log⟩ ⟨|h⟩`, h ↦ ⟨Log⟩. Each clause of Written
is needed; every example below passes at the filling, fails at ⟨⟩ and fails
Written (the first, fourth and fifth evaluated by `#eval`; the others are in the
bounded grammar):
- allFound: `consume call ⟨Log⟩ ⟨|h⟩`, h ↦ ⟨Log⟩.
- rigidKept: `consume call ⟨|rigid 0⟩ ⟨|h⟩`, h ↦ ⟨|rigid 0⟩.
- Install: C = ⟨Log⟩, ρ = ⟨|h⟩, f = N, h ↦ ⟨Log^N⟩.
- wrTy's hole-against-rigid clause (fix 10): `equal (Unit →⟨|rigid 0⟩ Unit)
  (Unit →⟨|h⟩ Unit)`, h ↦ ⟨|rigid 0⟩.
- consume's arguments clause (fix 10): `consume call ⟨Op(Unit →⟨Log⟩ Unit)⟩
  ⟨Op(Unit →⟨|h⟩ Unit)⟩`, h ↦ ⟨Log⟩. The top-level clauses hold here (the
  partner Op is written); only the arguments clause refuses.
- wrRow's count clause: `equal (Unit →⟨|h⟩ Unit) (Unit →⟨Log⟩ Unit)`, h ↦ ⟨Log⟩
  (H3's equality witness).
W-sep: `consume call ⟨Log^N⟩ ⟨Log^M⟩`: wrObl true, Pass at ⟨⟩ false (evaluated).

Bounded checks, both with the grammar fixed before running.
(a) First round, top level only (X2.lean): 1,778,112 cases, 0 violations, 39,592
losses all failing Written.
(b) This revision (X3.lean), with `wrTy`/`wrRow` fully recursive. Grammar: inner
rows with 0-1 label Log^N and tail closed / rigid 0 / hole 0 / hole 1 (8);
argument types: the 8 arrows Unit →r Unit, 3 data types `data 0 [] [r]` with r ∈
{⟨⟩, ⟨|hole 0⟩, ⟨Log^N|rigid 0⟩}, and 12 handler types `handler Log [] N inf cl`
with inf ∈ {⟨⟩, ⟨|hole 0⟩, ⟨Log^N|hole 1⟩} and cl ∈ {none, ⟨|hole 0⟩, ⟨Log^M⟩,
⟨|rigid 0⟩}; labels Log^N, Log^M and Op^N(a) for the 8 arrows, the 3 data types,
the three unowned handlers and the handler with inf = cl = ⟨|hole 0⟩ (17
labels); rows of 0-1 label × 4 tails, plus [Op(a1), Op(a2)] with a1, a2 ∈ {Unit
→⟨⟩ Unit, Unit →⟨|hole 0⟩ Unit} × tails {closed, hole 0} (80 rows); obligations:
`equal (Unit →x Unit) (Unit →y Unit)` over rows (6,400), `equal a b` over the 23
argument types (529), consume under atCall, clauseIntoC, atDefer (19,200),
Install with f ∈ {N, M} over the 12 handlers and all rows (1,920); 36 fillings
of holes 0 and 1 from six rows. Results: 28,049 obligations, 1,009,764 cases,
157,926 pass at the filling; 0 violate "wrObl ↔ passes at ⟨⟩"; 0 violate W1-nec;
14,682 losses, all failing wrObl; the nested clauses alone decide 2,386 passing
cases; `wrObl (marks := N) = wrObl` on all 28,049 obligations; 6,728 obligations
are Written and fail at ⟨⟩.
Limits of (b): one obligation at a time; labels have at most one argument;
nesting depth two; handler arguments empty; the scratch `wrObl` is my
transcription of 2.2, written as `partial def`, not the interface's definition.
The reviewer's independent one-level check (209,088 cases, 0 violations) agrees.

Non-vacuity plan for the proofs round: the examples above by `decide` on the
interface's definitions; one list with a hole in each of the four corpus classes
(entry tail, defer row, clause row, Install ambient) that passes at a non-empty
filling and is Written; the mutant "Written without rigidKept" refuted by its
example; check (b) re-run against the interface's `wrObl`.

Sizes: W1 medium to large (see 4.3); W1-nec, W1-src, W-ign small; W-sep, W1-R by
`decide`; W2 small to medium.

Suspected defects: none. I could not construct a program whose honest package
fails Written.

2.5 The design alternative

The validator could choose a non-empty filling at target holes. Soundness would
survive (H5d). I do not recommend it: it puts a solver in the trusted surface,
least fillings are not unique when a hole is a target of several sources, and W2
shows the producer can do this itself. The W statements are completeness
statements; soundness is Part 3.

======================================================================
PART 3. H5: JUDGING AT DEFAULTS JUDGES WHAT IS BUILT (soundness; ruling (b):
proved first)
======================================================================

3.1 Which code builds the program from the package (checked by reading; the
reviewer traced the same)

- `validatedBy` (src/Features/Check/Strategy/Substitution.purs): prerequisites;
  G0 on `erase (settle P_in)` (line 129); `complete` once; `judgeObligations` on
  `settledOf completed`; then `compiledFrom problem completed`.
- Path 1, the witness: `compiledFrom` → `witnessOf problem completed` =
  `bindingsOf problem (erase (completedPackage completed))`
  (Complete.purs:57-61). It is offered only if `coverage` accepts it: every
  domain variable bound, the solved form, then `holeContract` at the defaults
  (src/Features/Check/Strategy/Witness.purs:78-83). `Certified` holds only a
  `Valid` and a `Compilation` (Domain/Verdict/Certified/Internal.purs:13, per
  the reviewer), and `build` takes only a witness
  (src/Domain/Elaborating/Build.purs).
- Path 2, `Valid` (fix 9): the exposed outside kinds, computed by
  `checkSubstitution` from `erase (settle P_in)`, not from P_cu
  (Substitution.purs:129, 157-162), reaching the solution record
  (src/Features/Check/Strategy.purs:135). It carries no rows and no marks.
- `erase` / `eraseTy` (Package.purs:61-81) drop every effect row and mark.
- Lowering: a type hole becomes the representative
  (src/Features/Specialize/Lower.purs:53), which is Int by `specialize =
  specializeWith TInt` (src/Features/Specialize.purs:47) (fix 7); a hole tail
  becomes no tail; "Rows are erased ... no Go type depends on one"
  (Lower.purs:42; Seeds.purs:77). Specialize.purs:49-50 claims "Programs print
  the same for any representative". I did not trace every Specialize module for
  uses of rows or marks in terms (inference beyond types).

So the built program depends on the package only through `erase P_cu` read at
lowering's defaults (path 1) and `erase (settle P_in)` (path 2). The obligations
read P_c, rows and marks included.

3.2 Statements

Model extension:

  def settleRT : RT → RT                 -- ReadBack/Type.purs `settled` =
  lowering's defaults: var (hole _) ↦ base int;
                                         -- record: fields settled, hole tails
                                         dropped; structural otherwise
  inductive Binding | free (n : Nat) | inline (t : RT)        --
  Domain.Verdict.Witness
  def bindingOf (s : VSort) : RT → Binding                    -- Witness.purs
  `bindingsOf`: a bare hole of the variable's own sort ↦ free
  def readB (s : VSort) : Binding → RT                        -- W §1.6: free n
  is hole n at sort s (a type hole, or a record of one hole tail)
  def witnessSub (pr) (P : Pkg) (v : Nat) : Option Binding    -- witnessOf
  def eraseM : MTy → RT                                       -- the erasure of
  a recorded marked type, defined on the model's MTy
  def substRT (σ : Nat → Option RT) : RT → Option RT          -- Candidate.purs
  `under` (lines 48-80): a variable ↦ its image;
                                                              -- a record: its
                                                              fields, then each
                                                              tail's image's
                                                              fields and tails,
                                                              then sorted
  def underRec (P : Pkg) (fields : List (Nat × MTy)) (tails : List MVarT) :
  Option RecRow
                                                              --
                                                              Package.purs:156-169,
                                                              174-177: own
                                                              fields, then each
                                                              tail image's
                                                              fields
                                                              -- spliced, fields
                                                              sorted by label,
                                                              tails sorted

  -- H5a (derived, small). The defaults the obligations judge are lowering's, on
  packages.
  def H5a : Prop := ∀ P v, eraseSub (settlePkg P) v = (eraseSub P v).map
  settleRT
  -- H5b (derived, small). The witness, read back, is the completed package's
  erasure.
  -- (amended 2026-12-12, owner approval: each flexible variable listed
  -- once, as the code's Map guarantees; closes [(0,type),(0,row)] on the
  -- empty package and settles F8)
  def H5b : Prop := ∀ pr P v s, (pr.flex.map (·.1)).Nodup →
    (v, s) ∈ pr.flex → FlexSortsApart pr P →
    (witnessSub pr (complete pr P) v).map (readB s) = eraseSub (complete pr P) v
  -- H5c (derived, medium). Erasure commutes with reading a recorded type
  through a package
  -- (record-free recorded types: MTy has no record constructor).
  def H5c : Prop := ∀ P m x, underTy P m = some x → substRT (eraseSub P) (eraseM
  m) = some (eraseTy x)
  -- H5c-rec (derived, small to medium; fix 4). The one place where splicing and
  sorting meet erasure:
  -- a recorded record read through the package, one level, on the existing
  rows-map record model.
  -- (fix-check A, coordinator, 2026-12-11) Package.purs `under` splices tail
  images in
  -- recorded order, then sorts fields stably; Candidate's `under` splices in
  sorted
  -- tail order. They agree only when no label occurs twice, so that is a
  hypothesis;
  -- a duplicate-label case goes into the records differential.
  -- (amended 2026-12-12, owner approval: the tail half of I3 (b)
  -- wrongSort; closes key 0 bound both to Int and to {5: Int})
  def H5c_rec : Prop := ∀ P fields tails r,
    (∀ v, MVarT.flex v ∈ tails → (P.types.lookup v).isNone = true) →
    underRec P fields tails = some r →
    LabelsDisjoint P fields tails →
    substRT (eraseSub P) (.record (isort (fields.map fun f => (f.1, eraseM
    f.2))) (isort (tails as TVar)))
      = some (eraseRec r)
  -- H5d (derived, small). What is built does not depend on how effect holes are
  filled.
  def H5d : Prop := ∀ (fill fill' : Nat → ERow) (x : HTy),
    eraseTy (fillTy fill x) = eraseTy (fillTy fill' x) ∧ eraseTy (fillTy fill x)
    = eraseTy (settleTy x)
  -- H5-types (derived corollary, WEAKENED; fix 3). The erasure of what the
  validator read is a
  -- function of the witness and of the erased recorded type.
  -- (fix-check C, coordinator, 2026-12-11) H5b covers only variables in
  pr.flex, so
  -- every flexible variable of m must be one of them; rigid variables are left
  as is
  -- by substRT.
  def H5_types : Prop := ∀ pr P m x, FlexSortsApart pr P →
    (∀ v, v ∈ flexVarsM m → v ∈ pr.flex.map (·.1)) →
    underTy (settlePkg (complete pr P)) m = some x →
    substRT (fun v => ((witnessSub pr (complete pr P) v).map (readB (sortOf pr
    v))).map settleRT) (eraseM m)
      = some (eraseTy x)

What H5-types says and does not say. It says: take the witness, read each
binding at lowering's defaults, substitute into the erased recorded type; the
result is the erasure of the type the validator judged. It does not say that
`eraseM m` is the type `build` gives that program point. That is the generator
link, and I made it a differential (H5f below). I chose both of the review's
options: the weakened corollary is what Lean proves, and the link is checked
beside H5e.

Why H5c-rec is believed true (inference; corrected by the fix-check): under
LabelsDisjoint the splice order does not matter, because a stable sort of fields
with distinct labels has one result; the erased image of a rows-map record is
already sorted, and sorting a part first does not change a stable sort of the
whole.

Labels: all derived. Published counterpart: only the general shape (a checker
and a builder reading one substitution); I cite nothing for it.

Examples. H5a: the dossier's `Log(h₁)` against `Log(h₂)`: judged equal because
both settle to Int, built with both at Int; H5a is what makes those the same
substitution. H5a's nearest false variant inside the model: `settleRT` that
keeps hole tails on records; then `eraseSub (settlePkg P)` drops a tail that the
right side keeps. H5b weaker variant ("for variables P_in binds"): separated by
a variable completion bound to a fresh hole, which must read back as `free`. H5c
without the `underTy = some` hypothesis is false (an unbound flexible variable).
H5c-rec: a recorded record `{b: Int | t}` with t ↦ `{a: Bool}`: both sides give
fields a, b in label order; a `substRT` that did not sort would give b, a. H5d
stronger variant ("the judgment does not depend on the filling") is false: that
is H3.

3.3 Provable, needs an extension, or stays a differential

- Provable with small additions: H5a, H5b, H5d (`settleRT`, `Binding`,
  `bindingOf`, `readB`, `witnessSub`). The reviewer found these sound by hand.
- Needs a model extension: H5c and H5-types (`eraseM`, `substRT`, on Part 1's
  `MTy` and `underTy`); H5c-rec (`underRec`; no change to TyG).
- Records, my recommendation (fix 4): prove the one-level case H5c-rec now, and
  add a records differential for records nested inside types (`under` against
  Candidate's `under` after erasure, on recorded records with tail images, a
  handler type in a field, a record in an arrow). I do not recommend lifting X6
  in TyG in this round: a record constructor in TyG touches every proved theorem
  over types (D3 and its dependents).
- Bounded differentials:
  [Correction, 2026-12-26: H5e (1) below is false as worded. Lowering reads
  one fact of a declaration's effect rows: whether the function's own row, or a
  row inside its parameter or result types, mentions a type variable, which
  makes the function generic (Seeds.purs `monomorphic`).
  See docs/plans/2026-12-26-h5e-h5f-links.md.]
  H5e. (1) `build` and lowering read nothing of the package but the witness, and
  nothing of effect rows or marks: lowering's printed output is unchanged when
  every effect row in the checked IR is replaced by ⟨⟩ and every mark by N, over
  the corpus, with a mutant that makes lowering read a row. (2) `settleRT`
  against lowering on every hole the corpus has. (3) (fix 7) the claim of
  Specialize.purs:49-50: printed output is the same under a second
  representative, over the corpus. (4) (fix 6, moved here from H5a) the mutant
  "lowering defaults a type hole to Unit while `settle` uses Int": a
  `Fail(hole)` payload judged keyed as Fail(Int) and built at Unit. This is an
  example about the code's two defaults agreeing, so it belongs to the
  differential, not to H5a, which is a statement inside the model.
  H5f (fix 3), the generator link: for every recorded marked type the generator
  emits, `eraseM (mtyOf t) = recordedWith forget t`, with `typeVar naming` and
  `forget` giving the same variable at the same program point
  (src/Features/Check/Generate/Marked.purs:94-110, 123-;
  src/Features/Check/Generate/Elab/Recorded.purs:25-45), and a witness image
  turned back into a checked type by `imageType` (Generate/Elab/Image.purs)
  erasing to that image. Checked over the corpus on exported structures, with a
  mutant that renames one variable.
- Not closed by any of this:
  J2. G0 judges `erase (settle P_in)`, while the witness is the completed
  package's erasure. J1 (proved) says the second extends the first; that G0
  accepts the extension is J2, unresolved (Substitution.purs: "Owed (Task 15)").
  The code's partial answer (fix 8): the witness is offered only if `coverage`
  accepts it, and `coverage` runs the solved form and `holeContract`, which
  judges every `Free` binding against the atoms at the defaults
  (Witness.purs:78-83; certify-argument C3). That is a check on each run, not a
  proof that G0 would accept.
  J-sound. Nothing here gives a dynamic meaning to a passed effect judgment
  (X4).

The existing Lean `H5` (`∀ os, Pass os ∅ ↔ Built os`, Statements/Defaults.lean)
should be withdrawn: what holds is that both read one substitution up to
erasure, not an iff with a built judgment.

======================================================================
PART 4. TOGETHER
======================================================================

4.1 Minimal new interface definitions

Part 1: ESrc (reused), MMark, MVarT, MTy, MRow, MObl; underTy, underRow, oblOf,
oblsOf; imagesTy, imagesRow, wkObl, InstallOwned; labsTy, i3j, payloadOK, rec3;
WellForced, pseudo, sigma, substTail, substObl, endsWith, forcedObl′, ownedHit′,
ForcedOK′, placed, renOf, Bare; judgeB, flagsOK, bindHole; markConds, E12.
`Problem` gains `obls : List MObl`, the instance results and `effRigids`.
Part 2: keyH, wrTy, wrRow, allFound, rigidKept, wrObl, Written, unmark, bindAll,
asH, Admissible; the generated corpus data C for W3.
Part 3: settleRT, Binding, bindingOf, readB, witnessSub, eraseM, substRT,
underRec, sortOf.
Invented (no published source): `Written` and its parts. Everything else
transcribes code or is standard.

4.2 Restrictions table, new rows

| # | Restriction | Why believed harmless | Challenge example |
|---|---|---|---|
| X9 | Recorded types have no records (as X6); arrow spines read structurally, not by the `stagesOf` loop | `unstages ∘ stagesOf` is the identity (Package.purs:83-98), by reading | A handler type in a record field |
| X10 | An effect variable is an ESrc number; paths, roles, provenance dropped. Being forced = membership in `Problem.forced` | Forced.purs:35 decides it from the path; the model takes the result | A `ResultClauses` variable at another path, which check 2's `unforced` refuses (Record.purs:171-174), cannot be written |
| X11 | Only obligations and instance results are modeled, not the annotations, nodes, ambient and signature tables (ruling 5) | ForcedOK′, SourceOnly and Written speak of obligations only | A forced tail inside an annotation |
| X12 | Record checks 1, 4 (beyond InstallOwned) and 6 are hypotheses, not transcriptions | They constrain the record, not the reading | A ClauseIntoC with no owning HandlerLit |
| X13 | `judgeOne`'s failure index, `limit` flag and first-failure order dropped (as X5) | Acceptance is "all pass" either way | none |
| X14 | `i3j` reads the types and effects maps only; the code's I3 (j) also scans the rows map (MalformedTerms.purs:70, 179-181) | Recorded and package types have no records in the model (X9, X6) | `Fail` inside a record field of a rows image |
| X15 | `rec3` folds check 5's `Fail` arity into check 3 | Only `Fail`'s argument count matters for keys | `Fail` with two arguments |
| X16 | `placed` reads obligations only; `ForcedOK′` checks that R ends with σ, not an exact copy of the instance result | The code's check is stronger (`elem ty copies.results`, RecordRefs.purs:95) | Right tails, different head |
| X17 | E12's equality half is not listed; it is TyEq's SameTerm conjuncts, inside Pass | B4a covers it through Pass | A mark mismatch inside an `Equal` |
| X18 | Marks are fixed by the package, not unknowns (ruling 4) | The validator has no mark search (Validate.purs:79-89) | J4 |
| X19 | W1 sends every hole to ⟨⟩ at once; no per-hole statement with the other holes at an arbitrary filling | The validator settles all holes at once (Complete.purs:49-50) | A per-hole version, which would need Written relative to a filling |
| X20 | Written reads keys at ∅ | Keys do not depend on effect fillings (Package.purs:228-245) | A `Fail` whose payload is a type hole: keyed as Int under every filling |
| X21 | H5: `build` and lowering are not modeled; the statements stop at RT. `Named` bindings not modeled | `Named` is uninhabited today (Elaborate.purs, step 5); the rest is H5e and H5f | A lowering that reads a handler mark |
| X22 | H5c: records nested inside types omitted (X6). Lifted for one level by H5c-rec; nested records go to the records differential | The splice-and-sort step is the same code at every depth (Package.purs:156-169) | A record with a tail image inside an arrow's parameter |
| X23 | W2: I3 on the spliced package is modeled only as far as `Admissible` and `WellForced`; declared marks, arities and the Console/Fail mark rule are not | They constrain the filling's labels, which W2 takes as given | A filling whose label carries an undeclared rigid mark |
| X24 | W3 is a statement about the corpus data C, not about every honest output | Ruling (a): a guarantee awaiting proof | A program outside the corpus whose read-back leaves a needed label unwritten |

4.3 Proof order and sizes (fix 5: soundness first)

1. Owner writes the interface (Parts 1-3). The Effects library must be built
   first.
2. Soundness: H5a, H5d, H5b (small); H5c (medium), H5c-rec (small to medium),
   H5-types (small, from a, b, c). These need only `underTy`'s definition, not
   B2, B3d or W. In parallel: B3a, B3b (small); B4a, B4b, B4 (small).
3. B3c (medium to large).
4. B1a, then B1b and B1 (medium).
5. B2a, B2b (medium); B2c, H3b′_sourceOnly, H3b′, B2-R (small).
6. B3d (small to medium).
7. W1: a generic row lemma, "a closed source into ⟨lρ ++ l′, t⟩ with every
   partner in lρ passes into ⟨lρ, closed⟩" (small, beside H1); the downward
   equality lemma `TyEq (fill x) (fill y) → wrTy x y → TyEq (∅ x) (∅ y)` (medium
   to large: one nested induction of D3's shape, one direction; the costliest
   item); assembly (medium). W1-nec, W1-src, W-ign (small). W-sep, W1-R and the
   controls by `decide`.
8. W2 (small to medium; shares B3d's lemma).
Differentials and gates, once step 1 is fixed: H5e and H5f first (soundness);
the records differential; I3 (j) and check 3; check 2 and `complete`; `under`
and `judgeB`; the W3 gate.
I give no token figure; D3 is the only comparable item and the dossier declined
to price it.

4.4 Changes needed to existing text (current text quoted)

Dossier docs/plans/2026-11-30-effects-proof-dossier.md:
- §4.3 H4 row: "H4 | The honest read-back leaves effect holes only in source
  positions | unresolved; a corpus count by polarity is owed". Change to:
  observed false on the corpus (step 0A (c), classifier cross-checked against
  Lean); replaced by W3.
- §4.3 H5 row: "H5 | Judging at defaults judges what is built (effect rows
  erased before Go; extends certify-argument C1-C2) | unresolved | Log(h₁) vs
  Log(h₂) both settle to Int". Change to H5a-d, H5c-rec, H5-types (derived), H5e
  and H5f (differentials), with J2 and J-sound named as open.
- §4.3: "E12, the mark path criterion, is outside `Pass`, so H2 and H3b say
  nothing about whether the ⟨⟩ default keeps the mark graph's acceptance." Add
  B4 and what it does and does not say.
- §4.3 H3b row: "The model checks tails, not that the copies are exact". Labels
  differ too; point to B2-R and H3b′.
- §4.3: after the H3 row, add W1, W1-nec, W-ign, W-sep, W1-R, W1-src, W2, W3.
- §4.2 R6 row: "in the code it comes from I3 (j), which refuses a keyless `Fail`
  at every depth, nested labels included ... so every label of a package I3
  accepts is WellKeyedLab". True of image labels only; cite B1's three legs.
- §8: "the bridge \"I3 (j) ⇒ every label is WellKeyedLab\" that R6's
  argument-reading instances take as a hypothesis" (→ B1); "that real forcing
  produces `ForcedOK` (record check 2 and the companion every Install emits),
  which H3b takes as a hypothesis" (→ B2); "which obligations a package
  produces, and the §4.3 polarity classification (`srcObl`) of their positions"
  (→ B3; the record produces the obligations, the package only reads them); "E12
  under the ⟨⟩ default: `Pass` judges E1-E9 only (§4.3)" (→ B4).
- §10: "D5, D6, J0′, J2, J3, J4, J-sound, H4 and H5 are not scheduled for
  proof". H5's statements become scheduled, first; H4 is withdrawn.
- §11: "Unresolved: P1/P2 (U6), H4, H5, D5, D6, J0′, J2, J3, J4, J-sound."
  Replace H4 and H5 with: W3 awaiting proof; H5e, H5f and the records
  differential owed.
Lean:
- Statements/Defaults.lean: "H4, **unresolved, not scheduled for proof**: the
  honest read-back leaves effect holes only in source positions." and "H5,
  **unresolved, not scheduled for proof**: judging at defaults (every effect
  hole ⟨⟩) judges what is built". Withdraw both definitions; add W3 over the
  corpus data.
- Model/Forcing.lean:17-19: "Each forced C tail, a hole of P_in, becomes a copy
  of its source R tail: forced hole `f` renamed to source hole `s`". Add that
  this is exact only for a bare-hole image.
- Statements/Consume.lean:114-116 (R6Hyp's comment crediting I3 (j)): point to
  B1.
docs/plans/r0-certify-argument.md, C1: it cites "Specialize.purs `specialize =
specializeWith TInt`; Lower.purs `TVar (Hole _)`" and says "C1 rests on reading
three lowering sites"; add H5e (2) and (3) as the checks that replace the
reading.
Step 0A note roadmap/step0a-2026-12-11.md: "Classifier is a JS transcription,
not cross-checked against Lean SourceOnly (the inference)." Now cross-checked;
counts unchanged.

4.5 Decisions for the owner, with my recommendation

1. Accept that ruling 8 is met by an exact characterization (W1, W1-nec, W-ign,
   W-sep) plus an awaiting-proof gate (W3), since no unconditional theorem is
   true? [Yes.]
2. Keep the validator's default, with no filling chosen at targets? [Yes; W2
   makes a validator-side solver unnecessary.]
3. Authorize building the W3 gate as specified in 2.3 (export of P_cu
   obligations for every read-back package, `wrObl` by kernel `decide`, two
   mutants, pinned counts)? [Yes. It is new export work, not yet built or run.]
4. Schedule the proof W3 awaits (a model of today's unifier and read-back) now
   or later? [Later, as its own round. W3 is completeness; under ruling (b)
   soundness goes first.]
5. Accept `Written` as invented machinery? [Yes. The extended bounded check
   found 0 violations in 1,009,764 cases, and W-ign states what it does not
   read.]
6. H5: accept H5a-d, H5c-rec and the weakened H5-types as the proved part, H5e
   and H5f as differentials, J2 and J-sound as named open items, and withdraw
   the Lean `H5` and `H4`? [Yes.]
7. Records in H5c: the one-level statement H5c-rec plus a nested-records
   differential, and not lifting X6 in TyG this round? [Yes.]
8. Schedule J2 in this round? [No; bring it separately. `coverage` and
   `holeContract` are the code's partial answer, checked on each run.]
9. B3b restated without `close`? [Accept.]
10. Keep ForcedOK′'s last clause although no example separates H3b′ with and
    without it? [Keep.]
11. B4 as "B4a plus monotonicity", and not E12 redefined so a missing partner
    violates it? [Yes.]
12. Authorize H5e (rows and marks blanked; second representative; `settleRT`
    against lowering) and H5f (generator link) as differentials, ahead of the
    others? [Yes, after the statements are approved.]

4.6 What was and was not checked

Run: the classifier cross-check (Part 0); both bounded checks of Written (2.4),
with the separating example and the two fix-10 examples evaluated; paper lines
re-read (l05.txt:397-401, 443-447, 464-466; bpps18.txt:409-431). Read for this
revision: Generate/Marked.purs:85-112, Generate/Elab/Recorded.purs:20-45, the
header of Generate/Elab/Image.purs, Specialize.purs:40-52,
Strategy/Witness.purs:70-90 and 155-165, Strategy.purs:128-138,
Substitution.purs:125-131, Candidate.purs `under` and `rowOf`. Not run: the W3
gate, H5e, H5f, the records differential. Inferences by hand, not
machine-checked: B4b, H3b′_sourceOnly, W1's proof route, W2, H5a-d, H5c-rec,
H5-types, and that P_cu's effect holes are P_in's. Taken from the reviewer's
trace, not re-read by me: Certified/Internal.purs:13 and
Substitution.purs:157-162. I cite no source I have not read; the least-solution
tradition in effect inference bears on 2.1, but I have no local text for it and
cite nothing.

Scratch files, all under a scratch folder (not kept) : X0.lean, x0.mjs
(classifier check); X2.lean (first bounded check); X3.lean (extended bounded
check, grammar in its header); Model.inc (the concatenated model text);
part1.txt (Part 1 as first sent).

Token use: I have no meter. The coordinator's document records the first round
as 263k measured. My estimate for this revision is about 90k, inside the 250k
cap; treat it as an estimate.

---

# Appendix A: the adversarial review of the round-2 draft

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

---

# Appendix B: the revision log and fix-check

## Check-in 1
Extended bounded check of Written (grammar fixed first; X3.lean): fully
recursive wrTy/wrRow; inner rows 0-1 label Log^N, tails closed/rigid 0/
hole 0/hole 1; argument types 8 arrows, 3 data types with a row argument,
12 handler types (3 R × C absent/⟨|hole 0⟩/⟨Log^M⟩/⟨|rigid 0⟩); labels
Log^N, Log^M, Op^N(a) for 15 types; 80 rows; obligations: equal of arrows
(6,400), equal of argument types (529, rule J included), consume under
atCall/clauseIntoC/atDefer (19,200), Install f ∈ {N, M} over 12 handlers
(1,920); 36 fillings. 28,049 obligations, 1,009,764 cases, 157,926 pass;
0 violate Written ↔ passes at ⟨⟩; 0 violate W1-nec; 14,682 losses all
failing Written; nested clauses alone decide 2,386. Written unchanged with
all marks N on all 28,049; on 6,728 Written holds while Pass at ⟨⟩ fails.
Fixes: 1 W-ign + W-sep; ruling 8 stated as exact characterization +
awaiting-proof gate. 2 W2 on P_in with Admissible + WellForced. 3
H5-types weakened (erasure of what the validator read is a function of the
witness and the erased recorded type); generator link becomes differential
H5f. 4 new one-level record statement H5c-rec on the rows-map model + a
differential for nested records (lifting X6 would touch every proved
theorem). 5 H5b, H5c, H5c-rec, H5-types to step 2. 6-10 applied; W3 over
the gate's input (every corpus read-back package incl. refused ones, wrObl
on exported P_cu obligations, two mutants); gate not yet built.

## Fix-check (Opus, ~50k): all review fixes and both rulings landed; four small remaining fixes
A (Important, inferred) H5c-rec may be false: the left side sorts tails
before splicing (Candidate's under, like recordedWith), Package.purs under
(166-169) splices in recorded order then sortWith fst; equal-label fields
from two tail images end in different order. Fix: disjoint-labels
hypothesis or equality up to reordering of equal-label fields; add a
duplicate-label case to the records differential.
B (Minor) W3 false whenever the gate pins an exception, and oblsOf may be
none on refused packages; restate over C minus pinned exceptions, or say
any exception refutes W3.
C (Minor) H5-types needs "every flexible variable of m is in pr.flex" (H5b
covers only pr.flex), or say how substRT treats rigid/out-of-domain vars.
D (Minor) wording: Written also reads written labels' arguments recursively.
Checked fine: W-ign, W-sep, W2 with Admissible (freshHoles binds only type
and record-row variables, Complete.purs:63-91), H5f, the new examples, all
cited lines.
Coordinator applied fix-check A-D to stmts2-revised-final-2026-12-11.txt
(backup .pre-fixcheck.txt): W3 now ∀ os, oblsOf = some os → Written os,
no pinned exceptions (any non-Written package refutes W3; oblsOf = none
counted separately); H5c-rec gains LabelsDisjoint (+ duplicate-label case
in the records differential); H5-types gains "flexible variables of m are
in pr.flex"; wording on Written's reads corrected. New names to define in
the interface: LabelsDisjoint, flexVarsM.
