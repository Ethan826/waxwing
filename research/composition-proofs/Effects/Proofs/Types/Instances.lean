/-
Agent C's proofs for the effect-validator proof dossier (revision 3.3):
what D3 supplies to the generic row theorems. R_full and R_noMarks are
key-respecting PERs (D3 on arguments, `sameTerm` on marks, the key
conjunct), reflexive on WellKeyedLab labels; R_bareEq is an
equivalence. Hence R1-W (R1-gen's instances) and R6's argument-reading
part (R2-R4's instances at the call sites, AtDefer, AtDeferredRow,
InstallR and ClauseIntoR), with R6 whole.
-/
import Effects.Proofs.Types.D3

namespace Effects.TypesC

open RowsB

/-- ArgsEq is symmetric (D3). -/
theorem args_symm {a b : Lab} (h : ArgsEq a b) : ArgsEq b a :=
  p2_symm_of (fun p _ q => D3_holds.1 p q) h

/-- ArgsEq is transitive (D3). -/
theorem args_trans {a b c : Lab} (h1 : ArgsEq a b) (h2 : ArgsEq b c) :
    ArgsEq a c :=
  p2_trans_of (fun p _ q r => D3_holds.2.1 p q r) h1 h2

/-- ArgsEq is reflexive on a label with well-keyed arguments (D3). -/
theorem args_refl {a : Lab} (h : WellKeyedLab a) : ArgsEq a a :=
  p2_refl_of fun p hp => D3_holds.2.2 p (h p hp)

/-- R_noMarks is a key-respecting PER. -/
theorem keyPER_noMarks : KeyPER keyW R_noMarks :=
  ⟨fun _ _ h => ⟨h.1.symm, args_symm h.2⟩,
    fun _ _ _ h1 h2 => ⟨h1.1.trans h2.1, args_trans h1.2 h2.2⟩,
    fun _ _ h => h.1⟩

/-- R_full is a key-respecting PER. -/
theorem keyPER_full : KeyPER keyW R_full :=
  ⟨fun _ _ h => ⟨h.1.symm, args_symm h.2.1, same_symm h.2.2⟩,
    fun _ _ _ h1 h2 => ⟨h1.1.trans h2.1, args_trans h1.2.1 h2.2.1,
      same_trans h1.2.2 h2.2.2⟩,
    fun _ _ h => h.1⟩

/-- R_bareEq is a key-respecting PER (an equivalence). -/
theorem keyPER_bareEq : KeyPER keyW R_bareEq :=
  ⟨fun _ _ h => ⟨h.1.symm, same_symm h.2⟩,
    fun _ _ _ h1 h2 => ⟨h1.1.trans h2.1, same_trans h1.2 h2.2⟩,
    fun _ _ h => h.1⟩

/-- R_noMarks on a row of labels with well-keyed arguments is
reflexive. -/
theorem reflOn_noMarks {x : ERow} (h : ∀ a ∈ x.labels, WellKeyedLab a) :
    ReflOn R_noMarks x :=
  fun a ha => ⟨rfl, args_refl (h a ha)⟩

/-- R_full on a row of labels with well-keyed arguments is reflexive. -/
theorem reflOn_full {x : ERow} (h : ∀ a ∈ x.labels, WellKeyedLab a) :
    ReflOn R_full x :=
  fun a ha => ⟨rfl, args_refl (h a ha), same_refl _⟩

/-- An argument-reading site's hypotheses give KeyPER-free R2 at
(R_noMarks, any edge, any tail use). -/
theorem r2At_noMarks {E : Lab → Lab → Prop} {u : Bool} {s ρ : ERow}
    (hyp : R6Hyp true s ρ) : R2At R_noMarks E u s ρ := fun ht =>
  R2_holds _ _ keyW R_noMarks E u s ρ keyPER_noMarks
    (reflOn_noMarks (hyp.2.2 rfl).1) (reflOn_noMarks (hyp.2.2 rfl).2)
    hyp.1 hyp.2.1 ht

/-- R3 at (R_noMarks, a preorder edge) under a site's hypotheses. -/
theorem r3At_noMarks {E : Lab → Lab → Prop} (hE : EdgePre E) {s ρ : ERow}
    (hyp : R6Hyp true s ρ) : R3At R_noMarks E s ρ :=
  R3_holds _ _ keyW R_noMarks E s ρ keyPER_noMarks hE
    (reflOn_noMarks (hyp.2.2 rfl).1) (reflOn_noMarks (hyp.2.2 rfl).2)
    hyp.1 hyp.2.1

/-- R4 at (R_noMarks, a preorder edge) under a site's hypotheses. -/
theorem r4At_noMarks {E : Lab → Lab → Prop} (hE : EdgePre E) {s ρ : ERow}
    (hyp : R6Hyp true s ρ) : R4At R_noMarks E s ρ := fun r ht =>
  have h := R4_holds _ _ keyW R_noMarks E s ρ r keyPER_noMarks
    (reflOn_noMarks (hyp.2.2 rfl).1) (reflOn_noMarks (hyp.2.2 rfl).2)
    hyp.1 hyp.2.1 ht
  ⟨h.1, h.2 hE⟩

/-- No edge is a preorder. -/
theorem edgePre_top : EdgePre (EdgeTop : Lab → Lab → Prop) :=
  ⟨fun _ => trivial, fun _ _ _ _ _ => trivial⟩

end Effects.TypesC

namespace Effects

open RowsB TypesC

/-- R1-W: for full and noMarks, on labels with well-keyed arguments,
RowEqW is well-keyedness plus Eqv (R1-gen, with KeyPER and ReflOn from
D3); for bareEq on all rows (R_bareEq is an equivalence). -/
theorem R1_W_holds : R1_W := by
  refine ⟨?_, fun x y => R1_gen_holds _ _ keyW R_bareEq x y keyPER_bareEq
    (fun _ _ => ⟨rfl, same_refl _⟩) (fun _ _ => ⟨rfl, same_refl _⟩)⟩
  intro rd x y hrd hx hy
  rcases hrd with rfl | rfl
  · exact R1_gen_holds _ _ keyW R_full x y keyPER_full
      (reflOn_full hx) (reflOn_full hy)
  · exact R1_gen_holds _ _ keyW R_noMarks x y keyPER_noMarks
      (reflOn_noMarks hx) (reflOn_noMarks hy)

/-- R6's argument-reading part: R_noMarks a key-respecting PER,
reflexive on WellKeyedLab labels; R2, R3 and R4 at the call sites
(edgeW, tail read), R2 at AtDefer and AtDeferredRow (edgeW, tail
unread), R2 and R4 at InstallR and ClauseIntoR (no edge, tail read). -/
theorem R6_args_holds : R6_args := by
  refine ⟨keyPER_noMarks, fun a h => ⟨rfl, args_refl h⟩, ?_⟩
  have call : ∀ s ρ : ERow, R6Hyp true s ρ →
      R2At R_noMarks edgeW true s ρ ∧ R3At R_noMarks edgeW s ρ ∧
        R4At R_noMarks edgeW s ρ := fun _ _ hyp =>
    ⟨r2At_noMarks hyp, r3At_noMarks edgePre_edgeW hyp,
      r4At_noMarks edgePre_edgeW hyp⟩
  have defer : ∀ s ρ : ERow, R6Hyp true s ρ →
      R2At R_noMarks edgeW false s ρ := fun _ _ hyp => r2At_noMarks hyp
  have install : ∀ s ρ : ERow, R6Hyp true s ρ →
      R2At R_noMarks EdgeTop true s ρ ∧ R4At R_noMarks EdgeTop s ρ :=
    fun _ _ hyp => ⟨r2At_noMarks hyp, r4At_noMarks edgePre_top hyp⟩
  intro site hs s ρ
  simp only [argSites, List.mem_cons, List.not_mem_nil, or_false] at hs
  rcases hs with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl
  all_goals first
    | exact call s ρ
    | exact defer s ρ
    | exact install s ρ

/-- R6: the R_key part (agent B) and the argument-reading part. -/
theorem R6_holds : R6 := ⟨R6_key_holds, R6_args_holds⟩

end Effects
