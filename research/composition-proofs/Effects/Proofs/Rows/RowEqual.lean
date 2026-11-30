/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
R1-per, R1-conj and R1-gen, RowEqual against R's laws and against Eqv.
-/
import Effects.Proofs.Rows.Build

namespace Effects

open RowsB

namespace RowsB

variable {A K : Type} [DecidableEq K] {key : A → Option K}

/-- R or equality is R when R is reflexive on the left row's labels. -/
theorem geq_of_rOr {R : A → A → Prop} {l l' : List A}
    (hr : ∀ a ∈ l, R a a) (h : GEq key (ROr R) l l') : GEq key R l l' := by
  intro ko
  refine (h ko).imp ?_
  intro a ha b _ hab
  rcases hab with hab | rfl
  · exact hab
  · exact hr a (mem_gO.mp ha).1

/-- `build` at Eqv: a pairing by `R` (any edge) gives an Eqv derivation
from `s` extended by the unmatched rest of `ρ`. -/
theorem build_eqv {R E : A → A → Prop} (t : Tail) (s ρ : List A)
    (hw : ∀ a ∈ s, (key a).isSome = true) (hr : ∀ c ∈ ρ, R c c)
    (hp : ∀ p ∈ partnersGo key ρ [] s, PartnerOK R E p) :
    ∃ ε : List A, Eqv key R ⟨s ++ ε, t⟩ ⟨ρ, t⟩ ∧
      ∀ ko, gO key ε ko = (gO key ρ ko).drop (gO key s ko).length :=
  build (E := E) (Eqv key R) (fun c => R c c) Eqv.refl
    (fun _ _ _ => Eqv.trans) (fun _ _ _ _ h => Eqv.swap h)
    (fun _ hc _ _ _ h => Eqv.head hc h)
    (fun _ _ _ _ _ hab _ h => Eqv.head hab h) t s ρ hw hr hp

/-- A pairing in which every label finds a partner related by `P`
passes PartnerOK when `P` gives `R` and `E`. -/
theorem partnerOK_of {R E P : A → A → Prop} {s ρ : List A}
    (h : ∀ p ∈ partnersGo key ρ [] s, ∃ b, p.2 = some b ∧ P p.1 b)
    (hre : ∀ p ∈ partnersGo key ρ [] s, ∀ b, p.2 = some b → P p.1 b →
      R p.1 b ∧ E p.1 b) :
    ∀ p ∈ partnersGo key ρ [] s, PartnerOK R E p := by
  intro p hp
  obtain ⟨b, hb, hpb⟩ := h p hp
  refine ⟨by rw [hb]; rfl, fun b' hb' => ?_⟩
  rw [hb] at hb'
  simp only [Option.toList_some, List.mem_singleton] at hb'
  rw [hb']
  exact hre p hp b hb hpb

/-- A list whose every group is dropped to nothing is empty. -/
theorem nil_of_drop {ε ρ s : List A}
    (hε : ∀ ko, gO key ε ko = (gO key ρ ko).drop (gO key s ko).length)
    (hl : ∀ ko, (gO key ρ ko).length ≤ (gO key s ko).length) : ε = [] :=
  eq_nil_of_gO fun ko => by rw [hε ko]; exact List.drop_eq_nil_of_le (hl ko)

end RowsB

/-- R1-per: RowEqual inherits R's laws on the labels it reads:
reflexivity on a well-keyed row, symmetry and transitivity, each from
the law on the rows' own labels. -/
theorem R1_per_holds : R1_per := by
  intro A K _ key R
  refine ⟨?_, ?_, ?_⟩
  · intro x hw hr
    exact rowEqual_iff.mpr ⟨hw, hw,
      fun ko => F2.refl _ fun a ha => hr a (mem_gO.mp ha).1, rfl⟩
  · intro x y hs h
    obtain ⟨hx, hy, hg, ht⟩ := rowEqual_iff.mp h
    refine rowEqual_iff.mpr ⟨hy, hx, fun ko => (hg ko).flip.imp ?_, ht.symm⟩
    intro b hb a ha hab
    exact hs a (mem_gO.mp ha).1 b (mem_gO.mp hb).1 hab
  · intro x y z ht h1 h2
    obtain ⟨hx, -, hg1, ht1⟩ := rowEqual_iff.mp h1
    obtain ⟨-, hz, hg2, ht2⟩ := rowEqual_iff.mp h2
    refine rowEqual_iff.mpr ⟨hx, hz, fun ko => F2.comp (hg1 ko) (hg2 ko) ?_,
      ht1.trans ht2⟩
    intro a ha b hb c hc
    exact ht a (mem_gO.mp ha).1 b (mem_gO.mp hb).1 c (mem_gO.mp hc).1

/-- R1-conj: RowEqual under a conjunction of relations is the
conjunction of the RowEquals, since rank pairing fixes one matching. -/
theorem R1_conj_holds : R1_conj := by
  intro A K _ key R S x y
  simp only [rowEqual_iff]
  constructor
  · rintro ⟨hx, hy, hg, ht⟩
    exact ⟨⟨hx, hy, fun ko => (hg ko).imp fun _ _ _ _ h => h.1, ht⟩,
      ⟨hx, hy, fun ko => (hg ko).imp fun _ _ _ _ h => h.2, ht⟩⟩
  · rintro ⟨⟨hx, hy, hg, ht⟩, ⟨-, -, hg', -⟩⟩
    exact ⟨hx, hy, fun ko => (hg ko).and (hg' ko), ht⟩

/-- R1-gen: for a key-respecting PER reflexive on both rows, RowEqual is
well-keyedness plus Eqv. Forward: rank pairing is a pairing, so `build`
gives a derivation, and equal counts leave nothing unmatched. Backward:
a derivation keeps tails and relates groups by R or equality, which is R
on the reflexive left row. -/
theorem R1_gen_holds : R1_gen := by
  intro A K _ key R x y hk hrx hry
  constructor
  · intro h
    obtain ⟨hx, hy, hg, ht⟩ := rowEqual_iff.mp h
    have hp := partnerOK_of (E := fun _ _ => True)
      (match_of_pre x.labels y.labels hx fun ko => (hg ko).pre)
      (fun _ _ _ _ h => ⟨h, trivial⟩)
    obtain ⟨ε, he, hε⟩ := build_eqv y.tail x.labels y.labels hx hry hp
    have : ε = [] := nil_of_drop hε fun ko => Nat.le_of_eq (hg ko).length.symm
    subst this
    refine ⟨hx, hy, ?_⟩
    cases x; cases y
    simp only at ht; subst ht
    simpa using he
  · rintro ⟨hx, hy, he⟩
    obtain ⟨ht, hg⟩ := eqv_inv hk he
    exact rowEqual_iff.mpr ⟨hx, hy, geq_of_rOr hrx hg, ht⟩

end Effects
