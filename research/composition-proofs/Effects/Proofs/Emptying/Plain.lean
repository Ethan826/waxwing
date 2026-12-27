/-
For HP4: the cut on completed types and rows, which filling a hole-free
type turns `cutTy` into, and what the cut keeps: keys, groups, and rank
partners.
-/
import Effects.Statements.Emptying

namespace Effects.Empty

/-- `cutTail` on completed tails. -/
def cutEnd (ϱ : Nat) : Tail → Tail
  | .closed => .closed
  | .rigid r => if r = ϱ then .closed else .rigid r

/-- The row rebuild of the cut on completed rows. -/
def cutEnds (ϱ : Nat) (ls : List Lab) (t : Tail) : ERow := ⟨ls, cutEnd ϱ t⟩

/-- `cutTy` on completed types. -/
def cutT (ϱ : Nat) : Ty → Ty := mapTy .var (cutEnds ϱ) id

/-- The cut on a completed label. -/
def cutL (ϱ : Nat) (a : Lab) : Lab := ⟨a.ref, a.args.map (cutT ϱ), a.mark⟩

/-- `cutRow` on completed rows. -/
def cutR (ϱ : Nat) (x : ERow) : ERow :=
  ⟨x.labels.map (cutL ϱ), cutEnd ϱ x.tail⟩

section Maps

variable {T U : Type} (fv : TVar → TyG U)
  (fr : List (LabG (TyG U)) → T → RowG (LabG (TyG U)) U)
  (ftl : List TVar → List TVar)

/-- `mapTys` is a list map. -/
private theorem mapTys_eq : ∀ xs : List (TyG T),
    mapTys fv fr ftl xs = xs.map (mapTy fv fr ftl)
  | [] => by simp [mapTys]
  | _ :: xs => by simp [mapTys, mapTys_eq xs]

/-- `mapRows` is a list map. -/
private theorem mapRows_eq : ∀ xs : List (RowG (LabG (TyG T)) T),
    mapRows fv fr ftl xs = xs.map (mapRow fv fr ftl)
  | [] => by simp [mapRows]
  | _ :: xs => by simp [mapRows, mapRows_eq xs]

/-- `mapFields` is a list map that keeps field labels. -/
private theorem mapFields_eq : ∀ fs : List (Nat × TyG T),
    mapFields fv fr ftl fs = fs.map fun f => (f.1, mapTy fv fr ftl f.2)
  | [] => by simp [mapFields]
  | (_, _) :: fs => by simp [mapFields, mapField, mapFields_eq fs]

/-- `mapOpt` is an option map. -/
private theorem mapOpt_eq (x : Option (RowG (LabG (TyG T)) T)) :
    mapOpt fv fr ftl x = x.map (mapRow fv fr ftl) := by
  cases x <;> simp [mapOpt]

end Maps

/-- The traversal's label list is `cutL` on each label. -/
private theorem mapLabs_cut (ϱ : Nat) : ∀ ls : List Lab,
    mapLabs .var (cutEnds ϱ) id ls = ls.map (cutL ϱ)
  | [] => by simp [mapLabs]
  | ⟨_, _, _⟩ :: ls => by
    simp [mapLabs, mapLab, mapLabs_cut ϱ ls, mapTys_eq, cutL, cutT]

/-- The traversal's row is `cutR`. -/
private theorem mapRow_cut (ϱ : Nat) (x : ERow) :
    mapRow .var (cutEnds ϱ) id x = cutR ϱ x := by
  obtain ⟨ls, t⟩ := x
  simp [mapRow, mapLabs_cut, cutEnds, cutR]

/-- The cut at each constructor with parts. -/
theorem cutT_arrow (ϱ : Nat) (p r : Ty) (e : ERow) :
    cutT ϱ (.arrow p e r) = .arrow (cutT ϱ p) (cutR ϱ e) (cutT ϱ r) := by
  simp [cutT, mapTy, mapRow_cut]

/-- The cut of a data type. -/
theorem cutT_data (ϱ t : Nat) (as : List Ty) (rs : List ERow) :
    cutT ϱ (.data t as rs) =
      .data t (as.map (cutT ϱ)) (rs.map (cutR ϱ)) := by
  have h : mapRow .var (cutEnds ϱ) id = cutR ϱ := funext (mapRow_cut ϱ)
  simp only [cutT, mapTy, mapTys_eq, mapRows_eq, h]

/-- The cut of a handler type. -/
theorem cutT_handler (ϱ : Nat) (e : ERef) (as : List Ty) (mk : Term)
    (inf : ERow) (cl : Option ERow) :
    cutT ϱ (.handler e as mk inf cl) =
      .handler e (as.map (cutT ϱ)) mk (cutR ϱ inf) (cl.map (cutR ϱ)) := by
  have h : mapRow .var (cutEnds ϱ) id = cutR ϱ := funext (mapRow_cut ϱ)
  simp only [cutT, mapTy, mapTys_eq, mapOpt_eq, h]

/-- The cut of a record. -/
theorem cutT_record (ϱ : Nat) (fs : List (Nat × Ty)) (ts : List TVar) :
    cutT ϱ (.record fs ts) =
      .record (fs.map fun f => (f.1, cutT ϱ f.2)) ts := by
  simp [cutT, mapTy, mapFields_eq]

/-- The cut keeps a type's head, which reads no effect tail. -/
private theorem typeHead_cut (ϱ : Nat) (x : Ty) :
    typeHead (cutT ϱ x) = typeHead x := by
  cases x with
  | base b => simp [cutT, mapTy]
  | var v => simp [cutT, mapTy]
  | arrow p e r => simp [cutT_arrow, typeHead]
  | data t as rs => simp [cutT_data, typeHead]
  | handler e as mk inf cl => simp [cutT_handler, typeHead]
  | record fs ts =>
    cases ts <;> simp [cutT_record, typeHead, Function.comp_def]

/-- The cut keeps a label's key. -/
theorem keyW_cut (ϱ : Nat) (a : Lab) : keyW (cutL ϱ a) = keyW a := by
  obtain ⟨e, as, mk⟩ := a
  cases e <;> cases as <;> simp [keyW, cutL, typeHead_cut]

section Keys

variable {A K : Type} [DecidableEq K] {key : A → Option K} {f : A → A}

/-- A map that keeps keys commutes with grouping. -/
theorem group_map (hk : ∀ a, key (f a) = key a) (l : List A) (k : K) :
    group key (l.map f) k = (group key l k).map f := by
  simp [group, List.filter_map, Function.comp_def, hk]

omit [DecidableEq K] in
/-- A map that keeps keys keeps the list of keys. -/
theorem keysOf_map (hk : ∀ a, key (f a) = key a) (l : List A) :
    keysOf key (l.map f) = keysOf key l := by
  simp [keysOf, List.filterMap_map, Function.comp_def, hk]

/-- A map that keeps keys commutes with rank partners. -/
theorem partnersGo_map (hk : ∀ a, key (f a) = key a) (ρ : List A) :
    ∀ (s : List A) (seen : List K),
      partnersGo key (ρ.map f) seen (s.map f) =
        (partnersGo key ρ seen s).map fun p => (f p.1, p.2.map f)
  | [], _ => by simp [partnersGo]
  | a :: s, seen => by
    cases h : key a <;>
      simp [partnersGo, hk, h, partnersGo_map hk ρ s, group_map hk]

/-- Related lists stay related, item by item, under two maps. -/
theorem p2_map {B C D : Type} {R : A → B → Prop} {S : C → D → Prop}
    {g : A → C} {g' : B → D} {l : List A} {l' : List B}
    (h : ∀ a ∈ l, ∀ b, R a b → S (g a) (g' b)) (hl : Pairwise2 R l l') :
    Pairwise2 S (l.map g) (l'.map g') := by
  refine ⟨by simpa using hl.1, ?_⟩
  intro p hp
  rw [List.zip_map] at hp
  obtain ⟨⟨a, b⟩, hq, rfl⟩ := List.mem_map.mp hp
  exact h a (List.of_mem_zip hq).1 b (hl.2 _ hq)

/-- Row equality passes through a map that keeps keys and carries the
relation on the left row's labels, with any map on tails. -/
theorem rowEqual_map (hk : ∀ a, key (f a) = key a) {R : A → A → Prop}
    (g : Tail → Tail) {x y : Row A}
    (h : ∀ a ∈ x.labels, ∀ b, R a b → R (f a) (f b))
    (hr : RowEqual key R x y) :
    RowEqual key R ⟨x.labels.map f, g x.tail⟩
      ⟨y.labels.map f, g y.tail⟩ := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := hr
  refine ⟨?_, ?_, ?_, ?_, congrArg g h5⟩
  · simpa [WellKeyed, hk] using h1
  · simpa [WellKeyed, hk] using h2
  · intro k hm
    simp only [keysOf_map hk, group_map hk] at hm ⊢
    exact p2_map (fun a ha => h a (List.mem_filter.mp ha).1) (h3 k hm)
  · simpa only [keysOf_map hk] using h4

end Keys

end Effects.Empty
