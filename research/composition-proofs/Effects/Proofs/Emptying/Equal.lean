/-
For HP4: the cut keeps E1. If two completed types are equal, so are
their cuts, by strong induction on the left type's size, as D3 runs.
-/
import Effects.Proofs.Emptying.Plain
import Effects.Proofs.Types.Size

namespace Effects.Empty

open TypesC

/-- The cut keeps E1 with `p` on the left. -/
def Keeps (ϱ : Nat) (p : Ty) : Prop :=
  ∀ q, TyEq p q → TyEq (cutT ϱ p) (cutT ϱ q)

variable {ϱ : Nat}

/-- Equal argument lists have equal cuts. -/
theorem tys_cut {as bs : List Ty} (ha : ∀ p ∈ as, Keeps ϱ p)
    (h : Pairwise2 TyEq as bs) :
    Pairwise2 TyEq (as.map (cutT ϱ)) (bs.map (cutT ϱ)) :=
  p2_map (fun p hp q => ha p hp q) h

/-- Rows equal by arguments have cuts equal by arguments. -/
private theorem ra_cut {x y : ERow}
    (hx : ∀ a ∈ x.labels, ∀ p ∈ a.args, Keeps ϱ p) (h : RA x y) :
    RA (cutR ϱ x) (cutR ϱ y) :=
  rowEqual_map (keyW_cut ϱ) (cutEnd ϱ)
    (fun a ha _ hab => tys_cut (hx a ha) hab) h

/-- Rows equal by marks have cuts equal by marks. -/
private theorem rm_cut {x y : ERow} (h : RM x y) : RM (cutR ϱ x) (cutR ϱ y) :=
  rowEqual_map (keyW_cut ϱ) (cutEnd ϱ) (fun _ _ _ hab => hab) h

/-- Rule J's clause row commutes with the cut. -/
theorem clauseRow_cut (ϱ : Nat) (inf : ERow) (cl : Option ERow) :
    clauseRow (cutR ϱ inf) (cl.map (cutR ϱ)) =
      cutR ϱ (clauseRow inf cl) := by
  cases cl <;> rfl

/-- The cut keeps E1 at an arrow, from its parts. -/
private theorem keeps_arrow {p r : Ty} {e : ERow} (hp : Keeps ϱ p)
    (he : ∀ a ∈ e.labels, ∀ p ∈ a.args, Keeps ϱ p) (hr : Keeps ϱ r) :
    Keeps ϱ (.arrow p e r) := by
  intro q h
  obtain ⟨p', e', r', rfl⟩ := arrow_inv h
  obtain ⟨h1, ⟨h2, h3⟩, h4⟩ := (tyEq_arrow ..).mp h
  rw [cutT_arrow, cutT_arrow]
  exact (tyEq_arrow ..).mpr
    ⟨hp _ h1, ⟨ra_cut he h2, rm_cut h3⟩, hr _ h4⟩

/-- The cut keeps E1 at a data type, from its parts. -/
private theorem keeps_data {t : Nat} {as : List Ty} {rs : List ERow}
    (ha : ∀ p ∈ as, Keeps ϱ p)
    (hr : ∀ x ∈ rs, ∀ a ∈ x.labels, ∀ p ∈ a.args, Keeps ϱ p) :
    Keeps ϱ (.data t as rs) := by
  intro q h
  obtain ⟨t', as', rs', rfl⟩ := data_inv h
  obtain ⟨h1, h2, h3⟩ := (tyEq_data ..).mp h
  rw [cutT_data, cutT_data]
  exact (tyEq_data ..).mpr ⟨h1, tys_cut ha h2,
    p2_map (fun x hx _ hxy => ⟨ra_cut (hr x hx) hxy.1, rm_cut hxy.2⟩) h3⟩

/-- The cut keeps E1 at a handler type, from its parts. The clause rows
are compared by keys, marks and tails, never by label arguments, so
nothing is asked of their argument types. -/
private theorem keeps_handler {e : ERef} {as : List Ty} {mk : Term}
    {inf : ERow} {cl : Option ERow} (ha : ∀ p ∈ as, Keeps ϱ p)
    (hi : ∀ a ∈ inf.labels, ∀ p ∈ a.args, Keeps ϱ p) :
    Keeps ϱ (.handler e as mk inf cl) := by
  intro q h
  obtain ⟨e', as', mk', inf', cl', rfl⟩ := handler_inv h
  obtain ⟨h1, h2, h3, h4, h5⟩ := (tyEq_handler ..).mp h
  rw [cutT_handler, cutT_handler]
  refine (tyEq_handler ..).mpr ⟨h1, tys_cut ha h2, h3, ra_cut hi h4, ?_⟩
  rw [clauseRow_cut, clauseRow_cut]
  exact rm_cut h5

/-- Sorting fields commutes with the cut, which keeps field labels. -/
private theorem sort_cut (fs : List (Nat × Ty)) :
    sortFields (fs.map fun f => (f.1, cutT ϱ f.2)) =
      (sortFields fs).map fun f => (f.1, cutT ϱ f.2) :=
  (BuiltH.sortFields_map (fun f : Nat × Ty => (f.1, cutT ϱ f.2))
    (fun _ => rfl) fs).symm

/-- The cut keeps E1 at a record, from its field types. -/
private theorem keeps_record {fs : List (Nat × Ty)} {ts : List TVar}
    (hf : ∀ f ∈ fs, Keeps ϱ f.2) : Keeps ϱ (.record fs ts) := by
  intro q h
  obtain ⟨fs', ts', rfl⟩ := record_inv h
  obtain ⟨h1, h2, h3⟩ := (tyEq_record ..).mp h
  rw [cutT_record, cutT_record]
  refine (tyEq_record ..).mpr ⟨?_, h2, ?_⟩
  · simpa [sort_cut, Function.comp_def] using h1
  · have := tys_cut (ϱ := ϱ) (fun p hp => by
      obtain ⟨f, hm, rfl⟩ := List.mem_map.mp hp
      exact hf f ((BuiltH.isort_perm _ fs).mem_iff.mp hm)) h3
    simpa [sort_cut, Function.comp_def] using this

/-- The cut keeps E1 at every type no larger than `n`. -/
private theorem keeps_lt : ∀ (n : Nat) (p : Ty), tsz p < n → Keeps ϱ p
  | 0, _, h => absurd h (Nat.not_lt_zero _)
  | n + 1, p, h => by
    cases p with
    | base b =>
      intro q hq
      rw [(tyEq_base b q).mp hq]
      simpa [cutT, mapTy] using (tyEq_base b _).mpr rfl
    | var v =>
      intro q hq
      rw [(tyEq_var v q).mp hq]
      simpa [cutT, mapTy] using (tyEq_var v _).mpr rfl
    | arrow p e r =>
      simp only [tsz] at h
      exact keeps_arrow (keeps_lt n p (by omega))
        (fun a ha q hq => keeps_lt n q (by
          have := tsz_le_row ha hq; omega))
        (keeps_lt n r (by omega))
    | data t as rs =>
      simp only [tsz] at h
      exact keeps_data
        (fun q hq => keeps_lt n q (by have := tsz_le hq; omega))
        (fun x hx a ha q hq => keeps_lt n q (by
          have := tsz_le_row ha hq; have := rsz_le hx; omega))
    | handler e as mk inf cl =>
      simp only [tsz] at h
      exact keeps_handler
        (fun q hq => keeps_lt n q (by have := tsz_le hq; omega))
        (fun a ha q hq => keeps_lt n q (by
          have := tsz_le_row ha hq; omega))
    | record fs ts =>
      simp only [tsz] at h
      exact keeps_record
        (fun f hf => keeps_lt n f.2 (by have := fsz_le hf; omega))

/-- The cut keeps E1. -/
theorem tyEq_cut (ϱ : Nat) {p q : Ty} (h : TyEq p q) :
    TyEq (cutT ϱ p) (cutT ϱ q) :=
  keeps_lt (tsz p + 1) p (Nat.lt_succ_self _) q h

end Effects.Empty
