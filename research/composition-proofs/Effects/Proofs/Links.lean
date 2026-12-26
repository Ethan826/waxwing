/-
The Lean half of the H5e and H5f checks (docs/plans/
2026-12-26-h5e-h5f-links.md, L6): on fixed tables, the model's erasure of
a recorded type is the compiled `recordedWith`'s plain form, and the
model's `settleRT` is the compiled `settled`. The data are generated
(Effects/Links/Data.lean). They say nothing of types outside the tables.
-/
import Effects.Links.Data

namespace Effects.Links

open Effects

/-- H5f's link on the table: `eraseM (marked t) = recordedWith t`. -/
theorem eraseM_agrees :
    Data.written.map (fun c => eraseM c.1) = Data.written.map (·.2) := rfl

/-- H5e's defaults on the table: `settleRT` is the code's `settled`. -/
theorem settleRT_agrees :
    Data.holed.map (fun c => settleRT c.1) = Data.holed.map (·.2) := rfl

end Effects.Links
