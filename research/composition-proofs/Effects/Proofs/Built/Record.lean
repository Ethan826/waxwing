/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): H5c-rec. A recorded record read through a package, then erased,
is Candidate's substitution of the erased record. The two sides splice
the tails' fields in different orders (recorded order against sorted
tail order), and both then sort. Both results are sorted permutations
of one list, and with no label twice (`LabelsDisjoint`) they are equal;
the tails are sorted permutations of one list under an antisymmetric
order, so they are equal too.
-/
import Effects.Proofs.Built.Settle
import Effects.Proofs.Built.Under
import Effects.Proofs.Built.Lists

namespace Effects
namespace BuiltH

/-- A field with its type erased. -/
def eraseF (f : Nat × HTy) : Nat × RT := (f.1, eraseTy f.2)

/-- What a record row's image adds as a tail: its erased fields by
label, and its tails sorted. -/
def parts (rr : RecRow) : List (Nat × RT) × List TVar :=
  (sortFields (rr.fields.map eraseF), isort tvarLe rr.tails)

/-- Candidate's `rowOf`, read with the empty pair as a default. -/
def rowRead (σ : Nat → Option RT) (t : TVar) : List (Nat × RT) × List TVar :=
  (rowOfRT σ t).getD ([], [])

/-- The empty record row, a default for reading results back. -/
def emptyRec : RecRow := ⟨[], []⟩

/-- `substFields` succeeds as a `map` when every field's type does. -/
theorem substFields_of_isSome (σ : Nat → Option RT) :
    ∀ {fs : List (Nat × RT)}, (∀ f ∈ fs, (substRT σ f.2).isSome) →
      substFields σ fs = some (fs.map fun f => (f.1, (substRT σ f.2).getD (.base .int)))
  | [], _ => by simp [substFields]
  | (l, t) :: rest, h => by
    have ih := substFields_of_isSome σ fun x hx => h x (List.mem_cons_of_mem _ hx)
    have ht := h (l, t) List.mem_cons_self
    cases e : substRT σ t with
    | none => simp [e] at ht
    | some t' => simp [substFields, substField, e, ih]

/-- `canonFields` leaves fields whose types are canonical as they are. -/
theorem canonFields_of :
    ∀ {fs : List (Nat × RT)}, (∀ f ∈ fs, canonicalRT f.2 = f.2) → canonFields fs = fs
  | [], _ => by simp [canonFields]
  | (l, t) :: rest, h => by
    have ih := canonFields_of fun x hx => h x (List.mem_cons_of_mem _ hx)
    have ht := h (l, t) List.mem_cons_self
    simp [canonFields, canonField, ht, ih]

/-- Candidate's `rowOf` on a recorded tail the package reads, when a
flexible tail has no type binding, gives the tail image's parts. -/
theorem rowOf_tail (P : Pkg) (mt : MVarT) (rr : RecRow)
    (hT : ∀ v, mt = .flex v → (P.types.lookup v).isNone = true)
    (h : tailUnder P mt = some rr) :
    rowOfRT (eraseSub P) (mvarAsT mt) = some (parts rr) := by
  cases mt with
  | rigid k =>
    simp [tailUnder] at h; subst h
    simp [mvarAsT, rowOfRT, parts, sortFields, isort, isort.insert]
  | flex v =>
    have hn := hT v rfl
    simp only [tailUnder] at h
    cases e : P.types.lookup v with
    | some _ => simp [e] at hn
    | none => simp [mvarAsT, rowOfRT, eraseSub, e, h, eraseRec_eq, parts]; rfl

/-- H5c-rec, with the hypotheses named. -/
theorem H5c_rec_holds' (P : Pkg) (fields : List (Nat × MTy)) (tails : List MVarT)
    (r : RecRow)
    (hT : ∀ v, MVarT.flex v ∈ tails → (P.types.lookup v).isNone = true)
    (hU : underRec P fields tails = some r) (hD : LabelsDisjoint P fields tails) :
    substRT (eraseSub P)
        (.record (sortFields (fields.map fun f => (f.1, eraseM f.2)))
          (isort tvarLe (tails.map mvarAsT))) =
      some (eraseRec r) := by
  -- Read the hypothesis `underRec … = some r` as two total maps.
  cases hown : fields.mapM (fun f => (underTy P f.2).map fun t => (f.1, t)) <;>
    cases hspl : tails.mapM (tailUnder P) <;> simp [underRec, hown, hspl] at hU
  rename_i own spl
  subst hU
  let UT : Nat × MTy → HTy := fun f => (underTy P f.2).getD (.base .int)
  let ST : MVarT → RecRow := fun mt => (tailUnder P mt).getD emptyRec
  obtain ⟨hown1, hown2⟩ := mapM_eq_some _ (0, .base .int) hown
  obtain ⟨hspl1, hspl2⟩ := mapM_eq_some _ emptyRec hspl
  have hUT : ∀ f ∈ fields, underTy P f.2 = some (UT f) := by
    intro f hf
    have := hown1 f hf
    cases e : underTy P f.2 <;> simp_all [UT]
  have hST : ∀ mt ∈ tails, tailUnder P mt = some (ST mt) := by
    intro mt hm
    have := hspl1 mt hm
    cases e : tailUnder P mt <;> simp_all [ST]
  have hownE : own = fields.map fun f => (f.1, UT f) := by
    rw [hown2]; apply List.map_congr_left; intro f hf; simp [hUT f hf]
  have hsplE : spl = tails.map ST := hspl2
  -- The own fields.
  have hM : ∀ g ∈ sortFields (fields.map fun f => (f.1, eraseM f.2)),
      (substRT (eraseSub P) g.2).isSome := by
    intro g hg
    obtain ⟨f, hf, rfl⟩ := List.mem_map.1 ((isort_perm _ _).mem_iff.1 hg)
    rw [subst_eraseM P f.2 _ (hUT f hf)]; rfl
  have h1 : substFields (eraseSub P) (sortFields (fields.map fun f => (f.1, eraseM f.2))) =
      some (sortFields (own.map eraseF)) := by
    rw [substFields_of_isSome _ hM,
      sortFields_map (fun f => (f.1, (substRT (eraseSub P) f.2).getD (.base .int)))
        (fun _ => rfl), hownE]
    congr 2
    simp only [List.map_map]
    apply List.map_congr_left
    intro f hf
    simp [eraseF, subst_eraseM P f.2 _ (hUT f hf)]
  -- The tails.
  have hR : ∀ mt ∈ tails, rowOfRT (eraseSub P) (mvarAsT mt) = some (parts (ST mt)) :=
    fun mt hm => rowOf_tail P mt _ (fun v e => hT v (e ▸ hm)) (hST mt hm)
  have hTS : ∀ t ∈ isort tvarLe (tails.map mvarAsT), (rowOfRT (eraseSub P) t).isSome := by
    intro t ht
    obtain ⟨mt, hm, rfl⟩ := List.mem_map.1 ((isort_perm _ _).mem_iff.1 ht)
    simp [hR mt hm]
  have h2 : (isort tvarLe (tails.map mvarAsT)).mapM (rowOfRT (eraseSub P)) =
      some ((isort tvarLe (tails.map mvarAsT)).map (rowRead (eraseSub P))) :=
    mapM_of_isSome _ _ hTS
  have hRp : ∀ mt ∈ tails, rowRead (eraseSub P) (mvarAsT mt) = parts (ST mt) := by
    intro mt hm; simp [rowRead, hR mt hm]
  -- What the tails add, up to permutation.
  have pTS : ∀ {γ : Type} (k : List (Nat × RT) × List TVar → List γ)
      (k' : RecRow → List γ), (∀ rr, (k (parts rr)).Perm (k' rr)) →
      (((isort tvarLe (tails.map mvarAsT)).map (rowRead (eraseSub P))).flatMap k).Perm
        (spl.flatMap k') := by
    intro γ k k' hk
    rw [List.flatMap_map, hsplE, List.flatMap_map]
    refine ((isort_perm _ _).flatMap_right _).trans ?_
    rw [List.flatMap_map]
    exact flatMap_perm_left _ _ _ fun mt hm => by rw [hRp mt hm]; exact hk _
  have pB : (((isort tvarLe (tails.map mvarAsT)).map (rowRead (eraseSub P))).flatMap (·.1)).Perm
      ((spl.flatMap (·.fields)).map eraseF) := by
    rw [List.map_flatMap]
    exact pTS (·.1) (fun rr => rr.fields.map eraseF) fun rr => isort_perm _ _
  have pC : (((isort tvarLe (tails.map mvarAsT)).map (rowRead (eraseSub P))).flatMap (·.2)).Perm
      (spl.flatMap (·.tails)) :=
    pTS (·.2) (·.tails) fun rr => isort_perm _ _
  -- The whole list of fields, up to permutation.
  let W := own.map eraseF ++ (spl.flatMap (·.fields)).map eraseF
  have pF : (sortFields (own.map eraseF) ++
      ((isort tvarLe (tails.map mvarAsT)).map (rowRead (eraseSub P))).flatMap (·.1)).Perm W :=
    (isort_perm _ _).append pB
  have hcanon : ∀ f ∈ W, canonicalRT f.2 = f.2 := by
    intro f hf
    rcases List.mem_append.1 hf with hf | hf <;>
      obtain ⟨g, _, rfl⟩ := List.mem_map.1 hf <;> simp [eraseF, canonical_eraseTy]
  have hkeys : (W.map (·.1)).Nodup := by
    have hfil : tails.filterMap (tailUnder P) = spl := by
      rw [filterMap_of_isSome _ emptyRec hspl1, hsplE]
    have : W.map (·.1) = fields.map (·.1) ++
        (tails.filterMap (tailUnder P)).flatMap fun r => r.fields.map (·.1) := by
      simp [W, hfil, hownE, eraseF, List.map_flatMap, Function.comp_def]
    rw [this]; exact hD
  simp only [substRT]
  rw [h1, h2]
  simp only [Option.bind_eq_bind, Option.bind_some, Option.pure_def, canonicalRT,
    eraseRec_eq, Option.some.injEq, RT.record.injEq]
  rw [canonFields_of fun f hf => hcanon f (pF.mem_iff.1 hf)]
  constructor
  · apply fields_eq_of_perm _ (sortFields_sorted _) (sortFields_sorted _)
    · exact ((isort_perm _ _).map _).nodup_iff.2 ((pF.map _).nodup_iff.2 hkeys)
    · refine ((isort_perm _ _).trans pF).trans ?_
      refine List.Perm.trans ?_ (isort_perm _ _).symm
      have := ((isort_perm (fun a b => decide (a.1 ≤ b.1))
        (own ++ spl.flatMap (·.fields))).map eraseF).symm
      rw [List.map_append] at this
      exact this
  · exact tvar_eq_of_perm (((isort_perm _ _).trans pC).trans
      ((isort_perm _ _).trans (isort_perm _ _)).symm) (tvar_sorted _) (tvar_sorted _)

end BuiltH

/-- H5c-rec holds: a recorded record read through the package, one
level, erases to Candidate's substitution of the erased record. -/
theorem H5c_rec_holds : H5c_rec := BuiltH.H5c_rec_holds'

end Effects
