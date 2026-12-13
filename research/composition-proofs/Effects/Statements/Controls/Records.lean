/-
Interface controls for statements round 3 (records, approved
2026-12-12, docs/plans/2026-12-12-effects-statements-records.md), part
1: the counterexamples. Each refutes the old or nearest-false form of a
statement on the text's own example, and where it helps also shows that
the restated form's extra hypothesis excludes the example. Closed by
kernel `decide` and `rfl`; no proof of any statement. Kept under
Effects/Statements so that it builds while Effects/Proofs is reopened.
Labels: `a` is 7 and `b` is 8 where the text names letters.
-/
import Effects.Statements

namespace Effects.Controls.Records

open Effects

/-- A record tail's code. -/
def tvCode : TVar → List (Nat × Option Base)
  | .rigid k => [(1, none), (k, none)]
  | .hole n => [(2, none), (n, none)]

mutual
/-- A shape code of an erased type, a separating view: `RT` has no
decidable equality, so two types are shown different by giving them
different codes (any function separates; no injectivity is needed). -/
def rtCode (x : RT) : List (Nat × Option Base) :=
  match x with
  | .base b => [(0, some b)]
  | .var (.rigid k) => [(1, none), (k, none)]
  | .var (.hole n) => [(2, none), (n, none)]
  | .app _ as => (3, none) :: rtCodes as
  | .arrow p r => (4, none) :: (rtCode p ++ rtCode r)
  | .record fs ts =>
      (5, none) :: (rtFieldsCode fs ++ (6, none) :: ts.flatMap tvCode)
termination_by structural x
/-- `rtCode` of a list. -/
def rtCodes (xs : List RT) : List (Nat × Option Base) :=
  match xs with
  | [] => []
  | p :: ps => rtCode p ++ rtCodes ps
termination_by structural xs
/-- `rtCode` of fields, each label first. -/
def rtFieldsCode (fs : List (Nat × RT)) : List (Nat × Option Base) :=
  match fs with
  | [] => []
  | f :: rest => rtFieldCode f ++ rtFieldsCode rest
termination_by structural fs
/-- `rtCode` of one field. -/
def rtFieldCode (f : Nat × RT) : List (Nat × Option Base) :=
  match f with
  | (l, t) => (l, none) :: rtCode t
termination_by structural f
end

/-! ### N1: H5c with the hypotheses at the top only -/

/-- `{1: {| x2, x1}}`: the text's nested record, tails out of order. -/
def mN1 : MTy := .record [(1, .record [] [.flex 2, .flex 1])] []

/-- Rows 1 ↦ `{a: Int}`, 2 ↦ `{a: Bool}`. -/
def pN1 : Pkg :=
  ⟨[], [(1, ⟨[(7, .base .int)], []⟩), (2, ⟨[(7, .base .bool)], []⟩)], [], []⟩

/-- Round 2's one-level `LabelsDisjoint`, now about the top node only. -/
def LabelsDisjointTop (P : Pkg) (fs : List (Nat × MTy)) (ts : List MVarT) : Prop :=
  (fs.map (·.1) ++ (ts.filterMap (tailUnder P)).flatMap fun r => r.fields.map (·.1)).Nodup

/-- The nearest false variant of N1: today's H5c-rec with its two
hypotheses checked at the top only. -/
def H5c_top : Prop :=
  ∀ (P : Pkg) (fs : List (Nat × MTy)) (ts : List MVarT) (x : HTy),
    (∀ v, MVarT.flex v ∈ ts → (P.types.lookup v).isNone = true) →
    LabelsDisjointTop P fs ts → underTy P (.record fs ts) = some x →
    substRT (eraseSub P) (eraseM (.record fs ts)) = some (eraseTy x)

/-- The package splices `[a: Bool, a: Int]`; Candidate `[a: Int, a: Bool]`. -/
theorem H5c_top_refuted : ¬ H5c_top := fun h => by
  have := congrArg (Option.map rtCode)
    (h pN1 [(1, .record [] [.flex 2, .flex 1])] [] _ (fun _ h => nomatch h)
      (by unfold LabelsDisjointTop; decide) rfl)
  revert this; decide

/-- The restated hypothesis excludes the example. -/
example : ¬ LabelsDisjointAt pN1 mN1 := by unfold LabelsDisjointAt; decide

/-! ### N1, review 1: the draft H5-types -/

/-- The draft's H5-types: record tails not required in `pr.flex`, and
N1's hypotheses on the input `P`. -/
def H5_types_draft : Prop :=
  ∀ (pr : Problem) (P : Pkg) (m : MTy) (x : HTy), FlexSortsApart pr P →
    (∀ v ∈ flexVarsM m, v ∈ pr.flex.map (·.1)) →
    RecTailsUntyped P m → LabelsDisjointAt P m →
    underTy (settlePkg (complete pr P)) m = some x →
    substRT (fun v => ((witnessSub pr (complete pr P) v).map
        (readB (sortOf pr v))).map settleRT) (eraseM m) =
      some (eraseTy x)

/-- `{| x1}`. -/
def mTail : MTy := .record [] [.flex 1]

/-- Review 1 (1): `pr.flex = []`, rows 1 ↦ `{}`; the package side reads
`{}`, the witness side has no binding for 1. -/
theorem H5_types_draft_tails : ¬ H5_types_draft := fun h => by
  have := h ⟨[], []⟩ ⟨[], [(1, ⟨[], []⟩)], [], []⟩ mTail _
    (by unfold FlexSortsApart; decide) (by decide)
    (by unfold RecTailsUntyped; decide) (by unfold LabelsDisjointAt; decide) rfl
  have := congrArg (Option.map rtCode) this
  revert this; decide

/-- The restated form's new hypothesis excludes it: 1 is a record tail
outside `pr.flex`. -/
example : ¬ (∀ v ∈ recTailsM mTail, v ∈ (⟨[], []⟩ : Problem).flex.map (·.1)) := by
  decide

/-- Review 1 (2): `pr.flex = [(1, type), (1, row)]`, `P` empty;
completion binds 1 in both maps; the package side reads `{}`, the
witness side `{| hole 1}`. -/
theorem H5_types_draft_input : ¬ H5_types_draft := fun h => by
  have := h ⟨[(1, .type), (1, .row)], []⟩ ⟨[], [], [], []⟩ mTail _
    (by unfold FlexSortsApart; decide) (by decide)
    (by unfold RecTailsUntyped; decide) (by unfold LabelsDisjointAt; decide) rfl
  have := congrArg (Option.map rtCode) this
  revert this; decide

/-- The restated form's hypothesis on the completed, settled package
excludes it. -/
example : ¬ RecTailsUntyped
    (settlePkg (complete ⟨[(1, .type), (1, .row)], []⟩ ⟨[], [], [], []⟩)) mTail := by
  unfold RecTailsUntyped; decide

/-! ### N4: B1b without the rows-map scan -/

/-- Round 2's I3 (j), the rows map not scanned (X14). -/
def i3jOld (P : Pkg) : Bool :=
  (imagesTy P).all (fun x => (labsTy x).all i3jLab) &&
    (imagesRow P).all (fun r => (labsRow r).all i3jLab)

/-- B1b through `i3jOld`. -/
def B1b_old : Prop :=
  ∀ (pr : Problem) (P : Pkg) (ms : List MObl) (os : List Obl),
    i3jOld P = true → rec3 ms = true → oblsOf (complete pr P) ms = some os →
    (∀ t, Obl.failConcrete t ∈ os →
      OblOK (fun _ => emptyRow) (.failConcrete t)) →
    ∀ o ∈ os, wkObl (fun _ => emptyRow) o = true

/-- `Fail(r0)`: a keyless label (a rigid payload has no head). -/
def failR0 : HLab := ⟨.fail, [.var (.rigid 0)], .n⟩

/-- Rows 3 ↦ `{f: Unit →⟨Fail(r0)⟩ Unit}` (f is 7). -/
def pN4 : Pkg :=
  ⟨[], [(3, ⟨[(7, .arrow (.base .unit) ⟨[failR0], .closed⟩ (.base .unit))], []⟩)], [], []⟩

/-- `{| x3}` read: the obligation's field holds the keyless label. -/
def oN4 : Obl :=
  .equal (.record [(7, .arrow (.base .unit) ⟨[failR0], .closed⟩ (.base .unit))] [])
    (.record [(7, .arrow (.base .unit) ⟨[failR0], .closed⟩ (.base .unit))] [])

theorem B1b_old_refuted : ¬ B1b_old := fun h => by
  have := h ⟨[], []⟩ pN4 [.equal (.record [] [.flex 3]) (.record [] [.flex 3])] [oN4]
    (by decide) (by decide) rfl (fun _ ht => nomatch ht) oN4 (List.mem_singleton.2 rfl)
  revert this; decide

/-- The new `i3j` rejects the package. -/
example : i3j pN4 = false := by decide

/-! ### N5: the two `wrTy` record-arm variants -/

/-- `Log`, a user effect with an N mark. -/
def logL : HLab := ⟨.eff 0, [], .n⟩

/-- `Unit →⟨| h0⟩ Unit` and `Unit →⟨Log⟩ Unit`. -/
def fOpen : HTy := .arrow (.base .unit) ⟨[], .hole 0⟩ (.base .unit)
def fLog : HTy := .arrow (.base .unit) ⟨[logL], .closed⟩ (.base .unit)

/-- The filling h0 ↦ ⟨Log⟩. -/
def fillLog : Nat → ERow := fun _ => ⟨[⟨.eff 0, [], .n⟩], .closed⟩

/-- Variant "record arm := true": `equal {f: fOpen} {f: fLog}` passes at
h0 ↦ ⟨Log⟩ and fails at ∅, so W1 needs it not Written; the variant calls
it Written (its arm is `true` by definition); the approved arm does not. -/
example :
    OblOK fillLog (.equal (.record [(7, fOpen)] []) (.record [(7, fLog)] [])) ∧
    ¬ OblOK (fun _ => emptyRow)
      (.equal (.record [(7, fOpen)] []) (.record [(7, fLog)] [])) ∧
    wrTy (.record [(7, fOpen)] []) (.record [(7, fLog)] []) = false := by
  unfold OblOK TyEq; decide

/-- Variant "fields paired as given": the image `{b: fOpen, a: Int}`
against `{a: Int, b: fLog}`; unsorted pairing compares (arrow, base),
true; the approved arm sorts both sides and is false. -/
def wrUnsorted (fs gs : List (Nat × HTy)) : Bool :=
  (List.zipWith (fun a b => wrTy a.2 b.2) fs gs).all id

example :
    wrUnsorted [(8, fOpen), (7, .base .int)] [(7, .base .int), (8, fLog)] = true ∧
    wrTy (.record [(8, fOpen), (7, .base .int)] [])
      (.record [(7, .base .int), (8, fLog)] []) = false ∧
    OblOK fillLog (.equal (.record [(8, fOpen), (7, .base .int)] [])
      (.record [(7, .base .int), (8, fLog)] [])) ∧
    ¬ OblOK (fun _ => emptyRow) (.equal (.record [(8, fOpen), (7, .base .int)] [])
      (.record [(7, .base .int), (8, fLog)] [])) := by
  unfold OblOK TyEq; decide

/-! ### N3: `keyH` with hole record tails kept -/

/-- The false variant: `fillTy` keeping hole record tails. -/
def keyHKeep (a : HLab) : Option LabelKey :=
  keyW ⟨a.ref, a.args.map (mapTy settleVar (fillTail fun _ => emptyRow) id), a.mark⟩

/-- `Fail({a: Int | ?r})` and `Fail({a: Int})`. -/
def failOpen : HLab := ⟨.fail, [.record [(7, .base .int)] [.hole 4]], .n⟩
def failClosed : HLab := ⟨.fail, [.record [(7, .base .int)] []], .n⟩

/-- The code keys both as `FailKey (HeadRecord [a])` on P_c; so does
`keyH`; the variant makes the open one keyless. -/
example :
    keyH failOpen = some (.fail (.record [7])) ∧
    keyH failClosed = some (.fail (.record [7])) ∧
    keyHKeep failOpen = none := by decide

/-! ### N2: heads by unsorted labels -/

/-- The false variant: a closed record's head by its labels as written. -/
def typeHeadU : Ty → Option Head
  | .record fs [] => some (.record (fs.map (·.1)))
  | x => typeHead x

/-- `{a, b}` TyEq `{b, a}`; `typeHead` agrees on them, the variant does not,
so K1 (TyEq gives equal keys) fails for it. -/
theorem N2_unsorted :
    TyEq (.record [(7, .base .int), (8, .base .int)] [])
      (.record [(8, .base .int), (7, .base .int)] []) ∧
    typeHead (.record [(7, .base .int), (8, .base .int)] []) =
      typeHead (.record [(8, .base .int), (7, .base .int)] []) ∧
    typeHeadU (.record [(7, .base .int), (8, .base .int)] []) ≠
      typeHeadU (.record [(8, .base .int), (7, .base .int)] []) := by
  unfold TyEq; decide

end Effects.Controls.Records
