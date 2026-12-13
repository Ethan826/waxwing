/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2 approved by the owner 2026-12-11,
docs/plans/2026-12-11-effects-statements-round2.md). Statements only,
as `def … : Prop`; proofs live elsewhere and are written against these
names. Nothing here may be edited by a proof agent.

Round 2 Part 1, the bridges B1-B4 between the recorded problem and the
model's obligations: every label read is keyed (B1, §1.1); real forcing
has completion's shape (B2, §1.2, with the carry-forward lemma
H3b′_sourceOnly, H3b′ and the refutation B2-R); which obligations are
judged, and their positions (B3, §1.3); E12 under the ⟨⟩ default (B4,
§1.4). ∅ is the filling `fun _ => emptyRow`.
-/
import Effects.Model.Keyed
import Effects.Model.Placed
import Effects.Model.Judge
import Effects.Statements.Consume

namespace Effects

/-- B1a (derived; round 2 §1.1; extended by statements round 3,
records §1.3, revised (review 3)). Once I3 (j) passes on P_in, every
image of P_c is keyed at every depth read at ∅: the types, the effect
rows and, since `i3j` now scans the rows map, the record-row images
read as record types (B1b's proof needs the third). -/
def B1a : Prop :=
  ∀ (pr : Problem) (P : Pkg), i3j P = true →
    (∀ x ∈ imagesTy (settlePkg (complete pr P)),
      wkTy (fillTy (fun _ => emptyRow) x) = true) ∧
    (∀ x ∈ imagesRow (settlePkg (complete pr P)),
      wkRow (fillRow (fun _ => emptyRow) x) = true) ∧
    (∀ r ∈ imagesRec (settlePkg (complete pr P)),
      wkTy (fillTy (fun _ => emptyRow) r.ty) = true)

/-- B1b (derived; §1.1). Once I3 (j), record check 3 and every E9 pass,
every type and row an obligation of P_cu carries is keyed at every
depth at ∅. Text unchanged by statements round 3; its meaning changes
through `i3j`, which now scans the rows map (records N4; X14 lifted). -/
def B1b : Prop :=
  ∀ (pr : Problem) (P : Pkg) (ms : List MObl) (os : List Obl),
    i3j P = true → rec3 ms = true → oblsOf (complete pr P) ms = some os →
    (∀ t, Obl.failConcrete t ∈ os →
      OblOK (fun _ => emptyRow) (.failConcrete t)) →
    ∀ o ∈ os, wkObl (fun _ => emptyRow) o = true

/-- B1 (derived; §1.1). Plain words: once I3 (j), record check 3 and
every E9 pass, no row an obligation reads holds a keyless label at any
depth; so every consumption meets R6's hypothesis `R6Hyp`. -/
def B1 : Prop :=
  ∀ (pr : Problem) (P : Pkg) (ms : List MObl) (os : List Obl),
    i3j P = true → rec3 ms = true → oblsOf (complete pr P) ms = some os →
    (∀ t, Obl.failConcrete t ∈ os →
      OblOK (fun _ => emptyRow) (.failConcrete t)) →
    ∀ rd s ρ, Obl.consume rd s ρ ∈ os →
      R6Hyp rd.arguments (fillRow (fun _ => emptyRow) s)
        (fillRow (fun _ => emptyRow) ρ)

/-- B2a (derived; §1.2). P_cu's obligations are the pseudo package's
with `sigma` applied: completion is the pseudo package followed by the
substitution of the sources' images. -/
def B2a : Prop :=
  ∀ (pr : Problem) (P : Pkg) (ms : List MObl) (os : List Obl),
    WellForced pr P → oblsOf (pseudo pr P) ms = some os →
    oblsOf (complete pr P) ms = some (os.map (substObl (sigma pr P)))

/-- B2b (derived; §1.2). Record check 2 (`placed`) and check 4's
Install row give the forcing `ForcedOK′` its shape. Amended
2026-12-11/12, owner approval after the faithfulness review: the
hypothesis `ResultsForced pr` ties the copies check 2 reads to
`pr.forced`; it closes the counterexample of a result whose R tail is
not its forced C tail's source (`hT` in fidelity2-Cx.lean, R tail
`fresh 2` against the forcing `(5, fresh 1)`). -/
def B2b : Prop :=
  ∀ (pr : ProblemR) (P : Pkg) (ms : List MObl) (os : List Obl),
    ResultsForced pr →
    WellForced pr.toProblem P → placed pr ms = true → InstallOwned ms →
    oblsOf (pseudo pr.toProblem P) ms = some os →
    ForcedOK' (sigma pr.toProblem P) os

/-- B2c (derived; §1.2). For bare-hole images, substitution is the
renaming built from it, and `ForcedOK′` gives `ForcedOK`: the proved H3b
is H3b′'s bare-hole case. -/
def B2c : Prop :=
  ∀ (Sg : List (Nat × HRow)) (os : List Obl), (Sg.map (·.1)).Nodup →
    Bare Sg →
    os.map (substObl Sg) = os.map (forceObl (renOf Sg)) ∧
    (ForcedOK' Sg os → ForcedOK (renOf Sg) os)

/-- H3b′_sourceOnly (derived; the carry-forward lemma, owner ruling 2;
§1.2). Under `ForcedOK′`, SourceOnly survives substituting the images. -/
def H3b'_sourceOnly : Prop :=
  ∀ (Sg : List (Nat × HRow)) (h : Nat) (os : List Obl),
    ForcedOK' Sg os → SourceOnly h os → SourceOnly h (os.map (substObl Sg))

/-- H3b′ (derived, from H2 and H3b′_sourceOnly; §1.2). SourceOnly may be
judged on P_in when the forcing has completion's image-level shape. -/
def H3b' : Prop :=
  ∀ (Sg : List (Nat × HRow)) (h : Nat) (os : List Obl) (fill : Nat → ERow)
    (b : ERow),
    ForcedOK' Sg os → SourceOnly h os →
    Pass (os.map (substObl Sg)) (upd fill h b) →
    Pass (os.map (substObl Sg)) (upd fill h emptyRow)

/-- B2-R (refutation, by `decide`; §1.2). Renaming is not the code's
forcing in general: a labeled image is no renaming. -/
def B2_R : Prop :=
  ¬ ∀ (Sg : List (Nat × HRow)) (os : List Obl), (Sg.map (·.1)).Nodup →
    ∃ F, os.map (substObl Sg) = os.map (forceObl F)

/-- B3a (derived; §1.3). Reading through the settled package is reading
and then settling, for types and rows. -/
def B3a : Prop :=
  (∀ (P : Pkg) (m : MTy),
    underTy (settlePkg P) m = (underTy P m).map settleTy) ∧
  (∀ (P : Pkg) (r : MRow),
    underRow (settlePkg P) r =
      (underRow P r).map (mapRow settleHVar settleRowTail (·.filter notHole)))

/-- B3b (derived; §1.3). A settled type or row reads the same under any
filling, and as at ∅. -/
def B3b : Prop :=
  (∀ (fill : Nat → ERow) (x : HTy),
    fillTy fill (settleTy x) = fillTy (fun _ => emptyRow) x) ∧
  (∀ (fill : Nat → ERow) (x : HRow),
    fillRow fill (mapRow settleHVar settleRowTail (·.filter notHole) x) =
      fillRow (fun _ => emptyRow) x)

/-- B3c (derived; §1.3). With record check 0 passed, the validator
accepts every recorded obligation on the settled package exactly when
the obligations read and pass at ∅. -/
def B3c : Prop :=
  ∀ (P : Pkg) (ms : List MObl), flagsOK ms = true →
    ((∀ m ∈ ms, judgeB (settlePkg P) m = true) ↔
      ∃ os, oblsOf P ms = some os ∧ Pass os (fun _ => emptyRow))

/-- B3d (derived; §1.3). About the COMPLETED package only (`Pcu` is
meant to be `complete pr P_in`): binding a SourceOnly hole to any row
loses no acceptance the validator gives at the default. -/
def B3d : Prop :=
  ∀ (Pcu : Pkg) (ms : List MObl) (os : List Obl) (h : Nat) (b : HRow),
    flagsOK ms = true → oblsOf Pcu ms = some os → SourceOnly h os →
    (∀ m ∈ ms, judgeB (settlePkg (bindHole h b Pcu)) m = true) →
    (∀ m ∈ ms, judgeB (settlePkg Pcu) m = true)

/-- B4a (derived; §1.4). Passing implies E12 with the package's marks. -/
def B4a : Prop :=
  ∀ (os : List Obl) (fill : Nat → ERow), Pass os fill → E12 os fill

/-- B4b (derived; §1.4). Setting a hole to ⟨⟩ only removes mark
conditions; no SourceOnly needed. -/
def B4b : Prop :=
  ∀ (h : Nat) (fill : Nat → ERow) (b : ERow) (o : Obl),
    markConds (upd fill h emptyRow) o ⊆ markConds (upd fill h b) o

/-- B4 (derived, B4a at b then B4b; §1.4). Plain words: E12 with fixed
marks is implied by Pass and only shrinks under the default, so it adds
no acceptance condition beyond E1-E9. It does not say the package still
passes at ⟨⟩. -/
def B4 : Prop :=
  ∀ (h : Nat) (os : List Obl) (fill : Nat → ERow) (b : ERow),
    Pass os (upd fill h b) → E12 os (upd fill h emptyRow)

end Effects
