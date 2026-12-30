/-
P-G0's statements PG2 to PG6 (G0Statements.lean) proved; PG1 is in
G0Eval.lean. PG3 and PG6 share `choice`, which gives the finite values of
the flexible variables. The injectivity of the base extension is unused.
-/
import Composition.App.Proofs.G0Eval
import Composition.App.Proofs.G0Fin

namespace Composition.App

open Classical Composition Composition.Syntax

variable {Label B B₁ : Type} [DecidableEq Label]

private theorem evalA_record {θ : AssignA Label B} {fs : FieldsA Label B}
    {tails : List Nat} {g : GA Label B}
    (h : evalA θ (.record fs tails) = some g) :
    ∃ fr v, evalFA θ fs = some fr ∧
      composeAll (fr :: tails.map θ.row) = some v ∧ g = .record v := by
  simp only [evalA, Option.bind_eq_some_iff, Option.map_eq_some_iff] at h
  obtain ⟨fr, hf, v, hv, rfl⟩ := h
  exact ⟨fr, v, hf, hv, rfl⟩

/-! ## PG2: accepted atoms hold -/

private theorem lookup_none {V : Type} {xs : List (Nat × V)} {n : Nat}
    (h : n ∉ xs.map (·.1)) : xs.lookup n = none := by
  rw [List.lookup_eq_none_iff]
  intro p hp
  simpa using fun e : n = p.1 => h (e ▸ List.mem_map_of_mem hp)

private theorem through_ty_free {θ : AssignA Label B} {σ : SubstA Label B}
    {n : Nat} (h : n ∉ σ.tyKeys) : (through σ θ).ty n = θ.ty n := by
  simp [through, lookup_none h]

private theorem through_row_free {θ : AssignA Label B} {σ : SubstA Label B}
    {r : Nat} (h : r ∉ σ.rowKeys) : (through σ θ).row r = θ.row r := by
  simp [through, lookup_none h]

omit [DecidableEq Label] in
private theorem mapAtom_id (a : AtomA Label B) : a.mapBase id = a := by
  cases a <;> simp only [AtomA.mapBase, TExprA.mapBase_id]

/-- PG2: under the candidate's own assignment every atom of an accepted
problem holds, and rigid variables keep their values. -/
theorem pg2 : PG2 (Label := Label) (B := B) := by
  intro o P σ ⟨⟨_, _, ht, hr, _, _⟩, ha⟩ θ hD
  refine ⟨fun a hm => ?_, fun n hn => through_ty_free fun h => ht n h hn,
    fun r hn => through_row_free fun h => hr r h hn⟩
  have := atom_through o id (meets_of_sat hD) a (ha a hm)
  rwa [SubstA.mapBase_id, mapAtom_id] at this

/-! ## PG4: the binding equations -/

mutual
  private theorem avoidsT (θ : AssignA Label B) (σ : SubstA Label B) :
      ∀ t : TExprA Label B, AvoidsA σ.tyKeys σ.rowKeys t →
        evalA (through σ θ) t = evalA θ t
    | .base _, _ => by simp only [evalA]
    | .tvar _, h => by
      simp only [AvoidsA] at h
      simp only [evalA, through_ty_free h]
    | .arrow t u, h => by
      simp only [AvoidsA] at h
      simp only [evalA, avoidsT θ σ t h.1, avoidsT θ σ u h.2]
    | .record fs tails, h => by
      simp only [AvoidsA] at h
      simp only [evalA, avoidsF θ σ fs h.1,
        List.map_congr_left fun r hr => through_row_free (h.2 r hr)]
    | .app _ as, h => by
      simp only [AvoidsA] at h
      simp only [evalA, avoidsArgs θ σ as h]

  private theorem avoidsF (θ : AssignA Label B) (σ : SubstA Label B) :
      ∀ fs : FieldsA Label B, AvoidsFA σ.tyKeys σ.rowKeys fs →
        evalFA (through σ θ) fs = evalFA θ fs
    | .nil, _ => by simp only [evalFA]
    | .cons _ t rest, h => by
      simp only [AvoidsFA] at h
      simp only [evalFA, avoidsT θ σ t h.1, avoidsF θ σ rest h.2]

  private theorem avoidsArgs (θ : AssignA Label B) (σ : SubstA Label B) :
      ∀ as : ArgsA Label B, AvoidsArgsA σ.tyKeys σ.rowKeys as →
        evalArgsA (through σ θ) as = evalArgsA θ as
    | .nil, _ => by simp only [evalArgsA]
    | .cons t rest, h => by
      simp only [AvoidsArgsA] at h
      simp only [evalArgsA, avoidsT θ σ t h.1, avoidsArgs θ σ rest h.2]
end

private theorem lookup_nodup {V : Type} {p : Nat × V} :
    ∀ {xs : List (Nat × V)}, (xs.map (·.1)).Nodup → p ∈ xs →
      xs.lookup p.1 = some p.2
  | (k, v) :: xs, hn, hp => by
    simp only [List.map_cons, List.nodup_cons] at hn
    rcases List.mem_cons.mp hp with rfl | hp
    · simp
    · have : p.1 ≠ k := fun e => hn.1 (e ▸ List.mem_map_of_mem hp)
      simp [List.lookup_cons, beq_eq_false_iff_ne.mpr this,
        lookup_nodup hn.2 hp]

/-- PG4: if every image is defined, every binding equation holds under
the candidate's own assignment. -/
theorem pg4 : PG4 (Label := Label) (B := B) := by
  intro P σ ⟨nt, nr, _, _, at', ar⟩ dt dr θ hD a ha
  rcases List.mem_append.mp ha with ha | ha
  · obtain ⟨p, hp, rfl⟩ := List.mem_map.mp ha
    obtain ⟨g, hg⟩ := Option.isSome_iff_exists.mp (pg1 _ θ _ hD (dt p hp))
    refine ⟨g, ?_, by rw [avoidsT θ σ _ (at' p hp), hg]⟩
    simp [evalA, through, lookup_nodup nt hp, hg]
  · obtain ⟨p, hp, rfl⟩ := List.mem_map.mp ha
    obtain ⟨g, hg⟩ := Option.isSome_iff_exists.mp (pg1 _ θ _ hD (dr p hp))
    obtain ⟨_, v, _, _, rfl⟩ := evalA_record hg
    refine ⟨.record v, ?_, by rw [avoidsT θ σ _ (ar p hp), hg]⟩
    have hv : (through σ θ).row p.1 = v := by
      simp only [through, lookup_nodup nr hp, hg]
    simp [evalA, evalFA, composeAll, compose_empty, empty_compose, hv]

/-! ## PG5: accepted requirements hold -/

section Judged

variable {T : Table Label B} {kind : B → BaseKind} {T₁ : Table Label B₁}
  {kind₁ : B₁ → BaseKind} {i : B → B₁}

mutual
  private theorem judgedT
      (hT : ∀ t, (T₁ t).isSome = (T t).isSome ∧ (Holder T₁ t ↔ Holder T t))
      (hk : ∀ b, kind₁ (i b) = kind b) (θ : AssignA Label B₁) :
      ∀ (t : TExprA Label B) {g}, JudgedHolds T kind t →
        evalA θ (t.mapBase i) = some g → JHolds T₁ kind₁ g
    | .base b, g, h, hg => by
      simp only [TExprA.mapBase, evalA, Option.some.injEq] at hg
      subst hg
      simp only [JudgedHolds] at h
      rcases h with h | ⟨t, h, hs, hn⟩
      · exact .prim ((hk b).trans h)
      · exact .data ((hk b).trans h) ((hT t).1 ▸ hs) (mt (hT t).2.mp hn)
    | .arrow _ _, _, h, _ => by simp only [JudgedHolds] at h
    | .tvar _, _, h, _ => by simp only [JudgedHolds] at h
    | .record fs tails, g, h, hg => by
      simp only [JudgedHolds] at h
      obtain ⟨hf, rfl⟩ := h
      rw [TExprA.mapBase] at hg
      obtain ⟨fr, v, hfr, hv, rfl⟩ := evalA_record hg
      rw [List.map_nil, composeAll_single, Option.some.injEq] at hv
      exact .record (hv ▸ judgedF hT hk θ fs hf hfr)
    | .app t as, g, h, hg => by
      simp only [JudgedHolds] at h
      simp only [TExprA.mapBase, evalA, Option.map_eq_some_iff] at hg
      obtain ⟨vs, hv, rfl⟩ := hg
      exact .app ((hT t).1 ▸ h.1) (mt (hT t).2.mp h.2.1)
        (judgedArgs hT hk θ as h.2.2 hv)

  private theorem judgedF
      (hT : ∀ t, (T₁ t).isSome = (T t).isSome ∧ (Holder T₁ t ↔ Holder T t))
      (hk : ∀ b, kind₁ (i b) = kind b) (θ : AssignA Label B₁) :
      ∀ (fs : FieldsA Label B) {fr}, JudgedHoldsF T kind fs →
        evalFA θ (fs.mapBase i) = some fr →
        ∀ k g, fr k = some g → JHolds T₁ kind₁ g
    | .nil, fr, _, hf => by
      simp only [FieldsA.mapBase, evalFA, Option.some.injEq] at hf
      simp [← hf, Row.empty]
    | .cons l t rest, fr, h, hf => by
      simp only [JudgedHoldsF] at h
      simp only [FieldsA.mapBase, evalFA, Option.bind_eq_some_iff] at hf
      obtain ⟨a, ha, r, hr, hc⟩ := hf
      obtain ⟨_, rfl⟩ := compose_eq_some.mp hc
      intro k g hg
      by_cases hkl : k = l
      · simp only [union, singleA, hkl, ite_true, Option.some.injEq] at hg
        exact hg ▸ judgedT hT hk θ t h.1 ha
      · simp only [union, singleA, hkl, ite_false] at hg
        exact judgedF hT hk θ rest h.2 hr k g hg

  private theorem judgedArgs
      (hT : ∀ t, (T₁ t).isSome = (T t).isSome ∧ (Holder T₁ t ↔ Holder T t))
      (hk : ∀ b, kind₁ (i b) = kind b) (θ : AssignA Label B₁) :
      ∀ (as : ArgsA Label B) {vs}, JudgedHoldsArgs T kind as →
        evalArgsA θ (as.mapBase i) = some vs → ∀ v ∈ vs, JHolds T₁ kind₁ v
    | .nil, vs, _, hv => by
      simp only [ArgsA.mapBase, evalArgsA, Option.some.injEq] at hv
      simp [← hv]
    | .cons t rest, vs, h, hv => by
      simp only [JudgedHoldsArgs] at h
      simp only [ArgsA.mapBase, evalArgsA, Option.bind_eq_some_iff,
        Option.map_eq_some_iff] at hv
      obtain ⟨a, ha, r, hr, rfl⟩ := hv
      intro v hm
      rcases List.mem_cons.mp hm with rfl | hm
      · exact judgedT hT hk θ t h.1 ha
      · exact judgedArgs hT hk θ rest h.2 hr v hm
end

private theorem ask_through
    (hT : ∀ t, (T₁ t).isSome = (T t).isSome ∧ (Holder T₁ t ↔ Holder T t))
    (hk : ∀ b, kind₁ (i b) = kind b) {o : Orders Label B}
    {D : ProblemA Label B} {σ : SubstA Label B} {t : TExprA Label B}
    (h : AskAccepted T kind o D σ t) {θ : AssignA Label B₁}
    (hD : Meets θ D) :
    ∃ g, evalA (through (σ.mapBase i) θ) (t.mapBase i) = some g ∧
      JHolds T₁ kind₁ g := by
  obtain ⟨g, hg, ht⟩ := value_through o i σ hD t h.2
  exact ⟨g, ht, judgedT hT hk θ _ h.1 hg⟩

end Judged

/-- PG5: an accepted requirement's type has a value under the candidate's
own assignment, and the ground rule holds of it. -/
theorem pg5 : PG5 (Label := Label) (B := B) := by
  intro T kind o D σ t h θ hD
  have := ask_through (i := id) (fun _ => ⟨rfl, Iff.rfl⟩) (fun _ => rfl) h
    (meets_of_sat hD)
  rwa [SubstA.mapBase_id, TExprA.mapBase_id] at this

/-! ## PG6 and PG3: one finite choice at every extension -/

/-- The candidate's own assignment, over the given rigid values and empty
records elsewhere, is a finite choice that keeps the rigid values. -/
private theorem choice (i : B → B₁) {P : SigProblemA Label B}
    {σ : SubstA Label B} (hR : RigidD P) (hG : GenericA P σ)
    {θR : AssignA Label B₁} (ht : ∀ n ∈ P.rigidTy, FinGA (θR.ty n))
    (hr : ∀ r ∈ P.rigidRow, FinGA (.record (θR.row r)))
    (hD : SatA θR (P.mapBase i).D) :
    ∃ θ, Meets θ P.D ∧ FinAssignA (through (σ.mapBase i) θ) ∧
      combineA (P.mapBase i) θR (through (σ.mapBase i) θ) =
        through (σ.mapBase i) θ := by
  let θ := combineA (P.mapBase i) θR
    ⟨fun _ => .record Row.empty, fun _ => Row.empty⟩
  have hty : ∀ n ∈ P.rigidTy, θ.ty n = θR.ty n := fun _ hn => ite_eq_left hn
  have hrow : ∀ r ∈ P.rigidRow, θ.row r = θR.row r := fun _ h => ite_eq_left h
  have hkt : (σ.mapBase i).tyKeys = σ.tyKeys := by
    simp [SubstA.mapBase, SubstA.tyKeys]
  have hkr : (σ.mapBase i).rowKeys = σ.rowKeys := by
    simp [SubstA.mapBase, SubstA.rowKeys]
  refine ⟨θ, ⟨fun r l h => ?_, fun r s h => ?_⟩, fin_through ⟨?_, ?_⟩ _, ?_⟩
  · rw [hrow r (hR _ h)]
    exact hD _ (List.mem_map_of_mem (f := AtomA.mapBase i) h)
  · rw [hrow r (hR _ h).1, hrow s (hR _ h).2]
    exact hD _ (List.mem_map_of_mem (f := AtomA.mapBase i) h)
  · intro n
    by_cases h : n ∈ P.rigidTy
    · exact hty n h ▸ ht n h
    · have : θ.ty n = .record Row.empty := ite_eq_right h
      exact this ▸ fin_empty
  · intro r
    by_cases h : r ∈ P.rigidRow
    · exact hrow r h ▸ hr r h
    · have : θ.row r = Row.empty := ite_eq_right h
      exact this ▸ fin_empty
  · have h1 : ∀ n ∈ P.rigidTy, (through (σ.mapBase i) θ).ty n = θR.ty n :=
      fun n hn => (through_ty_free (hkt ▸ fun h => hG.2.2.1 n h hn)).trans
        (hty n hn)
    have h2 : ∀ r ∈ P.rigidRow, (through (σ.mapBase i) θ).row r = θR.row r :=
      fun r hn => (through_row_free (hkr ▸ fun h => hG.2.2.2.1 r h hn)).trans
        (hrow r hn)
    generalize through (σ.mapBase i) θ = θF at h1 h2
    simp only [combineA, SigProblemA.mapBase]
    congr 1
    · funext n
      by_cases h : n ∈ P.rigidTy <;> simp [h, h1]
    · funext r
      by_cases h : r ∈ P.rigidRow <;> simp [h, h2]

private theorem atoms_through (i : B → B₁) {o : Orders Label B}
    {P : SigProblemA Label B} {σ : SubstA Label B} {θ : AssignA Label B₁}
    (ha : ∀ a ∈ P.B, AtomAccepted o P.D σ a) (hD : Meets θ P.D) :
    SatA (through (σ.mapBase i) θ) (P.mapBase i).B := fun a h => by
  obtain ⟨b, hb, rfl⟩ := List.mem_map.mp h
  exact atom_through o i hD b (ha b hb)

/-- PG6: at every extension of the bases, one finite choice of the
flexible variables satisfies `B` and every accepted requirement. -/
theorem pg6 : PG6 (Label := Label) (B := B) := by
  intro T kind o P asks σ hR hG hA B₁ i _ T₁ kind₁ hT hk θR ht hr hD
  obtain ⟨θ, hM, hF, hc⟩ := choice i hR hG.1 ht hr hD
  refine ⟨_, hF, ?_, ?_⟩ <;> rw [hc]
  · exact atoms_through i hG.2 hM
  · exact fun t h => ask_through hT hk (hA t h) hM

/-- PG3: a problem with an accepted candidate is valid. -/
theorem pg3 : PG3 (Label := Label) (B := B) := by
  intro o P σ hR hG B₁ i _ θR ht hr hD
  obtain ⟨θ, hM, hF, hc⟩ := choice i hR hG.1 ht hr hD
  exact ⟨_, hF, by rw [hc]; exact atoms_through i hG.2 hM⟩

end Composition.App
