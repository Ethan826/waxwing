/-
What the terms G0 accepts evaluate to (for Proofs/G0.lean), with PG1.

The lemmas evaluate `t.mapBase i`, a term with its bases renamed, so that
one argument serves PG6, where the bases are extended, and PG1, PG2 and
PG5, where `i` is the identity. The renaming need not be injective.

The main lemma is `evalA_through`: if `substTA σ t` has a value under `θ`,
then `t` has that value under `through σ θ`. In a record, a group of the
parts of a defined composition is itself defined, so the image of each
bound tail has a value, and `through` gives the tail that value.
-/
import Composition.App.G0Statements
import Composition.App.Proofs.Canon

namespace Composition.App

open Classical Composition Composition.Syntax

variable {Label B B₁ : Type}

/-! ## Renaming the bases -/

/-- A substitution with the bases of its images renamed. -/
def SubstA.mapBase (i : B → B₁) (σ : SubstA Label B) :
    SubstA Label B₁ :=
  ⟨σ.ty.map fun p => (p.1, p.2.mapBase i),
   σ.row.map fun p => (p.1, (p.2.1.mapBase i, p.2.2))⟩

mutual
  /-- Renaming by the identity changes nothing. -/
  theorem TExprA.mapBase_id : ∀ t : TExprA Label B, t.mapBase id = t
    | .base _ | .tvar _ => rfl
    | .arrow t u => by
      simp only [TExprA.mapBase, TExprA.mapBase_id t, TExprA.mapBase_id u]
    | .record fs _ => by simp only [TExprA.mapBase, mapF_id fs]
    | .app _ as => by simp only [TExprA.mapBase, mapArgs_id as]

  private theorem mapF_id : ∀ fs : FieldsA Label B, fs.mapBase id = fs
    | .nil => rfl
    | .cons _ t rest => by
      simp only [FieldsA.mapBase, TExprA.mapBase_id t, mapF_id rest]

  private theorem mapArgs_id : ∀ as : ArgsA Label B, as.mapBase id = as
    | .nil => rfl
    | .cons t rest => by
      simp only [ArgsA.mapBase, TExprA.mapBase_id t, mapArgs_id rest]
end

/-- Renaming by the identity changes nothing. -/
theorem SubstA.mapBase_id (σ : SubstA Label B) : σ.mapBase id = σ := by
  simp [SubstA.mapBase, TExprA.mapBase_id, mapF_id]

private theorem labels_map (i : B → B₁) :
    ∀ fs : FieldsA Label B, (fs.mapBase i).labels = fs.labels
  | .nil => rfl
  | .cons _ _ rest => by
    simp only [FieldsA.mapBase, FieldsA.labels, labels_map i rest]

private theorem append_map (i : B → B₁) :
    ∀ a b : FieldsA Label B,
      (a.append b).mapBase i = (a.mapBase i).append (b.mapBase i)
  | .nil, _ => rfl
  | .cons _ _ rest, b => by
    simp only [FieldsA.append, FieldsA.mapBase, append_map i rest b]

private theorem lookup_map {V W : Type} (f : V → W) (n : Nat) :
    ∀ xs : List (Nat × V),
      (xs.map fun p => (p.1, f p.2)).lookup n = (xs.lookup n).map f
  | [] => rfl
  | (k, v) :: xs => by
    simp only [List.map_cons, List.lookup_cons, lookup_map f n xs]
    cases n == k <;> rfl

private theorem rowOfA_map (i : B → B₁) (σ : SubstA Label B) (r : Nat) :
    rowOfA (σ.mapBase i) r = ((rowOfA σ r).1.mapBase i, (rowOfA σ r).2) := by
  have := lookup_map (fun w : FieldsA Label B × List Nat =>
    (w.1.mapBase i, w.2)) r σ.row
  simp only [rowOfA, SubstA.mapBase, this]
  cases σ.row.lookup r <;> rfl

private theorem expandTailsA_map (i : B → B₁) (σ : SubstA Label B) :
    ∀ rs : List Nat, expandTailsA (σ.mapBase i) rs =
      ((expandTailsA σ rs).1.mapBase i, (expandTailsA σ rs).2)
  | [] => rfl
  | r :: rs => by
    simp only [expandTailsA, rowOfA_map, expandTailsA_map i σ rs, append_map]

mutual
  private theorem substTA_map (i : B → B₁) (σ : SubstA Label B) :
      ∀ t : TExprA Label B,
        substTA (σ.mapBase i) (t.mapBase i) = (substTA σ t).mapBase i
    | .base _ => rfl
    | .arrow t u => by
      simp only [TExprA.mapBase, substTA, substTA_map i σ t,
        substTA_map i σ u]
    | .tvar n => by
      simp only [TExprA.mapBase, substTA, SubstA.mapBase,
        lookup_map (TExprA.mapBase i)]
      cases σ.ty.lookup n <;> rfl
    | .record fs tails => by
      simp only [TExprA.mapBase, substTA, substFA_map i σ fs,
        expandTailsA_map, append_map]
    | .app _ as => by
      simp only [TExprA.mapBase, substTA, substArgsA_map i σ as]

  private theorem substFA_map (i : B → B₁) (σ : SubstA Label B) :
      ∀ fs : FieldsA Label B,
        substFA (σ.mapBase i) (fs.mapBase i) = (substFA σ fs).mapBase i
    | .nil => rfl
    | .cons _ t rest => by
      simp only [FieldsA.mapBase, substFA, substTA_map i σ t,
        substFA_map i σ rest]

  private theorem substArgsA_map (i : B → B₁) (σ : SubstA Label B) :
      ∀ as : ArgsA Label B,
        substArgsA (σ.mapBase i) (as.mapBase i) = (substArgsA σ as).mapBase i
    | .nil => rfl
    | .cons t rest => by
      simp only [ArgsA.mapBase, substArgsA, substTA_map i σ t,
        substArgsA_map i σ rest]
end

/-! ## Rows -/

private theorem composeAll_isSome {V : Type} :
    ∀ xs : List (Row Label V), xs.Pairwise Disjoint →
      (composeAll xs).isSome
  | [], _ => rfl
  | x :: xs, h => by
    obtain ⟨hx, hxs⟩ := List.pairwise_cons.mp h
    obtain ⟨v, hv⟩ := Option.isSome_iff_exists.mp (composeAll_isSome xs hxs)
    have hd : Disjoint x v := (disjoint_composeAll (composeAll_single x)
      hv).mpr fun a ha y hy => List.mem_singleton.mp ha ▸ hx y hy
    simp [composeAll, hv, compose, hd]

/-- A part that is itself a composition of two can be split. -/
private theorem composeAll_split {V : Type} {x y e : Row Label V}
    (h : compose x y = some e) (zs : List (Row Label V)) :
    composeAll (e :: zs) = composeAll (x :: y :: zs) := by
  simp only [composeAll, Option.bind_assoc]
  congr 1
  funext c
  rw [← compose_assoc, h, Option.bind_some]

variable [DecidableEq Label]

private theorem evalA_record {θ : AssignA Label B} {fs : FieldsA Label B}
    {tails : List Nat} {g : GA Label B}
    (h : evalA θ (.record fs tails) = some g) :
    ∃ fr v, evalFA θ fs = some fr ∧
      composeAll (fr :: tails.map θ.row) = some v ∧ g = .record v := by
  simp only [evalA, Option.bind_eq_some_iff, Option.map_eq_some_iff] at h
  obtain ⟨fr, hf, v, hv, rfl⟩ := h
  exact ⟨fr, v, hf, hv, rfl⟩

/-- Written fields have exactly their labels. -/
private theorem evalFA_none (θ : AssignA Label B) (l : Label) :
    ∀ (fs : FieldsA Label B) {fr}, evalFA θ fs = some fr →
      (fr l = none ↔ l ∉ fs.labels)
  | .nil, fr, h => by
    simp only [evalFA, Option.some.injEq] at h
    simp [← h, Row.empty, FieldsA.labels]
  | .cons k t rest, fr, h => by
    simp only [evalFA, Option.bind_eq_some_iff] at h
    obtain ⟨g, _, r, hr, hc⟩ := h
    obtain ⟨_, rfl⟩ := compose_eq_some.mp hc
    simp [union_none_iff, evalFA_none θ l rest hr, FieldsA.labels, singleA]

private theorem evalFA_append (θ : AssignA Label B) :
    ∀ (a b : FieldsA Label B) {e}, evalFA θ (a.append b) = some e →
      ∃ x y, evalFA θ a = some x ∧ evalFA θ b = some y ∧
        compose x y = some e
  | .nil, b, e, h => ⟨Row.empty, e, by simp [evalFA], h, empty_compose e⟩
  | .cons l t rest, b, e, h => by
    simp only [FieldsA.append, evalFA, Option.bind_eq_some_iff] at h
    obtain ⟨g, hg, r, hr, hc⟩ := h
    obtain ⟨x, y, hx, hy, hxy⟩ := evalFA_append θ rest b hr
    have := compose_assoc (singleA l g) x y
    rw [hxy, Option.bind_some, hc, Option.bind_eq_some_iff] at this
    obtain ⟨z, hz, hzy⟩ := this
    exact ⟨z, y, by simp [evalFA, hg, hx, hz], hy, hzy⟩

/-! ## PG1: defined terms have values -/

/-- The rows of `θ` are as `D` lists them. -/
def Meets (θ : AssignA Label B₁) (D : ProblemA Label B) : Prop :=
  (∀ r l, .lacks r l ∈ D → θ.row r l = none) ∧
  ∀ r s, .disjoint r s ∈ D → Disjoint (θ.row r) (θ.row s)

omit [DecidableEq Label] in
private theorem Meets.apart {θ : AssignA Label B₁} {D : ProblemA Label B}
    (h : Meets θ D) {r s : Nat} (ha : ListsApart D r s) :
    Disjoint (θ.row r) (θ.row s) :=
  ha.2.elim (h.2 r s) fun hs => disjoint_comm.mp (h.2 s r hs)

/-- An assignment that satisfies `D` gives rows as `D` lists them. -/
theorem meets_of_sat {θ : AssignA Label B} {D : ProblemA Label B}
    (h : SatA θ D) : Meets θ D :=
  ⟨fun _ _ ha => h _ ha, fun _ _ ha => h _ ha⟩

mutual
  private theorem defT (i : B → B₁) {θ : AssignA Label B₁}
      {D : ProblemA Label B} (hD : Meets θ D) :
      ∀ t : TExprA Label B, DefinedA D t →
        ∃ g, evalA θ (t.mapBase i) = some g
    | .base b, _ => ⟨.base (i b), by simp [TExprA.mapBase, evalA]⟩
    | .tvar n, _ => ⟨θ.ty n, by simp [TExprA.mapBase, evalA]⟩
    | .arrow t u, h => by
      simp only [DefinedA] at h
      obtain ⟨a, ha⟩ := defT i hD t h.1
      obtain ⟨c, hc⟩ := defT i hD u h.2
      exact ⟨.arrow a c, by simp [TExprA.mapBase, evalA, ha, hc]⟩
    | .app n as, h => by
      simp only [DefinedA] at h
      obtain ⟨vs, hv⟩ := defArgs i hD as h
      exact ⟨.app n vs, by simp [TExprA.mapBase, evalA, hv]⟩
    | .record fs tails, h => by
      simp only [DefinedA] at h
      obtain ⟨hn, hl, ha, hf⟩ := h
      obtain ⟨fr, hfr⟩ := defF i hD fs hn hf
      have hp : (fr :: tails.map θ.row).Pairwise Disjoint := by
        refine List.pairwise_cons.mpr ⟨fun y hy l => ?_,
          List.pairwise_map.mpr (ha.imp hD.apart)⟩
        obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hy
        rw [evalFA_none θ l _ hfr, labels_map]
        by_cases hm : l ∈ fs.labels
        · exact .inr (hD.1 r l (hl r hr l hm))
        · exact .inl hm
      obtain ⟨v, hv⟩ := Option.isSome_iff_exists.mp (composeAll_isSome _ hp)
      exact ⟨.record v, by simp only [TExprA.mapBase, evalA, hfr,
        Option.bind_some, hv, Option.map_some]⟩

  private theorem defF (i : B → B₁) {θ : AssignA Label B₁}
      {D : ProblemA Label B} (hD : Meets θ D) :
      ∀ fs : FieldsA Label B, fs.labels.Nodup → DefinedFA D fs →
        ∃ fr, evalFA θ (fs.mapBase i) = some fr
    | .nil, _, _ => ⟨Row.empty, by simp [FieldsA.mapBase, evalFA]⟩
    | .cons l t rest, hn, h => by
      simp only [DefinedFA] at h
      simp only [FieldsA.labels, List.nodup_cons] at hn
      obtain ⟨g, hg⟩ := defT i hD t h.1
      obtain ⟨r, hr⟩ := defF i hD rest hn.2 h.2
      have hd : Disjoint (singleA l g) r := fun k => by
        rw [evalFA_none θ k _ hr, labels_map]
        by_cases hk : k = l
        · exact .inr (hk ▸ hn.1)
        · exact .inl (by simp [singleA, hk])
      exact ⟨union (singleA l g) r, by
        simp [FieldsA.mapBase, evalFA, hg, hr, compose, hd]⟩

  private theorem defArgs (i : B → B₁) {θ : AssignA Label B₁}
      {D : ProblemA Label B} (hD : Meets θ D) :
      ∀ as : ArgsA Label B, DefinedArgsA D as →
        ∃ vs, evalArgsA θ (as.mapBase i) = some vs
    | .nil, _ => ⟨[], by simp [ArgsA.mapBase, evalArgsA]⟩
    | .cons t rest, h => by
      simp only [DefinedArgsA] at h
      obtain ⟨g, hg⟩ := defT i hD t h.1
      obtain ⟨vs, hv⟩ := defArgs i hD rest h.2
      exact ⟨g :: vs, by simp [ArgsA.mapBase, evalArgsA, hg, hv]⟩
end

/-- PG1: a term the check calls defined has a value under every
assignment that satisfies `D`. -/
theorem pg1 : PG1 (Label := Label) (B := B) := fun D θ t hD ht => by
  obtain ⟨g, hg⟩ := defT id (meets_of_sat hD) t ht
  rw [TExprA.mapBase_id] at hg
  simp [hg]

/-! ## The candidate's own assignment -/

private theorem through_row {θ : AssignA Label B} {σ : SubstA Label B}
    {r : Nat} {x v : Row Label (GA Label B)}
    (hx : evalFA θ (rowOfA σ r).1 = some x)
    (hv : composeAll (x :: (rowOfA σ r).2.map θ.row) = some v) :
    (through σ θ).row r = v := by
  unfold rowOfA at hx hv
  cases hl : σ.row.lookup r with
  | none =>
    simp only [hl, Option.getD_none, evalFA, Option.some.injEq] at hx hv
    subst hx
    simpa [through, hl, composeAll, compose_empty, empty_compose] using hv
  | some w =>
    simp only [hl, Option.getD_some] at hx hv
    simp [through, hl, evalA, hx, hv]

private theorem expandTailsA_through (θ : AssignA Label B)
    (σ : SubstA Label B) :
    ∀ (rs : List Nat) {y v}, evalFA θ (expandTailsA σ rs).1 = some y →
      composeAll (y :: (expandTailsA σ rs).2.map θ.row) = some v →
      composeAll (rs.map (through σ θ).row) = some v
  | [], y, v, hy, hv => by
    simp only [expandTailsA, evalFA, Option.some.injEq] at hy hv
    subst hy
    simpa [composeAll, compose_empty] using hv
  | r :: rs, e, v, he, hv => by
    simp only [expandTailsA, List.map_append] at he hv
    obtain ⟨x, y, hx, hy, hxy⟩ := evalFA_append θ _ _ he
    rw [composeAll_split hxy, composeAll_perm (List.Perm.cons x
      (List.perm_middle.symm)), ← List.cons_append, composeAll_append] at hv
    simp only [Option.bind_eq_some_iff] at hv
    obtain ⟨b, hb, a, ha, hab⟩ := hv
    simp only [List.map_cons, composeAll,
      expandTailsA_through θ σ rs hy hb, through_row hx ha,
      Option.bind_some, hab]

mutual
  private theorem evalA_through (θ : AssignA Label B) (σ : SubstA Label B) :
      ∀ (t : TExprA Label B) {g}, evalA θ (substTA σ t) = some g →
        evalA (through σ θ) t = some g
    | .base _, _, h => by simpa [substTA, evalA] using h
    | .arrow t u, g, h => by
      simp only [substTA, evalA, Option.bind_eq_some_iff,
        Option.map_eq_some_iff] at h
      obtain ⟨a, ha, c, hc, rfl⟩ := h
      simp [evalA, evalA_through θ σ t ha, evalA_through θ σ u hc]
    | .tvar n, g, h => by
      simp only [substTA] at h
      cases hl : σ.ty.lookup n with
      | none =>
        rw [hl] at h
        simpa only [evalA, through, hl, Option.getD_none] using h
      | some t =>
        rw [hl, Option.getD_some] at h
        simp only [evalA, through, hl, h, Option.getD_some]
    | .record fs tails, g, h => by
      rw [substTA] at h
      obtain ⟨e, v, he, hv, rfl⟩ := evalA_record h
      obtain ⟨x, y, hx, hy, hxy⟩ := evalFA_append θ _ _ he
      rw [composeAll_split hxy, composeAll, Option.bind_eq_some_iff] at hv
      obtain ⟨b, hb, hxb⟩ := hv
      simp only [evalA, evalFA_through θ σ fs hx, Option.bind_some,
        composeAll, expandTailsA_through θ σ tails hy hb, hxb,
        Option.map_some]
    | .app n as, g, h => by
      simp only [substTA, evalA, Option.map_eq_some_iff] at h
      obtain ⟨vs, hv, rfl⟩ := h
      simp [evalA, evalArgsA_through θ σ as hv]

  private theorem evalFA_through (θ : AssignA Label B) (σ : SubstA Label B) :
      ∀ (fs : FieldsA Label B) {fr}, evalFA θ (substFA σ fs) = some fr →
        evalFA (through σ θ) fs = some fr
    | .nil, _, h => by simpa [substFA, evalFA] using h
    | .cons l t rest, fr, h => by
      simp only [substFA, evalFA, Option.bind_eq_some_iff] at h
      obtain ⟨g, hg, r, hr, hc⟩ := h
      simp [evalFA, evalA_through θ σ t hg, evalFA_through θ σ rest hr, hc]

  private theorem evalArgsA_through (θ : AssignA Label B)
      (σ : SubstA Label B) :
      ∀ (as : ArgsA Label B) {vs}, evalArgsA θ (substArgsA σ as) = some vs →
        evalArgsA (through σ θ) as = some vs
    | .nil, _, h => by simpa [substArgsA, evalArgsA] using h
    | .cons t rest, vs, h => by
      simp only [substArgsA, evalArgsA, Option.bind_eq_some_iff,
        Option.map_eq_some_iff] at h
      obtain ⟨g, hg, r, hr, rfl⟩ := h
      simp [evalArgsA, evalA_through θ σ t hg, evalArgsA_through θ σ rest hr]
end

/-! ## Canonical forms, with the bases renamed -/

private def pairMap (i : B → B₁) (p : Label × TExprA Label B) :
    Label × TExprA Label B₁ := (p.1, p.2.mapBase i)

omit [DecidableEq Label] in
private theorem ofList_map (i : B → B₁) :
    ∀ xs : List (Label × TExprA Label B),
      (FieldsA.ofList xs).mapBase i = FieldsA.ofList (xs.map (pairMap i))
  | [] => rfl
  | (_, _) :: xs => by
    simp only [FieldsA.ofList, FieldsA.mapBase, List.map_cons, pairMap,
      ofList_map i xs]

mutual
  private theorem canonT (o : Orders Label B) (i : B → B₁)
      (θ : AssignA Label B₁) : ∀ t : TExprA Label B,
        evalA θ ((canonA o t).mapBase i) = evalA θ (t.mapBase i)
    | .base _ | .tvar _ => by simp only [canonA]
    | .arrow t u => by
      simp only [canonA, TExprA.mapBase, evalA, canonT o i θ t,
        canonT o i θ u]
    | .record fs tails => by
      simp only [canonA, TExprA.mapBase, evalA, ofList_map]
      rw [evalFA_ofList_perm θ ((o.fields_perm _).map _), ← ofList_map,
        FieldsA.ofList_toList, canonF o i θ fs]
      congr 1
      funext fr
      rw [composeAll_perm (List.Perm.cons fr ((o.tails_perm tails).map _))]
    | .app _ as => by
      simp only [canonA, TExprA.mapBase, evalA, canonArgs o i θ as]

  private theorem canonF (o : Orders Label B) (i : B → B₁)
      (θ : AssignA Label B₁) : ∀ fs : FieldsA Label B,
        evalFA θ ((canonFA o fs).mapBase i) = evalFA θ (fs.mapBase i)
    | .nil => by simp only [canonFA]
    | .cons _ t rest => by
      simp only [canonFA, FieldsA.mapBase, evalFA, canonT o i θ t,
        canonF o i θ rest]

  private theorem canonArgs (o : Orders Label B) (i : B → B₁)
      (θ : AssignA Label B₁) : ∀ as : ArgsA Label B,
        evalArgsA θ ((canonArgsA o as).mapBase i) =
          evalArgsA θ (as.mapBase i)
    | .nil => by simp only [canonArgsA]
    | .cons t rest => by
      simp only [canonArgsA, ArgsA.mapBase, evalArgsA, canonT o i θ t,
        canonArgs o i θ rest]
end

/-- If the canonical image of `t` is defined, it has a value, and `t` has
that value under the candidate's own assignment. -/
theorem value_through (o : Orders Label B) (i : B → B₁)
    (σ : SubstA Label B) {D : ProblemA Label B} {θ : AssignA Label B₁}
    (hD : Meets θ D) (t : TExprA Label B)
    (h : DefinedA D (canonA o (substTA σ t))) :
    ∃ g, evalA θ ((canonA o (substTA σ t)).mapBase i) = some g ∧
      evalA (through (σ.mapBase i) θ) (t.mapBase i) = some g := by
  obtain ⟨g, hg⟩ := defT i hD _ h
  refine ⟨g, hg, evalA_through θ _ _ ?_⟩
  rw [substTA_map, ← canonT o, hg]

/-! ## Accepted atoms -/

/-- A bound row that is defined has the labels its parts have. -/
private theorem row_through (i : B → B₁) {σ : SubstA Label B}
    {D : ProblemA Label B} {θ : AssignA Label B₁} (hD : Meets θ D) {r : Nat}
    (h : DefinedA D (.record (rowOfA σ r).1 (rowOfA σ r).2)) (l : Label) :
    (through (σ.mapBase i) θ).row r l = none ↔
      l ∉ (rowOfA σ r).1.labels ∧ ∀ s ∈ (rowOfA σ r).2, θ.row s l = none := by
  obtain ⟨g, hg⟩ := defT i hD _ h
  rw [TExprA.mapBase] at hg
  obtain ⟨x, v, hx, hv, _⟩ := evalA_record hg
  have ht : (through (σ.mapBase i) θ).row r = v :=
    through_row (by rw [rowOfA_map]; exact hx) (by rw [rowOfA_map]; exact hv)
  rw [ht, composeAll_none_iff hv]
  simp [evalFA_none θ l _ hx, labels_map]

/-- An accepted atom holds under the candidate's own assignment. -/
theorem atom_through (o : Orders Label B) (i : B → B₁)
    {σ : SubstA Label B} {D : ProblemA Label B} {θ : AssignA Label B₁}
    (hD : Meets θ D) :
    ∀ a : AtomA Label B, AtomAccepted o D σ a →
      HoldsA (through (σ.mapBase i) θ) (a.mapBase i)
  | .eq t u, ⟨ht, hu, he⟩ => by
    obtain ⟨g, hg, hgt⟩ := value_through o i σ hD t ht
    obtain ⟨g', hg', hgu⟩ := value_through o i σ hD u hu
    rw [he, hg'] at hg
    exact ⟨g, hgt, hg ▸ hgu⟩
  | .lacks r l, ⟨hr, hn, hl⟩ =>
    (row_through i hD hr l).mpr ⟨hn, fun s hs => hD.1 s l (hl s hs)⟩
  | .disjoint r s, ⟨hr, hs, h1, h2, h3⟩ => fun l => by
    rw [row_through i hD hr, row_through i hD hs]
    by_cases hl : l ∈ (rowOfA σ r).1.labels
    · exact .inr ⟨(h1 l hl).1, fun q hq => hD.1 q l ((h1 l hl).2 q hq)⟩
    by_cases hm : l ∈ (rowOfA σ s).1.labels
    · exact .inl ⟨hl, fun q hq => hD.1 q l ((h2 l hm).2 q hq)⟩
    by_cases hq : ∀ q ∈ (rowOfA σ r).2, θ.row q l = none
    · exact .inl ⟨hl, hq⟩
    · simp only [Classical.not_forall] at hq
      obtain ⟨q, hq, hne⟩ := hq
      exact .inr ⟨hm, fun p hp =>
        (hD.apart (h3 q hq p hp) l).resolve_left hne⟩
  | .ff, h => h.elim

end Composition.App
