/-
Agent D's proofs for the effect-validator proof dossier (revision 3.3):
H2 (binding a source-only hole to ⟨⟩ loses no acceptance), and H3b,
derived from H2 and `H3b_sourceOnly`. Where `h` does not occur, the two
fillings read the same; where it occurs, at a source's top-level tail,
⟨⟩ drops the bound labels and closes the tail, which H1 (agent B)
shows never loses an acceptance.
-/
import Effects.Proofs.Defaults.SourceOnly
import Effects.Proofs.Rows.Defaults

namespace Effects
namespace DefaultsD

variable (fill : Nat → ERow) (h : Nat) (b b' : ERow)

/-- Away from hole `h`, the two fillings build a tail the same way. -/
theorem tail_agree (t : HTail) (ht : hit h t = 0) (ls : List Lab) :
    fillTail (upd fill h b) ls t = fillTail (upd fill h b') ls t := by
  cases t with
  | hole n =>
    have hn : n ≠ h := fun e => by simp [hit, e] at ht
    simp [fillTail, upd, hn]
  | _ => rfl

/-- A type without `h` reads the same under both fillings. -/
theorem ty_congr (x : HTy) (hx : fT (hit h) x = 0) :
    fillTy (upd fill h b) x = fillTy (upd fill h b') x :=
  cTy _ _ _ _ x fun t ht => tail_agree fill h b b' t ((zTy _ x).1 hx t ht)

/-- A row without `h` reads the same under both fillings. -/
theorem row_congr (x : HRow) (hx : fR (hit h) x = 0) :
    fillRow (upd fill h b) x = fillRow (upd fill h b') x :=
  cRow _ _ _ _ x fun t ht => tail_agree fill h b b' t ((zRow _ x).1 hx t ht)

/-- Labels without `h` read the same under both fillings. The record-tail
argument, added in statements round 3, is the one `fillRow` passes: it
drops hole record tails. -/
theorem labs_congr (ls : List HLab) (hx : fL (hit h) ls = 0) :
    mapLabs settleVar (fillTail (upd fill h b)) (·.filter notHole) ls =
      mapLabs settleVar (fillTail (upd fill h b')) (·.filter notHole) ls :=
  cLabs _ _ _ _ ls fun t ht => tail_agree fill h b b' t ((zLabs _ ls).1 hx t ht)

/-- A source row whose labels are free of `h`: ⟨⟩ for `h` either changes
nothing, or turns `L ++ b`'s labels with `b`'s tail into `L`, closed. -/
theorem src_row (s : HRow) (hs : fL (hit h) s.labels = 0) :
    fillRow (upd fill h b) s = fillRow (upd fill h emptyRow) s ∨
    ∃ L, fillRow (upd fill h b) s = ⟨L ++ b.labels, b.tail⟩ ∧
      fillRow (upd fill h emptyRow) s = ⟨L, .closed⟩ := by
  obtain ⟨ls, t⟩ := s
  by_cases ht : t = .hole h
  · subst ht
    refine .inr ⟨mapLabs settleVar (fillTail (upd fill h b)) (·.filter notHole) ls,
      ?_, ?_⟩
    · simp [fillRow, mapRow, fillTail, upd]
    · simp only [fillRow, mapRow, fillTail, upd, ite_true]
      rw [labs_congr fill h emptyRow b ls hs]
      simp [emptyRow]
  · refine .inl (row_congr fill h b emptyRow _ ?_)
    have : hit h t = 0 := by simp [hit, ht]
    simpa [fR_split, hs] using this

/-- A check that H1 shows survives dropping labels and closing the tail
survives ⟨⟩ for `h` at a source whose labels are free of `h`. -/
theorem src_mono (P : ERow → Prop)
    (hP : ∀ L l' t, P ⟨L ++ l', t⟩ → P ⟨L, .closed⟩)
    (s : HRow) (hs : fL (hit h) s.labels = 0)
    (hb : P (fillRow (upd fill h b) s)) :
    P (fillRow (upd fill h emptyRow) s) := by
  rcases src_row fill h b s hs with e | ⟨L, e1, e2⟩
  · rwa [← e]
  · rw [e2]; rw [e1] at hb; exact hP _ _ _ hb

/-- A zero sum of a list's counts makes each count zero. -/
theorem foldr_zero {α : Type} (g : α → Nat) (cs : List α)
    (h0 : (cs.map g).foldr (· + ·) 0 = 0) : ∀ c ∈ cs, g c = 0 := by
  induction cs with
  | nil => simp
  | cons c rest ih =>
    simp only [List.map_cons, List.foldr_cons] at h0
    intro x hx
    rcases List.mem_cons.1 hx with rfl | hx
    · omega
    · exact ih (by omega) x hx

/-- H1's five parts in the shape `src_mono` takes. -/
theorem h1_parts :
    (∀ rd ρ, ∀ L l' t, ConsumeOK rd ⟨L ++ l', t⟩ ρ →
      ConsumeOK rd ⟨L, .closed⟩ ρ) ∧
    (∀ L l' t, DeferOK ⟨L ++ l', t⟩ → DeferOK ⟨L, .closed⟩) ∧
    (∀ L l' t, EntryOK ⟨L ++ l', t⟩ → EntryOK ⟨L, .closed⟩) ∧
    (∀ own, ∀ L l' t, HandlerLitOK own ⟨L ++ l', t⟩ →
      HandlerLitOK own ⟨L, .closed⟩) ∧
    (∀ f own ρ, ∀ L l' t, Framed f own ⟨L ++ l', t⟩ ρ →
      Framed f own ⟨L, .closed⟩ ρ) := by
  obtain ⟨ha, hb, hc, hd, he⟩ := H1_holds
  exact ⟨fun rd ρ L l' t => (ha _ _ _ _ _ _ L l' t ρ).1, hb, hc, hd,
    fun f own ρ L l' t => he f own L l' t ρ⟩

/-- H2 for one obligation: with `h` only at sources, ⟨⟩ for `h` keeps
the obligation's acceptance. -/
theorem h2_obl (o : Obl) (hS : occObl h o = srcObl h o)
    (hb : OblOK (upd fill h b) o) : OblOK (upd fill h emptyRow) o := by
  have hns : NS (hit h) o = 0 := by have := occ_split h o; omega
  obtain ⟨pc, pd, pe, ph, pf⟩ := h1_parts
  cases o with
  | equal x y =>
    simp only [NS] at hns; simp only [OblOK] at *
    rwa [← ty_congr fill h b emptyRow x (by omega),
      ← ty_congr fill h b emptyRow y (by omega)]
  | consume rd s ρ =>
    simp only [NS] at hns; simp only [OblOK] at *
    rw [← row_congr fill h b emptyRow ρ (by omega)]
    exact src_mono fill h b (fun r => ConsumeOK rd r _) (pc rd _) s
      (by omega) hb
  | handlerLit own cs =>
    simp only [NS] at hns; simp only [OblOK] at *
    have := foldr_zero _ cs hns
    exact fun c hc => src_mono fill h b _ (ph own) c (this c hc) (hb c hc)
  | install g x ρ =>
    simp only [NS] at hns; simp only [OblOK] at *
    rw [← row_congr fill h b emptyRow ρ (by omega)]
    cases x with
    | handler e as mk inf cl =>
      cases cl with
      | none =>
        simp only [nsI] at hns
        simp only [fillTy, mapTy, mapOpt, InstallOK, clauseRow,
          Option.getD] at *
        exact src_mono fill h b (fun r => Framed g mk r _) (pf g mk _) inf
          (by omega) hb
      | some c =>
        simp only [nsI] at hns
        simp only [fillTy, mapTy, mapOpt, InstallOK, clauseRow,
          Option.getD] at *
        exact src_mono fill h b (fun r => Framed g mk r _) (pf g mk _) c
          (by omega) hb
    | var v => cases v <;> simp [fillTy, mapTy, settleVar, InstallOK] at hb
    | _ => simp [fillTy, mapTy, InstallOK] at hb
  | defer d =>
    simp only [NS] at hns; simp only [OblOK] at *
    exact src_mono fill h b _ pd d hns hb
  | entry r =>
    simp only [NS] at hns; simp only [OblOK] at *
    exact src_mono fill h b _ pe r hns hb
  | failConcrete t =>
    simp only [NS] at hns; simp only [OblOK] at *
    rwa [← ty_congr fill h b emptyRow t hns]

end DefaultsD

open DefaultsD in
/-- H2: if every occurrence of hole `h` is a source occurrence, binding
`h` to ⟨⟩ loses no acceptance that binding it to `b` had. -/
theorem H2_holds : H2 := fun h _ fill b hS hp o ho =>
  h2_obl fill h b o (hS o ho) (hp o ho)

open DefaultsD in
/-- H3b: under a forcing of completion's shape, SourceOnly judged on
P_in licenses ⟨⟩ on the forced obligations: `H3b_sourceOnly` carries
SourceOnly across forcing, then H2 applies. -/
theorem H3b_holds : H3b := fun F h os fill b hF hS =>
  H2_holds h _ fill b (H3b_sourceOnly_holds F h os hF hS)

end Effects
