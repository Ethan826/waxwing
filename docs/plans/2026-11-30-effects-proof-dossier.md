# Effect-validator proof dossier: completed dossier, revision 4 (approved)

I read the repo. The checkout is on `integrate/scope-a` at 2e21c93b, an ancestor
of main (1218de4f). I checked with `git diff` that main's `src/` equals
b0fb210e, and that every source file cited here is identical at 2e21c93b and on
main. The only Effects file that differs is `RecordCompanions.purs`, which is
not cited. I read `research/amin-mark-oracle/oracle.mjs` and the papers in
`/Users/ethan/Desktop/waxwing-papers/`, which are `l05.txt` (the July 23, 2005
draft, revision 76) and `bpps18.txt`. I created and edited no files and ran no
builds, tests or `lake`. No tool call was denied.

Paper citations of the form `waxwing-papers/<file>:<line>` point into the
owner's local copies of the papers, kept outside this public repo (Leijen 2005,
"Extensible records with scoped labels", the July 23, 2005 draft; Biernacki,
Piróg, Polesiuk and Sieczkowski, "Handle with Care", POPL 2018). Each citation
also names the rule, figure or section, so it can be checked against any copy.

Evidence words: **checked** means read at file:line or worked by hand;
**inferred** means reasoned only.

Approvals: statements, **approved by the owner 2026-11-30 (revision 3.1)**;
completed dossier, **approved by the owner 2026-11-30 (revision 4)**. The
owner ruled that there are two approvals.
Approval of the statements authorizes proving them in Lean and nothing more: no
checker change, and nothing is adopted before the second approval. The
second approval accepts this dossier as the record of what is proved and
what is not; it changes nothing in the checker, and §8 and §11 list what
any reliance on the effect checker still needs.

Revision 5 (2026-12-11): the owner approved a second round of statements,
for the §8 bridges and the defaults (approval 1 of 2 for that round). The
approved text is docs/plans/2026-12-11-effects-statements-round2.md
(amended 2026-12-12: three hypotheses added after the Lean faithfulness
review); §4, §8, §10
and §11 below
point to it. Nothing in that round is proved yet.

Owner rulings applied (2026-11-30, settled):
- `nofail` carries at most one rigid mark (X3).
- No Mathlib.
- `Effects` is a second library inside research/composition-proofs, sharing its
  toolchain and axioms gate.
- Two approvals.

## Revision 5 changes

(revision 5, 2026-12-11) Statements for the bridges §8 listed as
unproved, and for the defaults, approved by the owner; the full text,
with its two adversarial reviews and fix-check, is
docs/plans/2026-12-11-effects-statements-round2.md. In short:
- B1-B4: every label a consumption reads is keyed (from I3 (j), record
  check 3 and E9); real forcing is a row substitution of completion's
  shape (`ForcedOK′`; the proved H3b is its bare-hole case); which
  obligations are judged, read through the package (`oblOf`); E12 adds no
  acceptance condition beyond E1-E9.
- H4 is withdrawn: on the corpus most default-filled effect holes also sit
  in target positions (2026-12-11 step 0A, classifier cross-checked
  against `SourceOnly`). W1 and W1-nec replace it: once some filling
  passes, the ⟨⟩ default passes exactly when `Written` holds (a decidable
  check on the labels written before the holes; W-ign and W-sep say what
  it does not read). W3, that real packages are `Written`, is a direct
  corpus gate, awaiting proof (owner ruling: guarantees tantamount to a
  proof are acceptable while a proof is pending).
- H5 is split: H5a-H5d, H5c-rec and H5-types are to be proved, first in
  the proof order (owner rule: soundness as early as possible); H5e (the
  built program reads only the erased witness) and H5f (the generator
  link) are differentials; J2 and J-sound stay open.

## Revision 4 changes

(revision 4, 2026-11-30, completed-dossier review) Every statement §10
schedules is proved in Lean (Effects/Proofs, commit 7b47b2e1), and the
gate passes. The adversarial review of the proofs found no statement
proved more weakly than stated, and asked for these text changes:
1. The title and §4's status line now describe a completed dossier.
2. §5 names the controls now mechanized (Effects/Proofs/Controls), the
   items that stay unmechanized and why, and the substitute for the
   36-pair check.
3. §6 lists every theorem that uses `Classical.choice`.
4. §7 records that the mark oracle and u7 are retired as evidence.
5. §8 adds K3 to the proved link and lists the model transcriptions the
   new theorems rest on.
6. §4.3, H2 and H3b state that `Pass` judges E1-E9 only.
7. §10's unscheduled list gains D6 and J4; §11 is refreshed.

## Revision 3.3 changes

From the recheck of the revision-3.2 interface ("fit after these
fixes"; it confirmed the H3b finding) and the owner's ruling of
2026-11-30, applied as labelled amendments:
1. H3b becomes a positive statement, derived from H2 and its first step
   `H3b_sourceOnly`; it leaves §4.6 and is scheduled with H2 (owner
   ruling).
2. The forcing shape follows record check 2: a forced tail may also end
   an `AtInstalledC` source (recheck I1).
3. J5's rationale corrected: the sorts meet in the witness, not in G0's
   substitution (recheck M1).
4. I3's separation of sorts cites check (b) `wrongSort` (recheck M2).
5. Agent C also takes R3 and `EdgePre edgeW` as hypotheses (recheck M3).

## Revision 3.2 changes

From the fidelity review of the Lean interface ("fit after these fixes")
and the owner's rulings of 2026-11-30, applied as labelled amendments:
1. J5 restated over type and record-row holes; the package model gains
   the record-row map (X6 narrowed); J1 covers both halves of `erase`
   (owner ruling).
2. D4 reads DesignEq as FX008's structural copy of R (owner ruling).
3. H3b's forcing is restricted to completion's shape (review I1); the
   interface writer reports the restricted refutation false (§4.3 H3b).
4. K3 added, the bridge from the code's checks (review I2).
5. R3-R and R6 split between agents B and C (review I3); R2's example
   (iv) needs no D3 (review M1).
6. §4.3 names its two unlisted conservative positions (review M3).

## Revision 3.1 changes

From the check of revision 3 (no blocking findings, no false statement; "approve
after these fixes"), applied by the coordinator:
1. R6's argument-reading instances take "every label of s and ρ is WellKeyedLab"
   as a hypothesis, and §8 lists the bridge from I3 (j) among the unproved
   items.
2. R1-R, R5-R and R2's example (iv) move to step 7 under agent C, since they
   need D3 for KeyPER of R_full or R_noMarks.
3. D-d: WellKeyed preservation holds for Eqv both ways, and for SubB only from
   right to left.
4. X8's withdrawal cites I3 (g) as well as generation.
5. D1: `R_full = R_noMarks ⊓ R_bareEq` extensionally, not by definition.

## Revision 3 changes

1. **Finding 1 (D3's domain).** D3 now says TyEq is reflexive **on**
   WellKeyedTy, which is one direction only. The "exactly" claim becomes the new
   refutation D3-R2, using the owned-C handler `h` (checked at
   Handler.purs:60-61, 96-98, 127-129). §4.2's D3 row explains why I chose this
   over an exact domain.
2. **Finding 2 (PER, not equivalence).**
   - §2 defines `KeyPER` (symmetric, transitive, key-respecting) and `ReflOn R
     x` (R a a for every label of x).
   - R1-gen, R2, R3, R4 and R5 are restated with these hypotheses, plus `ReflOn`
     on the rows involved.
   - R0 needs only a symmetric R.
   - New refutation R1-R, the reviewer's counterexample.
   - The nested induction is restructured. D3 is proved with two new generic
     lemmas, R1-per and R1-conj, whose hypotheses are local to the labels being
     compared. R1-W then follows from R1-gen and D3 after the induction.
   - §5's hypothesis inhabitants are now a PER for each reading.
   - §10 schedules R6's argument-reading instances after D3.
3. **Finding 3 (H1 and `aborts`).** H1 (d) is stated about the HandlerLit check,
   `HandlerLitOK m c := ¬aborts c ∨ holds M m` (Sites.purs:69). Passing on the
   big row implies passing on the small row. The extra labels are now `l′`, not
   `m`. New refutation H1-R covers the literal direction.
4. **Finding 4 (R2 and R4 hypotheses).** R2 and R4 carry `KeyPER` and `ReflOn`
   in PER form. R4 (b) and R3 also take `EdgePre`. R2 and R4 (a) need no Edge
   hypothesis, because both sides read Edge on the same rank pairs. The "Edge
   invariant under R" hypothesis belongs to R5, which lacked it, and R5 now has
   it (new refutation R5-R).
5. **Finding 5 (K1's gloss).** §2 defines `R_full`, `R_noMarks`, `R_bareEq` and
   `R_key` with an explicit key conjunct. K1's gloss now claims only that ref
   equality plus ArgsEq gives equal keys. New lemma K2 says the conjunct is
   redundant inside RowEqual (grouping) but not inside Eqv.
6. **Minor.**
   - R3-R names its readings and gives the differing-marks example for bareEdge.
   - D-d notes that the swap with `Option` keys lets a keyless label pass a
     keyed one, which is harmless only because of the WellKeyed conjuncts.
   - The revision-2 change list's I5 item is corrected: F1 is a direct
     transcription of `framed`.
   - Revision 2's §2 "D-e" is renamed D-h, and the letter D-e stays retired.
   - WFMarks is removed (X8 is withdrawn, with the reason).
   - Polarity says explicitly that FailConcrete's t is unclassified
     (conservative) and that holes inside unread C-label arguments are classed
     as equality (conservative).
   - X2's challenge now uses `Fail(Maybe Int)` / `Fail(Maybe Bool)`.
   - PathOK's body is stated, including the oracle's same-class exclusion, and
     M5's example is reworked against it.
7. **Rulings recorded:** X3 (one rigid mark per `nofail`; several is a backlog
   candidate beside FX014), no Mathlib, the library's placement, and two
   approvals.
8. **Paper citations** are re-checked against `waxwing-papers/` and re-pointed
   there.
9. **Found while revising** (not from the review):
   - L05 Fig. 1 has no eq-refl rule. Eqv's `refl` is therefore an adaptation
     (new D-i), and R0 is relabeled.
   - The line references for L05 and BPPS18 were wrong.
   - The path to `Marked.purs` was wrong.
   - R6 omitted the seven call-reading sites.
   - D3's transitivity needs R1-conj (D1's generic form), but revision 2
     scheduled D1 after the induction.

## Revision 2 changes (shortened)

- B1: a directional `Edge` apart from `R`, and refutation R-dir.
- B2: SubB's swap carries `key a ≠ key b`, and refutation R3-R.
- B3: labels are `PLabel` with `Option` keys, the keyless refusal is
  transcribed, and refutation D3-R.
- B4: R1 is split into R1-gen and R1-W, and K1 is added.
- I1, I2: H2's obligation model gains Install, HandlerLit and FailConcrete, and
  polarity is computed over P_cu.
- I3: the effort estimates are revised.
- I4: new distinguishing examples for M2, D2 and M5.
- I5: new statement F1, a direct transcription of E5 `framed`, whose per-label
  condition is `holds p.mark f` against the frame mark. (Revision 2 called it "a
  consumption instance", which was wrong.)
- I6: §9 correction 2.
- Minor items: the BJSL laws, R0's hypotheses, R6's `ClauseIntoC` tail, the
  reading names, the marks on `Fail`/`Console` (since withdrawn, X8), and X2.

## 0. What this stage covers

A2 is the trusted effect validator, `Features.Check.Strategy.Effects.*`. It
judges one completed package against obligations E1-E12. This draft states
theorems for:
- V6, marks;
- V1, the empty-row default;
- V3, row equality;
- V4, consumption, with Definition 4.2;
- V5, Definition 4.1 with rule J;
- E5's framing;
- the joint argument with G0, the record-side substitution check.

An approval authorizes proving these statements only. It does not authorize
implementation, adoption or any change to the validator.

Names used below:
- **R** is a handler type's inference row; **C** is its clause row. Generic pair
  relations are also written `R`; context makes clear which is meant.
- **Marks**: N means cannot fail, M means may fail, and `J S` is the join of the
  declaration's rigid `nofail(k)` marks in S.
- **Rule J**: a side without its own C uses R as its C.
- **P_cu** is the completed package. **P_c** = `settle P_cu` is its settled
  interpretation (spec §2.4).
- **Edge**: for a matched pair, mark(ρ occurrence) ⊑ mark(s occurrence).

## 1. Prior art (from the 2026-11-30 prior-art notes; caveats kept)

- **L05** (Leijen, "Extensible records with scoped labels", TFP 2005; local copy
  is the July 23, 2005 draft, revision 76). Fig. 1 is at
  `waxwing-papers/l05.txt:129-161` (checked):
  - The rules are eq-var (129), eq-const (132), eq-app (~139), eq-trans (145),
    eq-head (150-153: the same label l, with τ ≅ τ′ and r ≅ s) and eq-swap
    (155-158, with l ≠ l′).
  - There is **no eq-refl rule and no symmetry rule**. The text calls the first
    three rules "standard" and says eq-swap applies "if (and only if) their
    labels are different" (`l05.txt:185-191`).
  - Reflexivity follows structurally from eq-var, eq-const and eq-app, with
    eq-head on row extensions. This is the reference ≡.
- **L17** (Leijen, POPL 2017), §3 and Fig. 2, PDF p.6 of the Nov-2016 author
  copy. The proceedings are pp. 486-499; whether they start at p.485 is
  unchecked. There is no local text, so nothing here was re-checked this
  revision.
  - Labels are compared by constant.
  - [APP] (Fig. 3) and [OPEN] (§3.2 p.7) are what R2 and R4 compare against.
  - [CLOSE]'s claim that the typeable programs are unchanged is argued
    informally in L17. No proof was read.
- **L14** (Leijen, MSFP 2014). Not re-checked; no local text.
  - Fig. 9 p.126 gives EFF-HEAD, EFF-SWAP and EFF-TAIL.
  - Thms 7-8 (pp.124-125) carry soundness, completeness and termination over
    from L05.
  - Rows are opened only at let-bound instantiation.
  - `inject` is in §2.4.1, pp.104-105.
- **BPPS18** ("Handle with Care", PACMPL 2(POPL) art. 8). Checked against
  `waxwing-papers/bpps18.txt`:
  - Fig. 4, p.8:9 (`bpps18.txt:409-422`): refl, trans, the unconditional swap
    `⟨l1, l2 | ε⟩ ≤ ⟨l2, l1 | ε⟩` (411), `⟨⟩ ≤ ε`, and head congruence with the
    same `l` on both sides (413-414).
  - Duplicates are allowed (§2.3, `bpps18.txt:427-429`).
  - Effect labels are bare names `l ∈ EN` with no arguments (Fig. 1,
    `bpps18.txt:234-245`). This is why its swap needs no side condition.
  - Soundness is Thm 9, p.8:17 (`bpps18.txt:818`), and the development is in Coq
    (`bpps18.txt:18, 194-198`).
  - The Coq artifact was **not inspected**, and the inversion lemma for row
    variables is ours.
- **Koka** `src/Type/Unify.hs` (dev @627273a6): skolem tails fail with
  `NoMatchSkolem`. This is implementation evidence for the rigid-tail rule. Not
  re-checked.
- **Ahman & Bauer** (ESOP 2020), Fig. 1 p.11: the nearest relative of a separate
  C. **Nothing published covers rule J.**
- **MMNS11**: Waxwing's use is "adapted: one-sided". The journal pages are
  unchecked.
- **Lattices**: Mathlib has the analogous `Finset` lemmas, but **no Mathlib**
  (owner ruling, 2026-11-30). M1-M3 need only case analysis. The power-of-2
  embedding in Burris-Sankappanavar (exercises only) is not used.
- **Not accessed**: RM99, System C/Effekt, Frank, the Bauer-Pretnar 2014 text,
  Zhang-Myers, Rω, the artifact repositories, and TAPL's substitution
  proposition.
- **Searched for and not found**: any Lean development of row-polymorphic
  effects, and any mechanized scoped-label unification.

## 2. Model and definitions (Lean interface sketch, no proofs)

Placement (owner ruling): a second `[[lean_lib]] Effects` in
research/composition-proofs, on its toolchain `leanprover/lean4:v4.35.0`
(checked: `lean-toolchain`), with no Mathlib. It shares that project's axioms
gate:

`bash ~/.claude/skills/proof-dossier/check-axioms.sh Effects Effects/Axioms.lean
effects-axioms.out effects-theorems.txt`

The `lakefile.toml` today has `defaultTargets = ["Composition"]` (checked), so
`Effects` must be added there or built by name. One owner writes
`Effects/Statements.lean`.

```lean
namespace Effects
/-! Marks -/
abbrev Rigid := Nat
inductive Term | n | m | j (s : List Rigid)
def norm : Term → Term                         -- j [] ↦ n
def holds : Term → Term → Bool                 -- Term.purs:27-32
-- Term.purs:34-35: norm equality; j by membership
def SameTerm (x y : Term) : Prop
def evalB (v : Rigid → Bool) : Term → Bool
-- bounded join-semilattice, own structure
structure BJSL (L : Type) where
  le : L → L → Prop; sup : L → L → L; bot top : L
  le_refl le_trans le_antisymm                 -- partial order
  le_sup_left le_sup_right sup_le              -- sup is the least upper bound
  bot_le le_top                                -- bot least, top greatest
def ValidBool (x y : Term) : Prop := ∀ v, evalB v x ≤ evalB v y
def ValidAll  (x y : Term) : Prop := ∀ L (B : BJSL L) (v : Rigid → L), B.le
    (evalL B v x) (evalL B v y)
-- P3; one rigid mark per constant (X3, ruled)
inductive Const | n | m | r (k : Rigid)
inductive Node | pos (i : Nat) | const (c : Const)
structure MarkProblem where edges eqs : List (Node × Node)
def TermSol (P) (τ : Nat → Term) : Prop; def TwoSol (P) (v) (σ : Nat → Bool) :
    Prop
-- PathOK transcribes oracle.mjs `pathVerdict` (oracle.mjs:58-69):
-- equivalence closure of P.eqs (`classesOf`)
def SameClass (P) : Node → Node → Prop
def Clash (P) : Prop :=                          -- `constantOf` returns null
  ∃ c c' : Const, c ≠ c' ∧ SameClass P (.const c) (.const c')
-- `reaching`: through classes along edges
inductive Reaches (P) : Node → Node → Prop
  | same : SameClass P u w → Reaches P u w
  | step : SameClass P u u' → (u', w') ∈ P.edges → Reaches P w' w → Reaches P u
      w
def PathOK (P) : Prop := ¬ Clash P ∧
  ∀ a b : Const, a ≠ b → a ≠ .n → b ≠ .m →
    -- the oracle's `find(a) !== find(b)`
    ¬ SameClass P (.const a) (.const b) →
    ¬ Reaches P (.const a) (.const b)
noncomputable def leastTerms (P) : Nat → Term

/-! Rows, generic. Keys are partial, as in the code. -/
inductive Tail | closed | rigid (r : Nat)
structure Row (A) where labels : List A; tail : Tail
variable (key : A → Option K) (R S Edge : A → A → Prop)
def WellKeyed (x : Row A) : Prop := ∀ a ∈ x.labels, (key a).isSome
def ReflOn (x : Row A) : Prop := ∀ a ∈ x.labels, R a a
structure KeyPER : Prop where                    -- a PER that respects keys
  symm  : ∀ a b, R a b → R b a
  trans : ∀ a b c, R a b → R b c → R a c
  keys  : ∀ a b, R a b → key a = key b
structure EdgePre : Prop where                   -- Edge is a preorder
  refl : ∀ a, Edge a a; trans : ∀ a b c, Edge a b → Edge b c → Edge a c
def EdgeResp : Prop := ∀ a a' b b', R a a' → R b b' → (Edge a b ↔ Edge a' b')
-- Handler.purs `rowEqual` (102-121): both rows grouped (a keyless label
-- refuses);
-- right's keys ⊆ left's; per key equal counts, the r-th with the r-th by R;
-- tails equal.
def RowEqual (x y : Row A) : Prop
inductive Eqv : Row A → Row A → Prop           -- adapted from L05 Fig. 1 (D-i)
  | refl x | trans : Eqv x y → Eqv y z → Eqv x z
  | head : R a b → Eqv ⟨l,t⟩ ⟨l',t'⟩ → Eqv ⟨a::l,t⟩ ⟨b::l',t'⟩   -- eq-head
  -- eq-swap, l ≠ l′
  | swap : key a ≠ key b → Eqv ⟨a::b::l,t⟩ ⟨b::a::l,t⟩
def Edges (s ρ : Row A) : List (A × A)          -- (r-th κ of s, r-th κ of ρ)
def EdgesHold (s ρ : Row A) : Prop := ∀ p ∈ Edges s ρ, Edge p.1 p.2
-- Consume.purs `consumed` (89-134): both sides well keyed; every s label has
-- its rank partner;
-- R on each pair; Edge on each pair; if useTail and s.tail = rigid ϱ:
-- ρ.tail = rigid ϱ ∧ ∀ κ, count κ ρ = count κ s (Definition 4.2). A reading
-- that does not
-- read arguments instantiates R := R_key; one that does not read marks, Edge :=
-- ⊤.
def E2Row (useTail : Bool) (s ρ : Row A) : Prop
inductive SubB : Row A → Row A → Prop           -- adapted from BPPS18 Fig. 4
  | refl x | trans | empty ε : SubB ⟨[],.closed⟩ ε
  | head : R a b → Edge a b → SubB ⟨l,t⟩ ⟨l',t'⟩ → SubB ⟨a::l,t⟩ ⟨b::l',t'⟩
  -- L05/L17's side condition
  | swap : key a ≠ key b → SubB ⟨a::b::l,t⟩ ⟨b::a::l,t⟩

/-! Waxwing types, mirroring Domain.Verdict.EffectPackage; records omitted (X6)
    -/
inductive ERef | eff (e : Nat) | fail | console
mutual
inductive Ty | base (b : Nat) | var (v : Nat) | arrow (p : Ty) (e : ERow) (r :
    Ty)
  | data (t : Nat) (as : List Ty) (rs : List ERow)
  | handler (e : Nat) (as : List Ty) (m : Term) (inf : ERow) (cl : Option ERow)
structure Lab where ref : ERef; args : List Ty; mark : Term     -- PLabel
inductive ERow | mk (ls : List Lab) (t : Tail)
end
-- Package.purs:226-245
def typeHead : Ty → Option Head; def keyW : Lab → Option LabelKey
-- every label at every depth keyed
def WellKeyedTy : Ty → Prop
def WellKeyedLab (a : Lab) : Prop := ∀ p ∈ a.args, WellKeyedTy p
def TyEq : Ty → Ty → Prop                       -- Equal.purs `samePTy` (46-66)
def ArgsEq (a b : Lab) : Prop := a.args.length = b.args.length ∧ Forall₂ TyEq
    a.args b.args
-- Readings as pair relations, each with an explicit key conjunct (K1, K2):
-- withMarks, Handler.purs:51-52
def R_full    a b := keyW a = keyW b ∧ ArgsEq a b ∧ SameTerm a.mark b.mark
-- marksIgnored (56-57); Consume's argument readings (128-140)
def R_noMarks a b := keyW a = keyW b ∧ ArgsEq a b
-- bare (60-61)
def R_bareEq  a b := keyW a = keyW b ∧ SameTerm a.mark b.mark
-- Consume readings with arguments false
def R_key     a b := keyW a = keyW b
def RowEqW (rd) := RowEqual keyW (R_rd)
-- ρ partner ⊑ s occurrence
def edgeW (a b : Lab) : Prop := holds b.mark a.mark = true
def EdgeTop (a b : Lab) : Prop := True
-- Consume-side readings (Consume.purs:75-83, Record.purs:110-124) as (R, Edge,
-- useTail):
-- call (R_noMarks, edgeW, true): AtCall AtPerform AtApply AtPipe AtStage
-- AtCallback AtFail
-- noEdge (R_noMarks, EdgeTop, true): InstallR, ClauseIntoR
-- bareEdge (R_key, edgeW, true): ClauseIntoC
-- installedC (R_key, edgeW, false): AtInstalledC
-- labelsOnly (R_noMarks, edgeW, false): AtDefer, AtDeferredRow
def Def41 : Ty → Ty → Prop; def DesignEq : Ty → Ty → Prop
-- Sites.purs `framed`/`outer` (171-199)
def Framed (f m : Term) (C ρ : ERow) : Prop
def aborts (c : Row Lab) : Bool                 -- Sites.purs:161-162
-- Sites.purs:69
def HandlerLitOK (m : Term) (c : Row Lab) : Prop := ¬ aborts c ∨ holds .m m
def DeferOK (d : Row Lab) : Prop                -- Sites.purs:96-105
def EntryOK (r : Row Lab) : Prop                -- Sites.purs:109-116

/-! Holes, obligations, packages -/
inductive HTail | closed | rigid (r) | hole (h : Nat)
inductive Obl | equal (x y : HTy) | consume (rd : Reading) (s ρ : HRow)
  | handlerLit (m : Term) (cs : List HRow) | install (f : Term) (h : HTy) (ρ :
      HRow)
  | defer (d : HRow) | entry (r : HRow) | failConcrete (t : HTy)
def Pass (os : List Obl) (fill : Nat → Row Lab) : Prop
-- §4.3's polarity, over P_cu's obligations
def SourceOnly (h : Nat) (os : List Obl) : Prop
```

**Definitional choices to review:**
- D-a. `J S` is a list read as a set.
- D-b. `leastTerms` is classical, so `Classical.choice` will appear in M6.
- D-c. Rows are finite and completed. Their tails are closed or rigid.
- D-d. Keys are partial, and the code's refusal of keyless rows is transcribed.
  This replaces revision 1's exclusion of keyless labels.
  - Because keys are `Option`, Eqv's and SubB's swap side condition `key a ≠ key
    b` holds for a keyless `a` against a keyed `b`, so a keyless label can pass
    a keyed one.
  - This is harmless only because every theorem carries `WellKeyed` conjuncts or
    hypotheses on the rows it relates. Eqv with key-respecting R preserves
    WellKeyed along a derivation in both directions (head keeps the key, swap
    only permutes). SubB does not going forward: its empty rule gives `⟨⟩ ≤
    ⟨Fail(var 0)⟩`. It preserves WellKeyed from right to left (from ρ back to
    s), the direction R3 uses for intermediate rows (worked by hand, revision
    3.1).
  - No statement relates a non-WellKeyed row by Eqv or SubB.
- D-e. Retired in revision 2. The letter is not reused.
- D-f. Failure order and the `limit` flag are not modeled.
- D-g. Definition 4.1 is transcribed with its case split (c)/(d) as written.
- D-h (revision 2's second "D-e", renamed). Equal-side readings compare marks
  inside the pair relation (by `SameTerm`). Consume-side readings carry marks
  only through `Edge`, which is directional and lies outside L05/L17.
- D-i. Eqv has `refl` as a rule on rows. L05 has no eq-refl and derives
  reflexivity from eq-var, eq-const, eq-app and eq-head (`l05.txt:129-161`). The
  rule makes `Eqv x x` hold even where `R` is not reflexive on x's labels, which
  is why R1-gen and its relatives carry `ReflOn` (refutation R1-R).
- D-j. Every reading carries an explicit key conjunct. The code has none: it
  gets key equality from grouping (Handler.purs:113-121; Consume.purs:121-126).
  K2 shows the conjunct is redundant inside RowEqual. Inside Eqv it is needed.

## 3. Restrictions table

| # | Restriction | Why believed harmless | Challenge example |
|---|---|---|---|
| X1 | Completed, settled rows; no inference or postponement | Obligations read P_c (statements §4) | O5: today postpones a pair whose `Fail` head is unknown |
| X2 | Keys are partial and coarse. Keyless labels are refused, not reasoned about, and `Fail` labels whose payloads share a head share a key | Refusals are conservative: they mean "cannot certify". I3/E9 dispose of keyless labels (spec §4.2), and the code refuses any keyless row (Handler.purs:104; Consume.purs:91-99). Same-key labels never commute, as with L05's scoped labels (`l05.txt:185-191`) | `Fail(a)` with `a` rigid is refused. `⟨Fail(Maybe Int), Fail(Maybe Bool)⟩` against its swap is unequal: both key as `FailKey (HeadData Maybe)` (Package.purs:229-240), though a key on the full payload type would let them commute (R1-gen example 3) |
| X3 | P3 constants in M4-M6: one rigid mark per constant | **Ruled by the owner 2026-11-30**: `nofail` carries at most one rigid mark, so M4-M6 may assume this. Several marks per `nofail` is a backlog candidate beside FX014 | `nofail(k, l)` would give the constant `J{k,l}`; excluded by the ruling |
| X4 | No dynamic semantics | Static theorems only | K1's sim7 |
| X5 | Failure order and `limit` not modeled | They affect reporting only | A Definition 4.2 failure reported as ordinary |
| X6 | No record types (O6), except the package's record-row map (its rows' fields and tails, so record-row holes), modelled for J1 and J5 (amended 2026-11-30, owner ruling); records nested inside types stay omitted | O6 is proposed and unchecked | A handler type in a record field |
| X7 | Today's checker not modeled | Its compatibility stays tested | D5, J0′ |
| X8 | **Withdrawn in revision 3.** Revision 2 assumed WFMarks (`Fail` and `Console` labels carry N) but no statement used it | The theorems quantify over every mark on every label, a superset of what generation records (src/Features/Check/Generate/Marked.purs:157) and of what I3 (g) enforces: `Console` and `Fail` labels carry N (MalformedTerms.purs:85-87). WFMarks is therefore a checked invariant that the proofs do not need. No statement's truth depends on these marks: the validator reads them only through `holds`/`sameTerm`, like any other label, and E6 skips `Fail` labels (Sites.purs:96-105). Inferred | It would be needed only for the meaning of a `Fail` label's mark (X4, D6), which stays unresolved |

## 4. Statements

Labels: published / derived / experimentally checked / unresolved.
(revision 4, 2026-11-30, completed-dossier review) Every statement §10
schedules is **proved**, and every refutation in §4.6 except J0 is
mechanized as a negation theorem. Each is proved in Lean as
`<ID>_holds`, whose type is the interface's `Effects.<ID>` (IDs with
`-` and `′` spelled `_` and `'`): M1-M6, M1-R and M-R2 in
Effects/Proofs/Marks (namespace `Effects.MarkProofs`); R0-R5, R4-R,
R-dir, R3-R's R_key part, R6's R_key part, F1, H1 and H1-R in
Effects/Proofs/Rows; K1-K3, D1-D4, D3-R, D3-R2, R1-W, R1-R, R5-R, R3-R's
R_noMarks part, R2's example (iv) and R6's argument-reading part in
Effects/Proofs/Types; H2, H3, `H3b_sourceOnly`, H3b, J1 and J5 in
Effects/Proofs/Defaults. The rows marked unresolved stay unproved.
"Keeps" names the existing test that stays as the link from model to code. "By
hand" after an example means I worked it by hand in this revision or in revision
2.

### 4.1 V6 marks

| Id | Statement | Label | Distinguishing example | Effort | Supersedes / keeps |
|---|---|---|---|---|---|
| M1 | `holds x y = true ↔ ValidBool x y` (raw terms) | derived | `J{a,b} ⊑ J{a}` fails at v(b)=M, while `J{a} ⊑ J{a,b}` holds | small | Supersedes the 36-pair check as evidence; keeps test/r0-a2-terms.test.mjs "holds over every valuation" |
| M2 | `holds x y = true ↔ ValidAll x y`, with N=⊥ and M=⊤. Adds nothing about the code beyond M1: reading M as ⊤ is a modeling choice. ⇒ by the BJSL laws, ⇐ by instantiating Bool | derived | Variant: M read as an arbitrary element, not ⊤. `J{a} ⊑ M` holds by `holds` but fails in the variant when v(a) is above M's reading | small | none |
| M3 | `SameTerm x y ↔ ∀ v, evalB v x = evalB v y` | derived | `J{a}` vs `J{a,b}` | small | Keeps "norm equality exact" |
| M1-R | `holds` without `norm` matches validity | **refuted** | `J ∅ ⊑ N` | — | negation theorem |
| M4 | `(∃ τ, TermSol P τ) ↔ ∀ v, ∃ σ, TwoSol P v σ` (P3; X3 ruled) | derived (no published procedure; RM99 not accessed) | The class {N, J{a}} separates this from the "∃ v" variant | medium-large | Supersedes research/amin-mark-oracle run.mjs as evidence for §5 |
| M5 | `(∃ τ, TermSol P τ) ↔ PathOK P`, with PathOK as stated in §2 (oracle.mjs:58-69) | derived | Variant PathOK⁻ without `¬ Clash P`, on the equalities x=J{a}, x=J{b} with no edges. The class {x, J{a}, J{b}} contains both constants, so a reaches b; the only thing that lets PathOK⁻ accept is the same-class exclusion. M5's PathOK refuses by Clash, and no term solution exists (v(a)=M, v(b)=N forces x to two values). In PathOK itself the exclusion is redundant, since two distinct same-class constants are a Clash, so no example separates PathOK from PathOK without it. It is kept to transcribe the oracle literally. By hand | medium-large | as M4 |
| M6 | `PathOK P → TermSol P (leastTerms P)`, and least pointwise among solutions | derived | FX008 step 6's close-to-M fails `x ⊑ N`; the least term x=N passes | medium | Keeps test/r0-a2-mb.test.mjs (the M-C differential) |
| M-R2 | N/M-only terms suffice | **refuted** | `J{a} ⊑ x ⊑ J{a}` | — | negation theorem |

P1 and P2 (the package's graph is FX008's) stay unresolved under U6.

### 4.2 V3, V4, Definition 4.2 and E5

Write `a⋆` for `Log(arrow Unit ⟨Fail(var 0)⟩ Unit)`. Its argument's row has a
keyless label (`Fail` with a variable payload: Package.purs:229-231, 243), so
`TyEq` fails on that argument against itself (D3-R). Its own key is `Log`'s.

| Id | Statement | Label | Distinguishing example | Effort | Supersedes / keeps |
|---|---|---|---|---|---|
| R0 | For every symmetric R, Eqv key R is an equivalence. Reflexivity and transitivity are rules; symmetry is by induction (head by R's symmetry; swap's inverse is a swap, since `key b ≠ key a`) | derived. Eqv is adapted from L05 Fig. 1 (`l05.txt:129-161`, D-i); L05 states no symmetry rule | Variant "for every R": with R a b := key a = key b ∧ holds b.mark a.mark, Eqv relates ⟨Log^M⟩ to ⟨Log^N⟩ by head, but not the reverse: every row Eqv-reachable from ⟨Log^N⟩ has an N-marked Log. By hand | small | — |
| R1-per | RowEqual inherits R's laws on the labels it reads. (a) `WellKeyed x ∧ ReflOn R x → RowEqual key R x x`. (b) If R b a whenever R a b with a ∈ x and b ∈ y, then `RowEqual x y → RowEqual y x`. (c) If R a c whenever R a b and R b c with a ∈ x, b ∈ y and c ∈ z, then `RowEqual x y → RowEqual y z → RowEqual x z`. No key hypothesis: grouping pairs only same-key labels | derived | (a) without ReflOn: `RowEqual R_full ⟨a⋆⟩ ⟨a⋆⟩` is false (Handler.purs:104, 123-132). (b) without local symmetry: R a b := holds b.mark a.mark relates ⟨Log^M⟩ to ⟨Log^N⟩ and not back. By hand | small-medium | — |
| R1-conj | `RowEqual key (R ⊓ S) x y ↔ RowEqual key R x y ∧ RowEqual key S x y` | derived | Variant pairing same-key labels by any perfect matching: x=⟨Log(Int)^N, Log(Text)^M⟩, y=⟨Log(Text)^N, Log(Int)^M⟩ pass arguments alone and marks alone under different matchings, but no single matching passes both. Rank pairing fixes one matching, so the conjunction splits. By hand | small | — |
| R1-gen | If `KeyPER key R`, `ReflOn R x` and `ReflOn R y`, then `RowEqual key R x y ↔ WellKeyed x ∧ WellKeyed y ∧ Eqv key R x y` | derived (≡ adapted from L05; labels compared by key as L17 §3; the normal-form characterization is ours) | (1) `⟨Log(Int), Log(Text)⟩` vs its swap: unequal (a multiset variant says equal). (2) `⟨Log, Ask⟩` vs `⟨Ask, Log⟩`: equal (a positional variant refuses). (3) `Fail(Maybe Int)`, `Fail(Maybe Bool)` swapped: unequal under head keying. (4) ReflOn is needed: R1-R | medium | Supersedes "grouped matches eq-swap" as evidence; keeps it |
| R1-R | R1-gen without `ReflOn`, for the argument-reading PER R_full | **refuted** | x=⟨a⋆⟩: `Eqv x x` by refl, but `RowEqual R_full x x` is false. The same holds for R_noMarks. By hand | — | negation theorem |
| K1 | `TyEq p q → typeHead p = typeHead q`. Consequence: `a.ref = b.ref ∧ ArgsEq a b → keyW a = keyW b` (for `Fail`, the payload heads agree; otherwise the key is the ref). ArgsEq **alone** does not give equal keys, so the readings carry the key conjunct (D-j) | derived | `Fail(Maybe Int)` vs `Fail(List Int)`: different heads, never paired. Without the ref conjunct: `Log(Int)` and `Ask(Int)` have equal arguments and different keys. By hand | small | — |
| K2 | For each Equal-side reading, `RowEqual keyW R_rd` equals RowEqual over the code's key-free pair relation (`pairEqual`, Handler.purs:123-132). The same holds for E2Row over Consume's `paired` (Consume.purs:121-134). Grouping and rank pair only labels of one key (Handler.purs:113-121; Consume.purs:124-126) | derived | Inside Eqv the conjunct is not redundant: without it, eq-head relates ⟨Log(Int)⟩ and ⟨Ask(Int)⟩, which RowEqual refuses. By hand | small | — |
| D3 | TyEq is symmetric and transitive on all types, and reflexive on WellKeyedTy | derived. **One nested induction, one agent**: induction on the left type, for all right (and third) types. At every row it uses R1-per and R1-conj, whose hypotheses are local to the labels compared, so the induction hypothesis on the left type's label arguments discharges them. Mixed ownership uses R1-conj with `R_full = R_noMarks ⊓ R_bareEq`. R1-gen is not used inside the induction: its PER hypothesis is global, and D3 supplies it only once complete | D3-R and D3-R2; the mutant "(d) ignores marks on C" breaks transitivity (§4.4) | **large** (nested inductive, no Mathlib) | — |
| D3-R | TyEq is reflexive | **refuted** | `arrow Unit ⟨Fail(var 0)⟩ Unit` is not `samePTy` to itself: the row has a keyless label (Equal.purs:53-57 → Handler.purs:104) | — | negation theorem |
| D3-R2 | TyEq is reflexive exactly on WellKeyedTy | **refuted** | `h = handler e [] N ⟨⟩ (some ⟨a⋆⟩)` is not WellKeyedTy, yet `samePTy h h`. h owns C, so R is compared under marksIgnored (⟨⟩ against ⟨⟩) and C under `bare` (Handler.purs:96-98). `bare` reads no arguments (60-61, 127-129), and `Log`'s key does not read them (Package.purs:229-231). Checked by reading; worked by hand | — | negation theorem |
| R1-W | For rd ∈ {full, noMarks}: if every label of x and y is WellKeyedLab, then `RowEqW rd x y ↔ WellKeyed x ∧ WellKeyed y ∧ Eqv keyW R_rd x y`. For bareEq the same holds for all x, y. This is an instance of R1-gen: KeyPER from D3 and the key conjunct; ReflOn from D3's reflexivity (full, noMarks), or because R_bareEq is reflexive everywhere | derived (from R1-gen and D3) | x=⟨a⋆⟩ fails the hypothesis: Eqv x x holds and `RowEqW full x x` is false, while `RowEqW bareEq x x` is true. By hand | small | — |
| R-dir | Consumption with marks is Eqv-full restricted to matched labels | **refuted** | s=`⟨Log^M⟩` into ρ=`⟨Log^N⟩` is accepted (edge N ⊑ M); the reverse is refused (Consume.purs:132-134, `holds found.mark label.mark`) | — | negation theorem |
| R2 | If `KeyPER key R`, `ReflOn R s`, `ReflOn R ρ`, WellKeyed s and ρ, and s.tail = closed or useTail = false: `E2Row key R Edge useTail s ρ ↔ (∃ ε, Eqv key R ⟨s.labels ++ ε.labels, ε.tail⟩ ρ) ∧ EdgesHold Edge s ρ`. No hypothesis on Edge: both sides read Edge on the same rank pairs, `Edges s ρ` (inferred) | derived. Row part adapted from L17 [OPEN]+[APP]; the edge conjunct is Waxwing's | (i) `⟨Log(Int)⟩` into `⟨Log(Text), Log(Int)⟩` is refused (rank 0 pairs with `Log(Text)`); "any same-key partner" would accept. (ii) Key respect is needed: if R relates Log and Ask, ⟨Log⟩ into ⟨Ask⟩ satisfies the right side (head; Edges empty) while E2Row refuses. (iii) Transitivity is needed: R a b and R b c without R a c make ⟨a⟩ into ⟨c⟩ satisfy the right side through ⟨b⟩, while E2Row refuses. (iv) `ReflOn ρ` is needed for ⇒: with R_noMarks, s=⟨State⟩ and ρ=⟨a⋆, Ask(arrow Unit ⟨Fail(var 0)⟩ Unit), State⟩, E2Row accepts (unmatched arguments are unread). No Eqv derivation brings State to the front: eq-head never applies under a front label that is not R-related to itself, and eq-swap only exchanges the first two labels. By hand | medium | Keeps test/r0-a2-consume.test.mjs ("closed-R inclusion…", "E2 payloads", "closed source F7") |
| R4 (item 5) | If `KeyPER key R`, `ReflOn R s`, `ReflOn R ρ`, WellKeyed s and ρ, and s.tail = rigid ϱ: (a) `E2Row key R Edge true s ρ ↔ Eqv key R s ρ ∧ EdgesHold Edge s ρ`; (b) if moreover `EdgePre Edge`, then `SubB key R Edge s ρ ↔ Eqv key R s ρ ∧ EdgesHold Edge s ρ` | derived. The standard rule: L17 opens closed rows only; BPPS18 relates a row variable only by refl (inversion ours); Koka skolems | p1 (`st`): `⟨ϱ⟩` into `⟨Log │ ϱ⟩` is refused. For (b), Edge reflexivity is needed: with Edge := ⊥, `SubB s s` holds by refl while `EdgesHold s s` fails for s=⟨Log │ ϱ⟩. (a)'s hypotheses as R2 (ii)-(iv). By hand | medium | Keeps "N4 p1 refused" and "a rigid clause row into C reaches Definition 4.2"; research/amin-k1-probes stays as the dynamic evidence (X4) |
| R4-R | Statements 3.4's E2 (ρ ends in ϱ, counts ≥) is equivalent to E2Row | **refuted** | p1 | — | negation theorem |
| R3 | If `KeyPER key R`, `EdgePre Edge`, `ReflOn R s`, `ReflOn R ρ`, and WellKeyed s and ρ (completed rows): `E2Row key R Edge true s ρ ↔ SubB key R Edge s ρ` | derived. SubB is adapted from BPPS18 Fig. 4 (`bpps18.txt:409-422`), with L05's swap condition, R on heads, and the directional Edge (Waxwing's) | as R2 and R4 | medium | as R2 |
| R3-R | R3 with BPPS18's unconditional swap | **refuted** for the readings call and noEdge (R_noMarks) and bareEdge (R_key, edgeW). Argument readings: `⟨Log(Int), Log(Text)⟩ ≤ ⟨Log(Text), Log(Int)⟩` is derivable, but E2Row refuses at the first pair's arguments. bareEdge reads no arguments, so the example needs differing marks: `⟨Log^N, Log^M⟩ ≤ ⟨Log^M, Log^N⟩` is derivable, but E2Row refuses at the first edge (holds M N is false; Consume.purs:132-134). A reading with neither arguments nor marks would not refute it, and no site has one (Record.purs:110-124). By hand | — | negation theorem |
| R5 | If `KeyPER key R`, `EdgeResp R Edge`, `Eqv key R s s′` and `Eqv key R ρ ρ′`, with all four rows WellKeyed and ReflOn R: a bijection between `Edges s ρ` and `Edges s′ ρ′` relates pairs componentwise by R, so `EdgesHold Edge s ρ ↔ EdgesHold Edge s′ ρ′`. Instance: R_full with edgeW (`holds` reads normal forms, `SameTerm` compares them; Term.purs:21-35) | derived (the edges have no published source) | (i) Positional pairing: s=`⟨A,B⟩`, ρ=`⟨B,A⟩`. (ii) EdgeResp is needed: R5-R. By hand | small-medium | — |
| R5-R | R5 without `EdgeResp`, for R_noMarks with edgeW | **refuted** | ⟨Log^N⟩ ≡ ⟨Log^M⟩ under R_noMarks. Into ρ=⟨Log^M⟩ the edge holds for Log^M (holds M M) and fails for Log^N (holds M N). By hand | — | negation theorem |
| R6 | Site instances, as (R, Edge, useTail) per §2. Call sites (AtCall, AtPerform, AtApply, AtPipe, AtStage, AtCallback, AtFail) are R2/R3/R4 at (R_noMarks, edgeW, true). InstallR and ClauseIntoR are R2/R4 at (R_noMarks, ⊤, true). ClauseIntoC is (R_key, edgeW, true), so a rigid c_k is an R4 instance (Consume.purs:80). AtInstalledC is (R_key, edgeW, false): pairing plus edges, no tail, no arguments (R2). AtDefer and AtDeferredRow are R2 at (R_noMarks, edgeW, false). Hypotheses discharged: R_key is an equivalence respecting keys; R_noMarks is KeyPER by D3 and the key conjunct, and ReflOn on WellKeyedLab labels by D3. The argument-reading instances take as a hypothesis that every label of s and ρ is WellKeyedLab: nothing in the model makes it true, and in the code it comes from I3 (j), which refuses a keyless `Fail` at every depth, nested labels included (MalformedTerms.purs:1-13, 89-93; Malformed.purs:84, 168-169), so every label of a package I3 accepts is WellKeyedLab. (revision 5: true of labels in package images only; labels written in the recorded problem are kept keyed by record check 3 and E9; see B1) Without the hypothesis the code accepts consumptions the instance does not cover, e.g. R2 (iv), an unmatched ρ label with a keyless argument (checked, revision 3.1); edgeW (M1 or Term.purs directly) and ⊤ are preorders | derived (instances). The **argument-reading instances depend on D3**; the R_key instances do not | "installed C: pairing and its edge only"; "a rigid clause row into C…" | small | Keeps the same-named tests |
| F1 | `Framed f m C ρ ↔ holds m f ∧ (WellKeyed C ∧ WellKeyed ρ ∧ every C label has its rank partner in ρ) ∧ (∀ (c,p) ∈ Edges C ρ, holds p.mark f) ∧ (C.tail = rigid ϱ → ρ.tail = rigid ϱ ∧ holds M f)` | derived: a direct transcription of Sites.purs:171-199 (`framed`/`outer`), Waxwing's. It is not a consumption instance: its per-label condition compares each partner's mark with the frame mark f | Variant without rank (any same-key partner): C=`⟨Log⟩`, ρ=`⟨Log^M, Log^N⟩`, f=N. Rank 0 gives partner M, and M ⊑ N fails; "some partner" accepts via Log^N | small | Keeps the Install cases in test/r0-a2-validate.test.mjs / cases |

What the edges mean (abort and payload safety) stays **unresolved** (X4).

### 4.3 V1, the empty-row default (U4)

Polarity is defined for each occurrence of a hole h as the **top-level tail** of
a row, in P_cu, so after completion and forcing (Complete.purs; Forced.purs
copies R's tail into an owned ResultC's tail):
- **Source**:
  - a source of `consume` (every reading);
  - `defer`'s d;
  - `entry`'s row;
  - HandlerLit's c_k (the check `¬aborts c_k ∨ holds M m` passes on more rows
    when c_k is smaller and closed: Sites.purs:69, 161-162);
  - Install's C (in `framed`).
- **Target**: `consume`'s ρ; Install's ρ.
- **Equality**:
  - either side of `equal`;
  - any occurrence inside a label argument;
  - an owned C compared by Definition 4.1.

  Holes inside the arguments of C labels compared bare are classed here too,
  although no comparison reads those arguments (Handler.purs:127-129;
  Consume.purs:128-131 with arguments false). This is **conservative**: it can
  only make SourceOnly false more often.
- **Unclassified**: an occurrence inside FailConcrete's t. It counts as not a
  source, so SourceOnly fails for such a hole. This is also **conservative**:
  FailConcrete reads only the payload's head after settling
  (Sites.purs:128-134), and `typeHead` reads no effect row
  (Package.purs:232-245). Counting such a hole as harmless would strengthen H2,
  and that is not stated.
- **Unlisted, conservative** (amended 2026-11-30, fidelity review M3):
  at Install, a handler type's R when it owns a C, and the handler type's
  own arguments. `framed` reads neither (Sites.purs:75-89, 171-199), so
  counting them as sources would be sound for Install; they count as not
  sources, which can only make SourceOnly false more often.

`SourceOnly h os` holds when every occurrence of h is a source occurrence.

(revision 4, 2026-11-30, completed-dossier review) `Pass` judges
obligations E1-E9 only: E1 `equal`, the consumptions, HandlerLit,
Install, Defer, Entry and FailConcrete (Effects/Model/Holes.lean `Obl`).
E12, the mark path criterion, is outside `Pass`, so H2 and H3b say
nothing about whether the ⟨⟩ default keeps the mark graph's acceptance.
(revision 5) B4 settles this for the package's fixed marks: `Pass`
implies E12, and setting any hole to ⟨⟩ only removes mark conditions, so
E12 adds no acceptance condition beyond E1-E9. It does not say the
package still passes at ⟨⟩; that is H2 (sources) and W1 (targets).

| Id | Statement | Label | Distinguishing example | Effort | Supersedes / keeps |
|---|---|---|---|---|---|
| H1 | For labels l, l′ and tail t: (a) `E2Row … ⟨l ++ l′, t⟩ ρ → E2Row … ⟨l, closed⟩ ρ`, with Edges a prefix; (b) `DeferOK ⟨l ++ l′, t⟩ → DeferOK ⟨l, closed⟩`; (c) `EntryOK ⟨l ++ l′, t⟩ → EntryOK ⟨l, closed⟩`; (d) `HandlerLitOK m ⟨l ++ l′, t⟩ → HandlerLitOK m ⟨l, closed⟩`, that is, ¬aborts of the big row implies ¬aborts of the small row; (e) `Framed f m ⟨l ++ l′, t⟩ ρ → Framed f m ⟨l, closed⟩ ρ` | derived; counterpart BPPS18 `⟨⟩ ≤ ε` with head and trans | ⟨Log │ h⟩ into ⟨Log⟩ passes at h=⟨⟩ and fails at h=⟨Ask⟩. For (d), see H1-R. By hand | small | — |
| H1-R | H1 (d) read as `aborts ⟨l ++ l′, t⟩ → aborts ⟨l, closed⟩` | **refuted** | l = [], l′ = [Fail(Int)], t closed: the big row aborts and the small one does not. `aborts` is antitone in acceptance. By hand | — | negation theorem |
| H2 | `SourceOnly h os → Pass os (fill[h ↦ b]) → Pass os (fill[h ↦ ⟨⟩])`, with `Pass` over E1-E9 only; E12 is outside it (revision 4, 2026-11-30, completed-dossier review) | derived | as H1, over a list that includes Install and HandlerLit | medium | — |
| H3 | ⟨⟩ never loses an acceptance, for any hole | **refuted** | target: ⟨Log⟩ into ⟨h⟩; equality: `⟨h⟩ = ⟨Log⟩` | — | negation theorem |
| H3b | For a forcing of completion's shape, `ForcedOK F os`, SourceOnly may be judged on P_in: `ForcedOK F os → SourceOnly h os → Pass (forced os) (fill[h ↦ b]) → Pass (forced os) (fill[h ↦ ⟨⟩])`, with `Pass` over E1-E9 only, as H2 (revision 4, 2026-11-30, completed-dossier review). Its first step, `H3b_sourceOnly`: `ForcedOK F os → SourceOnly h os → SourceOnly h (forced os)`. ForcedOK: forced holes distinct, none its own source (Forced.purs:29-36), and each occurrence of a forced hole in P_in placed as record check 2 allows (Record.purs:17-20; RecordRefs.purs:5-8, 121-125): the C tail of a handler type whose R tail is its source, or the tail of an `AtInstalledC` source, the companion every Install emits (RecordCompanions.purs:150-154). The model checks tails, not that the copies are exact (amended 2026-11-30, owner ruling; placement widened 2026-11-30, recheck). (revision 5) The labels differ too: the code copies the source's whole image; H3b is exact only for a bare-hole image (B2-R; the general case is H3b′) | derived (from H2 and `H3b_sourceOnly`) | Revisions 3.1-3.2 claimed a refutation by C1/C14's shape. That witness fails SourceOnly on P_in, because h is also the forced handler type's R tail, which §4.3 never counts as a source. The restriction matters: under an arbitrary renaming, `consume ⟨Log⟩ ⟨f⟩` with F = [(f, h)] satisfies SourceOnly h on P_in, yet forcing makes h a target and ⟨⟩ loses the acceptance. The real installed shape (Install with its InstallR and AtInstalledC companions) is ForcedOK. Checked by `decide` (Effects/Examples/Forcing.lean) | medium | — |
| H4 | The honest read-back leaves effect holes only in source positions | **withdrawn** (revision 5): observed false on the corpus (2026-12-11 step 0A); replaced by W1 and W3 | — | — | — |
| H5 | Judging at defaults judges what is built (effect rows erased before Go; extends certify-argument C1-C2) | **split** (revision 5): H5a-H5d, H5c-rec, H5-types (derived, scheduled first); H5e, H5f (differentials); J2 and J-sound open | Log(h₁) vs Log(h₂) both settle to Int | — | — |
| W1-W3 | (revision 5) The target-position default: W1, W1-nec, W-ign, W-sep, W1-R, W1-src, W2 (derived); W3 (corpus gate, awaiting proof) | see docs/plans/2026-12-11-effects-statements-round2.md | `consume call ⟨Console⟩ ⟨│0⟩` with `entry ⟨│0⟩`: passes at 0 ↦ ⟨Console⟩, fails at ⟨⟩ | — | — |

### 4.4 V5, Definition 4.1 with rule J

Today's rule is `Unify.purs:156-162` with `UnifyParts.purs`, in this order:
1. head and argument count, then the arguments;
2. `handledMarks`;
3. `unifyInference`: with marks if neither side owns a C, else ignoring marks;
4. `unifyClauses`: `ignoringArguments` on `clauseRow`, rule J
   (`Domain/Row.purs:125-126`).

The validator's `handlerEqual` (Handler.purs:73-100) checks the same conjuncts
in another order.

| Id | Statement | Label | Distinguishing example | Effort | Supersedes / keeps |
|---|---|---|---|---|---|
| D1 | `RowEqW full ↔ RowEqW noMarks ∧ RowEqW bareEq`. An instance of R1-conj, since `R_full = R_noMarks ⊓ R_bareEq` extensionally (§2; the key conjunct appears on both sides, so not definitionally); also used inside D3 | derived | `Fail`: noMarks compares the payload, bareEq only the head | small (from R1-conj) | — |
| D2 | `Def41 h h' ↔ head ∧ SameTerm m m' ∧ args ∧ RowEqW noMarks R R' ∧ RowEqW bareEq (clauseRow h) (clauseRow h')` | derived | H1 owns C=`⟨Log^M⟩` with R=`⟨Log^N⟩`; H2 is unowned with R=`⟨Log^N⟩`. Rule J compares C with H2's R and refuses (M vs N); the variant "compare C only when both sides own one" accepts | small | — |
| D3 | see §4.2 (PER; reflexive on WellKeyedTy) | derived | Mutant "(d) ignores marks on C": H1=`Log^N` unowned, H2 owned, H3=`Log^M` unowned gives H1≡H2≡H3 but H1≢H3 | (large) | — |
| D4 (U7) | `Def41 ↔ DesignEq`, where DesignEq gives a written handler type its own C as FX008 §3.4's "structural copy of R with the same written marks and the same closed or rigid tail" (quoted at u7.mjs:4-6), keeping R's labels whole, type arguments included, then (d) alone (amended 2026-11-30, owner ruling). Under u7.mjs's literal `bare` copy (u7.mjs:74, arguments dropped) D4 is false: h = `handler Log [] N ⟨Fail(Int)⟩ none` satisfies Def41 h h, but the copied `Fail` has no payload and is keyless, so the copy refuses h against itself (checked by `decide`, Effects/Examples.lean) | derived (from D2) | u7.mjs's two mutants (alias ignoring marks; alias dropping R's tail) each differ on a concrete pair | small | **Supersedes** research/amin-mark-oracle/u7.mjs as evidence; its mutants become Lean negative controls. u7's grammar has no `Fail` label, so it cannot see the difference between the two copies (amended 2026-11-30, owner ruling) |
| K3 | (a) `rowEqB rd x y = true ↔ RowEqual keyW (pairEqual rd) x y`: the code's row check (Handler.purs `rowEqual`, with the interface's comparison closures) is RowEqual over the code's key-free `pairEqual`; (b) on handler types, `TyEq h h' ↔ Def41 h h'`: E1 (Equal.purs `samePTy`, Handler.purs `handlerEqual`) is Definition 4.1 (added 2026-11-30, fidelity review I2) | derived. Needs small list inductions (`labsC`'s first projections, `group` commuting with `map`, `tysEqB ↔ Pairwise2 TyEq` at equal lengths), not only unfolding | Checked by the reviewer by `decide`/`#eval`: 9×9 rows under three readings, 90×90 handler pairs | small | The proved half of §8's link for E1 |
| D5 | On ground handler types, today's THandler case of `unifyHeads` succeeds iff Def41 holds | unresolved; proposed differential on compiled `Unify` vs `Effects.Handler`, grammar fixed first | `⟨Log(Int), Log(Text)⟩` vs its swap | large if proved | Keeps test/r0-a2-equal.test.mjs (attempts A and B, C13) |
| D6 | FX008 §5: m and C are honest at every installation | unresolved (X4) | — | — | — |

### 4.5 The joint argument (§18.192's P-G0)

Let `Today d` mean today's whole checker accepts declaration d. `Cert d P`
means:
- record validation passes, nothing is `Unsupported`, and I3 accepts P_in;
- G0 accepts `erase (settle P_in)`;
- E1-E12 hold on P_c.

| Id | Statement | Label | Notes |
|---|---|---|---|
| J0 | `Cert d P → Today d` | **refuted** (observed on a fixture) | C6 (spec §12): `k`'s field bound to a hole settles to Int; the validator accepts and today refuses with FailNeedsConcrete (§18.143) |
| J0′ | J0 without hole-bound `Fail` payloads | unresolved | Candidate counterexamples O5/O7. Evidence: test/r0-t2-compat.serial.test.mjs, the M-C differential, comparisons 11-14 |
| J1 | `erase (settle (complete P))` extends `erase (settle P)`, both halves of `erase` (types, and record rows of the package's rows map; records nested inside types are omitted, X6), given I3's separation of sorts, check (b) `wrongSort` (Malformed.purs:97-108): a flexible type variable has no record-row binding and vice versa. Without it, completion could give a record-row variable a type binding that `Map.union` (Package.purs:59-63) reads first; J1 needs only that half (amended 2026-11-30, owner ruling; citation 2026-11-30, recheck) | derived, small | Currently fixture-level and corpus-observed ("G0 monotonicity") |
| J2 | G0's acceptance is stable under default-binding of absent variables | unresolved; to be stated relative to a `PG0Clauses`-style hypothesis, as Scope A's S5′ was | — |
| J3 | E1/E2 on P_c imply that today's ground row unification succeeds | unresolved; rests on D5 | — |
| J4 | E12 holds ⇒ FX008's path criterion accepts today's graph | reduces to M5 plus P1 (unresolved; inexact at O5/O7) | — |
| J5 | If no hole number of P_in is both a type hole and a record-row hole (I3 (h), MalformedTerms.purs `twoSortHoles`, lines 95-113, which runs before completion), then none of P_cu = complete P_in is either. The sorts meet in the witness, not in G0's substitution: G0 (`checkSubstitution`) judges `erase (settle P_in)` (Substitution.purs:129), and a settled package holds no holes. `witnessOf` erases the unsettled P_cu (Complete.purs:57-61), and Witness.purs `solvedForm` checks `twoSorts` (line 104), reached through `compiledFrom` (Substitution.purs:143-149). Completion numbers fresh holes past every hole (Complete.purs `nextHole`) and copies effect images whole (amended 2026-11-30, owner ruling; the earlier citation, N10, is about exact domains, r0-amin-statements.md:418, 2322, not sorts; rationale corrected 2026-11-30, recheck) | derived, small | Record-row holes are modelled for the package's rows map only (X6) |
| J-sound | `Cert` implies declarative well-typing under a stated semantics | unresolved; no model exists | the charter's (C8) open effect-soundness claim |

My recommendation is to prove J1 and J5 and to keep J0′ tested. P-G0 stays
`Pending` and is a hypothesis wherever needed.

### 4.6 Refutations (complete list)

Each is to be mechanized as a negation theorem:
- M1-R
- M-R2
- R1-R (new)
- D3-R
- D3-R2 (new)
- R-dir
- R4-R
- R3-R (now per reading; split 2026-11-30, fidelity review I3: R_key/edgeW
  part to agent B with no D3, R_noMarks parts to agent C after D3)
- R5-R (new)
- H1-R (new)
- H3
- J0 (observed on a fixture; stated, not mechanized: it concerns today's whole
  checker)

H3b left this list on 2026-11-30 (owner ruling): it is a derived statement
(§4.3).

## 5. Non-vacuity plans

- **M1-M3**: all 36 pairs by kernel `decide`. Negative controls: M1-R and the
  one-ground-valuation mutant (mutants.mjs).
- **M4-M6**: the §12.1 graphs (cases.mjs; O1 and O2 in equations.mjs) with
  satisfiable and unsatisfiable controls; M-R2; M5's clash graph, checked
  against PathOK⁻ as well. The "least terms per position" mutant must break M6.
- **R0-R6, F1**:
  - witnesses: c1/c2, the closed-R inclusion, and s=`⟨Log^M⟩` into ρ=`⟨Log^N⟩`
    (accepted);
  - negative controls: p1, `Log(Int)` into `Log(Text), Log(Int)`, the
    reverse-mark consumption, R3-R's two derivations, R1-R, R5-R, R2's examples
    (ii)-(iv), and F1's rank example;
  - mutants that must break their theorems: multiset pairing, unconditional
    swap, a symmetric edge, matching-based pairing (R1-conj).
- **K1, K2, D1-D4**: attempts A and B and C13 as instances; D2's example; the u7
  mutants; the D3 mutant; D3-R's keyless arrow; D3-R2's owned-C handler; K2's
  `Log(Int)`/`Ask(Int)` pair.
- **H1-H3b**: a hole-in-source instance with b ≠ ⟨⟩ that passes; H1-R's, H3's
  and H3b's counterexamples.
- **Hypotheses**: each hypothesis set gets a constructed inhabitant, with a
  non-trivial carrier:
  - a PER for each reading: R_full and R_noMarks, KeyPER by D3, inhabited with a
    reflexive label (`Log(Int)`) and the non-reflexive label a⋆, so that ReflOn
    is not vacuously true or false;
  - R_bareEq and R_key, equivalences;
  - edgeW and ⊤, preorders (edgeW via M1);
  - `EdgeResp R_full edgeW`.

Status (revision 4, 2026-11-30, completed-dossier review):
- The 36-pair `decide` for M1-M3 cannot run: `ValidBool` and `ValidAll`
  quantify over functions. Concrete pairs that separate each statement
  from its nearest variant replace it (`m1_ctrl`-`m3_ctrl` in
  Effects/Proofs/Defaults/MarkControls.lean), beside M1-R and the
  one-ground-valuation mutant.
- Mechanized by the proof agents: the M4-M6 controls (satisfiable,
  unsatisfiable, clash graph, PathOK⁻, the least-per-position mutant,
  M6's least-term example), the refutations, and H2's and H3's controls
  at consume, HandlerLit and Defer.
- Mechanized in Effects/Proofs/Controls (namespace `Effects.Controls`):
  R2 (ii) and (iii), R4 (b)'s Edge reflexivity, R1-per (a) and (b), the
  matching-based, multiset-pairing and symmetric-edge mutants, R5's
  positional pairing, the closed-R inclusion, the D3 mutant, attempts A
  and B, C13, H2 at Install (unowned and owned C) and at Entry, and
  inhabitants for D3, R1-gen, R1-W, R6's argument-reading part, R5, H3b,
  J1 and J5, with cases showing that J1's and J5's hypotheses can fail.
  Each inhabitant applies the proved `_holds` theorem.
- The remaining items are already in Effects/Examples.lean and
  Effects/Examples/Forcing.lean (p1, rank pairing, the reverse mark,
  R2 (iv), F1's rank example, D2, the u7 mutants, D3-R, D3-R2, K2's pair,
  H1-R, H3, H3b's forcing cases).
- Not mechanized: c1/c2, which are whole-program cases whose verdicts
  are failure kinds reached through generation, prerequisites and I3,
  none of them modeled (X5, U6); and the §12.1 graphs and O1/O2, whose
  graphs come from the oracle's hand translation of programs (U6), so a
  Lean copy would be one more hand translation tied to nothing. The
  generic mark controls cover their cases.

## 6. Axioms report

`#print axioms` for every theorem, committed as `effects-axioms.out`, with the
theorem list read back by check-axioms.sh. No `sorry`, `admit`, `native_decide`
or declared axiom. `#guard` examples are labeled as resting on the evaluator,
and kernel `decide` is preferred. `Classical.choice` is expected only in M4-M6
and in the lemmas and controls built on them. M4 and M5 use it too, because
their right-to-left directions build the witness from the classical
`leastTerms`; a classical witness does not weaken an existence or
equivalence statement (amended 2026-11-30, owner ruling; revision 3.3 said M6
only). (revision 4, 2026-11-30, completed-dossier review) The report
confirms it: besides M4-M6, `Classical.choice` appears only in the lemmas
`class_value`, `least_value`, `least_sol`, `least_le` and `node_value`, and
in the controls `sandwich_pathOK`, `mBelowN_unsat`, `clashGraph_unsat`,
`belowN_least`, `clash_minus`, `perPos_breaks_M6` and
`M6_reach_inhabited`. The earlier clause about Composition's classical
`compose` (J2) is moot: J2 is not scheduled, and nothing proved imports it.

Gate (from research/composition-proofs):
`bash ~/.claude/skills/proof-dossier/check-axioms.sh Effects/Proofs
Effects/Proofs/Axioms.lean effects-axioms.out effects-theorems.txt`. The
interface itself holds no theorems.

## 7. Oracles

- M1-M6 and D4 are proved, so research/amin-mark-oracle (run.mjs for
  M1-M6, u7.mjs for D4) and the semantic side of
  test/r0-a2-terms.test.mjs are retired as *evidence* for them (revision 4,
  2026-11-30, completed-dossier review). They stay as history and as
  sources of mutants. What remains of the oracle as evidence: its
  translation of programs into graphs (cases.mjs, equations.mjs), which
  bears on P1 (U6) and is not proved; and oracle.mjs as the source that
  `PathOK` and `leastTerms` transcribe (§8).
- The tests that run PureScript (terms, consume, equal, validate, mb) stay as
  the code link.
- The D5 differential's grammar, fixed before it runs: ground handler types with
  ≤2 arguments; rows of ≤3 labels over two effects and a `Fail` with two heads;
  marks N, M or `J{a}`; tails closed or one rigid; owned or unowned C.

## 8. Model-to-implementation gap

The link is differential.
1. Export the PureScript verdicts of `holds`, `sameTerm`, `grouped`, `rowEqual`,
   `consumed` (for every reading), `framed` and the Sites checks behind
   `HandlerLitOK`, `DeferOK` and `EntryOK` on the existing bounded grammars into
   a generated Lean data file. Check them there against the Lean transcriptions
   by kernel `decide`, as the existing generated CheckData.lean is checked.
2. The existing tests stay.

A mismatch means either the transcription or the code is wrong; neither side is
presumed correct. K2 is the proved half of the link for the key conjunct.
(revision 4, 2026-11-30, completed-dossier review) K3 is the proved half
of the link for E1: the Lean transcriptions of the code's row check
(`rowEqB`) and of `samePTy` equal RowEqual over `pairEqual` and
Definition 4.1. The differential still has to tie those transcriptions to
the PureScript. It does not yet export `PathOK` and `leastTerms` against
oracle.mjs (M5, M6), `DesignEq` against FX008 §3.4 (D4), or the package
functions below.

(2026-12-11, stage 1 done) Item 1 is built: research/effects-differential
and Effects/Proofs/Differential, 256,116 cases, no mismatch, with
`samePTy` added and `grouped` compared with its keys. `rowEqual` is
reached through `samePTy` wrappers proved equal to `rowEqB` per reading,
`consumed` through `consumeCheck`, and `framed` through `installCheck`.
The grammar is D5 with extensions K and D and narrowings N1-N7, listed
in research/effects-differential/units.mjs. This ties the K3
transcriptions to the PureScript on that grammar; it is a bounded
check, not a proof about the code. Record: docs/progress.md, "Effects
differential".

(2026-12-11) The 256,116 cases are not a coverage measure: most refuse,
some units are constant, and a refusal for the wrong reason is not
compared (the Lean model has no refusal index). See finding F1 in
docs/plans/2026-12-11-open-audit.md and the case-selection design. Stage
4's statements are drafted, not approved, in
docs/plans/2026-12-11-effects-statements-round2.md; the draft withdraws
H4 and splits H5.

What stays unproved:
- I3, record validation, forcing and the failure order, including the bridge "I3
  (j) ⇒ every label is WellKeyedLab" that R6's argument-reading instances take
  as a hypothesis;
- generation's recording (U6/P1);
- today's checker (D5, J0′);
- all dynamic properties (X4);
- (revision 4, 2026-11-30, completed-dossier review) the package model
  that J1 and J5 rest on: `settlePkg`, `eraseSub`, `complete`, `nextHole`
  and `forceAll` as transcriptions of Package.purs and Complete.purs;
- that real forcing produces `ForcedOK` (record check 2 and the companion
  every Install emits), which H3b takes as a hypothesis;
- which obligations a package produces, and the §4.3 polarity
  classification (`srcObl`) of their positions, which H2 and H3b read
  through `Pass` and `SourceOnly`;
- E12 under the ⟨⟩ default: `Pass` judges E1-E9 only (§4.3).

(revision 5, 2026-12-11) Statements for the last four items, approved
and not yet proved: B1 (the WellKeyedLab bridge), B2 (real forcing),
B3 (which obligations are judged; the record produces them and the
package only reads them) and B4 (E12), in
docs/plans/2026-12-11-effects-statements-round2.md.

## 9. Corrections to existing repo text

1. Statements §13b: `inject` is in L14 §2.4.1, pp.104-105, not in L17.
2. Statements §11, "consumption-based inclusion has no published source": the
   row part is adapted from BPPS18 Fig. 4 and L17 [OPEN]/[APP]. BPPS18's swap
   must gain L05's key condition once labels carry arguments or marks (R3-R).
   **The directional mark edges, and C compared bare, are Waxwing's, with no
   published source**, and stay so after R3.
3. Options note, V4 row: the same relabeling as correction 2; only the edges and
   bare C stay Waxwing-specific.
4. Statements §4: Definition 4.2 is the standard rule, not a "conservative
   restriction". That a refusal means "cannot certify" remains true.
5. Options note, V6: [RM99] is "not accessible". M1/M2 need no lattice citation.
6. L17 page citations: give the PDF page and the proceedings range with its
   unchecked offset.
7. MMNS11: journal pages unchecked.
8. Statements §5: the 36-pair check now lives in test/r0-a2-terms.test.mjs. This
   one I found by reading the repo; it is not from the prior-art notes.

## 10. Proof order and parallel ownership

The owner writes `Effects/Statements.lean` (every `def … : Prop` above, no
proofs). Agents work in separate worktrees, never edit the interface, report
false statements with counterexamples, and take dependencies as hypotheses.

Order:
1. M1, M3, M2 (small).
2. R0, R1-per, R1-conj (small to small-medium) and R1-gen (medium).
3. K1, K2 (small); K3 (small-medium, list inductions; amended 2026-11-30,
   fidelity review I2), before or with D3.
4. R2, R4, R3, R5 (generic, medium); R6's R_key instances (ClauseIntoC,
   AtInstalledC); F1.
5. H1 (small).
6. D3 (large), from R1-per and R1-conj.
7. R1-W, D1, D2, D4 (small, from R1-gen, R1-conj and D3); R1-R, R5-R and
   R3-R's R_noMarks parts, which instantiate R with R_full or R_noMarks and so
   need D3 for KeyPER; R6's argument-reading part (call sites, InstallR,
   ClauseIntoR, AtDefer, AtDeferredRow), which needs D3 for KeyPER and ReflOn
   of R_noMarks (amended 2026-11-30, fidelity review I3). R2's example (iv)
   as stated needs no D3: it needs only that no label is R_noMarks-related to
   a⋆ or Ask(arrow Unit ⟨Fail(var 0)⟩ Unit) on either side, which holds
   because TyEq fails whenever either side's row has a keyless label; it
   moves to step 4 (amended 2026-11-30, fidelity review M1).
8. M4-M6 (medium-large).
9. H2, then `H3b_sourceOnly` and H3b, which follows from H2 and it (medium;
   amended 2026-11-30, owner ruling).
10. J1 and J5 (small).

D5, D6, J0′, J2, J3, J4, J-sound, H4 and H5 are not scheduled for proof
(D6 and J4 added: revision 4, 2026-11-30, completed-dossier review).
(revision 5) H4 is withdrawn. H5's parts are scheduled, first; the order
for the round-2 statements is in
docs/plans/2026-12-11-effects-statements-round2.md, §4.3.

Agents:
- **A, marks**: M1-M6, M1-R, M-R2.
- **B, generic rows**: R0, R1-per, R1-conj, R1-gen, R2-R5, R3-R's R_key part,
  R4-R, R-dir, R6's R_key part (with the site table), F1, H1, H1-R.
- **C, Waxwing types**: K1, K2, K3, D3, D3-R, D3-R2, R1-W, D1, D2, D4, R1-R,
  R5-R, R3-R's R_noMarks parts, R2's example (iv) (at step 4, no D3), and R6's
  argument-reading part (amended 2026-11-30, fidelity review I3). It takes
  R1-per, R1-conj, R1-gen, R2, R3, R4 and `EdgePre edgeW` as hypotheses
  until B lands them; R6's argument-reading part uses R3 at the call sites
  (amended 2026-11-30, recheck).
- **D, defaults and packages**: H2, H3, `H3b_sourceOnly` and H3b (derived,
  amended 2026-11-30, owner ruling), J1, J5, starting once B's
  statements are fixed.

The owner integrates, regenerates the axioms report, runs the gate, and
commissions an adversarial review of the combined statements.

**Effort.** Scope A's bounded proof work cost about 0.9M tokens (§18.193), but
it reused an existing model and had no nested inductives. That makes it a weak
analogy here, so I give no token figure. The costly parts are:
- D3 (large: a nested inductive, no Mathlib). R1-W is now a small instance after
  it.
- M4-M6 (medium-large: decidable reachability and closure over finite graphs,
  plus the valuation construction, without Mathlib).

## 11. Open items

- Unresolved: P1/P2 (U6), D5, D6, J0′, J2, J3, J4, J-sound.
  (revision 5) H4 withdrawn; H5 split. Owed: W3's gate (awaiting
  proof), H5e, H5f and the records differential, and the proofs of the
  round-2 statements.
- (revision 4, 2026-11-30, completed-dossier review) Proved: every
  scheduled statement (§4). Owed outside the proofs: the §8 differential,
  extended to the package functions, `PathOK`/`leastTerms` and
  `DesignEq`; the bridges §8 lists as unproved (I3 (j) ⇒ WellKeyedLab,
  forcing ⇒ `ForcedOK`, obligation extraction and polarity); E12 under
  the ⟨⟩ default; the §5 items left unmechanized (c1/c2, the §12.1
  graphs, O1/O2).
- Approved: the owner's second approval of this completed dossier,
  2026-11-30.
- Ruled 2026-11-30, recorded here and not open:
  - X3 (one rigid mark per `nofail`; several is a backlog candidate beside
    FX014);
  - no Mathlib;
  - `Effects` as a second library in research/composition-proofs, which changes
    `lakefile.toml` (the library and its default target) and the README's gate
    section;
  - two approvals.
- Paper citations: L05 and BPPS18 were re-checked against `waxwing-papers/`.
  L17, L14, Koka, Ahman-Bauer and MMNS11 come from the prior-art notes and have
  no local text.

