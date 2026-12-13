/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 3.3,
statements approved by the owner 2026-11-30). Statements only, as
`def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

§4.5, the joint argument (§18.192's P-G0). J1 and J5 are scheduled
(agent D) and stated over Effects.Model.Packages. Today's checker, G0,
`Cert` and a declarative semantics have no model, so J0, J0′, J2, J3,
J4 and J-sound are stated over parameters standing for them; none of
these is scheduled for proof, and J0's refutation is stated, not to be
mechanized (it concerns today's whole checker).
-/
import Effects.Model.Completion
import Effects.Model.MarkProblems

namespace Effects

/-- J0: a certified declaration is accepted by today's checker.
`Today d`: today's whole checker accepts d. `Cert d P`: record
validation passes, nothing is `Unsupported`, I3 accepts P_in, G0
accepts `erase (settle P_in)`, and E1-E12 hold on P_c. -/
def J0 (Decl Pk : Type) (Today : Decl → Prop) (Cert : Decl → Pk → Prop) :
    Prop :=
  ∀ d P, Cert d P → Today d

/-- J0, refuted on a fixture (C6: a hole-bound `Fail` payload settles to
Int; the validator accepts, today refuses with FailNeedsConcrete).
Stated, **not to be mechanized**. -/
def J0_refuted (Decl Pk : Type) (Today : Decl → Prop)
    (Cert : Decl → Pk → Prop) : Prop :=
  ¬ J0 Decl Pk Today Cert

/-- J0′, **unresolved, not scheduled**: J0 without hole-bound `Fail`
payloads (`HoleBoundFail` the parameter for that condition). -/
def J0' (Decl Pk : Type) (Today : Decl → Prop) (Cert : Decl → Pk → Prop)
    (HoleBoundFail : Decl → Pk → Prop) : Prop :=
  ∀ d P, Cert d P → ¬ HoleBoundFail d P → Today d

/-- J1: `erase (settle (complete P))` extends `erase (settle P)`, both
halves of `erase` (type and record-row bindings; amended 2026-11-30).
`FlexSortsApart` is I3's separation of sorts (check (b) `wrongSort`),
without which completion could give a record-row variable a type
binding that `Map.union` reads first. -/
def J1 : Prop :=
  ∀ (pr : Problem) (P : Pkg) (v : Nat) (t : RT),
    FlexSortsApart pr P →
    eraseSub (settlePkg P) v = some t →
    eraseSub (settlePkg (complete pr P)) v = some t

/-- J2, **unresolved, not scheduled**: G0's acceptance is stable under
default-binding of absent variables, relative to a `PG0Clauses`-style
hypothesis (as Scope A's S5′). `G0` and `PG0Clauses` are parameters. -/
def J2 (G0 : (Nat → Option RT) → Prop) (PG0Clauses : Prop) : Prop :=
  PG0Clauses → ∀ (pr : Problem) (P : Pkg),
    G0 (eraseSub (settlePkg P)) → G0 (eraseSub (settlePkg (complete pr P)))

/-- J3, **unresolved, not scheduled** (rests on D5): E1/E2 on P_c imply
today's ground row unification succeeds. Both are parameters. -/
def J3 (E1E2 TodayRowsUnify : Pkg → Prop) : Prop :=
  ∀ P, E1E2 P → TodayRowsUnify P

/-- J4, **not scheduled** (reduces to M5 plus P1, unresolved): E12
holding implies FX008's path criterion accepts today's graph. E12 and
today's graph are parameters. -/
def J4 (Decl : Type) (E12 : Decl → Prop) (todayGraph : Decl → MarkProblem) :
    Prop :=
  ∀ d, E12 d → PathOK (todayGraph d)

/-- J5 (amended 2026-11-30, owner ruling): after completion no hole
number is both a type hole and a record-row hole, given I3's two-sort
check (h) on the input (MalformedTerms.purs `twoSortHoles`, lines
95-113; I3 runs before completion). The sorts meet in the witness, not
in G0's substitution: G0 (`checkSubstitution`) judges `erase (settle
P_in)` (Substitution.purs:129), and a settled package holds no holes,
while `witnessOf` erases the unsettled P_cu (Complete.purs:57-61) and
Witness.purs `solvedForm` checks `twoSorts` (line 104), reached through
`compiledFrom` (Substitution.purs:143-149). Completion numbers fresh
holes past every hole and copies effect images whole. Records nested
inside types are modeled since statements round 3 (records §1.2; X6
lifted), and `NoTypeRowHoles` counts their tails at every depth. -/
def J5 : Prop :=
  ∀ (pr : Problem) (P : Pkg), NoTypeRowHoles P → NoTypeRowHoles (complete pr P)

/-- J-sound, **unresolved, not scheduled** (no model exists; charter
C8): `Cert` implies declarative well-typing under a stated semantics. -/
def J_sound (Decl : Type) (Cert WellTyped : Decl → Prop) : Prop :=
  ∀ d, Cert d → WellTyped d

end Effects
